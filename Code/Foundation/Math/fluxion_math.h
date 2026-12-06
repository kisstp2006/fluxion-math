/* SPDX-License-Identifier: BSL-1.0 */

/*
 * Fluxion Math - the arithmetic a renderer and a scene graph are made of, in C.
 *
 * Eight pieces that fit together:
 *
 *   scalar     angles, ranges, and comparing two floats that have been
 *              through something
 *   vec        fx_math_vec2, fx_math_vec3, fx_math_vec4
 *   mat        fx_math_mat2, fx_math_mat3, fx_math_mat4, column-major
 *   quat       a rotation, as four numbers
 *   transform  where a thing is, which way it faces, and how big it is
 *   proj       projections, and the one place the graphics APIs disagree
 *   bounds     fx_math_aabb, fx_math_sphere, fx_math_plane, fx_math_ray, fx_math_frustum, and the
 *              tests between them
 *   ease       curves, for the things that move
 *
 * Everything is float, every type is a plain struct with the layout a GPU
 * takes (fx_math_vec3 is twelve bytes, fx_math_mat4 sixty-four, column after column),
 * and nothing here allocates.
 *
 * Every function is defined in this header, static inline, so a call costs
 * nothing a hand-written expression would not. A library that has to be
 * called through a symbol - a DLL for .NET, say - compiles
 * Implementation/fluxion_math.c with FX_MATH_BUILD (and FX_MATH_SHARED for a
 * shared library) and gets every function once more as a symbol under the
 * same name, exported from a shared one.
 *
 * The conventions are OpenGL's and most textbooks': column-major matrices
 * applied to column vectors, so fx_math_mat4_mul(projection, fx_math_mat4_mul(view,
 * model)) applies the model matrix first; right-handed by default, with
 * left-handed available everywhere it means something.
 */

#ifndef FLUXION_MATH_H
#define FLUXION_MATH_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/* The five functions taken from the C library. Where there is none - a
 * freestanding wasm build - they are declared here, and whoever links the
 * program supplies them (the Zig API does: see src/native.zig). */
#if defined(__STDC_HOSTED__) && __STDC_HOSTED__ == 0
float tanf(float x);
float acosf(float x);
float asinf(float x);
float atan2f(float y, float x);
float fmodf(float x, float y);
#else
#include <math.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#define FX_MATH_ABI_VERSION 1u

/* The compiler's own square root, floor and the rest are what keep these
 * one instruction each; a compiler without them gets the C library's. */
#if !defined(__GNUC__) && !defined(__clang__)
#  define __builtin_sqrtf sqrtf
#  define __builtin_fabsf fabsf
#  define __builtin_floorf floorf
#  define __builtin_ceilf ceilf
#  define __builtin_roundf roundf
#  define __builtin_sinf sinf
#  define __builtin_cosf cosf
#  define __builtin_exp2f exp2f
#  define __builtin_isnan isnan
#  define __builtin_isinf isinf
#  define __builtin_inff() ((float)INFINITY)
#endif

#include "fluxion_basics.h"

#if !defined(FX_MATH_BUILD)
# define FX_MATH_API static inline
#elif defined(FX_MATH_SHARED)
# define FX_MATH_API FX_EXPORT
#else
# define FX_MATH_API
#endif

/* ------------------------------------------------------------------------
 * Types
 * --------------------------------------------------------------------- */

typedef struct fx_math_vec2 { float x, y; } fx_math_vec2;
typedef struct fx_math_vec3 { float x, y, z; } fx_math_vec3;
typedef struct fx_math_vec4 { float x, y, z, w; } fx_math_vec4;

typedef struct fx_math_mat2 { fx_math_vec2 cols[2]; } fx_math_mat2;
typedef struct fx_math_mat3 { fx_math_vec3 cols[3]; } fx_math_mat3;
typedef struct fx_math_mat4 { fx_math_vec4 cols[4]; } fx_math_mat4;

/* x, y, z the axis times the sine of half the angle, w its cosine. */
typedef struct fx_math_quat { float x, y, z, w; } fx_math_quat;

/* Scale first, then rotation, then translation. */
typedef struct fx_math_transform {
    fx_math_vec3 translation;
    fx_math_quat rotation;
    fx_math_vec3 scale;
} fx_math_transform;

typedef struct fx_math_euler { float pitch, yaw, roll; } fx_math_euler;

typedef struct fx_math_aabb { fx_math_vec3 min, max; } fx_math_aabb;
/* A negative radius is the empty sphere. */
typedef struct fx_math_sphere { fx_math_vec3 center; float radius; } fx_math_sphere;
/* The points p with dot(normal, p) + d == 0. */
typedef struct fx_math_plane { fx_math_vec3 normal; float d; } fx_math_plane;
/* The direction is length one. */
typedef struct fx_math_ray { fx_math_vec3 origin, direction; } fx_math_ray;
/* Left, right, bottom, top, near, far, every normal pointing in. */
typedef struct fx_math_frustum { fx_math_plane planes[6]; } fx_math_frustum;

typedef struct fx_math_triangle_hit {
    float t, u, v;
    bool front_facing;
} fx_math_triangle_hit;

typedef enum fx_math_containment {
    FX_MATH_OUTSIDE = 0,
    FX_MATH_INTERSECTING = 1,
    FX_MATH_INSIDE = 2
} fx_math_containment;

typedef enum fx_math_plane_side {
    FX_MATH_PLANE_FRONT = 0,
    FX_MATH_PLANE_BACK = 1,
    FX_MATH_PLANE_ON = 2
} fx_math_plane_side;

typedef enum fx_math_handedness { FX_MATH_RIGHT_HANDED = 0, FX_MATH_LEFT_HANDED = 1 } fx_math_handedness;
typedef enum fx_math_depth { FX_MATH_DEPTH_NEG_ONE_TO_ONE = 0, FX_MATH_DEPTH_ZERO_TO_ONE = 1 } fx_math_depth;

/* What a graphics API's clip space is: its depth range, whether y points
 * down (Vulkan), and whether depth is reversed (near at 1). */
typedef struct fx_math_clip {
    fx_math_depth depth;
    bool flip_y;
    bool reverse_z;
} fx_math_clip;

typedef struct fx_math_perspective_desc {
    float fov_y, aspect, z_near, z_far;
    fx_math_clip clip;
    fx_math_handedness handedness;
} fx_math_perspective_desc;

typedef struct fx_math_infinite_perspective_desc {
    float fov_y, aspect, z_near;
    fx_math_clip clip;
    fx_math_handedness handedness;
} fx_math_infinite_perspective_desc;

/* A box: what fx_math_frustum_matrix and fx_math_orthographic take. */
typedef struct fx_math_box_projection {
    float left, right, bottom, top, z_near, z_far;
    fx_math_clip clip;
    fx_math_handedness handedness;
} fx_math_box_projection;

typedef enum fx_math_ease {
    FX_MATH_EASE_LINEAR,
    FX_MATH_EASE_QUAD_IN, FX_MATH_EASE_QUAD_OUT, FX_MATH_EASE_QUAD_IN_OUT,
    FX_MATH_EASE_CUBIC_IN, FX_MATH_EASE_CUBIC_OUT, FX_MATH_EASE_CUBIC_IN_OUT,
    FX_MATH_EASE_QUART_IN, FX_MATH_EASE_QUART_OUT, FX_MATH_EASE_QUART_IN_OUT,
    FX_MATH_EASE_QUINT_IN, FX_MATH_EASE_QUINT_OUT, FX_MATH_EASE_QUINT_IN_OUT,
    FX_MATH_EASE_SINE_IN, FX_MATH_EASE_SINE_OUT, FX_MATH_EASE_SINE_IN_OUT,
    FX_MATH_EASE_EXPO_IN, FX_MATH_EASE_EXPO_OUT, FX_MATH_EASE_EXPO_IN_OUT,
    FX_MATH_EASE_CIRC_IN, FX_MATH_EASE_CIRC_OUT, FX_MATH_EASE_CIRC_IN_OUT,
    FX_MATH_EASE_BACK_IN, FX_MATH_EASE_BACK_OUT, FX_MATH_EASE_BACK_IN_OUT,
    FX_MATH_EASE_ELASTIC_IN, FX_MATH_EASE_ELASTIC_OUT, FX_MATH_EASE_ELASTIC_IN_OUT,
    FX_MATH_EASE_BOUNCE_IN, FX_MATH_EASE_BOUNCE_OUT, FX_MATH_EASE_BOUNCE_IN_OUT,
    FX_MATH_EASE_COUNT
} fx_math_ease;

/* ------------------------------------------------------------------------
 * Scalar
 * --------------------------------------------------------------------- */

#define FX_MATH_PI 3.14159265358979323846f
#define FX_MATH_TAU 6.28318530717958647692f
#define FX_MATH_EPSILON 1.1920928955078125e-07f

FX_MATH_API uint32_t fx_math_abi_version(void) { return FX_MATH_ABI_VERSION; }

/* The smaller; a NaN loses to a number, as fminf has it. */
FX_MATH_API float fx_math_minf(float a, float b) { return (a < b || b != b) ? a : b; }
FX_MATH_API float fx_math_maxf(float a, float b) { return (a > b || b != b) ? a : b; }
FX_MATH_API float fx_math_absf(float a) { return __builtin_fabsf(a); }
FX_MATH_API float fx_math_sqrtf(float a) { return __builtin_sqrtf(a); }
FX_MATH_API bool fx_math_is_finite(float a) { return !__builtin_isnan(a) && !__builtin_isinf(a); }
FX_MATH_API float fx_math_inf(void) { return __builtin_inff(); }

FX_MATH_API float fx_math_radians(float degrees) { return degrees * (FX_MATH_PI / 180.0f); }
FX_MATH_API float fx_math_degrees(float radians) { return radians * (180.0f / FX_MATH_PI); }
FX_MATH_API float fx_math_turns(float turns) { return turns * FX_MATH_TAU; }

/* Into [-pi, pi). */
FX_MATH_API float fx_math_wrap_angle(float value) {
    /* A floored remainder: fmodf's, moved up a turn when it is negative. */
    float wrapped = fmodf(value + FX_MATH_PI, FX_MATH_TAU);
    if (wrapped < 0) wrapped += FX_MATH_TAU;
    return wrapped - FX_MATH_PI;
}
/* The shortest way round from one angle to the other. */
FX_MATH_API float fx_math_angle_delta(float from, float to) { return fx_math_wrap_angle(to - from); }
FX_MATH_API float fx_math_lerp_angle(float from, float to, float t) {
    return fx_math_wrap_angle(from + fx_math_angle_delta(from, to) * t);
}

FX_MATH_API float fx_math_clampf(float value, float low, float high) {
    return fx_math_minf(fx_math_maxf(value, low), high);
}
FX_MATH_API float fx_math_saturate(float value) { return fx_math_clampf(value, 0.0f, 1.0f); }
/* Exactly a at 0 and exactly b at 1. */
FX_MATH_API float fx_math_lerpf(float a, float b, float t) { return a * (1.0f - t) + b * t; }
/* Where value is between a and b; 0 when they are the same. */
FX_MATH_API float fx_math_unlerp(float a, float b, float value) {
    float span = b - a;
    return span == 0 ? 0.0f : (value - a) / span;
}
FX_MATH_API float fx_math_remap(float value, float in_low, float in_high, float out_low, float out_high) {
    return fx_math_lerpf(out_low, out_high, fx_math_unlerp(in_low, in_high, value));
}
FX_MATH_API float fx_math_step(float edge, float value) { return value < edge ? 0.0f : 1.0f; }
FX_MATH_API float fx_math_smoothstep(float low, float high, float value) {
    float t = fx_math_saturate(fx_math_unlerp(low, high, value));
    return t * t * (3.0f - 2.0f * t);
}
FX_MATH_API float fx_math_smootherstep(float low, float high, float value) {
    float t = fx_math_saturate(fx_math_unlerp(low, high, value));
    return t * t * t * (t * (t * 6.0f - 15.0f) + 10.0f);
}
FX_MATH_API float fx_math_signf(float value) {
    if (value > 0) return 1.0f;
    if (value < 0) return -1.0f;
    return 0.0f;
}
FX_MATH_API float fx_math_move_towards(float value, float target, float max_delta) {
    float delta = target - value;
    if (fx_math_absf(delta) <= max_delta) return target;
    return value + fx_math_signf(delta) * max_delta;
}
/* Frame-rate-independent smoothing: half the way to target every half_life. */
FX_MATH_API float fx_math_damp(float current, float target, float half_life, float dt) {
    if (half_life <= 0) return target;
    return fx_math_lerpf(target, current, __builtin_exp2f(-dt / half_life));
}
/* Within tolerance absolutely, or relatively to the larger. */
FX_MATH_API bool fx_math_approx_eql(float a, float b, float tolerance) {
    if (a == b) return true;
    float diff = fx_math_absf(a - b);
    if (diff <= tolerance) return true;
    return diff <= tolerance * fx_math_maxf(fx_math_absf(a), fx_math_absf(b));
}
FX_MATH_API bool fx_math_approx(float a, float b) { return fx_math_approx_eql(a, b, 1e-5f); }

/* ------------------------------------------------------------------------
 * Vec2
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_vec2 fx_math_vec2_make(float x, float y) { fx_math_vec2 r = { x, y }; return r; }
FX_MATH_API fx_math_vec2 fx_math_vec2_splat(float v) { return fx_math_vec2_make(v, v); }
FX_MATH_API fx_math_vec2 fx_math_vec2_add(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_vec2_make(a.x + b.x, a.y + b.y); }
FX_MATH_API fx_math_vec2 fx_math_vec2_sub(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_vec2_make(a.x - b.x, a.y - b.y); }
FX_MATH_API fx_math_vec2 fx_math_vec2_mul(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_vec2_make(a.x * b.x, a.y * b.y); }
FX_MATH_API fx_math_vec2 fx_math_vec2_div(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_vec2_make(a.x / b.x, a.y / b.y); }
FX_MATH_API fx_math_vec2 fx_math_vec2_scale(fx_math_vec2 v, float s) { return fx_math_vec2_make(v.x * s, v.y * s); }
FX_MATH_API fx_math_vec2 fx_math_vec2_neg(fx_math_vec2 v) { return fx_math_vec2_make(-v.x, -v.y); }
/* a + b * s. */
FX_MATH_API fx_math_vec2 fx_math_vec2_mul_add(fx_math_vec2 a, fx_math_vec2 b, float s) {
    return fx_math_vec2_make(b.x * s + a.x, b.y * s + a.y);
}
FX_MATH_API float fx_math_vec2_dot(fx_math_vec2 a, fx_math_vec2 b) { return a.x * b.x + a.y * b.y; }
/* The z of the 3D cross product; positive when b is anticlockwise of a. */
FX_MATH_API float fx_math_vec2_cross_z(fx_math_vec2 a, fx_math_vec2 b) { return a.x * b.y - a.y * b.x; }
FX_MATH_API fx_math_vec2 fx_math_vec2_perp(fx_math_vec2 v) { return fx_math_vec2_make(-v.y, v.x); }
FX_MATH_API float fx_math_vec2_len_sq(fx_math_vec2 v) { return fx_math_vec2_dot(v, v); }
FX_MATH_API float fx_math_vec2_len(fx_math_vec2 v) { return fx_math_sqrtf(fx_math_vec2_len_sq(v)); }
FX_MATH_API float fx_math_vec2_dist_sq(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_vec2_len_sq(fx_math_vec2_sub(a, b)); }
FX_MATH_API float fx_math_vec2_dist(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_vec2_len(fx_math_vec2_sub(a, b)); }
/* False, and *out untouched, for a zero-length vector. */
FX_MATH_API bool fx_math_vec2_try_norm(fx_math_vec2 v, fx_math_vec2 *out) {
    float l = fx_math_vec2_len(v);
    if (l == 0) return false;
    *out = fx_math_vec2_scale(v, 1.0f / l);
    return true;
}
/* Zero for a zero-length vector, not NaN. */
FX_MATH_API fx_math_vec2 fx_math_vec2_norm(fx_math_vec2 v) {
    fx_math_vec2 r = { 0, 0 };
    fx_math_vec2_try_norm(v, &r);
    return r;
}
FX_MATH_API fx_math_vec2 fx_math_vec2_clamp_len(fx_math_vec2 v, float max_len) {
    float l = fx_math_vec2_len(v);
    if (l <= max_len || l == 0) return v;
    return fx_math_vec2_scale(v, max_len / l);
}
FX_MATH_API fx_math_vec2 fx_math_vec2_min(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_vec2_make(fx_math_minf(a.x, b.x), fx_math_minf(a.y, b.y)); }
FX_MATH_API fx_math_vec2 fx_math_vec2_max(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_vec2_make(fx_math_maxf(a.x, b.x), fx_math_maxf(a.y, b.y)); }
FX_MATH_API fx_math_vec2 fx_math_vec2_clamp(fx_math_vec2 v, fx_math_vec2 low, fx_math_vec2 high) { return fx_math_vec2_min(fx_math_vec2_max(v, low), high); }
FX_MATH_API fx_math_vec2 fx_math_vec2_abs(fx_math_vec2 v) { return fx_math_vec2_make(fx_math_absf(v.x), fx_math_absf(v.y)); }
FX_MATH_API fx_math_vec2 fx_math_vec2_floor(fx_math_vec2 v) { return fx_math_vec2_make(__builtin_floorf(v.x), __builtin_floorf(v.y)); }
FX_MATH_API fx_math_vec2 fx_math_vec2_ceil(fx_math_vec2 v) { return fx_math_vec2_make(__builtin_ceilf(v.x), __builtin_ceilf(v.y)); }
FX_MATH_API fx_math_vec2 fx_math_vec2_round(fx_math_vec2 v) { return fx_math_vec2_make(__builtin_roundf(v.x), __builtin_roundf(v.y)); }
FX_MATH_API float fx_math_vec2_max_comp(fx_math_vec2 v) { return fx_math_maxf(v.x, v.y); }
FX_MATH_API float fx_math_vec2_min_comp(fx_math_vec2 v) { return fx_math_minf(v.x, v.y); }
FX_MATH_API fx_math_vec2 fx_math_vec2_lerp(fx_math_vec2 a, fx_math_vec2 b, float t) {
    float inv = 1.0f - t;
    return fx_math_vec2_make(a.x * inv + b.x * t, a.y * inv + b.y * t);
}
FX_MATH_API fx_math_vec2 fx_math_vec2_reflect(fx_math_vec2 v, fx_math_vec2 normal) {
    return fx_math_vec2_sub(v, fx_math_vec2_scale(normal, 2.0f * fx_math_vec2_dot(v, normal)));
}
FX_MATH_API fx_math_vec2 fx_math_vec2_project(fx_math_vec2 v, fx_math_vec2 onto) {
    float d = fx_math_vec2_len_sq(onto);
    if (d == 0) return fx_math_vec2_make(0, 0);
    return fx_math_vec2_scale(onto, fx_math_vec2_dot(v, onto) / d);
}
FX_MATH_API fx_math_vec2 fx_math_vec2_reject(fx_math_vec2 v, fx_math_vec2 from) { return fx_math_vec2_sub(v, fx_math_vec2_project(v, from)); }
FX_MATH_API float fx_math_vec2_angle_between(fx_math_vec2 a, fx_math_vec2 b) {
    float d = fx_math_sqrtf(fx_math_vec2_len_sq(a) * fx_math_vec2_len_sq(b));
    if (d == 0) return 0.0f;
    return acosf(fx_math_clampf(fx_math_vec2_dot(a, b) / d, -1.0f, 1.0f));
}
FX_MATH_API float fx_math_vec2_angle(fx_math_vec2 v) { return atan2f(v.y, v.x); }
FX_MATH_API fx_math_vec2 fx_math_vec2_from_angle(float radians) {
    return fx_math_vec2_make(__builtin_cosf(radians), __builtin_sinf(radians));
}
FX_MATH_API fx_math_vec2 fx_math_vec2_rotate(fx_math_vec2 v, float radians) {
    float c = __builtin_cosf(radians);
    float s = __builtin_sinf(radians);
    return fx_math_vec2_make(v.x * c - v.y * s, v.x * s + v.y * c);
}
FX_MATH_API fx_math_vec2 fx_math_vec2_move_towards(fx_math_vec2 v, fx_math_vec2 target, float max_delta) {
    fx_math_vec2 delta = fx_math_vec2_sub(target, v);
    float l = fx_math_vec2_len(delta);
    if (l <= max_delta || l == 0) return target;
    return fx_math_vec2_add(v, fx_math_vec2_scale(delta, max_delta / l));
}
FX_MATH_API bool fx_math_vec2_eql(fx_math_vec2 a, fx_math_vec2 b) { return a.x == b.x && a.y == b.y; }
FX_MATH_API bool fx_math_vec2_approx_eql(fx_math_vec2 a, fx_math_vec2 b) { return fx_math_approx(a.x, b.x) && fx_math_approx(a.y, b.y); }
FX_MATH_API bool fx_math_vec2_is_finite(fx_math_vec2 v) { return fx_math_is_finite(v.x) && fx_math_is_finite(v.y); }

/* ------------------------------------------------------------------------
 * Vec3
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_vec3 fx_math_vec3_make(float x, float y, float z) { fx_math_vec3 r = { x, y, z }; return r; }
FX_MATH_API fx_math_vec3 fx_math_vec3_splat(float v) { return fx_math_vec3_make(v, v, v); }
FX_MATH_API fx_math_vec3 fx_math_vec3_add(fx_math_vec3 a, fx_math_vec3 b) { return fx_math_vec3_make(a.x + b.x, a.y + b.y, a.z + b.z); }
FX_MATH_API fx_math_vec3 fx_math_vec3_sub(fx_math_vec3 a, fx_math_vec3 b) { return fx_math_vec3_make(a.x - b.x, a.y - b.y, a.z - b.z); }
FX_MATH_API fx_math_vec3 fx_math_vec3_mul(fx_math_vec3 a, fx_math_vec3 b) { return fx_math_vec3_make(a.x * b.x, a.y * b.y, a.z * b.z); }
FX_MATH_API fx_math_vec3 fx_math_vec3_div(fx_math_vec3 a, fx_math_vec3 b) { return fx_math_vec3_make(a.x / b.x, a.y / b.y, a.z / b.z); }
FX_MATH_API fx_math_vec3 fx_math_vec3_scale(fx_math_vec3 v, float s) { return fx_math_vec3_make(v.x * s, v.y * s, v.z * s); }
FX_MATH_API fx_math_vec3 fx_math_vec3_neg(fx_math_vec3 v) { return fx_math_vec3_make(-v.x, -v.y, -v.z); }
FX_MATH_API fx_math_vec3 fx_math_vec3_mul_add(fx_math_vec3 a, fx_math_vec3 b, float s) {
    return fx_math_vec3_make(b.x * s + a.x, b.y * s + a.y, b.z * s + a.z);
}
FX_MATH_API float fx_math_vec3_dot(fx_math_vec3 a, fx_math_vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
FX_MATH_API fx_math_vec3 fx_math_vec3_cross(fx_math_vec3 a, fx_math_vec3 b) {
    return fx_math_vec3_make(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
}
FX_MATH_API float fx_math_vec3_len_sq(fx_math_vec3 v) { return fx_math_vec3_dot(v, v); }
FX_MATH_API float fx_math_vec3_len(fx_math_vec3 v) { return fx_math_sqrtf(fx_math_vec3_len_sq(v)); }
FX_MATH_API float fx_math_vec3_dist_sq(fx_math_vec3 a, fx_math_vec3 b) { return fx_math_vec3_len_sq(fx_math_vec3_sub(a, b)); }
FX_MATH_API float fx_math_vec3_dist(fx_math_vec3 a, fx_math_vec3 b) { return fx_math_vec3_len(fx_math_vec3_sub(a, b)); }
FX_MATH_API bool fx_math_vec3_try_norm(fx_math_vec3 v, fx_math_vec3 *out) {
    float l = fx_math_vec3_len(v);
    if (l == 0) return false;
    *out = fx_math_vec3_scale(v, 1.0f / l);
    return true;
}
FX_MATH_API fx_math_vec3 fx_math_vec3_norm(fx_math_vec3 v) {
    fx_math_vec3 r = { 0, 0, 0 };
    fx_math_vec3_try_norm(v, &r);
    return r;
}
FX_MATH_API fx_math_vec3 fx_math_vec3_clamp_len(fx_math_vec3 v, float max_len) {
    float l = fx_math_vec3_len(v);
    if (l <= max_len || l == 0) return v;
    return fx_math_vec3_scale(v, max_len / l);
}
FX_MATH_API fx_math_vec3 fx_math_vec3_min(fx_math_vec3 a, fx_math_vec3 b) {
    return fx_math_vec3_make(fx_math_minf(a.x, b.x), fx_math_minf(a.y, b.y), fx_math_minf(a.z, b.z));
}
FX_MATH_API fx_math_vec3 fx_math_vec3_max(fx_math_vec3 a, fx_math_vec3 b) {
    return fx_math_vec3_make(fx_math_maxf(a.x, b.x), fx_math_maxf(a.y, b.y), fx_math_maxf(a.z, b.z));
}
FX_MATH_API fx_math_vec3 fx_math_vec3_clamp(fx_math_vec3 v, fx_math_vec3 low, fx_math_vec3 high) { return fx_math_vec3_min(fx_math_vec3_max(v, low), high); }
FX_MATH_API fx_math_vec3 fx_math_vec3_abs(fx_math_vec3 v) { return fx_math_vec3_make(fx_math_absf(v.x), fx_math_absf(v.y), fx_math_absf(v.z)); }
FX_MATH_API fx_math_vec3 fx_math_vec3_floor(fx_math_vec3 v) {
    return fx_math_vec3_make(__builtin_floorf(v.x), __builtin_floorf(v.y), __builtin_floorf(v.z));
}
FX_MATH_API fx_math_vec3 fx_math_vec3_ceil(fx_math_vec3 v) {
    return fx_math_vec3_make(__builtin_ceilf(v.x), __builtin_ceilf(v.y), __builtin_ceilf(v.z));
}
FX_MATH_API fx_math_vec3 fx_math_vec3_round(fx_math_vec3 v) {
    return fx_math_vec3_make(__builtin_roundf(v.x), __builtin_roundf(v.y), __builtin_roundf(v.z));
}
FX_MATH_API float fx_math_vec3_max_comp(fx_math_vec3 v) { return fx_math_maxf(v.x, fx_math_maxf(v.y, v.z)); }
FX_MATH_API float fx_math_vec3_min_comp(fx_math_vec3 v) { return fx_math_minf(v.x, fx_math_minf(v.y, v.z)); }
FX_MATH_API fx_math_vec3 fx_math_vec3_lerp(fx_math_vec3 a, fx_math_vec3 b, float t) {
    float inv = 1.0f - t;
    return fx_math_vec3_make(a.x * inv + b.x * t, a.y * inv + b.y * t, a.z * inv + b.z * t);
}
FX_MATH_API fx_math_vec3 fx_math_vec3_reflect(fx_math_vec3 v, fx_math_vec3 normal) {
    return fx_math_vec3_sub(v, fx_math_vec3_scale(normal, 2.0f * fx_math_vec3_dot(v, normal)));
}
FX_MATH_API fx_math_vec3 fx_math_vec3_project(fx_math_vec3 v, fx_math_vec3 onto) {
    float d = fx_math_vec3_len_sq(onto);
    if (d == 0) return fx_math_vec3_make(0, 0, 0);
    return fx_math_vec3_scale(onto, fx_math_vec3_dot(v, onto) / d);
}
FX_MATH_API fx_math_vec3 fx_math_vec3_reject(fx_math_vec3 v, fx_math_vec3 from) { return fx_math_vec3_sub(v, fx_math_vec3_project(v, from)); }
FX_MATH_API float fx_math_vec3_angle_between(fx_math_vec3 a, fx_math_vec3 b) {
    float d = fx_math_sqrtf(fx_math_vec3_len_sq(a) * fx_math_vec3_len_sq(b));
    if (d == 0) return 0.0f;
    return acosf(fx_math_clampf(fx_math_vec3_dot(a, b) / d, -1.0f, 1.0f));
}
FX_MATH_API fx_math_vec3 fx_math_vec3_move_towards(fx_math_vec3 v, fx_math_vec3 target, float max_delta) {
    fx_math_vec3 delta = fx_math_vec3_sub(target, v);
    float l = fx_math_vec3_len(delta);
    if (l <= max_delta || l == 0) return target;
    return fx_math_vec3_add(v, fx_math_vec3_scale(delta, max_delta / l));
}
/* Some unit vector at right angles to v: crossed with the axis v is least
 * along, so the result never degenerates. */
FX_MATH_API fx_math_vec3 fx_math_vec3_any_perp(fx_math_vec3 v) {
    fx_math_vec3 a = fx_math_vec3_abs(v);
    fx_math_vec3 axis;
    if (a.x <= a.y && a.x <= a.z) axis = fx_math_vec3_make(1, 0, 0);
    else if (a.y <= a.z) axis = fx_math_vec3_make(0, 1, 0);
    else axis = fx_math_vec3_make(0, 0, 1);
    return fx_math_vec3_norm(fx_math_vec3_cross(v, axis));
}
FX_MATH_API bool fx_math_vec3_eql(fx_math_vec3 a, fx_math_vec3 b) { return a.x == b.x && a.y == b.y && a.z == b.z; }
FX_MATH_API bool fx_math_vec3_approx_eql(fx_math_vec3 a, fx_math_vec3 b) {
    return fx_math_approx(a.x, b.x) && fx_math_approx(a.y, b.y) && fx_math_approx(a.z, b.z);
}
FX_MATH_API bool fx_math_vec3_is_finite(fx_math_vec3 v) { return fx_math_is_finite(v.x) && fx_math_is_finite(v.y) && fx_math_is_finite(v.z); }

/* ------------------------------------------------------------------------
 * Vec4
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_vec4 fx_math_vec4_make(float x, float y, float z, float w) { fx_math_vec4 r = { x, y, z, w }; return r; }
FX_MATH_API fx_math_vec4 fx_math_vec4_splat(float v) { return fx_math_vec4_make(v, v, v, v); }
FX_MATH_API fx_math_vec4 fx_math_vec4_from_vec3(fx_math_vec3 v, float w) { return fx_math_vec4_make(v.x, v.y, v.z, w); }
FX_MATH_API fx_math_vec3 fx_math_vec4_xyz(fx_math_vec4 v) { return fx_math_vec3_make(v.x, v.y, v.z); }
FX_MATH_API fx_math_vec4 fx_math_vec4_add(fx_math_vec4 a, fx_math_vec4 b) { return fx_math_vec4_make(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w); }
FX_MATH_API fx_math_vec4 fx_math_vec4_sub(fx_math_vec4 a, fx_math_vec4 b) { return fx_math_vec4_make(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w); }
FX_MATH_API fx_math_vec4 fx_math_vec4_mul(fx_math_vec4 a, fx_math_vec4 b) { return fx_math_vec4_make(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w); }
FX_MATH_API fx_math_vec4 fx_math_vec4_div(fx_math_vec4 a, fx_math_vec4 b) { return fx_math_vec4_make(a.x / b.x, a.y / b.y, a.z / b.z, a.w / b.w); }
FX_MATH_API fx_math_vec4 fx_math_vec4_scale(fx_math_vec4 v, float s) { return fx_math_vec4_make(v.x * s, v.y * s, v.z * s, v.w * s); }
FX_MATH_API fx_math_vec4 fx_math_vec4_neg(fx_math_vec4 v) { return fx_math_vec4_make(-v.x, -v.y, -v.z, -v.w); }
FX_MATH_API fx_math_vec4 fx_math_vec4_mul_add(fx_math_vec4 a, fx_math_vec4 b, float s) {
    return fx_math_vec4_make(b.x * s + a.x, b.y * s + a.y, b.z * s + a.z, b.w * s + a.w);
}
FX_MATH_API float fx_math_vec4_dot(fx_math_vec4 a, fx_math_vec4 b) { return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w; }
FX_MATH_API float fx_math_vec4_len_sq(fx_math_vec4 v) { return fx_math_vec4_dot(v, v); }
FX_MATH_API float fx_math_vec4_len(fx_math_vec4 v) { return fx_math_sqrtf(fx_math_vec4_len_sq(v)); }
FX_MATH_API float fx_math_vec4_dist_sq(fx_math_vec4 a, fx_math_vec4 b) { return fx_math_vec4_len_sq(fx_math_vec4_sub(a, b)); }
FX_MATH_API float fx_math_vec4_dist(fx_math_vec4 a, fx_math_vec4 b) { return fx_math_vec4_len(fx_math_vec4_sub(a, b)); }
FX_MATH_API bool fx_math_vec4_try_norm(fx_math_vec4 v, fx_math_vec4 *out) {
    float l = fx_math_vec4_len(v);
    if (l == 0) return false;
    *out = fx_math_vec4_scale(v, 1.0f / l);
    return true;
}
FX_MATH_API fx_math_vec4 fx_math_vec4_norm(fx_math_vec4 v) {
    fx_math_vec4 r = { 0, 0, 0, 0 };
    fx_math_vec4_try_norm(v, &r);
    return r;
}
FX_MATH_API fx_math_vec4 fx_math_vec4_min(fx_math_vec4 a, fx_math_vec4 b) {
    return fx_math_vec4_make(fx_math_minf(a.x, b.x), fx_math_minf(a.y, b.y), fx_math_minf(a.z, b.z), fx_math_minf(a.w, b.w));
}
FX_MATH_API fx_math_vec4 fx_math_vec4_max(fx_math_vec4 a, fx_math_vec4 b) {
    return fx_math_vec4_make(fx_math_maxf(a.x, b.x), fx_math_maxf(a.y, b.y), fx_math_maxf(a.z, b.z), fx_math_maxf(a.w, b.w));
}
FX_MATH_API fx_math_vec4 fx_math_vec4_clamp(fx_math_vec4 v, fx_math_vec4 low, fx_math_vec4 high) { return fx_math_vec4_min(fx_math_vec4_max(v, low), high); }
FX_MATH_API fx_math_vec4 fx_math_vec4_abs(fx_math_vec4 v) { return fx_math_vec4_make(fx_math_absf(v.x), fx_math_absf(v.y), fx_math_absf(v.z), fx_math_absf(v.w)); }
FX_MATH_API fx_math_vec4 fx_math_vec4_floor(fx_math_vec4 v) {
    return fx_math_vec4_make(__builtin_floorf(v.x), __builtin_floorf(v.y), __builtin_floorf(v.z), __builtin_floorf(v.w));
}
FX_MATH_API fx_math_vec4 fx_math_vec4_ceil(fx_math_vec4 v) {
    return fx_math_vec4_make(__builtin_ceilf(v.x), __builtin_ceilf(v.y), __builtin_ceilf(v.z), __builtin_ceilf(v.w));
}
FX_MATH_API fx_math_vec4 fx_math_vec4_round(fx_math_vec4 v) {
    return fx_math_vec4_make(__builtin_roundf(v.x), __builtin_roundf(v.y), __builtin_roundf(v.z), __builtin_roundf(v.w));
}
FX_MATH_API float fx_math_vec4_max_comp(fx_math_vec4 v) { return fx_math_maxf(fx_math_maxf(v.x, v.y), fx_math_maxf(v.z, v.w)); }
FX_MATH_API float fx_math_vec4_min_comp(fx_math_vec4 v) { return fx_math_minf(fx_math_minf(v.x, v.y), fx_math_minf(v.z, v.w)); }
FX_MATH_API fx_math_vec4 fx_math_vec4_lerp(fx_math_vec4 a, fx_math_vec4 b, float t) {
    float inv = 1.0f - t;
    return fx_math_vec4_make(a.x * inv + b.x * t, a.y * inv + b.y * t, a.z * inv + b.z * t, a.w * inv + b.w * t);
}
FX_MATH_API bool fx_math_vec4_eql(fx_math_vec4 a, fx_math_vec4 b) { return a.x == b.x && a.y == b.y && a.z == b.z && a.w == b.w; }
FX_MATH_API bool fx_math_vec4_approx_eql(fx_math_vec4 a, fx_math_vec4 b) {
    return fx_math_approx(a.x, b.x) && fx_math_approx(a.y, b.y) && fx_math_approx(a.z, b.z) && fx_math_approx(a.w, b.w);
}
FX_MATH_API bool fx_math_vec4_is_finite(fx_math_vec4 v) {
    return fx_math_is_finite(v.x) && fx_math_is_finite(v.y) && fx_math_is_finite(v.z) && fx_math_is_finite(v.w);
}
/* x, y, z over w; false when w is zero. */
FX_MATH_API bool fx_math_vec4_perspective_divide(fx_math_vec4 v, fx_math_vec3 *out) {
    if (v.w == 0) return false;
    float inv = 1.0f / v.w;
    *out = fx_math_vec3_make(v.x * inv, v.y * inv, v.z * inv);
    return true;
}

/* ------------------------------------------------------------------------
 * Mat2
 * --------------------------------------------------------------------- */

FX_MATH_API float fx_math_vec2_at(fx_math_vec2 v, size_t i) { return i == 0 ? v.x : v.y; }
FX_MATH_API float fx_math_vec3_at(fx_math_vec3 v, size_t i) { return i == 0 ? v.x : i == 1 ? v.y : v.z; }
FX_MATH_API float fx_math_vec4_at(fx_math_vec4 v, size_t i) { return i == 0 ? v.x : i == 1 ? v.y : i == 2 ? v.z : v.w; }

FX_MATH_API fx_math_mat2 fx_math_mat2_identity(void) { fx_math_mat2 m = { { { 1, 0 }, { 0, 1 } } }; return m; }
FX_MATH_API fx_math_mat2 fx_math_mat2_from_cols(fx_math_vec2 c0, fx_math_vec2 c1) { fx_math_mat2 m = { { c0, c1 } }; return m; }
FX_MATH_API fx_math_mat2 fx_math_mat2_from_rows(fx_math_vec2 r0, fx_math_vec2 r1) {
    return fx_math_mat2_from_cols(fx_math_vec2_make(r0.x, r1.x), fx_math_vec2_make(r0.y, r1.y));
}
FX_MATH_API float fx_math_mat2_at(fx_math_mat2 m, size_t row, size_t col) { return fx_math_vec2_at(m.cols[col], row); }
FX_MATH_API fx_math_mat2 fx_math_mat2_from_angle(float radians) {
    float c = __builtin_cosf(radians);
    float s = __builtin_sinf(radians);
    return fx_math_mat2_from_cols(fx_math_vec2_make(c, s), fx_math_vec2_make(-s, c));
}
FX_MATH_API fx_math_mat2 fx_math_mat2_from_scale(fx_math_vec2 s) { return fx_math_mat2_from_cols(fx_math_vec2_make(s.x, 0), fx_math_vec2_make(0, s.y)); }
FX_MATH_API fx_math_vec2 fx_math_mat2_mul_vec2(fx_math_mat2 m, fx_math_vec2 v) {
    return fx_math_vec2_add(fx_math_vec2_scale(m.cols[0], v.x), fx_math_vec2_scale(m.cols[1], v.y));
}
FX_MATH_API fx_math_mat2 fx_math_mat2_mul(fx_math_mat2 a, fx_math_mat2 b) {
    return fx_math_mat2_from_cols(fx_math_mat2_mul_vec2(a, b.cols[0]), fx_math_mat2_mul_vec2(a, b.cols[1]));
}
FX_MATH_API fx_math_mat2 fx_math_mat2_scale(fx_math_mat2 m, float s) {
    return fx_math_mat2_from_cols(fx_math_vec2_scale(m.cols[0], s), fx_math_vec2_scale(m.cols[1], s));
}
FX_MATH_API fx_math_mat2 fx_math_mat2_transpose(fx_math_mat2 m) { return fx_math_mat2_from_rows(m.cols[0], m.cols[1]); }
FX_MATH_API float fx_math_mat2_det(fx_math_mat2 m) {
    return fx_math_mat2_at(m, 0, 0) * fx_math_mat2_at(m, 1, 1) - fx_math_mat2_at(m, 0, 1) * fx_math_mat2_at(m, 1, 0);
}
FX_MATH_API bool fx_math_mat2_inverse(fx_math_mat2 m, fx_math_mat2 *out) {
    float d = fx_math_mat2_det(m);
    if (d == 0) return false;
    float inv = 1.0f / d;
    *out = fx_math_mat2_from_cols(
        fx_math_vec2_make(fx_math_mat2_at(m, 1, 1) * inv, -fx_math_mat2_at(m, 1, 0) * inv),
        fx_math_vec2_make(-fx_math_mat2_at(m, 0, 1) * inv, fx_math_mat2_at(m, 0, 0) * inv));
    return true;
}
FX_MATH_API bool fx_math_mat2_eql(fx_math_mat2 a, fx_math_mat2 b) { return fx_math_vec2_eql(a.cols[0], b.cols[0]) && fx_math_vec2_eql(a.cols[1], b.cols[1]); }
FX_MATH_API bool fx_math_mat2_approx_eql(fx_math_mat2 a, fx_math_mat2 b) {
    return fx_math_vec2_approx_eql(a.cols[0], b.cols[0]) && fx_math_vec2_approx_eql(a.cols[1], b.cols[1]);
}

/* ------------------------------------------------------------------------
 * Quat (the parts Mat3 needs first)
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_quat fx_math_quat_make(float x, float y, float z, float w) { fx_math_quat q = { x, y, z, w }; return q; }
FX_MATH_API fx_math_quat fx_math_quat_identity(void) { return fx_math_quat_make(0, 0, 0, 1); }
FX_MATH_API float fx_math_quat_dot(fx_math_quat a, fx_math_quat b) { return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w; }
FX_MATH_API float fx_math_quat_len_sq(fx_math_quat q) { return fx_math_quat_dot(q, q); }
FX_MATH_API float fx_math_quat_len(fx_math_quat q) { return fx_math_sqrtf(fx_math_quat_len_sq(q)); }
/* The identity for a zero quaternion. */
FX_MATH_API fx_math_quat fx_math_quat_norm(fx_math_quat q) {
    float l = fx_math_quat_len(q);
    if (l == 0) return fx_math_quat_identity();
    float inv = 1.0f / l;
    return fx_math_quat_make(q.x * inv, q.y * inv, q.z * inv, q.w * inv);
}
/* The identity for a zero axis. */
FX_MATH_API fx_math_quat fx_math_quat_from_axis_angle(fx_math_vec3 axis, float radians) {
    fx_math_vec3 unit;
    if (!fx_math_vec3_try_norm(axis, &unit)) return fx_math_quat_identity();
    float half = radians * 0.5f;
    float s = __builtin_sinf(half);
    return fx_math_quat_make(unit.x * s, unit.y * s, unit.z * s, __builtin_cosf(half));
}

/* ------------------------------------------------------------------------
 * Mat3
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_mat3 fx_math_mat3_identity(void) { fx_math_mat3 m = { { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } } }; return m; }
FX_MATH_API fx_math_mat3 fx_math_mat3_from_cols(fx_math_vec3 c0, fx_math_vec3 c1, fx_math_vec3 c2) { fx_math_mat3 m = { { c0, c1, c2 } }; return m; }
FX_MATH_API fx_math_mat3 fx_math_mat3_from_rows(fx_math_vec3 r0, fx_math_vec3 r1, fx_math_vec3 r2) {
    return fx_math_mat3_from_cols(fx_math_vec3_make(r0.x, r1.x, r2.x), fx_math_vec3_make(r0.y, r1.y, r2.y), fx_math_vec3_make(r0.z, r1.z, r2.z));
}
FX_MATH_API float fx_math_mat3_at(fx_math_mat3 m, size_t row, size_t col) { return fx_math_vec3_at(m.cols[col], row); }
FX_MATH_API fx_math_mat3 fx_math_mat3_from_scale(fx_math_vec3 s) {
    return fx_math_mat3_from_cols(fx_math_vec3_make(s.x, 0, 0), fx_math_vec3_make(0, s.y, 0), fx_math_vec3_make(0, 0, s.z));
}
/* The rotation q is, normalised first. */
FX_MATH_API fx_math_mat3 fx_math_mat3_from_quat(fx_math_quat q) {
    fx_math_quat n = fx_math_quat_norm(q);
    float x = n.x, y = n.y, z = n.z, w = n.w;
    float xx = x * x, yy = y * y, zz = z * z;
    float xy = x * y, xz = x * z, yz = y * z;
    float wx = w * x, wy = w * y, wz = w * z;
    return fx_math_mat3_from_cols(
        fx_math_vec3_make(1 - 2 * (yy + zz), 2 * (xy + wz), 2 * (xz - wy)),
        fx_math_vec3_make(2 * (xy - wz), 1 - 2 * (xx + zz), 2 * (yz + wx)),
        fx_math_vec3_make(2 * (xz + wy), 2 * (yz - wx), 1 - 2 * (xx + yy)));
}
FX_MATH_API fx_math_mat3 fx_math_mat3_from_axis_angle(fx_math_vec3 axis, float radians) {
    return fx_math_mat3_from_quat(fx_math_quat_from_axis_angle(axis, radians));
}
FX_MATH_API fx_math_vec3 fx_math_mat3_mul_vec3(fx_math_mat3 m, fx_math_vec3 v) {
    return fx_math_vec3_add(fx_math_vec3_add(fx_math_vec3_scale(m.cols[0], v.x), fx_math_vec3_scale(m.cols[1], v.y)), fx_math_vec3_scale(m.cols[2], v.z));
}
FX_MATH_API fx_math_mat3 fx_math_mat3_mul(fx_math_mat3 a, fx_math_mat3 b) {
    return fx_math_mat3_from_cols(fx_math_mat3_mul_vec3(a, b.cols[0]), fx_math_mat3_mul_vec3(a, b.cols[1]), fx_math_mat3_mul_vec3(a, b.cols[2]));
}
FX_MATH_API fx_math_mat3 fx_math_mat3_scale(fx_math_mat3 m, float s) {
    return fx_math_mat3_from_cols(fx_math_vec3_scale(m.cols[0], s), fx_math_vec3_scale(m.cols[1], s), fx_math_vec3_scale(m.cols[2], s));
}
FX_MATH_API fx_math_mat3 fx_math_mat3_transpose(fx_math_mat3 m) { return fx_math_mat3_from_rows(m.cols[0], m.cols[1], m.cols[2]); }
FX_MATH_API float fx_math_mat3_det(fx_math_mat3 m) { return fx_math_vec3_dot(m.cols[0], fx_math_vec3_cross(m.cols[1], m.cols[2])); }
FX_MATH_API bool fx_math_mat3_inverse(fx_math_mat3 m, fx_math_mat3 *out) {
    fx_math_vec3 r0 = fx_math_vec3_cross(m.cols[1], m.cols[2]);
    fx_math_vec3 r1 = fx_math_vec3_cross(m.cols[2], m.cols[0]);
    fx_math_vec3 r2 = fx_math_vec3_cross(m.cols[0], m.cols[1]);
    float d = fx_math_vec3_dot(m.cols[0], r0);
    if (d == 0) return false;
    float inv = 1.0f / d;
    *out = fx_math_mat3_from_rows(fx_math_vec3_scale(r0, inv), fx_math_vec3_scale(r1, inv), fx_math_vec3_scale(r2, inv));
    return true;
}
/* The inverse transpose: what carries normals. */
FX_MATH_API bool fx_math_mat3_normal_matrix(fx_math_mat3 m, fx_math_mat3 *out) {
    fx_math_mat3 inv;
    if (!fx_math_mat3_inverse(m, &inv)) return false;
    *out = fx_math_mat3_transpose(inv);
    return true;
}
FX_MATH_API fx_math_mat4 fx_math_mat3_to_mat4(fx_math_mat3 m) {
    fx_math_mat4 r = { { fx_math_vec4_from_vec3(m.cols[0], 0), fx_math_vec4_from_vec3(m.cols[1], 0), fx_math_vec4_from_vec3(m.cols[2], 0), { 0, 0, 0, 1 } } };
    return r;
}
FX_MATH_API bool fx_math_mat3_eql(fx_math_mat3 a, fx_math_mat3 b) {
    return fx_math_vec3_eql(a.cols[0], b.cols[0]) && fx_math_vec3_eql(a.cols[1], b.cols[1]) && fx_math_vec3_eql(a.cols[2], b.cols[2]);
}
FX_MATH_API bool fx_math_mat3_approx_eql(fx_math_mat3 a, fx_math_mat3 b) {
    return fx_math_vec3_approx_eql(a.cols[0], b.cols[0]) && fx_math_vec3_approx_eql(a.cols[1], b.cols[1]) &&
        fx_math_vec3_approx_eql(a.cols[2], b.cols[2]);
}

/* ------------------------------------------------------------------------
 * Mat4
 * --------------------------------------------------------------------- */

/* Four floats as one value where the compiler has vector types; the helpers
 * are not FX_MATH_API, so they are no part of the library's symbols. */
#if defined(__GNUC__) || defined(__clang__) || defined(__Aro__)
#  define FX_MATH_VECTORS 1
typedef float fx_math__v4 __attribute__((vector_size(16)));
static inline fx_math__v4 fx_math__v4_load(fx_math_vec4 v) { fx_math__v4 r = { v.x, v.y, v.z, v.w }; return r; }
static inline fx_math__v4 fx_math__v4_splat(float s) { fx_math__v4 r = { s, s, s, s }; return r; }
static inline fx_math_vec4 fx_math__v4_store(fx_math__v4 v) { fx_math_vec4 r = { v[0], v[1], v[2], v[3] }; return r; }
#endif

FX_MATH_API fx_math_mat4 fx_math_mat4_identity(void) {
    fx_math_mat4 m = { { { 1, 0, 0, 0 }, { 0, 1, 0, 0 }, { 0, 0, 1, 0 }, { 0, 0, 0, 1 } } };
    return m;
}
FX_MATH_API fx_math_mat4 fx_math_mat4_from_cols(fx_math_vec4 c0, fx_math_vec4 c1, fx_math_vec4 c2, fx_math_vec4 c3) {
    fx_math_mat4 m = { { c0, c1, c2, c3 } };
    return m;
}
FX_MATH_API fx_math_mat4 fx_math_mat4_from_rows(fx_math_vec4 r0, fx_math_vec4 r1, fx_math_vec4 r2, fx_math_vec4 r3) {
    return fx_math_mat4_from_cols(
        fx_math_vec4_make(r0.x, r1.x, r2.x, r3.x), fx_math_vec4_make(r0.y, r1.y, r2.y, r3.y),
        fx_math_vec4_make(r0.z, r1.z, r2.z, r3.z), fx_math_vec4_make(r0.w, r1.w, r2.w, r3.w));
}
FX_MATH_API float fx_math_mat4_at(fx_math_mat4 m, size_t row, size_t col) { return fx_math_vec4_at(m.cols[col], row); }
FX_MATH_API fx_math_vec4 fx_math_mat4_row(fx_math_mat4 m, size_t i) {
    return fx_math_vec4_make(fx_math_mat4_at(m, i, 0), fx_math_mat4_at(m, i, 1), fx_math_mat4_at(m, i, 2), fx_math_mat4_at(m, i, 3));
}
FX_MATH_API fx_math_mat4 fx_math_mat4_from_translation(fx_math_vec3 t) {
    fx_math_mat4 m = fx_math_mat4_identity();
    m.cols[3] = fx_math_vec4_from_vec3(t, 1);
    return m;
}
FX_MATH_API fx_math_mat4 fx_math_mat4_from_scale(fx_math_vec3 s) {
    return fx_math_mat4_from_cols(fx_math_vec4_make(s.x, 0, 0, 0), fx_math_vec4_make(0, s.y, 0, 0), fx_math_vec4_make(0, 0, s.z, 0), fx_math_vec4_make(0, 0, 0, 1));
}
FX_MATH_API fx_math_mat4 fx_math_mat4_from_quat(fx_math_quat q) { return fx_math_mat3_to_mat4(fx_math_mat3_from_quat(q)); }
FX_MATH_API fx_math_mat4 fx_math_mat4_from_axis_angle(fx_math_vec3 axis, float radians) {
    return fx_math_mat4_from_quat(fx_math_quat_from_axis_angle(axis, radians));
}
/* Translation, rotation, scale: scale applied first. */
FX_MATH_API fx_math_mat4 fx_math_mat4_from_trs(fx_math_vec3 position, fx_math_quat rotation, fx_math_vec3 s) {
    fx_math_mat3 r = fx_math_mat3_from_quat(rotation);
    return fx_math_mat4_from_cols(
        fx_math_vec4_from_vec3(fx_math_vec3_scale(r.cols[0], s.x), 0),
        fx_math_vec4_from_vec3(fx_math_vec3_scale(r.cols[1], s.y), 0),
        fx_math_vec4_from_vec3(fx_math_vec3_scale(r.cols[2], s.z), 0),
        fx_math_vec4_from_vec3(position, 1));
}
/* ((c0 x + c1 y) + c2 z) + c3 w, two roundings a term, no fused multiply-add:
 * on four lanes at once where the compiler has vector types (GCC, Clang, and
 * Zig's translation of this header, which makes them @Vector), field by field
 * elsewhere. The same sums in the same order, so the same bits either way. */
FX_MATH_API fx_math_vec4 fx_math_mat4_mul_vec4(fx_math_mat4 m, fx_math_vec4 v) {
#if defined(FX_MATH_VECTORS)
    fx_math__v4 r = fx_math__v4_load(m.cols[0]) * fx_math__v4_splat(v.x) + fx_math__v4_load(m.cols[1]) * fx_math__v4_splat(v.y);
    r = r + fx_math__v4_load(m.cols[2]) * fx_math__v4_splat(v.z);
    r = r + fx_math__v4_load(m.cols[3]) * fx_math__v4_splat(v.w);
    return fx_math__v4_store(r);
#else
    return fx_math_vec4_add(fx_math_vec4_add(fx_math_vec4_add(fx_math_vec4_scale(m.cols[0], v.x), fx_math_vec4_scale(m.cols[1], v.y)),
        fx_math_vec4_scale(m.cols[2], v.z)), fx_math_vec4_scale(m.cols[3], v.w));
#endif
}
FX_MATH_API fx_math_mat4 fx_math_mat4_mul(fx_math_mat4 a, fx_math_mat4 b) {
    return fx_math_mat4_from_cols(fx_math_mat4_mul_vec4(a, b.cols[0]), fx_math_mat4_mul_vec4(a, b.cols[1]),
        fx_math_mat4_mul_vec4(a, b.cols[2]), fx_math_mat4_mul_vec4(a, b.cols[3]));
}
/* A point: w of one, so the translation applies. */
FX_MATH_API fx_math_vec3 fx_math_mat4_mul_point(fx_math_mat4 m, fx_math_vec3 v) { return fx_math_vec4_xyz(fx_math_mat4_mul_vec4(m, fx_math_vec4_from_vec3(v, 1))); }
/* A direction: w of zero, so the translation does not. */
FX_MATH_API fx_math_vec3 fx_math_mat4_mul_dir(fx_math_mat4 m, fx_math_vec3 v) { return fx_math_vec4_xyz(fx_math_mat4_mul_vec4(m, fx_math_vec4_from_vec3(v, 0))); }
/* The point through m and the perspective divide; false where w is zero. */
FX_MATH_API bool fx_math_mat4_project(fx_math_mat4 m, fx_math_vec3 v, fx_math_vec3 *out) {
    return fx_math_vec4_perspective_divide(fx_math_mat4_mul_vec4(m, fx_math_vec4_from_vec3(v, 1)), out);
}
FX_MATH_API fx_math_mat4 fx_math_mat4_scale_by(fx_math_mat4 m, float s) {
    return fx_math_mat4_from_cols(fx_math_vec4_scale(m.cols[0], s), fx_math_vec4_scale(m.cols[1], s), fx_math_vec4_scale(m.cols[2], s), fx_math_vec4_scale(m.cols[3], s));
}
FX_MATH_API fx_math_mat4 fx_math_mat4_add(fx_math_mat4 a, fx_math_mat4 b) {
    return fx_math_mat4_from_cols(fx_math_vec4_add(a.cols[0], b.cols[0]), fx_math_vec4_add(a.cols[1], b.cols[1]),
        fx_math_vec4_add(a.cols[2], b.cols[2]), fx_math_vec4_add(a.cols[3], b.cols[3]));
}
FX_MATH_API fx_math_mat4 fx_math_mat4_transpose(fx_math_mat4 m) { return fx_math_mat4_from_rows(m.cols[0], m.cols[1], m.cols[2], m.cols[3]); }
FX_MATH_API fx_math_mat3 fx_math_mat4_to_mat3(fx_math_mat4 m) {
    return fx_math_mat3_from_cols(fx_math_vec4_xyz(m.cols[0]), fx_math_vec4_xyz(m.cols[1]), fx_math_vec4_xyz(m.cols[2]));
}
FX_MATH_API fx_math_vec3 fx_math_mat4_translation(fx_math_mat4 m) { return fx_math_vec4_xyz(m.cols[3]); }
/* The length of each basis column: the scale, for a matrix without shear. */
FX_MATH_API fx_math_vec3 fx_math_mat4_scale_of(fx_math_mat4 m) {
    return fx_math_vec3_make(fx_math_vec3_len(fx_math_vec4_xyz(m.cols[0])), fx_math_vec3_len(fx_math_vec4_xyz(m.cols[1])), fx_math_vec3_len(fx_math_vec4_xyz(m.cols[2])));
}
FX_MATH_API bool fx_math_mat4_normal_matrix(fx_math_mat4 m, fx_math_mat3 *out) { return fx_math_mat3_normal_matrix(fx_math_mat4_to_mat3(m), out); }
/* The determinant of m without one row and one column. */
FX_MATH_API float fx_math_mat4_minor_det(fx_math_mat4 m, size_t skip_row, size_t skip_col) {
    float sub[3][3];
    size_t r = 0;
    for (size_t row = 0; row < 4; row++) {
        if (row == skip_row) continue;
        size_t c = 0;
        for (size_t col = 0; col < 4; col++) {
            if (col == skip_col) continue;
            sub[r][c] = fx_math_mat4_at(m, row, col);
            c++;
        }
        r++;
    }
    return sub[0][0] * (sub[1][1] * sub[2][2] - sub[1][2] * sub[2][1]) -
        sub[0][1] * (sub[1][0] * sub[2][2] - sub[1][2] * sub[2][0]) +
        sub[0][2] * (sub[1][0] * sub[2][1] - sub[1][1] * sub[2][0]);
}
/* The determinant of a 3x3 given by rows: fx_math_mat4_minor_det's sum, term for
 * term. Not FX_MATH_API, so no part of the library's symbols. */
static inline float fx_math__det3(float a00, float a01, float a02, float a10, float a11, float a12, float a20, float a21, float a22) {
    return a00 * (a11 * a22 - a12 * a21) - a01 * (a10 * a22 - a12 * a20) + a02 * (a10 * a21 - a11 * a20);
}
FX_MATH_API float fx_math_mat4_det(fx_math_mat4 m) {
    float result = 0;
    float sign = 1;
    for (size_t col = 0; col < 4; col++) {
        result += sign * fx_math_mat4_at(m, 0, col) * fx_math_mat4_minor_det(m, 0, col);
        sign = -sign;
    }
    return result;
}
/* The general inverse; false for a singular matrix. Each of the sixteen
 * minors once, by constant indices: the determinant's four are the
 * adjugate's first column. */
FX_MATH_API bool fx_math_mat4_inverse(fx_math_mat4 m, fx_math_mat4 *out) {
    /* The elements by row and column, as fx_math_mat4_at reads them. */
    const float e00 = m.cols[0].x, e01 = m.cols[1].x, e02 = m.cols[2].x, e03 = m.cols[3].x;
    const float e10 = m.cols[0].y, e11 = m.cols[1].y, e12 = m.cols[2].y, e13 = m.cols[3].y;
    const float e20 = m.cols[0].z, e21 = m.cols[1].z, e22 = m.cols[2].z, e23 = m.cols[3].z;
    const float e30 = m.cols[0].w, e31 = m.cols[1].w, e32 = m.cols[2].w, e33 = m.cols[3].w;
    /* minor[r][c]: the determinant without row r and column c. */
    const float minor[4][4] = {
        {
            fx_math__det3(e11, e12, e13, e21, e22, e23, e31, e32, e33),
            fx_math__det3(e10, e12, e13, e20, e22, e23, e30, e32, e33),
            fx_math__det3(e10, e11, e13, e20, e21, e23, e30, e31, e33),
            fx_math__det3(e10, e11, e12, e20, e21, e22, e30, e31, e32),
        },
        {
            fx_math__det3(e01, e02, e03, e21, e22, e23, e31, e32, e33),
            fx_math__det3(e00, e02, e03, e20, e22, e23, e30, e32, e33),
            fx_math__det3(e00, e01, e03, e20, e21, e23, e30, e31, e33),
            fx_math__det3(e00, e01, e02, e20, e21, e22, e30, e31, e32),
        },
        {
            fx_math__det3(e01, e02, e03, e11, e12, e13, e31, e32, e33),
            fx_math__det3(e00, e02, e03, e10, e12, e13, e30, e32, e33),
            fx_math__det3(e00, e01, e03, e10, e11, e13, e30, e31, e33),
            fx_math__det3(e00, e01, e02, e10, e11, e12, e30, e31, e32),
        },
        {
            fx_math__det3(e01, e02, e03, e11, e12, e13, e21, e22, e23),
            fx_math__det3(e00, e02, e03, e10, e12, e13, e20, e22, e23),
            fx_math__det3(e00, e01, e03, e10, e11, e13, e20, e21, e23),
            fx_math__det3(e00, e01, e02, e10, e11, e12, e20, e21, e22),
        },
    };
    /* fx_math_mat4_det's sum, from minors already in hand. */
    float d = 0;
    float sign = 1;
    d += sign * e00 * minor[0][0];
    sign = -sign;
    d += sign * e01 * minor[0][1];
    sign = -sign;
    d += sign * e02 * minor[0][2];
    sign = -sign;
    d += sign * e03 * minor[0][3];
    if (d == 0) return false;
    float inv_det = 1.0f / d;
    fx_math_mat4 r;
    for (size_t row = 0; row < 4; row++) {
        for (size_t col = 0; col < 4; col++) {
            float cofactor_sign = ((row + col) % 2 == 0) ? 1.0f : -1.0f;
            float value = cofactor_sign * minor[col][row] * inv_det;
            switch (row) {
            case 0: r.cols[col].x = value; break;
            case 1: r.cols[col].y = value; break;
            case 2: r.cols[col].z = value; break;
            default: r.cols[col].w = value; break;
            }
        }
    }
    *out = r;
    return true;
}
/* For a matrix whose last row is 0 0 0 1. */
FX_MATH_API bool fx_math_mat4_inverse_affine(fx_math_mat4 m, fx_math_mat4 *out) {
    fx_math_mat3 inv3;
    if (!fx_math_mat3_inverse(fx_math_mat4_to_mat3(m), &inv3)) return false;
    fx_math_vec3 t = fx_math_vec3_neg(fx_math_mat3_mul_vec3(inv3, fx_math_mat4_translation(m)));
    *out = fx_math_mat4_from_cols(fx_math_vec4_from_vec3(inv3.cols[0], 0), fx_math_vec4_from_vec3(inv3.cols[1], 0),
        fx_math_vec4_from_vec3(inv3.cols[2], 0), fx_math_vec4_from_vec3(t, 1));
    return true;
}
/* For rotation and translation only: the transpose does the rotation. */
FX_MATH_API fx_math_mat4 fx_math_mat4_inverse_rigid(fx_math_mat4 m) {
    fx_math_mat3 r = fx_math_mat3_transpose(fx_math_mat4_to_mat3(m));
    fx_math_vec3 t = fx_math_vec3_neg(fx_math_mat3_mul_vec3(r, fx_math_mat4_translation(m)));
    return fx_math_mat4_from_cols(fx_math_vec4_from_vec3(r.cols[0], 0), fx_math_vec4_from_vec3(r.cols[1], 0),
        fx_math_vec4_from_vec3(r.cols[2], 0), fx_math_vec4_from_vec3(t, 1));
}
FX_MATH_API bool fx_math_mat4_eql(fx_math_mat4 a, fx_math_mat4 b) {
    for (size_t i = 0; i < 4; i++) if (!fx_math_vec4_eql(a.cols[i], b.cols[i])) return false;
    return true;
}
FX_MATH_API bool fx_math_mat4_approx_eql(fx_math_mat4 a, fx_math_mat4 b) {
    for (size_t i = 0; i < 4; i++) if (!fx_math_vec4_approx_eql(a.cols[i], b.cols[i])) return false;
    return true;
}
FX_MATH_API bool fx_math_mat4_is_finite(fx_math_mat4 m) {
    for (size_t i = 0; i < 4; i++) if (!fx_math_vec4_is_finite(m.cols[i])) return false;
    return true;
}

/* ------------------------------------------------------------------------
 * Quat
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_quat fx_math_quat_mul(fx_math_quat a, fx_math_quat b) {
    return fx_math_quat_make(
        a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
        a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
        a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
        a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z);
}
/* Yaw about y, then pitch about x, then roll about z. */
FX_MATH_API fx_math_quat fx_math_quat_from_euler(float pitch, float yaw, float roll) {
    fx_math_quat y = fx_math_quat_from_axis_angle(fx_math_vec3_make(0, 1, 0), yaw);
    fx_math_quat p = fx_math_quat_from_axis_angle(fx_math_vec3_make(1, 0, 0), pitch);
    fx_math_quat r = fx_math_quat_from_axis_angle(fx_math_vec3_make(0, 0, 1), roll);
    return fx_math_quat_mul(fx_math_quat_mul(y, p), r);
}
FX_MATH_API fx_math_mat3 fx_math_quat_to_mat3(fx_math_quat q) { return fx_math_mat3_from_quat(q); }
FX_MATH_API fx_math_mat4 fx_math_quat_to_mat4(fx_math_quat q) { return fx_math_mat4_from_quat(q); }
FX_MATH_API fx_math_euler fx_math_quat_to_euler(fx_math_quat q) {
    fx_math_mat3 m = fx_math_quat_to_mat3(q);
    float m12 = fx_math_mat3_at(m, 1, 2);
    float sin_pitch = fx_math_clampf(-m12, -1.0f, 1.0f);
    float pitch = asinf(sin_pitch);
    fx_math_euler e;
    e.pitch = pitch;
    if (fx_math_absf(sin_pitch) > 0.99999f) {
        e.yaw = atan2f(-fx_math_mat3_at(m, 2, 0), fx_math_mat3_at(m, 0, 0));
        e.roll = 0;
        return e;
    }
    e.yaw = atan2f(fx_math_mat3_at(m, 0, 2), fx_math_mat3_at(m, 2, 2));
    e.roll = atan2f(fx_math_mat3_at(m, 1, 0), fx_math_mat3_at(m, 1, 1));
    return e;
}
/* The shortest rotation from one direction to the other. */
FX_MATH_API fx_math_quat fx_math_quat_from_to(fx_math_vec3 from, fx_math_vec3 to) {
    fx_math_vec3 f, t;
    if (!fx_math_vec3_try_norm(from, &f)) return fx_math_quat_identity();
    if (!fx_math_vec3_try_norm(to, &t)) return fx_math_quat_identity();
    float d = fx_math_vec3_dot(f, t);
    if (d >= 1.0f - 1e-6f) return fx_math_quat_identity();
    if (d <= -1.0f + 1e-6f) return fx_math_quat_from_axis_angle(fx_math_vec3_any_perp(f), FX_MATH_PI);
    fx_math_vec3 c = fx_math_vec3_cross(f, t);
    return fx_math_quat_norm(fx_math_quat_make(c.x, c.y, c.z, 1 + d));
}
/* The rotation of a pure rotation matrix. */
FX_MATH_API fx_math_quat fx_math_quat_from_mat3(fx_math_mat3 m) {
    float m00 = fx_math_mat3_at(m, 0, 0), m11 = fx_math_mat3_at(m, 1, 1), m22 = fx_math_mat3_at(m, 2, 2);
    float trace = m00 + m11 + m22;
    if (trace > 0) {
        float s = fx_math_sqrtf(trace + 1.0f) * 2.0f;
        return fx_math_quat_make((fx_math_mat3_at(m, 2, 1) - fx_math_mat3_at(m, 1, 2)) / s, (fx_math_mat3_at(m, 0, 2) - fx_math_mat3_at(m, 2, 0)) / s,
            (fx_math_mat3_at(m, 1, 0) - fx_math_mat3_at(m, 0, 1)) / s, 0.25f * s);
    }
    if (m00 > m11 && m00 > m22) {
        float s = fx_math_sqrtf(1.0f + m00 - m11 - m22) * 2.0f;
        return fx_math_quat_make(0.25f * s, (fx_math_mat3_at(m, 0, 1) + fx_math_mat3_at(m, 1, 0)) / s,
            (fx_math_mat3_at(m, 0, 2) + fx_math_mat3_at(m, 2, 0)) / s, (fx_math_mat3_at(m, 2, 1) - fx_math_mat3_at(m, 1, 2)) / s);
    }
    if (m11 > m22) {
        float s = fx_math_sqrtf(1.0f + m11 - m00 - m22) * 2.0f;
        return fx_math_quat_make((fx_math_mat3_at(m, 0, 1) + fx_math_mat3_at(m, 1, 0)) / s, 0.25f * s,
            (fx_math_mat3_at(m, 1, 2) + fx_math_mat3_at(m, 2, 1)) / s, (fx_math_mat3_at(m, 0, 2) - fx_math_mat3_at(m, 2, 0)) / s);
    }
    float s = fx_math_sqrtf(1.0f + m22 - m00 - m11) * 2.0f;
    return fx_math_quat_make((fx_math_mat3_at(m, 0, 2) + fx_math_mat3_at(m, 2, 0)) / s, (fx_math_mat3_at(m, 1, 2) + fx_math_mat3_at(m, 2, 1)) / s,
        0.25f * s, (fx_math_mat3_at(m, 1, 0) - fx_math_mat3_at(m, 0, 1)) / s);
}
FX_MATH_API fx_math_quat fx_math_quat_from_mat4(fx_math_mat4 m) { return fx_math_quat_from_mat3(fx_math_mat4_to_mat3(m)); }
FX_MATH_API fx_math_vec3 fx_math_quat_rotate(fx_math_quat q, fx_math_vec3 v) {
    fx_math_vec3 u = fx_math_vec3_make(q.x, q.y, q.z);
    fx_math_vec3 t = fx_math_vec3_scale(fx_math_vec3_cross(u, v), 2.0f);
    return fx_math_vec3_add(fx_math_vec3_add(v, fx_math_vec3_scale(t, q.w)), fx_math_vec3_cross(u, t));
}
FX_MATH_API fx_math_quat fx_math_quat_conj(fx_math_quat q) { return fx_math_quat_make(-q.x, -q.y, -q.z, q.w); }
FX_MATH_API fx_math_vec3 fx_math_quat_unrotate(fx_math_quat q, fx_math_vec3 v) { return fx_math_quat_rotate(fx_math_quat_conj(q), v); }
FX_MATH_API fx_math_quat fx_math_quat_inverse(fx_math_quat q) {
    float d = fx_math_quat_len_sq(q);
    if (d == 0) return fx_math_quat_identity();
    float inv = 1.0f / d;
    return fx_math_quat_make(-q.x * inv, -q.y * inv, -q.z * inv, q.w * inv);
}
/* The rotation that takes from to to. */
FX_MATH_API fx_math_quat fx_math_quat_delta(fx_math_quat from, fx_math_quat to) { return fx_math_quat_mul(to, fx_math_quat_inverse(from)); }
FX_MATH_API fx_math_quat fx_math_quat_scale(fx_math_quat q, float s) { return fx_math_quat_make(q.x * s, q.y * s, q.z * s, q.w * s); }
FX_MATH_API fx_math_quat fx_math_quat_add(fx_math_quat a, fx_math_quat b) { return fx_math_quat_make(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w); }
FX_MATH_API fx_math_quat fx_math_quat_neg(fx_math_quat q) { return fx_math_quat_make(-q.x, -q.y, -q.z, -q.w); }
FX_MATH_API fx_math_quat fx_math_quat_nlerp_raw(fx_math_quat a, fx_math_quat b, float t) {
    return fx_math_quat_norm(fx_math_quat_make(fx_math_lerpf(a.x, b.x, t), fx_math_lerpf(a.y, b.y, t), fx_math_lerpf(a.z, b.z, t), fx_math_lerpf(a.w, b.w, t)));
}
/* Along the shortest arc at an even speed. */
FX_MATH_API fx_math_quat fx_math_quat_slerp(fx_math_quat a, fx_math_quat b, float t) {
    fx_math_quat end = b;
    float cosine = fx_math_quat_dot(a, b);
    if (cosine < 0) {
        end = fx_math_quat_neg(b);
        cosine = -cosine;
    }
    if (cosine > 0.9995f) return fx_math_quat_nlerp_raw(a, end, t);
    float theta = acosf(fx_math_clampf(cosine, -1.0f, 1.0f));
    float sin_theta = __builtin_sinf(theta);
    float wa = __builtin_sinf((1 - t) * theta) / sin_theta;
    float wb = __builtin_sinf(t * theta) / sin_theta;
    return fx_math_quat_norm(fx_math_quat_add(fx_math_quat_scale(a, wa), fx_math_quat_scale(end, wb)));
}
/* Along the shortest arc, cheaper, a little uneven in speed. */
FX_MATH_API fx_math_quat fx_math_quat_nlerp(fx_math_quat a, fx_math_quat b, float t) {
    fx_math_quat end = fx_math_quat_dot(a, b) < 0 ? fx_math_quat_neg(b) : b;
    return fx_math_quat_nlerp_raw(a, end, t);
}
/* Between 0 and pi. */
FX_MATH_API float fx_math_quat_angle(fx_math_quat q) {
    fx_math_vec3 v = fx_math_vec3_make(q.x, q.y, q.z);
    return 2.0f * atan2f(fx_math_vec3_len(v), fx_math_absf(q.w));
}
/* Unit x when there is no rotation to have an axis. */
FX_MATH_API fx_math_vec3 fx_math_quat_axis(fx_math_quat q) {
    fx_math_vec3 unit;
    if (!fx_math_vec3_try_norm(fx_math_vec3_make(q.x, q.y, q.z), &unit)) return fx_math_vec3_make(1, 0, 0);
    return q.w < 0 ? fx_math_vec3_neg(unit) : unit;
}
FX_MATH_API float fx_math_quat_angle_between(fx_math_quat a, fx_math_quat b) { return fx_math_quat_angle(fx_math_quat_delta(a, b)); }
FX_MATH_API bool fx_math_quat_eql(fx_math_quat a, fx_math_quat b) { return a.x == b.x && a.y == b.y && a.z == b.z && a.w == b.w; }
FX_MATH_API bool fx_math_quat_approx_eql(fx_math_quat a, fx_math_quat b) {
    return fx_math_approx(a.x, b.x) && fx_math_approx(a.y, b.y) && fx_math_approx(a.z, b.z) && fx_math_approx(a.w, b.w);
}
/* q and -q are the same rotation. */
FX_MATH_API bool fx_math_quat_same_rotation(fx_math_quat a, fx_math_quat b) {
    return fx_math_approx_eql(fx_math_absf(fx_math_quat_dot(a, b)), 1.0f, 1e-4f);
}
FX_MATH_API bool fx_math_quat_is_finite(fx_math_quat q) {
    return fx_math_is_finite(q.x) && fx_math_is_finite(q.y) && fx_math_is_finite(q.z) && fx_math_is_finite(q.w);
}

/* ------------------------------------------------------------------------
 * Transform
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_transform fx_math_transform_identity(void) {
    fx_math_transform t = { { 0, 0, 0 }, { 0, 0, 0, 1 }, { 1, 1, 1 } };
    return t;
}
FX_MATH_API fx_math_transform fx_math_transform_make(fx_math_vec3 translation, fx_math_quat rotation, fx_math_vec3 scale) {
    fx_math_transform t = { translation, rotation, scale };
    return t;
}
/* The translation, rotation and scale of a matrix without shear; a mirrored
 * one comes back with a negative x scale. */
FX_MATH_API fx_math_transform fx_math_transform_from_mat4(fx_math_mat4 m) {
    fx_math_mat3 basis = fx_math_mat4_to_mat3(m);
    fx_math_vec3 s = fx_math_vec3_make(fx_math_vec3_len(basis.cols[0]), fx_math_vec3_len(basis.cols[1]), fx_math_vec3_len(basis.cols[2]));
    if (fx_math_mat3_det(basis) < 0) {
        s.x = -s.x;
        basis.cols[0] = fx_math_vec3_neg(basis.cols[0]);
    }
    const fx_math_vec3 axes[3] = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } };
    const float lengths[3] = { fx_math_absf(s.x), fx_math_absf(s.y), fx_math_absf(s.z) };
    for (size_t i = 0; i < 3; i++) {
        basis.cols[i] = lengths[i] == 0 ? axes[i] : fx_math_vec3_scale(basis.cols[i], 1.0f / lengths[i]);
    }
    return fx_math_transform_make(fx_math_mat4_translation(m), fx_math_quat_norm(fx_math_quat_from_mat3(basis)), s);
}
FX_MATH_API fx_math_mat4 fx_math_transform_to_mat4(fx_math_transform t) { return fx_math_mat4_from_trs(t.translation, t.rotation, t.scale); }
FX_MATH_API fx_math_mat3 fx_math_transform_to_mat3(fx_math_transform t) {
    fx_math_mat3 r = fx_math_mat3_from_quat(t.rotation);
    return fx_math_mat3_from_cols(fx_math_vec3_scale(r.cols[0], t.scale.x), fx_math_vec3_scale(r.cols[1], t.scale.y), fx_math_vec3_scale(r.cols[2], t.scale.z));
}
FX_MATH_API fx_math_vec3 fx_math_transform_apply(fx_math_transform t, fx_math_vec3 p) {
    return fx_math_vec3_add(fx_math_quat_rotate(t.rotation, fx_math_vec3_mul(p, t.scale)), t.translation);
}
FX_MATH_API fx_math_vec3 fx_math_transform_apply_dir(fx_math_transform t, fx_math_vec3 d) { return fx_math_quat_rotate(t.rotation, fx_math_vec3_mul(d, t.scale)); }
/* A zero scale gives zero on its axis rather than infinity. */
FX_MATH_API fx_math_vec3 fx_math_transform_apply_inverse(fx_math_transform t, fx_math_vec3 p) {
    fx_math_vec3 local = fx_math_quat_unrotate(t.rotation, fx_math_vec3_sub(p, t.translation));
    return fx_math_vec3_make(t.scale.x == 0 ? 0.0f : local.x / t.scale.x, t.scale.y == 0 ? 0.0f : local.y / t.scale.y,
        t.scale.z == 0 ? 0.0f : local.z / t.scale.z);
}
/* b inside a: a child's local transform under its parent's. */
FX_MATH_API fx_math_transform fx_math_transform_mul(fx_math_transform a, fx_math_transform b) {
    return fx_math_transform_make(fx_math_transform_apply(a, b.translation), fx_math_quat_mul(a.rotation, b.rotation), fx_math_vec3_mul(a.scale, b.scale));
}
FX_MATH_API fx_math_transform fx_math_transform_inverse(fx_math_transform t) {
    fx_math_quat inv_rotation = fx_math_quat_conj(t.rotation);
    fx_math_vec3 inv_scale = fx_math_vec3_make(t.scale.x == 0 ? 0.0f : 1.0f / t.scale.x, t.scale.y == 0 ? 0.0f : 1.0f / t.scale.y,
        t.scale.z == 0 ? 0.0f : 1.0f / t.scale.z);
    return fx_math_transform_make(fx_math_vec3_mul(fx_math_quat_rotate(inv_rotation, fx_math_vec3_neg(t.translation)), inv_scale), inv_rotation, inv_scale);
}
FX_MATH_API fx_math_transform fx_math_transform_relative_to(fx_math_transform t, fx_math_transform parent) {
    return fx_math_transform_mul(fx_math_transform_inverse(parent), t);
}
FX_MATH_API fx_math_transform fx_math_transform_moved_locally(fx_math_transform t, fx_math_vec3 delta) {
    t.translation = fx_math_vec3_add(t.translation, fx_math_quat_rotate(t.rotation, fx_math_vec3_mul(delta, t.scale)));
    return t;
}
/* Turned to look at target, -z forward; unchanged when target is where it stands. */
FX_MATH_API fx_math_transform fx_math_transform_facing(fx_math_transform t, fx_math_vec3 target, fx_math_vec3 up_hint) {
    fx_math_vec3 dir;
    if (!fx_math_vec3_try_norm(fx_math_vec3_sub(target, t.translation), &dir)) return t;
    fx_math_vec3 f = fx_math_vec3_neg(dir);
    fx_math_vec3 s;
    if (!fx_math_vec3_try_norm(fx_math_vec3_cross(up_hint, f), &s)) s = fx_math_vec3_any_perp(f);
    fx_math_vec3 u = fx_math_vec3_cross(f, s);
    t.rotation = fx_math_quat_norm(fx_math_quat_from_mat3(fx_math_mat3_from_cols(s, u, f)));
    return t;
}
FX_MATH_API fx_math_transform fx_math_transform_lerp(fx_math_transform a, fx_math_transform b, float t) {
    return fx_math_transform_make(fx_math_vec3_lerp(a.translation, b.translation, t), fx_math_quat_slerp(a.rotation, b.rotation, t),
        fx_math_vec3_lerp(a.scale, b.scale, t));
}
FX_MATH_API fx_math_transform fx_math_transform_lerp_fast(fx_math_transform a, fx_math_transform b, float t) {
    return fx_math_transform_make(fx_math_vec3_lerp(a.translation, b.translation, t), fx_math_quat_nlerp(a.rotation, b.rotation, t),
        fx_math_vec3_lerp(a.scale, b.scale, t));
}
FX_MATH_API bool fx_math_transform_eql(fx_math_transform a, fx_math_transform b) {
    return fx_math_vec3_eql(a.translation, b.translation) && fx_math_quat_eql(a.rotation, b.rotation) && fx_math_vec3_eql(a.scale, b.scale);
}
FX_MATH_API bool fx_math_transform_approx_eql(fx_math_transform a, fx_math_transform b) {
    return fx_math_vec3_approx_eql(a.translation, b.translation) && fx_math_quat_same_rotation(a.rotation, b.rotation) &&
        fx_math_vec3_approx_eql(a.scale, b.scale);
}
FX_MATH_API bool fx_math_transform_is_finite(fx_math_transform t) {
    return fx_math_vec3_is_finite(t.translation) && fx_math_quat_is_finite(t.rotation) && fx_math_vec3_is_finite(t.scale);
}
FX_MATH_API bool fx_math_transform_has_uniform_scale(fx_math_transform t) {
    return fx_math_approx(t.scale.x, t.scale.y) && fx_math_approx(t.scale.y, t.scale.z);
}

/* ------------------------------------------------------------------------
 * Projections
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_clip fx_math_clip_gl(void) { fx_math_clip c = { FX_MATH_DEPTH_NEG_ONE_TO_ONE, false, false }; return c; }
FX_MATH_API fx_math_clip fx_math_clip_vulkan(void) { fx_math_clip c = { FX_MATH_DEPTH_ZERO_TO_ONE, true, false }; return c; }
FX_MATH_API fx_math_clip fx_math_clip_d3d(void) { fx_math_clip c = { FX_MATH_DEPTH_ZERO_TO_ONE, false, false }; return c; }
/* The clip-space depths of the near and the far plane. */
FX_MATH_API void fx_math_clip_depth_range(fx_math_clip clip, float *near_depth, float *far_depth) {
    float lo = clip.depth == FX_MATH_DEPTH_NEG_ONE_TO_ONE ? -1.0f : 0.0f;
    if (clip.reverse_z) {
        *near_depth = 1;
        *far_depth = lo;
    } else {
        *near_depth = lo;
        *far_depth = 1;
    }
}
FX_MATH_API fx_math_mat4 fx_math_proj_flip_y(fx_math_mat4 m, fx_math_clip clip) {
    if (!clip.flip_y) return m;
    for (size_t i = 0; i < 4; i++) m.cols[i].y = -m.cols[i].y;
    return m;
}
FX_MATH_API fx_math_mat4 fx_math_perspective(fx_math_perspective_desc o) {
    float z_near = o.clip.reverse_z ? o.z_far : o.z_near;
    float z_far = o.clip.reverse_z ? o.z_near : o.z_far;
    float f = 1.0f / tanf(o.fov_y * 0.5f);
    float x = f / o.aspect;
    fx_math_vec4 depth_row, w_row;
    if (o.handedness == FX_MATH_RIGHT_HANDED) {
        if (o.clip.depth == FX_MATH_DEPTH_NEG_ONE_TO_ONE)
            depth_row = fx_math_vec4_make(0, 0, (z_far + z_near) / (z_near - z_far), 2 * z_far * z_near / (z_near - z_far));
        else
            depth_row = fx_math_vec4_make(0, 0, z_far / (z_near - z_far), z_far * z_near / (z_near - z_far));
        w_row = fx_math_vec4_make(0, 0, -1, 0);
    } else {
        if (o.clip.depth == FX_MATH_DEPTH_NEG_ONE_TO_ONE)
            depth_row = fx_math_vec4_make(0, 0, (z_far + z_near) / (z_far - z_near), -2 * z_far * z_near / (z_far - z_near));
        else
            depth_row = fx_math_vec4_make(0, 0, z_far / (z_far - z_near), -z_far * z_near / (z_far - z_near));
        w_row = fx_math_vec4_make(0, 0, 1, 0);
    }
    return fx_math_proj_flip_y(fx_math_mat4_from_rows(fx_math_vec4_make(x, 0, 0, 0), fx_math_vec4_make(0, f, 0, 0), depth_row, w_row), o.clip);
}
FX_MATH_API fx_math_mat4 fx_math_infinite_perspective(fx_math_infinite_perspective_desc o) {
    float f = 1.0f / tanf(o.fov_y * 0.5f);
    float x = f / o.aspect;
    float n = o.z_near;
    float sign = o.handedness == FX_MATH_RIGHT_HANDED ? -1.0f : 1.0f;
    fx_math_vec4 depth_row;
    if (o.clip.reverse_z)
        depth_row = o.clip.depth == FX_MATH_DEPTH_ZERO_TO_ONE ? fx_math_vec4_make(0, 0, 0, n) : fx_math_vec4_make(0, 0, -sign, 2 * n);
    else
        depth_row = o.clip.depth == FX_MATH_DEPTH_ZERO_TO_ONE ? fx_math_vec4_make(0, 0, sign, -n) : fx_math_vec4_make(0, 0, sign, -2 * n);
    return fx_math_proj_flip_y(fx_math_mat4_from_rows(fx_math_vec4_make(x, 0, 0, 0), fx_math_vec4_make(0, f, 0, 0), depth_row,
        fx_math_vec4_make(0, 0, sign, 0)), o.clip);
}
/* An off-centre perspective, from the near plane's edges. */
FX_MATH_API fx_math_mat4 fx_math_frustum_matrix(fx_math_box_projection o) {
    float z_near = o.clip.reverse_z ? o.z_far : o.z_near;
    float z_far = o.clip.reverse_z ? o.z_near : o.z_far;
    float rl = o.right - o.left;
    float tb = o.top - o.bottom;
    float fnr = z_far - z_near;
    float x = 2 * o.z_near / rl;
    float y = 2 * o.z_near / tb;
    float a = (o.right + o.left) / rl;
    float b = (o.top + o.bottom) / tb;
    fx_math_mat4 m;
    if (o.handedness == FX_MATH_RIGHT_HANDED) {
        m = fx_math_mat4_from_rows(fx_math_vec4_make(x, 0, a, 0), fx_math_vec4_make(0, y, b, 0),
            o.clip.depth == FX_MATH_DEPTH_NEG_ONE_TO_ONE ? fx_math_vec4_make(0, 0, -(z_far + z_near) / fnr, -2 * z_far * z_near / fnr)
                                                    : fx_math_vec4_make(0, 0, -z_far / fnr, -z_far * z_near / fnr),
            fx_math_vec4_make(0, 0, -1, 0));
    } else {
        m = fx_math_mat4_from_rows(fx_math_vec4_make(x, 0, -a, 0), fx_math_vec4_make(0, y, -b, 0),
            o.clip.depth == FX_MATH_DEPTH_NEG_ONE_TO_ONE ? fx_math_vec4_make(0, 0, (z_far + z_near) / fnr, -2 * z_far * z_near / fnr)
                                                    : fx_math_vec4_make(0, 0, z_far / fnr, -z_far * z_near / fnr),
            fx_math_vec4_make(0, 0, 1, 0));
    }
    return fx_math_proj_flip_y(m, o.clip);
}
FX_MATH_API fx_math_mat4 fx_math_orthographic(fx_math_box_projection o) {
    float z_near = o.clip.reverse_z ? o.z_far : o.z_near;
    float z_far = o.clip.reverse_z ? o.z_near : o.z_far;
    float rl = o.right - o.left;
    float tb = o.top - o.bottom;
    float fnr = z_far - z_near;
    float tx = -(o.right + o.left) / rl;
    float ty = -(o.top + o.bottom) / tb;
    fx_math_vec4 depth_row;
    if (o.handedness == FX_MATH_RIGHT_HANDED)
        depth_row = o.clip.depth == FX_MATH_DEPTH_NEG_ONE_TO_ONE ? fx_math_vec4_make(0, 0, -2 / fnr, -(z_far + z_near) / fnr)
                                                            : fx_math_vec4_make(0, 0, -1 / fnr, -z_near / fnr);
    else
        depth_row = o.clip.depth == FX_MATH_DEPTH_NEG_ONE_TO_ONE ? fx_math_vec4_make(0, 0, 2 / fnr, -(z_far + z_near) / fnr)
                                                            : fx_math_vec4_make(0, 0, 1 / fnr, -z_near / fnr);
    return fx_math_proj_flip_y(fx_math_mat4_from_rows(fx_math_vec4_make(2 / rl, 0, 0, tx), fx_math_vec4_make(0, 2 / tb, 0, ty), depth_row,
        fx_math_vec4_make(0, 0, 0, 1)), o.clip);
}
/* Pixels, origin top left, y down. */
FX_MATH_API fx_math_mat4 fx_math_screen(float width, float height, fx_math_clip clip) {
    fx_math_box_projection o = { 0, width, height, 0, -1, 1, clip, FX_MATH_RIGHT_HANDED };
    return fx_math_orthographic(o);
}
FX_MATH_API fx_math_mat4 fx_math_look_towards(fx_math_vec3 eye, fx_math_vec3 direction, fx_math_vec3 up, fx_math_handedness handedness) {
    fx_math_vec3 f = fx_math_vec3_norm(direction);
    fx_math_vec3 s, u, fwd;
    if (handedness == FX_MATH_RIGHT_HANDED) {
        s = fx_math_vec3_norm(fx_math_vec3_cross(f, up));
        u = fx_math_vec3_cross(s, f);
        fwd = fx_math_vec3_neg(f);
    } else {
        s = fx_math_vec3_norm(fx_math_vec3_cross(up, f));
        u = fx_math_vec3_cross(f, s);
        fwd = f;
    }
    return fx_math_mat4_from_rows(fx_math_vec4_from_vec3(s, -fx_math_vec3_dot(s, eye)), fx_math_vec4_from_vec3(u, -fx_math_vec3_dot(u, eye)),
        fx_math_vec4_from_vec3(fwd, -fx_math_vec3_dot(fwd, eye)), fx_math_vec4_make(0, 0, 0, 1));
}
FX_MATH_API fx_math_mat4 fx_math_look_at(fx_math_vec3 eye, fx_math_vec3 target, fx_math_vec3 up, fx_math_handedness handedness) {
    return fx_math_look_towards(eye, fx_math_vec3_sub(target, eye), up, handedness);
}
FX_MATH_API bool fx_math_unproject(fx_math_mat4 inverse_view_proj, fx_math_vec3 ndc, fx_math_vec3 *out) {
    return fx_math_mat4_project(inverse_view_proj, ndc, out);
}
FX_MATH_API fx_math_vec2 fx_math_pixel_to_ndc(fx_math_vec2 pixel, float width, float height, fx_math_clip clip) {
    float x = (pixel.x / width) * 2 - 1;
    float y = 1 - (pixel.y / height) * 2;
    return fx_math_vec2_make(x, clip.flip_y ? -y : y);
}

/* ------------------------------------------------------------------------
 * Aabb
 * --------------------------------------------------------------------- */

/* Min at +infinity and max at -infinity: what any point expands. */
FX_MATH_API fx_math_aabb fx_math_aabb_empty(void) {
    fx_math_aabb b = { fx_math_vec3_splat(fx_math_inf()), fx_math_vec3_splat(-fx_math_inf()) };
    return b;
}
FX_MATH_API fx_math_aabb fx_math_aabb_infinite(void) {
    fx_math_aabb b = { fx_math_vec3_splat(-fx_math_inf()), fx_math_vec3_splat(fx_math_inf()) };
    return b;
}
FX_MATH_API fx_math_aabb fx_math_aabb_make(fx_math_vec3 min, fx_math_vec3 max) { fx_math_aabb b = { min, max }; return b; }
FX_MATH_API fx_math_aabb fx_math_aabb_from_center_extents(fx_math_vec3 center, fx_math_vec3 half_size) {
    return fx_math_aabb_make(fx_math_vec3_sub(center, half_size), fx_math_vec3_add(center, half_size));
}
FX_MATH_API fx_math_aabb fx_math_aabb_expand(fx_math_aabb b, fx_math_vec3 p) { return fx_math_aabb_make(fx_math_vec3_min(b.min, p), fx_math_vec3_max(b.max, p)); }
FX_MATH_API fx_math_aabb fx_math_aabb_from_points(const fx_math_vec3 *points, size_t count) {
    fx_math_aabb b = fx_math_aabb_empty();
    for (size_t i = 0; i < count; i++) b = fx_math_aabb_expand(b, points[i]);
    return b;
}
FX_MATH_API fx_math_vec3 fx_math_aabb_center(fx_math_aabb b) { return fx_math_vec3_scale(fx_math_vec3_add(b.min, b.max), 0.5f); }
FX_MATH_API fx_math_vec3 fx_math_aabb_extents(fx_math_aabb b) { return fx_math_vec3_scale(fx_math_vec3_sub(b.max, b.min), 0.5f); }
FX_MATH_API fx_math_vec3 fx_math_aabb_size(fx_math_aabb b) { return fx_math_vec3_sub(b.max, b.min); }
FX_MATH_API bool fx_math_aabb_is_empty(fx_math_aabb b) { return b.min.x > b.max.x || b.min.y > b.max.y || b.min.z > b.max.z; }
FX_MATH_API float fx_math_aabb_volume(fx_math_aabb b) {
    if (fx_math_aabb_is_empty(b)) return 0.0f;
    fx_math_vec3 s = fx_math_aabb_size(b);
    return s.x * s.y * s.z;
}
FX_MATH_API float fx_math_aabb_surface_area(fx_math_aabb b) {
    if (fx_math_aabb_is_empty(b)) return 0.0f;
    fx_math_vec3 s = fx_math_aabb_size(b);
    return 2 * (s.x * s.y + s.y * s.z + s.z * s.x);
}
/* Corner i has max in x when bit 0 is set, in y bit 1, in z bit 2. */
FX_MATH_API void fx_math_aabb_corners(fx_math_aabb b, fx_math_vec3 out[8]) {
    for (size_t i = 0; i < 8; i++) {
        out[i] = fx_math_vec3_make((i & 1) ? b.max.x : b.min.x, (i & 2) ? b.max.y : b.min.y, (i & 4) ? b.max.z : b.min.z);
    }
}
FX_MATH_API bool fx_math_aabb_contains(fx_math_aabb b, fx_math_vec3 p) {
    return p.x >= b.min.x && p.x <= b.max.x && p.y >= b.min.y && p.y <= b.max.y && p.z >= b.min.z && p.z <= b.max.z;
}
FX_MATH_API bool fx_math_aabb_contains_aabb(fx_math_aabb b, fx_math_aabb other) {
    if (fx_math_aabb_is_empty(other)) return true;
    return fx_math_aabb_contains(b, other.min) && fx_math_aabb_contains(b, other.max);
}
FX_MATH_API bool fx_math_aabb_intersects(fx_math_aabb a, fx_math_aabb b) {
    if (fx_math_aabb_is_empty(a) || fx_math_aabb_is_empty(b)) return false;
    return a.min.x <= b.max.x && a.max.x >= b.min.x && a.min.y <= b.max.y && a.max.y >= b.min.y &&
        a.min.z <= b.max.z && a.max.z >= b.min.z;
}
FX_MATH_API fx_math_aabb fx_math_aabb_grow(fx_math_aabb b, float amount) {
    fx_math_vec3 v = fx_math_vec3_splat(amount);
    return fx_math_aabb_make(fx_math_vec3_sub(b.min, v), fx_math_vec3_add(b.max, v));
}
FX_MATH_API fx_math_aabb fx_math_aabb_union(fx_math_aabb a, fx_math_aabb b) { return fx_math_aabb_make(fx_math_vec3_min(a.min, b.min), fx_math_vec3_max(a.max, b.max)); }
FX_MATH_API fx_math_aabb fx_math_aabb_intersection(fx_math_aabb a, fx_math_aabb b) {
    return fx_math_aabb_make(fx_math_vec3_max(a.min, b.min), fx_math_vec3_min(a.max, b.max));
}
FX_MATH_API fx_math_vec3 fx_math_aabb_closest_point(fx_math_aabb b, fx_math_vec3 p) { return fx_math_vec3_clamp(p, b.min, b.max); }
FX_MATH_API float fx_math_aabb_distance_sq(fx_math_aabb b, fx_math_vec3 p) { return fx_math_vec3_dist_sq(fx_math_aabb_closest_point(b, p), p); }
FX_MATH_API float fx_math_aabb_distance(fx_math_aabb b, fx_math_vec3 p) { return fx_math_sqrtf(fx_math_aabb_distance_sq(b, p)); }
/* The box around the box through m: exact for the corners, from the columns. */
FX_MATH_API fx_math_aabb fx_math_aabb_transformed(fx_math_aabb b, fx_math_mat4 m) {
    if (fx_math_aabb_is_empty(b)) return fx_math_aabb_empty();
    fx_math_vec3 lo = fx_math_mat4_translation(m);
    fx_math_vec3 hi = lo;
    for (size_t i = 0; i < 3; i++) {
        fx_math_vec3 column = fx_math_vec4_xyz(m.cols[i]);
        fx_math_vec3 a = fx_math_vec3_scale(column, fx_math_vec3_at(b.min, i));
        fx_math_vec3 c = fx_math_vec3_scale(column, fx_math_vec3_at(b.max, i));
        lo = fx_math_vec3_add(lo, fx_math_vec3_min(a, c));
        hi = fx_math_vec3_add(hi, fx_math_vec3_max(a, c));
    }
    return fx_math_aabb_make(lo, hi);
}
FX_MATH_API bool fx_math_aabb_eql(fx_math_aabb a, fx_math_aabb b) { return fx_math_vec3_eql(a.min, b.min) && fx_math_vec3_eql(a.max, b.max); }
FX_MATH_API bool fx_math_aabb_approx_eql(fx_math_aabb a, fx_math_aabb b) {
    return fx_math_vec3_approx_eql(a.min, b.min) && fx_math_vec3_approx_eql(a.max, b.max);
}

/* ------------------------------------------------------------------------
 * Sphere
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_sphere fx_math_sphere_make(fx_math_vec3 center, float radius) { fx_math_sphere s = { center, radius }; return s; }
FX_MATH_API fx_math_sphere fx_math_sphere_empty(void) { return fx_math_sphere_make(fx_math_vec3_make(0, 0, 0), -1); }
FX_MATH_API bool fx_math_sphere_is_empty(fx_math_sphere s) { return s.radius < 0; }
/* Around the points' box centre: not the smallest, but quick and close. */
FX_MATH_API fx_math_sphere fx_math_sphere_from_points(const fx_math_vec3 *points, size_t count) {
    if (count == 0) return fx_math_sphere_empty();
    fx_math_vec3 center = fx_math_aabb_center(fx_math_aabb_from_points(points, count));
    float r_sq = 0;
    for (size_t i = 0; i < count; i++) r_sq = fx_math_maxf(r_sq, fx_math_vec3_dist_sq(center, points[i]));
    return fx_math_sphere_make(center, fx_math_sqrtf(r_sq));
}
FX_MATH_API fx_math_sphere fx_math_sphere_from_aabb(fx_math_aabb b) {
    if (fx_math_aabb_is_empty(b)) return fx_math_sphere_empty();
    return fx_math_sphere_make(fx_math_aabb_center(b), fx_math_vec3_len(fx_math_aabb_extents(b)));
}
FX_MATH_API fx_math_aabb fx_math_sphere_aabb(fx_math_sphere s) {
    if (fx_math_sphere_is_empty(s)) return fx_math_aabb_empty();
    return fx_math_aabb_from_center_extents(s.center, fx_math_vec3_splat(s.radius));
}
FX_MATH_API bool fx_math_sphere_contains(fx_math_sphere s, fx_math_vec3 p) { return fx_math_vec3_dist_sq(s.center, p) <= s.radius * s.radius; }
FX_MATH_API bool fx_math_sphere_contains_sphere(fx_math_sphere s, fx_math_sphere other) {
    if (fx_math_sphere_is_empty(other)) return true;
    if (fx_math_sphere_is_empty(s)) return false;
    float gap = s.radius - other.radius;
    if (gap < 0) return false;
    return fx_math_vec3_dist_sq(s.center, other.center) <= gap * gap;
}
FX_MATH_API bool fx_math_sphere_intersects(fx_math_sphere a, fx_math_sphere b) {
    if (fx_math_sphere_is_empty(a) || fx_math_sphere_is_empty(b)) return false;
    float reach = a.radius + b.radius;
    return fx_math_vec3_dist_sq(a.center, b.center) <= reach * reach;
}
FX_MATH_API bool fx_math_sphere_intersects_aabb(fx_math_sphere s, fx_math_aabb b) {
    if (fx_math_sphere_is_empty(s) || fx_math_aabb_is_empty(b)) return false;
    return fx_math_aabb_distance_sq(b, s.center) <= s.radius * s.radius;
}
FX_MATH_API fx_math_vec3 fx_math_sphere_closest_point(fx_math_sphere s, fx_math_vec3 p) {
    fx_math_vec3 offset = fx_math_vec3_sub(p, s.center);
    float d = fx_math_vec3_len(offset);
    if (d <= s.radius || d == 0) return p;
    return fx_math_vec3_add(s.center, fx_math_vec3_scale(offset, s.radius / d));
}
FX_MATH_API float fx_math_sphere_distance(fx_math_sphere s, fx_math_vec3 p) { return fx_math_maxf(0.0f, fx_math_vec3_dist(s.center, p) - s.radius); }
/* Through m, the radius grown by the largest scale. */
FX_MATH_API fx_math_sphere fx_math_sphere_transformed(fx_math_sphere s, fx_math_mat4 m) {
    if (fx_math_sphere_is_empty(s)) return fx_math_sphere_empty();
    return fx_math_sphere_make(fx_math_mat4_mul_point(m, s.center), s.radius * fx_math_vec3_max_comp(fx_math_mat4_scale_of(m)));
}
FX_MATH_API bool fx_math_sphere_eql(fx_math_sphere a, fx_math_sphere b) { return fx_math_vec3_eql(a.center, b.center) && a.radius == b.radius; }
FX_MATH_API bool fx_math_sphere_approx_eql(fx_math_sphere a, fx_math_sphere b) {
    return fx_math_vec3_approx_eql(a.center, b.center) && fx_math_approx(a.radius, b.radius);
}

/* ------------------------------------------------------------------------
 * Plane
 * --------------------------------------------------------------------- */

FX_MATH_API fx_math_plane fx_math_plane_make(fx_math_vec3 unit_normal, float d) { fx_math_plane p = { unit_normal, d }; return p; }
FX_MATH_API fx_math_plane fx_math_plane_from_point_normal(fx_math_vec3 point, fx_math_vec3 normal) {
    fx_math_vec3 n = fx_math_vec3_norm(normal);
    return fx_math_plane_make(n, -fx_math_vec3_dot(n, point) + 0.0f);
}
/* Facing the side a, b, c go anticlockwise round. */
FX_MATH_API fx_math_plane fx_math_plane_from_points(fx_math_vec3 a, fx_math_vec3 b, fx_math_vec3 c) {
    return fx_math_plane_from_point_normal(a, fx_math_vec3_cross(fx_math_vec3_sub(b, a), fx_math_vec3_sub(c, a)));
}
FX_MATH_API fx_math_plane fx_math_plane_normalized(fx_math_plane p) {
    float l = fx_math_vec3_len(p.normal);
    if (l == 0) return p;
    float inv = 1.0f / l;
    return fx_math_plane_make(fx_math_vec3_scale(p.normal, inv), p.d * inv);
}
/* Signed: positive on the side the normal points to. */
FX_MATH_API float fx_math_plane_distance(fx_math_plane p, fx_math_vec3 point) { return fx_math_vec3_dot(p.normal, point) + p.d; }
FX_MATH_API fx_math_plane_side fx_math_plane_classify(fx_math_plane p, fx_math_vec3 point, float tolerance) {
    float dist = fx_math_plane_distance(p, point);
    if (dist > tolerance) return FX_MATH_PLANE_FRONT;
    if (dist < -tolerance) return FX_MATH_PLANE_BACK;
    return FX_MATH_PLANE_ON;
}
FX_MATH_API fx_math_vec3 fx_math_plane_project(fx_math_plane p, fx_math_vec3 point) {
    return fx_math_vec3_sub(point, fx_math_vec3_scale(p.normal, fx_math_plane_distance(p, point)));
}
FX_MATH_API fx_math_vec3 fx_math_plane_reflect_point(fx_math_plane p, fx_math_vec3 point) {
    return fx_math_vec3_sub(point, fx_math_vec3_scale(p.normal, 2 * fx_math_plane_distance(p, point)));
}
FX_MATH_API fx_math_plane fx_math_plane_flipped(fx_math_plane p) { return fx_math_plane_make(fx_math_vec3_neg(p.normal), -p.d); }
FX_MATH_API bool fx_math_plane_approx_eql(fx_math_plane a, fx_math_plane b) {
    return fx_math_vec3_approx_eql(a.normal, b.normal) && fx_math_approx(a.d, b.d);
}

/* ------------------------------------------------------------------------
 * Ray
 * --------------------------------------------------------------------- */

#define FX_MATH_RAY_PARALLEL_EPSILON 1e-7f

/* The direction normalised. */
FX_MATH_API fx_math_ray fx_math_ray_make(fx_math_vec3 origin, fx_math_vec3 direction) {
    fx_math_ray r = { origin, fx_math_vec3_norm(direction) };
    return r;
}
FX_MATH_API fx_math_ray fx_math_ray_between(fx_math_vec3 from, fx_math_vec3 to) { return fx_math_ray_make(from, fx_math_vec3_sub(to, from)); }
FX_MATH_API fx_math_vec3 fx_math_ray_at(fx_math_ray r, float t) { return fx_math_vec3_mul_add(r.origin, r.direction, t); }
FX_MATH_API fx_math_vec3 fx_math_ray_closest_point(fx_math_ray r, fx_math_vec3 p) {
    return fx_math_ray_at(r, fx_math_maxf(0.0f, fx_math_vec3_dot(fx_math_vec3_sub(p, r.origin), r.direction)));
}
FX_MATH_API float fx_math_ray_distance(fx_math_ray r, fx_math_vec3 p) { return fx_math_vec3_dist(fx_math_ray_closest_point(r, p), p); }
/* The distance along the ray to the hit; false for a miss or a parallel ray. */
FX_MATH_API bool fx_math_ray_intersect_plane(fx_math_ray r, fx_math_plane p, float *t_out) {
    float denom = fx_math_vec3_dot(p.normal, r.direction);
    if (fx_math_absf(denom) < FX_MATH_RAY_PARALLEL_EPSILON) return false;
    float t = -fx_math_plane_distance(p, r.origin) / denom;
    if (t < 0) return false;
    *t_out = t;
    return true;
}
/* Zero when the origin is inside. */
FX_MATH_API bool fx_math_ray_intersect_sphere(fx_math_ray r, fx_math_sphere s, float *t_out) {
    if (fx_math_sphere_is_empty(s)) return false;
    fx_math_vec3 oc = fx_math_vec3_sub(r.origin, s.center);
    float b = fx_math_vec3_dot(oc, r.direction);
    float c = fx_math_vec3_len_sq(oc) - s.radius * s.radius;
    if (c <= 0) {
        *t_out = 0;
        return true;
    }
    if (b > 0) return false;
    float discriminant = b * b - c;
    if (discriminant < 0) return false;
    float t = -b - fx_math_sqrtf(discriminant);
    if (t < 0) return false;
    *t_out = t;
    return true;
}
/* The slab test; zero when the origin is inside. */
FX_MATH_API bool fx_math_ray_intersect_aabb(fx_math_ray r, fx_math_aabb b, float *t_out) {
    if (fx_math_aabb_is_empty(b)) return false;
    fx_math_vec3 inv = fx_math_vec3_div(fx_math_vec3_make(1, 1, 1), r.direction);
    fx_math_vec3 t1 = fx_math_vec3_mul(fx_math_vec3_sub(b.min, r.origin), inv);
    fx_math_vec3 t2 = fx_math_vec3_mul(fx_math_vec3_sub(b.max, r.origin), inv);
    fx_math_vec3 n = fx_math_vec3_min(t1, t2);
    fx_math_vec3 f = fx_math_vec3_max(t1, t2);
    float t_enter = fx_math_maxf(n.x, fx_math_maxf(n.y, n.z));
    float t_exit = fx_math_minf(f.x, fx_math_minf(f.y, f.z));
    if (t_exit < 0 || t_enter > t_exit) return false;
    *t_out = fx_math_maxf(0.0f, t_enter);
    return true;
}
/* Moller-Trumbore, both faces. */
FX_MATH_API bool fx_math_ray_intersect_triangle(fx_math_ray r, fx_math_vec3 a, fx_math_vec3 b, fx_math_vec3 c, fx_math_triangle_hit *out) {
    fx_math_vec3 e1 = fx_math_vec3_sub(b, a);
    fx_math_vec3 e2 = fx_math_vec3_sub(c, a);
    fx_math_vec3 p = fx_math_vec3_cross(r.direction, e2);
    float det = fx_math_vec3_dot(e1, p);
    if (fx_math_absf(det) < FX_MATH_RAY_PARALLEL_EPSILON) return false;
    float inv_det = 1.0f / det;
    fx_math_vec3 tv = fx_math_vec3_sub(r.origin, a);
    float u = fx_math_vec3_dot(tv, p) * inv_det;
    if (u < 0 || u > 1) return false;
    fx_math_vec3 q = fx_math_vec3_cross(tv, e1);
    float v = fx_math_vec3_dot(r.direction, q) * inv_det;
    if (v < 0 || u + v > 1) return false;
    float t = fx_math_vec3_dot(e2, q) * inv_det;
    if (t < 0) return false;
    out->t = t;
    out->u = u;
    out->v = v;
    out->front_facing = det > 0;
    return true;
}
/* The ray from the near plane through a pixel. */
FX_MATH_API bool fx_math_ray_through_pixel(fx_math_mat4 inverse_view_proj, fx_math_vec2 pixel, float width, float height, fx_math_clip clip, fx_math_ray *out) {
    fx_math_vec2 ndc = fx_math_pixel_to_ndc(pixel, width, height, clip);
    float near_depth, far_depth;
    fx_math_clip_depth_range(clip, &near_depth, &far_depth);
    fx_math_vec3 n, f, direction;
    if (!fx_math_mat4_project(inverse_view_proj, fx_math_vec3_make(ndc.x, ndc.y, near_depth), &n)) return false;
    if (!fx_math_mat4_project(inverse_view_proj, fx_math_vec3_make(ndc.x, ndc.y, far_depth), &f)) return false;
    if (!fx_math_vec3_try_norm(fx_math_vec3_sub(f, n), &direction)) return false;
    out->origin = n;
    out->direction = direction;
    return true;
}
FX_MATH_API bool fx_math_ray_approx_eql(fx_math_ray a, fx_math_ray b) {
    return fx_math_vec3_approx_eql(a.origin, b.origin) && fx_math_vec3_approx_eql(a.direction, b.direction);
}

/* ------------------------------------------------------------------------
 * Frustum
 * --------------------------------------------------------------------- */

/* Gribb-Hartmann: the planes are sums of the matrix's rows. */
FX_MATH_API fx_math_frustum fx_math_frustum_from_view_projection(fx_math_mat4 m, fx_math_clip clip) {
    fx_math_vec4 r0 = fx_math_mat4_row(m, 0), r1 = fx_math_mat4_row(m, 1), r2 = fx_math_mat4_row(m, 2), r3 = fx_math_mat4_row(m, 3);
    fx_math_vec4 rows[6];
    rows[0] = fx_math_vec4_add(r3, r0);
    rows[1] = fx_math_vec4_sub(r3, r0);
    rows[2] = fx_math_vec4_add(r3, r1);
    rows[3] = fx_math_vec4_sub(r3, r1);
    rows[4] = clip.depth == FX_MATH_DEPTH_NEG_ONE_TO_ONE ? fx_math_vec4_add(r3, r2) : r2;
    rows[5] = fx_math_vec4_sub(r3, r2);
    fx_math_frustum out;
    for (size_t i = 0; i < 6; i++) out.planes[i] = fx_math_plane_normalized(fx_math_plane_make(fx_math_vec4_xyz(rows[i]), rows[i].w));
    return out;
}
FX_MATH_API bool fx_math_frustum_contains_point(const fx_math_frustum *f, fx_math_vec3 p) {
    for (size_t i = 0; i < 6; i++) if (fx_math_plane_distance(f->planes[i], p) < 0) return false;
    return true;
}
FX_MATH_API fx_math_containment fx_math_frustum_test_sphere(const fx_math_frustum *f, fx_math_sphere s) {
    if (fx_math_sphere_is_empty(s)) return FX_MATH_OUTSIDE;
    fx_math_containment result = FX_MATH_INSIDE;
    for (size_t i = 0; i < 6; i++) {
        float dist = fx_math_plane_distance(f->planes[i], s.center);
        if (dist < -s.radius) return FX_MATH_OUTSIDE;
        if (dist < s.radius) result = FX_MATH_INTERSECTING;
    }
    return result;
}
FX_MATH_API fx_math_containment fx_math_frustum_test_aabb(const fx_math_frustum *f, fx_math_aabb b) {
    if (fx_math_aabb_is_empty(b)) return FX_MATH_OUTSIDE;
    fx_math_vec3 center = fx_math_aabb_center(b);
    fx_math_vec3 extent = fx_math_aabb_extents(b);
    fx_math_containment result = FX_MATH_INSIDE;
    for (size_t i = 0; i < 6; i++) {
        float reach = fx_math_vec3_dot(extent, fx_math_vec3_abs(f->planes[i].normal));
        float dist = fx_math_plane_distance(f->planes[i], center);
        if (dist < -reach) return FX_MATH_OUTSIDE;
        if (dist < reach) result = FX_MATH_INTERSECTING;
    }
    return result;
}

/* ------------------------------------------------------------------------
 * Easing: t clamped to [0, 1], 0 at 0 and 1 at 1
 * --------------------------------------------------------------------- */

#define FX_MATH_EASE_BACK_OVERSHOOT 1.70158f
#define FX_MATH_EASE_BOUNCE_N 7.5625f
#define FX_MATH_EASE_BOUNCE_D 2.75f

FX_MATH_API float fx_math_ease_linear(float t) { return fx_math_saturate(t); }
FX_MATH_API float fx_math_ease_quad_in(float t) { float x = fx_math_saturate(t); return x * x; }
FX_MATH_API float fx_math_ease_quad_out(float t) { float x = 1 - fx_math_saturate(t); return 1 - x * x; }
FX_MATH_API float fx_math_ease_quad_in_out(float t) {
    float x = fx_math_saturate(t);
    if (x < 0.5f) return 2 * x * x;
    float y = -2 * x + 2;
    return 1 - (y * y) / 2;
}
FX_MATH_API float fx_math_ease_cubic_in(float t) { float x = fx_math_saturate(t); return x * x * x; }
FX_MATH_API float fx_math_ease_cubic_out(float t) { float x = 1 - fx_math_saturate(t); return 1 - x * x * x; }
FX_MATH_API float fx_math_ease_cubic_in_out(float t) {
    float x = fx_math_saturate(t);
    if (x < 0.5f) return 4 * x * x * x;
    float y = -2 * x + 2;
    return 1 - (y * y * y) / 2;
}
FX_MATH_API float fx_math_ease_quart_in(float t) { float x = fx_math_saturate(t); return x * x * x * x; }
FX_MATH_API float fx_math_ease_quart_out(float t) { float x = 1 - fx_math_saturate(t); return 1 - x * x * x * x; }
FX_MATH_API float fx_math_ease_quart_in_out(float t) {
    float x = fx_math_saturate(t);
    if (x < 0.5f) return 8 * x * x * x * x;
    float y = -2 * x + 2;
    return 1 - (y * y * y * y) / 2;
}
FX_MATH_API float fx_math_ease_quint_in(float t) { float x = fx_math_saturate(t); return x * x * x * x * x; }
FX_MATH_API float fx_math_ease_quint_out(float t) { float x = 1 - fx_math_saturate(t); return 1 - x * x * x * x * x; }
FX_MATH_API float fx_math_ease_quint_in_out(float t) {
    float x = fx_math_saturate(t);
    if (x < 0.5f) return 16 * x * x * x * x * x;
    float y = -2 * x + 2;
    return 1 - (y * y * y * y * y) / 2;
}
FX_MATH_API float fx_math_ease_sine_in(float t) { return 1 - __builtin_cosf(fx_math_saturate(t) * FX_MATH_PI / 2.0f); }
FX_MATH_API float fx_math_ease_sine_out(float t) { return __builtin_sinf(fx_math_saturate(t) * FX_MATH_PI / 2.0f); }
FX_MATH_API float fx_math_ease_sine_in_out(float t) { return -(__builtin_cosf(FX_MATH_PI * fx_math_saturate(t)) - 1) / 2; }
FX_MATH_API float fx_math_ease_expo_in(float t) {
    float x = fx_math_saturate(t);
    if (x == 0) return 0.0f;
    return __builtin_exp2f(10 * x - 10);
}
FX_MATH_API float fx_math_ease_expo_out(float t) {
    float x = fx_math_saturate(t);
    if (x == 1) return 1.0f;
    return 1 - __builtin_exp2f(-10 * x);
}
FX_MATH_API float fx_math_ease_expo_in_out(float t) {
    float x = fx_math_saturate(t);
    if (x == 0) return 0.0f;
    if (x == 1) return 1.0f;
    if (x < 0.5f) return __builtin_exp2f(20 * x - 10) / 2;
    return (2 - __builtin_exp2f(-20 * x + 10)) / 2;
}
FX_MATH_API float fx_math_ease_circ_in(float t) { float x = fx_math_saturate(t); return 1 - fx_math_sqrtf(fx_math_maxf(0.0f, 1 - x * x)); }
FX_MATH_API float fx_math_ease_circ_out(float t) { float x = fx_math_saturate(t) - 1; return fx_math_sqrtf(fx_math_maxf(0.0f, 1 - x * x)); }
FX_MATH_API float fx_math_ease_circ_in_out(float t) {
    float x = fx_math_saturate(t);
    if (x < 0.5f) {
        float y = 2 * x;
        return (1 - fx_math_sqrtf(fx_math_maxf(0.0f, 1 - y * y))) / 2;
    }
    float y = -2 * x + 2;
    return (fx_math_sqrtf(fx_math_maxf(0.0f, 1 - y * y)) + 1) / 2;
}
FX_MATH_API float fx_math_ease_back_in(float t) {
    float x = fx_math_saturate(t);
    float c3 = FX_MATH_EASE_BACK_OVERSHOOT + 1;
    return c3 * x * x * x - FX_MATH_EASE_BACK_OVERSHOOT * x * x;
}
FX_MATH_API float fx_math_ease_back_out(float t) {
    float x = fx_math_saturate(t) - 1;
    float c3 = FX_MATH_EASE_BACK_OVERSHOOT + 1;
    return 1 + c3 * x * x * x + FX_MATH_EASE_BACK_OVERSHOOT * x * x;
}
FX_MATH_API float fx_math_ease_back_in_out(float t) {
    float x = fx_math_saturate(t);
    float c2 = FX_MATH_EASE_BACK_OVERSHOOT * 1.525f;
    if (x < 0.5f) {
        float y = 2 * x;
        return (y * y * ((c2 + 1) * y - c2)) / 2;
    }
    float y = 2 * x - 2;
    return (y * y * ((c2 + 1) * y + c2) + 2) / 2;
}
FX_MATH_API float fx_math_ease_elastic_in(float t) {
    float x = fx_math_saturate(t);
    if (x == 0) return 0.0f;
    if (x == 1) return 1.0f;
    return -__builtin_exp2f(10 * x - 10) * __builtin_sinf((10 * x - 10.75f) * (FX_MATH_TAU / 3.0f));
}
FX_MATH_API float fx_math_ease_elastic_out(float t) {
    float x = fx_math_saturate(t);
    if (x == 0) return 0.0f;
    if (x == 1) return 1.0f;
    return __builtin_exp2f(-10 * x) * __builtin_sinf((10 * x - 0.75f) * (FX_MATH_TAU / 3.0f)) + 1;
}
FX_MATH_API float fx_math_ease_elastic_in_out(float t) {
    float x = fx_math_saturate(t);
    if (x == 0) return 0.0f;
    if (x == 1) return 1.0f;
    if (x < 0.5f) return -(__builtin_exp2f(20 * x - 10) * __builtin_sinf((20 * x - 11.125f) * (FX_MATH_TAU / 4.5f))) / 2;
    return (__builtin_exp2f(-20 * x + 10) * __builtin_sinf((20 * x - 11.125f) * (FX_MATH_TAU / 4.5f))) / 2 + 1;
}
FX_MATH_API float fx_math_ease_bounce_out(float t) {
    float x = fx_math_saturate(t);
    if (x < 1.0f / FX_MATH_EASE_BOUNCE_D) return FX_MATH_EASE_BOUNCE_N * x * x;
    if (x < 2.0f / FX_MATH_EASE_BOUNCE_D) {
        x -= 1.5f / FX_MATH_EASE_BOUNCE_D;
        return FX_MATH_EASE_BOUNCE_N * x * x + 0.75f;
    }
    if (x < 2.5f / FX_MATH_EASE_BOUNCE_D) {
        x -= 2.25f / FX_MATH_EASE_BOUNCE_D;
        return FX_MATH_EASE_BOUNCE_N * x * x + 0.9375f;
    }
    x -= 2.625f / FX_MATH_EASE_BOUNCE_D;
    return FX_MATH_EASE_BOUNCE_N * x * x + 0.984375f;
}
FX_MATH_API float fx_math_ease_bounce_in(float t) { return 1 - fx_math_ease_bounce_out(1 - fx_math_saturate(t)); }
FX_MATH_API float fx_math_ease_bounce_in_out(float t) {
    float x = fx_math_saturate(t);
    if (x < 0.5f) return (1 - fx_math_ease_bounce_out(1 - 2 * x)) / 2;
    return (1 + fx_math_ease_bounce_out(2 * x - 1)) / 2;
}
/* The curve by its number; a number past the last is linear. */
FX_MATH_API float fx_math_ease_apply(fx_math_ease kind, float t) {
    switch (kind) {
    case FX_MATH_EASE_QUAD_IN: return fx_math_ease_quad_in(t);
    case FX_MATH_EASE_QUAD_OUT: return fx_math_ease_quad_out(t);
    case FX_MATH_EASE_QUAD_IN_OUT: return fx_math_ease_quad_in_out(t);
    case FX_MATH_EASE_CUBIC_IN: return fx_math_ease_cubic_in(t);
    case FX_MATH_EASE_CUBIC_OUT: return fx_math_ease_cubic_out(t);
    case FX_MATH_EASE_CUBIC_IN_OUT: return fx_math_ease_cubic_in_out(t);
    case FX_MATH_EASE_QUART_IN: return fx_math_ease_quart_in(t);
    case FX_MATH_EASE_QUART_OUT: return fx_math_ease_quart_out(t);
    case FX_MATH_EASE_QUART_IN_OUT: return fx_math_ease_quart_in_out(t);
    case FX_MATH_EASE_QUINT_IN: return fx_math_ease_quint_in(t);
    case FX_MATH_EASE_QUINT_OUT: return fx_math_ease_quint_out(t);
    case FX_MATH_EASE_QUINT_IN_OUT: return fx_math_ease_quint_in_out(t);
    case FX_MATH_EASE_SINE_IN: return fx_math_ease_sine_in(t);
    case FX_MATH_EASE_SINE_OUT: return fx_math_ease_sine_out(t);
    case FX_MATH_EASE_SINE_IN_OUT: return fx_math_ease_sine_in_out(t);
    case FX_MATH_EASE_EXPO_IN: return fx_math_ease_expo_in(t);
    case FX_MATH_EASE_EXPO_OUT: return fx_math_ease_expo_out(t);
    case FX_MATH_EASE_EXPO_IN_OUT: return fx_math_ease_expo_in_out(t);
    case FX_MATH_EASE_CIRC_IN: return fx_math_ease_circ_in(t);
    case FX_MATH_EASE_CIRC_OUT: return fx_math_ease_circ_out(t);
    case FX_MATH_EASE_CIRC_IN_OUT: return fx_math_ease_circ_in_out(t);
    case FX_MATH_EASE_BACK_IN: return fx_math_ease_back_in(t);
    case FX_MATH_EASE_BACK_OUT: return fx_math_ease_back_out(t);
    case FX_MATH_EASE_BACK_IN_OUT: return fx_math_ease_back_in_out(t);
    case FX_MATH_EASE_ELASTIC_IN: return fx_math_ease_elastic_in(t);
    case FX_MATH_EASE_ELASTIC_OUT: return fx_math_ease_elastic_out(t);
    case FX_MATH_EASE_ELASTIC_IN_OUT: return fx_math_ease_elastic_in_out(t);
    case FX_MATH_EASE_BOUNCE_IN: return fx_math_ease_bounce_in(t);
    case FX_MATH_EASE_BOUNCE_OUT: return fx_math_ease_bounce_out(t);
    case FX_MATH_EASE_BOUNCE_IN_OUT: return fx_math_ease_bounce_in_out(t);
    default: return fx_math_ease_linear(t);
    }
}
/* Back and elastic leave [0, 1] on the way. */
FX_MATH_API bool fx_math_ease_overshoots(fx_math_ease kind) {
    return kind >= FX_MATH_EASE_BACK_IN && kind <= FX_MATH_EASE_ELASTIC_IN_OUT;
}
/* Back, elastic and bounce turn round on the way. */
FX_MATH_API bool fx_math_ease_is_monotonic(fx_math_ease kind) {
    return !(kind >= FX_MATH_EASE_BACK_IN && kind <= FX_MATH_EASE_BOUNCE_IN_OUT);
}

#ifdef __cplusplus
}
#endif

#endif /* FLUXION_MATH_H */
