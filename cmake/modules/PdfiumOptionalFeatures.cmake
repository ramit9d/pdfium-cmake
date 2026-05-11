# Copyright 2026 The PDFium CMake Build Authors
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
#
# Resolution logic for opt-in PDFium features (V8, Skia, XFA, PartitionAlloc).
#
# Each feature is treated as an isolated mini-library extracted from Chromium.
# When a flag is ON we either:
#   1. Find the system install (fast, recommended)
#   2. Fetch a community CMake wrapper (slow first-time, fully bundled)
#
# We never pull the full Chromium tree. The wrappers below each carve out one
# Chromium subsystem and expose it as a standalone CMake target.
#
# NOTE: Phase-2 work. The flags compile, but the full source-set additions
# they imply (xfa/, fxjs V8 paths, fxge skia paths) are not yet wired up
# in PdfiumSources.cmake. Each branch below documents what still needs to
# happen to make the feature usable end-to-end.

include(FetchContent)

# Outputs (interface targets aliased into pdfium_feature::*) -----------------
add_library(pdfium_feature_v8     INTERFACE)
add_library(pdfium_feature_skia   INTERFACE)
add_library(pdfium_feature_pa     INTERFACE)
add_library(pdfium_feature_xfa    INTERFACE)
add_library(pdfium_feature::v8    ALIAS pdfium_feature_v8)
add_library(pdfium_feature::skia  ALIAS pdfium_feature_skia)
add_library(pdfium_feature::pa    ALIAS pdfium_feature_pa)
add_library(pdfium_feature::xfa   ALIAS pdfium_feature_xfa)

# ---- V8 ---------------------------------------------------------------------
# V8 has no upstream CMake support. The community wrapper at
# https://github.com/bnoordhuis/v8-cmake (or the more actively maintained
# https://github.com/cyberbotics/v8-cmake fork) provides a thin CMake
# adapter that drives V8's GN build internally.
#
# Because V8 is a multi-gigabyte source tree and a multi-hour build, we
# always prefer a system V8 install when present and only fetch on demand.
if(PDFIUM_ENABLE_V8)
  find_package(V8 QUIET CONFIG)
  if(V8_FOUND)
    target_link_libraries(pdfium_feature_v8 INTERFACE V8::V8)
    target_compile_definitions(pdfium_feature_v8 INTERFACE PDF_ENABLE_V8)
    message(STATUS "V8: using system install (V8::V8)")
  else()
    if(NOT PDFIUM_FETCH_DEPS)
      message(FATAL_ERROR
        "PDFIUM_ENABLE_V8=ON but no system V8 was found and PDFIUM_FETCH_DEPS=OFF.")
    endif()
    message(WARNING
      "PDFIUM_ENABLE_V8=ON: V8 fetch+build is not yet implemented in this "
      "CMake harness.\n"
      "  Workaround: install V8 system-wide so find_package(V8) succeeds, or "
      "track this as Phase-2 work.\n"
      "  To wire it up, add a FetchContent_Declare for "
      "https://github.com/bnoordhuis/v8-cmake here, then list the V8-only "
      "fxjs sources in PdfiumSources.cmake under PDFIUM_FXJS_V8_SOURCES.")
    target_compile_definitions(pdfium_feature_v8 INTERFACE PDF_ENABLE_V8)
  endif()
endif()

# ---- Skia -------------------------------------------------------------------
# Skia ships its own CMake configuration as of 2024 (see skia/cmake/).
# Embedders typically build Skia first, install it, and point CMake at it
# via -DSkia_DIR=...  We follow the same pattern.
if(PDFIUM_ENABLE_SKIA)
  find_package(Skia QUIET CONFIG)
  if(Skia_FOUND)
    target_link_libraries(pdfium_feature_skia INTERFACE Skia::skia)
    target_compile_definitions(pdfium_feature_skia INTERFACE PDF_USE_SKIA)
    message(STATUS "Skia: using install at ${Skia_DIR}")
  else()
    message(WARNING
      "PDFIUM_ENABLE_SKIA=ON but Skia install was not found.\n"
      "  Build Skia separately following https://skia.org/docs/user/build/, "
      "then re-run CMake with -DSkia_DIR=<path-to-skia/cmake>.\n"
      "  Phase-2 work: add the fxge/skia/* sources and the alternate "
      "png/skia codec path to PdfiumSources.cmake.")
    target_compile_definitions(pdfium_feature_skia INTERFACE PDF_USE_SKIA)
  endif()
endif()

# ---- PartitionAlloc ---------------------------------------------------------
# PartitionAlloc lives at //base/allocator/partition_allocator/ in Chromium.
# It can be built standalone — see
# https://chromium.googlesource.com/chromium/src/+/HEAD/base/allocator/partition_allocator/
# — but does not yet ship a CMake config. The mini-lib approach: vendor the
# subset of files PartitionAlloc actually needs (no //base infra) under
# third_party/partition_alloc/ and add a CMakeLists for it there.
if(PDFIUM_USE_PARTITION_ALLOC)
  find_package(PartitionAlloc QUIET CONFIG)
  if(PartitionAlloc_FOUND)
    target_link_libraries(pdfium_feature_pa INTERFACE PartitionAlloc::PartitionAlloc)
    target_compile_definitions(pdfium_feature_pa INTERFACE
      PDF_USE_PARTITION_ALLOC)
    message(STATUS "PartitionAlloc: using system install")
  else()
    message(WARNING
      "PDFIUM_USE_PARTITION_ALLOC=ON but PartitionAlloc install was not found.\n"
      "  Phase-2 work: vendor base/allocator/partition_allocator under "
      "third_party/ and provide a CMakeLists for it. Then swap "
      "fx_memory_malloc.cpp for fx_memory_pa.cpp in PdfiumSources.cmake.")
    target_compile_definitions(pdfium_feature_pa INTERFACE
      PDF_USE_PARTITION_ALLOC)
  endif()
endif()

# ---- XFA --------------------------------------------------------------------
# XFA is in-tree (xfa/* directories). When enabled, it requires V8 (above)
# and adds large source sets. Phase-2 work: add the xfa/ source lists to
# PdfiumSources.cmake (xfa/fwl, xfa/fde, xfa/fgas/{crt,font,layout,graphics},
# xfa/fxfa/{,formcalc,layout,parser}, fpdfsdk/fpdfxfa) plus the XFA-specific
# fxcrt sources (cfx_memorystream.cpp) and core/fxcrt/css/.
if(PDFIUM_ENABLE_XFA)
  target_compile_definitions(pdfium_feature_xfa INTERFACE
    PDF_ENABLE_XFA
    PDF_ENABLE_XFA_BMP
    PDF_ENABLE_XFA_GIF
    PDF_ENABLE_XFA_PNG
    PDF_ENABLE_XFA_TIFF)
  message(WARNING
    "PDFIUM_ENABLE_XFA=ON: XFA source sets are not yet wired up in this "
    "CMake harness. The compile flag is set but the xfa/* directories will "
    "not actually be compiled. See PdfiumOptionalFeatures.cmake for the "
    "Phase-2 source list to add.")
endif()
