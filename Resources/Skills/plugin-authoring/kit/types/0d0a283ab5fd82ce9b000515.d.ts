import { type McpSourceError } from "../mcp-error";
export type PluginTransportResult<T> = {
    ok: true;
    value: T;
} | {
    ok: false;
    error: McpSourceError;
};
/** Decode in the renderer, after Electron contextBridge has cloned plain data.
 * Throwing from preload would lose the source Error's custom properties again. */
export declare function unwrapPluginResult<T>(result: Promise<PluginTransportResult<T>>): Promise<T>;
