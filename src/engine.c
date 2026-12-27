/* The module `engine`: manyan, which runs and checks the specs (manyan.h).

   Python builds the root module of a game with the IR (new, name, op, ...),
   loads it (explore), and steps it (initial, next, eval). A node of the IR is
   an int. Values of TLA+ are as studio/values.py describes them. */
#define _DEFAULT_SOURCE
#define _DARWIN_C_SOURCE
#include "native.h"

#include <manyan.h>
#include <stdio.h>
#include <unistd.h>

int manyan_std_init(void);

static ManyanIR *ir;   /* the model being built */

/* --- arguments */

typedef struct { size_t n; ManyanNode *nodes; const char **names; SPYValue **held; } List;

static void list_free(List *l) {
    for (size_t i = 0; l->held && i < l->n; i++) spy_release(l->held[i]);
    free(l->nodes), free(l->names), free(l->held);
}
/* A sequence of nodes, or with `strings` of names, which it keeps alive. */
static int list_from(SPYContext *c, SPYValue *seq, int strings, List *l) {
    *l = (List){0};
    size_t cap = 0;
    SPYValue *it = spy_iter(c, seq), *v;
    int bad = !it;
    while (!bad && (v = spy_next(c, it))) {
        if (l->n == cap) {
            cap = cap ? 2 * cap : 8;
            l->nodes = realloc(l->nodes, cap * sizeof *l->nodes);
            l->names = realloc(l->names, cap * sizeof *l->names);
            l->held = realloc(l->held, cap * sizeof *l->held);
            if (!l->nodes || !l->names || !l->held) abort();
        }
        int64_t node = 0;
        l->names[l->n] = NULL;
        bad = strings ? !(l->names[l->n] = spy_as_string(c, v, NULL)) : spy_as_int(c, v, &node);
        l->nodes[l->n] = (ManyanNode)node;
        l->held[l->n++] = v;
    }
    spy_release(it);
    if (bad || spy_error_type(c)[0]) { list_free(l); return -1; }
    return 0;
}

static SPYValue *node(SPYContext *c, ManyanNode n) {
    if (n) return spy_int(c, n);
    const char *why = ir ? manyan_ir_error(ir) : "there is no model";
    return spy_error(c, "RuntimeError", why ? why : "a node could not be made");
}
#define NODES(var, i) List var; if (list_from(c, argv[i], 0, &var)) return NULL

/* --- building a model */

FUNCTION(new_) {
    NEEDS(0);
    static int ready;
    if (!ready && manyan_std_init()) return spy_error(c, "MemoryError", "manyan");
    ready = 1;
    manyan_ir_free(ir);
    ir = manyan_ir_new(MANYAN_IR_VERSION);
    return ir ? spy_none(c) : spy_error(c, "MemoryError", "manyan");
}
FUNCTION(module_) { NEEDS(1); STRING(n, 0); return node(c, manyan_ir_module(ir, n)); }
FUNCTION(extends) { NEEDS(1); STRING(n, 0); return node(c, manyan_ir_extends(ir, n)); }
FUNCTION(variable) { NEEDS(1); STRING(n, 0); return node(c, manyan_ir_add(ir, manyan_ir_variable(ir, n), 0)); }
FUNCTION(define) {   /* define(name, parameter names, body) */
    NEEDS(3);
    STRING(n, 0);
    INT(body, 2);
    List ps;
    if (list_from(c, argv[1], 1, &ps)) return NULL;
    for (size_t i = 0; i < ps.n; i++) ps.nodes[i] = manyan_ir_param(ir, ps.names[i], 0);
    ManyanNode d = manyan_ir_add(ir, manyan_ir_define(ir, n, ps.n, ps.nodes, (ManyanNode)body), 0);
    list_free(&ps);
    return node(c, d);
}
FUNCTION(boolean) { NEEDS(1); int t = spy_truth(c, argv[0]); return t < 0 ? NULL : node(c, manyan_ir_bool(ir, t)); }
FUNCTION(integer) { NEEDS(1); INT(n, 0); return node(c, manyan_ir_int(ir, n)); }
FUNCTION(string) {
    NEEDS(1);
    size_t size;
    const char *s = spy_as_string(c, argv[0], &size);
    return s ? node(c, manyan_ir_string(ir, s, size)) : NULL;
}
FUNCTION(name) { NEEDS(1); STRING(n, 0); return node(c, manyan_ir_name(ir, n)); }
FUNCTION(model_value) { NEEDS(1); STRING(n, 0); return node(c, manyan_ir_model_value(ir, n)); }
FUNCTION(field) { NEEDS(2); INT(r, 0); STRING(f, 1); return node(c, manyan_ir_field(ir, (ManyanNode)r, f)); }
FUNCTION(if_) {
    NEEDS(3);
    INT(p, 0); INT(a, 1); INT(b, 2);
    return node(c, manyan_ir_if(ir, (ManyanNode)p, (ManyanNode)a, (ManyanNode)b));
}
FUNCTION(call) {   /* call(operator, arguments) */
    NEEDS(2);
    STRING(n, 0);
    NODES(xs, 1);
    ManyanNode r = manyan_ir_call(ir, n, xs.n, xs.nodes);
    list_free(&xs);
    return node(c, r);
}
FUNCTION(op) {   /* op(EQ, parts) */
    NEEDS(2);
    INT(o, 0);
    NODES(xs, 1);
    ManyanNode r = manyan_ir_op(ir, (ManyanOp)o, xs.n, xs.nodes);
    list_free(&xs);
    return node(c, r);
}
FUNCTION(record) {   /* record(field names, values) */
    NEEDS(2);
    List fs;
    if (list_from(c, argv[0], 1, &fs)) return NULL;
    List xs;
    if (list_from(c, argv[1], 0, &xs)) { list_free(&fs); return NULL; }
    ManyanNode r = fs.n == xs.n ? manyan_ir_record(ir, fs.n, fs.names, xs.nodes) : 0;
    list_free(&fs), list_free(&xs);
    return node(c, r);
}
FUNCTION(model) { NEEDS(2); INT(what, 0); STRING(n, 1); return node(c, manyan_ir_model(ir, (ManyanModel)what, n)); }
FUNCTION(assign) { NEEDS(2); STRING(k, 0); INT(v, 1); return node(c, manyan_ir_assign(ir, k, (ManyanNode)v)); }
FUNCTION(replace) { NEEDS(2); STRING(k, 0); STRING(d, 1); return node(c, manyan_ir_replace(ir, k, d)); }

/* --- values */

typedef struct { SPYContext *c; const char *s; int lists; } Json;   /* `lists`: see function() */

static void space(Json *j) { while (*j->s && strchr(" \t\r\n", *j->s)) j->s++; }
static SPYValue *malformed(Json *j) { return spy_error(j->c, "ValueError", "malformed JSON"); }

static unsigned hex4(const char *s) {
    unsigned n = 0;
    for (int i = 0; i < 4; i++) {
        const char *digits = "0123456789abcdef", *d = s[i] ? strchr(digits, s[i] | 32) : NULL;
        if (!d) return 0x110000;
        n = 16 * n + (unsigned)(d - digits);
    }
    return n;
}
static SPYValue *json_string(Json *j) {
    const char *end = ++j->s;
    while (*end && *end != '"') end += *end == '\\' && end[1] ? 2 : 1;
    if (!*end) return malformed(j);
    char *out = malloc((size_t)(end - j->s) + 1), *o = out;
    if (!out) return spy_error(j->c, "MemoryError", "JSON");
    while (j->s < end) {
        if (*j->s != '\\') { *o++ = *j->s++; continue; }
        const char *from = "nrtbf", *to = "\n\r\t\b\f", *e = strchr(from, *++j->s);
        if (*j->s == 'u') {
            unsigned u = hex4(j->s + 1);
            j->s += 5;
            if (u >= 0xd800 && u < 0xdc00 && j->s[0] == '\\' && j->s[1] == 'u') {
                u = 0x10000 + ((u - 0xd800) << 10) + (hex4(j->s + 2) - 0xdc00);
                j->s += 6;
            }
            if (u >= 0x110000) { free(out); return malformed(j); }
            if (u < 0x80) *o++ = (char)u;
            else {
                int more = u < 0x800 ? 1 : u < 0x10000 ? 2 : 3;
                *o++ = (char)((0xff00 >> (more + 1) & 0xff) | u >> 6 * more);
                while (more--) *o++ = (char)(0x80 | (u >> 6 * more & 0x3f));
            }
            continue;
        }
        *o++ = e ? to[e - from] : *j->s;
        j->s++;
    }
    j->s = end + 1;
    SPYValue *v = spy_string(j->c, out, (size_t)(o - out));
    free(out);
    return v;
}
static SPYValue *json(Json *j);
static int next_is(Json *j, char ch) { space(j); return *j->s == ch && j->s++; }
static SPYValue *tagged(SPYContext *c, const char *tag, SPYValue *v);
/* What follows {"#map": , which is a list if its keys are 1..n, as that is a sequence to TLA+ though manyan writes it as
   pairs, and {"#map": [[key, value], ...]} if they are not. A frame has many, and Python would be slow at it. */
static SPYValue *function(Json *j) {
    SPYContext *c = j->c;
    typedef struct { SPYValue *key, *value; long long n; } Pair;
    Pair *all = NULL, *more;
    size_t n = 0, room = 0;
    int good = next_is(j, '['), numbers = 1;
    if (good && !next_is(j, ']')) do {
        if (n == room) {
            if (!(more = realloc(all, (room = room ? 2 * room : 16) * sizeof *all))) { spy_error(c, "MemoryError", "JSON"); good = 0; break; }
            all = more;
        }
        Pair *p = &all[n];
        *p = (Pair){NULL, NULL, 0};
        if (!(good = next_is(j, '['))) break;
        n++;
        space(j);
        if (*j->s >= '0' && *j->s <= '9') p->n = strtoll(j->s, NULL, 10); else numbers = 0;
        good = (p->key = json(j)) && next_is(j, ',') && (p->value = json(j)) && next_is(j, ']');
    } while (good && next_is(j, ','));
    if (good && n) good = next_is(j, ']');
    good = good && next_is(j, '}');
    SPYValue *out = good ? spy_list(c) : NULL;
    size_t *at = good && numbers && n ? calloc(n, sizeof *at) : NULL;   /* which pair has each of 1..n */
    for (size_t i = 0; at && i < n; i++)
        if (all[i].n < 1 || all[i].n > (long long)n || at[all[i].n - 1]) { free(at); at = NULL; }
        else at[all[i].n - 1] = i + 1;
    int bad = !out;
    for (size_t i = 0; !bad && i < n; i++) {
        if (at) { bad = spy_list_append(c, out, all[at[i] - 1].value); continue; }
        SPYValue *pair = spy_list(c);
        bad = !pair || spy_list_append(c, pair, all[i].key) || spy_list_append(c, pair, all[i].value) || spy_list_append(c, out, pair);
        spy_release(pair);
    }
    if (bad) { spy_release(out); out = NULL; }
    else if (!at && n) out = tagged(c, "#map", out);
    for (size_t i = 0; i < n; i++) spy_release(all[i].key), spy_release(all[i].value);
    free(at), free(all);
    return out || spy_error_type(c)[0] ? out : malformed(j);
}
static SPYValue *json(Json *j) {
    SPYContext *c = j->c;
    space(j);
    if (*j->s == '"') return json_string(j);
    if (j->lists && !strncmp(j->s, "{\"#map\":", 8)) {
        j->s += 8;
        return function(j);
    }
    if (*j->s == '[' || *j->s == '{') {
        int list = *j->s++ == '[';
        SPYValue *all = list ? spy_list(c) : spy_dict(c);
        space(j);
        if (*j->s == (list ? ']' : '}')) { j->s++; return all; }
        while (all) {
            SPYValue *k = NULL, *v = NULL;
            int bad = 0;
            if (!list) {
                space(j);
                bad = *j->s != '"' || !(k = json_string(j));
                if (!bad) { space(j); bad = *j->s++ != ':'; }
            }
            bad = bad || !(v = json(j)) || (list ? spy_list_append(c, all, v) : spy_set_item(c, all, k, v));
            spy_release(k), spy_release(v);
            if (!bad) {
                space(j);
                if (*j->s == ',') { j->s++; continue; }
                if (*j->s == (list ? ']' : '}')) { j->s++; return all; }
            }
            spy_release(all);
            all = NULL;
        }
        return spy_error_type(c)[0] ? NULL : malformed(j);
    }
    if (!strncmp(j->s, "true", 4)) return j->s += 4, spy_bool(c, 1);
    if (!strncmp(j->s, "false", 5)) return j->s += 5, spy_bool(c, 0);
    if (!strncmp(j->s, "null", 4)) return j->s += 4, spy_none(c);
    char *end;
    long long n = strtoll(j->s, &end, 10);
    if (end == j->s) return malformed(j);
    j->s = end;
    return spy_int(c, n);
}
FUNCTION(parse) { NEEDS(1); STRING(s, 0); return json(&(Json){c, s, 0}); }

/* {tag: v}, taking over v */
static SPYValue *tagged(SPYContext *c, const char *tag, SPYValue *v) {
    SPYValue *d = v ? spy_dict(c) : NULL, *k = d ? spy_string(c, tag, strlen(tag)) : NULL;
    int bad = !k || spy_set_item(c, d, k, v);
    spy_release(k), spy_release(v);
    if (!bad) return d;
    spy_release(d);
    return NULL;
}
static SPYValue *value(SPYContext *c, ManyanValue *v) {
    size_t n;
    switch (manyan_kind(v)) {
    case MANYAN_BOOL: return spy_bool(c, manyan_is_true(v));
    case MANYAN_INT: return spy_int(c, manyan_int_value(v));
    case MANYAN_STRING: { const char *s = manyan_string_value(v, &n); return spy_string(c, s, n); }
    case MANYAN_TUPLE: {
        SPYValue *l = spy_list(c);
        for (size_t i = 0; l && i < manyan_size(v); i++)
            if (append_owned(c, l, value(c, manyan_value(v, i)))) { spy_release(l); l = NULL; }
        return l;
    }
    case MANYAN_FUNCTION: {
        int names = 1;
        for (size_t i = 0; i < manyan_size(v); i++) names = names && manyan_kind(manyan_key(v, i)) == MANYAN_STRING;
        SPYValue *all = names ? spy_dict(c) : spy_list(c);
        for (size_t i = 0; all && i < manyan_size(v); i++) {
            SPYValue *k = value(c, manyan_key(v, i)), *x = value(c, manyan_value(v, i));
            int bad = !k || !x;
            if (!bad && names) bad = spy_set_item(c, all, k, x);
            else if (!bad) {
                SPYValue *pair = spy_list(c);
                bad = !pair || spy_list_append(c, pair, k) || spy_list_append(c, pair, x) || spy_list_append(c, all, pair);
                spy_release(pair);
            }
            spy_release(k), spy_release(x);
            if (bad) { spy_release(all); all = NULL; }
        }
        return names ? all : tagged(c, "#map", all);
    }
    case MANYAN_SET: {
        ManyanValue *e = manyan_elements(v);
        if (!e) break;
        SPYValue *l = spy_list(c);
        for (size_t i = 0; l && i < manyan_size(e); i++)
            if (append_owned(c, l, value(c, manyan_element(e, i)))) { spy_release(l); l = NULL; }
        return tagged(c, "#set", l);
    }
    default: break;
    }
    const char *s = manyan_print(v);
    return tagged(c, "#tla", spy_string(c, s, strlen(s)));
}

/* --- running and checking */

FUNCTION(provide) {   /* provide(name, text): a module for any spec to extend */
    NEEDS(2);
    STRING(n, 0);
    STRING(text, 1);
    char *kept = strdup(n), *body = strdup(text);   /* manyan keeps both */
    return !kept || !body || manyan_module(kept, body) ? spy_error(c, "MemoryError", "manyan") : spy_none(c);
}

/* What f prints, which the library prints to the process's own output. */
static char *printed(int (*f)(const ManyanOptions *), const ManyanOptions *o, int *status) {
    fflush(stdout), fflush(stderr);
    FILE *t = tmpfile();
    if (!t) { *status = f(o); return NULL; }
    int out = dup(1), err = dup(2);
    dup2(fileno(t), 1), dup2(fileno(t), 2);
    *status = f(o);
    fflush(stdout), fflush(stderr);
    dup2(out, 1), dup2(err, 2);
    close(out), close(err);
    long n = ftell(t) < 0 ? 0 : (fseek(t, 0, SEEK_END), ftell(t));
    rewind(t);
    char *text = calloc((size_t)n + 1, 1);
    if (text) text[fread(text, 1, (size_t)n, t)] = 0;
    fclose(t);
    return text;
}
static int explore_model(const ManyanOptions *o) { return manyan_explore_ir(ir, o); }

static const char *library_option(const char *folder, char *buffer, size_t size) {
    snprintf(buffer, size, "TLA-Library=%s", folder);
    return buffer;
}
FUNCTION(explore) {   /* explore(folder of the spec): load the model. "" or what is wrong with it */
    NEEDS(1);
    STRING(folder, 0);
    char option[4200];
    const char *properties[] = {library_option(folder, option, sizeof option), NULL};
    ManyanOptions o = {.properties = properties};
    int status;
    char *text = printed(explore_model, &o, &status);
    SPYValue *v = spy_string(c, status && text ? text : "", status && text ? strlen(text) : 0);
    if (status && (!text || !*text)) { spy_release(v); v = spy_error(c, "RuntimeError", "manyan could not load the model"); }
    free(text);
    return v;
}
static SPYValue *answer(SPYContext *c, const char *s, int lists) {
    if (!s) return spy_error(c, "RuntimeError", "manyan has no model loaded");
    return json(&(Json){c, s, lists});
}
FUNCTION(initial) { NEEDS(0); return answer(c, manyan_initial(), 0); }
FUNCTION(next) { NEEDS(1); INT(id, 0); return answer(c, manyan_next((long)id), 0); }
FUNCTION(eval) { NEEDS(2); INT(id, 0); STRING(e, 1); return answer(c, manyan_eval((long)id, e), 1); }   /* with lists for sequences */

/* (exit status, [state], [violated]) */
static SPYValue *found(SPYContext *c, int status, const ManyanResult *r) {
    SPYValue *parts[] = {spy_int(c, status), spy_list(c), spy_list(c)};
    int bad = !parts[0] || !parts[1] || !parts[2];
    for (size_t i = 0; !bad && i < r->length; i++) bad = append_owned(c, parts[1], value(c, r->states[i]));
    for (size_t i = 0; !bad && r->violated && r->violated[i]; i++)
        bad = append_owned(c, parts[2], spy_string(c, r->violated[i], strlen(r->violated[i])));
    SPYValue *all = bad ? NULL : spy_tuple(c, 3, parts);
    for (int i = 0; i < 3; i++) spy_release(parts[i]);
    return all;
}
FUNCTION(where) {   /* where(): the place in the specs of the last error, (module, line, column, end line, end column), or None */
    NEEDS(0);
    ManyanLocation at = manyan_error_at();
    if (!at.module || !at.line) return spy_none(c);
    SPYValue *parts[] = {spy_string(c, at.module, strlen(at.module)), spy_int(c, at.line), spy_int(c, at.col),
                         spy_int(c, at.end_line), spy_int(c, at.end_col)};
    SPYValue *all = spy_tuple(c, 5, parts);
    for (int i = 0; i < 5; i++) spy_release(parts[i]);
    return all;
}
FUNCTION(report) {   /* report(spec, cfg, seconds): check, and give (exit status, the report) */
    NEEDS(3);
    STRING(spec, 0);
    STRING(cfg, 1);
    INT(seconds, 2);
    ManyanOptions o = {.spec = spec, .config = cfg, .no_te_spec = 1, .timeout = (double)seconds};
    int status;
    char *text = printed(manyan_check, &o, &status);
    SPYValue *parts[] = {spy_int(c, status), spy_string(c, text ? text : "", text ? strlen(text) : 0)};
    SPYValue *all = parts[0] && parts[1] ? spy_tuple(c, 2, parts) : NULL;
    spy_release(parts[0]), spy_release(parts[1]);
    free(text);
    return all;
}
FUNCTION(check) {   /* check(spec, cfg, workers) -> (exit status, [state], [violated]); prints the report */
    NEEDS(3);
    STRING(spec, 0);
    STRING(cfg, 1);
    INT(workers, 2);
    ManyanResult r = {0};
    ManyanOptions o = {.spec = spec, .config = cfg, .workers = (int)workers, .no_te_spec = 1, .result = &r};
    int status = manyan_check(&o);
    fflush(stdout);
    return found(c, status, &r);
}

static int check_model(const ManyanOptions *o) { return manyan_check_ir(ir, o); }

/* search(folder, seconds, workers, file, seed): check the model built. ((status, states, violated), what it printed)
   With a file, not "", the graph of the states goes there. */
FUNCTION(search) {
    NEEDS(5);
    INT(seed, 4);   /* of random sets, in a spec that makes its levels */
    STRING(dump, 3);
    STRING(folder, 0);
    INT(seconds, 1);
    INT(workers, 2);
    char option[4200];
    const char *properties[] = {library_option(folder, option, sizeof option), NULL};
    ManyanResult r = {0};
    ManyanOptions o = {.properties = properties, .workers = (int)workers, .timeout = (double)seconds, .no_te_spec = 1, .result = &r, .seed = seed, .seed_given = seed != 0,
                       .dump = *dump ? dump : NULL};
    int status;
    char *text = printed(check_model, &o, &status);
    SPYValue *parts[] = {found(c, status, &r), spy_string(c, text ? text : "", text ? strlen(text) : 0)};
    SPYValue *all = parts[0] && parts[1] ? spy_tuple(c, 2, parts) : NULL;
    spy_release(parts[0]), spy_release(parts[1]);
    free(text);
    return all;
}

static const Function functions[] = {
    {"new", new_}, {"module", module_}, {"extends", extends}, {"variable", variable}, {"define", define},
    {"boolean", boolean}, {"integer", integer}, {"string", string}, {"name", name}, {"model_value", model_value},
    {"field", field}, {"if_", if_}, {"call", call}, {"op", op}, {"record", record}, {"model", model},
    {"assign", assign}, {"replace", replace}, {"parse", parse}, {"provide", provide}, {"explore", explore},
    {"initial", initial}, {"next", next}, {"eval", eval}, {"check", check}, {"search", search}, {"where", where}, {"report", report},
};
static const Constant constants[] = {
    {"AND", MANYAN_OP_AND}, {"AND_LIST", MANYAN_OP_AND_LIST}, {"OR_LIST", MANYAN_OP_OR_LIST}, {"EQ", MANYAN_OP_EQ},
    {"CAP", MANYAN_OP_CAP}, {"SUBSETEQ", MANYAN_OP_SUBSETEQ}, {"PRIME", MANYAN_OP_PRIME}, {"NOT", MANYAN_OP_NOT},
    {"SET_ENUM", MANYAN_OP_SET_ENUM}, {"TUPLE", MANYAN_OP_TUPLE},
    {"INIT", MANYAN_MODEL_INIT}, {"NEXT", MANYAN_MODEL_NEXT}, {"INVARIANT", MANYAN_MODEL_INVARIANT},
    {"VIEW", MANYAN_MODEL_VIEW}, {"CONSTRAINT", MANYAN_MODEL_CONSTRAINT}, {"CHECK_DEADLOCK", MANYAN_MODEL_CHECK_DEADLOCK},
};
SPY_MODULE int spy_init_engine(SPYContext *c, SPYValue *module) {
    return define_all(c, module, functions, sizeof functions / sizeof *functions, constants, sizeof constants / sizeof *constants);
}
