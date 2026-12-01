#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <spawn.h>
#include <stdlib.h>
#include <sys/event.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

extern char **environ;

// The application owns the write end. Its exit closes the pipe in the kernel,
// even when the application cannot run any shutdown code.
static const int lifetime = STDERR_FILENO;

static int spawn_server(pid_t *server, char **arguments) {
    posix_spawn_file_actions_t actions;
    if (posix_spawn_file_actions_init(&actions) != 0) return -1;
    posix_spawnattr_t attributes;
    if (posix_spawnattr_init(&attributes) != 0) {
        posix_spawn_file_actions_destroy(&actions);
        return -1;
    }

    int result = posix_spawnattr_setflags(&attributes, POSIX_SPAWN_SETPGROUP);
    if (result == 0) result = posix_spawnattr_setpgroup(&attributes, 0);
    if (result == 0) result = posix_spawn_file_actions_addopen(&actions, lifetime, "/dev/null", O_WRONLY, 0);
    if (result == 0) result = posix_spawn(server, arguments[0], &actions, &attributes, arguments, environ);
    posix_spawnattr_destroy(&attributes);
    posix_spawn_file_actions_destroy(&actions);
    return result;
}

int main(int argc, char **argv) {
    if (argc < 2) return EXIT_FAILURE;
    struct pollfd owner = {.fd = lifetime, .events = POLLIN};
    if (poll(&owner, 1, 0) != 0) return EXIT_FAILURE;

    int queue = kqueue();
    if (queue == -1 || fcntl(queue, F_SETFD, FD_CLOEXEC) == -1) return EXIT_FAILURE;
    struct kevent event;
    EV_SET(&event, lifetime, EVFILT_READ, EV_ADD, 0, 0, NULL);
    if (kevent(queue, &event, 1, NULL, 0, NULL) == -1) return EXIT_FAILURE;

    // Keep the group leader unreaped until cleanup so its process group ID
    // cannot be recycled while we are sending signals.
    if (signal(SIGCHLD, SIG_DFL) == SIG_ERR) return EXIT_FAILURE;
    pid_t server;
    if (spawn_server(&server, argv + 1) != 0) return EXIT_FAILURE;
    close(STDIN_FILENO);
    close(STDOUT_FILENO);

    EV_SET(&event, (uintptr_t)server, EVFILT_PROC, EV_ADD, NOTE_EXIT, 0, NULL);
    if (kevent(queue, &event, 1, NULL, 0, NULL) == 0) {
        while (kevent(queue, NULL, 0, &event, 1, NULL) == -1 && errno == EINTR) {}
    }
    kill(-server, SIGTERM);
    struct timespec grace = {.tv_nsec = 250000000};
    while (nanosleep(&grace, &grace) == -1 && errno == EINTR) {}
    kill(-server, SIGKILL);
    while (waitpid(server, NULL, 0) == -1 && errno == EINTR) {}
    return EXIT_SUCCESS;
}
