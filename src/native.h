/* What the C modules share: defining functions for Python to call. */
#ifndef NATIVE_H
#define NATIVE_H
#include "spy-module.h"
#include <stdlib.h>
#include <string.h>

#define FUNCTION(name) \
    static SPYValue *name(SPYContext *c, size_t argc, SPYValue *const *argv, SPYValue *kw, void *closure)
#define NEEDS(n) \
    do { (void)closure; if (kw || argc != (n)) return spy_error(c, "TypeError", "wrong number of arguments"); } while (0)

#define STRING(var, i) const char *var = spy_as_string(c, argv[i], NULL); if (!var) return NULL
#define INT(var, i) int64_t var; if (spy_as_int(c, argv[i], &var)) return NULL

typedef struct { const char *name; SPYNativeKeywords fn; } Function;
typedef struct { const char *name; int value; } Constant;

static inline int set_owned(SPYContext *c, SPYValue *module, const char *name, SPYValue *v) {
    int status = !v || spy_set_attr(c, module, name, v);
    spy_release(v);
    return status ? -1 : 0;
}
static inline int define_all(SPYContext *c, SPYValue *module, const Function *f, size_t nf, const Constant *k, size_t nk) {
    for (size_t i = 0; i < nf; i++)
        if (set_owned(c, module, f[i].name, spy_native(c, f[i].name, f[i].fn, NULL, NULL))) return -1;
    for (size_t i = 0; i < nk; i++)
        if (set_owned(c, module, k[i].name, spy_int(c, k[i].value))) return -1;
    return 0;
}
/* Adds v, which it takes over, to a list. */
static inline int append_owned(SPYContext *c, SPYValue *list, SPYValue *v) {
    int status = !v || spy_list_append(c, list, v);
    spy_release(v);
    return status ? -1 : 0;
}
#endif
