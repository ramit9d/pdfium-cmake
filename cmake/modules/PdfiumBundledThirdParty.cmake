# Copyright 2026 The PDFium CMake Build Authors
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
#
# Builds the third-party libraries that ship with the PDFium checkout:
#   - fx_agg     : AGG 2.3 fork (rasterizer used by the AGG render path)
#   - fx_lcms2   : Little CMS 2 (color-management transforms)
#   - fx_libopenjpeg : OpenJPEG 2 (JPEG-2000 codec for /JPXDecode)
#
# All three are intentionally object libraries: the main pdfium target wraps
# their objects so external embedders only see one .a / .so.

set(_pdfium_third_party_dir "${PDFIUM_ROOT}/third_party")

# ---- fx_agg -----------------------------------------------------------------
add_library(fx_agg OBJECT
  "${_pdfium_third_party_dir}/agg23/agg_curves.cpp"
  "${_pdfium_third_party_dir}/agg23/agg_path_storage.cpp"
  "${_pdfium_third_party_dir}/agg23/agg_rasterizer_scanline_aa.cpp"
  "${_pdfium_third_party_dir}/agg23/agg_vcgen_dash.cpp"
  "${_pdfium_third_party_dir}/agg23/agg_vcgen_stroke.cpp"
)
target_include_directories(fx_agg PUBLIC "${PDFIUM_ROOT}")
target_link_libraries(fx_agg PRIVATE pdfium_common_compile_flags)
# AGG's calc_butt_cap() is unused; mirror upstream's warning suppression.
target_compile_options(fx_agg PRIVATE -Wno-unused-function)

# ---- fx_lcms2 ---------------------------------------------------------------
file(GLOB _lcms2_sources CONFIGURE_DEPENDS
  "${_pdfium_third_party_dir}/lcms/src/*.c")
add_library(fx_lcms2 OBJECT ${_lcms2_sources})
target_include_directories(fx_lcms2 PUBLIC
  "${_pdfium_third_party_dir}/lcms/include"
  "${_pdfium_third_party_dir}/lcms/src")
target_link_libraries(fx_lcms2 PRIVATE pdfium_common_compile_flags)
# LCMS has known signed/unsigned and shadow warnings — suppress for vendored.
target_compile_options(fx_lcms2 PRIVATE
  -Wno-implicit-fallthrough
  -Wno-shadow
  -Wno-sign-compare
  -Wno-unused-but-set-variable
  -Wno-unused-function
  -Wno-unused-variable)

# ---- fx_libopenjpeg ---------------------------------------------------------
# Mirror the upstream BUILD.gn: skip opj_clock.c (declared "not used").
# Note: PDFium's tree expects an opj_malloc.cc; if the file is .c locally,
# include it under the .c extension. The patched tree may have either.
set(_openjpeg_sources
  "${_pdfium_third_party_dir}/libopenjpeg/bio.c"
  "${_pdfium_third_party_dir}/libopenjpeg/cio.c"
  "${_pdfium_third_party_dir}/libopenjpeg/dwt.c"
  "${_pdfium_third_party_dir}/libopenjpeg/event.c"
  "${_pdfium_third_party_dir}/libopenjpeg/function_list.c"
  "${_pdfium_third_party_dir}/libopenjpeg/ht_dec.c"
  "${_pdfium_third_party_dir}/libopenjpeg/image.c"
  "${_pdfium_third_party_dir}/libopenjpeg/invert.c"
  "${_pdfium_third_party_dir}/libopenjpeg/j2k.c"
  "${_pdfium_third_party_dir}/libopenjpeg/jp2.c"
  "${_pdfium_third_party_dir}/libopenjpeg/mct.c"
  "${_pdfium_third_party_dir}/libopenjpeg/mqc.c"
  "${_pdfium_third_party_dir}/libopenjpeg/openjpeg.c"
  "${_pdfium_third_party_dir}/libopenjpeg/pi.c"
  "${_pdfium_third_party_dir}/libopenjpeg/sparse_array.c"
  "${_pdfium_third_party_dir}/libopenjpeg/t1.c"
  "${_pdfium_third_party_dir}/libopenjpeg/t2.c"
  "${_pdfium_third_party_dir}/libopenjpeg/tcd.c"
  "${_pdfium_third_party_dir}/libopenjpeg/tgt.c"
  "${_pdfium_third_party_dir}/libopenjpeg/thread.c"
)
# opj_malloc.cc vs opj_malloc.c — pick whichever exists.
if(EXISTS "${_pdfium_third_party_dir}/libopenjpeg/opj_malloc.cc")
  list(APPEND _openjpeg_sources
    "${_pdfium_third_party_dir}/libopenjpeg/opj_malloc.cc")
elseif(EXISTS "${_pdfium_third_party_dir}/libopenjpeg/opj_malloc.c")
  list(APPEND _openjpeg_sources
    "${_pdfium_third_party_dir}/libopenjpeg/opj_malloc.c")
endif()

add_library(fx_libopenjpeg OBJECT ${_openjpeg_sources})
target_include_directories(fx_libopenjpeg PUBLIC
  "${_pdfium_third_party_dir}/libopenjpeg"
  "${PDFIUM_ROOT}")
target_link_libraries(fx_libopenjpeg PRIVATE pdfium_common_compile_flags)
target_compile_options(fx_libopenjpeg PRIVATE
  -Wno-implicit-int-float-conversion
  -Wno-shadow
  -Wno-sign-compare
  -Wno-unused-but-set-variable
  -Wno-unused-function)
