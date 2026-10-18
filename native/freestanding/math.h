// SPDX-License-Identifier: BSL-1.0
// What the library takes from <math.h> where there is no C library -
// wasm32-freestanding, a browser build: the functions the compiler's own
// runtime supplies there, and the three it does not - atan2f, acosf and
// asinf - which native/zig/freestanding.zig does.
#ifndef FXM_FREESTANDING_MATH_H
#define FXM_FREESTANDING_MATH_H
float fabsf(float x);
float fminf(float a, float b);
float fmaxf(float a, float b);
float sqrtf(float x);
float sinf(float x);
float cosf(float x);
float tanf(float x);
float asinf(float x);
float acosf(float x);
float atan2f(float y, float x);
float exp2f(float x);
float floorf(float x);
float ceilf(float x);
float roundf(float x);
float truncf(float x);
float fmodf(float a, float b);
float fmaf(float a, float b, float c);
#define isfinite(x) __builtin_isfinite(x)
#define isnan(x) __builtin_isnan(x)
#define isinf(x) __builtin_isinf(x)
#define signbit(x) __builtin_signbit(x)
#define NAN __builtin_nanf("")
#define INFINITY __builtin_inff()
#endif
