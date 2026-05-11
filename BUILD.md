# Building PDFium with CMake

This is the standalone CMake build for PDFium. It does **not** require
`depot_tools`, `gclient sync`, or the Chromium tree — every dependency is
either vendored in this repo, available from the system, or fetched on
demand. A clean build of the default profile takes about a minute on a
modern laptop.

> If you came here from upstream PDFium's own docs and want the canonical
> GN/Ninja build, see [`README.md`](README.md). This file is the parallel
> CMake harness shipped alongside it.

For the design rationale and per-module architecture, see
[`cmake/README.md`](cmake/README.md). This file focuses on *how to build*.

---

## At a glance

```bash
git clone <this-repo> pdfium
cd pdfium

cmake -S . -B build -G Ninja
cmake --build build -j
ctest --test-dir build
```

Expected output: `build/libpdfium.a`, three sample binaries
(`pdfium_smoke`, `pdfium_render`, `pdfium_text`), and three passing tests.

---

## Prerequisites

You need a C++20 toolchain, CMake ≥ 3.20, and Ninja. Everything else has a
vendored fallback in this repo, so the only **strictly required** system
packages are the toolchain and a build generator.

### macOS

```bash
brew install cmake ninja pkg-config
# Optional — only needed for the system-deps profile (faster builds):
brew install freetype harfbuzz icu4c@77 jpeg-turbo abseil
```

### Debian / Ubuntu

```bash
sudo apt-get install -y \
    build-essential cmake ninja-build pkg-config
# Optional — only for the system-deps profile:
sudo apt-get install -y \
    libfreetype6-dev libharfbuzz-dev libicu-dev \
    libjpeg-turbo8-dev zlib1g-dev libabsl-dev
```

### Windows

Untested. The `if(WIN32)` branches mirror upstream PDFium's `BUILD.gn`
(GDI/GDI+/Win32 paths) but no end-to-end Windows verification has been
done. Patches welcome.

---

## Build profiles

The harness supports two distinct build profiles. They produce the same
public API; only the dependency origin differs.

### Profile 1: System dependencies (default, fastest)

Links against system-installed libraries (Homebrew on macOS, apt on
Linux). Configure is ~5 sec; clean build ~1 min on Apple Silicon.

```bash
cmake -S . -B build -G Ninja
cmake --build build -j
```

### Profile 2: Fully bundled (zero third-party runtime deps)

Builds every external library from in-tree vendored sources.
First-time configure ~10 sec; clean build ~1.5 min. The resulting
`libpdfium.a` has no third-party shared-library dependencies — only
the OS C/C++ runtime and platform frameworks.

```bash
cmake -S . -B build -G Ninja \
    -DPDFIUM_USE_SYSTEM_FREETYPE=OFF \
    -DPDFIUM_USE_SYSTEM_JPEG=OFF \
    -DPDFIUM_USE_SYSTEM_ZLIB=OFF \
    -DPDFIUM_USE_SYSTEM_ABSL=OFF \
    -DPDFIUM_USE_SYSTEM_HARFBUZZ=OFF \
    -DPDFIUM_USE_SYSTEM_ICU=OFF
cmake --build build -j
```

Verify the runtime is clean of third-party deps:

```bash
otool -L build/pdfium_smoke   # macOS
ldd      build/pdfium_smoke   # Linux
```

You should see only OS frameworks (CoreFoundation/AppKit on macOS;
linux-vdso/ld-linux on Linux), `libc++`/`libstdc++`, and `libc`. No
`libfreetype`, `libharfbuzz`, `libicu`, `libjpeg`, `libpng`, `libz`,
or `libabsl`.

---

## CMake options reference

All options below are passed at configure time:
`cmake -S . -B build -G Ninja -D<option>=<value> ...`

### Build-shape flags

| Option                | Default | Effect                                              |
|-----------------------|---------|-----------------------------------------------------|
| `PDFIUM_BUILD_SHARED` | `OFF`   | Build `libpdfium.so` instead of `libpdfium.a`       |
| `PDFIUM_BUILD_TESTS`  | `ON`    | Compile the three sample binaries + register CTest  |

### Dependency-sourcing flags

Each `PDFIUM_USE_SYSTEM_*` option toggles between system install (`ON`)
and the in-tree vendored copy under `cmake/third_party/` or
`third_party/` (`OFF`). When the vendored copy is missing,
`FetchContent` clones the upstream tag as a fallback.

| Option                          | Default | When ON                                             | When OFF                                        |
|---------------------------------|---------|-----------------------------------------------------|-------------------------------------------------|
| `PDFIUM_USE_SYSTEM_FREETYPE`    | `ON`    | `find_package(Freetype)`                            | Build `cmake/third_party/freetype/` (VER-2-13-3) |
| `PDFIUM_USE_SYSTEM_HARFBUZZ`    | `ON`    | `pkg_check_modules(harfbuzz harfbuzz-subset)`       | Build `cmake/third_party/harfbuzz/` (10.4.0, subset-only) |
| `PDFIUM_USE_SYSTEM_ICU`         | `ON`    | Find/link system libicuuc                           | Use `cmake/shim/unicode/uchar.h` (wctype-based stub) |
| `PDFIUM_USE_SYSTEM_JPEG`        | `ON`    | `find_package(JPEG)`                                | Build `cmake/third_party/libjpeg-turbo/` (3.0.4) |
| `PDFIUM_USE_SYSTEM_ZLIB`        | `ON`    | `find_package(ZLIB)`                                | Build `cmake/third_party/zlib/` (1.3.1) |
| `PDFIUM_USE_SYSTEM_ABSL`        | `ON`    | `find_package(absl)`                                | Build `third_party/abseil-cpp/` (20250127.1) |
| `PDFIUM_FETCH_DEPS`             | `ON`    | Allow `FetchContent` fallback when vendored missing | Hard-fail if a dep is unresolvable               |

`fast_float` is always vendored at `third_party/fast_float/src/`
(no toggle — it's a 384 KB header-only library).

### Phase-2 feature flags

These are scaffolded but not yet wired up end-to-end. Each requires
significant additional work to bring online; see
[`cmake/modules/PdfiumOptionalFeatures.cmake`](cmake/modules/PdfiumOptionalFeatures.cmake)
for per-feature notes.

| Option                          | Default | What it would enable                  |
|---------------------------------|---------|---------------------------------------|
| `PDFIUM_ENABLE_V8`              | `OFF`   | JavaScript inside PDFs (V8 isolate)   |
| `PDFIUM_ENABLE_XFA`             | `OFF`   | XFA forms (implies V8)                |
| `PDFIUM_ENABLE_SKIA`            | `OFF`   | Skia rendering backend (alongside AGG) |
| `PDFIUM_USE_PARTITION_ALLOC`    | `OFF`   | Chromium's PartitionAlloc allocator   |

The default profile uses AGG for rendering, no JavaScript, no XFA, and
plain `malloc`. This is the smallest functional PDFium configuration —
PDF rendering and text extraction work fully; only embedded JavaScript
in PDFs and XFA forms are unsupported.

---

## Common build scenarios

### "I just want to render PDFs"

```bash
cmake -S . -B build -G Ninja && cmake --build build -j
./build/pdfium_render input.pdf 0 2.0 > page0.ppm
```

### "Reproducible build with no external deps"

```bash
cmake -S . -B build -G Ninja \
    -DPDFIUM_USE_SYSTEM_FREETYPE=OFF \
    -DPDFIUM_USE_SYSTEM_JPEG=OFF \
    -DPDFIUM_USE_SYSTEM_ZLIB=OFF \
    -DPDFIUM_USE_SYSTEM_ABSL=OFF \
    -DPDFIUM_USE_SYSTEM_HARFBUZZ=OFF \
    -DPDFIUM_USE_SYSTEM_ICU=OFF
cmake --build build -j
```

### "Debug build for stepping through PDFium internals"

```bash
cmake -S . -B build-debug -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build-debug -j
lldb build-debug/pdfium_smoke
```

### "Build a shared library for dynamic loading"

```bash
cmake -S . -B build -G Ninja -DPDFIUM_BUILD_SHARED=ON
cmake --build build -j
# build/libpdfium.dylib (macOS) or build/libpdfium.so (Linux)
```

### "Build offline behind an air-gapped network"

The default profile uses only system packages and vendored sources —
no network access required. Add `-DPDFIUM_FETCH_DEPS=OFF` to fail fast
if any dep is unexpectedly unresolvable (e.g., if you've deleted a
vendored subdir):

```bash
cmake -S . -B build -G Ninja -DPDFIUM_FETCH_DEPS=OFF
```

### "Build inside a Linux container from macOS / Windows"

```bash
docker build -t pdfium-build -f cmake/docker/Dockerfile.ubuntu .
docker run --rm \
    -v "$(pwd):/src:ro" \
    -v "$(pwd)/build-docker:/work" \
    pdfium-build /src/cmake/docker/build.sh
```

The bind mount is read-only so an in-tree build can't pollute the host.

---

## Build outputs

```
build/
├── libpdfium.a              ← the library (10 MB on macOS arm64)
├── pdfium_smoke             ← initialization smoke test
├── pdfium_render            ← page-to-PPM renderer (exercises AGG)
├── pdfium_text              ← UTF-8 text extractor
├── pdfium-config.cmake      ← downstream find_package() entry point
├── pdfium-config-version.cmake
└── compile_commands.json    ← clangd / IDE integration
```

The three `pdfium_*` binaries are also CTest tests:

```bash
ctest --test-dir build --output-on-failure
# Test #1: pdfium.smoke    Passed
# Test #2: pdfium.text     Passed
# Test #3: pdfium.render   Passed
```

---

## Installing & embedding

```bash
cmake --install build --prefix /opt/pdfium
```

Lays out the prefix as:

```
/opt/pdfium/
├── lib/libpdfium.a
├── lib/cmake/pdfium/{pdfium-config,pdfium-config-version}.cmake
└── include/pdfium/{fpdfview,fpdf_text,fpdf_doc,...}.h
```

Downstream CMake projects pick it up via `find_package`:

```cmake
find_package(pdfium CONFIG REQUIRED)
add_executable(myapp main.cc)
target_link_libraries(myapp PRIVATE pdfium::pdfium)
```

Configure the consumer with `-Dpdfium_DIR=/opt/pdfium/lib/cmake/pdfium`
(or set `CMAKE_PREFIX_PATH=/opt/pdfium`). The exported config
auto-discovers FreeType / HarfBuzz / ICU / abseil and adds the right
platform frameworks (`AppKit`/`CoreFoundation`/`CoreGraphics` on macOS,
`advapi32`/`gdi32`/`user32` on Windows) on its link interface.

---

## Verifying a build

### Quick three-tier smoke matrix

```bash
# Tier 1 — does the library link and initialize?
./build/pdfium_smoke
# pdfium smoke test: library initialized

# Tier 2 — does text extraction work?
./build/pdfium_text testing/resources/hello_world_2_pages_split_streams.pdf 0
# Hello, world!
# Goodbye, world!

# Tier 3 — does the AGG renderer produce real output?
./build/pdfium_render testing/resources/many_rectangles.pdf 0 1.0 > out.ppm
# rendering ... at 200x300 (page is 200.0x300.0 pt, scale=1.00)
file out.ppm
# out.ppm: Netpbm image data, size = 200 x 300, raw, pixmap
```

### CTest gate (CI-friendly)

```bash
ctest --test-dir build --output-on-failure
```

---

## Performance reference (Apple Silicon M-series)

| Profile           | Configure | Build  | Total |
|-------------------|-----------|--------|-------|
| System deps       | ~5 sec    | ~55 sec | ~1 min |
| Fully bundled     | ~10 sec   | ~85 sec | ~1.5 min |
| Linux Docker (system, aarch64 native) | ~5 sec | ~70 sec | ~1.2 min |
| Linux Docker (bundled, aarch64 native) | ~10 sec | ~100 sec | ~1.8 min |

Incremental builds (after touching one source file) take a few seconds
regardless of profile — Ninja dependency tracking is precise.

---

## Troubleshooting

### `Could not find a package configuration file provided by "absl"`

You enabled `PDFIUM_USE_SYSTEM_ABSL=ON` (the default) but abseil isn't
installed. Either install it (`brew install abseil` /
`apt install libabsl-dev`) or switch to the vendored copy:
`-DPDFIUM_USE_SYSTEM_ABSL=OFF`.

### `<unicode/uchar.h>` or `'icu-uc' not found`

Same pattern as abseil — install (`brew install icu4c@77` /
`apt install libicu-dev`) or use the wctype shim:
`-DPDFIUM_USE_SYSTEM_ICU=OFF`.

### `/opt/anaconda3/lib/cmake/absl/abslConfig.cmake` is being used unexpectedly

If you have Anaconda or Conda, `find_package(absl)` may pick up its
abseil before Homebrew's. Force the FetchContent path:
`-DPDFIUM_USE_SYSTEM_ABSL=OFF`.

### Build hits a `c++20` feature error

Your compiler is too old. macOS needs Xcode ≥ 15; Linux needs gcc ≥ 12
or clang ≥ 15. Check with `cmake --version` (must be ≥ 3.20) and
`c++ --version`.

### Symbol-not-found errors when linking a downstream consumer

The exported `pdfium-config.cmake` re-runs `find_package` for FreeType /
ICU / HarfBuzz / abseil. If those aren't installed where you ran
`cmake --install`, downstream linking will fail. Either install the
deps in the consumer environment too, or build with the fully-bundled
profile so all symbols fold into `libpdfium.a` at the producer end.

### `c2be9cc` or other Docker version mismatches

The provided Dockerfile pins `ubuntu:24.04`. If your Docker is older
than 25.x, the multi-platform image build may fail; fall back to a
plain `docker build` (no `buildx`).

---

## Where to learn more

- [`cmake/README.md`](cmake/README.md) — design rationale, source-set mapping,
  why we need a `build/build_config.h` shim, why ICU has a wctype stub
- [`cmake/third_party/README.md`](cmake/third_party/README.md) — pinned
  vendor versions and the recipe for refreshing them
- [`cmake/docker/`](cmake/docker/) — Linux container build env
- [`.github/workflows/cmake.yml`](.github/workflows/cmake.yml) — the
  CI matrix that exercises this harness on every PR
- [`README.md`](README.md) — upstream PDFium's docs (GN/Ninja build,
  testing infrastructure, code-coverage guidance)

---

## License

This CMake harness is BSD-licensed, matching upstream PDFium. Each
vendored library under `cmake/third_party/` and `third_party/` retains
its upstream license file (FreeType: FTL; HarfBuzz: MIT; abseil-cpp:
Apache-2.0; libjpeg-turbo: BSD-style; zlib: zlib license; fast_float:
Apache-2.0/MIT/BOOST tri-license).
