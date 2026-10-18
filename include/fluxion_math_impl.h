#ifndef FLUXION_MATH_IMPL_H
#define FLUXION_MATH_IMPL_H
// SPDX-License-Identifier: BSL-1.0
#include "fluxion_math.h"
#include <float.h>

#ifndef FXM_COMPILER_EVAL
#include <math.h>
#include <string.h>
#else
#define INFINITY __builtin_inff()
#define NAN __builtin_nanf("")
#define isnan __builtin_isnan
#define sinf __builtin_sinf
#define cosf __builtin_cosf
#define tanf fxm_eval_tanf
#define sqrtf __builtin_sqrtf
#define fabsf __builtin_fabsf
#define fminf fxm_eval_fminf
#define fmaxf fxm_eval_fmaxf
#define floorf __builtin_floorf
#define ceilf __builtin_ceilf
#define roundf __builtin_roundf
#define fmaf fxm_eval_fmaf
#define acosf fxm_eval_acosf
#define asinf fxm_eval_asinf
#define atan2f fxm_eval_atan2f
#define exp2f __builtin_exp2f
#define fmodf fxm_eval_fmodf
#define memcpy __builtin_memcpy
/* Zig's C translator has no equivalents for these builtins in 0.16.
   The build binds these primitive declarations to compiler-evaluable Zig operations.
   The numerical routines below remain the same C source for both paths. */
#undef isfinite
#define isfinite fxm_eval_isfinite
float fxm_eval_tanf(float value);
float fxm_eval_fminf(float a, float b);
float fxm_eval_fmaxf(float a, float b);
float fxm_eval_fmaf(float a, float b, float c);
float fxm_eval_acosf(float value);
float fxm_eval_asinf(float value);
float fxm_eval_atan2f(float y, float x);
float fxm_eval_fmodf(float a, float b);
int fxm_eval_isfinite(float value);
#endif

static inline fxm_vec2 m_vec2_init(float x, float y);
static inline fxm_vec2 m_vec2_splat(float value);
static inline fxm_float2 m_vec2_array(fxm_vec2 self);
static inline fxm_vec2 m_vec2_from_array(const float *a);
static inline fxm_vec2 m_vec2_add(fxm_vec2 a, fxm_vec2 b);
static inline fxm_vec2 m_vec2_sub(fxm_vec2 a, fxm_vec2 b);
static inline fxm_vec2 m_vec2_mul(fxm_vec2 a, fxm_vec2 b);
static inline fxm_vec2 m_vec2_div(fxm_vec2 a, fxm_vec2 b);
static inline fxm_vec2 m_vec2_scale(fxm_vec2 self, float s);
static inline fxm_vec2 m_vec2_neg(fxm_vec2 self);
static inline fxm_vec2 m_vec2_mul_add(fxm_vec2 a, fxm_vec2 b, float s);
static inline float m_vec2_dot(fxm_vec2 a, fxm_vec2 b);
static inline float m_vec2_cross_z(fxm_vec2 a, fxm_vec2 b);
static inline fxm_vec2 m_vec2_perp(fxm_vec2 self);
static inline float m_vec2_len_sq(fxm_vec2 self);
static inline float m_vec2_len(fxm_vec2 self);
static inline float m_vec2_dist_sq(fxm_vec2 a, fxm_vec2 b);
static inline float m_vec2_dist(fxm_vec2 a, fxm_vec2 b);
static inline fxm_vec2 m_vec2_norm(fxm_vec2 self);
static inline int m_vec2_try_norm(fxm_vec2 *out, fxm_vec2 self);
static inline fxm_vec2 m_vec2_clamp_len(fxm_vec2 self, float max_len);
static inline fxm_vec2 m_vec2_min(fxm_vec2 a, fxm_vec2 b);
static inline fxm_vec2 m_vec2_max(fxm_vec2 a, fxm_vec2 b);
static inline fxm_vec2 m_vec2_clamp(fxm_vec2 self, fxm_vec2 low, fxm_vec2 high);
static inline fxm_vec2 m_vec2_abs(fxm_vec2 self);
static inline fxm_vec2 m_vec2_floor(fxm_vec2 self);
static inline fxm_vec2 m_vec2_ceil(fxm_vec2 self);
static inline fxm_vec2 m_vec2_round(fxm_vec2 self);
static inline float m_vec2_max_comp(fxm_vec2 self);
static inline float m_vec2_min_comp(fxm_vec2 self);
static inline fxm_vec2 m_vec2_lerp(fxm_vec2 a, fxm_vec2 b, float t);
static inline fxm_vec2 m_vec2_reflect(fxm_vec2 self, fxm_vec2 normal);
static inline fxm_vec2 m_vec2_project(fxm_vec2 self, fxm_vec2 onto);
static inline fxm_vec2 m_vec2_reject(fxm_vec2 self, fxm_vec2 from);
static inline float m_vec2_angle_between(fxm_vec2 self, fxm_vec2 b);
static inline float m_vec2_angle(fxm_vec2 self);
static inline fxm_vec2 m_vec2_from_angle(float radians);
static inline fxm_vec2 m_vec2_rotate(fxm_vec2 self, float radians);
static inline fxm_vec2 m_vec2_move_towards(fxm_vec2 self, fxm_vec2 target, float max_delta);
static inline int32_t m_vec2_eql(fxm_vec2 a, fxm_vec2 b);
static inline int32_t m_vec2_approx_eql(fxm_vec2 a, fxm_vec2 b);
static inline int32_t m_vec2_is_finite(fxm_vec2 self);
static inline fxm_vec3 m_vec2_vec3(fxm_vec2 self, float z);
static inline fxm_vec4 m_vec2_vec4(fxm_vec2 self, float z, float w);
static inline fxm_vec3 m_vec3_init(float x, float y, float z);
static inline fxm_vec3 m_vec3_splat(float value);
static inline fxm_float3 m_vec3_array(fxm_vec3 self);
static inline fxm_vec3 m_vec3_from_array(const float *a);
static inline fxm_vec3 m_vec3_add(fxm_vec3 a, fxm_vec3 b);
static inline fxm_vec3 m_vec3_sub(fxm_vec3 a, fxm_vec3 b);
static inline fxm_vec3 m_vec3_mul(fxm_vec3 a, fxm_vec3 b);
static inline fxm_vec3 m_vec3_div(fxm_vec3 a, fxm_vec3 b);
static inline fxm_vec3 m_vec3_scale(fxm_vec3 self, float s);
static inline fxm_vec3 m_vec3_neg(fxm_vec3 self);
static inline fxm_vec3 m_vec3_mul_add(fxm_vec3 a, fxm_vec3 b, float s);
static inline float m_vec3_dot(fxm_vec3 a, fxm_vec3 b);
static inline fxm_vec3 m_vec3_cross(fxm_vec3 a, fxm_vec3 b);
static inline float m_vec3_len_sq(fxm_vec3 self);
static inline float m_vec3_len(fxm_vec3 self);
static inline float m_vec3_dist_sq(fxm_vec3 a, fxm_vec3 b);
static inline float m_vec3_dist(fxm_vec3 a, fxm_vec3 b);
static inline fxm_vec3 m_vec3_norm(fxm_vec3 self);
static inline int m_vec3_try_norm(fxm_vec3 *out, fxm_vec3 self);
static inline fxm_vec3 m_vec3_clamp_len(fxm_vec3 self, float max_len);
static inline fxm_vec3 m_vec3_min(fxm_vec3 a, fxm_vec3 b);
static inline fxm_vec3 m_vec3_max(fxm_vec3 a, fxm_vec3 b);
static inline fxm_vec3 m_vec3_clamp(fxm_vec3 self, fxm_vec3 low, fxm_vec3 high);
static inline fxm_vec3 m_vec3_abs(fxm_vec3 self);
static inline fxm_vec3 m_vec3_floor(fxm_vec3 self);
static inline fxm_vec3 m_vec3_ceil(fxm_vec3 self);
static inline fxm_vec3 m_vec3_round(fxm_vec3 self);
static inline float m_vec3_max_comp(fxm_vec3 self);
static inline float m_vec3_min_comp(fxm_vec3 self);
static inline fxm_vec3 m_vec3_lerp(fxm_vec3 a, fxm_vec3 b, float t);
static inline fxm_vec3 m_vec3_reflect(fxm_vec3 self, fxm_vec3 normal);
static inline fxm_vec3 m_vec3_project(fxm_vec3 self, fxm_vec3 onto);
static inline fxm_vec3 m_vec3_reject(fxm_vec3 self, fxm_vec3 from);
static inline float m_vec3_angle_between(fxm_vec3 self, fxm_vec3 b);
static inline fxm_vec3 m_vec3_move_towards(fxm_vec3 self, fxm_vec3 target, float max_delta);
static inline fxm_vec3 m_vec3_any_perp(fxm_vec3 self);
static inline int32_t m_vec3_eql(fxm_vec3 a, fxm_vec3 b);
static inline int32_t m_vec3_approx_eql(fxm_vec3 a, fxm_vec3 b);
static inline int32_t m_vec3_is_finite(fxm_vec3 self);
static inline fxm_vec2 m_vec3_xy(fxm_vec3 self);
static inline fxm_vec4 m_vec3_vec4(fxm_vec3 self, float w);
static inline fxm_vec4 m_vec3_point(fxm_vec3 self);
static inline fxm_vec4 m_vec3_direction(fxm_vec3 self);
static inline fxm_vec4 m_vec4_init(float x, float y, float z, float w);
static inline fxm_vec4 m_vec4_splat(float value);
static inline fxm_float4 m_vec4_array(fxm_vec4 self);
static inline fxm_vec4 m_vec4_from_array(const float *a);
static inline fxm_vec4 m_vec4_add(fxm_vec4 a, fxm_vec4 b);
static inline fxm_vec4 m_vec4_sub(fxm_vec4 a, fxm_vec4 b);
static inline fxm_vec4 m_vec4_mul(fxm_vec4 a, fxm_vec4 b);
static inline fxm_vec4 m_vec4_div(fxm_vec4 a, fxm_vec4 b);
static inline fxm_vec4 m_vec4_scale(fxm_vec4 self, float s);
static inline fxm_vec4 m_vec4_neg(fxm_vec4 self);
static inline fxm_vec4 m_vec4_mul_add(fxm_vec4 a, fxm_vec4 b, float s);
static inline float m_vec4_dot(fxm_vec4 a, fxm_vec4 b);
static inline float m_vec4_len_sq(fxm_vec4 self);
static inline float m_vec4_len(fxm_vec4 self);
static inline float m_vec4_dist_sq(fxm_vec4 a, fxm_vec4 b);
static inline float m_vec4_dist(fxm_vec4 a, fxm_vec4 b);
static inline fxm_vec4 m_vec4_norm(fxm_vec4 self);
static inline int m_vec4_try_norm(fxm_vec4 *out, fxm_vec4 self);
static inline fxm_vec4 m_vec4_min(fxm_vec4 a, fxm_vec4 b);
static inline fxm_vec4 m_vec4_max(fxm_vec4 a, fxm_vec4 b);
static inline fxm_vec4 m_vec4_clamp(fxm_vec4 self, fxm_vec4 low, fxm_vec4 high);
static inline fxm_vec4 m_vec4_abs(fxm_vec4 self);
static inline fxm_vec4 m_vec4_floor(fxm_vec4 self);
static inline fxm_vec4 m_vec4_ceil(fxm_vec4 self);
static inline fxm_vec4 m_vec4_round(fxm_vec4 self);
static inline float m_vec4_max_comp(fxm_vec4 self);
static inline float m_vec4_min_comp(fxm_vec4 self);
static inline fxm_vec4 m_vec4_lerp(fxm_vec4 a, fxm_vec4 b, float t);
static inline int32_t m_vec4_eql(fxm_vec4 a, fxm_vec4 b);
static inline int32_t m_vec4_approx_eql(fxm_vec4 a, fxm_vec4 b);
static inline int32_t m_vec4_is_finite(fxm_vec4 self);
static inline fxm_vec2 m_vec4_xy(fxm_vec4 self);
static inline fxm_vec3 m_vec4_xyz(fxm_vec4 self);
static inline int m_vec4_perspective_divide(fxm_vec3 *out, fxm_vec4 self);
static inline fxm_vec2 m_vec_vec2(float x, float y);
static inline fxm_vec3 m_vec_vec3(float x, float y, float z);
static inline fxm_vec4 m_vec_vec4(float x, float y, float z, float w);
static inline float m_scalar_radians(float degrees_value);
static inline float m_scalar_degrees(float radians_value);
static inline float m_scalar_turns(float turns_value);
static inline float m_scalar_wrap_angle(float value);
static inline float m_scalar_angle_delta(float from, float to);
static inline float m_scalar_lerp_angle(float from, float to, float t);
static inline float m_scalar_clamp(float value, float low, float high);
static inline float m_scalar_saturate(float value);
static inline float m_scalar_lerp(float a, float b, float t);
static inline float m_scalar_unlerp(float a, float b, float value);
static inline float m_scalar_remap(float value, float in_low, float in_high, float out_low,
                                   float out_high);
static inline float m_scalar_step(float edge, float value);
static inline float m_scalar_smoothstep(float low, float high, float value);
static inline float m_scalar_smootherstep(float low, float high, float value);
static inline float m_scalar_move_towards(float value, float target, float max_delta);
static inline float m_scalar_damp(float current, float target, float half_life, float dt);
static inline int32_t m_scalar_approx_eql(float a, float b, float tolerance);
static inline int32_t m_scalar_approx(float a, float b);
static inline float m_scalar_sign(float value);
static inline fxm_clip m_clip_reversed(fxm_clip self);
static inline fxm_depth_range m_clip_depth_range(fxm_clip self);
static inline fxm_mat4 m_projection_perspective(fxm_perspective opts);
static inline fxm_mat4 m_projection_infinite_perspective(fxm_infinite_perspective opts);
static inline fxm_mat4 m_projection_frustum(fxm_frustum_options opts);
static inline fxm_mat4 m_projection_orthographic(fxm_orthographic opts);
static inline fxm_mat4 m_projection_screen(float width, float height, fxm_clip clip);
static inline fxm_mat4 m_projection_look_at(fxm_vec3 eye, fxm_vec3 target, fxm_vec3 up,
                                            uint32_t handedness);
static inline fxm_mat4 m_projection_look_towards(fxm_vec3 eye, fxm_vec3 direction, fxm_vec3 up,
                                                 uint32_t handedness);
static inline int m_projection_unproject(fxm_vec3 *out, fxm_mat4 inverse_view_proj, fxm_vec3 ndc);
static inline fxm_vec2 m_projection_pixel_to_ndc(fxm_vec2 pixel, float width, float height,
                                                 fxm_clip clip);
static inline fxm_mat2 m_mat2_from_cols(fxm_vec2 c0, fxm_vec2 c1);
static inline fxm_mat2 m_mat2_from_rows(fxm_vec2 r0, fxm_vec2 r1);
static inline float m_mat2_at(fxm_mat2 self, size_t row_index, size_t col);
static inline fxm_vec2 m_mat2_row(fxm_mat2 self, size_t i);
static inline fxm_mat2 m_mat2_from_angle(float radians);
static inline fxm_mat2 m_mat2_from_scale(fxm_vec2 s);
static inline fxm_mat2 m_mat2_mul(fxm_mat2 a, fxm_mat2 b);
static inline fxm_vec2 m_mat2_mul_vec2(fxm_mat2 self, fxm_vec2 v);
static inline fxm_mat2 m_mat2_scale(fxm_mat2 self, float s);
static inline fxm_mat2 m_mat2_transpose(fxm_mat2 self);
static inline float m_mat2_det(fxm_mat2 self);
static inline int m_mat2_inverse(fxm_mat2 *out, fxm_mat2 self);
static inline int32_t m_mat2_eql(fxm_mat2 a, fxm_mat2 b);
static inline int32_t m_mat2_approx_eql(fxm_mat2 a, fxm_mat2 b);
static inline fxm_mat3 m_mat3_from_cols(fxm_vec3 c0, fxm_vec3 c1, fxm_vec3 c2);
static inline fxm_mat3 m_mat3_from_rows(fxm_vec3 r0, fxm_vec3 r1, fxm_vec3 r2);
static inline float m_mat3_at(fxm_mat3 self, size_t row_index, size_t col);
static inline fxm_vec3 m_mat3_row(fxm_mat3 self, size_t i);
static inline fxm_mat3 m_mat3_from_scale(fxm_vec3 s);
static inline fxm_mat3 m_mat3_from_quat(fxm_quat q);
static inline fxm_mat3 m_mat3_from_axis_angle(fxm_vec3 axis, float radians);
static inline fxm_mat3 m_mat3_mul(fxm_mat3 a, fxm_mat3 b);
static inline fxm_vec3 m_mat3_mul_vec3(fxm_mat3 self, fxm_vec3 v);
static inline fxm_mat3 m_mat3_scale(fxm_mat3 self, float s);
static inline fxm_mat3 m_mat3_transpose(fxm_mat3 self);
static inline float m_mat3_det(fxm_mat3 self);
static inline int m_mat3_inverse(fxm_mat3 *out, fxm_mat3 self);
static inline int m_mat3_normal_matrix(fxm_mat3 *out, fxm_mat3 self);
static inline fxm_mat4 m_mat3_mat4(fxm_mat3 self);
static inline int32_t m_mat3_eql(fxm_mat3 a, fxm_mat3 b);
static inline int32_t m_mat3_approx_eql(fxm_mat3 a, fxm_mat3 b);
static inline fxm_mat4 m_mat4_from_cols(fxm_vec4 c0, fxm_vec4 c1, fxm_vec4 c2, fxm_vec4 c3);
static inline fxm_mat4 m_mat4_from_rows(fxm_vec4 r0, fxm_vec4 r1, fxm_vec4 r2, fxm_vec4 r3);
static inline float m_mat4_at(fxm_mat4 self, size_t row_index, size_t col);
static inline fxm_vec4 m_mat4_row(fxm_mat4 self, size_t i);
static inline fxm_mat4 m_mat4_from_translation(fxm_vec3 t);
static inline fxm_mat4 m_mat4_from_scale(fxm_vec3 s);
static inline fxm_mat4 m_mat4_from_quat(fxm_quat q);
static inline fxm_mat4 m_mat4_from_axis_angle(fxm_vec3 axis, float radians);
static inline fxm_mat4 m_mat4_from_trs(fxm_vec3 position, fxm_quat rotation, fxm_vec3 s);
static inline fxm_mat4 m_mat4_mul(fxm_mat4 a, fxm_mat4 b);
static inline fxm_vec4 m_mat4_mul_vec4(fxm_mat4 self, fxm_vec4 v);
static inline fxm_vec3 m_mat4_mul_point(fxm_mat4 self, fxm_vec3 v);
static inline fxm_vec3 m_mat4_mul_dir(fxm_mat4 self, fxm_vec3 v);
static inline int m_mat4_project(fxm_vec3 *out, fxm_mat4 self, fxm_vec3 v);
static inline fxm_mat4 m_mat4_scale_by(fxm_mat4 self, float s);
static inline fxm_mat4 m_mat4_add(fxm_mat4 a, fxm_mat4 b);
static inline fxm_mat4 m_mat4_transpose(fxm_mat4 self);
static inline fxm_mat3 m_mat4_mat3(fxm_mat4 self);
static inline fxm_vec3 m_mat4_translation(fxm_mat4 self);
static inline fxm_vec3 m_mat4_scale_of(fxm_mat4 self);
static inline int m_mat4_normal_matrix(fxm_mat3 *out, fxm_mat4 self);
static inline float m_mat4_det(fxm_mat4 self);
static inline int m_mat4_inverse(fxm_mat4 *out, fxm_mat4 self);
static inline int m_mat4_inverse_affine(fxm_mat4 *out, fxm_mat4 self);
static inline fxm_mat4 m_mat4_inverse_rigid(fxm_mat4 self);
static inline fxm_float16 m_mat4_array(fxm_mat4 self);
static inline fxm_mat4 m_mat4_from_array(const float *a);
static inline int32_t m_mat4_eql(fxm_mat4 a, fxm_mat4 b);
static inline int32_t m_mat4_approx_eql(fxm_mat4 a, fxm_mat4 b);
static inline int32_t m_mat4_is_finite(fxm_mat4 self);
static inline float m_ease_linear(float t);
static inline float m_ease_quad_in(float t);
static inline float m_ease_quad_out(float t);
static inline float m_ease_quad_in_out(float t);
static inline float m_ease_cubic_in(float t);
static inline float m_ease_cubic_out(float t);
static inline float m_ease_cubic_in_out(float t);
static inline float m_ease_quart_in(float t);
static inline float m_ease_quart_out(float t);
static inline float m_ease_quart_in_out(float t);
static inline float m_ease_quint_in(float t);
static inline float m_ease_quint_out(float t);
static inline float m_ease_quint_in_out(float t);
static inline float m_ease_sine_in(float t);
static inline float m_ease_sine_out(float t);
static inline float m_ease_sine_in_out(float t);
static inline float m_ease_expo_in(float t);
static inline float m_ease_expo_out(float t);
static inline float m_ease_expo_in_out(float t);
static inline float m_ease_circ_in(float t);
static inline float m_ease_circ_out(float t);
static inline float m_ease_circ_in_out(float t);
static inline float m_ease_back_in(float t);
static inline float m_ease_back_out(float t);
static inline float m_ease_back_in_out(float t);
static inline float m_ease_elastic_in(float t);
static inline float m_ease_elastic_out(float t);
static inline float m_ease_elastic_in_out(float t);
static inline float m_ease_bounce_out(float t);
static inline float m_ease_bounce_in(float t);
static inline float m_ease_bounce_in_out(float t);
static inline float m_ease_apply(uint32_t self, float t);
static inline int32_t m_ease_overshoots(uint32_t self);
static inline int32_t m_ease_is_monotonic(uint32_t self);
static inline fxm_aabb m_aabb_init(fxm_vec3 min_corner, fxm_vec3 max_corner);
static inline fxm_aabb m_aabb_from_center_extents(fxm_vec3 centre, fxm_vec3 half_size);
static inline fxm_aabb m_aabb_from_points(const void *points, size_t points_count);
static inline fxm_vec3 m_aabb_center(fxm_aabb self);
static inline fxm_vec3 m_aabb_extents(fxm_aabb self);
static inline fxm_vec3 m_aabb_size(fxm_aabb self);
static inline int32_t m_aabb_is_empty(fxm_aabb self);
static inline float m_aabb_volume(fxm_aabb self);
static inline float m_aabb_surface_area(fxm_aabb self);
static inline fxm_corners m_aabb_corners(fxm_aabb self);
static inline int32_t m_aabb_contains(fxm_aabb self, fxm_vec3 p);
static inline int32_t m_aabb_contains_aabb(fxm_aabb self, fxm_aabb other);
static inline int32_t m_aabb_intersects(fxm_aabb a, fxm_aabb b);
static inline fxm_aabb m_aabb_expand(fxm_aabb self, fxm_vec3 p);
static inline fxm_aabb m_aabb_grow(fxm_aabb self, float amount);
static inline fxm_aabb m_aabb_union_with(fxm_aabb a, fxm_aabb b);
static inline fxm_aabb m_aabb_intersection(fxm_aabb a, fxm_aabb b);
static inline fxm_vec3 m_aabb_closest_point(fxm_aabb self, fxm_vec3 p);
static inline float m_aabb_distance(fxm_aabb self, fxm_vec3 p);
static inline float m_aabb_distance_sq(fxm_aabb self, fxm_vec3 p);
static inline fxm_aabb m_aabb_transformed(fxm_aabb self, fxm_mat4 m);
static inline int32_t m_aabb_eql(fxm_aabb a, fxm_aabb b);
static inline int32_t m_aabb_approx_eql(fxm_aabb a, fxm_aabb b);
static inline fxm_sphere m_sphere_init(fxm_vec3 centre, float r);
static inline fxm_sphere m_sphere_from_points(const void *points, size_t points_count);
static inline fxm_sphere m_sphere_from_aabb(fxm_aabb box);
static inline fxm_aabb m_sphere_aabb(fxm_sphere self);
static inline int32_t m_sphere_is_empty(fxm_sphere self);
static inline int32_t m_sphere_contains(fxm_sphere self, fxm_vec3 p);
static inline int32_t m_sphere_contains_sphere(fxm_sphere self, fxm_sphere other);
static inline int32_t m_sphere_intersects(fxm_sphere a, fxm_sphere b);
static inline int32_t m_sphere_intersects_aabb(fxm_sphere self, fxm_aabb box);
static inline fxm_vec3 m_sphere_closest_point(fxm_sphere self, fxm_vec3 p);
static inline float m_sphere_distance(fxm_sphere self, fxm_vec3 p);
static inline fxm_sphere m_sphere_transformed(fxm_sphere self, fxm_mat4 m);
static inline int32_t m_sphere_eql(fxm_sphere a, fxm_sphere b);
static inline int32_t m_sphere_approx_eql(fxm_sphere a, fxm_sphere b);
static inline fxm_plane m_plane_init(fxm_vec3 unit_normal, float distance_from_origin);
static inline fxm_plane m_plane_from_point_normal(fxm_vec3 point, fxm_vec3 normal);
static inline fxm_plane m_plane_from_points(fxm_vec3 a, fxm_vec3 b, fxm_vec3 c);
static inline fxm_plane m_plane_normalized(fxm_plane self);
static inline float m_plane_distance(fxm_plane self, fxm_vec3 p);
static inline uint32_t m_plane_classify(fxm_plane self, fxm_vec3 p, float tolerance);
static inline fxm_vec3 m_plane_project(fxm_plane self, fxm_vec3 p);
static inline fxm_vec3 m_plane_reflect_point(fxm_plane self, fxm_vec3 p);
static inline fxm_plane m_plane_flipped(fxm_plane self);
static inline int32_t m_plane_approx_eql(fxm_plane a, fxm_plane b);
static inline fxm_ray m_ray_init(fxm_vec3 origin, fxm_vec3 direction);
static inline fxm_ray m_ray_between(fxm_vec3 from, fxm_vec3 to);
static inline fxm_vec3 m_ray_at(fxm_ray self, float t);
static inline fxm_vec3 m_ray_closest_point(fxm_ray self, fxm_vec3 p);
static inline float m_ray_distance(fxm_ray self, fxm_vec3 p);
static inline int m_ray_intersect_plane(float *out, fxm_ray self, fxm_plane plane);
static inline int m_ray_intersect_sphere(float *out, fxm_ray self, fxm_sphere sphere);
static inline int m_ray_intersect_aabb(float *out, fxm_ray self, fxm_aabb box);
static inline int m_ray_intersect_triangle(fxm_triangle_hit *out, fxm_ray self, fxm_vec3 a,
                                           fxm_vec3 b, fxm_vec3 c);
static inline int m_ray_through_pixel(fxm_ray *out, fxm_mat4 inverse_view_proj, fxm_vec2 pixel,
                                      float width, float height, fxm_clip clip);
static inline int32_t m_ray_approx_eql(fxm_ray a, fxm_ray b);
static inline fxm_frustum m_frustum_from_view_projection(fxm_mat4 m, fxm_clip clip);
static inline fxm_plane m_frustum_plane(fxm_frustum self, uint32_t side);
static inline int32_t m_frustum_contains_point(fxm_frustum self, fxm_vec3 p);
static inline uint32_t m_frustum_test_sphere(fxm_frustum self, fxm_sphere sphere);
static inline uint32_t m_frustum_test_aabb(fxm_frustum self, fxm_aabb box);
static inline int32_t m_frustum_intersects_aabb(fxm_frustum self, fxm_aabb box);
static inline int32_t m_frustum_intersects_sphere(fxm_frustum self, fxm_sphere sphere);
static inline fxm_transform m_transform_init(fxm_vec3 translation, fxm_quat rotation, fxm_vec3 s);
static inline fxm_transform m_transform_from_translation(fxm_vec3 t);
static inline fxm_transform m_transform_from_rotation(fxm_quat r);
static inline fxm_transform m_transform_from_scale(fxm_vec3 s);
static inline fxm_transform m_transform_from_uniform_scale(float s);
static inline fxm_transform m_transform_from_mat4(fxm_mat4 m);
static inline fxm_mat4 m_transform_to_mat4(fxm_transform self);
static inline fxm_mat3 m_transform_to_mat3(fxm_transform self);
static inline fxm_vec3 m_transform_apply(fxm_transform self, fxm_vec3 p);
static inline fxm_vec3 m_transform_apply_dir(fxm_transform self, fxm_vec3 d);
static inline fxm_vec3 m_transform_apply_inverse(fxm_transform self, fxm_vec3 p);
static inline fxm_transform m_transform_mul(fxm_transform a, fxm_transform b);
static inline fxm_transform m_transform_inverse(fxm_transform self);
static inline fxm_transform m_transform_relative_to(fxm_transform self, fxm_transform parent);
static inline fxm_transform m_transform_translated(fxm_transform self, fxm_vec3 delta);
static inline fxm_transform m_transform_moved_locally(fxm_transform self, fxm_vec3 delta);
static inline fxm_transform m_transform_rotated(fxm_transform self, fxm_quat q);
static inline fxm_transform m_transform_scaled_by(fxm_transform self, fxm_vec3 s);
static inline fxm_vec3 m_transform_right(fxm_transform self);
static inline fxm_vec3 m_transform_up(fxm_transform self);
static inline fxm_vec3 m_transform_forward(fxm_transform self);
static inline fxm_vec3 m_transform_back(fxm_transform self);
static inline fxm_transform m_transform_facing(fxm_transform self, fxm_vec3 target,
                                               fxm_vec3 up_hint);
static inline fxm_transform m_transform_lerp(fxm_transform a, fxm_transform b, float t);
static inline fxm_transform m_transform_lerp_fast(fxm_transform a, fxm_transform b, float t);
static inline int32_t m_transform_eql(fxm_transform a, fxm_transform b);
static inline int32_t m_transform_approx_eql(fxm_transform a, fxm_transform b);
static inline int32_t m_transform_is_finite(fxm_transform self);
static inline int32_t m_transform_has_uniform_scale(fxm_transform self);
static inline fxm_quat m_quat_init(float x, float y, float z, float w);
static inline fxm_quat m_quat_from_axis_angle(fxm_vec3 rotation_axis, float radians);
static inline fxm_quat m_quat_from_euler(float pitch, float yaw, float roll);
static inline fxm_euler m_quat_to_euler(fxm_quat self);
static inline fxm_quat m_quat_from_to(fxm_vec3 from, fxm_vec3 to);
static inline fxm_quat m_quat_from_mat3(fxm_mat3 m);
static inline fxm_quat m_quat_from_mat4(fxm_mat4 m);
static inline fxm_quat m_quat_mul(fxm_quat a, fxm_quat b);
static inline fxm_vec3 m_quat_rotate(fxm_quat self, fxm_vec3 v);
static inline fxm_vec3 m_quat_unrotate(fxm_quat self, fxm_vec3 v);
static inline fxm_quat m_quat_conj(fxm_quat self);
static inline fxm_quat m_quat_inverse(fxm_quat self);
static inline fxm_quat m_quat_delta(fxm_quat from, fxm_quat to);
static inline float m_quat_dot(fxm_quat a, fxm_quat b);
static inline float m_quat_len_sq(fxm_quat self);
static inline float m_quat_len(fxm_quat self);
static inline fxm_quat m_quat_norm(fxm_quat self);
static inline fxm_quat m_quat_scale(fxm_quat self, float s);
static inline fxm_quat m_quat_add(fxm_quat a, fxm_quat b);
static inline fxm_quat m_quat_neg(fxm_quat self);
static inline fxm_quat m_quat_slerp(fxm_quat a, fxm_quat b, float t);
static inline fxm_quat m_quat_nlerp(fxm_quat a, fxm_quat b, float t);
static inline float m_quat_angle(fxm_quat self);
static inline fxm_vec3 m_quat_axis(fxm_quat self);
static inline float m_quat_angle_between(fxm_quat a, fxm_quat b);
static inline fxm_mat3 m_quat_to_mat3(fxm_quat self);
static inline fxm_mat4 m_quat_to_mat4(fxm_quat self);
static inline int32_t m_quat_eql(fxm_quat a, fxm_quat b);
static inline int32_t m_quat_approx_eql(fxm_quat a, fxm_quat b);
static inline int32_t m_quat_same_rotation(fxm_quat a, fxm_quat b);
static inline int32_t m_quat_is_finite(fxm_quat self);
static inline fxm_vec4 m_quat_vec4(fxm_quat self);
static inline fxm_quat m_quat_from_vec4(fxm_vec4 v);
static inline fxm_float4 m_quat_array(fxm_quat self);
static inline fxm_quat m_quat_from_array(const float *a);

static const fxm_quat QUAT_ID = {0, 0, 0, 1};
static const fxm_mat4 MAT4_ID = {{{1, 0, 0, 0}, {0, 1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1}}};
static const fxm_transform TRANSFORM_ID = {{0, 0, 0}, {0, 0, 0, 1}, {1, 1, 1}};
static const fxm_aabb AABB_EMPTY = {{INFINITY, INFINITY, INFINITY},
                                    {-INFINITY, -INFINITY, -INFINITY}};
static const fxm_sphere SPHERE_EMPTY = {{0, 0, 0}, -1};
static inline float m_mod(float a, float b) {
    float r = fmodf(a, b);
    return r < 0 ? r + b : r;
}
static inline float m_sign_raw(float value) {
    return isnan(value) ? value : value > 0 ? 1 : value < 0 ? -1 : value;
}
static inline float minor_det(fxm_mat4 m, size_t skip_row, size_t skip_col) {
    float a[3][3];
    size_t r = 0;
    for (size_t row = 0; row < 4; row++) {
        if (row == skip_row)
            continue;
        size_t c = 0;
        for (size_t col = 0; col < 4; col++) {
            if (col == skip_col)
                continue;
            a[r][c++] = m_mat4_at(m, row, col);
        }
        r++;
    }
    return a[0][0] * (a[1][1] * a[2][2] - a[1][2] * a[2][1]) -
           a[0][1] * (a[1][0] * a[2][2] - a[1][2] * a[2][0]) +
           a[0][2] * (a[1][0] * a[2][1] - a[1][1] * a[2][0]);
}
static inline fxm_quat nlerp_raw(fxm_quat a, fxm_quat b, float t) {
    return m_quat_norm((fxm_quat){m_scalar_lerp(a.x, b.x, t), m_scalar_lerp(a.y, b.y, t),
                                  m_scalar_lerp(a.z, b.z, t), m_scalar_lerp(a.w, b.w, t)});
}
static const float back_overshoot = 1.70158f, back_overshoot_in_out = 1.70158f * 1.525f;
static const float elastic_period = FXM_TAU / 3, elastic_period_in_out = FXM_TAU / 4.5f,
                   bounce_n = 7.5625f, bounce_d = 2.75f;
static inline fxm_vec2 m_vec2_init(float x, float y) { return (fxm_vec2){x, y}; }
static inline fxm_vec2 m_vec2_splat(float value) { return (fxm_vec2){value, value}; }
static inline fxm_float2 m_vec2_array(fxm_vec2 self) { return (fxm_float2){{self.x, self.y}}; }
static inline fxm_vec2 m_vec2_from_array(const float *a) { return (fxm_vec2){a[0], a[1]}; }
static inline fxm_vec2 m_vec2_add(fxm_vec2 a, fxm_vec2 b) {
    return (fxm_vec2){a.x + b.x, a.y + b.y};
}
static inline fxm_vec2 m_vec2_sub(fxm_vec2 a, fxm_vec2 b) {
    return (fxm_vec2){a.x - b.x, a.y - b.y};
}
static inline fxm_vec2 m_vec2_mul(fxm_vec2 a, fxm_vec2 b) {
    return (fxm_vec2){a.x * b.x, a.y * b.y};
}
static inline fxm_vec2 m_vec2_div(fxm_vec2 a, fxm_vec2 b) {
    return (fxm_vec2){a.x / b.x, a.y / b.y};
}
static inline fxm_vec2 m_vec2_scale(fxm_vec2 self, float s) {
    return (fxm_vec2){self.x * s, self.y * s};
}
static inline fxm_vec2 m_vec2_neg(fxm_vec2 self) { return (fxm_vec2){-self.x, -self.y}; }
static inline fxm_vec2 m_vec2_mul_add(fxm_vec2 a, fxm_vec2 b, float s) {
    return (fxm_vec2){fmaf(b.x, s, a.x), fmaf(b.y, s, a.y)};
}
static inline float m_vec2_dot(fxm_vec2 a, fxm_vec2 b) { return a.x * b.x + a.y * b.y; }
static inline float m_vec2_cross_z(fxm_vec2 a, fxm_vec2 b) { return a.x * b.y - a.y * b.x; }
static inline fxm_vec2 m_vec2_perp(fxm_vec2 self) { return (fxm_vec2){-self.y, self.x}; }
static inline float m_vec2_len_sq(fxm_vec2 self) { return m_vec2_dot(self, self); }
static inline float m_vec2_len(fxm_vec2 self) { return sqrtf(m_vec2_len_sq(self)); }
static inline float m_vec2_dist_sq(fxm_vec2 a, fxm_vec2 b) {
    return m_vec2_len_sq(m_vec2_sub(a, b));
}
static inline float m_vec2_dist(fxm_vec2 a, fxm_vec2 b) { return m_vec2_len(m_vec2_sub(a, b)); }
static inline fxm_vec2 m_vec2_norm(fxm_vec2 self) {
    fxm_vec2 out = {0};
    m_vec2_try_norm(&out, self);
    return out;
}
static inline int m_vec2_try_norm(fxm_vec2 *out, fxm_vec2 self) {
    float l = m_vec2_len(self);
    if (l == 0)
        return 0;
    *out = m_vec2_scale(self, 1.0f / l);
    return 1;
}
static inline fxm_vec2 m_vec2_clamp_len(fxm_vec2 self, float max_len) {
    float l = m_vec2_len(self);
    if (l <= max_len || l == 0)
        return self;
    return m_vec2_scale(self, max_len / l);
}
static inline fxm_vec2 m_vec2_min(fxm_vec2 a, fxm_vec2 b) {
    return (fxm_vec2){fminf(a.x, b.x), fminf(a.y, b.y)};
}
static inline fxm_vec2 m_vec2_max(fxm_vec2 a, fxm_vec2 b) {
    return (fxm_vec2){fmaxf(a.x, b.x), fmaxf(a.y, b.y)};
}
static inline fxm_vec2 m_vec2_clamp(fxm_vec2 self, fxm_vec2 low, fxm_vec2 high) {
    return m_vec2_min(m_vec2_max(self, low), high);
}
static inline fxm_vec2 m_vec2_abs(fxm_vec2 self) {
    return (fxm_vec2){fabsf(self.x), fabsf(self.y)};
}
static inline fxm_vec2 m_vec2_floor(fxm_vec2 self) {
    return (fxm_vec2){floorf(self.x), floorf(self.y)};
}
static inline fxm_vec2 m_vec2_ceil(fxm_vec2 self) {
    return (fxm_vec2){ceilf(self.x), ceilf(self.y)};
}
static inline fxm_vec2 m_vec2_round(fxm_vec2 self) {
    return (fxm_vec2){roundf(self.x), roundf(self.y)};
}
static inline float m_vec2_max_comp(fxm_vec2 self) { return fmaxf(self.x, self.y); }
static inline float m_vec2_min_comp(fxm_vec2 self) { return fminf(self.x, self.y); }
static inline fxm_vec2 m_vec2_lerp(fxm_vec2 a, fxm_vec2 b, float t) {
    return (fxm_vec2){a.x * (1 - t) + b.x * t, a.y * (1 - t) + b.y * t};
}
static inline fxm_vec2 m_vec2_reflect(fxm_vec2 self, fxm_vec2 normal) {
    return m_vec2_sub(self, m_vec2_scale(normal, 2 * m_vec2_dot(self, normal)));
}
static inline fxm_vec2 m_vec2_project(fxm_vec2 self, fxm_vec2 onto) {
    float d = m_vec2_len_sq(onto);
    if (d == 0)
        return (fxm_vec2){0};
    return m_vec2_scale(onto, m_vec2_dot(self, onto) / d);
}
static inline fxm_vec2 m_vec2_reject(fxm_vec2 self, fxm_vec2 from) {
    return m_vec2_sub(self, m_vec2_project(self, from));
}
static inline float m_vec2_angle_between(fxm_vec2 self, fxm_vec2 b) {
    float d = sqrtf(m_vec2_len_sq(self) * m_vec2_len_sq(b));
    if (d == 0)
        return 0;
    return acosf(m_scalar_clamp(m_vec2_dot(self, b) / d, -1, 1));
}
static inline float m_vec2_angle(fxm_vec2 self) { return atan2f(self.y, self.x); }
static inline fxm_vec2 m_vec2_from_angle(float radians) {
    return (fxm_vec2){cosf(radians), sinf(radians)};
}
static inline fxm_vec2 m_vec2_rotate(fxm_vec2 self, float radians) {
    float c = cosf(radians), s = sinf(radians);
    return (fxm_vec2){self.x * c - self.y * s, self.x * s + self.y * c};
}
static inline fxm_vec2 m_vec2_move_towards(fxm_vec2 self, fxm_vec2 target, float max_delta) {
    fxm_vec2 delta = m_vec2_sub(target, self);
    float l = m_vec2_len(delta);
    if (l <= max_delta || l == 0)
        return target;
    return m_vec2_add(self, m_vec2_scale(delta, max_delta / l));
}
static inline int32_t m_vec2_eql(fxm_vec2 a, fxm_vec2 b) { return a.x == b.x && a.y == b.y; }
static inline int32_t m_vec2_approx_eql(fxm_vec2 a, fxm_vec2 b) {
    return m_scalar_approx(a.x, b.x) && m_scalar_approx(a.y, b.y);
}
static inline int32_t m_vec2_is_finite(fxm_vec2 self) {
    return isfinite(self.x) && isfinite(self.y);
}
static inline fxm_vec3 m_vec2_vec3(fxm_vec2 self, float z) { return (fxm_vec3){self.x, self.y, z}; }
static inline fxm_vec4 m_vec2_vec4(fxm_vec2 self, float z, float w) {
    return (fxm_vec4){self.x, self.y, z, w};
}
static inline fxm_vec3 m_vec3_init(float x, float y, float z) { return (fxm_vec3){x, y, z}; }
static inline fxm_vec3 m_vec3_splat(float value) { return (fxm_vec3){value, value, value}; }
static inline fxm_float3 m_vec3_array(fxm_vec3 self) {
    return (fxm_float3){{self.x, self.y, self.z}};
}
static inline fxm_vec3 m_vec3_from_array(const float *a) { return (fxm_vec3){a[0], a[1], a[2]}; }
static inline fxm_vec3 m_vec3_add(fxm_vec3 a, fxm_vec3 b) {
    return (fxm_vec3){a.x + b.x, a.y + b.y, a.z + b.z};
}
static inline fxm_vec3 m_vec3_sub(fxm_vec3 a, fxm_vec3 b) {
    return (fxm_vec3){a.x - b.x, a.y - b.y, a.z - b.z};
}
static inline fxm_vec3 m_vec3_mul(fxm_vec3 a, fxm_vec3 b) {
    return (fxm_vec3){a.x * b.x, a.y * b.y, a.z * b.z};
}
static inline fxm_vec3 m_vec3_div(fxm_vec3 a, fxm_vec3 b) {
    return (fxm_vec3){a.x / b.x, a.y / b.y, a.z / b.z};
}
static inline fxm_vec3 m_vec3_scale(fxm_vec3 self, float s) {
    return (fxm_vec3){self.x * s, self.y * s, self.z * s};
}
static inline fxm_vec3 m_vec3_neg(fxm_vec3 self) { return (fxm_vec3){-self.x, -self.y, -self.z}; }
static inline fxm_vec3 m_vec3_mul_add(fxm_vec3 a, fxm_vec3 b, float s) {
    return (fxm_vec3){fmaf(b.x, s, a.x), fmaf(b.y, s, a.y), fmaf(b.z, s, a.z)};
}
static inline float m_vec3_dot(fxm_vec3 a, fxm_vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static inline fxm_vec3 m_vec3_cross(fxm_vec3 a, fxm_vec3 b) {
    return (fxm_vec3){a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x};
}
static inline float m_vec3_len_sq(fxm_vec3 self) { return m_vec3_dot(self, self); }
static inline float m_vec3_len(fxm_vec3 self) { return sqrtf(m_vec3_len_sq(self)); }
static inline float m_vec3_dist_sq(fxm_vec3 a, fxm_vec3 b) {
    return m_vec3_len_sq(m_vec3_sub(a, b));
}
static inline float m_vec3_dist(fxm_vec3 a, fxm_vec3 b) { return m_vec3_len(m_vec3_sub(a, b)); }
static inline fxm_vec3 m_vec3_norm(fxm_vec3 self) {
    fxm_vec3 out = {0};
    m_vec3_try_norm(&out, self);
    return out;
}
static inline int m_vec3_try_norm(fxm_vec3 *out, fxm_vec3 self) {
    float l = m_vec3_len(self);
    if (l == 0)
        return 0;
    *out = m_vec3_scale(self, 1.0f / l);
    return 1;
}
static inline fxm_vec3 m_vec3_clamp_len(fxm_vec3 self, float max_len) {
    float l = m_vec3_len(self);
    if (l <= max_len || l == 0)
        return self;
    return m_vec3_scale(self, max_len / l);
}
static inline fxm_vec3 m_vec3_min(fxm_vec3 a, fxm_vec3 b) {
    return (fxm_vec3){fminf(a.x, b.x), fminf(a.y, b.y), fminf(a.z, b.z)};
}
static inline fxm_vec3 m_vec3_max(fxm_vec3 a, fxm_vec3 b) {
    return (fxm_vec3){fmaxf(a.x, b.x), fmaxf(a.y, b.y), fmaxf(a.z, b.z)};
}
static inline fxm_vec3 m_vec3_clamp(fxm_vec3 self, fxm_vec3 low, fxm_vec3 high) {
    return m_vec3_min(m_vec3_max(self, low), high);
}
static inline fxm_vec3 m_vec3_abs(fxm_vec3 self) {
    return (fxm_vec3){fabsf(self.x), fabsf(self.y), fabsf(self.z)};
}
static inline fxm_vec3 m_vec3_floor(fxm_vec3 self) {
    return (fxm_vec3){floorf(self.x), floorf(self.y), floorf(self.z)};
}
static inline fxm_vec3 m_vec3_ceil(fxm_vec3 self) {
    return (fxm_vec3){ceilf(self.x), ceilf(self.y), ceilf(self.z)};
}
static inline fxm_vec3 m_vec3_round(fxm_vec3 self) {
    return (fxm_vec3){roundf(self.x), roundf(self.y), roundf(self.z)};
}
static inline float m_vec3_max_comp(fxm_vec3 self) { return fmaxf(self.x, fmaxf(self.y, self.z)); }
static inline float m_vec3_min_comp(fxm_vec3 self) { return fminf(self.x, fminf(self.y, self.z)); }
static inline fxm_vec3 m_vec3_lerp(fxm_vec3 a, fxm_vec3 b, float t) {
    return (fxm_vec3){a.x * (1 - t) + b.x * t, a.y * (1 - t) + b.y * t, a.z * (1 - t) + b.z * t};
}
static inline fxm_vec3 m_vec3_reflect(fxm_vec3 self, fxm_vec3 normal) {
    return m_vec3_sub(self, m_vec3_scale(normal, 2 * m_vec3_dot(self, normal)));
}
static inline fxm_vec3 m_vec3_project(fxm_vec3 self, fxm_vec3 onto) {
    float d = m_vec3_len_sq(onto);
    if (d == 0)
        return (fxm_vec3){0};
    return m_vec3_scale(onto, m_vec3_dot(self, onto) / d);
}
static inline fxm_vec3 m_vec3_reject(fxm_vec3 self, fxm_vec3 from) {
    return m_vec3_sub(self, m_vec3_project(self, from));
}
static inline float m_vec3_angle_between(fxm_vec3 self, fxm_vec3 b) {
    float d = sqrtf(m_vec3_len_sq(self) * m_vec3_len_sq(b));
    if (d == 0)
        return 0;
    return acosf(m_scalar_clamp(m_vec3_dot(self, b) / d, -1, 1));
}
static inline fxm_vec3 m_vec3_move_towards(fxm_vec3 self, fxm_vec3 target, float max_delta) {
    fxm_vec3 delta = m_vec3_sub(target, self);
    float l = m_vec3_len(delta);
    if (l <= max_delta || l == 0)
        return target;
    return m_vec3_add(self, m_vec3_scale(delta, max_delta / l));
}
static inline fxm_vec3 m_vec3_any_perp(fxm_vec3 self) {
    fxm_vec3 a = m_vec3_abs(self);
    fxm_vec3 axis = a.x <= a.y && a.x <= a.z ? (fxm_vec3){1, 0, 0}
                    : a.y <= a.z             ? (fxm_vec3){0, 1, 0}
                                             : (fxm_vec3){0, 0, 1};
    return m_vec3_norm(m_vec3_cross(self, axis));
}
static inline int32_t m_vec3_eql(fxm_vec3 a, fxm_vec3 b) {
    return a.x == b.x && a.y == b.y && a.z == b.z;
}
static inline int32_t m_vec3_approx_eql(fxm_vec3 a, fxm_vec3 b) {
    return m_scalar_approx(a.x, b.x) && m_scalar_approx(a.y, b.y) && m_scalar_approx(a.z, b.z);
}
static inline int32_t m_vec3_is_finite(fxm_vec3 self) {
    return isfinite(self.x) && isfinite(self.y) && isfinite(self.z);
}
static inline fxm_vec2 m_vec3_xy(fxm_vec3 self) { return (fxm_vec2){self.x, self.y}; }
static inline fxm_vec4 m_vec3_vec4(fxm_vec3 self, float w) {
    return (fxm_vec4){self.x, self.y, self.z, w};
}
static inline fxm_vec4 m_vec3_point(fxm_vec3 self) { return (fxm_vec4){self.x, self.y, self.z, 1}; }
static inline fxm_vec4 m_vec3_direction(fxm_vec3 self) {
    return (fxm_vec4){self.x, self.y, self.z, 0};
}
static inline fxm_vec4 m_vec4_init(float x, float y, float z, float w) {
    return (fxm_vec4){x, y, z, w};
}
static inline fxm_vec4 m_vec4_splat(float value) { return (fxm_vec4){value, value, value, value}; }
static inline fxm_float4 m_vec4_array(fxm_vec4 self) {
    return (fxm_float4){{self.x, self.y, self.z, self.w}};
}
static inline fxm_vec4 m_vec4_from_array(const float *a) {
    return (fxm_vec4){a[0], a[1], a[2], a[3]};
}
static inline fxm_vec4 m_vec4_add(fxm_vec4 a, fxm_vec4 b) {
    return (fxm_vec4){a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w};
}
static inline fxm_vec4 m_vec4_sub(fxm_vec4 a, fxm_vec4 b) {
    return (fxm_vec4){a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w};
}
static inline fxm_vec4 m_vec4_mul(fxm_vec4 a, fxm_vec4 b) {
    return (fxm_vec4){a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w};
}
static inline fxm_vec4 m_vec4_div(fxm_vec4 a, fxm_vec4 b) {
    return (fxm_vec4){a.x / b.x, a.y / b.y, a.z / b.z, a.w / b.w};
}
static inline fxm_vec4 m_vec4_scale(fxm_vec4 self, float s) {
    return (fxm_vec4){self.x * s, self.y * s, self.z * s, self.w * s};
}
static inline fxm_vec4 m_vec4_neg(fxm_vec4 self) {
    return (fxm_vec4){-self.x, -self.y, -self.z, -self.w};
}
static inline fxm_vec4 m_vec4_mul_add(fxm_vec4 a, fxm_vec4 b, float s) {
    return (fxm_vec4){fmaf(b.x, s, a.x), fmaf(b.y, s, a.y), fmaf(b.z, s, a.z), fmaf(b.w, s, a.w)};
}
static inline float m_vec4_dot(fxm_vec4 a, fxm_vec4 b) {
    return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
}
static inline float m_vec4_len_sq(fxm_vec4 self) { return m_vec4_dot(self, self); }
static inline float m_vec4_len(fxm_vec4 self) { return sqrtf(m_vec4_len_sq(self)); }
static inline float m_vec4_dist_sq(fxm_vec4 a, fxm_vec4 b) {
    return m_vec4_len_sq(m_vec4_sub(a, b));
}
static inline float m_vec4_dist(fxm_vec4 a, fxm_vec4 b) { return m_vec4_len(m_vec4_sub(a, b)); }
static inline fxm_vec4 m_vec4_norm(fxm_vec4 self) {
    fxm_vec4 out = {0};
    m_vec4_try_norm(&out, self);
    return out;
}
static inline int m_vec4_try_norm(fxm_vec4 *out, fxm_vec4 self) {
    float l = m_vec4_len(self);
    if (l == 0)
        return 0;
    *out = m_vec4_scale(self, 1.0f / l);
    return 1;
}
static inline fxm_vec4 m_vec4_min(fxm_vec4 a, fxm_vec4 b) {
    return (fxm_vec4){fminf(a.x, b.x), fminf(a.y, b.y), fminf(a.z, b.z), fminf(a.w, b.w)};
}
static inline fxm_vec4 m_vec4_max(fxm_vec4 a, fxm_vec4 b) {
    return (fxm_vec4){fmaxf(a.x, b.x), fmaxf(a.y, b.y), fmaxf(a.z, b.z), fmaxf(a.w, b.w)};
}
static inline fxm_vec4 m_vec4_clamp(fxm_vec4 self, fxm_vec4 low, fxm_vec4 high) {
    return m_vec4_min(m_vec4_max(self, low), high);
}
static inline fxm_vec4 m_vec4_abs(fxm_vec4 self) {
    return (fxm_vec4){fabsf(self.x), fabsf(self.y), fabsf(self.z), fabsf(self.w)};
}
static inline fxm_vec4 m_vec4_floor(fxm_vec4 self) {
    return (fxm_vec4){floorf(self.x), floorf(self.y), floorf(self.z), floorf(self.w)};
}
static inline fxm_vec4 m_vec4_ceil(fxm_vec4 self) {
    return (fxm_vec4){ceilf(self.x), ceilf(self.y), ceilf(self.z), ceilf(self.w)};
}
static inline fxm_vec4 m_vec4_round(fxm_vec4 self) {
    return (fxm_vec4){roundf(self.x), roundf(self.y), roundf(self.z), roundf(self.w)};
}
static inline float m_vec4_max_comp(fxm_vec4 self) {
    return fmaxf(self.x, fmaxf(self.y, fmaxf(self.z, self.w)));
}
static inline float m_vec4_min_comp(fxm_vec4 self) {
    return fminf(self.x, fminf(self.y, fminf(self.z, self.w)));
}
static inline fxm_vec4 m_vec4_lerp(fxm_vec4 a, fxm_vec4 b, float t) {
    return (fxm_vec4){a.x * (1 - t) + b.x * t, a.y * (1 - t) + b.y * t, a.z * (1 - t) + b.z * t,
                      a.w * (1 - t) + b.w * t};
}
static inline int32_t m_vec4_eql(fxm_vec4 a, fxm_vec4 b) {
    return a.x == b.x && a.y == b.y && a.z == b.z && a.w == b.w;
}
static inline int32_t m_vec4_approx_eql(fxm_vec4 a, fxm_vec4 b) {
    return m_scalar_approx(a.x, b.x) && m_scalar_approx(a.y, b.y) && m_scalar_approx(a.z, b.z) &&
           m_scalar_approx(a.w, b.w);
}
static inline int32_t m_vec4_is_finite(fxm_vec4 self) {
    return isfinite(self.x) && isfinite(self.y) && isfinite(self.z) && isfinite(self.w);
}
static inline fxm_vec2 m_vec4_xy(fxm_vec4 self) { return (fxm_vec2){self.x, self.y}; }
static inline fxm_vec3 m_vec4_xyz(fxm_vec4 self) { return (fxm_vec3){self.x, self.y, self.z}; }
static inline int m_vec4_perspective_divide(fxm_vec3 *out, fxm_vec4 self) {
    if (self.w == 0)
        return 0;
    float inv = 1.0f / self.w;
    *out = (fxm_vec3){self.x * inv, self.y * inv, self.z * inv};
    return 1;
}
static inline fxm_vec2 m_vec_vec2(float x, float y) { return m_vec2_init(x, y); }
static inline fxm_vec3 m_vec_vec3(float x, float y, float z) { return m_vec3_init(x, y, z); }
static inline fxm_vec4 m_vec_vec4(float x, float y, float z, float w) {
    return m_vec4_init(x, y, z, w);
}
static inline float m_scalar_radians(float degrees_value) { return FXM_RADIANS(degrees_value); }
static inline float m_scalar_degrees(float radians_value) { return FXM_DEGREES(radians_value); }
static inline float m_scalar_turns(float turns_value) { return FXM_TURNS(turns_value); }
static inline float m_scalar_wrap_angle(float value) {
    float wrapped = m_mod(value + FXM_PI, FXM_TAU);
    return (wrapped < 0 ? wrapped + FXM_TAU : wrapped) - FXM_PI;
}
static inline float m_scalar_angle_delta(float from, float to) {
    return m_scalar_wrap_angle(to - from);
}
static inline float m_scalar_lerp_angle(float from, float to, float t) {
    return m_scalar_wrap_angle(from + m_scalar_angle_delta(from, to) * t);
}
static inline float m_scalar_clamp(float value, float low, float high) {
    return fminf(fmaxf(value, low), high);
}
static inline float m_scalar_saturate(float value) { return m_scalar_clamp(value, 0, 1); }
static inline float m_scalar_lerp(float a, float b, float t) { return a * (1 - t) + b * t; }
static inline float m_scalar_unlerp(float a, float b, float value) {
    float span = b - a;
    return (span == 0) ? (0) : ((value - a) / span);
}
static inline float m_scalar_remap(float value, float in_low, float in_high, float out_low,
                                   float out_high) {
    return m_scalar_lerp(out_low, out_high, m_scalar_unlerp(in_low, in_high, value));
}
static inline float m_scalar_step(float edge, float value) { return (value < edge) ? (0) : (1); }
static inline float m_scalar_smoothstep(float low, float high, float value) {
    float t = m_scalar_saturate(m_scalar_unlerp(low, high, value));
    return t * t * (3 - 2 * t);
}
static inline float m_scalar_smootherstep(float low, float high, float value) {
    float t = m_scalar_saturate(m_scalar_unlerp(low, high, value));
    return t * t * t * (t * (t * 6 - 15) + 10);
}
static inline float m_scalar_move_towards(float value, float target, float max_delta) {
    float delta = target - value;
    if (fabsf(delta) <= max_delta)
        return target;
    return value + m_sign_raw(delta) * max_delta;
}
static inline float m_scalar_damp(float current, float target, float half_life, float dt) {
    if (half_life <= 0)
        return target;
    return m_scalar_lerp(target, current, exp2f(-dt / half_life));
}
static inline int32_t m_scalar_approx_eql(float a, float b, float tolerance) {
    if (a == b)
        return 1;
    float diff = fabsf(a - b);
    if (diff <= tolerance)
        return 1;
    return diff <= tolerance * fmaxf(fabsf(a), fabsf(b));
}
static inline int32_t m_scalar_approx(float a, float b) { return m_scalar_approx_eql(a, b, 1e-5f); }
static inline float m_scalar_sign(float value) {
    if (value > 0)
        return 1;
    if (value < 0)
        return -1;
    return 0;
}
static inline fxm_clip m_clip_reversed(fxm_clip self) {
    self.reverse_z = 1;
    return self;
}
static inline fxm_depth_range m_clip_depth_range(fxm_clip self) {
    float low = self.depth == FXM_NEG_ONE_TO_ONE ? -1 : 0;
    return self.reverse_z ? (fxm_depth_range){1, low} : (fxm_depth_range){low, 1};
}
static inline fxm_mat4 m_projection_perspective(fxm_perspective opts) {
    float near = opts.clip.reverse_z ? opts.far : opts.near,
          far = opts.clip.reverse_z ? opts.near : opts.far;
    float f = 1.0f / tanf(opts.fov_y * 0.5f), x = f / opts.aspect;
    fxm_vec4 depth, w;
    if (opts.handedness == FXM_RIGHT) {
        depth = opts.clip.depth == FXM_NEG_ONE_TO_ONE
                    ? (fxm_vec4){0, 0, (far + near) / (near - far), 2 * far * near / (near - far)}
                    : (fxm_vec4){0, 0, far / (near - far), far * near / (near - far)};
        w = (fxm_vec4){0, 0, -1, 0};
    } else {
        depth = opts.clip.depth == FXM_NEG_ONE_TO_ONE
                    ? (fxm_vec4){0, 0, (far + near) / (far - near), -2 * far * near / (far - near)}
                    : (fxm_vec4){0, 0, far / (far - near), -far * near / (far - near)};
        w = (fxm_vec4){0, 0, 1, 0};
    }
    fxm_mat4 m = m_mat4_from_rows((fxm_vec4){x, 0, 0, 0}, (fxm_vec4){0, f, 0, 0}, depth, w);
    if (opts.clip.flip_y)
        for (size_t i = 0; i < 4; i++)
            m.cols[i].y = -m.cols[i].y;
    return m;
}
static inline fxm_mat4 m_projection_infinite_perspective(fxm_infinite_perspective opts) {
    float f = 1.0f / tanf(opts.fov_y * 0.5f), x = f / opts.aspect, near = opts.near,
          sign = opts.handedness == FXM_RIGHT ? -1 : 1;
    fxm_vec4 depth = opts.clip.reverse_z
                         ? (opts.clip.depth == FXM_ZERO_TO_ONE ? (fxm_vec4){0, 0, 0, near}
                                                               : (fxm_vec4){0, 0, -sign, 2 * near})
                         : (opts.clip.depth == FXM_ZERO_TO_ONE ? (fxm_vec4){0, 0, sign, -near}
                                                               : (fxm_vec4){0, 0, sign, -2 * near});
    fxm_mat4 m = m_mat4_from_rows((fxm_vec4){x, 0, 0, 0}, (fxm_vec4){0, f, 0, 0}, depth,
                                  (fxm_vec4){0, 0, sign, 0});
    if (opts.clip.flip_y)
        for (size_t i = 0; i < 4; i++)
            m.cols[i].y = -m.cols[i].y;
    return m;
}
static inline fxm_mat4 m_projection_frustum(fxm_frustum_options opts) {
    float near = opts.clip.reverse_z ? opts.far : opts.near,
          far = opts.clip.reverse_z ? opts.near : opts.far, rl = opts.right - opts.left,
          tb = opts.top - opts.bottom, fnr = far - near, x = 2 * opts.near / rl,
          y = 2 * opts.near / tb, a = (opts.right + opts.left) / rl,
          b = (opts.top + opts.bottom) / tb;
    float sign = opts.handedness == FXM_RIGHT ? -1 : 1;
    fxm_vec4 depth = opts.clip.depth == FXM_NEG_ONE_TO_ONE
                         ? (fxm_vec4){0, 0, sign * (far + near) / fnr, -2 * far * near / fnr}
                         : (fxm_vec4){0, 0, sign * far / fnr, -far * near / fnr};
    fxm_mat4 m = m_mat4_from_rows((fxm_vec4){x, 0, -sign * a, 0}, (fxm_vec4){0, y, -sign * b, 0},
                                  depth, (fxm_vec4){0, 0, sign, 0});
    if (opts.clip.flip_y)
        for (size_t i = 0; i < 4; i++)
            m.cols[i].y = -m.cols[i].y;
    return m;
}
static inline fxm_mat4 m_projection_orthographic(fxm_orthographic opts) {
    float near = opts.clip.reverse_z ? opts.far : opts.near,
          far = opts.clip.reverse_z ? opts.near : opts.far, rl = opts.right - opts.left,
          tb = opts.top - opts.bottom, fnr = far - near, tx = -(opts.right + opts.left) / rl,
          ty = -(opts.top + opts.bottom) / tb;
    float sign = opts.handedness == FXM_RIGHT ? -1 : 1;
    fxm_vec4 depth = opts.clip.depth == FXM_NEG_ONE_TO_ONE
                         ? (fxm_vec4){0, 0, sign * 2 / fnr, -(far + near) / fnr}
                         : (fxm_vec4){0, 0, sign / fnr, -near / fnr};
    fxm_mat4 m = m_mat4_from_rows((fxm_vec4){2 / rl, 0, 0, tx}, (fxm_vec4){0, 2 / tb, 0, ty}, depth,
                                  (fxm_vec4){0, 0, 0, 1});
    if (opts.clip.flip_y)
        for (size_t i = 0; i < 4; i++)
            m.cols[i].y = -m.cols[i].y;
    return m;
}
static inline fxm_mat4 m_projection_screen(float width, float height, fxm_clip clip) {
    fxm_orthographic opts = {0, width, height, 0, -1, 1, clip, FXM_RIGHT};
    return m_projection_orthographic(opts);
}
static inline fxm_mat4 m_projection_look_at(fxm_vec3 eye, fxm_vec3 target, fxm_vec3 up,
                                            uint32_t handedness) {
    return m_projection_look_towards(eye, m_vec3_sub(target, eye), up, handedness);
}
static inline fxm_mat4 m_projection_look_towards(fxm_vec3 eye, fxm_vec3 direction, fxm_vec3 up,
                                                 uint32_t handedness) {
    fxm_vec3 f = m_vec3_norm(direction),
             s = handedness == FXM_RIGHT ? m_vec3_norm(m_vec3_cross(f, up))
                                         : m_vec3_norm(m_vec3_cross(up, f)),
             u = handedness == FXM_RIGHT ? m_vec3_cross(s, f) : m_vec3_cross(f, s),
             fwd = handedness == FXM_RIGHT ? m_vec3_neg(f) : f;
    return m_mat4_from_rows(m_vec3_vec4(s, -m_vec3_dot(s, eye)),
                            m_vec3_vec4(u, -m_vec3_dot(u, eye)),
                            m_vec3_vec4(fwd, -m_vec3_dot(fwd, eye)), (fxm_vec4){0, 0, 0, 1});
}
static inline int m_projection_unproject(fxm_vec3 *out, fxm_mat4 inverse_view_proj, fxm_vec3 ndc) {
    return m_mat4_project(out, inverse_view_proj, ndc);
}
static inline fxm_vec2 m_projection_pixel_to_ndc(fxm_vec2 pixel, float width, float height,
                                                 fxm_clip clip) {
    float x = 2 * pixel.x / width - 1;
    float y = 1 - 2 * pixel.y / height;
    return (fxm_vec2){x, clip.flip_y ? -y : y};
}
static inline fxm_mat2 m_mat2_from_cols(fxm_vec2 c0, fxm_vec2 c1) { return (fxm_mat2){{c0, c1}}; }
static inline fxm_mat2 m_mat2_from_rows(fxm_vec2 r0, fxm_vec2 r1) {
    return (fxm_mat2){{(fxm_vec2){r0.x, r1.x}, (fxm_vec2){r0.y, r1.y}}};
}
static inline float m_mat2_at(fxm_mat2 self, size_t row_index, size_t col) {
    float a[4];
    memcpy(a, &self, sizeof(a));
    return a[col * 2 + row_index];
}
static inline fxm_vec2 m_mat2_row(fxm_mat2 self, size_t i) {
    return (fxm_vec2){m_mat2_at(self, i, 0), m_mat2_at(self, i, 1)};
}
static inline fxm_mat2 m_mat2_from_angle(float radians) {
    float c = cosf(radians), s = sinf(radians);
    return (fxm_mat2){{{c, s}, {-s, c}}};
}
static inline fxm_mat2 m_mat2_from_scale(fxm_vec2 s) {
    return (fxm_mat2){{(fxm_vec2){s.x, 0}, (fxm_vec2){0, s.y}}};
}
static inline fxm_mat2 m_mat2_mul(fxm_mat2 a, fxm_mat2 b) {
    return (fxm_mat2){{m_mat2_mul_vec2(a, b.cols[0]), m_mat2_mul_vec2(a, b.cols[1])}};
}
static inline fxm_vec2 m_mat2_mul_vec2(fxm_mat2 self, fxm_vec2 v) {
    return m_vec2_add(m_vec2_scale(self.cols[0], v.x), m_vec2_scale(self.cols[1], v.y));
}
static inline fxm_mat2 m_mat2_scale(fxm_mat2 self, float s) {
    return (fxm_mat2){{m_vec2_scale(self.cols[0], s), m_vec2_scale(self.cols[1], s)}};
}
static inline fxm_mat2 m_mat2_transpose(fxm_mat2 self) {
    return m_mat2_from_rows(self.cols[0], self.cols[1]);
}
static inline float m_mat2_det(fxm_mat2 self) {
    return m_mat2_at(self, 0, 0) * m_mat2_at(self, 1, 1) -
           m_mat2_at(self, 0, 1) * m_mat2_at(self, 1, 0);
}
static inline int m_mat2_inverse(fxm_mat2 *out, fxm_mat2 self) {
    float d = m_mat2_det(self);
    if (d == 0)
        return 0;
    float inv = 1.0f / d;
    *out = (fxm_mat2){{{m_mat2_at(self, 1, 1) * inv, -m_mat2_at(self, 1, 0) * inv},
                       {-m_mat2_at(self, 0, 1) * inv, m_mat2_at(self, 0, 0) * inv}}};
    return 1;
}
static inline int32_t m_mat2_eql(fxm_mat2 a, fxm_mat2 b) {
    return m_vec2_eql(a.cols[0], b.cols[0]) && m_vec2_eql(a.cols[1], b.cols[1]);
}
static inline int32_t m_mat2_approx_eql(fxm_mat2 a, fxm_mat2 b) {
    return m_vec2_approx_eql(a.cols[0], b.cols[0]) && m_vec2_approx_eql(a.cols[1], b.cols[1]);
}
static inline fxm_mat3 m_mat3_from_cols(fxm_vec3 c0, fxm_vec3 c1, fxm_vec3 c2) {
    return (fxm_mat3){{c0, c1, c2}};
}
static inline fxm_mat3 m_mat3_from_rows(fxm_vec3 r0, fxm_vec3 r1, fxm_vec3 r2) {
    return (fxm_mat3){
        {(fxm_vec3){r0.x, r1.x, r2.x}, (fxm_vec3){r0.y, r1.y, r2.y}, (fxm_vec3){r0.z, r1.z, r2.z}}};
}
static inline float m_mat3_at(fxm_mat3 self, size_t row_index, size_t col) {
    float a[9];
    memcpy(a, &self, sizeof(a));
    return a[col * 3 + row_index];
}
static inline fxm_vec3 m_mat3_row(fxm_mat3 self, size_t i) {
    return (fxm_vec3){m_mat3_at(self, i, 0), m_mat3_at(self, i, 1), m_mat3_at(self, i, 2)};
}
static inline fxm_mat3 m_mat3_from_scale(fxm_vec3 s) {
    return (fxm_mat3){{(fxm_vec3){s.x, 0, 0}, (fxm_vec3){0, s.y, 0}, (fxm_vec3){0, 0, s.z}}};
}
static inline fxm_mat3 m_mat3_from_quat(fxm_quat q) {
    fxm_quat n = m_quat_norm(q);
    float x = n.x, y = n.y, z = n.z, w = n.w;
    float xx = x * x, yy = y * y, zz = z * z, xy = x * y, xz = x * z, yz = y * z, wx = w * x,
          wy = w * y, wz = w * z;
    return (fxm_mat3){{{1 - 2 * (yy + zz), 2 * (xy + wz), 2 * (xz - wy)},
                       {2 * (xy - wz), 1 - 2 * (xx + zz), 2 * (yz + wx)},
                       {2 * (xz + wy), 2 * (yz - wx), 1 - 2 * (xx + yy)}}};
}
static inline fxm_mat3 m_mat3_from_axis_angle(fxm_vec3 axis, float radians) {
    return m_mat3_from_quat(m_quat_from_axis_angle(axis, radians));
}
static inline fxm_mat3 m_mat3_mul(fxm_mat3 a, fxm_mat3 b) {
    return (fxm_mat3){{m_mat3_mul_vec3(a, b.cols[0]), m_mat3_mul_vec3(a, b.cols[1]),
                       m_mat3_mul_vec3(a, b.cols[2])}};
}
static inline fxm_vec3 m_mat3_mul_vec3(fxm_mat3 self, fxm_vec3 v) {
    return m_vec3_add(m_vec3_add(m_vec3_scale(self.cols[0], v.x), m_vec3_scale(self.cols[1], v.y)),
                      m_vec3_scale(self.cols[2], v.z));
}
static inline fxm_mat3 m_mat3_scale(fxm_mat3 self, float s) {
    return (fxm_mat3){{m_vec3_scale(self.cols[0], s), m_vec3_scale(self.cols[1], s),
                       m_vec3_scale(self.cols[2], s)}};
}
static inline fxm_mat3 m_mat3_transpose(fxm_mat3 self) {
    return m_mat3_from_rows(self.cols[0], self.cols[1], self.cols[2]);
}
static inline float m_mat3_det(fxm_mat3 self) {
    return m_vec3_dot(self.cols[0], m_vec3_cross(self.cols[1], self.cols[2]));
}
static inline int m_mat3_inverse(fxm_mat3 *out, fxm_mat3 self) {
    fxm_vec3 r0 = m_vec3_cross(self.cols[1], self.cols[2]),
             r1 = m_vec3_cross(self.cols[2], self.cols[0]),
             r2 = m_vec3_cross(self.cols[0], self.cols[1]);
    float d = m_vec3_dot(self.cols[0], r0);
    if (d == 0)
        return 0;
    float inv = 1.0f / d;
    *out = m_mat3_from_rows(m_vec3_scale(r0, inv), m_vec3_scale(r1, inv), m_vec3_scale(r2, inv));
    return 1;
}
static inline int m_mat3_normal_matrix(fxm_mat3 *out, fxm_mat3 self) {
    fxm_mat3 inv;
    if (!m_mat3_inverse(&inv, self))
        return 0;
    *out = m_mat3_transpose(inv);
    return 1;
}
static inline fxm_mat4 m_mat3_mat4(fxm_mat3 self) {
    return (fxm_mat4){{m_vec3_vec4(self.cols[0], 0),
                       m_vec3_vec4(self.cols[1], 0),
                       m_vec3_vec4(self.cols[2], 0),
                       {0, 0, 0, 1}}};
}
static inline int32_t m_mat3_eql(fxm_mat3 a, fxm_mat3 b) {
    return m_vec3_eql(a.cols[0], b.cols[0]) && m_vec3_eql(a.cols[1], b.cols[1]) &&
           m_vec3_eql(a.cols[2], b.cols[2]);
}
static inline int32_t m_mat3_approx_eql(fxm_mat3 a, fxm_mat3 b) {
    return m_vec3_approx_eql(a.cols[0], b.cols[0]) && m_vec3_approx_eql(a.cols[1], b.cols[1]) &&
           m_vec3_approx_eql(a.cols[2], b.cols[2]);
}
static inline fxm_mat4 m_mat4_from_cols(fxm_vec4 c0, fxm_vec4 c1, fxm_vec4 c2, fxm_vec4 c3) {
    return (fxm_mat4){{c0, c1, c2, c3}};
}
static inline fxm_mat4 m_mat4_from_rows(fxm_vec4 r0, fxm_vec4 r1, fxm_vec4 r2, fxm_vec4 r3) {
    return (fxm_mat4){{(fxm_vec4){r0.x, r1.x, r2.x, r3.x}, (fxm_vec4){r0.y, r1.y, r2.y, r3.y},
                       (fxm_vec4){r0.z, r1.z, r2.z, r3.z}, (fxm_vec4){r0.w, r1.w, r2.w, r3.w}}};
}
static inline float m_mat4_at(fxm_mat4 self, size_t row_index, size_t col) {
    float a[16];
    memcpy(a, &self, sizeof(a));
    return a[col * 4 + row_index];
}
static inline fxm_vec4 m_mat4_row(fxm_mat4 self, size_t i) {
    return (fxm_vec4){m_mat4_at(self, i, 0), m_mat4_at(self, i, 1), m_mat4_at(self, i, 2),
                      m_mat4_at(self, i, 3)};
}
static inline fxm_mat4 m_mat4_from_translation(fxm_vec3 t) {
    fxm_mat4 m = MAT4_ID;
    m.cols[3] = m_vec3_point(t);
    return m;
}
static inline fxm_mat4 m_mat4_from_scale(fxm_vec3 s) {
    return (fxm_mat4){{(fxm_vec4){s.x, 0, 0, 0}, (fxm_vec4){0, s.y, 0, 0}, (fxm_vec4){0, 0, s.z, 0},
                       (fxm_vec4){0, 0, 0, 1}}};
}
static inline fxm_mat4 m_mat4_from_quat(fxm_quat q) { return m_mat3_mat4(m_mat3_from_quat(q)); }
static inline fxm_mat4 m_mat4_from_axis_angle(fxm_vec3 axis, float radians) {
    return m_mat4_from_quat(m_quat_from_axis_angle(axis, radians));
}
static inline fxm_mat4 m_mat4_from_trs(fxm_vec3 position, fxm_quat rotation, fxm_vec3 s) {
    fxm_mat3 r = m_mat3_from_quat(rotation);
    return (fxm_mat4){{m_vec3_vec4(m_vec3_scale(r.cols[0], s.x), 0),
                       m_vec3_vec4(m_vec3_scale(r.cols[1], s.y), 0),
                       m_vec3_vec4(m_vec3_scale(r.cols[2], s.z), 0), m_vec3_point(position)}};
}
static inline fxm_mat4 m_mat4_mul(fxm_mat4 a, fxm_mat4 b) {
    return (fxm_mat4){{m_mat4_mul_vec4(a, b.cols[0]), m_mat4_mul_vec4(a, b.cols[1]),
                       m_mat4_mul_vec4(a, b.cols[2]), m_mat4_mul_vec4(a, b.cols[3])}};
}
static inline fxm_vec4 m_mat4_mul_vec4(fxm_mat4 self, fxm_vec4 v) {
    return m_vec4_add(
        m_vec4_add(m_vec4_add(m_vec4_scale(self.cols[0], v.x), m_vec4_scale(self.cols[1], v.y)),
                   m_vec4_scale(self.cols[2], v.z)),
        m_vec4_scale(self.cols[3], v.w));
}
static inline fxm_vec3 m_mat4_mul_point(fxm_mat4 self, fxm_vec3 v) {
    return m_vec4_xyz(m_mat4_mul_vec4(self, m_vec3_point(v)));
}
static inline fxm_vec3 m_mat4_mul_dir(fxm_mat4 self, fxm_vec3 v) {
    return m_vec4_xyz(m_mat4_mul_vec4(self, m_vec3_direction(v)));
}
static inline int m_mat4_project(fxm_vec3 *out, fxm_mat4 self, fxm_vec3 v) {
    return m_vec4_perspective_divide(out, m_mat4_mul_vec4(self, m_vec3_point(v)));
}
static inline fxm_mat4 m_mat4_scale_by(fxm_mat4 self, float s) {
    return (fxm_mat4){{m_vec4_scale(self.cols[0], s), m_vec4_scale(self.cols[1], s),
                       m_vec4_scale(self.cols[2], s), m_vec4_scale(self.cols[3], s)}};
}
static inline fxm_mat4 m_mat4_add(fxm_mat4 a, fxm_mat4 b) {
    return (fxm_mat4){{m_vec4_add(a.cols[0], b.cols[0]), m_vec4_add(a.cols[1], b.cols[1]),
                       m_vec4_add(a.cols[2], b.cols[2]), m_vec4_add(a.cols[3], b.cols[3])}};
}
static inline fxm_mat4 m_mat4_transpose(fxm_mat4 self) {
    return m_mat4_from_rows(self.cols[0], self.cols[1], self.cols[2], self.cols[3]);
}
static inline fxm_mat3 m_mat4_mat3(fxm_mat4 self) {
    return (fxm_mat3){
        {m_vec4_xyz(self.cols[0]), m_vec4_xyz(self.cols[1]), m_vec4_xyz(self.cols[2])}};
}
static inline fxm_vec3 m_mat4_translation(fxm_mat4 self) { return m_vec4_xyz(self.cols[3]); }
static inline fxm_vec3 m_mat4_scale_of(fxm_mat4 self) {
    return (fxm_vec3){m_vec3_len(m_vec4_xyz(self.cols[0])), m_vec3_len(m_vec4_xyz(self.cols[1])),
                      m_vec3_len(m_vec4_xyz(self.cols[2]))};
}
static inline int m_mat4_normal_matrix(fxm_mat3 *out, fxm_mat4 self) {
    return m_mat3_normal_matrix(out, m_mat4_mat3(self));
}
static inline float m_mat4_det(fxm_mat4 self) {
    float result = 0, sign = 1;
    for (size_t col = 0; col < 4; col++) {
        result += sign * m_mat4_at(self, 0, col) * minor_det(self, 0, col);
        sign = -sign;
    }
    return result;
}
static inline int m_mat4_inverse(fxm_mat4 *out, fxm_mat4 self) {
    float d = m_mat4_det(self);
    if (d == 0)
        return 0;
    float inv_det = 1.0f / d, a[16];
    for (size_t row = 0; row < 4; row++)
        for (size_t col = 0; col < 4; col++) {
            float sign = (row + col) % 2 == 0 ? 1 : -1;
            a[col * 4 + row] = sign * minor_det(self, col, row) * inv_det;
        }
    memcpy(out, a, sizeof(a));
    return 1;
}
static inline int m_mat4_inverse_affine(fxm_mat4 *out, fxm_mat4 self) {
    fxm_mat3 inv;
    if (!m_mat3_inverse(&inv, m_mat4_mat3(self)))
        return 0;
    fxm_vec3 t = m_vec3_neg(m_mat3_mul_vec3(inv, m_mat4_translation(self)));
    *out = (fxm_mat4){{m_vec3_vec4(inv.cols[0], 0), m_vec3_vec4(inv.cols[1], 0),
                       m_vec3_vec4(inv.cols[2], 0), m_vec3_point(t)}};
    return 1;
}
static inline fxm_mat4 m_mat4_inverse_rigid(fxm_mat4 self) {
    fxm_mat3 r = m_mat3_transpose(m_mat4_mat3(self));
    fxm_vec3 t = m_vec3_neg(m_mat3_mul_vec3(r, m_mat4_translation(self)));
    return (fxm_mat4){{m_vec3_vec4(r.cols[0], 0), m_vec3_vec4(r.cols[1], 0),
                       m_vec3_vec4(r.cols[2], 0), m_vec3_point(t)}};
}
static inline fxm_float16 m_mat4_array(fxm_mat4 self) {
    fxm_float16 result;
    memcpy(result.values, &self, sizeof(self));
    return result;
}
static inline fxm_mat4 m_mat4_from_array(const float *a) {
    fxm_mat4 result;
    memcpy(&result, a, sizeof(result));
    return result;
}
static inline int32_t m_mat4_eql(fxm_mat4 a, fxm_mat4 b) {
    return m_vec4_eql(a.cols[0], b.cols[0]) && m_vec4_eql(a.cols[1], b.cols[1]) &&
           m_vec4_eql(a.cols[2], b.cols[2]) && m_vec4_eql(a.cols[3], b.cols[3]);
}
static inline int32_t m_mat4_approx_eql(fxm_mat4 a, fxm_mat4 b) {
    return m_vec4_approx_eql(a.cols[0], b.cols[0]) && m_vec4_approx_eql(a.cols[1], b.cols[1]) &&
           m_vec4_approx_eql(a.cols[2], b.cols[2]) && m_vec4_approx_eql(a.cols[3], b.cols[3]);
}
static inline int32_t m_mat4_is_finite(fxm_mat4 self) {
    return m_vec4_is_finite(self.cols[0]) && m_vec4_is_finite(self.cols[1]) &&
           m_vec4_is_finite(self.cols[2]) && m_vec4_is_finite(self.cols[3]);
}
static inline float m_ease_linear(float t) { return m_scalar_saturate(t); }
static inline float m_ease_quad_in(float t) {
    float x = m_scalar_saturate(t);
    return x * x;
}
static inline float m_ease_quad_out(float t) {
    float x = 1 - m_scalar_saturate(t);
    return 1 - x * x;
}
static inline float m_ease_quad_in_out(float t) {
    float x = m_scalar_saturate(t);
    if (x < 0.5f)
        return 2 * x * x;
    float y = -2 * x + 2;
    return 1 - (y * y) / 2;
}
static inline float m_ease_cubic_in(float t) {
    float x = m_scalar_saturate(t);
    return x * x * x;
}
static inline float m_ease_cubic_out(float t) {
    float x = 1 - m_scalar_saturate(t);
    return 1 - x * x * x;
}
static inline float m_ease_cubic_in_out(float t) {
    float x = m_scalar_saturate(t);
    if (x < 0.5f)
        return 4 * x * x * x;
    float y = -2 * x + 2;
    return 1 - (y * y * y) / 2;
}
static inline float m_ease_quart_in(float t) {
    float x = m_scalar_saturate(t);
    return x * x * x * x;
}
static inline float m_ease_quart_out(float t) {
    float x = 1 - m_scalar_saturate(t);
    return 1 - x * x * x * x;
}
static inline float m_ease_quart_in_out(float t) {
    float x = m_scalar_saturate(t);
    if (x < 0.5f)
        return 8 * x * x * x * x;
    float y = -2 * x + 2;
    return 1 - (y * y * y * y) / 2;
}
static inline float m_ease_quint_in(float t) {
    float x = m_scalar_saturate(t);
    return x * x * x * x * x;
}
static inline float m_ease_quint_out(float t) {
    float x = 1 - m_scalar_saturate(t);
    return 1 - x * x * x * x * x;
}
static inline float m_ease_quint_in_out(float t) {
    float x = m_scalar_saturate(t);
    if (x < 0.5f)
        return 16 * x * x * x * x * x;
    float y = -2 * x + 2;
    return 1 - (y * y * y * y * y) / 2;
}
static inline float m_ease_sine_in(float t) {
    return 1 - cosf(m_scalar_saturate(t) * FXM_PI / 2.0f);
}
static inline float m_ease_sine_out(float t) { return sinf(m_scalar_saturate(t) * FXM_PI / 2.0f); }
static inline float m_ease_sine_in_out(float t) {
    return -(cosf(FXM_PI * m_scalar_saturate(t)) - 1) / 2;
}
static inline float m_ease_expo_in(float t) {
    float x = m_scalar_saturate(t);
    if (x == 0)
        return 0;
    return exp2f(10 * x - 10);
}
static inline float m_ease_expo_out(float t) {
    float x = m_scalar_saturate(t);
    if (x == 1)
        return 1;
    return 1 - exp2f(-10 * x);
}
static inline float m_ease_expo_in_out(float t) {
    float x = m_scalar_saturate(t);
    if (x == 0)
        return 0;
    if (x == 1)
        return 1;
    if (x < 0.5f)
        return exp2f(20 * x - 10) / 2;
    return (2 - exp2f(-20 * x + 10)) / 2;
}
static inline float m_ease_circ_in(float t) {
    float x = m_scalar_saturate(t);
    return 1 - sqrtf(fmaxf(0, 1 - x * x));
}
static inline float m_ease_circ_out(float t) {
    float x = m_scalar_saturate(t) - 1;
    return sqrtf(fmaxf(0, 1 - x * x));
}
static inline float m_ease_circ_in_out(float t) {
    float x = m_scalar_saturate(t);
    if (x < 0.5f) {
        float y = 2 * x;
        return (1 - sqrtf(fmaxf(0, 1 - y * y))) / 2;
    }
    float y = -2 * x + 2;
    return (sqrtf(fmaxf(0, 1 - y * y)) + 1) / 2;
}
static inline float m_ease_back_in(float t) {
    float x = m_scalar_saturate(t);
    float c3 = back_overshoot + 1;
    return c3 * x * x * x - back_overshoot * x * x;
}
static inline float m_ease_back_out(float t) {
    float x = m_scalar_saturate(t) - 1;
    float c3 = back_overshoot + 1;
    return 1 + c3 * x * x * x + back_overshoot * x * x;
}
static inline float m_ease_back_in_out(float t) {
    float x = m_scalar_saturate(t);
    float c2 = back_overshoot_in_out;
    if (x < 0.5f) {
        float y = 2 * x;
        return (y * y * ((c2 + 1) * y - c2)) / 2;
    }
    float y = 2 * x - 2;
    return (y * y * ((c2 + 1) * y + c2) + 2) / 2;
}
static inline float m_ease_elastic_in(float t) {
    float x = m_scalar_saturate(t);
    if (x == 0)
        return 0;
    if (x == 1)
        return 1;
    return -exp2f(10 * x - 10) * sinf((10 * x - 10.75f) * elastic_period);
}
static inline float m_ease_elastic_out(float t) {
    float x = m_scalar_saturate(t);
    if (x == 0)
        return 0;
    if (x == 1)
        return 1;
    return exp2f(-10 * x) * sinf((10 * x - 0.75f) * elastic_period) + 1;
}
static inline float m_ease_elastic_in_out(float t) {
    float x = m_scalar_saturate(t);
    if (x == 0)
        return 0;
    if (x == 1)
        return 1;
    if (x < 0.5f) {
        return -(exp2f(20 * x - 10) * sinf((20 * x - 11.125f) * elastic_period_in_out)) / 2;
    }
    return (exp2f(-20 * x + 10) * sinf((20 * x - 11.125f) * elastic_period_in_out)) / 2 + 1;
}
static inline float m_ease_bounce_out(float t) {
    float x = m_scalar_saturate(t);
    if (x < 1.0f / bounce_d) {
        return bounce_n * x * x;
    } else if (x < 2.0f / bounce_d) {
        x -= 1.5f / bounce_d;
        return bounce_n * x * x + 0.75f;
    } else if (x < 2.5f / bounce_d) {
        x -= 2.25f / bounce_d;
        return bounce_n * x * x + 0.9375f;
    }
    x -= 2.625f / bounce_d;
    return bounce_n * x * x + 0.984375f;
}
static inline float m_ease_bounce_in(float t) {
    return 1 - m_ease_bounce_out(1 - m_scalar_saturate(t));
}
static inline float m_ease_bounce_in_out(float t) {
    float x = m_scalar_saturate(t);
    if (x < 0.5f)
        return (1 - m_ease_bounce_out(1 - 2 * x)) / 2;
    return (1 + m_ease_bounce_out(2 * x - 1)) / 2;
}
static inline float m_ease_apply(uint32_t self, float t) {
    static float (*const curves[31])(float) = {
        m_ease_linear,       m_ease_quad_in,      m_ease_quad_out,     m_ease_quad_in_out,
        m_ease_cubic_in,     m_ease_cubic_out,    m_ease_cubic_in_out, m_ease_quart_in,
        m_ease_quart_out,    m_ease_quart_in_out, m_ease_quint_in,     m_ease_quint_out,
        m_ease_quint_in_out, m_ease_sine_in,      m_ease_sine_out,     m_ease_sine_in_out,
        m_ease_expo_in,      m_ease_expo_out,     m_ease_expo_in_out,  m_ease_circ_in,
        m_ease_circ_out,     m_ease_circ_in_out,  m_ease_back_in,      m_ease_back_out,
        m_ease_back_in_out,  m_ease_elastic_in,   m_ease_elastic_out,  m_ease_elastic_in_out,
        m_ease_bounce_in,    m_ease_bounce_out,   m_ease_bounce_in_out};
    return self < 31 ? curves[self](t) : NAN;
}
static inline int32_t m_ease_overshoots(uint32_t self) { return self >= 22 && self <= 27; }
static inline int32_t m_ease_is_monotonic(uint32_t self) { return self < 22; }
static inline fxm_aabb m_aabb_init(fxm_vec3 min_corner, fxm_vec3 max_corner) {
    return (fxm_aabb){min_corner, max_corner};
}
static inline fxm_aabb m_aabb_from_center_extents(fxm_vec3 centre, fxm_vec3 half_size) {
    return (fxm_aabb){m_vec3_sub(centre, half_size), m_vec3_add(centre, half_size)};
}
static inline fxm_aabb m_aabb_from_points(const void *points, size_t points_count) {
    fxm_aabb result = AABB_EMPTY;
    for (size_t i = 0; i < points_count; i++) {
        fxm_vec3 point;
        memcpy(&point, (const unsigned char *)points + i * sizeof(point), sizeof(point));
        result = m_aabb_expand(result, point);
    }
    return result;
}
static inline fxm_vec3 m_aabb_center(fxm_aabb self) {
    return m_vec3_scale(m_vec3_add(self.min, self.max), 0.5f);
}
static inline fxm_vec3 m_aabb_extents(fxm_aabb self) {
    return m_vec3_scale(m_vec3_sub(self.max, self.min), 0.5f);
}
static inline fxm_vec3 m_aabb_size(fxm_aabb self) { return m_vec3_sub(self.max, self.min); }
static inline int32_t m_aabb_is_empty(fxm_aabb self) {
    return self.min.x > self.max.x || self.min.y > self.max.y || self.min.z > self.max.z;
}
static inline float m_aabb_volume(fxm_aabb self) {
    if (m_aabb_is_empty(self))
        return 0;
    fxm_vec3 s = m_aabb_size(self);
    return s.x * s.y * s.z;
}
static inline float m_aabb_surface_area(fxm_aabb self) {
    if (m_aabb_is_empty(self))
        return 0;
    fxm_vec3 s = m_aabb_size(self);
    return 2 * (s.x * s.y + s.y * s.z + s.z * s.x);
}
static inline fxm_corners m_aabb_corners(fxm_aabb self) {
    fxm_corners result;
    for (size_t i = 0; i < 8; i++)
        result.values[i] =
            (fxm_vec3){i & 1 ? self.max.x : self.min.x, i & 2 ? self.max.y : self.min.y,
                       i & 4 ? self.max.z : self.min.z};
    return result;
}
static inline int32_t m_aabb_contains(fxm_aabb self, fxm_vec3 p) {
    return p.x >= self.min.x && p.x <= self.max.x && p.y >= self.min.y && p.y <= self.max.y &&
           p.z >= self.min.z && p.z <= self.max.z;
}
static inline int32_t m_aabb_contains_aabb(fxm_aabb self, fxm_aabb other) {
    if (m_aabb_is_empty(other))
        return 1;
    return m_aabb_contains(self, other.min) && m_aabb_contains(self, other.max);
}
static inline int32_t m_aabb_intersects(fxm_aabb a, fxm_aabb b) {
    if (m_aabb_is_empty(a) || m_aabb_is_empty(b))
        return 0;
    return a.min.x <= b.max.x && a.max.x >= b.min.x && a.min.y <= b.max.y && a.max.y >= b.min.y &&
           a.min.z <= b.max.z && a.max.z >= b.min.z;
}
static inline fxm_aabb m_aabb_expand(fxm_aabb self, fxm_vec3 p) {
    return (fxm_aabb){m_vec3_min(self.min, p), m_vec3_max(self.max, p)};
}
static inline fxm_aabb m_aabb_grow(fxm_aabb self, float amount) {
    fxm_vec3 v = m_vec3_splat(amount);
    return (fxm_aabb){m_vec3_sub(self.min, v), m_vec3_add(self.max, v)};
}
static inline fxm_aabb m_aabb_union_with(fxm_aabb a, fxm_aabb b) {
    return (fxm_aabb){m_vec3_min(a.min, b.min), m_vec3_max(a.max, b.max)};
}
static inline fxm_aabb m_aabb_intersection(fxm_aabb a, fxm_aabb b) {
    return (fxm_aabb){m_vec3_max(a.min, b.min), m_vec3_min(a.max, b.max)};
}
static inline fxm_vec3 m_aabb_closest_point(fxm_aabb self, fxm_vec3 p) {
    return m_vec3_clamp(p, self.min, self.max);
}
static inline float m_aabb_distance(fxm_aabb self, fxm_vec3 p) {
    return sqrtf(m_aabb_distance_sq(self, p));
}
static inline float m_aabb_distance_sq(fxm_aabb self, fxm_vec3 p) {
    return m_vec3_dist_sq(m_aabb_closest_point(self, p), p);
}
static inline fxm_aabb m_aabb_transformed(fxm_aabb self, fxm_mat4 m) {
    if (m_aabb_is_empty(self))
        return AABB_EMPTY;
    fxm_vec3 lo = m_mat4_translation(m), hi = lo;
    float min[3] = {self.min.x, self.min.y, self.min.z},
          max[3] = {self.max.x, self.max.y, self.max.z};
    for (size_t i = 0; i < 3; i++) {
        fxm_vec3 column = m_vec4_xyz(m.cols[i]), a = m_vec3_scale(column, min[i]),
                 b = m_vec3_scale(column, max[i]);
        lo = m_vec3_add(lo, m_vec3_min(a, b));
        hi = m_vec3_add(hi, m_vec3_max(a, b));
    }
    return (fxm_aabb){lo, hi};
}
static inline int32_t m_aabb_eql(fxm_aabb a, fxm_aabb b) {
    return m_vec3_eql(a.min, b.min) && m_vec3_eql(a.max, b.max);
}
static inline int32_t m_aabb_approx_eql(fxm_aabb a, fxm_aabb b) {
    return m_vec3_approx_eql(a.min, b.min) && m_vec3_approx_eql(a.max, b.max);
}
static inline fxm_sphere m_sphere_init(fxm_vec3 centre, float r) { return (fxm_sphere){centre, r}; }
static inline fxm_sphere m_sphere_from_points(const void *points, size_t points_count) {
    if (points_count == 0)
        return SPHERE_EMPTY;
    fxm_vec3 centre = m_aabb_center(m_aabb_from_points(points, points_count));
    float r_sq = 0;
    for (size_t i = 0; i < points_count; i++) {
        fxm_vec3 point;
        memcpy(&point, (const unsigned char *)points + i * sizeof(point), sizeof(point));
        r_sq = fmaxf(r_sq, m_vec3_dist_sq(centre, point));
    }
    return (fxm_sphere){centre, sqrtf(r_sq)};
}
static inline fxm_sphere m_sphere_from_aabb(fxm_aabb box) {
    if (m_aabb_is_empty(box))
        return SPHERE_EMPTY;
    return (fxm_sphere){m_aabb_center(box), m_vec3_len(m_aabb_extents(box))};
}
static inline fxm_aabb m_sphere_aabb(fxm_sphere self) {
    if (m_sphere_is_empty(self))
        return AABB_EMPTY;
    return m_aabb_from_center_extents(self.center, m_vec3_splat(self.radius));
}
static inline int32_t m_sphere_is_empty(fxm_sphere self) { return self.radius < 0; }
static inline int32_t m_sphere_contains(fxm_sphere self, fxm_vec3 p) {
    return m_vec3_dist_sq(self.center, p) <= self.radius * self.radius;
}
static inline int32_t m_sphere_contains_sphere(fxm_sphere self, fxm_sphere other) {
    if (m_sphere_is_empty(other))
        return 1;
    if (m_sphere_is_empty(self))
        return 0;
    float gap = self.radius - other.radius;
    if (gap < 0)
        return 0;
    return m_vec3_dist_sq(self.center, other.center) <= gap * gap;
}
static inline int32_t m_sphere_intersects(fxm_sphere a, fxm_sphere b) {
    if (m_sphere_is_empty(a) || m_sphere_is_empty(b))
        return 0;
    float reach = a.radius + b.radius;
    return m_vec3_dist_sq(a.center, b.center) <= reach * reach;
}
static inline int32_t m_sphere_intersects_aabb(fxm_sphere self, fxm_aabb box) {
    if (m_sphere_is_empty(self) || m_aabb_is_empty(box))
        return 0;
    return m_aabb_distance_sq(box, self.center) <= self.radius * self.radius;
}
static inline fxm_vec3 m_sphere_closest_point(fxm_sphere self, fxm_vec3 p) {
    fxm_vec3 offset = m_vec3_sub(p, self.center);
    float d = m_vec3_len(offset);
    if (d <= self.radius || d == 0)
        return p;
    return m_vec3_add(self.center, m_vec3_scale(offset, self.radius / d));
}
static inline float m_sphere_distance(fxm_sphere self, fxm_vec3 p) {
    return fmaxf(0, m_vec3_dist(self.center, p) - self.radius);
}
static inline fxm_sphere m_sphere_transformed(fxm_sphere self, fxm_mat4 m) {
    if (m_sphere_is_empty(self))
        return SPHERE_EMPTY;
    fxm_vec3 s = m_mat4_scale_of(m);
    return (fxm_sphere){m_mat4_mul_point(m, self.center), self.radius * m_vec3_max_comp(s)};
}
static inline int32_t m_sphere_eql(fxm_sphere a, fxm_sphere b) {
    return m_vec3_eql(a.center, b.center) && a.radius == b.radius;
}
static inline int32_t m_sphere_approx_eql(fxm_sphere a, fxm_sphere b) {
    return m_vec3_approx_eql(a.center, b.center) && m_scalar_approx(a.radius, b.radius);
}
static inline fxm_plane m_plane_init(fxm_vec3 unit_normal, float distance_from_origin) {
    return (fxm_plane){unit_normal, distance_from_origin};
}
static inline fxm_plane m_plane_from_point_normal(fxm_vec3 point, fxm_vec3 normal) {
    fxm_vec3 n = m_vec3_norm(normal);
    return (fxm_plane){n, -m_vec3_dot(n, point) + 0.0f};
}
static inline fxm_plane m_plane_from_points(fxm_vec3 a, fxm_vec3 b, fxm_vec3 c) {
    return m_plane_from_point_normal(a, m_vec3_cross(m_vec3_sub(b, a), m_vec3_sub(c, a)));
}
static inline fxm_plane m_plane_normalized(fxm_plane self) {
    float l = m_vec3_len(self.normal);
    if (l == 0)
        return self;
    float inv = 1.0f / l;
    return (fxm_plane){m_vec3_scale(self.normal, inv), self.d * inv};
}
static inline float m_plane_distance(fxm_plane self, fxm_vec3 p) {
    return m_vec3_dot(self.normal, p) + self.d;
}
static inline uint32_t m_plane_classify(fxm_plane self, fxm_vec3 p, float tolerance) {
    float d = m_plane_distance(self, p);
    return d > tolerance ? FXM_FRONT : d < -tolerance ? FXM_BACK : FXM_ON;
}
static inline fxm_vec3 m_plane_project(fxm_plane self, fxm_vec3 p) {
    return m_vec3_sub(p, m_vec3_scale(self.normal, m_plane_distance(self, p)));
}
static inline fxm_vec3 m_plane_reflect_point(fxm_plane self, fxm_vec3 p) {
    return m_vec3_sub(p, m_vec3_scale(self.normal, 2 * m_plane_distance(self, p)));
}
static inline fxm_plane m_plane_flipped(fxm_plane self) {
    return (fxm_plane){m_vec3_neg(self.normal), -self.d};
}
static inline int32_t m_plane_approx_eql(fxm_plane a, fxm_plane b) {
    return m_vec3_approx_eql(a.normal, b.normal) && m_scalar_approx(a.d, b.d);
}
static inline fxm_ray m_ray_init(fxm_vec3 origin, fxm_vec3 direction) {
    return (fxm_ray){origin, m_vec3_norm(direction)};
}
static inline fxm_ray m_ray_between(fxm_vec3 from, fxm_vec3 to) {
    return m_ray_init(from, m_vec3_sub(to, from));
}
static inline fxm_vec3 m_ray_at(fxm_ray self, float t) {
    return m_vec3_mul_add(self.origin, self.direction, t);
}
static inline fxm_vec3 m_ray_closest_point(fxm_ray self, fxm_vec3 p) {
    return m_ray_at(self, fmaxf(0, m_vec3_dot(m_vec3_sub(p, self.origin), self.direction)));
}
static inline float m_ray_distance(fxm_ray self, fxm_vec3 p) {
    return m_vec3_dist(m_ray_closest_point(self, p), p);
}
static inline int m_ray_intersect_plane(float *out, fxm_ray self, fxm_plane plane) {
    float denom = m_vec3_dot(plane.normal, self.direction);
    /* A ratio preserves 1e-7f through Zig 0.16 translate-c (a literal becomes zero). */
    if (fabsf(denom) < (1.0f / 10000000.0f))
        return 0;
    float t = -m_plane_distance(plane, self.origin) / denom;
    if (t >= 0) {
        *out = t;
        return 1;
    }
    return 0;
}
static inline int m_ray_intersect_sphere(float *out, fxm_ray self, fxm_sphere sphere) {
    if (m_sphere_is_empty(sphere))
        return 0;
    fxm_vec3 oc = m_vec3_sub(self.origin, sphere.center);
    float b = m_vec3_dot(oc, self.direction), c = m_vec3_len_sq(oc) - sphere.radius * sphere.radius;
    if (c <= 0) {
        *out = 0;
        return 1;
    }
    if (b > 0)
        return 0;
    float discriminant = b * b - c;
    if (discriminant < 0)
        return 0;
    float t = -b - sqrtf(discriminant);
    if (t >= 0) {
        *out = t;
        return 1;
    }
    return 0;
}
static inline int m_ray_intersect_aabb(float *out, fxm_ray self, fxm_aabb box) {
    if (m_aabb_is_empty(box))
        return 0;
    fxm_vec3 inv = m_vec3_div((fxm_vec3){1, 1, 1}, self.direction),
             t1 = m_vec3_mul(m_vec3_sub(box.min, self.origin), inv),
             t2 = m_vec3_mul(m_vec3_sub(box.max, self.origin), inv), near = m_vec3_min(t1, t2),
             far = m_vec3_max(t1, t2);
    float enter = fmaxf(near.x, fmaxf(near.y, near.z)), exit = fminf(far.x, fminf(far.y, far.z));
    if (exit < 0 || enter > exit)
        return 0;
    *out = fmaxf(0, enter);
    return 1;
}
static inline int m_ray_intersect_triangle(fxm_triangle_hit *out, fxm_ray self, fxm_vec3 a,
                                           fxm_vec3 b, fxm_vec3 c) {
    fxm_vec3 e1 = m_vec3_sub(b, a), e2 = m_vec3_sub(c, a), p = m_vec3_cross(self.direction, e2);
    float det = m_vec3_dot(e1, p);
    if (fabsf(det) < (1.0f / 10000000.0f))
        return 0;
    float inv_det = 1.0f / det;
    fxm_vec3 tv = m_vec3_sub(self.origin, a);
    float u = m_vec3_dot(tv, p) * inv_det;
    if (u < 0 || u > 1)
        return 0;
    fxm_vec3 q = m_vec3_cross(tv, e1);
    float v = m_vec3_dot(self.direction, q) * inv_det;
    if (v < 0 || u + v > 1)
        return 0;
    float t = m_vec3_dot(e2, q) * inv_det;
    if (t < 0)
        return 0;
    *out = (fxm_triangle_hit){t, u, v, det > 0};
    return 1;
}
static inline int m_ray_through_pixel(fxm_ray *out, fxm_mat4 inverse_view_proj, fxm_vec2 pixel,
                                      float width, float height, fxm_clip clip) {
    fxm_vec2 ndc = m_projection_pixel_to_ndc(pixel, width, height, clip);
    fxm_depth_range range = m_clip_depth_range(clip);
    fxm_vec3 near, far, direction;
    if (!m_mat4_project(&near, inverse_view_proj, m_vec2_vec3(ndc, range.near)) ||
        !m_mat4_project(&far, inverse_view_proj, m_vec2_vec3(ndc, range.far)) ||
        !m_vec3_try_norm(&direction, m_vec3_sub(far, near)))
        return 0;
    *out = (fxm_ray){near, direction};
    return 1;
}
static inline int32_t m_ray_approx_eql(fxm_ray a, fxm_ray b) {
    return m_vec3_approx_eql(a.origin, b.origin) && m_vec3_approx_eql(a.direction, b.direction);
}
static inline fxm_frustum m_frustum_from_view_projection(fxm_mat4 m, fxm_clip clip) {
    fxm_vec4 r0 = m_mat4_row(m, 0), r1 = m_mat4_row(m, 1), r2 = m_mat4_row(m, 2),
             r3 = m_mat4_row(m, 3),
             near = clip.depth == FXM_NEG_ONE_TO_ONE ? m_vec4_add(r3, r2) : r2;
    fxm_vec4 rows[6] = {
        m_vec4_add(r3, r0), m_vec4_sub(r3, r0), m_vec4_add(r3, r1), m_vec4_sub(r3, r1), near,
        m_vec4_sub(r3, r2)};
    fxm_frustum value;
    for (size_t i = 0; i < 6; i++)
        value.planes[i] = m_plane_normalized((fxm_plane){m_vec4_xyz(rows[i]), rows[i].w});
    return value;
}
static inline fxm_plane m_frustum_plane(fxm_frustum self, uint32_t side) {
    return self.planes[side];
}
static inline int32_t m_frustum_contains_point(fxm_frustum self, fxm_vec3 p) {
    for (size_t i = 0; i < 6; i++)
        if (m_plane_distance(self.planes[i], p) < 0)
            return 0;
    return 1;
}
static inline uint32_t m_frustum_test_sphere(fxm_frustum self, fxm_sphere sphere) {
    if (m_sphere_is_empty(sphere))
        return FXM_OUTSIDE;
    uint32_t result = FXM_INSIDE;
    for (size_t i = 0; i < 6; i++) {
        float d = m_plane_distance(self.planes[i], sphere.center);
        if (d < -sphere.radius)
            return FXM_OUTSIDE;
        if (d < sphere.radius)
            result = FXM_INTERSECTING;
    }
    return result;
}
static inline uint32_t m_frustum_test_aabb(fxm_frustum self, fxm_aabb box) {
    if (m_aabb_is_empty(box))
        return FXM_OUTSIDE;
    fxm_vec3 centre = m_aabb_center(box), extent = m_aabb_extents(box);
    uint32_t result = FXM_INSIDE;
    for (size_t i = 0; i < 6; i++) {
        float reach = m_vec3_dot(extent, m_vec3_abs(self.planes[i].normal)),
              d = m_plane_distance(self.planes[i], centre);
        if (d < -reach)
            return FXM_OUTSIDE;
        if (d < reach)
            result = FXM_INTERSECTING;
    }
    return result;
}
static inline int32_t m_frustum_intersects_aabb(fxm_frustum self, fxm_aabb box) {
    return m_frustum_test_aabb(self, box) != FXM_OUTSIDE;
}
static inline int32_t m_frustum_intersects_sphere(fxm_frustum self, fxm_sphere sphere) {
    return m_frustum_test_sphere(self, sphere) != FXM_OUTSIDE;
}
static inline fxm_transform m_transform_init(fxm_vec3 translation, fxm_quat rotation, fxm_vec3 s) {
    return (fxm_transform){translation, rotation, s};
}
static inline fxm_transform m_transform_from_translation(fxm_vec3 t) {
    fxm_transform value = TRANSFORM_ID;
    value.translation = t;
    return value;
}
static inline fxm_transform m_transform_from_rotation(fxm_quat r) {
    fxm_transform value = TRANSFORM_ID;
    value.rotation = r;
    return value;
}
static inline fxm_transform m_transform_from_scale(fxm_vec3 s) {
    fxm_transform value = TRANSFORM_ID;
    value.scale = s;
    return value;
}
static inline fxm_transform m_transform_from_uniform_scale(float s) {
    return m_transform_from_scale(m_vec3_splat(s));
}
static inline fxm_transform m_transform_from_mat4(fxm_mat4 m) {
    fxm_mat3 basis = m_mat4_mat3(m);
    fxm_vec3 s = {m_vec3_len(basis.cols[0]), m_vec3_len(basis.cols[1]), m_vec3_len(basis.cols[2])};
    if (m_mat3_det(basis) < 0) {
        s.x = -s.x;
        basis.cols[0] = m_vec3_neg(basis.cols[0]);
    }
    const fxm_vec3 axes[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
    float lengths[3] = {fabsf(s.x), fabsf(s.y), fabsf(s.z)};
    for (size_t i = 0; i < 3; i++)
        basis.cols[i] = lengths[i] == 0 ? axes[i] : m_vec3_scale(basis.cols[i], 1.0f / lengths[i]);
    return (fxm_transform){m_mat4_translation(m), m_quat_norm(m_quat_from_mat3(basis)), s};
}
static inline fxm_mat4 m_transform_to_mat4(fxm_transform self) {
    return m_mat4_from_trs(self.translation, self.rotation, self.scale);
}
static inline fxm_mat3 m_transform_to_mat3(fxm_transform self) {
    fxm_mat3 r = m_mat3_from_quat(self.rotation);
    return (fxm_mat3){{m_vec3_scale(r.cols[0], self.scale.x), m_vec3_scale(r.cols[1], self.scale.y),
                       m_vec3_scale(r.cols[2], self.scale.z)}};
}
static inline fxm_vec3 m_transform_apply(fxm_transform self, fxm_vec3 p) {
    return m_vec3_add(m_quat_rotate(self.rotation, m_vec3_mul(p, self.scale)), self.translation);
}
static inline fxm_vec3 m_transform_apply_dir(fxm_transform self, fxm_vec3 d) {
    return m_quat_rotate(self.rotation, m_vec3_mul(d, self.scale));
}
static inline fxm_vec3 m_transform_apply_inverse(fxm_transform self, fxm_vec3 p) {
    fxm_vec3 local = m_quat_unrotate(self.rotation, m_vec3_sub(p, self.translation));
    return (fxm_vec3){self.scale.x == 0 ? 0 : local.x / self.scale.x,
                      self.scale.y == 0 ? 0 : local.y / self.scale.y,
                      self.scale.z == 0 ? 0 : local.z / self.scale.z};
}
static inline fxm_transform m_transform_mul(fxm_transform a, fxm_transform b) {
    return (fxm_transform){m_transform_apply(a, b.translation), m_quat_mul(a.rotation, b.rotation),
                           m_vec3_mul(a.scale, b.scale)};
}
static inline fxm_transform m_transform_inverse(fxm_transform self) {
    fxm_quat r = m_quat_conj(self.rotation);
    fxm_vec3 s = {self.scale.x == 0 ? 0 : 1.0f / self.scale.x,
                  self.scale.y == 0 ? 0 : 1.0f / self.scale.y,
                  self.scale.z == 0 ? 0 : 1.0f / self.scale.z};
    return (fxm_transform){m_vec3_mul(m_quat_rotate(r, m_vec3_neg(self.translation)), s), r, s};
}
static inline fxm_transform m_transform_relative_to(fxm_transform self, fxm_transform parent) {
    return m_transform_mul(m_transform_inverse(parent), self);
}
static inline fxm_transform m_transform_translated(fxm_transform self, fxm_vec3 delta) {
    self.translation = m_vec3_add(self.translation, delta);
    return self;
}
static inline fxm_transform m_transform_moved_locally(fxm_transform self, fxm_vec3 delta) {
    self.translation =
        m_vec3_add(self.translation, m_quat_rotate(self.rotation, m_vec3_mul(delta, self.scale)));
    return self;
}
static inline fxm_transform m_transform_rotated(fxm_transform self, fxm_quat q) {
    self.rotation = m_quat_mul(q, self.rotation);
    return self;
}
static inline fxm_transform m_transform_scaled_by(fxm_transform self, fxm_vec3 s) {
    self.scale = m_vec3_mul(self.scale, s);
    return self;
}
static inline fxm_vec3 m_transform_right(fxm_transform self) {
    return m_quat_rotate(self.rotation, (fxm_vec3){1, 0, 0});
}
static inline fxm_vec3 m_transform_up(fxm_transform self) {
    return m_quat_rotate(self.rotation, (fxm_vec3){0, 1, 0});
}
static inline fxm_vec3 m_transform_forward(fxm_transform self) {
    return m_quat_rotate(self.rotation, (fxm_vec3){0, 0, -1});
}
static inline fxm_vec3 m_transform_back(fxm_transform self) {
    return m_quat_rotate(self.rotation, (fxm_vec3){0, 0, 1});
}
static inline fxm_transform m_transform_facing(fxm_transform self, fxm_vec3 target,
                                               fxm_vec3 up_hint) {
    fxm_vec3 dir;
    if (!m_vec3_try_norm(&dir, m_vec3_sub(target, self.translation)))
        return self;
    fxm_vec3 f = m_vec3_neg(dir), s;
    if (!m_vec3_try_norm(&s, m_vec3_cross(up_hint, f)))
        s = m_vec3_any_perp(f);
    fxm_vec3 u = m_vec3_cross(f, s);
    self.rotation = m_quat_norm(m_quat_from_mat3(m_mat3_from_cols(s, u, f)));
    return self;
}
static inline fxm_transform m_transform_lerp(fxm_transform a, fxm_transform b, float t) {
    return (fxm_transform){m_vec3_lerp(a.translation, b.translation, t),
                           m_quat_slerp(a.rotation, b.rotation, t),
                           m_vec3_lerp(a.scale, b.scale, t)};
}
static inline fxm_transform m_transform_lerp_fast(fxm_transform a, fxm_transform b, float t) {
    return (fxm_transform){m_vec3_lerp(a.translation, b.translation, t),
                           m_quat_nlerp(a.rotation, b.rotation, t),
                           m_vec3_lerp(a.scale, b.scale, t)};
}
static inline int32_t m_transform_eql(fxm_transform a, fxm_transform b) {
    return m_vec3_eql(a.translation, b.translation) && m_quat_eql(a.rotation, b.rotation) &&
           m_vec3_eql(a.scale, b.scale);
}
static inline int32_t m_transform_approx_eql(fxm_transform a, fxm_transform b) {
    return m_vec3_approx_eql(a.translation, b.translation) &&
           m_quat_same_rotation(a.rotation, b.rotation) && m_vec3_approx_eql(a.scale, b.scale);
}
static inline int32_t m_transform_is_finite(fxm_transform self) {
    return m_vec3_is_finite(self.translation) && m_quat_is_finite(self.rotation) &&
           m_vec3_is_finite(self.scale);
}
static inline int32_t m_transform_has_uniform_scale(fxm_transform self) {
    return m_scalar_approx(self.scale.x, self.scale.y) &&
           m_scalar_approx(self.scale.y, self.scale.z);
}
static inline fxm_quat m_quat_init(float x, float y, float z, float w) {
    return (fxm_quat){x, y, z, w};
}
static inline fxm_quat m_quat_from_axis_angle(fxm_vec3 rotation_axis, float radians) {
    fxm_vec3 unit;
    if (!m_vec3_try_norm(&unit, rotation_axis))
        return QUAT_ID;
    float half = radians * 0.5f, s = sinf(half);
    return (fxm_quat){unit.x * s, unit.y * s, unit.z * s, cosf(half)};
}
static inline fxm_quat m_quat_from_euler(float pitch, float yaw, float roll) {
    fxm_quat y = m_quat_from_axis_angle((fxm_vec3){0, 1, 0}, yaw),
             p = m_quat_from_axis_angle((fxm_vec3){1, 0, 0}, pitch),
             r = m_quat_from_axis_angle((fxm_vec3){0, 0, 1}, roll);
    return m_quat_mul(m_quat_mul(y, p), r);
}
static inline fxm_euler m_quat_to_euler(fxm_quat self) {
    fxm_mat3 m = m_quat_to_mat3(self);
    float sin_pitch = m_scalar_clamp(-m_mat3_at(m, 1, 2), -1, 1), pitch = asinf(sin_pitch);
    if (fabsf(sin_pitch) > 0.99999f)
        return (fxm_euler){pitch, atan2f(-m_mat3_at(m, 2, 0), m_mat3_at(m, 0, 0)), 0};
    return (fxm_euler){pitch, atan2f(m_mat3_at(m, 0, 2), m_mat3_at(m, 2, 2)),
                       atan2f(m_mat3_at(m, 1, 0), m_mat3_at(m, 1, 1))};
}
static inline fxm_quat m_quat_from_to(fxm_vec3 from, fxm_vec3 to) {
    fxm_vec3 f, t;
    if (!m_vec3_try_norm(&f, from) || !m_vec3_try_norm(&t, to))
        return QUAT_ID;
    float d = m_vec3_dot(f, t);
    if (d >= 1.0f - 1e-6f)
        return QUAT_ID;
    if (d <= -1.0f + 1e-6f)
        return m_quat_from_axis_angle(m_vec3_any_perp(f), FXM_PI);
    fxm_vec3 c = m_vec3_cross(f, t);
    return m_quat_norm((fxm_quat){c.x, c.y, c.z, 1 + d});
}
static inline fxm_quat m_quat_from_mat3(fxm_mat3 m) {
    float m00 = m_mat3_at(m, 0, 0), m11 = m_mat3_at(m, 1, 1), m22 = m_mat3_at(m, 2, 2),
          trace = m00 + m11 + m22;
    if (trace > 0) {
        float s = sqrtf(trace + 1.0f) * 2.0f;
        return (fxm_quat){(m_mat3_at(m, 2, 1) - m_mat3_at(m, 1, 2)) / s,
                          (m_mat3_at(m, 0, 2) - m_mat3_at(m, 2, 0)) / s,
                          (m_mat3_at(m, 1, 0) - m_mat3_at(m, 0, 1)) / s, 0.25f * s};
    }
    if (m00 > m11 && m00 > m22) {
        float s = sqrtf(1.0f + m00 - m11 - m22) * 2.0f;
        return (fxm_quat){0.25f * s, (m_mat3_at(m, 0, 1) + m_mat3_at(m, 1, 0)) / s,
                          (m_mat3_at(m, 0, 2) + m_mat3_at(m, 2, 0)) / s,
                          (m_mat3_at(m, 2, 1) - m_mat3_at(m, 1, 2)) / s};
    }
    if (m11 > m22) {
        float s = sqrtf(1.0f + m11 - m00 - m22) * 2.0f;
        return (fxm_quat){(m_mat3_at(m, 0, 1) + m_mat3_at(m, 1, 0)) / s, 0.25f * s,
                          (m_mat3_at(m, 1, 2) + m_mat3_at(m, 2, 1)) / s,
                          (m_mat3_at(m, 0, 2) - m_mat3_at(m, 2, 0)) / s};
    }
    float s = sqrtf(1.0f + m22 - m00 - m11) * 2.0f;
    return (fxm_quat){(m_mat3_at(m, 0, 2) + m_mat3_at(m, 2, 0)) / s,
                      (m_mat3_at(m, 1, 2) + m_mat3_at(m, 2, 1)) / s, 0.25f * s,
                      (m_mat3_at(m, 1, 0) - m_mat3_at(m, 0, 1)) / s};
}
static inline fxm_quat m_quat_from_mat4(fxm_mat4 m) { return m_quat_from_mat3(m_mat4_mat3(m)); }
static inline fxm_quat m_quat_mul(fxm_quat a, fxm_quat b) {
    return (fxm_quat){a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
                      a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
                      a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
                      a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z};
}
static inline fxm_vec3 m_quat_rotate(fxm_quat self, fxm_vec3 v) {
    fxm_vec3 u = {self.x, self.y, self.z}, t = m_vec3_scale(m_vec3_cross(u, v), 2);
    return m_vec3_add(m_vec3_add(v, m_vec3_scale(t, self.w)), m_vec3_cross(u, t));
}
static inline fxm_vec3 m_quat_unrotate(fxm_quat self, fxm_vec3 v) {
    return m_quat_rotate(m_quat_conj(self), v);
}
static inline fxm_quat m_quat_conj(fxm_quat self) {
    return (fxm_quat){-self.x, -self.y, -self.z, self.w};
}
static inline fxm_quat m_quat_inverse(fxm_quat self) {
    float d = m_quat_len_sq(self);
    if (d == 0)
        return QUAT_ID;
    float inv = 1.0f / d;
    return (fxm_quat){-self.x * inv, -self.y * inv, -self.z * inv, self.w * inv};
}
static inline fxm_quat m_quat_delta(fxm_quat from, fxm_quat to) {
    return m_quat_mul(to, m_quat_inverse(from));
}
static inline float m_quat_dot(fxm_quat a, fxm_quat b) {
    return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
}
static inline float m_quat_len_sq(fxm_quat self) { return m_quat_dot(self, self); }
static inline float m_quat_len(fxm_quat self) { return sqrtf(m_quat_len_sq(self)); }
static inline fxm_quat m_quat_norm(fxm_quat self) {
    float l = m_quat_len(self);
    if (l == 0)
        return QUAT_ID;
    float inv = 1.0f / l;
    return (fxm_quat){self.x * inv, self.y * inv, self.z * inv, self.w * inv};
}
static inline fxm_quat m_quat_scale(fxm_quat self, float s) {
    return (fxm_quat){self.x * s, self.y * s, self.z * s, self.w * s};
}
static inline fxm_quat m_quat_add(fxm_quat a, fxm_quat b) {
    return (fxm_quat){a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w};
}
static inline fxm_quat m_quat_neg(fxm_quat self) {
    return (fxm_quat){-self.x, -self.y, -self.z, -self.w};
}
static inline fxm_quat m_quat_slerp(fxm_quat a, fxm_quat b, float t) {
    fxm_quat end = b;
    float cosine = m_quat_dot(a, b);
    if (cosine < 0) {
        end = m_quat_neg(b);
        cosine = -cosine;
    }
    if (cosine > 0.9995f)
        return nlerp_raw(a, end, t);
    float theta = acosf(m_scalar_clamp(cosine, -1, 1)), sin_theta = sinf(theta),
          wa = sinf((1 - t) * theta) / sin_theta, wb = sinf(t * theta) / sin_theta;
    return m_quat_norm(m_quat_add(m_quat_scale(a, wa), m_quat_scale(end, wb)));
}
static inline fxm_quat m_quat_nlerp(fxm_quat a, fxm_quat b, float t) {
    fxm_quat end = m_quat_dot(a, b) < 0 ? m_quat_neg(b) : b;
    return nlerp_raw(a, end, t);
}
static inline float m_quat_angle(fxm_quat self) {
    return 2 * atan2f(m_vec3_len((fxm_vec3){self.x, self.y, self.z}), fabsf(self.w));
}
static inline fxm_vec3 m_quat_axis(fxm_quat self) {
    fxm_vec3 unit;
    if (!m_vec3_try_norm(&unit, (fxm_vec3){self.x, self.y, self.z}))
        return (fxm_vec3){1, 0, 0};
    return self.w < 0 ? m_vec3_neg(unit) : unit;
}
static inline float m_quat_angle_between(fxm_quat a, fxm_quat b) {
    return m_quat_angle(m_quat_delta(a, b));
}
static inline fxm_mat3 m_quat_to_mat3(fxm_quat self) { return m_mat3_from_quat(self); }
static inline fxm_mat4 m_quat_to_mat4(fxm_quat self) { return m_mat4_from_quat(self); }
static inline int32_t m_quat_eql(fxm_quat a, fxm_quat b) {
    return a.x == b.x && a.y == b.y && a.z == b.z && a.w == b.w;
}
static inline int32_t m_quat_approx_eql(fxm_quat a, fxm_quat b) {
    return m_scalar_approx(a.x, b.x) && m_scalar_approx(a.y, b.y) && m_scalar_approx(a.z, b.z) &&
           m_scalar_approx(a.w, b.w);
}
static inline int32_t m_quat_same_rotation(fxm_quat a, fxm_quat b) {
    return m_scalar_approx_eql(fabsf(m_quat_dot(a, b)), 1, 1e-4f);
}
static inline int32_t m_quat_is_finite(fxm_quat self) {
    return isfinite(self.x) && isfinite(self.y) && isfinite(self.z) && isfinite(self.w);
}
static inline fxm_vec4 m_quat_vec4(fxm_quat self) {
    return (fxm_vec4){self.x, self.y, self.z, self.w};
}
static inline fxm_quat m_quat_from_vec4(fxm_vec4 v) { return (fxm_quat){v.x, v.y, v.z, v.w}; }
static inline fxm_float4 m_quat_array(fxm_quat self) {
    return (fxm_float4){{self.x, self.y, self.z, self.w}};
}
static inline fxm_quat m_quat_from_array(const float *a) {
    return (fxm_quat){a[0], a[1], a[2], a[3]};
}

#endif
