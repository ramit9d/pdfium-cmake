# Copyright 2026 The PDFium CMake Build Authors
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
#
# Resolves all third-party dependencies needed by the minimal PDFium build.
# Produces a set of imported targets that the per-module CMake files can
# link against:
#
#   pdfium_dep::freetype  pdfium_dep::harfbuzz  pdfium_dep::icuuc
#   pdfium_dep::jpeg      pdfium_dep::zlib       pdfium_dep::fast_float
#   pdfium_dep::absl

include(FetchContent)

# Vendored sources live under cmake/third_party/. Each lib is a clean
# release-tag clone (no .git/, no tests). When a vendored copy exists,
# FetchContent_Declare points at it as a `SOURCE_DIR` (instant, offline).
# When missing, we fall back to the network fetch. This keeps the harness
# offline-buildable straight from a fresh git clone.
set(PDFIUM_VENDOR_DIR "${PDFIUM_ROOT}/cmake/third_party")

function(_pdfium_declare_dep name)
  # Usage:
  #   _pdfium_declare_dep(<name> SUBDIR <dir-under-vendor>
  #                              GIT_REPOSITORY <url>
  #                              GIT_TAG <tag>)
  cmake_parse_arguments(arg "" "SUBDIR;GIT_REPOSITORY;GIT_TAG" "" ${ARGN})
  set(_local "${PDFIUM_VENDOR_DIR}/${arg_SUBDIR}")
  if(EXISTS "${_local}/CMakeLists.txt" OR
     EXISTS "${_local}/README"          OR
     EXISTS "${_local}/README.md"       OR
     EXISTS "${_local}/include")
    message(STATUS "${name}: using vendored copy at ${_local}")
    FetchContent_Declare(${name} SOURCE_DIR "${_local}")
  else()
    message(STATUS "${name}: vendored copy missing, falling back to GIT_REPOSITORY")
    FetchContent_Declare(${name}
      GIT_REPOSITORY ${arg_GIT_REPOSITORY}
      GIT_TAG        ${arg_GIT_TAG}
      GIT_SHALLOW    TRUE)
  endif()
endfunction()

# ---- FreeType ---------------------------------------------------------------
add_library(pdfium_dep_freetype INTERFACE)
add_library(pdfium_dep::freetype ALIAS pdfium_dep_freetype)
if(PDFIUM_USE_SYSTEM_FREETYPE)
  find_package(Freetype QUIET)
endif()
if(Freetype_FOUND OR FREETYPE_FOUND)
  target_link_libraries(pdfium_dep_freetype INTERFACE Freetype::Freetype)
  message(STATUS "FreeType: using system install (${FREETYPE_LIBRARIES})")
else()
  if(NOT PDFIUM_FETCH_DEPS)
    message(FATAL_ERROR
      "FreeType not found and PDFIUM_FETCH_DEPS=OFF. Install via:\n"
      "  brew install freetype          # macOS\n"
      "  apt install libfreetype6-dev   # Debian/Ubuntu")
  endif()
  message(STATUS "FreeType: fetching FreeType (~30-60 sec first build)")
  # FreeType wants its dependent libs (zlib/png/bzip2/harfbuzz) explicitly
  # disabled or auto-detected. We only need the core glyph machinery, so
  # turn off the auto-detected dependencies to keep this minimal.
  set(FT_DISABLE_ZLIB     ON CACHE BOOL "" FORCE)
  set(FT_DISABLE_BZIP2    ON CACHE BOOL "" FORCE)
  set(FT_DISABLE_PNG      ON CACHE BOOL "" FORCE)
  set(FT_DISABLE_HARFBUZZ ON CACHE BOOL "" FORCE)
  set(FT_DISABLE_BROTLI   ON CACHE BOOL "" FORCE)
  set(BUILD_SHARED_LIBS   OFF CACHE BOOL "" FORCE)
  _pdfium_declare_dep(freetype
    SUBDIR         freetype
    GIT_REPOSITORY https://gitlab.freedesktop.org/freetype/freetype.git
    GIT_TAG        VER-2-13-3)
  FetchContent_MakeAvailable(freetype)
  target_link_libraries(pdfium_dep_freetype INTERFACE freetype)
endif()

# ---- HarfBuzz ---------------------------------------------------------------
add_library(pdfium_dep_harfbuzz INTERFACE)
add_library(pdfium_dep::harfbuzz ALIAS pdfium_dep_harfbuzz)
set(_pdfium_hb_found OFF)
if(PDFIUM_USE_SYSTEM_HARFBUZZ)
  find_package(PkgConfig QUIET)
  if(PkgConfig_FOUND)
    pkg_check_modules(HARFBUZZ QUIET IMPORTED_TARGET harfbuzz harfbuzz-subset)
    if(HARFBUZZ_FOUND)
      target_link_libraries(pdfium_dep_harfbuzz INTERFACE PkgConfig::HARFBUZZ)
      message(STATUS "HarfBuzz: using system install (${HARFBUZZ_LINK_LIBRARIES})")
      set(_pdfium_hb_found ON)
    endif()
  endif()
endif()
if(NOT _pdfium_hb_found)
  if(NOT PDFIUM_FETCH_DEPS)
    message(FATAL_ERROR
      "HarfBuzz not found and PDFIUM_FETCH_DEPS=OFF. Install via:\n"
      "  brew install harfbuzz          # macOS\n"
      "  apt install libharfbuzz-dev    # Debian/Ubuntu")
  endif()
  message(STATUS "HarfBuzz: fetching subset-only build (~30-60 sec first build)")
  # PDFium uses only the subset C API — disable shaping, fonts, glyph
  # rasterization, and every optional integration so we don't need ICU /
  # FreeType / Glib at HarfBuzz configure time.
  set(HB_BUILD_SUBSET   ON  CACHE BOOL "" FORCE)
  set(HB_HAVE_FREETYPE  OFF CACHE BOOL "" FORCE)
  set(HB_HAVE_GLIB      OFF CACHE BOOL "" FORCE)
  set(HB_HAVE_ICU       OFF CACHE BOOL "" FORCE)
  set(HB_HAVE_GRAPHITE2 OFF CACHE BOOL "" FORCE)
  set(HB_HAVE_CORETEXT  OFF CACHE BOOL "" FORCE)
  set(HB_HAVE_GDI       OFF CACHE BOOL "" FORCE)
  set(HB_HAVE_UNISCRIBE OFF CACHE BOOL "" FORCE)
  set(HB_HAVE_DIRECTWRITE OFF CACHE BOOL "" FORCE)
  set(HB_BUILD_TESTS    OFF CACHE BOOL "" FORCE)
  set(HB_BUILD_UTILS    OFF CACHE BOOL "" FORCE)
  set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
  _pdfium_declare_dep(harfbuzz
    SUBDIR         harfbuzz
    GIT_REPOSITORY https://github.com/harfbuzz/harfbuzz.git
    GIT_TAG        10.4.0)
  FetchContent_MakeAvailable(harfbuzz)
  target_link_libraries(pdfium_dep_harfbuzz INTERFACE harfbuzz harfbuzz-subset)
  target_include_directories(pdfium_dep_harfbuzz INTERFACE
    "${harfbuzz_SOURCE_DIR}/src")
endif()

# ---- ICU (icuuc only — common library for codepage/uchar) -------------------
# PDFium's source code only uses 7 character-classification functions from
# ICU, all in core/fxcrt/fx_extension.h. Two strategies:
#
#   PDFIUM_USE_SYSTEM_ICU=ON  (default)
#     Link against the system libicuuc. Bit-exact ICU semantics; canonical
#     Unicode classification across the full code-point range.
#
#   PDFIUM_USE_SYSTEM_ICU=OFF
#     Use the in-tree wctype-based shim at cmake/shim/unicode/uchar.h.
#     Zero external dependency; uses the host C library's wctype.h
#     (POSIX-mandated) for character classification. Sufficient for
#     PDFium's content-stream parsing and text extraction; supplementary-
#     plane codepoints rely on libc locale data instead of ICU's tables.
add_library(pdfium_dep_icuuc INTERFACE)
add_library(pdfium_dep::icuuc ALIAS pdfium_dep_icuuc)
# PDFium gates ICU includes on USE_SYSTEM_ICUUC: when defined, sources do
# `#include <unicode/uchar.h>` (resolved either by libicuuc on the system
# or by our shim — both work). When NOT defined, sources do
# `#include "third_party/icu/source/common/unicode/uchar.h"` (in-tree
# vendored ICU, which we don't provide). So we always propagate the
# define regardless of profile.
target_compile_definitions(pdfium_dep_icuuc INTERFACE USE_SYSTEM_ICUUC)

if(PDFIUM_USE_SYSTEM_ICU)
  find_package(PkgConfig REQUIRED)
  # Some Homebrew installs do not expose icu-uc on PKG_CONFIG_PATH by default;
  # try the package first, then fall back to a manual search rooted at the
  # icu4c@77 keg.
  pkg_check_modules(ICUUC IMPORTED_TARGET icu-uc)
  if(ICUUC_FOUND)
    target_link_libraries(pdfium_dep_icuuc INTERFACE PkgConfig::ICUUC)
    message(STATUS "ICU: using system install (pkg-config)")
  else()
    find_path(ICU_INCLUDE_DIR unicode/uchar.h
      HINTS /opt/homebrew/opt/icu4c@77/include
            /opt/homebrew/opt/icu4c/include
            /usr/local/opt/icu4c/include
      REQUIRED)
    find_library(ICU_UC_LIB NAMES icuuc
      HINTS /opt/homebrew/opt/icu4c@77/lib
            /opt/homebrew/opt/icu4c/lib
            /usr/local/opt/icu4c/lib
      REQUIRED)
    target_include_directories(pdfium_dep_icuuc INTERFACE ${ICU_INCLUDE_DIR})
    target_link_libraries(pdfium_dep_icuuc INTERFACE ${ICU_UC_LIB})
    message(STATUS "ICU: using system install (manual search at ${ICU_UC_LIB})")
  endif()
else()
  # Stub: route u_* functions to wctype.h equivalents via the shim header.
  # The shim lives at cmake/shim/unicode/uchar.h, which is already on the
  # include path via pdfium_common_compile_flags. No link library needed.
  message(STATUS "ICU: using wctype-based shim (cmake/shim/unicode/uchar.h)")
endif()

# ---- libjpeg / libjpeg-turbo ------------------------------------------------
add_library(pdfium_dep_jpeg INTERFACE)
add_library(pdfium_dep::jpeg ALIAS pdfium_dep_jpeg)
if(PDFIUM_USE_SYSTEM_JPEG)
  find_package(JPEG QUIET)
endif()
if(JPEG_FOUND)
  target_link_libraries(pdfium_dep_jpeg INTERFACE JPEG::JPEG)
  target_compile_definitions(pdfium_dep_jpeg INTERFACE USE_SYSTEM_LIBJPEG)
  message(STATUS "libjpeg: using system install (${JPEG_LIBRARIES})")
else()
  if(NOT PDFIUM_FETCH_DEPS)
    message(FATAL_ERROR "libjpeg not found and PDFIUM_FETCH_DEPS=OFF.")
  endif()
  message(STATUS "libjpeg: building libjpeg-turbo via ExternalProject (~1 min first build)")
  # libjpeg-turbo refuses add_subdirectory() (its CMakeLists has an explicit
  # check for CMAKE_PROJECT_NAME and aborts), so we drive it with
  # ExternalProject_Add and import the resulting static library after build.
  include(ExternalProject)
  set(_jpeg_install "${CMAKE_BINARY_DIR}/_deps/libjpeg_turbo-install")
  set(_jpeg_vendor "${PDFIUM_VENDOR_DIR}/libjpeg-turbo")
  if(EXISTS "${_jpeg_vendor}/CMakeLists.txt")
    message(STATUS "libjpeg: using vendored copy at ${_jpeg_vendor}")
    set(_jpeg_source_args SOURCE_DIR "${_jpeg_vendor}")
  else()
    message(STATUS "libjpeg: vendored copy missing, falling back to GIT_REPOSITORY")
    set(_jpeg_source_args
      GIT_REPOSITORY https://github.com/libjpeg-turbo/libjpeg-turbo.git
      GIT_TAG        3.0.4
      GIT_SHALLOW    TRUE)
  endif()
  ExternalProject_Add(libjpeg_turbo_ext
    ${_jpeg_source_args}
    PREFIX            "${CMAKE_BINARY_DIR}/_deps/libjpeg_turbo"
    INSTALL_DIR       "${_jpeg_install}"
    CMAKE_ARGS
      -DCMAKE_INSTALL_PREFIX=<INSTALL_DIR>
      -DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
      -DENABLE_SHARED=OFF
      -DENABLE_STATIC=ON
      -DWITH_TURBOJPEG=OFF
    BUILD_BYPRODUCTS  "${_jpeg_install}/lib/libjpeg.a"
    UPDATE_DISCONNECTED TRUE
  )
  file(MAKE_DIRECTORY "${_jpeg_install}/include")
  add_library(jpeg_imported STATIC IMPORTED GLOBAL)
  set_target_properties(jpeg_imported PROPERTIES
    IMPORTED_LOCATION "${_jpeg_install}/lib/libjpeg.a"
    INTERFACE_INCLUDE_DIRECTORIES "${_jpeg_install}/include")
  add_dependencies(jpeg_imported libjpeg_turbo_ext)
  target_link_libraries(pdfium_dep_jpeg INTERFACE jpeg_imported)
  target_compile_definitions(pdfium_dep_jpeg INTERFACE USE_SYSTEM_LIBJPEG)
endif()

# ---- zlib -------------------------------------------------------------------
add_library(pdfium_dep_zlib INTERFACE)
add_library(pdfium_dep::zlib ALIAS pdfium_dep_zlib)
if(PDFIUM_USE_SYSTEM_ZLIB)
  find_package(ZLIB QUIET)
endif()
if(ZLIB_FOUND)
  target_link_libraries(pdfium_dep_zlib INTERFACE ZLIB::ZLIB)
  target_compile_definitions(pdfium_dep_zlib INTERFACE USE_SYSTEM_ZLIB)
  message(STATUS "zlib: using system install (${ZLIB_LIBRARIES})")
else()
  if(NOT PDFIUM_FETCH_DEPS)
    message(FATAL_ERROR "zlib not found and PDFIUM_FETCH_DEPS=OFF.")
  endif()
  message(STATUS "zlib: fetching zlib (~10 sec first build)")
  set(ZLIB_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
  _pdfium_declare_dep(zlib
    SUBDIR         zlib
    GIT_REPOSITORY https://github.com/madler/zlib.git
    GIT_TAG        v1.3.1)
  FetchContent_MakeAvailable(zlib)
  target_link_libraries(pdfium_dep_zlib INTERFACE zlibstatic)
  target_include_directories(pdfium_dep_zlib INTERFACE
    "${zlib_SOURCE_DIR}"
    "${zlib_BINARY_DIR}")
  target_compile_definitions(pdfium_dep_zlib INTERFACE USE_SYSTEM_ZLIB)
endif()

# ---- fast_float (header-only, vendored at the canonical PDFium path) -------
# PDFium sources do:
#   #include "third_party/fast_float/src/include/fast_float/fast_float.h"
# We vendor fast_float v8.0.0 at exactly that path under the repo root,
# so PDFium's `target_include_directories(... PDFIUM_ROOT)` resolves the
# include with no symlink staging or extra include path needed.
#
# Fallback: if the vendored copy is missing (e.g. a contributor wants to
# pull a newer release), FetchContent grabs it instead — and we then need
# the staging-symlink dance to map upstream's include layout onto the
# canonical PDFium-relative path.
add_library(pdfium_dep_fast_float INTERFACE)
add_library(pdfium_dep::fast_float ALIAS pdfium_dep_fast_float)
set(_ff_vendor "${PDFIUM_ROOT}/third_party/fast_float/src")
if(EXISTS "${_ff_vendor}/include/fast_float/fast_float.h")
  message(STATUS "fast_float: using vendored copy at ${_ff_vendor}")
  # No target_include_directories needed — pdfium's PDFIUM_ROOT include
  # already covers the third_party/... layout.
else()
  message(STATUS "fast_float: vendored copy missing, falling back to FetchContent")
  FetchContent_Declare(fast_float
    GIT_REPOSITORY https://github.com/fastfloat/fast_float.git
    GIT_TAG        v8.0.0
    GIT_SHALLOW    TRUE)
  FetchContent_MakeAvailable(fast_float)
  set(_ff_stage_root "${CMAKE_BINARY_DIR}/pdfium_third_party_stage")
  set(_ff_stage "${_ff_stage_root}/third_party/fast_float/src/include")
  file(MAKE_DIRECTORY "${_ff_stage}")
  if(NOT EXISTS "${_ff_stage}/fast_float")
    file(CREATE_LINK
      "${fast_float_SOURCE_DIR}/include/fast_float"
      "${_ff_stage}/fast_float"
      SYMBOLIC)
  endif()
  target_include_directories(pdfium_dep_fast_float INTERFACE "${_ff_stage_root}")
endif()

# ---- abseil-cpp (vendored at canonical PDFium path, with fallbacks) --------
# The minimal PDFium build only references absl::flat_hash_set and
# absl::InlinedVector — both header-only. PDFium sources do
#   #include "third_party/abseil-cpp/absl/container/flat_hash_set.h"
# so the vendored copy lives at exactly that path under the repo root.
# When present, no staging or symlinks are needed: the PDFIUM_ROOT include
# already resolves the path. We still build abseil's CMake project so its
# `absl_*` libraries can link in (needed for the few non-header pieces it
# pulls in: hash, raw_hash_set, etc.).
#
# Fallback ladder when the vendored copy is missing:
#   1. find_package(absl) — system install (Homebrew / apt)
#   2. FetchContent     — clone upstream + symlink-stage the layout
add_library(pdfium_dep_absl INTERFACE)
add_library(pdfium_dep::absl ALIAS pdfium_dep_absl)

set(_absl_vendor "${PDFIUM_ROOT}/third_party/abseil-cpp")
if(EXISTS "${_absl_vendor}/absl/container/flat_hash_set.h")
  message(STATUS "absl: using vendored copy at ${_absl_vendor}")
  set(ABSL_PROPAGATE_CXX_STD ON)
  set(ABSL_ENABLE_INSTALL OFF)
  set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
  add_subdirectory("${_absl_vendor}"
                   "${CMAKE_BINARY_DIR}/_pdfium_absl_build"
                   EXCLUDE_FROM_ALL)
  target_link_libraries(pdfium_dep_absl INTERFACE
    absl::flat_hash_set
    absl::inlined_vector)
  # PDFIUM_ROOT include already covers third_party/abseil-cpp/... — no
  # staging dir or extra include paths needed.
elseif(PDFIUM_USE_SYSTEM_ABSL)
  find_package(absl QUIET CONFIG)
  if(absl_FOUND)
    message(STATUS "absl: using system install")
    target_link_libraries(pdfium_dep_absl INTERFACE
      absl::flat_hash_set
      absl::inlined_vector)
    # System abseil's headers don't live at the PDFium-canonical path; stage
    # a symlink so source-relative includes resolve.
    set(_absl_stage "${CMAKE_BINARY_DIR}/pdfium_third_party_stage/third_party/abseil-cpp")
    file(MAKE_DIRECTORY "${_absl_stage}")
    get_target_property(_absl_inc absl::base INTERFACE_INCLUDE_DIRECTORIES)
    if(_absl_inc)
      list(GET _absl_inc 0 _absl_inc_first)
      if(NOT EXISTS "${_absl_stage}/absl")
        file(CREATE_LINK "${_absl_inc_first}/absl" "${_absl_stage}/absl" SYMBOLIC)
      endif()
    endif()
    target_include_directories(pdfium_dep_absl INTERFACE
      "${CMAKE_BINARY_DIR}/pdfium_third_party_stage")
  endif()
endif()

if(NOT TARGET absl::flat_hash_set)
  if(NOT PDFIUM_FETCH_DEPS)
    message(FATAL_ERROR
      "abseil-cpp not found and PDFIUM_FETCH_DEPS=OFF. Install via 'brew "
      "install abseil', vendor it at third_party/abseil-cpp/, or enable "
      "FetchContent.")
  endif()
  message(STATUS "absl: falling back to FetchContent")
  set(ABSL_PROPAGATE_CXX_STD ON)
  set(ABSL_ENABLE_INSTALL OFF)
  set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
  FetchContent_Declare(absl
    GIT_REPOSITORY https://github.com/abseil/abseil-cpp.git
    GIT_TAG        20250127.1
    GIT_SHALLOW    TRUE)
  FetchContent_MakeAvailable(absl)
  target_link_libraries(pdfium_dep_absl INTERFACE
    absl::flat_hash_set
    absl::inlined_vector)
  set(_absl_stage "${CMAKE_BINARY_DIR}/pdfium_third_party_stage/third_party/abseil-cpp")
  file(MAKE_DIRECTORY "${_absl_stage}")
  if(NOT EXISTS "${_absl_stage}/absl")
    file(CREATE_LINK "${absl_SOURCE_DIR}/absl" "${_absl_stage}/absl" SYMBOLIC)
  endif()
  target_include_directories(pdfium_dep_absl INTERFACE
    "${CMAKE_BINARY_DIR}/pdfium_third_party_stage")
endif()
