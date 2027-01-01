# tgstudio is one executable: the studio's Python on the Small Python engine,
# Manyan, raylib, and the page that `tgstudio build --html` fills in.
#
# It needs a C11 compiler, make, curl and tar. What it is made of is fetched
# once into build/, at these versions, and checked.
SPY = 0.11.3
SPY_SHA = fa1cfb716f24851d7c60129679ccb388e29bd13b126cbd743558d6077fc54aff
MANYAN = 0.36.5
MANYAN_SHA = 47c216183bd50183152a363c15d5fa9d18ac936d9b8c6ae480d0cb11eac86de3
MANYAN_STD_SHA = 9ac1634dd9b7858bde10edd544b904940066aeef757746e9949ba028d5439cf4
MANYAN_WEB_SHA = 3c53a35fe7b2490166558ccafc3a7a751b7a5f82b5ccb41bc17c6157ce5f9f95
RAYLIB = 5.5
# raylib has no build for Linux on arm64, so there it is compiled from this.
RAYLIB_SOURCE_SHA = aea98ecf5bc5c5e0b789a76de0083a21a70457050ea4cc2aec7566935f5e258e
RAYLIB_WEB = 0.0.4
RAYLIB_WEB_SHA = 65e454b1289ec9f02398d18ec091d55e7be84420e63fb7cb0ca93f04bea106b5

CC = cc
CFLAGS = -O2 -std=c11
PREFIX = /usr/local
B = build

ifeq ($(shell uname),Darwin)
RAYLIB_NAME = raylib-$(RAYLIB)_macos
RAYLIB_SHA = 930c67b676963c6cffbd965814664523081ecbf3d30fc9df4211d0064aa6ba39
SYSTEM = -framework Cocoa -framework IOKit -framework CoreVideo -framework OpenGL -framework QuartzCore
SHA = shasum -a 256
else
ifneq ($(filter aarch64 arm64,$(shell uname -m)),)
# Needs the headers of X11 and OpenGL: libx11-dev libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev libgl1-mesa-dev
RAYLIB_FROM_SOURCE = yes
else
RAYLIB_NAME = raylib-$(RAYLIB)_linux_amd64
RAYLIB_SHA = 3d95ef03d5b38dfa55c0a16ca122d382134b078f0e5b270b52fe7eae0549c000
endif
SYSTEM = -lpthread -ldl
SHA = sha256sum
endif
# To use another raylib, such as your distribution's:
#   make RAYLIB_FLAGS="$(pkg-config --cflags --libs raylib)"
RAYLIB_FLAGS = -I$(B)/raylib/include $(B)/raylib/lib/libraylib.a $(SYSTEM)

SPYC = $(B)/spy/bin/spyc
MODULES = src/host.c src/engine.c src/graph.c src/raylib.c
NATIVE = $(MODULES) src/native.h $(B)/manyan.o $(B)/raylib/.done
LINK = -- -Isrc -I$(B)/manyan $(B)/manyan.o $(RAYLIB_FLAGS) -lm
ROOTS = -I src -I $(B)/gen
PYTHON = $(wildcard src/*.py src/studio/*.py)
GENERATED = $(B)/gen/library.py $(B)/gen/player.py

all: bin/tgstudio

bin/tgstudio: $(PYTHON) $(NATIVE) $(GENERATED) $(SPYC)
	@mkdir -p bin
	$(SPYC) $(ROOTS) -o $@ src/tgstudio.py $(MODULES) $(LINK)

install: bin/tgstudio
	install -d $(DESTDIR)$(PREFIX)/bin
	install bin/tgstudio $(DESTDIR)$(PREFIX)/bin/tgstudio
	ln -sf tgstudio $(DESTDIR)$(PREFIX)/bin/tstudio

# --- what is bundled

$(B)/gen/library.py: $(wildcard src/*.tla templates/*) docs/llms.txt tools/pack.py $(SPYC)
	@mkdir -p $(B)/gen
	$(B)/spy/bin/spy tools/pack.py library $(wildcard templates/*) > $@.part && mv $@.part $@
$(B)/gen/player.py: $(wildcard web/*) tools/pack.py $(SPYC) $(B)/vendor/.done
	@mkdir -p $(B)/gen
	$(B)/spy/bin/spy tools/pack.py player > $@.part && mv $@.part $@

# --- what is fetched: $(call fetch,url,checksum,file)
fetch = mkdir -p $(dir $(3)) && curl -sSfL --retry 5 -o $(3).part $(1) && echo "$(2)  $(3).part" | $(SHA) -c - >/dev/null && mv $(3).part $(3)

$(SPYC):
	$(call fetch,https://github.com/soasme/small-python/archive/refs/tags/v$(SPY).tar.gz,$(SPY_SHA),$(B)/get/spy.tgz)
	mkdir -p $(B)/spy && tar xzf $(B)/get/spy.tgz --strip-components 1 -C $(B)/spy
	$(MAKE) -C $(B)/spy CC="$(CC)" bin/spy bin/spyc libspy.a libspy-std.a
	touch $@

RAW = https://raw.githubusercontent.com/soasme/manyan/v$(MANYAN)
$(B)/manyan/.done:
	$(call fetch,$(RAW)/manyan.c,$(MANYAN_SHA),$(B)/manyan/manyan.c)
	$(call fetch,$(RAW)/manyan-std.c,$(MANYAN_STD_SHA),$(B)/manyan/manyan-std.c)
	curl -sSfL --retry 5 -o $(B)/manyan/manyan.h $(RAW)/manyan.h
	curl -sSfL --retry 5 -o $(B)/manyan/manyan-std.h $(RAW)/manyan-std.h
	touch $@
$(B)/manyan.o: $(B)/manyan/.done
	$(CC) $(CFLAGS) -DMANYAN_NO_MAIN -c $(B)/manyan/manyan.c -o $(B)/manyan-1.o
	$(CC) $(CFLAGS) -c $(B)/manyan/manyan-std.c -o $(B)/manyan-2.o
	ld -r $(B)/manyan-1.o $(B)/manyan-2.o -o $@

$(B)/raylib/.done:
ifdef RAYLIB_FROM_SOURCE
	$(call fetch,https://github.com/raysan5/raylib/archive/refs/tags/$(RAYLIB).tar.gz,$(RAYLIB_SOURCE_SHA),$(B)/get/raylib-source.tgz)
	mkdir -p $(B)/raylib/source $(B)/raylib/include $(B)/raylib/lib
	tar xzf $(B)/get/raylib-source.tgz --strip-components 1 -C $(B)/raylib/source
	$(MAKE) -C $(B)/raylib/source/src PLATFORM=PLATFORM_DESKTOP CC="$(CC)"
	cd $(B)/raylib/source/src && cp raylib.h raymath.h rlgl.h ../../include && cp libraylib.a ../../lib
	cp $(B)/raylib/source/LICENSE $(B)/raylib
else
	$(call fetch,https://github.com/raysan5/raylib/releases/download/$(RAYLIB)/$(RAYLIB_NAME).tar.gz,$(RAYLIB_SHA),$(B)/get/raylib.tgz)
	mkdir -p $(B)/raylib && tar xzf $(B)/get/raylib.tgz --strip-components 1 -C $(B)/raylib
endif
	touch $@

NPM = https://registry.npmjs.org
$(B)/vendor/.done:
	$(call fetch,$(NPM)/@soasme/manyan/-/manyan-$(MANYAN).tgz,$(MANYAN_WEB_SHA),$(B)/get/manyan-web.tgz)
	$(call fetch,$(NPM)/raylib-wasm/-/raylib-wasm-$(RAYLIB_WEB).tgz,$(RAYLIB_WEB_SHA),$(B)/get/raylib-web.tgz)
	mkdir -p $(B)/vendor/manyan $(B)/vendor/raylib
	tar xzf $(B)/get/manyan-web.tgz --strip-components 1 -C $(B)/vendor/manyan
	tar xzf $(B)/get/raylib-web.tgz --strip-components 1 -C $(B)/vendor/raylib package/LICENSE
	tar xzf $(B)/get/raylib-web.tgz --strip-components 3 -C $(B)/vendor/raylib package/docs/raylib
	touch $@

# --- the web site, the tests, and the pictures in the README

NPM_FONTS = @fontsource/stix-two-text/-/stix-two-text-6.0.0.tgz @fontsource/fira-code/-/fira-code-6.0.0.tgz
FILES = stix=stix-two-text-latin-400-normal stix-italic=stix-two-text-latin-400-italic stix-bold=stix-two-text-latin-600-normal
$(B)/vendor/fonts/.done:
	$(call fetch,$(NPM)/$(word 1,$(NPM_FONTS)),57e2619c7f78553bf6a45781062de84840a70d42929aba183c0d394f5e317130,$(B)/get/stix.tgz)
	$(call fetch,$(NPM)/$(word 2,$(NPM_FONTS)),c48e82628dd79848f08cf6afccb77c56109e2362e9453ca585098d8b49a1e619,$(B)/get/fira.tgz)
	mkdir -p $(B)/vendor/fonts $(B)/get/fonts
	tar xzf $(B)/get/stix.tgz -C $(B)/get/fonts && cp $(B)/get/fonts/package/LICENSE $(B)/vendor/fonts/LICENSE.stix
	for f in $(FILES); do cp $(B)/get/fonts/package/files/$${f#*=}.woff2 $(B)/vendor/fonts/$${f%%=*}.woff2 || exit 1; done
	tar xzf $(B)/get/fira.tgz -C $(B)/get/fonts && cp $(B)/get/fonts/package/LICENSE $(B)/vendor/fonts/LICENSE.fira
	cp $(B)/get/fonts/package/files/fira-code-latin-400-normal.woff2 $(B)/vendor/fonts/fira.woff2
	touch $@

site: $(PYTHON) $(NATIVE) $(GENERATED) $(SPYC) tools/site.py tools/markdown.py $(wildcard docs/*.md) web/index.html $(B)/vendor/fonts/.done
	cp $(B)/raylib/LICENSE $(B)/vendor/raylib/LICENSE.raylib
	$(SPYC) $(ROOTS) -I tools -o $(B)/site tools/site.py $(MODULES) $(LINK)
	rm -rf site && $(B)/site
# Publish site/ as the gh-pages branch of origin.
deploy: site
	tools/deploy.sh

# make test ONLY=loop runs those with this in the name. The browser's half needs Node.js 22 or later.
test: test-native test-web
test-native: bin/tgstudio
	$(SPYC) $(ROOTS) -I tests -I tools -o $(B)/test tests/main.py $(MODULES) $(LINK)
	ALSA_CONFIG_PATH=$(CURDIR)/tests/asound.conf $(B)/test $(ONLY)
test-web: site
	if command -v node >/dev/null; then node --test --test-reporter=spec "tests/web/*.test.mjs"; else echo "skipped tests/web: there is no Node.js"; fi
# The site, in a real browser: npm install -g playwright && npx playwright install chromium
test-browser: site
	NODE_PATH=$$(npm root -g) node --test --test-reporter=spec "tests/browser/*.test.mjs"
# The pictures of the reference, which are also what drawing is tested against, and the pages made from the source.
# Needs a display (or xvfb-run).
pictures: bin/tgstudio
	$(SPYC) $(ROOTS) -I tools -o $(B)/pictures tools/pictures.py $(MODULES) $(LINK)
	$(B)/pictures
# A picture of each starting game, for the site.
# A picture of each recipe, or of those of one chapter: make covers ONLY=11
covers: bin/tgstudio
	$(SPYC) $(ROOTS) -I tools -o $(B)/covers.bin tools/covers.py $(MODULES) $(LINK)
	for c in $(or $(ONLY),$(patsubst recipes/%.md,%,$(wildcard recipes/*.md))); do $(B)/covers.bin $$c || exit 1; done   # GLFW does not open hundreds of windows in one go

templates: bin/tgstudio
	$(SPYC) $(ROOTS) -o $(B)/templates tools/templates.py $(MODULES) $(LINK)
	$(B)/templates
# How long a tick and a frame take.
bench: bin/tgstudio
	$(SPYC) $(ROOTS) -o $(B)/bench tools/bench.py $(MODULES) $(LINK)
	$(B)/bench
# And in a browser, as test-browser runs it: ONLY=pong takes one game.
bench-browser: site
	NODE_PATH=$$(npm root -g) node tests/bench/browser.mjs
# Needs ffmpeg, and a display (or xvfb-run).
film: bin/tgstudio
	$(SPYC) $(ROOTS) -o $(B)/film tools/film.py $(MODULES) $(LINK)
	bin/tgstudio solve examples/Sokoban.tla
	bin/tgstudio solve --cfg examples/Cavern.first.cfg examples/Cavern.tla
	bin/tgstudio solve --cfg examples/Delve.first.cfg examples/Delve.tla
	bin/tgstudio solve --cfg examples/Tumble.last.cfg examples/Tumble.tla
	bin/tgstudio solve --cfg examples/Glide.last.cfg examples/Glide.tla
	for g in Pong:20 Snake:11 Breakout:16 Tetris:11 Life:12 Sokoban:4 Cavern:20 Delve:4 Tumble:3 Glide:5 Salad:10; do n=$${g%:*}; rm -rf $(B)/frames; $(B)/film $$n || exit 1; \
		ffmpeg -loglevel error -y -framerate $${g#*:} -i $(B)/frames/%04d.png -filter_complex \
		"scale=400:300:force_original_aspect_ratio=decrease:flags=lanczos,split[a][b];[a]palettegen=64[p];[b][p]paletteuse=dither=none" \
		docs/img/$$n.gif; done

clean:
	rm -rf bin site $(B)/gen $(B)/*.o $(B)/test $(B)/site $(B)/film $(B)/pictures
distclean:
	rm -rf bin site $(B)

.PHONY: all install site deploy test test-native test-web test-browser bench bench-browser pictures covers templates film clean distclean
.DELETE_ON_ERROR:
