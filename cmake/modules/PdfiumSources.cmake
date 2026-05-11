# Copyright 2026 The PDFium CMake Build Authors
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
#
# Source lists for the minimal PDFium build, transcribed from the BUILD.gn
# files that ship with PDFium. Each list mirrors a `source_set("name")` block
# in the corresponding GN file. Conditional sources for XFA, V8, Skia,
# Fontations, and PartitionAlloc are intentionally omitted — this is the lean
# build profile.

set(_pdfium_root "${PDFIUM_ROOT}")

# ---- core/fxcrt -------------------------------------------------------------
set(PDFIUM_FXCRT_SOURCES
  "${_pdfium_root}/core/fxcrt/binary_buffer.cpp"
  "${_pdfium_root}/core/fxcrt/bytestring.cpp"
  "${_pdfium_root}/core/fxcrt/cfx_bitstream.cpp"
  "${_pdfium_root}/core/fxcrt/cfx_datetime.cpp"
  "${_pdfium_root}/core/fxcrt/cfx_fileaccess_stream.cpp"
  "${_pdfium_root}/core/fxcrt/cfx_read_only_container_stream.cpp"
  "${_pdfium_root}/core/fxcrt/cfx_read_only_span_stream.cpp"
  "${_pdfium_root}/core/fxcrt/cfx_seekablestreamproxy.cpp"
  "${_pdfium_root}/core/fxcrt/cfx_timer.cpp"
  "${_pdfium_root}/core/fxcrt/debug/alias.cc"
  "${_pdfium_root}/core/fxcrt/fx_bidi.cpp"
  "${_pdfium_root}/core/fxcrt/fx_codepage.cpp"
  "${_pdfium_root}/core/fxcrt/fx_coordinates.cpp"
  "${_pdfium_root}/core/fxcrt/fx_extension.cpp"
  "${_pdfium_root}/core/fxcrt/fx_memory.cpp"
  "${_pdfium_root}/core/fxcrt/fx_memory_malloc.cpp"
  "${_pdfium_root}/core/fxcrt/fx_number.cpp"
  "${_pdfium_root}/core/fxcrt/fx_random.cpp"
  "${_pdfium_root}/core/fxcrt/fx_stream.cpp"
  "${_pdfium_root}/core/fxcrt/fx_string.cpp"
  "${_pdfium_root}/core/fxcrt/fx_system.cpp"
  "${_pdfium_root}/core/fxcrt/fx_unicode.cpp"
  "${_pdfium_root}/core/fxcrt/observed_ptr.cpp"
  "${_pdfium_root}/core/fxcrt/string_data_template.cpp"
  "${_pdfium_root}/core/fxcrt/string_template.cpp"
  "${_pdfium_root}/core/fxcrt/widestring.cpp"
  "${_pdfium_root}/core/fxcrt/widetext_buffer.cpp"
  "${_pdfium_root}/core/fxcrt/xml/cfx_xmlchardata.cpp"
  "${_pdfium_root}/core/fxcrt/xml/cfx_xmldocument.cpp"
  "${_pdfium_root}/core/fxcrt/xml/cfx_xmlelement.cpp"
  "${_pdfium_root}/core/fxcrt/xml/cfx_xmlinstruction.cpp"
  "${_pdfium_root}/core/fxcrt/xml/cfx_xmlnode.cpp"
  "${_pdfium_root}/core/fxcrt/xml/cfx_xmlparser.cpp"
  "${_pdfium_root}/core/fxcrt/xml/cfx_xmltext.cpp"
)
if(UNIX)
  list(APPEND PDFIUM_FXCRT_SOURCES
    "${_pdfium_root}/core/fxcrt/cfx_fileaccess_posix.cpp"
    "${_pdfium_root}/core/fxcrt/fx_folder_posix.cpp"
    "${_pdfium_root}/core/fxcrt/mapped_data_bytes.cpp"
  )
endif()
if(WIN32)
  list(APPEND PDFIUM_FXCRT_SOURCES
    "${_pdfium_root}/core/fxcrt/cfx_fileaccess_windows.cpp"
    "${_pdfium_root}/core/fxcrt/code_point_view.cpp"
    "${_pdfium_root}/core/fxcrt/fx_folder_windows.cpp"
    "${_pdfium_root}/core/fxcrt/win/win_util.cc"
  )
endif()

# ---- core/fdrm --------------------------------------------------------------
set(PDFIUM_FDRM_SOURCES
  "${_pdfium_root}/core/fdrm/fx_crypt.cpp"
  "${_pdfium_root}/core/fdrm/fx_crypt_aes.cpp"
  "${_pdfium_root}/core/fdrm/fx_crypt_sha.cpp"
)

# ---- core/fxcodec -----------------------------------------------------------
set(PDFIUM_FXCODEC_SOURCES
  "${_pdfium_root}/core/fxcodec/basic/basicmodule.cpp"
  "${_pdfium_root}/core/fxcodec/data_and_bytes_consumed.cpp"
  "${_pdfium_root}/core/fxcodec/fax/faxmodule.cpp"
  "${_pdfium_root}/core/fxcodec/flate/flatemodule.cpp"
  "${_pdfium_root}/core/fxcodec/fx_codec.cpp"
  "${_pdfium_root}/core/fxcodec/icc/icc_transform.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_ArithDecoder.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_ArithIntDecoder.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_BitStream.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_Context.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_DocumentContext.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_GrdProc.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_GrrdProc.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_HtrdProc.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_HuffmanDecoder.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_HuffmanTable.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_Image.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_PatternDict.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_PddProc.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_SddProc.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_Segment.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_SymbolDict.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/JBig2_TrdProc.cpp"
  "${_pdfium_root}/core/fxcodec/jbig2/jbig2_decoder.cpp"
  "${_pdfium_root}/core/fxcodec/jpeg/jpeg_common.c"
  "${_pdfium_root}/core/fxcodec/jpeg/jpegmodule.cpp"
  "${_pdfium_root}/core/fxcodec/jpx/cjpx_decoder.cpp"
  "${_pdfium_root}/core/fxcodec/jpx/jpx_decode_utils.cpp"
  "${_pdfium_root}/core/fxcodec/scanlinedecoder.cpp"
)

# ---- core/fxge --------------------------------------------------------------
set(PDFIUM_FXGE_SOURCES
  "${_pdfium_root}/core/fxge/calculate_pitch.cpp"
  "${_pdfium_root}/core/fxge/cfx_charmap_resolver.cpp"
  "${_pdfium_root}/core/fxge/cfx_color.cpp"
  "${_pdfium_root}/core/fxge/cfx_defaultrenderdevice.cpp"
  "${_pdfium_root}/core/fxge/cfx_drawutils.cpp"
  "${_pdfium_root}/core/fxge/cfx_face.cpp"
  "${_pdfium_root}/core/fxge/cfx_folderfontinfo.cpp"
  "${_pdfium_root}/core/fxge/cfx_font.cpp"
  "${_pdfium_root}/core/fxge/cfx_fontmapper.cpp"
  "${_pdfium_root}/core/fxge/cfx_fontmgr.cpp"
  "${_pdfium_root}/core/fxge/cfx_gemodule.cpp"
  "${_pdfium_root}/core/fxge/cfx_glyphbitmap.cpp"
  "${_pdfium_root}/core/fxge/cfx_glyphcache.cpp"
  "${_pdfium_root}/core/fxge/cfx_graphstate.cpp"
  "${_pdfium_root}/core/fxge/cfx_graphstatedata.cpp"
  "${_pdfium_root}/core/fxge/cfx_path.cpp"
  "${_pdfium_root}/core/fxge/cfx_renderdevice.cpp"
  "${_pdfium_root}/core/fxge/cfx_substfont.cpp"
  "${_pdfium_root}/core/fxge/dib/blend.cpp"
  "${_pdfium_root}/core/fxge/dib/cfx_bitmapstorer.cpp"
  "${_pdfium_root}/core/fxge/dib/cfx_cmyk_to_srgb.cpp"
  "${_pdfium_root}/core/fxge/dib/cfx_dibbase.cpp"
  "${_pdfium_root}/core/fxge/dib/cfx_dibitmap.cpp"
  "${_pdfium_root}/core/fxge/dib/cfx_imagestretcher.cpp"
  "${_pdfium_root}/core/fxge/dib/cfx_imagetransformer.cpp"
  "${_pdfium_root}/core/fxge/dib/cfx_scanlinecompositor.cpp"
  "${_pdfium_root}/core/fxge/dib/cstretchengine.cpp"
  "${_pdfium_root}/core/fxge/dib/fx_dib.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitDingbats.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitFixed.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitFixedBold.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitFixedBoldItalic.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitFixedItalic.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSans.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSansBold.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSansBoldItalic.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSansItalic.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSansMM.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSerif.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSerifBold.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSerifBoldItalic.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSerifItalic.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSerifMM.cpp"
  "${_pdfium_root}/core/fxge/fontdata/chromefontdata/FoxitSymbol.cpp"
  "${_pdfium_root}/core/fxge/freetype/fx_freetype.cpp"
  "${_pdfium_root}/core/fxge/fx_font.cpp"
  "${_pdfium_root}/core/fxge/renderdevicedriver_iface.cpp"
  "${_pdfium_root}/core/fxge/text_char_pos.cpp"
  "${_pdfium_root}/core/fxge/text_glyph_pos.cpp"
  # AGG path (always built in this profile — pdf_use_agg=ON)
  "${_pdfium_root}/core/fxge/agg/cfx_agg_bitmapcomposer.cpp"
  "${_pdfium_root}/core/fxge/agg/cfx_agg_cliprgn.cpp"
  "${_pdfium_root}/core/fxge/agg/cfx_agg_devicedriver.cpp"
  "${_pdfium_root}/core/fxge/agg/cfx_agg_imagerenderer.cpp"
)
if(APPLE)
  list(APPEND PDFIUM_FXGE_SOURCES
    "${_pdfium_root}/core/fxge/apple/fx_apple_impl.cpp"
    "${_pdfium_root}/core/fxge/apple/fx_apple_platform.cpp"
    "${_pdfium_root}/core/fxge/apple/fx_quartz_device.cpp"
  )
elseif(ANDROID)
  list(APPEND PDFIUM_FXGE_SOURCES
    "${_pdfium_root}/core/fxge/android/cfpf_skiadevicemodule.cpp"
    "${_pdfium_root}/core/fxge/android/cfpf_skiafont.cpp"
    "${_pdfium_root}/core/fxge/android/cfpf_skiafontmgr.cpp"
    "${_pdfium_root}/core/fxge/android/cfpf_skiapathfont.cpp"
    "${_pdfium_root}/core/fxge/android/cfx_androidfontinfo.cpp"
    "${_pdfium_root}/core/fxge/android/fx_android_impl.cpp"
  )
elseif(UNIX)
  list(APPEND PDFIUM_FXGE_SOURCES
    "${_pdfium_root}/core/fxge/linux/fx_linux_impl.cpp"
  )
endif()
if(WIN32)
  list(APPEND PDFIUM_FXGE_SOURCES
    "${_pdfium_root}/core/fxge/cfx_windowsrenderdevice.cpp"
    "${_pdfium_root}/core/fxge/win32/cfx_psfonttracker.cpp"
    "${_pdfium_root}/core/fxge/win32/cfx_psrenderer.cpp"
    "${_pdfium_root}/core/fxge/win32/cgdi_device_driver.cpp"
    "${_pdfium_root}/core/fxge/win32/cgdi_display_driver.cpp"
    "${_pdfium_root}/core/fxge/win32/cgdi_plus_ext.cpp"
    "${_pdfium_root}/core/fxge/win32/cgdi_printer_driver.cpp"
    "${_pdfium_root}/core/fxge/win32/cps_printer_driver.cpp"
    "${_pdfium_root}/core/fxge/win32/cpsoutput.cpp"
    "${_pdfium_root}/core/fxge/win32/ctext_only_printer_driver.cpp"
    "${_pdfium_root}/core/fxge/win32/cwin32_platform.cpp"
  )
endif()

# ---- core/fpdfapi/parser ----------------------------------------------------
set(PDFIUM_FPDFAPI_PARSER_SOURCES
  "${_pdfium_root}/core/fpdfapi/parser/cfdf_document.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_array.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_boolean.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_cross_ref_avail.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_cross_ref_table.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_crypto_handler.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_data_avail.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_dictionary.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_document.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_encryptor.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_flateencoder.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_hint_tables.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_indirect_object_holder.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_linearized_header.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_name.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_null.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_number.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_object.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_object_avail.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_object_stream.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_object_walker.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_page_object_avail.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_parser.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_read_validator.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_reference.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_security_handler.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_simple_parser.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_stream.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_stream_acc.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_string.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/cpdf_syntax_parser.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/fpdf_parser_decode.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/fpdf_parser_utility.cpp"
  "${_pdfium_root}/core/fpdfapi/parser/object_tree_traversal_util.cpp"
)

# ---- core/fpdfapi/font ------------------------------------------------------
set(PDFIUM_FPDFAPI_FONT_SOURCES
  "${_pdfium_root}/core/fpdfapi/font/cfx_cttgsubtable.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cfx_stockfontarray.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_cid2unicodemap.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_cidfont.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_cmap.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_cmapparser.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_font.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_fontencoding.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_fontglobals.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_simplefont.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_tounicodemap.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_truetypefont.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_type1font.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_type3char.cpp"
  "${_pdfium_root}/core/fpdfapi/font/cpdf_type3font.cpp"
)

# ---- core/fpdfapi/cmaps  (~80 files; glob is appropriate here) --------------
file(GLOB_RECURSE PDFIUM_FPDFAPI_CMAPS_SOURCES CONFIGURE_DEPENDS
  "${_pdfium_root}/core/fpdfapi/cmaps/*.cpp")

# ---- core/fpdfapi/page ------------------------------------------------------
set(PDFIUM_FPDFAPI_PAGE_SOURCES
  "${_pdfium_root}/core/fpdfapi/page/cpdf_allstates.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_annotcontext.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_basedcs.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_clippath.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_color.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_colorspace.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_colorstate.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_contentmarkitem.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_contentmarks.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_contentparser.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_devicecs.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_dib.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_docpagedata.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_expintfunc.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_form.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_formobject.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_function.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_generalstate.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_graphicstates.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_iccprofile.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_image.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_imageloader.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_imageobject.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_indexedcs.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_meshstream.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_occontext.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_page.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_pageimagecache.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_pagemodule.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_pageobject.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_pageobjectholder.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_path.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_pathobject.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_pattern.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_patterncs.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_psengine.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_psfunc.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_sampledfunc.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_shadingobject.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_shadingpattern.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_stitchfunc.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_streamcontentparser.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_streamparser.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_textobject.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_textstate.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_tilingpattern.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_transferfunc.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_transferfuncdib.cpp"
  "${_pdfium_root}/core/fpdfapi/page/cpdf_transparency.cpp"
  "${_pdfium_root}/core/fpdfapi/page/jpx_decode_conversion.cpp"
)

# ---- core/fpdfapi/edit ------------------------------------------------------
set(PDFIUM_FPDFAPI_EDIT_SOURCES
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_contentstream_write_utils.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_creator.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_font_util.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_fontsubsetter.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_npagetooneexporter.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_pagecontentgenerator.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_pagecontentmanager.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_pageexporter.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_pageorganizer.cpp"
  "${_pdfium_root}/core/fpdfapi/edit/cpdf_stringarchivestream.cpp"
)

# ---- core/fpdfapi/render ----------------------------------------------------
set(PDFIUM_FPDFAPI_RENDER_SOURCES
  "${_pdfium_root}/core/fpdfapi/render/cpdf_devicebuffer.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_docrenderdata.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_imagerenderer.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_pagerendercontext.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_progressiverenderer.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_rendercontext.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_renderoptions.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_rendershading.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_renderstatus.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_rendertiling.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_textrenderer.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_type3cache.cpp"
  "${_pdfium_root}/core/fpdfapi/render/cpdf_type3glyphmap.cpp"
)
if(WIN32)
  list(APPEND PDFIUM_FPDFAPI_RENDER_SOURCES
    "${_pdfium_root}/core/fpdfapi/render/cpdf_scaledrenderbuffer.cpp"
    "${_pdfium_root}/core/fpdfapi/render/cpdf_windowsrenderdevice.cpp"
  )
endif()

# ---- core/fpdfdoc -----------------------------------------------------------
set(PDFIUM_FPDFDOC_SOURCES
  "${_pdfium_root}/core/fpdfdoc/cpdf_aaction.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_action.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_annot.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_annotlist.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_apsettings.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_bafontmap.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_bookmark.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_bookmarktree.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_color_utils.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_defaultappearance.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_dest.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_filespec.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_formcontrol.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_formfield.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_generateap.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_icon.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_iconfit.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_interactiveform.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_link.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_linklist.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_metadata.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_nametree.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_numbertree.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_pagelabel.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_structelement.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_structtree.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpdf_viewerpreferences.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpvt_fontmap.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpvt_section.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpvt_variabletext.cpp"
  "${_pdfium_root}/core/fpdfdoc/cpvt_wordinfo.cpp"
)

# ---- core/fpdftext ----------------------------------------------------------
set(PDFIUM_FPDFTEXT_SOURCES
  "${_pdfium_root}/core/fpdftext/cpdf_linkextract.cpp"
  "${_pdfium_root}/core/fpdftext/cpdf_textpage.cpp"
  "${_pdfium_root}/core/fpdftext/cpdf_textpagefind.cpp"
  "${_pdfium_root}/core/fpdftext/unicodenormalizationdata.cpp"
)

# ---- fpdfsdk/pwl ------------------------------------------------------------
set(PDFIUM_PWL_SOURCES
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_button.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_caret.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_cbbutton.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_cblistbox.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_combo_box.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_edit.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_edit_impl.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_list_box.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_list_ctrl.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_sbbutton.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_scroll_bar.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_special_button.cpp"
  "${_pdfium_root}/fpdfsdk/pwl/cpwl_wnd.cpp"
)

# ---- fpdfsdk/formfiller -----------------------------------------------------
set(PDFIUM_FORMFILLER_SOURCES
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_button.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_checkbox.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_combobox.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_fieldaction.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_formfield.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_interactiveformfiller.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_listbox.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_perwindowdata.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_pushbutton.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_radiobutton.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_textfield.cpp"
  "${_pdfium_root}/fpdfsdk/formfiller/cffl_textobject.cpp"
)

# ---- fxjs (stub-only when V8 is disabled) -----------------------------------
set(PDFIUM_FXJS_STUB_SOURCES
  "${_pdfium_root}/fxjs/cjs_event_context_stub.cpp"
  "${_pdfium_root}/fxjs/cjs_runtimestub.cpp"
  "${_pdfium_root}/fxjs/ijs_runtime.cpp"
)

# ---- fpdfsdk (the public C API surface) -------------------------------------
set(PDFIUM_FPDFSDK_SOURCES
  "${_pdfium_root}/fpdfsdk/cpdfsdk_annot.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_annotiteration.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_annotiterator.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_appstream.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_baannot.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_customaccess.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_filewriteadapter.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_formfillenvironment.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_helpers.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_interactiveform.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_pageview.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_pauseadapter.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_renderpage.cpp"
  "${_pdfium_root}/fpdfsdk/cpdfsdk_widget.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_annot.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_attachment.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_catalog.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_dataavail.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_doc.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_editimg.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_editpage.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_editpath.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_edittext.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_ext.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_flatten.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_formfill.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_javascript.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_ppo.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_progressive.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_save.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_searchex.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_signature.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_structtree.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_sysfontinfo.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_text.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_thumbnail.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_transformpage.cpp"
  "${_pdfium_root}/fpdfsdk/fpdf_view.cpp"
)
