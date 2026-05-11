
####### Expanded from @PACKAGE_INIT@ by configure_package_config_file() #######
####### Any changes to this file will be overwritten by the next CMake run ####
####### The input file was pdfium-config.cmake.in                            ########

get_filename_component(PACKAGE_PREFIX_DIR "${CMAKE_CURRENT_LIST_DIR}/../../../" ABSOLUTE)

macro(set_and_check _var _file)
  set(${_var} "${_file}")
  if(NOT EXISTS "${_file}")
    message(FATAL_ERROR "File or directory ${_file} referenced by variable ${_var} does not exist !")
  endif()
endmacro()

macro(check_required_components _NAME)
  foreach(comp ${${_NAME}_FIND_COMPONENTS})
    if(NOT ${_NAME}_${comp}_FOUND)
      if(${_NAME}_FIND_REQUIRED_${comp})
        set(${_NAME}_FOUND FALSE)
      endif()
    endif()
  endforeach()
endmacro()

####################################################################################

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
  IMPORTED_LOCATION             "${PACKAGE_PREFIX_DIR}/lib/libpdfium.a"
  INTERFACE_INCLUDE_DIRECTORIES "${PACKAGE_PREFIX_DIR}/include/pdfium"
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
