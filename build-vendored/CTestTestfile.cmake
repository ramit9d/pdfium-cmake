# CMake generated Testfile for 
# Source directory: /Users/developer/builder/my/pdfium
# Build directory: /Users/developer/builder/my/pdfium/build-vendored
# 
# This file includes the relevant testing commands required for 
# testing this directory and lists subdirectories to be tested as well.
add_test([=[pdfium.smoke]=] "/Users/developer/builder/my/pdfium/build-vendored/pdfium_smoke" "/Users/developer/builder/my/pdfium/testing/resources/hello_world_2_pages_split_streams.pdf")
set_tests_properties([=[pdfium.smoke]=] PROPERTIES  PASS_REGULAR_EXPRESSION "loaded.*with 2 pages" _BACKTRACE_TRIPLES "/Users/developer/builder/my/pdfium/CMakeLists.txt;195;add_test;/Users/developer/builder/my/pdfium/CMakeLists.txt;0;")
add_test([=[pdfium.text]=] "/Users/developer/builder/my/pdfium/build-vendored/pdfium_text" "/Users/developer/builder/my/pdfium/testing/resources/hello_world_2_pages_split_streams.pdf" "0")
set_tests_properties([=[pdfium.text]=] PROPERTIES  PASS_REGULAR_EXPRESSION "Hello, world!" _BACKTRACE_TRIPLES "/Users/developer/builder/my/pdfium/CMakeLists.txt;201;add_test;/Users/developer/builder/my/pdfium/CMakeLists.txt;0;")
add_test([=[pdfium.render]=] "/Users/developer/.local/bin/cmake" "-E" "env" "sh" "-c" "/Users/developer/builder/my/pdfium/build-vendored/pdfium_render '/Users/developer/builder/my/pdfium/testing/resources/many_rectangles.pdf' 0 1.0 > /dev/null")
set_tests_properties([=[pdfium.render]=] PROPERTIES  _BACKTRACE_TRIPLES "/Users/developer/builder/my/pdfium/CMakeLists.txt;209;add_test;/Users/developer/builder/my/pdfium/CMakeLists.txt;0;")
subdirs("_deps/freetype-build")
subdirs("_deps/harfbuzz-build")
subdirs("_deps/zlib-build")
subdirs("_pdfium_absl_build")
