// Copyright 2026 The PDFium CMake Build Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Drop-in replacement for ICU's <unicode/uchar.h> that satisfies the
// minimal-profile PDFium build without an actual ICU dependency.
//
// PDFium's source code only references seven character-classification
// helpers from ICU (cataloged in cmake/README.md "Dependency coverage"):
//
//   u_islower, u_isupper, u_tolower, u_toupper,
//   u_isalpha, u_isalnum, u_isspace
//
// Every one of those has a direct equivalent in the POSIX-mandated
// <wctype.h> header (`iswlower`, `iswupper`, etc.). The semantics are
// the same for every codepoint in the Basic Multilingual Plane — which
// covers all the ASCII whitespace, Latin/Greek/Cyrillic letters, and
// digit characters that PDFium's content-stream parser actually classifies.
//
// Trade-off vs. real ICU: supplementary-plane codepoints (above U+FFFF)
// are classified using the host C library's locale data instead of ICU's
// canonical tables. For rendering and text extraction this is widely
// considered acceptable; if you need bit-exact ICU semantics, install the
// system ICU package and set PDFIUM_USE_SYSTEM_ICU=ON to bypass this shim.

#ifndef PDFIUM_CMAKE_SHIM_UNICODE_UCHAR_H_
#define PDFIUM_CMAKE_SHIM_UNICODE_UCHAR_H_

#include <wctype.h>

#include <cstdint>

#ifdef __cplusplus
extern "C" {
#endif

// PDFium calls these with `int32_t` (UChar32). All wctype functions take
// `wint_t`, which is at least 32-bit on every platform we care about.
inline int u_islower(int32_t c) { return iswlower(static_cast<wint_t>(c)) ? 1 : 0; }
inline int u_isupper(int32_t c) { return iswupper(static_cast<wint_t>(c)) ? 1 : 0; }
inline int u_isalpha(int32_t c) { return iswalpha(static_cast<wint_t>(c)) ? 1 : 0; }
inline int u_isalnum(int32_t c) { return iswalnum(static_cast<wint_t>(c)) ? 1 : 0; }
inline int u_isspace(int32_t c) { return iswspace(static_cast<wint_t>(c)) ? 1 : 0; }

inline int32_t u_tolower(int32_t c) {
  return static_cast<int32_t>(towlower(static_cast<wint_t>(c)));
}
inline int32_t u_toupper(int32_t c) {
  return static_cast<int32_t>(towupper(static_cast<wint_t>(c)));
}

#ifdef __cplusplus
}  // extern "C"
#endif

#endif  // PDFIUM_CMAKE_SHIM_UNICODE_UCHAR_H_
