# Distributed under the OSI-approved BSD 3-Clause License.  See accompanying
# file Copyright.txt or https://cmake.org/licensing for details.

cmake_minimum_required(VERSION 3.5)

# If CMAKE_DISABLE_SOURCE_CHANGES is set to true and the source directory is an
# existing directory in our source tree, calling file(MAKE_DIRECTORY) on it
# would cause a fatal error, even though it would be a no-op.
if(NOT EXISTS "/Users/developer/builder/my/pdfium/cmake/third_party/libjpeg-turbo")
  file(MAKE_DIRECTORY "/Users/developer/builder/my/pdfium/cmake/third_party/libjpeg-turbo")
endif()
file(MAKE_DIRECTORY
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/libjpeg_turbo/src/libjpeg_turbo_ext-build"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/libjpeg_turbo-install"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/libjpeg_turbo/tmp"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/libjpeg_turbo/src/libjpeg_turbo_ext-stamp"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/libjpeg_turbo/src"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/libjpeg_turbo/src/libjpeg_turbo_ext-stamp"
)

set(configSubDirs )
foreach(subDir IN LISTS configSubDirs)
    file(MAKE_DIRECTORY "/Users/developer/builder/my/pdfium/build-vendored/_deps/libjpeg_turbo/src/libjpeg_turbo_ext-stamp/${subDir}")
endforeach()
if(cfgdir)
  file(MAKE_DIRECTORY "/Users/developer/builder/my/pdfium/build-vendored/_deps/libjpeg_turbo/src/libjpeg_turbo_ext-stamp${cfgdir}") # cfgdir has leading slash
endif()
