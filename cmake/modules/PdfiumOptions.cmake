# Copyright 2026 The PDFium CMake Build Authors
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
#
# User-tunable options for the standalone CMake build.
#
# This build is split into two profiles:
#
#   * MINIMAL (default, fast): AGG renderer, no Skia, no V8, no XFA forms,
#     plain malloc allocator. Builds in a few minutes from a vanilla checkout.
#
#   * FEATURE-FULL (opt-in via the PDFIUM_ENABLE_* flags below): Each flag
#     adds a Chromium-extracted mini-lib (V8, Skia, PartitionAlloc) as an
#     isolated dependency. None of these pulls in the full Chromium browser
#     tree — each is sourced from its own upstream/wrapper repo and built
#     as a standalone library that PDFium links to.

# ---- Build profile (what to ship) -------------------------------------------
option(PDFIUM_BUILD_SHARED      "Build pdfium as a shared library (else static)" OFF)
option(PDFIUM_BUILD_TESTS       "Build pdfium_test sample binary" ON)

# ---- Feature flags (Chromium-extracted mini-libs) ---------------------------
# Each of these, when ON, pulls in an isolated dependency. See
# cmake/modules/PdfiumOptionalFeatures.cmake for the resolution logic.

option(PDFIUM_ENABLE_V8
  "Enable JavaScript support via V8. Requires a V8 install or v8-cmake fetch."
  OFF)

option(PDFIUM_ENABLE_XFA
  "Enable XFA forms support. Implies PDFIUM_ENABLE_V8."
  OFF)

option(PDFIUM_ENABLE_SKIA
  "Enable Skia rendering backend (alongside or instead of AGG)."
  OFF)

option(PDFIUM_USE_PARTITION_ALLOC
  "Route allocations through Chromium's PartitionAlloc instead of malloc."
  OFF)

# ---- Dependency sourcing ----------------------------------------------------
# Each dependency can be system-provided or fetched at configure time. System
# is faster (~5 sec configure); FetchContent gives full source isolation but
# adds 30 sec - several minutes on first configure depending on the lib.

option(PDFIUM_FETCH_DEPS
  "Fall back to FetchContent for any dependency that is not already on the system"
  ON)
option(PDFIUM_USE_SYSTEM_FREETYPE "Link against system FreeType" ON)
option(PDFIUM_USE_SYSTEM_HARFBUZZ "Link against system HarfBuzz" ON)
option(PDFIUM_USE_SYSTEM_ICU      "Link against system ICU" ON)
option(PDFIUM_USE_SYSTEM_JPEG     "Link against system libjpeg / libjpeg-turbo" ON)
option(PDFIUM_USE_SYSTEM_ZLIB     "Link against system zlib" ON)
option(PDFIUM_USE_SYSTEM_ABSL     "Link against system abseil-cpp" ON)

# ---- Internal consistency checks --------------------------------------------
if(PDFIUM_ENABLE_XFA AND NOT PDFIUM_ENABLE_V8)
  message(FATAL_ERROR
    "PDFIUM_ENABLE_XFA=ON requires PDFIUM_ENABLE_V8=ON (XFA depends on V8 JS).")
endif()

# Surface the resolved profile to the user up front.
message(STATUS "PDFium build profile:")
message(STATUS "  shared library    : ${PDFIUM_BUILD_SHARED}")
message(STATUS "  V8 (JavaScript)   : ${PDFIUM_ENABLE_V8}")
message(STATUS "  XFA forms         : ${PDFIUM_ENABLE_XFA}")
message(STATUS "  Skia backend      : ${PDFIUM_ENABLE_SKIA}")
message(STATUS "  PartitionAlloc    : ${PDFIUM_USE_PARTITION_ALLOC}")
message(STATUS "  fetch missing deps: ${PDFIUM_FETCH_DEPS}")
