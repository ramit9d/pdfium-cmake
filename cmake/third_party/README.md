# Vendored dependencies

This directory holds clean release-tag clones of every external dependency
the standalone CMake harness relies on. They are checked into the repo
so the build is fully offline-capable from a fresh `git clone` — no
`gclient sync`, no `FetchContent` network round-trip, no Homebrew /
apt install required.

## Pinned versions

### Vendored under `cmake/third_party/`

These libraries are referenced by CMake link rules but never appear in
PDFium source files as a `#include "third_party/..."` quoted path, so
their physical location is a harness implementation detail.

| Subdir          | Upstream                                              | Pinned tag       |
|-----------------|-------------------------------------------------------|------------------|
| `zlib/`         | <https://github.com/madler/zlib>                      | `v1.3.1`         |
| `libjpeg-turbo/`| <https://github.com/libjpeg-turbo/libjpeg-turbo>      | `3.0.4`          |
| `freetype/`     | <https://gitlab.freedesktop.org/freetype/freetype>    | `VER-2-13-3`     |
| `harfbuzz/`     | <https://github.com/harfbuzz/harfbuzz>                | `10.4.0`         |

### Vendored under upstream-canonical paths (`third_party/<name>/`)

PDFium source files reference these libraries via quoted `third_party/...`
includes that match the layout `gclient sync` would produce. Vendoring
at exactly those paths means the build's existing `PDFIUM_ROOT` include
already resolves the headers — no symlink staging, no extra include
paths.

| Path                                  | Upstream                                       | Pinned tag       |
|---------------------------------------|------------------------------------------------|------------------|
| [`../../third_party/fast_float/src/`](../../third_party/fast_float/src/) | <https://github.com/fastfloat/fast_float> | `v8.0.0`     |
| [`../../third_party/abseil-cpp/`](../../third_party/abseil-cpp/)         | <https://github.com/abseil/abseil-cpp>     | `20250127.1` |

Total checked-in size: ~43 MB across all six libraries.

## How CMake consumes them

`cmake/modules/PdfiumDependencies.cmake` uses a small wrapper,
`_pdfium_declare_dep()`, that prefers the vendored copy via
`FetchContent_Declare(SOURCE_DIR=…)` when the subdir exists, and falls
back to a `GIT_REPOSITORY` clone only when it doesn't. So:

* Repo intact (default) → instant configure, zero network calls.
* Vendor dir deleted   → CMake auto-fetches at configure time, exactly
                          like before. The harness still works for
                          contributors who don't want to ship the
                          vendored bytes.

## Refreshing a pinned version

```bash
# 1. Replace the directory with a fresh clone at the new tag.
cd cmake/third_party
rm -rf <name>
git clone --depth 1 --branch <new-tag> <upstream-url> <name>
rm -rf <name>/.git <name>/test* <name>/doc*  # optional cleanup

# 2. Update the same tag string in cmake/modules/PdfiumDependencies.cmake
#    (the GIT_TAG argument to _pdfium_declare_dep). This is what gets used
#    when someone deletes the vendored copy and wants the fallback fetch.

# 3. Update the table above and rebuild + test.
cmake --build build && ctest --test-dir build
```

## Why these directories aren't under `third_party/`

Upstream PDFium's `third_party/freetype/`, `third_party/harfbuzz/`,
`third_party/abseil-cpp/`, etc. are populated by `gclient sync` at
specific Chromium revisions. If we dropped our vendored copies in
those paths they would conflict with anyone who later runs `gclient`
to switch to the GN build. Keeping our copies under `cmake/third_party/`
is namespace-clean — both build systems can coexist on the same
checkout.

## Licenses

Each subdirectory retains its upstream license file. See the
"License" section in [`../README.md`](../README.md) for the per-lib
license summary.
