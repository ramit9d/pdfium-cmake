# Install script for directory: /Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz

# Set the install prefix
if(NOT DEFINED CMAKE_INSTALL_PREFIX)
  set(CMAKE_INSTALL_PREFIX "/usr/local")
endif()
string(REGEX REPLACE "/$" "" CMAKE_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}")

# Set the install configuration name.
if(NOT DEFINED CMAKE_INSTALL_CONFIG_NAME)
  if(BUILD_TYPE)
    string(REGEX REPLACE "^[^A-Za-z0-9_]+" ""
           CMAKE_INSTALL_CONFIG_NAME "${BUILD_TYPE}")
  else()
    set(CMAKE_INSTALL_CONFIG_NAME "Release")
  endif()
  message(STATUS "Install configuration: \"${CMAKE_INSTALL_CONFIG_NAME}\"")
endif()

# Set the component getting installed.
if(NOT CMAKE_INSTALL_COMPONENT)
  if(COMPONENT)
    message(STATUS "Install component: \"${COMPONENT}\"")
    set(CMAKE_INSTALL_COMPONENT "${COMPONENT}")
  else()
    set(CMAKE_INSTALL_COMPONENT)
  endif()
endif()

# Is this installation the result of a crosscompile?
if(NOT DEFINED CMAKE_CROSSCOMPILING)
  set(CMAKE_CROSSCOMPILING "FALSE")
endif()

# Set path to fallback-tool for dependency-resolution.
if(NOT DEFINED CMAKE_OBJDUMP)
  set(CMAKE_OBJDUMP "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/objdump")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include/harfbuzz" TYPE FILE FILES
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-aat-layout.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-aat.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-blob.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-buffer.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-common.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-cplusplus.hh"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-deprecated.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-draw.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-face.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-font.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-map.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-color.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-deprecated.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-font.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-layout.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-math.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-meta.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-metrics.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-name.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-shape.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot-var.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-ot.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-paint.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-set.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-shape-plan.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-shape.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-style.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-unicode.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-version.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-subset.h"
    "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz/src/hb-subset-serialize.h"
    )
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE STATIC_LIBRARY FILES "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build/libharfbuzz.a")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libharfbuzz.a" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libharfbuzz.a")
    execute_process(COMMAND "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/ranlib" "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libharfbuzz.a")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "pkgconfig" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/pkgconfig" TYPE FILE FILES "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build/harfbuzz.pc")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/cmake/harfbuzz/harfbuzzConfig.cmake")
    file(DIFFERENT _cmake_export_file_changed FILES
         "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/cmake/harfbuzz/harfbuzzConfig.cmake"
         "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build/CMakeFiles/Export/6988f0906c47366608790bc51d4c19aa/harfbuzzConfig.cmake")
    if(_cmake_export_file_changed)
      file(GLOB _cmake_old_config_files "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/cmake/harfbuzz/harfbuzzConfig-*.cmake")
      if(_cmake_old_config_files)
        string(REPLACE ";" ", " _cmake_old_config_files_text "${_cmake_old_config_files}")
        message(STATUS "Old export file \"$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/cmake/harfbuzz/harfbuzzConfig.cmake\" will be replaced.  Removing files [${_cmake_old_config_files_text}].")
        unset(_cmake_old_config_files_text)
        file(REMOVE ${_cmake_old_config_files})
      endif()
      unset(_cmake_old_config_files)
    endif()
    unset(_cmake_export_file_changed)
  endif()
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/cmake/harfbuzz" TYPE FILE FILES "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build/CMakeFiles/Export/6988f0906c47366608790bc51d4c19aa/harfbuzzConfig.cmake")
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/cmake/harfbuzz" TYPE FILE FILES "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build/CMakeFiles/Export/6988f0906c47366608790bc51d4c19aa/harfbuzzConfig-release.cmake")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE STATIC_LIBRARY FILES "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build/libharfbuzz-subset.a")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libharfbuzz-subset.a" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libharfbuzz-subset.a")
    execute_process(COMMAND "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/ranlib" "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libharfbuzz-subset.a")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "pkgconfig" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/pkgconfig" TYPE FILE FILES "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build/harfbuzz-subset.pc")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include/harfbuzz" TYPE FILE FILES "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build/src/hb-features.h")
endif()

