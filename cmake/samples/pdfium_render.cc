// Copyright 2026 The PDFium CMake Build Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Renders the first page of a PDF to a PPM image. Exercises the full
// PDFium pipeline: parser, font handling, AGG rasterizer.
//
// Usage:
//   pdfium_render input.pdf [page-index] [scale] > out.ppm

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <vector>

#include "public/fpdfview.h"

namespace {

constexpr int kRGBA = FPDFBitmap_BGRA;

void WritePpm(FILE* out, int width, int height, const unsigned char* bgra) {
  fprintf(out, "P6\n%d %d\n255\n", width, height);
  std::vector<unsigned char> rgb(static_cast<size_t>(width) * height * 3);
  for (int y = 0; y < height; ++y) {
    for (int x = 0; x < width; ++x) {
      const unsigned char* px = bgra + (y * width + x) * 4;
      unsigned char* dst = rgb.data() + (y * width + x) * 3;
      // BGRA → RGB, alpha-blend over white so transparent pixels look right.
      unsigned int a = px[3];
      unsigned int b = px[0];
      unsigned int g = px[1];
      unsigned int r = px[2];
      dst[0] = static_cast<unsigned char>((r * a + 255 * (255 - a)) / 255);
      dst[1] = static_cast<unsigned char>((g * a + 255 * (255 - a)) / 255);
      dst[2] = static_cast<unsigned char>((b * a + 255 * (255 - a)) / 255);
    }
  }
  fwrite(rgb.data(), rgb.size(), 1, out);
}

}  // namespace

int main(int argc, char** argv) {
  if (argc < 2) {
    fprintf(stderr,
            "usage: %s input.pdf [page-index=0] [scale=1.0] > out.ppm\n",
            argv[0]);
    return 1;
  }
  const char* in_path = argv[1];
  const int page_index = argc > 2 ? atoi(argv[2]) : 0;
  const double scale = argc > 3 ? atof(argv[3]) : 1.0;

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
  const double w_pt = FPDF_GetPageWidth(page);
  const double h_pt = FPDF_GetPageHeight(page);
  const int w_px = static_cast<int>(w_pt * scale + 0.5);
  const int h_px = static_cast<int>(h_pt * scale + 0.5);

  fprintf(stderr,
          "rendering %s page %d at %dx%d (page is %.1fx%.1f pt, scale=%.2f)\n",
          in_path, page_index, w_px, h_px, w_pt, h_pt, scale);

  FPDF_BITMAP bmp = FPDFBitmap_Create(w_px, h_px, /*alpha=*/0);
  if (!bmp) {
    fprintf(stderr, "FPDFBitmap_Create failed\n");
    FPDF_ClosePage(page);
    FPDF_CloseDocument(doc);
    FPDF_DestroyLibrary();
    return 1;
  }
  FPDFBitmap_FillRect(bmp, 0, 0, w_px, h_px, 0xFFFFFFFFu);
  FPDF_RenderPageBitmap(bmp, page, 0, 0, w_px, h_px, /*rotate=*/0,
                        /*flags=*/0);

  const unsigned char* buf =
      static_cast<const unsigned char*>(FPDFBitmap_GetBuffer(bmp));
  WritePpm(stdout, w_px, h_px, buf);

  FPDFBitmap_Destroy(bmp);
  FPDF_ClosePage(page);
  FPDF_CloseDocument(doc);
  FPDF_DestroyLibrary();
  return 0;
}
