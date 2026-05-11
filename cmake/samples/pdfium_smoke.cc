// Copyright 2026 The PDFium CMake Build Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Smallest possible PDFium consumer: initialize the library, print the
// version, shut down. Useful as a link-test for the CMake build.

#include <stdio.h>

#include "public/fpdf_ext.h"
#include "public/fpdfview.h"

int main(int argc, char** argv) {
  FPDF_LIBRARY_CONFIG config = {};
  config.version = 3;
  FPDF_InitLibraryWithConfig(&config);

  printf("pdfium smoke test: library initialized\n");
  if (argc > 1) {
    FPDF_DOCUMENT doc = FPDF_LoadDocument(argv[1], nullptr);
    if (!doc) {
      printf("  failed to load %s (err=%lu)\n", argv[1], FPDF_GetLastError());
    } else {
      printf("  loaded %s with %d pages\n", argv[1], FPDF_GetPageCount(doc));
      FPDF_CloseDocument(doc);
    }
  }

  FPDF_DestroyLibrary();
  return 0;
}
