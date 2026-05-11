# Distributed under the OSI-approved BSD 3-Clause License.  See accompanying
# file Copyright.txt or https://cmake.org/licensing for details.

cmake_minimum_required(VERSION 3.5)

# If CMAKE_DISABLE_SOURCE_CHANGES is set to true and the source directory is an
# existing directory in our source tree, calling file(MAKE_DIRECTORY) on it
# would cause a fatal error, even though it would be a no-op.
if(NOT EXISTS "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz")
  file(MAKE_DIRECTORY "/Users/developer/builder/my/pdfium/cmake/third_party/harfbuzz")
endif()
file(MAKE_DIRECTORY
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-build"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-subbuild/harfbuzz-populate-prefix"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-subbuild/harfbuzz-populate-prefix/tmp"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-subbuild/harfbuzz-populate-prefix/src/harfbuzz-populate-stamp"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-subbuild/harfbuzz-populate-prefix/src"
  "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-subbuild/harfbuzz-populate-prefix/src/harfbuzz-populate-stamp"
)

set(configSubDirs )
foreach(subDir IN LISTS configSubDirs)
    file(MAKE_DIRECTORY "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-subbuild/harfbuzz-populate-prefix/src/harfbuzz-populate-stamp/${subDir}")
endforeach()
if(cfgdir)
  file(MAKE_DIRECTORY "/Users/developer/builder/my/pdfium/build-vendored/_deps/harfbuzz-subbuild/harfbuzz-populate-prefix/src/harfbuzz-populate-stamp${cfgdir}") # cfgdir has leading slash
endif()
