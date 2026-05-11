// Copyright 2026 The PDFium CMake Build Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Minimal stand-in for Chromium's build/build_config.h.
// Defines OS_*, ARCH_CPU_*, and BUILDFLAG() machinery that PDFium sources rely
// on. Only the subset of macros actually referenced by the non-XFA, non-V8,
// non-Skia, non-PartitionAlloc PDFium build path is provided.

#ifndef PDFIUM_CMAKE_SHIM_BUILD_BUILD_CONFIG_H_
#define PDFIUM_CMAKE_SHIM_BUILD_BUILD_CONFIG_H_

// Compiler family selection — Chromium uses COMPILER_GCC for "GCC-compatible"
// (which includes Clang) and COMPILER_MSVC for "MSVC-compatible" (which
// includes clang-cl in MSVC mode).
#if defined(_MSC_VER) && !defined(__clang__)
#define COMPILER_MSVC 1
#elif defined(__clang__) && defined(_MSC_VER)
#define COMPILER_MSVC 1
#elif defined(__GNUC__) || defined(__clang__)
#define COMPILER_GCC 1
#endif

#if defined(__APPLE__)
#define OS_APPLE 1
#define OS_MAC 1
#define OS_POSIX 1
#elif defined(__ANDROID__)
#define OS_ANDROID 1
#define OS_POSIX 1
#elif defined(__linux__)
#define OS_LINUX 1
#define OS_POSIX 1
#elif defined(_WIN32) || defined(_WIN64)
#define OS_WIN 1
#else
#error "Unsupported OS for PDFium CMake build"
#endif

// Width of `wchar_t` in bits. Derive from the compiler-provided macro so the
// host toolchain agrees with what PDFium's string code believes about wide
// characters: Windows is 16-bit (UTF-16), every supported POSIX target is 32.
#if defined(__SIZEOF_WCHAR_T__)
#  if __SIZEOF_WCHAR_T__ == 2
#    define WCHAR_T_IS_16_BIT 1
#  elif __SIZEOF_WCHAR_T__ == 4
#    define WCHAR_T_IS_32_BIT 1
#  endif
#elif defined(_WIN32)
#  define WCHAR_T_IS_16_BIT 1
#else
#  define WCHAR_T_IS_32_BIT 1
#endif

#if defined(__x86_64__) || defined(_M_X64)
#define ARCH_CPU_X86_FAMILY 1
#define ARCH_CPU_X86_64 1
#define ARCH_CPU_64_BITS 1
#define ARCH_CPU_LITTLE_ENDIAN 1
#elif defined(__aarch64__) || defined(_M_ARM64)
#define ARCH_CPU_ARM_FAMILY 1
#define ARCH_CPU_ARM64 1
#define ARCH_CPU_64_BITS 1
#define ARCH_CPU_LITTLE_ENDIAN 1
#elif defined(__i386__) || defined(_M_IX86)
#define ARCH_CPU_X86_FAMILY 1
#define ARCH_CPU_X86 1
#define ARCH_CPU_32_BITS 1
#define ARCH_CPU_LITTLE_ENDIAN 1
#elif defined(__arm__) || defined(_M_ARM)
#define ARCH_CPU_ARM_FAMILY 1
#define ARCH_CPU_ARMEL 1
#define ARCH_CPU_32_BITS 1
#define ARCH_CPU_LITTLE_ENDIAN 1
#else
#define ARCH_CPU_LITTLE_ENDIAN 1
#endif

// Chromium's BUILDFLAG() macro pattern: BUILDFLAG(FOO) expands to whatever
// BUILDFLAG_INTERNAL_FOO() expands to. We define those internal macros to
// either 1 or 0 based on the host environment and PDFIUM_* CMake options.

#define BUILDFLAG_CAT_INDIRECT(a, b) a##b
#define BUILDFLAG_CAT(a, b) BUILDFLAG_CAT_INDIRECT(a, b)
#define BUILDFLAG(flag) (BUILDFLAG_CAT(BUILDFLAG_INTERNAL_, flag)())

#if defined(OS_APPLE)
#define BUILDFLAG_INTERNAL_IS_APPLE() (1)
#define BUILDFLAG_INTERNAL_IS_MAC() (1)
#else
#define BUILDFLAG_INTERNAL_IS_APPLE() (0)
#define BUILDFLAG_INTERNAL_IS_MAC() (0)
#endif

#if defined(OS_LINUX)
#define BUILDFLAG_INTERNAL_IS_LINUX() (1)
#else
#define BUILDFLAG_INTERNAL_IS_LINUX() (0)
#endif

#if defined(OS_ANDROID)
#define BUILDFLAG_INTERNAL_IS_ANDROID() (1)
#else
#define BUILDFLAG_INTERNAL_IS_ANDROID() (0)
#endif

#if defined(OS_WIN)
#define BUILDFLAG_INTERNAL_IS_WIN() (1)
#else
#define BUILDFLAG_INTERNAL_IS_WIN() (0)
#endif

#if defined(OS_POSIX)
#define BUILDFLAG_INTERNAL_IS_POSIX() (1)
#else
#define BUILDFLAG_INTERNAL_IS_POSIX() (0)
#endif

#define BUILDFLAG_INTERNAL_IS_CHROMEOS() (0)
#define BUILDFLAG_INTERNAL_USE_PARTITION_ALLOC() (0)
#define BUILDFLAG_INTERNAL_USE_PARTITION_ALLOC_AS_MALLOC() (0)
#define BUILDFLAG_INTERNAL_ENABLE_BACKUP_REF_PTR_SUPPORT() (0)
#define BUILDFLAG_INTERNAL_ENABLE_DANGLING_RAW_PTR_CHECKS() (0)
#define BUILDFLAG_INTERNAL_USE_RAW_PTR_ASAN_UNOWNED_IMPL() (0)

#endif  // PDFIUM_CMAKE_SHIM_BUILD_BUILD_CONFIG_H_
