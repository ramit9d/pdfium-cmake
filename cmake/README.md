# Standalone CMake build for PDFium

This directory contains a self-contained CMake harness for PDFium that does
**not** require depot_tools, `gclient sync`, the Chromium tree, or the
upstream GN/Ninja toolchain. It produces a single `libpdfium.a` (or
`libpdfium.so`) plus the public C headers under `public/`.

## Offline-capable: dependencies are vendored

Every external library this harness builds (FreeType, HarfBuzz,
libjpeg-turbo, zlib, abseil-cpp, fast_float) is checked into
[`cmake/third_party/`](third_party/) at a pinned release tag — total
~43 MB. A fresh `git clone` of the repo gives you everything needed
to build offline:

* No `gclient sync` (which would pull ~10 GB of Chromium tree).
* No `FetchContent` network round-trip at configure time.
* No `brew install` / `apt install` of the heavy deps (only ICU
  remains a system requirement, see below).

If you delete `cmake/third_party/<lib>/`, the harness automatically
falls back to a `FetchContent_Declare(GIT_REPOSITORY …)` clone for that
one lib. So contributors who don't want to ship the vendored bytes can
opt out per-dep without breaking the build.

See [`cmake/third_party/README.md`](third_party/README.md) for pinned
tags, sizes, and the recipe for refreshing a vendored library to a
newer release.

## Why this exists

The canonical PDFium build is deeply coupled to Chromium: it expects
`//build`, `//base`, `//testing`, `//v8`, `//third_party/abseil-cpp`,
`//third_party/icu`, and a dozen other Chromium-tree directories to live
next to PDFium, populated by a `gclient sync` that downloads several GB
of source and toolchain. A first-time build typically takes hours.

This CMake harness extracts just the PDFium-specific source code, supplies
a 100-line stand-in for `build/build_config.h`, and wires every other
dependency to either a system install (default, fast) or an isolated
mini-library fetched at configure time (slower, fully bundled).

A clean build of the minimal profile finishes in roughly **one minute** on
an M-series Mac with system libs available.

## Quick start

```bash
brew install cmake ninja pkg-config \
             freetype harfbuzz icu4c@77 jpeg-turbo libpng abseil

cmake -S . -B build -G Ninja
cmake --build build -j
./build/pdfium_smoke testing/resources/annotation_highlight_long_content.pdf
```

On Debian/Ubuntu:

```bash
sudo apt install cmake ninja-build pkg-config \
                 libfreetype6-dev libharfbuzz-dev libicu-dev \
                 libjpeg-turbo8-dev zlib1g-dev libabsl-dev
```

## Build profile (current)

The default profile is the **minimal, fast** one (system libs everywhere
they are available; clean build ~1 min on Apple Silicon). The **fully
bundled** profile (every option `OFF`) takes longer on first configure
but produces a self-contained `libpdfium.a` with no system runtime
dependency on FreeType/JPEG/zlib.

| Feature             | Default | Fallback when system unavailable                  |
|---------------------|---------|---------------------------------------------------|
| AGG renderer        | always on | `third_party/agg23/` (vendored in checkout)     |
| LCMS2               | always bundled | `third_party/lcms/` (vendored)             |
| OpenJPEG 2          | always bundled | `third_party/libopenjpeg/` (vendored)      |
| FreeType            | system  | FetchContent → freetype.git VER-2-13-3 (~30 sec) |
| HarfBuzz            | system  | FetchContent → harfbuzz 10.4.0 (subset-only, ~30-60 sec) |
| ICU (icuuc)         | system  | wctype-based shim at `cmake/shim/unicode/uchar.h` (zero dep) |
| ICU (icuuc only)    | system  | (no fallback yet — must be system; see below)    |
| libjpeg-turbo       | system  | ExternalProject → libjpeg-turbo 3.0.4 (~1 min)   |
| zlib                | system  | FetchContent → zlib 1.3.1 (~10 sec)              |
| fast_float          | fetched | GitHub `fastfloat/fast_float` v8.0.0             |
| abseil-cpp          | system  | FetchContent → abseil-cpp 20250127.1 (~1-2 min)  |
| **V8 (JavaScript)** | OFF     | Phase 2 (see below)                              |
| **XFA forms**       | OFF     | Phase 2                                          |
| **Skia backend**    | OFF     | Phase 2                                          |
| **PartitionAlloc**  | OFF     | Phase 2                                          |

To build with **zero third-party runtime dependencies** (every
external library bundled or stubbed):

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

After this, `otool -L build/pdfium_smoke` (macOS) or
`ldd build/pdfium_smoke` (Linux) shows nothing but the OS frameworks
and the C/C++ runtime — no `libfreetype`, `libjpeg`, `libz`,
`libabsl_*`, `libharfbuzz`, or `libicuuc`. First-time configure +
build of this fully-isolated profile takes ~1.5 minutes on Apple
Silicon.

### How ICU is eliminated

`core/fxcrt/fx_extension.h` is the only file in the minimal-profile
build that uses ICU, and it calls just seven character-classification
helpers (`u_islower`, `u_isupper`, `u_tolower`, `u_toupper`,
`u_isalpha`, `u_isalnum`, `u_isspace`). Every one has a direct
equivalent in POSIX-mandated `<wctype.h>` (`iswlower`, `iswupper`,
etc.).

When `PDFIUM_USE_SYSTEM_ICU=OFF`, we route those `u_*` calls through a
small drop-in shim header at
[`cmake/shim/unicode/uchar.h`](shim/unicode/uchar.h) that wraps the
wctype equivalents. PDFium's `#include <unicode/uchar.h>` resolves to
our shim instead of ICU's, no source-tree edits needed.

Trade-off: the wctype path uses libc locale data instead of ICU's
canonical Unicode tables for codepoints above U+FFFF. For PDF
content-stream parsing and text extraction this is the standard
substitution; if you need bit-exact ICU semantics, leave
`PDFIUM_USE_SYSTEM_ICU=ON` (the default) and the system libicuuc gets
linked instead.

This means the AGG render path, all PDF parsing, font handling, rendering,
text extraction, form-flatten and the public `FPDF_*` C API are fully
functional. JavaScript embedded in PDFs is silently ignored (the V8 stub
returns "not supported"); XFA-only forms won't render.

## Sample binaries

The harness ships three small consumer programs that double as a smoke
matrix for the build. They link only against `pdfium::pdfium`, so they
also serve as minimal integration examples for embedders:

| Binary           | What it exercises                                  |
|------------------|----------------------------------------------------|
| `pdfium_smoke`   | Library init / shutdown + `FPDF_LoadDocument`      |
| `pdfium_render`  | AGG rasterizer, font handling, bitmap allocation   |
| `pdfium_text`    | `core/fpdftext`, cmap data, UTF-16 string output   |

Each is built unless `-DPDFIUM_BUILD_TESTS=OFF`. Usage:

```bash
# Init/parse only:
build/pdfium_smoke testing/resources/hello_world_2_pages_split_streams.pdf

# Render page 0 at 2x scale to PPM:
build/pdfium_render testing/resources/many_rectangles.pdf 0 2.0 > out.ppm

# Extract page text (UTF-8 to stdout):
build/pdfium_text testing/resources/hello_world_2_pages_split_streams.pdf 0
# → Hello, world!
#   Goodbye, world!
```

## Running the tests

The samples double as a CTest smoke matrix:

```bash
cmake -S . -B build -G Ninja
cmake --build build -j
ctest --test-dir build --output-on-failure
```

```
Test project /…/pdfium/build
    Start 1: pdfium.smoke    Passed   0.06 sec
    Start 2: pdfium.text     Passed   0.08 sec
    Start 3: pdfium.render   Passed   0.06 sec

100% tests passed, 0 tests failed out of 3
Total Test time (real) =   0.21 sec
```

Each test runs the corresponding sample binary against a stable PDF in
`testing/resources/` and (for `smoke`/`text`) regex-checks the expected
output. Disable with `-DPDFIUM_BUILD_TESTS=OFF`.

## Consuming pdfium downstream

After installing:

```bash
cmake --install build --prefix /opt/pdfium
```

other CMake projects can pick up `pdfium::pdfium` via `find_package`:

```cmake
find_package(pdfium CONFIG REQUIRED)
add_executable(myapp main.cc)
target_link_libraries(myapp PRIVATE pdfium::pdfium)
```

Configure with `-Dpdfium_DIR=/opt/pdfium/lib/cmake/pdfium` (or set
`CMAKE_PREFIX_PATH=/opt/pdfium`). The hand-written
`pdfium-config.cmake` re-discovers FreeType / ICU / HarfBuzz / abseil
via `find_dependency`, sets up an `IMPORTED STATIC` target with the
right include path, and adds the necessary platform frameworks
(`AppKit`, `CoreFoundation`, `CoreGraphics` on macOS;
`advapi32`/`gdi32`/`user32` on Windows) on its link interface.

## Configure-time options

See `cmake/modules/PdfiumOptions.cmake` for the authoritative list. The
high-impact ones:

```bash
# Build profile
cmake -S . -B build -DPDFIUM_BUILD_SHARED=ON      # libpdfium.so instead of .a
cmake -S . -B build -DPDFIUM_BUILD_TESTS=OFF      # skip the smoke binary

# Feature flags (Phase-2 hooks; see below)
cmake -S . -B build -DPDFIUM_ENABLE_V8=ON          # JavaScript
cmake -S . -B build -DPDFIUM_ENABLE_XFA=ON         # implies -DPDFIUM_ENABLE_V8=ON
cmake -S . -B build -DPDFIUM_ENABLE_SKIA=ON        # alternate renderer
cmake -S . -B build -DPDFIUM_USE_PARTITION_ALLOC=ON # Chromium allocator

# Dependency sourcing
cmake -S . -B build -DPDFIUM_USE_SYSTEM_FREETYPE=OFF  # fetch FreeType (slower)
cmake -S . -B build -DPDFIUM_FETCH_DEPS=OFF           # forbid FetchContent
```

## Layout

```
.
├── CMakeLists.txt                       <- top-level orchestrator
├── cmake/
│   ├── README.md                        <- this file
│   ├── modules/
│   │   ├── PdfiumOptions.cmake          <- user-facing build flags
│   │   ├── PdfiumDependencies.cmake     <- system libs + FetchContent fallbacks
│   │   ├── PdfiumOptionalFeatures.cmake <- V8 / Skia / XFA / PA scaffolding
│   │   ├── PdfiumBundledThirdParty.cmake <- agg23, lcms, libopenjpeg
│   │   └── PdfiumSources.cmake          <- per-module PDFium source lists
│   ├── shim/build/build_config.h        <- stand-in for Chromium's build/build_config.h
│   └── samples/pdfium_smoke.cc          <- minimal C-API smoke test
└── ...                                  <- the existing PDFium tree, unchanged
```

The harness adds **no edits** to the PDFium source tree. Every Chromium-ism
in the source code is satisfied either by `cmake/shim/build/build_config.h`
or by a `target_compile_definitions` flag (e.g. `USE_SYSTEM_ICUUC`,
`USE_SYSTEM_LIBJPEG`, `USE_SYSTEM_ZLIB`, `DEFINE_PS_TABLES_DATA`).

## Architectural choices

### Mini-libs, not the full Chromium tree

PDFium's GN build assumes the entire Chromium directory layout. A naive
port to CMake would either pull in `~10 GB` of Chromium source or rewrite
half the source. We do neither.

For each Chromium dependency we use, we extract a minimal isolated
library:

* **`build/build_config.h`** — replaced by a 100-line stand-in
  (`cmake/shim/build/build_config.h`) that supplies just the macros
  PDFium uses (`OS_*`, `ARCH_CPU_*`, `BUILDFLAG()`, `WCHAR_T_IS_*`,
  `COMPILER_GCC`, `COMPILER_MSVC`).
* **abseil-cpp** — only `flat_hash_set` and `inlined_vector` are
  referenced; system Homebrew package or FetchContent both work.
* **`fast_float`** — header-only, fetched from GitHub.
* **ICU, FreeType, HarfBuzz, libjpeg-turbo, zlib** — system installs
  (the standard "build PDF tooling" set is already on most dev boxes).

### One `libpdfium.a`, not many

Upstream's `component("pdfium")` produces a single library. We mirror that
by linking `OBJECT` libraries for the bundled third-party components
(`fx_agg`, `fx_lcms2`, `fx_libopenjpeg`) and folding them into the final
`pdfium` archive. External embedders see one file.

### `target_compile_definitions` over source patches

Several PDFium translation units have escape hatches like `USE_SYSTEM_*`
that switch between vendored and system include paths. We toggle these
at the dependency-target level (`pdfium_dep::icuuc` carries
`USE_SYSTEM_ICUUC`, etc.) so the source tree is never touched.

### `set_source_files_properties` for one-off translation-unit defines

`core/fxge/freetype/fx_freetype.cpp` needs `DEFINE_PS_TABLES_DATA` to
emit the Adobe glyph-list table data, which upstream PDFium gets from
its vendored FreeType build. We apply that single-TU define via CMake
rather than patching the source.

## Phase-2 work — fully bundled features

The flags `PDFIUM_ENABLE_V8`, `PDFIUM_ENABLE_XFA`, `PDFIUM_ENABLE_SKIA`,
and `PDFIUM_USE_PARTITION_ALLOC` are wired up in
`PdfiumOptionalFeatures.cmake` but their full implementation requires
significant additional work. Each is treated as an isolated mini-lib:

### V8 (JavaScript)

* **Strategy:** wrap the community CMake adapter for V8
  (e.g. <https://github.com/bnoordhuis/v8-cmake>). PDFium needs only
  the `cppgc` headers and the V8 isolate API, not the full Blink
  embedding.
* **Wire-up:** add `PDFIUM_FXJS_V8_SOURCES` in `PdfiumSources.cmake`
  with the ~98 source files the GN build adds when `pdf_enable_v8=true`,
  swap `PDFIUM_FXJS_STUB_SOURCES` for it under
  `if(PDFIUM_ENABLE_V8)`, and link `pdfium_feature::v8`.
* **Cost:** first build adds ~1-3 hours (V8 itself). Subsequent
  incrementals are fast.

### Skia renderer

* **Strategy:** Skia ships a CMake config as of 2024. Ask the user to
  build/install Skia separately, then `find_package(Skia CONFIG)`.
* **Wire-up:** add the `core/fxge/skia/*` sources, the `PDF_USE_SKIA`
  define on `pdfium_feature::skia`, and (if `PDFIUM_ENABLE_RUST_PNG=ON`)
  swap `libpng_png_decoder.cpp` for `skia_png_decoder.cpp`.

### XFA forms

* **Implies:** `PDFIUM_ENABLE_V8`.
* **Wire-up:** add the entire `xfa/` source tree to
  `PdfiumSources.cmake`: `xfa/fde`, `xfa/fwl`, `xfa/fgas/{crt,font,layout,graphics}`,
  `xfa/fxfa/{,formcalc,layout,parser}`, plus
  `core/fxcrt/css/`, `core/fxcrt/cfx_memorystream.cpp`,
  `fpdfsdk/fpdfxfa/`, `fxbarcode/`. Also enable
  `PDF_ENABLE_XFA_BMP`, `PDF_ENABLE_XFA_GIF`, `PDF_ENABLE_XFA_PNG`,
  `PDF_ENABLE_XFA_TIFF` and add the corresponding fxcodec sources +
  `third_party:libtiff` (system).

### PartitionAlloc

* **Strategy:** vendor `base/allocator/partition_allocator/` as a
  standalone library under `third_party/partition_alloc/` with its own
  CMakeLists. The subsystem builds without the rest of `//base`.
* **Wire-up:** swap `fx_memory_malloc.cpp` for `fx_memory_pa.cpp` in
  `PDFIUM_FXCRT_SOURCES` under `if(PDFIUM_USE_PARTITION_ALLOC)`.
  Define `PDF_USE_PARTITION_ALLOC` (already on `pdfium_feature::pa`).

## Cross-platform testing with Docker

A minimal Ubuntu 24.04 build container lives at
[`cmake/docker/Dockerfile.ubuntu`](docker/Dockerfile.ubuntu) for verifying
the Linux code paths without leaving your host machine:

```bash
# Build the image once.
docker build -t pdfium-build -f cmake/docker/Dockerfile.ubuntu .

# Run a system-deps build (~70 sec on Apple Silicon Docker Desktop):
mkdir -p build-docker
docker run --rm \
  -v "$(pwd):/src:ro" \
  -v "$(pwd)/build-docker:/work" \
  pdfium-build /src/cmake/docker/build.sh

# Or a fully-bundled build (~3 min including FetchContent of HarfBuzz etc.):
docker run --rm \
  -v "$(pwd):/src:ro" \
  -v "$(pwd)/build-docker:/work" \
  pdfium-build /src/cmake/docker/build.sh \
    -DPDFIUM_USE_SYSTEM_FREETYPE=OFF \
    -DPDFIUM_USE_SYSTEM_JPEG=OFF \
    -DPDFIUM_USE_SYSTEM_ZLIB=OFF \
    -DPDFIUM_USE_SYSTEM_ABSL=OFF \
    -DPDFIUM_USE_SYSTEM_HARFBUZZ=OFF
```

The bind mount of `/src` is read-only so an in-tree build can't pollute
the host. Build artifacts land in `./build-docker/build-cmake/`.

The container ships with the same toolchain and system packages listed
in the Quick start section above; running `build.sh` does
`cmake … && cmake --build … && ctest`. Both system-deps and
fully-bundled profiles have been verified end-to-end on Linux,
producing a working `libpdfium.a` and 3/3 passing tests. The
ldd-clean fully-bundled build only retains `libicuuc.so` /
`libicudata.so` / `libstdc++.so` / `libc.so` as runtime dependencies.

For x86_64 Linux verification, add `--platform=linux/amd64` to both
`docker build` and `docker run`. Docker Desktop on Apple Silicon will
run the resulting amd64 container under QEMU emulation; the build is
slower but exercises a different compiler version, libc, and
instruction set than the host arm64 path.

## Dependency coverage

Every external symbol the minimal-profile build references is satisfied
by exactly one of the categories below. This list was generated by
recursively scanning every `#include` across the 457 compiled
translation units; you can re-run it any time the upstream source tree
changes.

| Source                                                    | Status |
|-----------------------------------------------------------|--------|
| **In-tree, always vendored** (no fetch)                   |        |
| `third_party/agg23/` (AGG 2.3 rasterizer)                 | ✅ shipped |
| `third_party/lcms/` (Little CMS 2)                        | ✅ shipped |
| `third_party/libopenjpeg/` (OpenJPEG 2)                   | ✅ shipped |
| `third_party/freetype/include/pstables.h` (Adobe glyphs)  | ✅ shipped |
| `third_party/fast_float/src/` (PDFium-canonical path)     | ✅ vendored v8.0.0 |
| `third_party/abseil-cpp/` (PDFium-canonical path)         | ✅ vendored 20250127.1 |
| **Vendored under `cmake/third_party/` + dual-sourced**    |        |
| FreeType                                                  | ✅ vendored VER-2-13-3 / system / FetchContent |
| HarfBuzz                                                  | ✅ vendored 10.4.0 / system / FetchContent |
| libjpeg-turbo                                             | ✅ vendored 3.0.4 / system / ExternalProject |
| zlib                                                      | ✅ vendored 1.3.1 / system / FetchContent |
| **System-or-shim**                                        |        |
| ICU (icuuc)                                               | ✅ system / wctype shim — `PDFIUM_USE_SYSTEM_ICU` toggle |
| **Toolchain-provided**                                    |        |
| C++20 standard library, POSIX, SIMD intrinsics            | ✅ from compiler |
| Apple `CoreFoundation`/`CoreGraphics`/`AppKit`            | ✅ macOS frameworks |
| Win32 GDI/GDI+/wincrypt                                   | ✅ Windows SDK |
| **Resolved by harness**                                   |        |
| `build/build_config.h`                                    | ✅ `cmake/shim/build/build_config.h` |
| `<unicode/uchar.h>` (in stub mode)                        | ✅ `cmake/shim/unicode/uchar.h` |

PDFium source code that includes `third_party/skia/...` or
`third_party/zlib/zlib.h` (vendored variant) sits behind compile-time
gates (`#if defined(PDF_USE_SKIA)`, `#if !defined(USE_SYSTEM_ZLIB)`)
that the minimal profile never enables, so those headers are never
actually opened by the build.

## Verification matrix

| Platform     | Arch    | Compiler        | System-deps | Bundled    |
|--------------|---------|-----------------|-------------|------------|
| macOS 14+    | arm64   | Apple Clang 21  | ✅ verified | ✅ verified |
| Ubuntu 24.04 | aarch64 | gcc 13          | ✅ verified | ✅ verified |
| Ubuntu 24.04 | x86_64  | gcc 13          | ✅ verified | ✅ verified |
| Windows 11   | x86_64  | clang-cl / MSVC | not tested  | not tested |

The `.github/workflows/cmake.yml` workflow runs the macOS-arm64 and
Ubuntu-x86_64 cells automatically on every PR that touches
`CMakeLists.txt`, `cmake/`, or the workflow itself. Each cell
configures, builds, runs CTest, then installs the library and verifies
that downstream `find_package(pdfium CONFIG)` resolves and links a
tiny consumer program — locking in the full embed flow as a CI gate.

## Limitations & known issues

* **Windows untested.** The Win32 code paths are wired up
  in `PdfiumSources.cmake` (the `if(WIN32)` branches mirror upstream
  BUILD.gn) but haven't been built end-to-end. macOS, Linux/aarch64,
  and Linux/x86_64 are all verified.
* **No PDFium unit tests.** Upstream's `pdfium_unittests` and
  `pdfium_embeddertests` rely on gtest infrastructure under
  `testing/` that pulls in additional Chromium scaffolding. Out of
  scope for the minimal harness; the smoke binary covers
  basic-link integration.
* **No code generation.** PDFium has no generated sources (cmaps,
  fontdata, etc. are all checked in), so we don't need a code-gen
  step. If upstream introduces one, this harness will need extension.

## License

The CMake harness itself (everything under `cmake/` and the top-level
`CMakeLists.txt`) is released under the same BSD-style license as
PDFium itself — see [`LICENSE`](../LICENSE) at the repository root.

This harness builds PDFium and bundles several third-party libraries.
Each retains its own license:

| Library      | License        |
|--------------|----------------|
| FreeType     | FreeType / GPL2 dual license |
| HarfBuzz     | MIT            |
| ICU          | Unicode / ICU  |
| libjpeg-turbo | IJG / BSD     |
| zlib         | zlib license   |
| abseil-cpp   | Apache 2.0     |
| fast_float   | Apache 2.0 / MIT / BSL-1.0 |
| AGG 2.3      | Modified BSD   |
| Little CMS 2 | MIT            |
| OpenJPEG 2   | BSD-2-Clause   |

When distributing a binary built with `PDFIUM_USE_SYSTEM_*=OFF`, ensure
you ship the appropriate license notices for the bundled libs.
