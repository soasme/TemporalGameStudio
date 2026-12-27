/* graph: what the state graph of a game says about it, from the file that manyan writes of one.

   A trap is a state from which the goal can never be reached, whatever the player does and
   however the dice fall. A goal state is one whose label says `studio = TRUE`. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "native.h"

typedef struct { int64_t id; long at; int32_t depth, from; char goal, start, moves, wins; } Node;
typedef struct { int32_t a, b; } Edge;
typedef struct {
    Node *nodes; int32_t n, room;
    Edge *edges; size_t e, eroom;
    int32_t *slots; size_t size;   /* 1 + the node of an id, by its hash; 0 where there is none */
    int failed;
} Graph;

static int32_t node(Graph *g, int64_t id) {
    if (g->n * 2 >= (int64_t)g->size) {
        size_t size = g->size ? g->size * 2 : 1 << 12;
        int32_t *slots = calloc(size, sizeof *slots);
        if (!slots) { g->failed = 1; return 0; }
        for (int32_t i = 0; i < g->n; i++) {
            size_t h = (size_t)((uint64_t)g->nodes[i].id * 0x9E3779B97F4A7C15u) & (size - 1);
            while (slots[h]) h = (h + 1) & (size - 1);
            slots[h] = i + 1;
        }
        free(g->slots);
        g->slots = slots, g->size = size;
    }
    size_t h = (size_t)((uint64_t)id * 0x9E3779B97F4A7C15u) & (g->size - 1);
    while (g->slots[h]) {
        if (g->nodes[g->slots[h] - 1].id == id) return g->slots[h] - 1;
        h = (h + 1) & (g->size - 1);
    }
    if (g->n == g->room) {
        int32_t room = g->room ? g->room * 2 : 1 << 12;
        Node *nodes = realloc(g->nodes, (size_t)room * sizeof *nodes);
        if (!nodes) { g->failed = 1; return 0; }
        g->nodes = nodes, g->room = room;
    }
    g->nodes[g->n] = (Node){.id = id, .at = -1, .depth = -1, .from = -1};
    g->slots[h] = g->n + 1;
    return g->n++;
}

/* `ID [label="..."` is a state, and `ID -> ID` a step. */
static void read_graph(Graph *g, FILE *f) {
    char *line = NULL;
    size_t room = 0;
    for (long at = 0; !g->failed && getline(&line, &room, f) > 0; at = ftell(f)) {
        char *end;
        long long id = strtoll(line, &end, 10);
        if (end == line) continue;
        int32_t a = node(g, id);
        if (!strncmp(end, " -> ", 4)) {
            int32_t b = node(g, strtoll(end + 4, NULL, 10));
            if (a == b) continue;
            if (g->e == g->eroom) {
                g->eroom = g->eroom ? g->eroom * 2 : 1 << 14;
                Edge *edges = realloc(g->edges, g->eroom * sizeof *edges);
                if (!edges) { g->failed = 1; break; }
                g->edges = edges;
            }
            g->edges[g->e++] = (Edge){a, b};
            g->nodes[a].moves = 1;
        } else if (!strncmp(end, " [label=\"", 9)) {
            g->nodes[a].at = at;
            g->nodes[a].goal = strstr(line, "studio = TRUE") != NULL;
            g->nodes[a].start = strstr(line, "style = filled") != NULL;
        }
    }
    free(line);
}

/* first[i]..first[i + 1] are the steps out of i in to[]; or into it, backwards. */
static int by_node(const Graph *g, int backwards, size_t **first, int32_t **to) {
    *first = calloc((size_t)g->n + 2, sizeof **first), *to = malloc((g->e + 1) * sizeof **to);
    if (!*first || !*to) return -1;
    for (size_t i = 0; i < g->e; i++) (*first)[(backwards ? g->edges[i].b : g->edges[i].a) + 2]++;
    for (int32_t i = 0; i < g->n; i++) (*first)[i + 2] += (*first)[i + 1];
    for (size_t i = 0; i < g->e; i++)
        (*to)[(*first)[(backwards ? g->edges[i].b : g->edges[i].a) + 1]++] = backwards ? g->edges[i].a : g->edges[i].b;
    return 0;
}

/* The label of a node, unquoted. */
static SPYValue *label(SPYContext *c, const Graph *g, FILE *f, int32_t i) {
    char *line = NULL, *out;
    size_t room = 0;
    if (g->nodes[i].at < 0 || fseek(f, g->nodes[i].at, SEEK_SET) || getline(&line, &room, f) <= 0 || !(out = strstr(line, "label=\""))) {
        free(line);
        return spy_error(c, "RuntimeError", "a state without a label");
    }
    char *to = out += 7, *from = out;
    for (; *from && *from != '"'; from++) {
        if (*from == '\\' && from[1]) from++, *to++ = *from == 'n' ? '\n' : *from;
        else *to++ = *from;
    }
    SPYValue *v = spy_string(c, out, (size_t)(to - out));
    free(line);
    return v;
}
/* The labels of the states on a shortest way to i, from a start. */
static SPYValue *way(SPYContext *c, const Graph *g, FILE *f, int32_t i) {
    if (i < 0) return spy_none(c);
    int32_t n = g->nodes[i].depth + 1, *path = malloc((size_t)n * sizeof *path);
    SPYValue *list = spy_list(c);
    if (!path || !list) { free(path); return list; }
    for (int32_t k = n; k-- > 0; i = g->nodes[i].from) path[k] = i;
    for (int32_t k = 0; k < n; k++) {
        SPYValue *v = label(c, g, f, path[k]);
        if (append_owned(c, list, v)) { spy_release(list), list = NULL; break; }
    }
    free(path);
    return list;
}

FUNCTION(survey) {   /* survey(file) -> (states, starts, steps, deepest, goals, soonest goal, traps, way to one, ends, way to one) */
    NEEDS(1);
    STRING(path, 0);
    FILE *f = fopen(path, "r");
    if (!f) return spy_error(c, "OSError", path);
    Graph g = {0};
    read_graph(&g, f);
    size_t *out = NULL, *in = NULL;
    int32_t *to = NULL, *of = NULL, *queue = malloc(((size_t)g.n + 1) * sizeof *queue);
    SPYValue *answer = NULL;
    if (g.failed || !queue || by_node(&g, 0, &out, &to) || by_node(&g, 1, &in, &of)) {
        spy_error(c, "MemoryError", "the graph of states");
        goto done;
    }
    size_t steps = 0;   /* that lead somewhere else, however many keys do the same */
    for (int32_t i = 0; i < g.n; i++) {
        for (size_t k = out[i]; k < out[i + 1]; k++)
            if (g.nodes[to[k]].from != i) g.nodes[to[k]].from = i, steps++;
    }
    for (int32_t i = 0; i < g.n; i++) g.nodes[i].from = -1;
    int32_t head = 0, tail = 0, starts = 0, deepest = 0, goals = 0, soonest = -1, traps = 0, trap = -1, ends = 0, end = -1;
    for (int32_t i = 0; i < g.n; i++)
        if (g.nodes[i].start) starts++, g.nodes[i].depth = 0, queue[tail++] = i;
    while (head < tail) {
        int32_t i = queue[head++];
        deepest = g.nodes[i].depth;
        for (size_t k = out[i]; k < out[i + 1]; k++)
            if (g.nodes[to[k]].depth < 0) g.nodes[to[k]].depth = g.nodes[i].depth + 1, g.nodes[to[k]].from = i, queue[tail++] = to[k];
    }
    int32_t reached = tail;
    for (int32_t k = 0; k < reached; k++) {   /* in the order of their depth, so the first is the soonest */
        Node *n = &g.nodes[queue[k]];
        if (n->goal && ++goals && soonest < 0) soonest = n->depth;
        if (!n->moves && !n->goal && ++ends && end < 0) end = queue[k];
    }
    int32_t *back = malloc(((size_t)g.n + 1) * sizeof *back);
    if (!back) { spy_error(c, "MemoryError", "the graph of states"); goto done; }
    head = tail = 0;
    for (int32_t i = 0; i < g.n; i++)
        if (g.nodes[i].goal) g.nodes[i].wins = 1, back[tail++] = i;
    while (head < tail) {
        int32_t i = back[head++];
        for (size_t k = in[i]; k < in[i + 1]; k++)
            if (!g.nodes[of[k]].wins) g.nodes[of[k]].wins = 1, back[tail++] = of[k];
    }
    free(back);
    for (int32_t k = 0; k < reached; k++)
        if (!g.nodes[queue[k]].wins && ++traps && trap < 0) trap = queue[k];
    SPYValue *parts[] = {spy_int(c, reached), spy_int(c, starts), spy_int(c, (long long)steps), spy_int(c, deepest), spy_int(c, goals),
                         spy_int(c, soonest), spy_int(c, traps), way(c, &g, f, trap), spy_int(c, ends), way(c, &g, f, end)};
    int bad = 0;
    for (int i = 0; i < 10; i++) bad |= !parts[i];
    if (!bad) answer = spy_tuple(c, 10, parts);
    for (int i = 0; i < 10; i++) spy_release(parts[i]);
done:
    free(g.nodes), free(g.edges), free(g.slots), free(out), free(to), free(in), free(of), free(queue);
    fclose(f);
    return answer;
}

FUNCTION(levels) {   /* levels(file) -> [(start, ticks to the soonest goal or -1, states it leads to, how many of them are traps)] */
    NEEDS(1);
    STRING(path, 0);
    FILE *f = fopen(path, "r");
    if (!f) return spy_error(c, "OSError", path);
    Graph g = {0};
    read_graph(&g, f);
    size_t *out = NULL, *in = NULL;
    int32_t *to = NULL, *of = NULL, *queue = malloc(((size_t)g.n + 1) * sizeof *queue);
    SPYValue *all = NULL;
    if (g.failed || !queue || by_node(&g, 0, &out, &to) || by_node(&g, 1, &in, &of) || !(all = spy_list(c))) {
        if (!all) spy_error(c, "MemoryError", "the graph of states");
        goto done;
    }
    int32_t head = 0, tail = 0;
    for (int32_t i = 0; i < g.n; i++)   /* depth is now how far the goal is */
        if (g.nodes[i].goal) g.nodes[i].depth = 0, queue[tail++] = i;
    while (head < tail) {
        int32_t i = queue[head++];
        for (size_t k = in[i]; k < in[i + 1]; k++)
            if (g.nodes[of[k]].depth < 0) g.nodes[of[k]].depth = g.nodes[i].depth + 1, queue[tail++] = of[k];
    }
    for (int32_t s = 0; s < g.n; s++) {
        if (!g.nodes[s].start) continue;
        int32_t traps = 0;
        head = tail = 0;
        queue[tail++] = s, g.nodes[s].from = s;   /* from is the start that came here last */
        while (head < tail) {
            int32_t i = queue[head++];
            traps += g.nodes[i].depth < 0;
            for (size_t k = out[i]; k < out[i + 1]; k++)
                if (g.nodes[to[k]].from != s) g.nodes[to[k]].from = s, queue[tail++] = to[k];
        }
        SPYValue *parts[] = {label(c, &g, f, s), spy_int(c, g.nodes[s].depth), spy_int(c, tail), spy_int(c, traps)};
        SPYValue *one = parts[0] ? spy_tuple(c, 4, parts) : NULL;
        for (int i = 0; i < 4; i++) spy_release(parts[i]);
        if (append_owned(c, all, one)) { spy_release(all), all = NULL; break; }
    }
done:
    free(g.nodes), free(g.edges), free(g.slots), free(out), free(to), free(in), free(of), free(queue);
    fclose(f);
    return all;
}

static const Function functions[] = {{"survey", survey}, {"levels", levels}};
SPY_MODULE int spy_init_graph(SPYContext *c, SPYValue *module) {
    return define_all(c, module, functions, sizeof functions / sizeof *functions, NULL, 0);
}
