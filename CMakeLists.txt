# Copyright 2026 The PDFium CMake Build Authors
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
#
# Independent CMake build for PDFium.
#
# This is a *standalone* build: it does NOT require depot_tools, gclient, or
# the full Chromium tree. It produces a self-contained libpdfium static (or
# shared) library plus the public C headers under public/.
#
# Quick start:
#   cmake -S . -B build -G Ninja
#   cmake --build build
#
# Configure-time options (see cmake/modules/PdfiumOptions.cmake for the full
# list and their semantics).

cmake_minimum_required(VERSION 3.20)
project(pdfium
  VERSION   0.1.0
  LANGUAGES C CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_C_STANDARD 11)

# Reproducibility & ergonomics.
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
endif()

set(PDFIUM_ROOT "${CMAKE_CURRENT_SOURCE_DIR}")
list(PREPEND CMAKE_MODULE_PATH "${PDFIUM_ROOT}/cmake/modules")

# ---- Options & dependencies -------------------------------------------------
include(PdfiumOptions)

# Compile-flags interface target shared by every PDFium source.
add_library(pdfium_common_compile_flags INTERFACE)
target_include_directories(pdfium_common_compile_flags INTERFACE
  "${PDFIUM_ROOT}"                  # canonical include root for "core/...".
  "${PDFIUM_ROOT}/cmake/shim"       # supplies "build/build_config.h"
)
target_compile_features(pdfium_common_compile_flags INTERFACE cxx_std_20)

# Map PDFium's BUILD.gn defines onto preprocessor flags.
target_compile_definitions(pdfium_common_compile_flags INTERFACE
  OPJ_STATIC                        # bundled libopenjpeg
  PDF_USE_AGG                       # AGG renderer is on
)

if(MSVC)
  target_compile_options(pdfium_common_compile_flags INTERFACE /utf-8 /EHsc)
else()
  target_compile_options(pdfium_common_compile_flags INTERFACE
    -fno-strict-aliasing
    -Wno-c++11-narrowing
    # PDFium's strict-config additions; relaxed where they conflict with
    # system header expectations on macOS/Linux.
    -Wno-deprecated-declarations
    -Wno-unused-parameter
  )
endif()

include(PdfiumDependencies)
include(PdfiumOptionalFeatures)
include(PdfiumBundledThirdParty)
include(PdfiumSources)

# ---- The pdfium library ------------------------------------------------------
# Single library per upstream's BUILD.gn `component("pdfium")` target. We
# bundle every per-module source set + the bundled third-party object libs
# into one archive (or shared object).
set(_pdfium_all_sources
  ${PDFIUM_FXCRT_SOURCES}
  ${PDFIUM_FDRM_SOURCES}
  ${PDFIUM_FXCODEC_SOURCES}
  ${PDFIUM_FXGE_SOURCES}
  ${PDFIUM_FPDFAPI_PARSER_SOURCES}
  ${PDFIUM_FPDFAPI_FONT_SOURCES}
  ${PDFIUM_FPDFAPI_CMAPS_SOURCES}
  ${PDFIUM_FPDFAPI_PAGE_SOURCES}
  ${PDFIUM_FPDFAPI_EDIT_SOURCES}
  ${PDFIUM_FPDFAPI_RENDER_SOURCES}
  ${PDFIUM_FPDFDOC_SOURCES}
  ${PDFIUM_FPDFTEXT_SOURCES}
  ${PDFIUM_PWL_SOURCES}
  ${PDFIUM_FORMFILLER_SOURCES}
  ${PDFIUM_FXJS_STUB_SOURCES}
  ${PDFIUM_FPDFSDK_SOURCES}
)

if(PDFIUM_BUILD_SHARED)
  add_library(pdfium SHARED ${_pdfium_all_sources}
    $<TARGET_OBJECTS:fx_agg>
    $<TARGET_OBJECTS:fx_lcms2>
    $<TARGET_OBJECTS:fx_libopenjpeg>
  )
  set_target_properties(pdfium PROPERTIES
    VERSION   ${PROJECT_VERSION}
    SOVERSION ${PROJECT_VERSION_MAJOR}
  )
else()
  add_library(pdfium STATIC ${_pdfium_all_sources}
    $<TARGET_OBJECTS:fx_agg>
    $<TARGET_OBJECTS:fx_lcms2>
    $<TARGET_OBJECTS:fx_libopenjpeg>
  )
endif()
add_library(pdfium::pdfium ALIAS pdfium)

target_link_libraries(pdfium
  PUBLIC
    pdfium_dep::freetype
    pdfium_dep::icuuc
    pdfium_dep::absl
  PRIVATE
    pdfium_common_compile_flags
    pdfium_dep::harfbuzz
    pdfium_dep::jpeg
    pdfium_dep::zlib
    pdfium_dep::fast_float
    pdfium_feature::v8
    pdfium_feature::skia
    pdfium_feature::pa
    pdfium_feature::xfa
)

# Public consumers see the canonical include layout.
target_include_directories(pdfium PUBLIC
  $<BUILD_INTERFACE:${PDFIUM_ROOT}>
  $<BUILD_INTERFACE:${PDFIUM_ROOT}/cmake/shim>
  $<INSTALL_INTERFACE:include>
)

target_compile_definitions(pdfium
  PRIVATE FPDF_IMPLEMENTATION
  PUBLIC  PDF_USE_AGG
)

# core/fxge/freetype/fx_freetype.cpp pulls in third_party/freetype/include/
# pstables.h, which only emits the ft_adobe_glyph_list table data when
# DEFINE_PS_TABLES_DATA is set. Upstream PDFium gets the symbol from its
# vendored FreeType build; with a system FreeType the symbol is internal,
# so we have to emit our own copy in this single TU.
set_source_files_properties(
  "${PDFIUM_ROOT}/core/fxge/freetype/fx_freetype.cpp"
  TARGET_DIRECTORY pdfium
  PROPERTIES COMPILE_DEFINITIONS "DEFINE_PS_TABLES_DATA"
)

# Apple frameworks (mirrors the Mac branch in upstream BUILD.gn).
if(APPLE)
  target_link_libraries(pdfium PRIVATE
    "-framework AppKit"
    "-framework CoreFoundation"
    "-framework CoreGraphics"
  )
endif()
if(WIN32)
  target_link_libraries(pdfium PRIVATE advapi32 gdi32 user32)
endif()

# ---- Sample binaries (optional) ---------------------------------------------
# The upstream pdfium_test program depends on testing/ infrastructure that
# itself pulls in gtest. We supply three small samples that exercise
# different parts of the public C API and make a useful smoke matrix:
#
#   pdfium_smoke   : init + parse only (link-test)
#   pdfium_render  : render a page to PPM (exercises AGG + fonts)
#   pdfium_text    : extract text from a page (exercises fpdftext + cmap)
if(PDFIUM_BUILD_TESTS)
  enable_testing()
  foreach(_sample IN ITEMS pdfium_smoke pdfium_render pdfium_text)
    set(_src "${PDFIUM_ROOT}/cmake/samples/${_sample}.cc")
    if(EXISTS "${_src}")
      add_executable(${_sample} "${_src}")
      target_link_libraries(${_sample} PRIVATE pdfium::pdfium)
    endif()
  endforeach()

  # Register the three samples as CTest cases. Each runs against a small,
  # stable test PDF from testing/resources/. These are smoke tests, not
  # full coverage — they catch link-level / API-level breakage, not
  # rendering-correctness regressions.
  set(_test_pdf
      "${PDFIUM_ROOT}/testing/resources/hello_world_2_pages_split_streams.pdf")
  set(_rect_pdf "${PDFIUM_ROOT}/testing/resources/many_rectangles.pdf")

  if(TARGET pdfium_smoke AND EXISTS "${_test_pdf}")
    add_test(NAME pdfium.smoke COMMAND pdfium_smoke "${_test_pdf}")
    set_tests_properties(pdfium.smoke PROPERTIES
      PASS_REGULAR_EXPRESSION "loaded.*with 2 pages")
  endif()

  if(TARGET pdfium_text AND EXISTS "${_test_pdf}")
    add_test(NAME pdfium.text COMMAND pdfium_text "${_test_pdf}" 0)
    set_tests_properties(pdfium.text PROPERTIES
      PASS_REGULAR_EXPRESSION "Hello, world!")
  endif()

  if(TARGET pdfium_render AND EXISTS "${_rect_pdf}")
    # Render to /dev/null and just check that exit status is clean. We
    # can't easily compare bitmaps without an image-diff tool.
    add_test(NAME pdfium.render
      COMMAND ${CMAKE_COMMAND} -E env
              sh -c "$<TARGET_FILE:pdfium_render> '${_rect_pdf}' 0 1.0 > /dev/null")
  endif()
endif()

# ---- Install rules ----------------------------------------------------------
# After `cmake --install build --prefix /tmp/pdfium-prefix`, downstream
# consumers can do:
#
#   find_package(pdfium CONFIG REQUIRED)
#   target_link_libraries(myapp PRIVATE pdfium::pdfium)
#
# and pick up the headers + library from the prefix automatically.
include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

# Install the artifact + headers. We deliberately do NOT use
# install(EXPORT) here: pdfium's INTERFACE link graph (FreeType, HarfBuzz,
# ICU, abseil, fast_float, fx_agg, fx_lcms2, fx_libopenjpeg, the
# pdfium_feature_* flag carriers …) would force every one of those
# interface targets into the same export set, which gets unwieldy fast.
#
# Instead, we emit a hand-written `pdfium-config.cmake` below that
# constructs an `pdfium::pdfium` IMPORTED target with the right
# system-library find_package calls for downstream linkage. This is what
# most "static-library + headers" projects ship in practice.
install(TARGETS pdfium
  ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
  LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
  RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
install(DIRECTORY "${PDFIUM_ROOT}/public/"
  DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/pdfium
  FILES_MATCHING PATTERN "*.h"
)

# Hand-written package config. Discovers the same system deps the build
# itself uses, then exposes an imported `pdfium::pdfium` target.
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/pdfium-config.cmake.in" [[
@PACKAGE_INIT@

include(CMakeFindDependencyMacro)
find_dependency(Freetype)
# HarfBuzz / ICU come from pkg-config; if downstream doesn't have them
# we fall through (the user can wire them in manually).
find_package(PkgConfig QUIET)
if(PkgConfig_FOUND)
  pkg_check_modules(_PDFIUM_HB QUIET IMPORTED_TARGET harfbuzz harfbuzz-subset)
  pkg_check_modules(_PDFIUM_ICU QUIET IMPORTED_TARGET icu-uc)
endif()
# pkg-config lookups for ICU often fail on Homebrew (the keg is keg-only).
# Mirror the same manual search the main build uses.
if(NOT _PDFIUM_ICU_FOUND)
  find_path(_PDFIUM_ICU_INCLUDE unicode/uchar.h
    HINTS /opt/homebrew/opt/icu4c@77/include
          /opt/homebrew/opt/icu4c/include
          /usr/local/opt/icu4c/include)
  find_library(_PDFIUM_ICU_UC NAMES icuuc
    HINTS /opt/homebrew/opt/icu4c@77/lib
          /opt/homebrew/opt/icu4c/lib
          /usr/local/opt/icu4c/lib)
endif()
find_dependency(JPEG)
find_dependency(ZLIB)
# Abseil's CMake config exports absl::flat_hash_set / absl::inlined_vector
# which our static archive references. Use find_package (not _dependency)
# because abseil may be missing on systems that built pdfium with
# -DPDFIUM_USE_SYSTEM_ABSL=OFF (in that case the symbols are already
# folded into libpdfium.a and we don't need abseil at all).
find_package(absl QUIET CONFIG)

# Build an imported target with the resolved dep set on the link
# interface. Downstream then just does target_link_libraries(... pdfium::pdfium).
add_library(pdfium::pdfium STATIC IMPORTED)
set_target_properties(pdfium::pdfium PROPERTIES
  IMPORTED_LOCATION             "@PACKAGE_CMAKE_INSTALL_LIBDIR@/libpdfium.a"
  INTERFACE_INCLUDE_DIRECTORIES "@PACKAGE_CMAKE_INSTALL_INCLUDEDIR@/pdfium"
  INTERFACE_COMPILE_DEFINITIONS "PDF_USE_AGG"
)
set(_pdfium_libs Freetype::Freetype JPEG::JPEG ZLIB::ZLIB)
if(absl_FOUND)
  list(APPEND _pdfium_libs absl::flat_hash_set absl::inlined_vector)
endif()
if(TARGET PkgConfig::_PDFIUM_HB)
  list(APPEND _pdfium_libs PkgConfig::_PDFIUM_HB)
endif()
if(TARGET PkgConfig::_PDFIUM_ICU)
  list(APPEND _pdfium_libs PkgConfig::_PDFIUM_ICU)
elseif(_PDFIUM_ICU_UC)
  list(APPEND _pdfium_libs ${_PDFIUM_ICU_UC})
  set_property(TARGET pdfium::pdfium APPEND PROPERTY
    INTERFACE_INCLUDE_DIRECTORIES "${_PDFIUM_ICU_INCLUDE}")
endif()
# Static archives don't propagate platform-framework references; downstream
# linkers must repeat them. Mirror the same `if(APPLE)` / `if(WIN32)`
# pattern the build itself uses.
if(APPLE)
  list(APPEND _pdfium_libs
    "-framework AppKit"
    "-framework CoreFoundation"
    "-framework CoreGraphics")
endif()
if(WIN32)
  list(APPEND _pdfium_libs advapi32 gdi32 user32)
endif()
set_target_properties(pdfium::pdfium PROPERTIES
  INTERFACE_LINK_LIBRARIES "${_pdfium_libs}")

check_required_components(pdfium)
]])
configure_package_config_file(
  "${CMAKE_CURRENT_BINARY_DIR}/pdfium-config.cmake.in"
  "${CMAKE_CURRENT_BINARY_DIR}/pdfium-config.cmake"
  INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/pdfium
  PATH_VARS CMAKE_INSTALL_LIBDIR CMAKE_INSTALL_INCLUDEDIR
)
write_basic_package_version_file(
  "${CMAKE_CURRENT_BINARY_DIR}/pdfium-config-version.cmake"
  VERSION       ${PROJECT_VERSION}
  COMPATIBILITY SameMajorVersion
)
install(FILES
  "${CMAKE_CURRENT_BINARY_DIR}/pdfium-config.cmake"
  "${CMAKE_CURRENT_BINARY_DIR}/pdfium-config-version.cmake"
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/pdfium
)
