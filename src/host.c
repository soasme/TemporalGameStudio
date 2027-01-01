/* The module `host`: files, time, and the program's own executable.

   Small Python has no library, and its open() reaches only the working
   directory, so this is the studio's whole view of the system. */
#define _DEFAULT_SOURCE
#define _DARWIN_C_SOURCE
#include "native.h"

#include <dirent.h>
#include <errno.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#ifdef __APPLE__
#include <mach-o/dyld.h>
#endif

static SPYValue *failed(SPYContext *c, const char *path) {
    char why[PATH_MAX + 200];
    snprintf(why, sizeof why, "%s: %s", path, strerror(errno));
    return spy_error(c, "OSError", why);
}

static char *slurp(const char *path, size_t *size) {
    FILE *f = fopen(path, "rb");
    if (!f) return NULL;
    char *data = NULL;
    size_t n = 0, cap = 0, got;
    do {
        if (cap - n < 65536) {
            char *grown = realloc(data, cap = cap ? 2 * cap : 131072);
            if (!grown) { free(data); fclose(f); errno = ENOMEM; return NULL; }
            data = grown;
        }
        got = fread(data + n, 1, cap - n, f);
        n += got;
    } while (got);
    int bad = ferror(f);
    fclose(f);
    if (bad) { free(data); errno = EIO; return NULL; }
    *size = n;
    return data;
}

static int spill(const char *path, const void *data, size_t size) {
    FILE *f = fopen(path, "wb");
    if (!f) return -1;
    int bad = fwrite(data, 1, size, f) != size;
    return fclose(f) || bad ? -1 : 0;
}

FUNCTION(read_) {
    NEEDS(1);
    const char *path = spy_as_string(c, argv[0], NULL);
    if (!path) return NULL;
    size_t size;
    char *data = slurp(path, &size);
    if (!data) return failed(c, path);
    SPYValue *v = spy_bytes(c, data, size);
    free(data);
    return v;
}
FUNCTION(write_) {   /* write(path, str or bytes) */
    NEEDS(2);
    const char *path = spy_as_string(c, argv[0], NULL);
    size_t size;
    const void *data = !path ? NULL : spy_type(argv[1]) == SPY_STRING ? (const void *)spy_as_string(c, argv[1], &size)
                                                                     : (const void *)spy_as_bytes(c, argv[1], &size);
    if (!data) return NULL;
    return spill(path, data, size) ? failed(c, path) : spy_none(c);
}
FUNCTION(exists) {   /* is there a file, not a directory, of this name? */
    NEEDS(1);
    const char *path = spy_as_string(c, argv[0], NULL);
    struct stat st;
    return path ? spy_bool(c, !stat(path, &st) && !S_ISDIR(st.st_mode)) : NULL;
}
FUNCTION(listdir) {   /* the names in a directory, in no order */
    NEEDS(1);
    const char *path = spy_as_string(c, argv[0], NULL);
    if (!path) return NULL;
    DIR *d = opendir(path);
    if (!d) return failed(c, path);
    SPYValue *list = spy_list(c);
    for (struct dirent *e; list && (e = readdir(d));)
        if (strcmp(e->d_name, ".") && strcmp(e->d_name, "..") && append_owned(c, list, spy_string(c, e->d_name, strlen(e->d_name)))) {
            spy_release(list);
            list = NULL;
        }
    closedir(d);
    return list;
}
FUNCTION(mkdir_) {   /* with its parents; one that exists is fine */
    NEEDS(1);
    const char *path = spy_as_string(c, argv[0], NULL);
    if (!path) return NULL;
    char part[PATH_MAX];
    if (strlen(path) >= sizeof part) { errno = ENAMETOOLONG; return failed(c, path); }
    for (size_t i = 1; ; i++) {
        if (path[i - 1] && path[i] != '/' && path[i]) continue;
        memcpy(part, path, i);
        part[i] = 0;
        if (mkdir(part, 0777) && errno != EEXIST && errno != EISDIR) return failed(c, part);
        if (!path[i - 1] || !path[i]) break;
    }
    return spy_none(c);
}
FUNCTION(remove_) {   /* a file, or an empty directory */
    NEEDS(1);
    const char *path = spy_as_string(c, argv[0], NULL);
    if (!path) return NULL;
    return remove(path) ? failed(c, path) : spy_none(c);
}
FUNCTION(tempdir) {
    NEEDS(0);
    const char *t = getenv("TMPDIR");
    char path[PATH_MAX];
    snprintf(path, sizeof path, "%s/tgstudio-XXXXXX", t && *t ? t : "/tmp");
    return mkdtemp(path) ? spy_string(c, path, strlen(path)) : failed(c, path);
}
FUNCTION(data) {   /* the folder for what a program keeps for its user, or "" */
    NEEDS(0);
    const char *x = getenv("XDG_DATA_HOME"), *home = getenv("HOME");
    char path[PATH_MAX] = "";
    if (x && *x) snprintf(path, sizeof path, "%s/tgstudio", x);
    else if (home && *home) snprintf(path, sizeof path, "%s/%s/tgstudio", home,
#ifdef __APPLE__
                                     "Library/Application Support");
#else
                                     ".local/share");
#endif
    return spy_string(c, path, strlen(path));
}
FUNCTION(cwd) {
    NEEDS(0);
    char path[PATH_MAX];
    return getcwd(path, sizeof path) ? spy_string(c, path, strlen(path)) : failed(c, ".");
}
FUNCTION(clock_) {   /* seconds, from no particular time */
    NEEDS(0);
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return spy_float(c, (double)t.tv_sec + (double)t.tv_nsec / 1e9);
}
FUNCTION(cpus) {
    NEEDS(0);
    long n = sysconf(_SC_NPROCESSORS_ONLN);
    return spy_int(c, n > 0 ? n : 1);
}

FUNCTION(display) {   /* is there a screen to open a window on? */
    NEEDS(0);
#ifdef __APPLE__
    return spy_bool(c, 1);
#else
    return spy_bool(c, getenv("DISPLAY") != NULL);
#endif
}

/* A game that `tgstudio build` makes is this executable with the game's files
   in the slot below. Filling a slot, unlike adding to the end, keeps the
   executable well formed, so that macOS can sign it. */
enum { SLOT = 8 << 20, MARK = 16 };
static const char half[] = "TGS game slot";
#if defined(__GNUC__)
__attribute__((used))
#endif
static struct { unsigned char mark[MARK], size[4], data[SLOT]; } slot = {"\1TGS game slot\2", {0}, {0}};

static size_t slot_size(const volatile unsigned char *s) {
    return (size_t)s[0] | (size_t)s[1] << 8 | (size_t)s[2] << 16 | (size_t)s[3] << 24;
}
FUNCTION(payload) {   /* the game packed into this executable: b"" for none */
    NEEDS(0);
    return spy_bytes(c, slot.data, slot_size(slot.size));
}

static int own_path(char *path, size_t size) {
#ifdef __APPLE__
    uint32_t n = (uint32_t)size;
    return _NSGetExecutablePath(path, &n);
#else
    ssize_t n = readlink("/proc/self/exe", path, size - 1);
    if (n < 0) return -1;
    path[n] = 0;
    return 0;
#endif
}
FUNCTION(pack) {   /* pack(path, payload): write a copy of this executable that holds payload */
    NEEDS(2);
    const char *path = spy_as_string(c, argv[0], NULL);
    size_t n, size;
    const unsigned char *data = path ? spy_as_bytes(c, argv[1], &n) : NULL;
    if (!data) return NULL;
    if (n > SLOT) return spy_error(c, "ValueError", "the game's files are too big: an executable has room for 8 MB");
    char self[PATH_MAX];
    if (own_path(self, sizeof self)) return failed(c, "this executable");
    char *exe = slurp(self, &size);
    if (!exe) return failed(c, self);
    size_t at = 0;
    for (size_t i = 0; !at && i + sizeof slot <= size; i++)
        if (exe[i] == 1 && !memcmp(exe + i + 1, half, sizeof half - 1) && exe[i + sizeof half] == 2) at = i;
    if (!at) { free(exe); return spy_error(c, "RuntimeError", "this executable has no slot for a game"); }
    for (int i = 0; i < 4; i++) exe[at + MARK + (size_t)i] = (char)(n >> 8 * i & 255);
    memcpy(exe + at + MARK + 4, data, n);
    unlink(path);   /* never write into an executable that may be running */
    int bad = spill(path, exe, size) || chmod(path, 0755);
    free(exe);
    if (bad) return failed(c, path);
#ifdef __APPLE__
    pid_t child = fork();
    if (!child) { execl("/usr/bin/codesign", "codesign", "--force", "--sign", "-", path, (char *)NULL); _exit(127); }
    int status = -1;
    if (child < 0 || waitpid(child, &status, 0) < 0 || status) return spy_error(c, "RuntimeError", "codesign failed");
#endif
    return spy_none(c);
}

static const Function functions[] = {
    {"read", read_}, {"write", write_}, {"exists", exists}, {"listdir", listdir}, {"mkdir", mkdir_}, {"remove", remove_},
    {"tempdir", tempdir}, {"cwd", cwd}, {"data", data}, {"clock", clock_}, {"cpus", cpus}, {"display", display}, {"payload", payload}, {"pack", pack},
};
SPY_MODULE int spy_init_host(SPYContext *c, SPYValue *module) {
    return define_all(c, module, functions, sizeof functions / sizeof *functions, NULL, 0);
}
