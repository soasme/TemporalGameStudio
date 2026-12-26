/* The module `raylib`: the functions that studio/rules.py and window.py call,
   under raylib's own names. To add one: a line here, and one in rules.py. */
#include "native.h"

#include <math.h>
#include <raylib.h>

typedef union { int i; float f; const char *s; Vector2 p; Color c; } Arg;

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
    if (!spy_error_type(c)[0]) spy_error(c, "ValueError", "a colour has 3 or 4 parts and a point 2");
    return -1;
}
/* i an int, f a float, s a string, p a point (x, y), c a colour (r, g, b[, a]) */
static int args(SPYContext *c, size_t argc, SPYValue *const *argv, SPYValue *kw, const char *kinds, Arg *out) {
    if (kw || argc != strlen(kinds)) { spy_error(c, "TypeError", "wrong number of arguments"); return -1; }
    for (size_t i = 0; i < argc; i++) {
        double d[4] = {0, 0, 0, 255};
        int64_t n;
        switch (kinds[i]) {
        case 'i': if (spy_as_int(c, argv[i], &n)) return -1; out[i].i = (int)n; break;
        case 'f': if (spy_as_float(c, argv[i], d)) return -1; out[i].f = (float)d[0]; break;
        case 's': if (!(out[i].s = spy_as_string(c, argv[i], NULL))) return -1; break;
        case 'p': if (numbers(c, argv[i], 2, 2, d)) return -1; out[i].p = (Vector2){(float)d[0], (float)d[1]}; break;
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
DOES(InitWindow, "iis", InitWindow(a[0].i, a[1].i, a[2].s))
DOES(CloseWindow, "", CloseWindow())
GIVES(WindowShouldClose, "", spy_bool(c, WindowShouldClose()))
DOES(SetTargetFPS, "i", SetTargetFPS(a[0].i))
DOES(SetTraceLogLevel, "i", SetTraceLogLevel(a[0].i))
GIVES(GetFrameTime, "", spy_float(c, GetFrameTime()))
GIVES(GetScreenWidth, "", spy_int(c, GetScreenWidth()))
GIVES(GetScreenHeight, "", spy_int(c, GetScreenHeight()))
DOES(BeginDrawing, "", BeginDrawing())
DOES(EndDrawing, "", EndDrawing())
FUNCTION(rl_Screenshot) {   /* TakeScreenshot, to any path */
    (void)closure;
    Arg a[1];
    if (args(c, argc, argv, kw, "s", a)) return NULL;
    Image image = LoadImageFromScreen();
    ExportImage(image, a[0].s);
    UnloadImage(image);
    return spy_none(c);
}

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

/* drawing */
DOES(ClearBackground, "c", ClearBackground(a[0].c))
DOES(DrawPixel, "iic", DrawPixel(a[0].i, a[1].i, a[2].c))
DOES(DrawLine, "iiiic", DrawLine(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c))
DOES(DrawLineEx, "ppfc", DrawLineEx(a[0].p, a[1].p, a[2].f, a[3].c))
DOES(DrawRectangle, "iiiic", DrawRectangle(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c))
DOES(DrawRectangleLines, "iiiic", DrawRectangleLines(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c))
DOES(DrawRectangleGradientV, "iiiicc", DrawRectangleGradientV(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c, a[5].c))
DOES(DrawRectangleGradientH, "iiiicc", DrawRectangleGradientH(a[0].i, a[1].i, a[2].i, a[3].i, a[4].c, a[5].c))
DOES(DrawRectangleRounded, "iiiifc",
     DrawRectangleRounded((Rectangle){(float)a[0].i, (float)a[1].i, (float)a[2].i, (float)a[3].i}, a[4].f, 8, a[5].c))
DOES(DrawCircle, "iiic", DrawCircle(a[0].i, a[1].i, (float)a[2].i, a[3].c))
DOES(DrawCircleLines, "iiic", DrawCircleLines(a[0].i, a[1].i, (float)a[2].i, a[3].c))
DOES(DrawEllipse, "iiiic", DrawEllipse(a[0].i, a[1].i, (float)a[2].i, (float)a[3].i, a[4].c))
DOES(DrawRing, "pffc", DrawRing(a[0].p, a[1].f, a[2].f, 0, 360, 48, a[3].c))
DOES(DrawTriangle, "pppc", DrawTriangle(a[0].p, a[1].p, a[2].p, a[3].c))
DOES(DrawPoly, "piffc", DrawPoly(a[0].p, a[1].i, a[2].f, a[3].f, a[4].c))
DOES(DrawText, "siiic", DrawText(a[0].s, a[1].i, a[2].i, a[3].i, a[4].c))
GIVES(MeasureText, "si", spy_int(c, MeasureText(a[0].s, a[1].i)))
DOES(DrawFPS, "ii", DrawFPS(a[0].i, a[1].i))
DOES(BeginMode2D, "pf", BeginMode2D((Camera2D){.target = a[0].p, .zoom = a[1].f}))
DOES(EndMode2D, "", EndMode2D())

/* pictures and sounds: numbered as they are loaded, and kept until the end */
static Texture2D *textures;
static int ntextures;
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
DOES(DrawTextureEx, "ipf",
     a[0].i >= 0 && a[0].i < ntextures ? DrawTextureEx(textures[a[0].i], a[1].p, 0, a[2].f, WHITE) : (void)0)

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
FUNCTION(rl_LoadTone) {   /* LoadTone(hz, ms): a square-ish wave that fades out */
    (void)closure;
    Arg a[2];
    if (args(c, argc, argv, kw, "ii", a)) return NULL;
    enum { RATE = 22050 };
    int n = a[1].i > 0 ? (int)((long long)RATE * a[1].i / 1000) + 1 : 1;
    short *wave = malloc(sizeof *wave * (size_t)n);
    if (!wave) return spy_error(c, "MemoryError", "a tone");
    for (int i = 0; i < n; i++) {
        double x = 3 * sin(2 * 3.14159265358979 * a[0].i * i / RATE);
        wave[i] = (short)(5000 * (1 - (double)i / n) * (x > 1 ? 1 : x < -1 ? -1 : x));
    }
    Sound s = LoadSoundFromWave((Wave){(unsigned)n, RATE, 16, 1, wave});
    free(wave);
    return keep_sound(c, s);
}
DOES(PlaySound, "i", a[0].i >= 0 && a[0].i < nsounds ? PlaySound(sounds[a[0].i]) : (void)0)

#define F(name) {#name, rl_##name}
static const Function functions[] = {
    F(InitWindow), F(CloseWindow), F(WindowShouldClose), F(SetTargetFPS), F(SetTraceLogLevel), F(GetFrameTime),
    F(GetScreenWidth), F(GetScreenHeight), F(BeginDrawing), F(EndDrawing), F(Screenshot), F(IsKeyDown), F(IsKeyPressed),
    F(IsKeyPressedRepeat), F(IsMouseButtonDown), F(IsMouseButtonPressed), F(IsGamepadAvailable), F(IsGamepadButtonDown), F(GetGamepadAxisMovement),
    F(GetMouseX), F(GetMouseY), F(ClearBackground),
    F(DrawPixel), F(DrawLine), F(DrawLineEx), F(DrawRectangle), F(DrawRectangleLines), F(DrawRectangleGradientV),
    F(DrawRectangleGradientH), F(DrawRectangleRounded), F(DrawCircle), F(DrawCircleLines), F(DrawEllipse), F(DrawRing),
    F(DrawTriangle), F(DrawPoly), F(DrawText), F(MeasureText), F(DrawFPS), F(BeginMode2D), F(EndMode2D), F(LoadTexture),
    F(DrawTextureEx), F(InitAudioDevice), F(CloseAudioDevice), F(IsAudioDeviceReady), F(LoadSound), F(LoadTone), F(PlaySound),
};
SPY_MODULE int spy_init_raylib(SPYContext *c, SPYValue *module) {
    return define_all(c, module, functions, sizeof functions / sizeof *functions, NULL, 0);
}
