// Copyright 2026 The PDFium CMake Build Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Extracts text from a PDF page. Exercises core/fpdftext, the cmap data,
// and font handling.
//
// Usage:
//   pdfium_text input.pdf [page-index]

#include <stdio.h>
#include <stdlib.h>

#include <vector>

#include "public/fpdf_text.h"
#include "public/fpdfview.h"

namespace {

// PDFium returns UTF-16 little-endian. Convert to UTF-8 for stdout.
// Handles BMP code points only — surrogate pairs (rare in PDFs) are passed
// through as the replacement character so the output stays valid UTF-8.
void Utf16LeToUtf8(const unsigned short* src, int char_count, FILE* out) {
  for (int i = 0; i < char_count; ++i) {
    unsigned int cp = src[i];
    if (cp == 0)
      break;  // PDFium null-terminates within the buffer.
    if (cp >= 0xD800 && cp <= 0xDFFF)
      cp = 0xFFFD;  // unpaired surrogate or surrogate-pair (BMP-only here)

    unsigned char buf[4];
    int n;
    if (cp < 0x80) {
      buf[0] = static_cast<unsigned char>(cp);
      n = 1;
    } else if (cp < 0x800) {
      buf[0] = static_cast<unsigned char>(0xC0 | (cp >> 6));
      buf[1] = static_cast<unsigned char>(0x80 | (cp & 0x3F));
      n = 2;
    } else {
      buf[0] = static_cast<unsigned char>(0xE0 | (cp >> 12));
      buf[1] = static_cast<unsigned char>(0x80 | ((cp >> 6) & 0x3F));
      buf[2] = static_cast<unsigned char>(0x80 | (cp & 0x3F));
      n = 3;
    }
    fwrite(buf, 1, n, out);
  }
}

}  // namespace

int main(int argc, char** argv) {
  if (argc < 2) {
    fprintf(stderr, "usage: %s input.pdf [page-index=0]\n", argv[0]);
    return 1;
  }
  const char* in_path = argv[1];
  const int page_index = argc > 2 ? atoi(argv[2]) : 0;

  FPDF_LIBRARY_CONFIG cfg = {};
  cfg.version = 3;
  FPDF_InitLibraryWithConfig(&cfg);

  FPDF_DOCUMENT doc = FPDF_LoadDocument(in_path, nullptr);
  if (!doc) {
    fprintf(stderr, "FPDF_LoadDocument failed (err=%lu)\n",
            FPDF_GetLastError());
    FPDF_DestroyLibrary();
    return 1;
  }
  if (page_index < 0 || page_index >= FPDF_GetPageCount(doc)) {
    fprintf(stderr, "page index %d out of range (doc has %d pages)\n",
            page_index, FPDF_GetPageCount(doc));
    FPDF_CloseDocument(doc);
    FPDF_DestroyLibrary();
    return 1;
  }

  FPDF_PAGE page = FPDF_LoadPage(doc, page_index);
  FPDF_TEXTPAGE text_page = FPDFText_LoadPage(page);
  const int char_count = FPDFText_CountChars(text_page);
  fprintf(stderr, "%s page %d: %d characters\n", in_path, page_index,
          char_count);

  if (char_count > 0) {
    // FPDFText_GetText writes char_count + 1 (for the trailing NUL) UTF-16
    // code units. Allocate accordingly.
    std::vector<unsigned short> buf(char_count + 1);
    const int got = FPDFText_GetText(text_page, 0, char_count, buf.data());
    Utf16LeToUtf8(buf.data(), got, stdout);
    fputc('\n', stdout);
  }

  FPDFText_ClosePage(text_page);
  FPDF_ClosePage(page);
  FPDF_CloseDocument(doc);
  FPDF_DestroyLibrary();
  return 0;
}
