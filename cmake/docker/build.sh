#!/usr/bin/env bash
# Copyright 2026 The PDFium CMake Build Authors
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
#
# Build script run inside the Ubuntu container. Configures, builds, and
# runs the CTest smoke matrix against the source tree bind-mounted at /src.
#
# Args (optional): any extra -D... flags are passed to cmake. e.g.:
#   build.sh -DPDFIUM_USE_SYSTEM_HARFBUZZ=OFF

set -euo pipefail

SRC=${SRC:-/src}
BUILD=${BUILD:-/work/build-cmake}

echo "::group:: configure"
cmake -S "$SRC" -B "$BUILD" -G Ninja "$@"
echo "::endgroup::"

echo "::group:: build"
time cmake --build "$BUILD" -j
echo "::endgroup::"

echo "::group:: ctest"
ctest --test-dir "$BUILD" --output-on-failure
echo "::endgroup::"

echo "::group:: artifact summary"
ls -la "$BUILD/libpdfium.a" "$BUILD/pdfium_smoke" "$BUILD/pdfium_render" \
       "$BUILD/pdfium_text" 2>&1 || true
echo
echo "Linkage of pdfium_smoke (system libs only — bundled deps fold into .a):"
ldd "$BUILD/pdfium_smoke" 2>&1 | head -20 || true
echo "::endgroup::"
