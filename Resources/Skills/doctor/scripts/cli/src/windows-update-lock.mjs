import { execFile } from "node:child_process";
import fs from "node:fs/promises";
import path from "node:path";
import { setTimeout as delay } from "node:timers/promises";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);

export const MCP_UPDATE_SHUTDOWN_FILE = "mcp-update-shutdown";
/**
 * Upstream electron-builder NSIS mutex for production `io.chatcut.desktop`:
 * UUID v5(`"io.chatcut.desktop"`, `"50e065bc-3134-11e6-9bab-38c9862bdaf3"`).
 */
export const WINDOWS_PRODUCTION_INSTALLER_MUTEX =
  "d3d10bf8-aafa-54ee-926b-e0cf68573fa8";
export const WINDOWS_UPDATE_HANDOFF_GRACE_MS = 15_000;
export const WINDOWS_UPDATE_MAX_ACTIVE_AGE_MS = 10 * 60_000;

const DEFAULT_WAIT_TIMEOUT_MS = 90_000;
const DEFAULT_POLL_INTERVAL_MS = 500;
const MUTEX_CHECK_TIMEOUT_MS = 3_000;
const SAFE_MUTEX_NAME = /^[A-Za-z0-9._-]+$/;

/**
 * Inspects whether a Windows Desktop NSIS update is actively running for the
 * given `userDataPath`. Fast-paths with zero subprocesses when
 * `mcp-update-shutdown` does not exist or is still within the initial handoff
 * grace window.
 */
export async function inspectWindowsDesktopUpdate(options = {}) {
  const platform = options.platform ?? process.platform;
  if (platform !== "win32" || !options.userDataPath) {
    return { active: false, exists: false };
  }
  const fsImpl = options.fs ?? fs;
  const joinPath = options.userDataPath.includes("\\")
    ? path.win32.join
    : path.join;
  const shutdownFile = joinPath(options.userDataPath, MCP_UPDATE_SHUTDOWN_FILE);

  let fileStat;
  try {
    fileStat = await fsImpl.lstat(shutdownFile);
  } catch (error) {
    if (error?.code === "ENOENT") return { active: false, exists: false };
    return { active: false, exists: false };
  }

  let raw = "";
  if (typeof fsImpl.readFile === "function") {
    try {
      raw = await fsImpl.readFile(shutdownFile, "utf8");
    } catch (error) {
      if (error?.code === "ENOENT") return { active: false, exists: false };
    }
  }
  const { record, requestedAtMs: parsedAtMs } = parseShutdownRecord(raw);
  const requestedAtMs =
    parsedAtMs ??
    (typeof fileStat?.mtimeMs === "number" && Number.isFinite(fileStat.mtimeMs)
      ? fileStat.mtimeMs
      : undefined);

  const now = (options.now ?? Date.now)();
  const handoffGraceMs =
    options.handoffGraceMs ?? WINDOWS_UPDATE_HANDOFF_GRACE_MS;
  const maxActiveAgeMs =
    options.maxActiveAgeMs ?? WINDOWS_UPDATE_MAX_ACTIVE_AGE_MS;
  const ageMs = requestedAtMs !== undefined ? now - requestedAtMs : Number.NaN;

  if (Number.isFinite(ageMs) && ageMs >= 0 && ageMs < handoffGraceMs) {
    return {
      active: true,
      exists: true,
      reason: "handoff-grace",
      request: record,
    };
  }
  if (Number.isFinite(ageMs) && ageMs >= maxActiveAgeMs) {
    return { active: false, exists: true, reason: "expired", request: record };
  }

  const defaultMutex =
    options.defaultInstallerMutexName ?? WINDOWS_PRODUCTION_INSTALLER_MUTEX;
  const mutexName =
    record.installerMutexName ??
    (SAFE_MUTEX_NAME.test(defaultMutex) ? defaultMutex : undefined);
  const checkMutex =
    options.isInstallerMutexHeld ??
    ((name) =>
      isWindowsInstallerMutexHeld(name, {
        env: options.env,
        platform,
        run: options.run,
      }));
  if (mutexName && (await checkMutex(mutexName))) {
    return {
      active: true,
      exists: true,
      reason: "installer-mutex-held",
      request: record,
    };
  }
  return {
    active: false,
    exists: true,
    reason: "installer-not-running",
    request: record,
  };
}

export async function isWindowsInstallerMutexHeld(mutexName, options = {}) {
  const platform = options.platform ?? process.platform;
  if (platform !== "win32" || !SAFE_MUTEX_NAME.test(mutexName)) return false;
  const env = options.env ?? process.env;
  const powershell = path.win32.join(
    resolveWindowsSystemRoot(env),
    "System32",
    "WindowsPowerShell",
    "v1.0",
    "powershell.exe",
  );
  const childEnv = {
    ...env,
    PSModulePath: path.win32.join(path.win32.dirname(powershell), "Modules"),
  };
  const script = `try { $m = [System.Threading.Mutex]::OpenExisting('${mutexName}'); $m.Dispose(); 'true' } catch [System.UnauthorizedAccessException] { 'true' } catch [System.Threading.WaitHandleCannotBeOpenedException] { 'false' } catch { 'false' }`;
  const run = options.run ?? defaultRunPowerShell;
  try {
    const { stdout } = await run(
      powershell,
      [
        "-NoProfile",
        "-NonInteractive",
        "-InputFormat",
        "None",
        "-Command",
        `$ErrorActionPreference = 'Stop'; ${script}`,
      ],
      {
        env: childEnv,
        timeout: MUTEX_CHECK_TIMEOUT_MS,
      },
    );
    return String(stdout ?? "")
      .trim()
      .toLowerCase()
      .endsWith("true");
  } catch {
    return false;
  }
}

/**
 * Waits while a Windows Desktop NSIS update is actively running so CLI
 * reconnects do not spawn `chatcut-mcp.cmd` or `ChatCut.exe` into an active
 * silent installer (which otherwise triggers NSIS rollbacks, `startup_failed`,
 * and premature deletion of `mcp-update-shutdown`).
 */
export async function waitForWindowsDesktopUpdate(options = {}) {
  const platform = options.platform ?? process.platform;
  if (platform !== "win32" || !options.userDataPath) {
    return { ready: false, stillUpdating: false, waited: false };
  }
  const initial = await inspectWindowsDesktopUpdate(options);
  if (!initial.active) {
    return { ready: false, stillUpdating: false, waited: false };
  }

  options.onProgress?.({
    message: "Waiting for ChatCut Desktop update to finish",
    stage: "wait_for_update",
  });

  const now = options.now ?? Date.now;
  const timeoutMs = options.timeoutMs ?? DEFAULT_WAIT_TIMEOUT_MS;
  const pollIntervalMs = options.pollIntervalMs ?? DEFAULT_POLL_INTERVAL_MS;
  const sleep =
    options.sleep ??
    ((ms, signal) => delay(ms, undefined, signal ? { signal } : undefined));
  const deadline = now() + timeoutMs;
  let lastReason = initial.reason;

  for (;;) {
    options.signal?.throwIfAborted();
    if (options.isReady && (await options.isReady())) {
      return { ready: true, stillUpdating: false, waited: true };
    }
    const state = await inspectWindowsDesktopUpdate(options);
    if (!state.active) {
      return { ready: false, stillUpdating: false, waited: true };
    }
    lastReason = state.reason;
    const remaining = deadline - now();
    if (remaining <= 0) {
      return {
        ready: false,
        reason: lastReason,
        stillUpdating: true,
        waited: true,
      };
    }
    await sleep(Math.min(pollIntervalMs, remaining), options.signal);
  }
}

async function defaultRunPowerShell(command, args, options) {
  return execFileAsync(command, args, {
    encoding: "utf8",
    env: options.env,
    maxBuffer: 256 * 1024,
    timeout: options.timeout,
    windowsHide: true,
  });
}

function parseShutdownRecord(raw) {
  const trimmed = raw.trim();
  try {
    const parsed = JSON.parse(trimmed);
    if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
      const requestedAt =
        typeof parsed.requestedAt === "string" && parsed.requestedAt.length > 0
          ? parsed.requestedAt
          : undefined;
      const parsedTime = requestedAt ? Date.parse(requestedAt) : Number.NaN;
      const installerMutexName =
        typeof parsed.installerMutexName === "string" &&
        SAFE_MUTEX_NAME.test(parsed.installerMutexName)
          ? parsed.installerMutexName
          : undefined;
      return {
        record: {
          force: parsed.force === true,
          ...(installerMutexName ? { installerMutexName } : {}),
          ...(requestedAt ? { requestedAt } : {}),
        },
        ...(Number.isFinite(parsedTime) ? { requestedAtMs: parsedTime } : {}),
      };
    }
  } catch {
    /* Legacy plain-timestamp requests fall back to numeric / mtime parsing. */
  }
  const numericTimestamp = Number(trimmed);
  return {
    record: { force: false },
    ...(Number.isFinite(numericTimestamp) && numericTimestamp > 0
      ? { requestedAtMs: numericTimestamp }
      : {}),
  };
}

function resolveWindowsSystemRoot(env) {
  return (
    env?.SystemRoot?.trim() ||
    env?.SYSTEMROOT?.trim() ||
    env?.WINDIR?.trim() ||
    env?.windir?.trim() ||
    "C:\\Windows"
  );
}
