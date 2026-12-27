/* The module `raylib`: the functions that studio/rules.py and window.py call,
   under raylib's own names. To add one: a line here, and one in rules.py. */
#include "native.h"

#include <math.h>
#include <raylib.h>
#include <rlgl.h>

typedef union { int i; float f; const char *s; Vector2 p; Color c; Rectangle r; Camera2D m; Vector3 v; Camera3D M; } Arg;

static Texture2D *textures;   /* numbered as they are loaded, and kept until the end */
static int ntextures;

static int numbers(SPYContext *c, SPYValue *v, size_t least, size_t most, double *out) {
    SPYValue *it = spy_iter(c, v), *x;
    size_t n = 0;
    int bad = !it;
    while (!bad && (x = spy_next(c, it))) {
        bad = n == most || spy_as_float(c, x, &out[n++]);
        spy_release(x);
    }
    spy_release(it);
    if (!bad && !spy_error_type(c)[0] && n >= least) return 0;
    if (!spy_error_type(c)[0]) spy_error(c, "ValueError", "a colour has 3 or 4 parts, a point 2 and a rectangle 4");
    return -1;
}
/* The kinds of studio/rules.py, a rectangle as (x, y, width, height), a camera as
   (offset x, y, target x, y, rotation, zoom), one in space as eleven numbers, a texture or a
   model by its number, q as p, and % as f. */
static int args(SPYContext *c, size_t argc, SPYValue *const *argv, SPYValue *kw, const char *kinds, Arg *out) {
    if (kw || argc != strlen(kinds)) { spy_error(c, "TypeError", "wrong number of arguments"); return -1; }
    for (size_t i = 0; i < argc; i++) {
        double d[11] = {0, 0, 0, 255};
        int64_t n;
        switch (kinds[i]) {
        case 'i': if (spy_as_int(c, argv[i], &n)) return -1; out[i].i = (int)n; break;
        case 'f': if (spy_as_float(c, argv[i], d)) return -1; out[i].f = (float)d[0]; break;
        case 's': if (!(out[i].s = spy_as_string(c, argv[i], NULL))) return -1; break;
        case 'v':
            if (numbers(c, argv[i], 3, 3, d)) return -1;
            out[i].v = (Vector3){(float)d[0], (float)d[1], (float)d[2]};
            break;
        case 'M':
            if (numbers(c, argv[i], 11, 11, d)) return -1;
            out[i].M = (Camera3D){{(float)d[0], (float)d[1], (float)d[2]}, {(float)d[3], (float)d[4], (float)d[5]},
                                  {(float)d[6], (float)d[7], (float)d[8]}, (float)d[9], (int)d[10]};
            break;
        case 'p': if (numbers(c, argv[i], 2, 2, d)) return -1; out[i].p = (Vector2){(float)d[0], (float)d[1]}; break;
        case 'r':
            if (numbers(c, argv[i], 4, 4, d)) return -1;
            out[i].r = (Rectangle){(float)d[0], (float)d[1], (float)d[2], (float)d[3]};
            break;
        case 'm':
            if (numbers(c, argv[i], 6, 6, d)) return -1;
            out[i].m = (Camera2D){{(float)d[0], (float)d[1]}, {(float)d[2], (float)d[3]}, (float)d[4], (float)d[5]};
            break;
        case 't':
            if (spy_as_int(c, argv[i], &n)) return -1;
            if (n < 0 || n >= ntextures) { spy_error(c, "ValueError", "no such texture"); return -1; }
            out[i].i = (int)n;
            break;
        default:
            if (numbers(c, argv[i], 3, 4, d)) return -1;
            out[i].c = (Color){(unsigned char)d[0], (unsigned char)d[1], (unsigned char)d[2], (unsigned char)d[3]};
        }
    }
    return 0;
}
#define GIVES(name, kinds, value) \
    FUNCTION(rl_##name) { (void)closure; Arg a[8]; (void)a; return args(c, argc, argv, kw, kinds, a) ? NULL : (value); }
#define DOES(name, kinds, call) GIVES(name, kinds, ((call), spy_none(c)))

/* the window */
static int in_space;   /* between BeginMode3D and EndMode3D */
static RenderTexture2D canvas;   /* the game's picture, at its own size, which is scaled to the window */
#ifdef __linux__
extern int glfwInit(void) __attribute__((weak));   /* in raylib, unless it is one that hides it */
#define NO_SCREEN (glfwInit && !glfwInit())
#else
#define NO_SCREEN 0
#endif
FUNCTION(rl_InitWindow) {   /* whether there is a window: without a screen raylib 5.5 would crash */
    (void)closure;
    Arg a[3];
    if (args(c, argc, argv, kw, "iis", a)) return NULL;
    if (NO_SCREEN) return spy_bool(c, 0);
    SetConfigFlags(FLAG_WINDOW_RESIZABLE);
    InitWindow(a[0].i, a[1].i, a[2].s);
    if (!IsWindowReady()) return spy_bool(c, 0);
    SetWindowMinSize(160, 120);
    canvas = LoadRenderTexture(a[0].i, a[1].i);
    return spy_bool(c, 1);
}
FUNCTION(rl_ResizeCanvas) {   /* the game's picture has another size now */
    (void)closure;
    Arg a[2];
    if (args(c, argc, argv, kw, "ii", a)) return NULL;
    UnloadRenderTexture(canvas);
    canvas = LoadRenderTexture(a[0].i, a[1].i);
    if (!IsWindowFullscreen()) SetWindowSize(a[0].i, a[1].i);
    return spy_none(c);
}
DOES(BeginCanvas, "", BeginTextureMode(canvas))
FUNCTION(rl_EndCanvas) {   /* EndCanvas(x, y, width, height): show it in that part of the window */
    (void)closure;
    Arg a[4];
    if (args(c, argc, argv, kw, "iiii", a)) return NULL;
    if (in_space) EndMode3D(), in_space = 0;   /* a mistake in the frame may have left it open */
    EndTextureMode();
    int w = canvas.texture.width, h = canvas.texture.height;
    int whole = a[2].i % w == 0 && a[3].i % h == 0;   /* keep whole pixels sharp, and smooth the others */
    SetTextureFilter(canvas.texture, whole ? TEXTURE_FILTER_POINT : TEXTURE_FILTER_BILINEAR);
    rlSetBlendFactors(RL_ONE, RL_ZERO, RL_FUNC_ADD);   /* as it is, whatever its alpha */
    BeginBlendMode(BLEND_CUSTOM);
    DrawTexturePro(canvas.texture, (Rectangle){0, 0, (float)w, (float)-h},   /* a render texture is upside down */
                   (Rectangle){(float)a[0].i, (float)a[1].i, (float)a[2].i, (float)a[3].i}, (Vector2){0, 0}, 0, WHITE);
    EndBlendMode();
    return spy_none(c);
}
DOES(ToggleFullscreen, "", ToggleBorderlessWindowed())
DOES(CloseWindow, "", CloseWindow())
GIVES(WindowShouldClose, "", spy_bool(c, WindowShouldClose()))
DOES(SetTargetFPS, "i", SetTargetFPS(a[0].i))
DOES(SetTraceLogLevel, "i", SetTraceLogLevel(a[0].i))
GIVES(GetFrameTime, "", spy_float(c, GetFrameTime()))
GIVES(GetScreenWidth, "", spy_int(c, GetScreenWidth()))
GIVES(GetScreenHeight, "", spy_int(c, GetScreenHeight()))
DOES(BeginDrawing, "", BeginDrawing())
DOES(EndDrawing, "", EndDrawing())
/* How many pixels of two pictures differ by more than `least` in some channel; -1 if the sizes do. For the tests. */
static int difference(const char *one, const char *two, int least) {
    Image a = LoadImage(one), b = LoadImage(two);
    int n = -1;
    if (a.data && b.data && a.width == b.width && a.height == b.height) {
        Color *p = LoadImageColors(a), *q = LoadImageColors(b);
        n = 0;
        for (int i = 0; i < a.width * a.height; i++)
            n += abs(p[i].r - q[i].r) > least || abs(p[i].g - q[i].g) > least || abs(p[i].b - q[i].b) > least;
        UnloadImageColors(p), UnloadImageColors(q);
    }
    UnloadImage(a), UnloadImage(b);
    return n;
}
FUNCTION(rl_Screenshot) {   /* TakeScreenshot, to any path */
    (void)closure;
    Arg a[1];
    if (args(c, argc, argv, kw, "s", a)) return NULL;
    Image image = LoadImageFromScreen();
    ExportImage(image, a[0].s);
    UnloadImage(image);
    return spy_none(c);
}

GIVES(ImageDifference, "ssi", spy_int(c, difference(a[0].s, a[1].s, a[2].i)))

/* input */
GIVES(IsKeyDown, "i", spy_bool(c, IsKeyDown(a[0].i)))
GIVES(IsKeyPressed, "i", spy_bool(c, IsKeyPressed(a[0].i)))
GIVES(IsKeyPressedRepeat, "i", spy_bool(c, IsKeyPressedRepeat(a[0].i)))
GIVES(IsMouseButtonDown, "i", spy_bool(c, IsMouseButtonDown(a[0].i)))
GIVES(IsMouseButtonPressed, "i", spy_bool(c, IsMouseButtonPressed(a[0].i)))
GIVES(GetMouseX, "", spy_int(c, GetMouseX()))
GIVES(GetMouseY, "", spy_int(c, GetMouseY()))

GIVES(IsGamepadAvailable, "i", spy_bool(c, IsGamepadAvailable(a[0].i)))
GIVES(IsGamepadButtonDown, "ii", spy_bool(c, IsGamepadButtonDown(a[0].i, a[1].i)))
GIVES(GetGamepadAxisMovement, "ii", spy_float(c, GetGamepadAxisMovement(a[0].i, a[1].i)))

/* drawing: a line for each rule, with raylib's own arguments */
DOES(ClearBackground, "c", ClearBackground(a[0].c))
DOES(BeginMode2D, "m", BeginMode2D(a[0].m))
DOES(EndMode2D, "", EndMode2D())
DOES(BeginScissorMode, "iiii", BeginScissorMode(a[0].i, a[1].i, a[2].i, a[3].i))
DOES(EndScissorMode, "", EndScissorMode())
DOES(DrawPixel, "iic", DrawPixel(a[0].i, a[1].i, a[2].c))
DOES(DrawLine, "iiiic", DrawLine(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c))
DOES(DrawLineEx, "ppfc", DrawLineEx(a[0].p, a[1].p, a[2].f, a[3].c))
DOES(DrawLineBezier, "ppfc", DrawLineBezier(a[0].p, a[1].p, a[2].f, a[3].c))
DOES(DrawCircle, "iifc", DrawCircle(a[0].i, a[1].i, a[2].f, a[3].c))
DOES(DrawCircleV, "pfc", DrawCircleV(a[0].p, a[1].f, a[2].c))
DOES(DrawCircleSector, "pfffic", DrawCircleSector(a[0].p, a[1].f, a[2].f, a[3].f, a[4].i, a[5].c))
DOES(DrawCircleGradient, "iifcc", DrawCircleGradient(a[0].i, a[1].i, a[2].f, a[3].c, a[4].c))
DOES(DrawCircleLines, "iifc", DrawCircleLines(a[0].i, a[1].i, a[2].f, a[3].c))
DOES(DrawEllipse, "iiffc", DrawEllipse(a[0].i, a[1].i, a[2].f, a[3].f, a[4].c))
DOES(DrawEllipseLines, "iiffc", DrawEllipseLines(a[0].i, a[1].i, a[2].f, a[3].f, a[4].c))
DOES(DrawRing, "pffffic", DrawRing(a[0].p, a[1].f, a[2].f, a[3].f, a[4].f, a[5].i, a[6].c))
DOES(DrawRingLines, "pffffic", DrawRingLines(a[0].p, a[1].f, a[2].f, a[3].f, a[4].f, a[5].i, a[6].c))
DOES(DrawRectangle, "iiiic", DrawRectangle(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c))
DOES(DrawRectangleV, "ppc", DrawRectangleV(a[0].p, a[1].p, a[2].c))
DOES(DrawRectangleRec, "rc", DrawRectangleRec(a[0].r, a[1].c))
DOES(DrawRectanglePro, "rpfc", DrawRectanglePro(a[0].r, a[1].p, a[2].f, a[3].c))
DOES(DrawRectangleGradientV, "iiiicc", DrawRectangleGradientV(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c, a[5].c))
DOES(DrawRectangleGradientH, "iiiicc", DrawRectangleGradientH(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c, a[5].c))
DOES(DrawRectangleLines, "iiiic", DrawRectangleLines(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c))
DOES(DrawRectangleLinesEx, "rfc", DrawRectangleLinesEx(a[0].r, a[1].f, a[2].c))
DOES(DrawRectangleRounded, "rfic", DrawRectangleRounded(a[0].r, a[1].f, a[2].i, a[3].c))
DOES(DrawRectangleRoundedLines, "rfic", DrawRectangleRoundedLines(a[0].r, a[1].f, a[2].i, a[3].c))
DOES(DrawTriangle, "pppc", DrawTriangle(a[0].p, a[1].p, a[2].p, a[3].c))
DOES(DrawTriangleLines, "pppc", DrawTriangleLines(a[0].p, a[1].p, a[2].p, a[3].c))
DOES(DrawPoly, "piffc", DrawPoly(a[0].p, a[1].i, a[2].f, a[3].f, a[4].c))
DOES(DrawPolyLines, "piffc", DrawPolyLines(a[0].p, a[1].i, a[2].f, a[3].f, a[4].c))
DOES(DrawPolyLinesEx, "pifffc", DrawPolyLinesEx(a[0].p, a[1].i, a[2].f, a[3].f, a[4].f, a[5].c))
DOES(DrawText, "siiic", DrawText(a[0].s, a[1].i, a[2].i, a[3].i, a[4].c))
DOES(DrawFPS, "ii", DrawFPS(a[0].i, a[1].i))
DOES(DrawTexture, "tiic", DrawTexture(textures[a[0].i], a[1].i, a[2].i, a[3].c))
DOES(DrawTextureV, "tpc", DrawTextureV(textures[a[0].i], a[1].p, a[2].c))
DOES(DrawTextureEx, "tpffc", DrawTextureEx(textures[a[0].i], a[1].p, a[2].f, a[3].f, a[4].c))
DOES(DrawTextureRec, "trpc", DrawTextureRec(textures[a[0].i], a[1].r, a[2].p, a[3].c))
DOES(DrawTexturePro, "trrpfc", DrawTexturePro(textures[a[0].i], a[1].r, a[2].r, a[3].p, a[4].f, a[5].c))
/* --- solids, as shaded triangles, so that their sides can be told apart. web/solids.js does the same. */
static struct { Vector3 x, y, z, at; } turns[16] = {{{1, 0, 0}, {0, 1, 0}, {0, 0, 1}, {0, 0, 0}}};
static int turned;   /* the one that counts now */
static Vector3 add(Vector3 a, Vector3 b, float k) { return (Vector3){a.x + b.x * k, a.y + b.y * k, a.z + b.z * k}; }
static Vector3 cross(Vector3 a, Vector3 b) { return (Vector3){a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
static Vector3 placed(Vector3 v) {
    return add(add(add(turns[turned].at, turns[turned].x, v.x), turns[turned].y, v.y), turns[turned].z, v.z);
}
static void face(Vector3 a, Vector3 b, Vector3 c, Color k) {   /* seen from where it goes round anticlockwise */
    a = placed(a), b = placed(b), c = placed(c);
    Vector3 n = cross(add(b, a, -1), add(c, a, -1));
    float size = sqrtf(n.x * n.x + n.y * n.y + n.z * n.z);
    if (size == 0) return;
    float light = 0.72f + 0.28f * (n.x * 0.35f + n.y * 0.80f + n.z * 0.49f) / size;
    Color shade = {(unsigned char)(k.r * light), (unsigned char)(k.g * light), (unsigned char)(k.b * light), k.a};
    DrawTriangle3D(a, b, c, shade);
}
static void side(Vector3 a, Vector3 b, Vector3 c, Vector3 d, Color k) { face(a, b, c, k), face(a, c, d, k); }
static void edge(Vector3 a, Vector3 b, Color k) { DrawLine3D(placed(a), placed(b), k); }
static Vector3 corner(Vector3 p, float w, float h, float l, int i) {
    return (Vector3){p.x + (i & 1 ? w : -w) / 2, p.y + (i & 2 ? h : -h) / 2, p.z + (i & 4 ? l : -l) / 2};
}
static void cube(Vector3 p, float w, float h, float l, Color k) {
    static const int f[6][4] = {{4, 5, 7, 6}, {1, 0, 2, 3}, {5, 1, 3, 7}, {0, 4, 6, 2}, {6, 7, 3, 2}, {0, 1, 5, 4}};
    for (int i = 0; i < 6; i++)
        side(corner(p, w, h, l, f[i][0]), corner(p, w, h, l, f[i][1]), corner(p, w, h, l, f[i][2]), corner(p, w, h, l, f[i][3]), k);
}
static void cube_wires(Vector3 p, float w, float h, float l, Color k) {
    for (int i = 0; i < 8; i++)
        for (int b = 1; b < 8; b *= 2)
            if (!(i & b)) edge(corner(p, w, h, l, i), corner(p, w, h, l, i | b), k);
}
static Vector3 around(Vector3 p, float r, float y, int i, int n) {
    double t = 2 * 3.14159265358979 * i / n;
    return (Vector3){p.x + r * (float)sin(t), p.y + y, p.z + r * (float)cos(t)};
}
static void cylinder(Vector3 p, float top, float bottom, float h, int n, Color k) {
    n = n < 3 ? 3 : n > 64 ? 64 : n;
    for (int i = 0; i < n; i++) {
        Vector3 a = around(p, bottom, 0, i, n), b = around(p, bottom, 0, i + 1, n), c = around(p, top, h, i + 1, n), d = around(p, top, h, i, n);
        side(a, b, c, d, k);
        face((Vector3){p.x, p.y + h, p.z}, d, c, k);
        face(p, b, a, k);
    }
}
static void sphere(Vector3 p, float r, Color k) {
    enum { RINGS = 10, SLICES = 16 };
    for (int j = 0; j < RINGS; j++) {
        double u = 3.14159265358979 * j / RINGS, v = 3.14159265358979 * (j + 1) / RINGS;
        float a = r * (float)sin(u), b = r * (float)sin(v), y = r * (float)cos(u), z = r * (float)cos(v);
        for (int i = 0; i < SLICES; i++)
            side(around(p, b, z, i, SLICES), around(p, b, z, i + 1, SLICES), around(p, a, y, i + 1, SLICES), around(p, a, y, i, SLICES), k);
    }
}
static void grid(int n, float s) {
    float e = n / 2 * s;
    for (int i = -(n / 2); i <= n / 2; i++) {
        Color k = i ? (Color){190, 190, 190, 255} : (Color){127, 127, 127, 255};
        edge((Vector3){i * s, 0, -e}, (Vector3){i * s, 0, e}, k), edge((Vector3){-e, 0, i * s}, (Vector3){e, 0, i * s}, k);
    }
}
/* What follows is turned about a line through `at`. */
static void turn(Vector3 at, Vector3 axis, float degrees) {
    if (turned == 15) return;
    float size = sqrtf(axis.x * axis.x + axis.y * axis.y + axis.z * axis.z), t = degrees * 0.0174532925f, s = sinf(t), c = cosf(t), d = 1 - c;
    if (size == 0) axis = (Vector3){0, 1, 0}, size = 1;
    float x = axis.x / size, y = axis.y / size, z = axis.z / size;
    Vector3 r[3] = {{c + x * x * d, y * x * d + z * s, z * x * d - y * s}, {x * y * d - z * s, c + y * y * d, z * y * d + x * s},
                    {x * z * d + y * s, y * z * d - x * s, c + z * z * d}};
    Vector3 to = add(add(add(at, r[0], -at.x), r[1], -at.y), r[2], -at.z), zero = placed((Vector3){0, 0, 0}), n[3];
    for (int i = 0; i < 3; i++) n[i] = add(placed(r[i]), zero, -1);
    Vector3 there = placed(to);
    turned++;
    turns[turned].x = n[0], turns[turned].y = n[1], turns[turned].z = n[2], turns[turned].at = there;
}
DOES(BeginMode3D, "M", (turned = 0, in_space = 1, BeginMode3D(a[0].M)))
DOES(EndMode3D, "", (in_space = 0, EndMode3D()))
DOES(BeginTurn3D, "vvf", turn(a[0].v, a[1].v, a[2].f))
DOES(EndTurn3D, "", turned -= turned > 0)
DOES(DrawLine3D, "vvc", edge(a[0].v, a[1].v, a[2].c))
DOES(DrawTriangle3D, "vvvc", (face(a[0].v, a[1].v, a[2].v, a[3].c), face(a[0].v, a[2].v, a[1].v, a[3].c)))
DOES(DrawPlane, "vpc", side((Vector3){a[0].v.x - a[1].p.x / 2, a[0].v.y, a[0].v.z + a[1].p.y / 2}, (Vector3){a[0].v.x + a[1].p.x / 2, a[0].v.y, a[0].v.z + a[1].p.y / 2},
                            (Vector3){a[0].v.x + a[1].p.x / 2, a[0].v.y, a[0].v.z - a[1].p.y / 2}, (Vector3){a[0].v.x - a[1].p.x / 2, a[0].v.y, a[0].v.z - a[1].p.y / 2}, a[2].c))
DOES(DrawCube, "vfffc", cube(a[0].v, a[1].f, a[2].f, a[3].f, a[4].c))
DOES(DrawCubeV, "vvc", cube(a[0].v, a[1].v.x, a[1].v.y, a[1].v.z, a[2].c))
DOES(DrawCubeWires, "vfffc", cube_wires(a[0].v, a[1].f, a[2].f, a[3].f, a[4].c))
DOES(DrawCubeWiresV, "vvc", cube_wires(a[0].v, a[1].v.x, a[1].v.y, a[1].v.z, a[2].c))
DOES(DrawSphere, "vfc", sphere(a[0].v, a[1].f, a[2].c))
DOES(DrawCylinder, "vfffic", cylinder(a[0].v, a[1].f, a[2].f, a[3].f, a[4].i, a[5].c))
DOES(DrawGrid, "if", grid(a[0].i, a[1].f))
DOES(DrawBillboard, "Mtvfc", DrawBillboard(a[0].M, textures[a[1].i], placed(a[2].v), a[3].f, a[4].c))
static Model *models;
static int nmodels;
FUNCTION(rl_LoadModel) {
    (void)closure;
    Arg a[1];
    if (args(c, argc, argv, kw, "s", a)) return NULL;
    Model m = LoadModel(a[0].s);
    if (!m.meshCount || !m.meshes || !m.meshes[0].vertexCount) return spy_error(c, "ValueError", "not a model that raylib can load");
    models = realloc(models, sizeof *models * (size_t)(nmodels + 1));
    if (!models) abort();
    models[nmodels] = m;
    return spy_int(c, nmodels++);
}
DOES(DrawModel, "ivfc", a[0].i >= 0 && a[0].i < nmodels ? DrawModel(models[a[0].i], placed(a[1].v), a[2].f, a[3].c) : (void)0)
DOES(DrawModelEx, "ivvfvc", a[0].i >= 0 && a[0].i < nmodels ? DrawModelEx(models[a[0].i], placed(a[1].v), a[2].v, a[3].f, a[4].v, a[5].c) : (void)0)
GIVES(MeasureText, "si", spy_int(c, MeasureText(a[0].s, a[1].i)))

/* pictures and sounds */
static Sound *sounds;
static int nsounds;

FUNCTION(rl_LoadTexture) {
    (void)closure;
    Arg a[1];
    if (args(c, argc, argv, kw, "s", a)) return NULL;
    Texture2D t = LoadTexture(a[0].s);
    if (!t.id) return spy_error(c, "ValueError", "not a picture that raylib can load");
    textures = realloc(textures, sizeof *textures * (size_t)(ntextures + 1));
    if (!textures) abort();
    textures[ntextures] = t;
    return spy_int(c, ntextures++);
}
DOES(InitAudioDevice, "", InitAudioDevice())
DOES(CloseAudioDevice, "", CloseAudioDevice())
GIVES(IsAudioDeviceReady, "", spy_bool(c, IsAudioDeviceReady()))

static SPYValue *keep_sound(SPYContext *c, Sound s) {
    sounds = realloc(sounds, sizeof *sounds * (size_t)(nsounds + 1));
    if (!sounds) abort();
    sounds[nsounds] = s;
    return spy_int(c, nsounds++);
}
GIVES(LoadSound, "s", keep_sound(c, LoadSound(a[0].s)))
/* --- sounds that need no file. web/sound.js makes the same. */
enum { RATE = 22050 };
/* n samples of a wave that slides from one frequency to another, and fades to `rest` of its volume. */
static void synthesize(short *out, int n, const char *wave, double from, double to, double volume, double rest) {
    double at = 0;
    unsigned noise = 1;
    for (int i = 0; i < n; i++) {
        double t = (double)i / n, x = sin(2 * 3.14159265358979 * at);
        if (*wave == 't') x = asin(x) * 2 / 3.14159265358979;
        else if (*wave == 'n') {
            if ((long)(at * 2) != (long)((at - (from + (to - from) * t) / RATE) * 2) || !i) noise = noise * 1103515245u + 12345u;
            x = (double)(noise >> 16 & 0x7fff) / 16383.5 - 1;
        } else if (!strcmp(wave, "square")) x = x * 3 > 1 ? 1 : x * 3 < -1 ? -1 : x * 3;
        double edge = i < 60 ? i / 60. : n - i < 60 ? (n - i) / 60. : 1;   /* or it would click */
        out[i] = (short)(5000 * volume * edge * (1 - (1 - rest) * t) * (from > 0 ? x : 0));
        at += (from + (to - from) * t) / RATE;
    }
}
FUNCTION(rl_Synthesize) {   /* the samples themselves, for the tests */
    (void)closure;
    Arg a[4];
    if (args(c, argc, argv, kw, "siii", a)) return NULL;
    int n = (int)a[3].i;
    short *wave = malloc(sizeof *wave * (size_t)(n + 1));
    if (!wave) return spy_error(c, "MemoryError", "a wave");
    synthesize(wave, n, a[0].s, a[1].i, a[2].i, 1, 0);
    SPYValue *list = spy_list(c);
    for (int i = 0; list && i < n; i++)
        if (append_owned(c, list, spy_int(c, wave[i]))) { spy_release(list); list = NULL; }
    free(wave);
    return list;
}
static int samples(long long ms) { return ms > 0 ? (int)(RATE * ms / 1000) + 1 : 1; }

FUNCTION(rl_LoadTone) {   /* LoadTone(wave, hz, end hz, ms, volume) */
    (void)closure;
    Arg a[5];
    if (args(c, argc, argv, kw, "siiif", a)) return NULL;
    int n = samples(a[3].i);
    short *wave = malloc(sizeof *wave * (size_t)n);
    if (!wave) return spy_error(c, "MemoryError", "a tone");
    synthesize(wave, n, a[0].s, a[1].i, a[2].i, a[4].f, 0);
    Sound s = LoadSoundFromWave((Wave){(unsigned)n, RATE, 16, 1, wave});
    free(wave);
    return keep_sound(c, s);
}
static Music *streams;
static int nstreams;
static SPYValue *keep_music(SPYContext *c, Music m) {
    if (!m.ctxData) return spy_error(c, "ValueError", "not music that raylib can load");
    streams = realloc(streams, sizeof *streams * (size_t)(nstreams + 1));
    if (!streams) abort();
    m.looping = true;
    streams[nstreams] = m;
    return spy_int(c, nstreams++);
}
GIVES(LoadMusicStream, "s", keep_music(c, LoadMusicStream(a[0].s)))
FUNCTION(rl_LoadTune) {   /* LoadTune("440 0 523", ms of each, wave): as a .wav file in memory, which raylib keeps reading */
    (void)closure;
    Arg a[3];
    if (args(c, argc, argv, kw, "sis", a)) return NULL;
    int each = samples(a[1].i), n = 1;
    for (const char *s = a[0].s; *s; s++) n += *s == ' ';
    unsigned size = (unsigned)(each * n) * 2;
    unsigned char *file = malloc(44 + size);
    if (!file) return spy_error(c, "MemoryError", "a tune");
    unsigned head[] = {0x46464952, 36 + size, 0x45564157, 0x20746d66, 16, 1 | 1 << 16, RATE, RATE * 2, 2 | 16 << 16, 0x61746164, size};
    memcpy(file, head, 44);
    char *s = (char *)a[0].s;
    for (int i = 0; i < n; i++) {
        double hz = (double)strtol(s, &s, 10);
        synthesize((short *)(file + 44) + i * each, each, a[2].s, hz, hz, 1, 0.3);
    }
    return keep_music(c, LoadMusicStreamFromMemory(".wav", file, (int)(44 + size)));
}
#define MUSIC(n) (a[0].i >= 0 && a[0].i < nstreams ? (n) : (void)0)
DOES(PlayMusicStream, "i", MUSIC(PlayMusicStream(streams[a[0].i])))
DOES(StopMusicStream, "i", MUSIC(StopMusicStream(streams[a[0].i])))
DOES(UpdateMusicStream, "i", MUSIC(UpdateMusicStream(streams[a[0].i])))
DOES(SetMusicVolume, "if", MUSIC(SetMusicVolume(streams[a[0].i], a[1].f)))
DOES(SetMasterVolume, "f", SetMasterVolume(a[0].f))
#define SOUND(n) (a[0].i >= 0 && a[0].i < nsounds ? (n) : (void)0)
DOES(SetSoundVolume, "if", SOUND(SetSoundVolume(sounds[a[0].i], a[1].f)))
DOES(SetSoundPitch, "if", SOUND(SetSoundPitch(sounds[a[0].i], a[1].f)))
DOES(SetSoundPan, "if", SOUND(SetSoundPan(sounds[a[0].i], a[1].f)))
DOES(PlaySound, "i", a[0].i >= 0 && a[0].i < nsounds ? PlaySound(sounds[a[0].i]) : (void)0)

#define F(name) {#name, rl_##name}
static const Function functions[] = {
    F(InitWindow), F(ResizeCanvas), F(CloseWindow), F(BeginCanvas), F(EndCanvas), F(ToggleFullscreen), F(WindowShouldClose), F(SetTargetFPS), F(SetTraceLogLevel), F(GetFrameTime),
    F(GetScreenWidth), F(GetScreenHeight), F(BeginDrawing), F(EndDrawing), F(Screenshot), F(ImageDifference), F(IsKeyDown),
    F(IsKeyPressed), F(IsKeyPressedRepeat), F(IsMouseButtonDown), F(IsMouseButtonPressed), F(IsGamepadAvailable),
    F(IsGamepadButtonDown), F(GetGamepadAxisMovement), F(GetMouseX), F(GetMouseY), F(ClearBackground), F(BeginMode2D),
    F(EndMode2D), F(BeginScissorMode), F(EndScissorMode), F(DrawPixel), F(DrawLine), F(DrawLineEx), F(DrawLineBezier),
    F(DrawCircle), F(DrawCircleV), F(DrawCircleSector), F(DrawCircleGradient), F(DrawCircleLines), F(DrawEllipse),
    F(DrawEllipseLines), F(DrawRing), F(DrawRingLines), F(DrawRectangle), F(DrawRectangleV), F(DrawRectangleRec),
    F(DrawRectanglePro), F(DrawRectangleGradientV), F(DrawRectangleGradientH), F(DrawRectangleLines),
    F(DrawRectangleLinesEx), F(DrawRectangleRounded), F(DrawRectangleRoundedLines), F(DrawTriangle),
    F(DrawTriangleLines), F(DrawPoly), F(DrawPolyLines), F(DrawPolyLinesEx), F(DrawText), F(DrawFPS), F(DrawTexture),
    F(DrawTextureV), F(DrawTextureEx), F(DrawTextureRec), F(DrawTexturePro),
    F(BeginMode3D), F(EndMode3D), F(BeginTurn3D), F(EndTurn3D), F(DrawLine3D), F(DrawTriangle3D), F(DrawPlane),
    F(DrawCube), F(DrawCubeV), F(DrawCubeWires), F(DrawCubeWiresV), F(DrawSphere), F(DrawCylinder), F(DrawGrid),
    F(DrawBillboard), F(LoadModel), F(DrawModel), F(DrawModelEx),
    F(MeasureText), F(LoadTexture),
    F(InitAudioDevice), F(CloseAudioDevice), F(IsAudioDeviceReady), F(LoadSound), F(LoadTone), F(Synthesize), F(PlaySound),
    F(SetSoundVolume), F(SetSoundPitch), F(SetSoundPan), F(LoadMusicStream), F(LoadTune), F(PlayMusicStream), F(StopMusicStream),
    F(UpdateMusicStream), F(SetMusicVolume), F(SetMasterVolume),
};
SPY_MODULE int spy_init_raylib(SPYContext *c, SPYValue *module) {
    return define_all(c, module, functions, sizeof functions / sizeof *functions, NULL, 0);
}
