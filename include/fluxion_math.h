// SPDX-License-Identifier: BSL-1.0
#ifndef FLUXION_MATH_H
#define FLUXION_MATH_H
#include <stddef.h>
#include <stdint.h>
#if defined(_WIN32) && defined(FXM_SHARED)
#if defined(FXM_BUILD)
#define FXM_API __declspec(dllexport)
#else
#define FXM_API __declspec(dllimport)
#endif
#else
#define FXM_API
#endif
#ifdef __cplusplus
extern "C" {
#endif
#define FXM_ABI_VERSION 1u
#define FXM_PI 0x1.921fb6p+1f
#define FXM_TAU 0x1.921fb6p+2f
#define FXM_EPSILON 0x1p-23f
#define FXM_RADIANS(x) ((x) * (FXM_PI / 180.0f))
#define FXM_DEGREES(x) ((x) * (180.0f / FXM_PI))
#define FXM_TURNS(x) ((x) * FXM_TAU)
typedef struct fxm_vec2 {
    float x, y;
} fxm_vec2;
typedef struct fxm_vec3 {
    float x, y, z;
} fxm_vec3;
typedef struct fxm_vec4 {
    float x, y, z, w;
} fxm_vec4;
typedef struct fxm_quat {
    float x, y, z, w;
} fxm_quat;
typedef struct fxm_mat2 {
    fxm_vec2 cols[2];
} fxm_mat2;
typedef struct fxm_mat3 {
    fxm_vec3 cols[3];
} fxm_mat3;
typedef struct fxm_mat4 {
    fxm_vec4 cols[4];
} fxm_mat4;
typedef struct fxm_transform {
    fxm_vec3 translation;
    fxm_quat rotation;
    fxm_vec3 scale;
} fxm_transform;
typedef struct fxm_aabb {
    fxm_vec3 min, max;
} fxm_aabb;
typedef struct fxm_sphere {
    fxm_vec3 center;
    float radius;
} fxm_sphere;
typedef struct fxm_plane {
    fxm_vec3 normal;
    float d;
} fxm_plane;
typedef struct fxm_ray {
    fxm_vec3 origin, direction;
} fxm_ray;
typedef struct fxm_frustum {
    fxm_plane planes[6];
} fxm_frustum;
typedef struct fxm_clip {
    uint32_t depth, flip_y, reverse_z;
} fxm_clip;
typedef struct fxm_perspective {
    float fov_y, aspect, near, far;
    fxm_clip clip;
    uint32_t handedness;
} fxm_perspective;
typedef struct fxm_infinite_perspective {
    float fov_y, aspect, near;
    fxm_clip clip;
    uint32_t handedness;
} fxm_infinite_perspective;
typedef struct fxm_frustum_options {
    float left, right, bottom, top, near, far;
    fxm_clip clip;
    uint32_t handedness;
} fxm_frustum_options;
typedef fxm_frustum_options fxm_orthographic;
typedef struct fxm_triangle_hit {
    float t, u, v;
    uint32_t front_facing;
} fxm_triangle_hit;
typedef struct fxm_euler {
    float pitch, yaw, roll;
} fxm_euler;
typedef struct fxm_depth_range {
    float near, far;
} fxm_depth_range;
typedef struct fxm_float2 {
    float values[2];
} fxm_float2;
typedef struct fxm_float3 {
    float values[3];
} fxm_float3;
typedef struct fxm_float4 {
    float values[4];
} fxm_float4;
typedef struct fxm_float16 {
    float values[16];
} fxm_float16;
typedef struct fxm_corners {
    fxm_vec3 values[8];
} fxm_corners;
enum fxm_handedness { FXM_RIGHT = 0, FXM_LEFT = 1 };
enum fxm_depth { FXM_NEG_ONE_TO_ONE = 0, FXM_ZERO_TO_ONE = 1 };
enum fxm_containment { FXM_OUTSIDE = 0, FXM_INTERSECTING = 1, FXM_INSIDE = 2 };
enum fxm_plane_class { FXM_FRONT = 0, FXM_BACK = 1, FXM_ON = 2 };
enum fxm_frustum_side {
    FXM_SIDE_LEFT = 0,
    FXM_SIDE_RIGHT = 1,
    FXM_SIDE_BOTTOM = 2,
    FXM_SIDE_TOP = 3,
    FXM_SIDE_NEAR = 4,
    FXM_SIDE_FAR = 5
};
enum fxm_ease_kind {
    FXM_EASE_LINEAR = 0,
    FXM_EASE_QUAD_IN = 1,
    FXM_EASE_QUAD_OUT = 2,
    FXM_EASE_QUAD_IN_OUT = 3,
    FXM_EASE_CUBIC_IN = 4,
    FXM_EASE_CUBIC_OUT = 5,
    FXM_EASE_CUBIC_IN_OUT = 6,
    FXM_EASE_QUART_IN = 7,
    FXM_EASE_QUART_OUT = 8,
    FXM_EASE_QUART_IN_OUT = 9,
    FXM_EASE_QUINT_IN = 10,
    FXM_EASE_QUINT_OUT = 11,
    FXM_EASE_QUINT_IN_OUT = 12,
    FXM_EASE_SINE_IN = 13,
    FXM_EASE_SINE_OUT = 14,
    FXM_EASE_SINE_IN_OUT = 15,
    FXM_EASE_EXPO_IN = 16,
    FXM_EASE_EXPO_OUT = 17,
    FXM_EASE_EXPO_IN_OUT = 18,
    FXM_EASE_CIRC_IN = 19,
    FXM_EASE_CIRC_OUT = 20,
    FXM_EASE_CIRC_IN_OUT = 21,
    FXM_EASE_BACK_IN = 22,
    FXM_EASE_BACK_OUT = 23,
    FXM_EASE_BACK_IN_OUT = 24,
    FXM_EASE_ELASTIC_IN = 25,
    FXM_EASE_ELASTIC_OUT = 26,
    FXM_EASE_ELASTIC_IN_OUT = 27,
    FXM_EASE_BOUNCE_IN = 28,
    FXM_EASE_BOUNCE_OUT = 29,
    FXM_EASE_BOUNCE_IN_OUT = 30
};
/* Matrices store columns. All scalars are IEEE binary32; no operation allocates.
   Pointers must address the declared type; slices require count readable elements.
   Output may alias input. Optional operations return 1 on success, 0 on absence,
   leaving output unchanged on absence. Indices must be in range.
   Point slices contain count consecutive fxm_vec3 values (equivalent value layouts are accepted). */
FXM_API uint32_t fxm_abi_version(void);
FXM_API void fxm_vec2_init(fxm_vec2 *out, float x, float y);
FXM_API void fxm_vec2_splat(fxm_vec2 *out, float value);
FXM_API void fxm_vec2_array(fxm_float2 *out, const fxm_vec2 *self);
FXM_API void fxm_vec2_from_array(fxm_vec2 *out, const float a[2]);
FXM_API void fxm_vec2_add(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API void fxm_vec2_sub(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API void fxm_vec2_mul(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API void fxm_vec2_div(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API void fxm_vec2_scale(fxm_vec2 *out, const fxm_vec2 *self, float s);
FXM_API void fxm_vec2_neg(fxm_vec2 *out, const fxm_vec2 *self);
FXM_API void fxm_vec2_mul_add(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b, float s);
FXM_API float fxm_vec2_dot(const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API float fxm_vec2_cross_z(const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API void fxm_vec2_perp(fxm_vec2 *out, const fxm_vec2 *self);
FXM_API float fxm_vec2_len_sq(const fxm_vec2 *self);
FXM_API float fxm_vec2_len(const fxm_vec2 *self);
FXM_API float fxm_vec2_dist_sq(const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API float fxm_vec2_dist(const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API void fxm_vec2_norm(fxm_vec2 *out, const fxm_vec2 *self);
FXM_API int32_t fxm_vec2_try_norm(fxm_vec2 *out, const fxm_vec2 *self);
FXM_API void fxm_vec2_clamp_len(fxm_vec2 *out, const fxm_vec2 *self, float max_len);
FXM_API void fxm_vec2_min(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API void fxm_vec2_max(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API void fxm_vec2_clamp(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *low,
                            const fxm_vec2 *high);
FXM_API void fxm_vec2_abs(fxm_vec2 *out, const fxm_vec2 *self);
FXM_API void fxm_vec2_floor(fxm_vec2 *out, const fxm_vec2 *self);
FXM_API void fxm_vec2_ceil(fxm_vec2 *out, const fxm_vec2 *self);
FXM_API void fxm_vec2_round(fxm_vec2 *out, const fxm_vec2 *self);
FXM_API float fxm_vec2_max_comp(const fxm_vec2 *self);
FXM_API float fxm_vec2_min_comp(const fxm_vec2 *self);
FXM_API void fxm_vec2_lerp(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b, float t);
FXM_API void fxm_vec2_reflect(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *normal);
FXM_API void fxm_vec2_project(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *onto);
FXM_API void fxm_vec2_reject(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *from);
FXM_API float fxm_vec2_angle_between(const fxm_vec2 *self, const fxm_vec2 *b);
FXM_API float fxm_vec2_angle(const fxm_vec2 *self);
FXM_API void fxm_vec2_from_angle(fxm_vec2 *out, float radians);
FXM_API void fxm_vec2_rotate(fxm_vec2 *out, const fxm_vec2 *self, float radians);
FXM_API void fxm_vec2_move_towards(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *target,
                                   float max_delta);
FXM_API int32_t fxm_vec2_eql(const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API int32_t fxm_vec2_approx_eql(const fxm_vec2 *a, const fxm_vec2 *b);
FXM_API int32_t fxm_vec2_is_finite(const fxm_vec2 *self);
FXM_API void fxm_vec2_vec3(fxm_vec3 *out, const fxm_vec2 *self, float z);
FXM_API void fxm_vec2_vec4(fxm_vec4 *out, const fxm_vec2 *self, float z, float w);
FXM_API void fxm_vec3_init(fxm_vec3 *out, float x, float y, float z);
FXM_API void fxm_vec3_splat(fxm_vec3 *out, float value);
FXM_API void fxm_vec3_array(fxm_float3 *out, const fxm_vec3 *self);
FXM_API void fxm_vec3_from_array(fxm_vec3 *out, const float a[3]);
FXM_API void fxm_vec3_add(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API void fxm_vec3_sub(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API void fxm_vec3_mul(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API void fxm_vec3_div(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API void fxm_vec3_scale(fxm_vec3 *out, const fxm_vec3 *self, float s);
FXM_API void fxm_vec3_neg(fxm_vec3 *out, const fxm_vec3 *self);
FXM_API void fxm_vec3_mul_add(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b, float s);
FXM_API float fxm_vec3_dot(const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API void fxm_vec3_cross(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API float fxm_vec3_len_sq(const fxm_vec3 *self);
FXM_API float fxm_vec3_len(const fxm_vec3 *self);
FXM_API float fxm_vec3_dist_sq(const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API float fxm_vec3_dist(const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API void fxm_vec3_norm(fxm_vec3 *out, const fxm_vec3 *self);
FXM_API int32_t fxm_vec3_try_norm(fxm_vec3 *out, const fxm_vec3 *self);
FXM_API void fxm_vec3_clamp_len(fxm_vec3 *out, const fxm_vec3 *self, float max_len);
FXM_API void fxm_vec3_min(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API void fxm_vec3_max(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API void fxm_vec3_clamp(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *low,
                            const fxm_vec3 *high);
FXM_API void fxm_vec3_abs(fxm_vec3 *out, const fxm_vec3 *self);
FXM_API void fxm_vec3_floor(fxm_vec3 *out, const fxm_vec3 *self);
FXM_API void fxm_vec3_ceil(fxm_vec3 *out, const fxm_vec3 *self);
FXM_API void fxm_vec3_round(fxm_vec3 *out, const fxm_vec3 *self);
FXM_API float fxm_vec3_max_comp(const fxm_vec3 *self);
FXM_API float fxm_vec3_min_comp(const fxm_vec3 *self);
FXM_API void fxm_vec3_lerp(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b, float t);
FXM_API void fxm_vec3_reflect(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *normal);
FXM_API void fxm_vec3_project(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *onto);
FXM_API void fxm_vec3_reject(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *from);
FXM_API float fxm_vec3_angle_between(const fxm_vec3 *self, const fxm_vec3 *b);
FXM_API void fxm_vec3_move_towards(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *target,
                                   float max_delta);
FXM_API void fxm_vec3_any_perp(fxm_vec3 *out, const fxm_vec3 *self);
FXM_API int32_t fxm_vec3_eql(const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API int32_t fxm_vec3_approx_eql(const fxm_vec3 *a, const fxm_vec3 *b);
FXM_API int32_t fxm_vec3_is_finite(const fxm_vec3 *self);
FXM_API void fxm_vec3_xy(fxm_vec2 *out, const fxm_vec3 *self);
FXM_API void fxm_vec3_vec4(fxm_vec4 *out, const fxm_vec3 *self, float w);
FXM_API void fxm_vec3_point(fxm_vec4 *out, const fxm_vec3 *self);
FXM_API void fxm_vec3_direction(fxm_vec4 *out, const fxm_vec3 *self);
FXM_API void fxm_vec4_init(fxm_vec4 *out, float x, float y, float z, float w);
FXM_API void fxm_vec4_splat(fxm_vec4 *out, float value);
FXM_API void fxm_vec4_array(fxm_float4 *out, const fxm_vec4 *self);
FXM_API void fxm_vec4_from_array(fxm_vec4 *out, const float a[4]);
FXM_API void fxm_vec4_add(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API void fxm_vec4_sub(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API void fxm_vec4_mul(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API void fxm_vec4_div(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API void fxm_vec4_scale(fxm_vec4 *out, const fxm_vec4 *self, float s);
FXM_API void fxm_vec4_neg(fxm_vec4 *out, const fxm_vec4 *self);
FXM_API void fxm_vec4_mul_add(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b, float s);
FXM_API float fxm_vec4_dot(const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API float fxm_vec4_len_sq(const fxm_vec4 *self);
FXM_API float fxm_vec4_len(const fxm_vec4 *self);
FXM_API float fxm_vec4_dist_sq(const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API float fxm_vec4_dist(const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API void fxm_vec4_norm(fxm_vec4 *out, const fxm_vec4 *self);
FXM_API int32_t fxm_vec4_try_norm(fxm_vec4 *out, const fxm_vec4 *self);
FXM_API void fxm_vec4_min(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API void fxm_vec4_max(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API void fxm_vec4_clamp(fxm_vec4 *out, const fxm_vec4 *self, const fxm_vec4 *low,
                            const fxm_vec4 *high);
FXM_API void fxm_vec4_abs(fxm_vec4 *out, const fxm_vec4 *self);
FXM_API void fxm_vec4_floor(fxm_vec4 *out, const fxm_vec4 *self);
FXM_API void fxm_vec4_ceil(fxm_vec4 *out, const fxm_vec4 *self);
FXM_API void fxm_vec4_round(fxm_vec4 *out, const fxm_vec4 *self);
FXM_API float fxm_vec4_max_comp(const fxm_vec4 *self);
FXM_API float fxm_vec4_min_comp(const fxm_vec4 *self);
FXM_API void fxm_vec4_lerp(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b, float t);
FXM_API int32_t fxm_vec4_eql(const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API int32_t fxm_vec4_approx_eql(const fxm_vec4 *a, const fxm_vec4 *b);
FXM_API int32_t fxm_vec4_is_finite(const fxm_vec4 *self);
FXM_API void fxm_vec4_xy(fxm_vec2 *out, const fxm_vec4 *self);
FXM_API void fxm_vec4_xyz(fxm_vec3 *out, const fxm_vec4 *self);
FXM_API int32_t fxm_vec4_perspective_divide(fxm_vec3 *out, const fxm_vec4 *self);
FXM_API void fxm_vec_vec2(fxm_vec2 *out, float x, float y);
FXM_API void fxm_vec_vec3(fxm_vec3 *out, float x, float y, float z);
FXM_API void fxm_vec_vec4(fxm_vec4 *out, float x, float y, float z, float w);
FXM_API float fxm_scalar_radians(float degrees_value);
FXM_API float fxm_scalar_degrees(float radians_value);
FXM_API float fxm_scalar_turns(float turns_value);
FXM_API float fxm_scalar_wrap_angle(float value);
FXM_API float fxm_scalar_angle_delta(float from, float to);
FXM_API float fxm_scalar_lerp_angle(float from, float to, float t);
FXM_API float fxm_scalar_clamp(float value, float low, float high);
FXM_API float fxm_scalar_saturate(float value);
FXM_API float fxm_scalar_lerp(float a, float b, float t);
FXM_API float fxm_scalar_unlerp(float a, float b, float value);
FXM_API float fxm_scalar_remap(float value, float in_low, float in_high, float out_low,
                               float out_high);
FXM_API float fxm_scalar_step(float edge, float value);
FXM_API float fxm_scalar_smoothstep(float low, float high, float value);
FXM_API float fxm_scalar_smootherstep(float low, float high, float value);
FXM_API float fxm_scalar_move_towards(float value, float target, float max_delta);
FXM_API float fxm_scalar_damp(float current, float target, float half_life, float dt);
FXM_API int32_t fxm_scalar_approx_eql(float a, float b, float tolerance);
FXM_API int32_t fxm_scalar_approx(float a, float b);
FXM_API float fxm_scalar_sign(float value);
FXM_API void fxm_clip_reversed(fxm_clip *out, const fxm_clip *self);
FXM_API void fxm_clip_depth_range(fxm_depth_range *out, const fxm_clip *self);
FXM_API void fxm_projection_perspective(fxm_mat4 *out, const fxm_perspective *opts);
FXM_API void fxm_projection_infinite_perspective(fxm_mat4 *out,
                                                 const fxm_infinite_perspective *opts);
FXM_API void fxm_projection_frustum(fxm_mat4 *out, const fxm_frustum_options *opts);
FXM_API void fxm_projection_orthographic(fxm_mat4 *out, const fxm_orthographic *opts);
FXM_API void fxm_projection_screen(fxm_mat4 *out, float width, float height, const fxm_clip *clip);
FXM_API void fxm_projection_look_at(fxm_mat4 *out, const fxm_vec3 *eye, const fxm_vec3 *target,
                                    const fxm_vec3 *up, uint32_t handedness);
FXM_API void fxm_projection_look_towards(fxm_mat4 *out, const fxm_vec3 *eye,
                                         const fxm_vec3 *direction, const fxm_vec3 *up,
                                         uint32_t handedness);
FXM_API int32_t fxm_projection_unproject(fxm_vec3 *out, const fxm_mat4 *inverse_view_proj,
                                         const fxm_vec3 *ndc);
FXM_API void fxm_projection_pixel_to_ndc(fxm_vec2 *out, const fxm_vec2 *pixel, float width,
                                         float height, const fxm_clip *clip);
FXM_API void fxm_mat2_from_cols(fxm_mat2 *out, const fxm_vec2 *c0, const fxm_vec2 *c1);
FXM_API void fxm_mat2_from_rows(fxm_mat2 *out, const fxm_vec2 *r0, const fxm_vec2 *r1);
FXM_API float fxm_mat2_at(const fxm_mat2 *self, size_t row_index, size_t col);
FXM_API void fxm_mat2_row(fxm_vec2 *out, const fxm_mat2 *self, size_t i);
FXM_API void fxm_mat2_from_angle(fxm_mat2 *out, float radians);
FXM_API void fxm_mat2_from_scale(fxm_mat2 *out, const fxm_vec2 *s);
FXM_API void fxm_mat2_mul(fxm_mat2 *out, const fxm_mat2 *a, const fxm_mat2 *b);
FXM_API void fxm_mat2_mul_vec2(fxm_vec2 *out, const fxm_mat2 *self, const fxm_vec2 *v);
FXM_API void fxm_mat2_scale(fxm_mat2 *out, const fxm_mat2 *self, float s);
FXM_API void fxm_mat2_transpose(fxm_mat2 *out, const fxm_mat2 *self);
FXM_API float fxm_mat2_det(const fxm_mat2 *self);
FXM_API int32_t fxm_mat2_inverse(fxm_mat2 *out, const fxm_mat2 *self);
FXM_API int32_t fxm_mat2_eql(const fxm_mat2 *a, const fxm_mat2 *b);
FXM_API int32_t fxm_mat2_approx_eql(const fxm_mat2 *a, const fxm_mat2 *b);
FXM_API void fxm_mat3_from_cols(fxm_mat3 *out, const fxm_vec3 *c0, const fxm_vec3 *c1,
                                const fxm_vec3 *c2);
FXM_API void fxm_mat3_from_rows(fxm_mat3 *out, const fxm_vec3 *r0, const fxm_vec3 *r1,
                                const fxm_vec3 *r2);
FXM_API float fxm_mat3_at(const fxm_mat3 *self, size_t row_index, size_t col);
FXM_API void fxm_mat3_row(fxm_vec3 *out, const fxm_mat3 *self, size_t i);
FXM_API void fxm_mat3_from_scale(fxm_mat3 *out, const fxm_vec3 *s);
FXM_API void fxm_mat3_from_quat(fxm_mat3 *out, const fxm_quat *q);
FXM_API void fxm_mat3_from_axis_angle(fxm_mat3 *out, const fxm_vec3 *axis, float radians);
FXM_API void fxm_mat3_mul(fxm_mat3 *out, const fxm_mat3 *a, const fxm_mat3 *b);
FXM_API void fxm_mat3_mul_vec3(fxm_vec3 *out, const fxm_mat3 *self, const fxm_vec3 *v);
FXM_API void fxm_mat3_scale(fxm_mat3 *out, const fxm_mat3 *self, float s);
FXM_API void fxm_mat3_transpose(fxm_mat3 *out, const fxm_mat3 *self);
FXM_API float fxm_mat3_det(const fxm_mat3 *self);
FXM_API int32_t fxm_mat3_inverse(fxm_mat3 *out, const fxm_mat3 *self);
FXM_API int32_t fxm_mat3_normal_matrix(fxm_mat3 *out, const fxm_mat3 *self);
FXM_API void fxm_mat3_mat4(fxm_mat4 *out, const fxm_mat3 *self);
FXM_API int32_t fxm_mat3_eql(const fxm_mat3 *a, const fxm_mat3 *b);
FXM_API int32_t fxm_mat3_approx_eql(const fxm_mat3 *a, const fxm_mat3 *b);
FXM_API void fxm_mat4_from_cols(fxm_mat4 *out, const fxm_vec4 *c0, const fxm_vec4 *c1,
                                const fxm_vec4 *c2, const fxm_vec4 *c3);
FXM_API void fxm_mat4_from_rows(fxm_mat4 *out, const fxm_vec4 *r0, const fxm_vec4 *r1,
                                const fxm_vec4 *r2, const fxm_vec4 *r3);
FXM_API float fxm_mat4_at(const fxm_mat4 *self, size_t row_index, size_t col);
FXM_API void fxm_mat4_row(fxm_vec4 *out, const fxm_mat4 *self, size_t i);
FXM_API void fxm_mat4_from_translation(fxm_mat4 *out, const fxm_vec3 *t);
FXM_API void fxm_mat4_from_scale(fxm_mat4 *out, const fxm_vec3 *s);
FXM_API void fxm_mat4_from_quat(fxm_mat4 *out, const fxm_quat *q);
FXM_API void fxm_mat4_from_axis_angle(fxm_mat4 *out, const fxm_vec3 *axis, float radians);
FXM_API void fxm_mat4_from_trs(fxm_mat4 *out, const fxm_vec3 *position, const fxm_quat *rotation,
                               const fxm_vec3 *s);
FXM_API void fxm_mat4_mul(fxm_mat4 *out, const fxm_mat4 *a, const fxm_mat4 *b);
FXM_API void fxm_mat4_mul_vec4(fxm_vec4 *out, const fxm_mat4 *self, const fxm_vec4 *v);
FXM_API void fxm_mat4_mul_point(fxm_vec3 *out, const fxm_mat4 *self, const fxm_vec3 *v);
FXM_API void fxm_mat4_mul_dir(fxm_vec3 *out, const fxm_mat4 *self, const fxm_vec3 *v);
FXM_API int32_t fxm_mat4_project(fxm_vec3 *out, const fxm_mat4 *self, const fxm_vec3 *v);
FXM_API void fxm_mat4_scale_by(fxm_mat4 *out, const fxm_mat4 *self, float s);
FXM_API void fxm_mat4_add(fxm_mat4 *out, const fxm_mat4 *a, const fxm_mat4 *b);
FXM_API void fxm_mat4_transpose(fxm_mat4 *out, const fxm_mat4 *self);
FXM_API void fxm_mat4_mat3(fxm_mat3 *out, const fxm_mat4 *self);
FXM_API void fxm_mat4_translation(fxm_vec3 *out, const fxm_mat4 *self);
FXM_API void fxm_mat4_scale_of(fxm_vec3 *out, const fxm_mat4 *self);
FXM_API int32_t fxm_mat4_normal_matrix(fxm_mat3 *out, const fxm_mat4 *self);
FXM_API float fxm_mat4_det(const fxm_mat4 *self);
FXM_API int32_t fxm_mat4_inverse(fxm_mat4 *out, const fxm_mat4 *self);
FXM_API int32_t fxm_mat4_inverse_affine(fxm_mat4 *out, const fxm_mat4 *self);
FXM_API void fxm_mat4_inverse_rigid(fxm_mat4 *out, const fxm_mat4 *self);
FXM_API void fxm_mat4_array(fxm_float16 *out, const fxm_mat4 *self);
FXM_API void fxm_mat4_from_array(fxm_mat4 *out, const float a[16]);
FXM_API int32_t fxm_mat4_eql(const fxm_mat4 *a, const fxm_mat4 *b);
FXM_API int32_t fxm_mat4_approx_eql(const fxm_mat4 *a, const fxm_mat4 *b);
FXM_API int32_t fxm_mat4_is_finite(const fxm_mat4 *self);
FXM_API float fxm_ease_linear(float t);
FXM_API float fxm_ease_quad_in(float t);
FXM_API float fxm_ease_quad_out(float t);
FXM_API float fxm_ease_quad_in_out(float t);
FXM_API float fxm_ease_cubic_in(float t);
FXM_API float fxm_ease_cubic_out(float t);
FXM_API float fxm_ease_cubic_in_out(float t);
FXM_API float fxm_ease_quart_in(float t);
FXM_API float fxm_ease_quart_out(float t);
FXM_API float fxm_ease_quart_in_out(float t);
FXM_API float fxm_ease_quint_in(float t);
FXM_API float fxm_ease_quint_out(float t);
FXM_API float fxm_ease_quint_in_out(float t);
FXM_API float fxm_ease_sine_in(float t);
FXM_API float fxm_ease_sine_out(float t);
FXM_API float fxm_ease_sine_in_out(float t);
FXM_API float fxm_ease_expo_in(float t);
FXM_API float fxm_ease_expo_out(float t);
FXM_API float fxm_ease_expo_in_out(float t);
FXM_API float fxm_ease_circ_in(float t);
FXM_API float fxm_ease_circ_out(float t);
FXM_API float fxm_ease_circ_in_out(float t);
FXM_API float fxm_ease_back_in(float t);
FXM_API float fxm_ease_back_out(float t);
FXM_API float fxm_ease_back_in_out(float t);
FXM_API float fxm_ease_elastic_in(float t);
FXM_API float fxm_ease_elastic_out(float t);
FXM_API float fxm_ease_elastic_in_out(float t);
FXM_API float fxm_ease_bounce_out(float t);
FXM_API float fxm_ease_bounce_in(float t);
FXM_API float fxm_ease_bounce_in_out(float t);
FXM_API float fxm_ease_apply(uint32_t self, float t);
FXM_API int32_t fxm_ease_overshoots(uint32_t self);
FXM_API int32_t fxm_ease_is_monotonic(uint32_t self);
FXM_API void fxm_aabb_init(fxm_aabb *out, const fxm_vec3 *min_corner, const fxm_vec3 *max_corner);
FXM_API void fxm_aabb_from_center_extents(fxm_aabb *out, const fxm_vec3 *centre,
                                          const fxm_vec3 *half_size);
FXM_API void fxm_aabb_from_points(fxm_aabb *out, const void *points, size_t points_count);
FXM_API void fxm_aabb_center(fxm_vec3 *out, const fxm_aabb *self);
FXM_API void fxm_aabb_extents(fxm_vec3 *out, const fxm_aabb *self);
FXM_API void fxm_aabb_size(fxm_vec3 *out, const fxm_aabb *self);
FXM_API int32_t fxm_aabb_is_empty(const fxm_aabb *self);
FXM_API float fxm_aabb_volume(const fxm_aabb *self);
FXM_API float fxm_aabb_surface_area(const fxm_aabb *self);
FXM_API void fxm_aabb_corners(fxm_corners *out, const fxm_aabb *self);
FXM_API int32_t fxm_aabb_contains(const fxm_aabb *self, const fxm_vec3 *p);
FXM_API int32_t fxm_aabb_contains_aabb(const fxm_aabb *self, const fxm_aabb *other);
FXM_API int32_t fxm_aabb_intersects(const fxm_aabb *a, const fxm_aabb *b);
FXM_API void fxm_aabb_expand(fxm_aabb *out, const fxm_aabb *self, const fxm_vec3 *p);
FXM_API void fxm_aabb_grow(fxm_aabb *out, const fxm_aabb *self, float amount);
FXM_API void fxm_aabb_union_with(fxm_aabb *out, const fxm_aabb *a, const fxm_aabb *b);
FXM_API void fxm_aabb_intersection(fxm_aabb *out, const fxm_aabb *a, const fxm_aabb *b);
FXM_API void fxm_aabb_closest_point(fxm_vec3 *out, const fxm_aabb *self, const fxm_vec3 *p);
FXM_API float fxm_aabb_distance(const fxm_aabb *self, const fxm_vec3 *p);
FXM_API float fxm_aabb_distance_sq(const fxm_aabb *self, const fxm_vec3 *p);
FXM_API void fxm_aabb_transformed(fxm_aabb *out, const fxm_aabb *self, const fxm_mat4 *m);
FXM_API int32_t fxm_aabb_eql(const fxm_aabb *a, const fxm_aabb *b);
FXM_API int32_t fxm_aabb_approx_eql(const fxm_aabb *a, const fxm_aabb *b);
FXM_API void fxm_sphere_init(fxm_sphere *out, const fxm_vec3 *centre, float r);
FXM_API void fxm_sphere_from_points(fxm_sphere *out, const void *points, size_t points_count);
FXM_API void fxm_sphere_from_aabb(fxm_sphere *out, const fxm_aabb *box);
FXM_API void fxm_sphere_aabb(fxm_aabb *out, const fxm_sphere *self);
FXM_API int32_t fxm_sphere_is_empty(const fxm_sphere *self);
FXM_API int32_t fxm_sphere_contains(const fxm_sphere *self, const fxm_vec3 *p);
FXM_API int32_t fxm_sphere_contains_sphere(const fxm_sphere *self, const fxm_sphere *other);
FXM_API int32_t fxm_sphere_intersects(const fxm_sphere *a, const fxm_sphere *b);
FXM_API int32_t fxm_sphere_intersects_aabb(const fxm_sphere *self, const fxm_aabb *box);
FXM_API void fxm_sphere_closest_point(fxm_vec3 *out, const fxm_sphere *self, const fxm_vec3 *p);
FXM_API float fxm_sphere_distance(const fxm_sphere *self, const fxm_vec3 *p);
FXM_API void fxm_sphere_transformed(fxm_sphere *out, const fxm_sphere *self, const fxm_mat4 *m);
FXM_API int32_t fxm_sphere_eql(const fxm_sphere *a, const fxm_sphere *b);
FXM_API int32_t fxm_sphere_approx_eql(const fxm_sphere *a, const fxm_sphere *b);
FXM_API void fxm_plane_init(fxm_plane *out, const fxm_vec3 *unit_normal,
                            float distance_from_origin);
FXM_API void fxm_plane_from_point_normal(fxm_plane *out, const fxm_vec3 *point,
                                         const fxm_vec3 *normal);
FXM_API void fxm_plane_from_points(fxm_plane *out, const fxm_vec3 *a, const fxm_vec3 *b,
                                   const fxm_vec3 *c);
FXM_API void fxm_plane_normalized(fxm_plane *out, const fxm_plane *self);
FXM_API float fxm_plane_distance(const fxm_plane *self, const fxm_vec3 *p);
FXM_API uint32_t fxm_plane_classify(const fxm_plane *self, const fxm_vec3 *p, float tolerance);
FXM_API void fxm_plane_project(fxm_vec3 *out, const fxm_plane *self, const fxm_vec3 *p);
FXM_API void fxm_plane_reflect_point(fxm_vec3 *out, const fxm_plane *self, const fxm_vec3 *p);
FXM_API void fxm_plane_flipped(fxm_plane *out, const fxm_plane *self);
FXM_API int32_t fxm_plane_approx_eql(const fxm_plane *a, const fxm_plane *b);
FXM_API void fxm_ray_init(fxm_ray *out, const fxm_vec3 *origin, const fxm_vec3 *direction);
FXM_API void fxm_ray_between(fxm_ray *out, const fxm_vec3 *from, const fxm_vec3 *to);
FXM_API void fxm_ray_at(fxm_vec3 *out, const fxm_ray *self, float t);
FXM_API void fxm_ray_closest_point(fxm_vec3 *out, const fxm_ray *self, const fxm_vec3 *p);
FXM_API float fxm_ray_distance(const fxm_ray *self, const fxm_vec3 *p);
FXM_API int32_t fxm_ray_intersect_plane(float *out, const fxm_ray *self, const fxm_plane *plane);
FXM_API int32_t fxm_ray_intersect_sphere(float *out, const fxm_ray *self, const fxm_sphere *sphere);
FXM_API int32_t fxm_ray_intersect_aabb(float *out, const fxm_ray *self, const fxm_aabb *box);
FXM_API int32_t fxm_ray_intersect_triangle(fxm_triangle_hit *out, const fxm_ray *self,
                                           const fxm_vec3 *a, const fxm_vec3 *b, const fxm_vec3 *c);
FXM_API int32_t fxm_ray_through_pixel(fxm_ray *out, const fxm_mat4 *inverse_view_proj,
                                      const fxm_vec2 *pixel, float width, float height,
                                      const fxm_clip *clip);
FXM_API int32_t fxm_ray_approx_eql(const fxm_ray *a, const fxm_ray *b);
FXM_API void fxm_frustum_from_view_projection(fxm_frustum *out, const fxm_mat4 *m,
                                              const fxm_clip *clip);
FXM_API void fxm_frustum_plane(fxm_plane *out, const fxm_frustum *self, uint32_t side);
FXM_API int32_t fxm_frustum_contains_point(const fxm_frustum *self, const fxm_vec3 *p);
FXM_API uint32_t fxm_frustum_test_sphere(const fxm_frustum *self, const fxm_sphere *sphere);
FXM_API uint32_t fxm_frustum_test_aabb(const fxm_frustum *self, const fxm_aabb *box);
FXM_API int32_t fxm_frustum_intersects_aabb(const fxm_frustum *self, const fxm_aabb *box);
FXM_API int32_t fxm_frustum_intersects_sphere(const fxm_frustum *self, const fxm_sphere *sphere);
FXM_API void fxm_transform_init(fxm_transform *out, const fxm_vec3 *translation,
                                const fxm_quat *rotation, const fxm_vec3 *s);
FXM_API void fxm_transform_from_translation(fxm_transform *out, const fxm_vec3 *t);
FXM_API void fxm_transform_from_rotation(fxm_transform *out, const fxm_quat *r);
FXM_API void fxm_transform_from_scale(fxm_transform *out, const fxm_vec3 *s);
FXM_API void fxm_transform_from_uniform_scale(fxm_transform *out, float s);
FXM_API void fxm_transform_from_mat4(fxm_transform *out, const fxm_mat4 *m);
FXM_API void fxm_transform_to_mat4(fxm_mat4 *out, const fxm_transform *self);
FXM_API void fxm_transform_to_mat3(fxm_mat3 *out, const fxm_transform *self);
FXM_API void fxm_transform_apply(fxm_vec3 *out, const fxm_transform *self, const fxm_vec3 *p);
FXM_API void fxm_transform_apply_dir(fxm_vec3 *out, const fxm_transform *self, const fxm_vec3 *d);
FXM_API void fxm_transform_apply_inverse(fxm_vec3 *out, const fxm_transform *self,
                                         const fxm_vec3 *p);
FXM_API void fxm_transform_mul(fxm_transform *out, const fxm_transform *a, const fxm_transform *b);
FXM_API void fxm_transform_inverse(fxm_transform *out, const fxm_transform *self);
FXM_API void fxm_transform_relative_to(fxm_transform *out, const fxm_transform *self,
                                       const fxm_transform *parent);
FXM_API void fxm_transform_translated(fxm_transform *out, const fxm_transform *self,
                                      const fxm_vec3 *delta);
FXM_API void fxm_transform_moved_locally(fxm_transform *out, const fxm_transform *self,
                                         const fxm_vec3 *delta);
FXM_API void fxm_transform_rotated(fxm_transform *out, const fxm_transform *self,
                                   const fxm_quat *q);
FXM_API void fxm_transform_scaled_by(fxm_transform *out, const fxm_transform *self,
                                     const fxm_vec3 *s);
FXM_API void fxm_transform_right(fxm_vec3 *out, const fxm_transform *self);
FXM_API void fxm_transform_up(fxm_vec3 *out, const fxm_transform *self);
FXM_API void fxm_transform_forward(fxm_vec3 *out, const fxm_transform *self);
FXM_API void fxm_transform_back(fxm_vec3 *out, const fxm_transform *self);
FXM_API void fxm_transform_facing(fxm_transform *out, const fxm_transform *self,
                                  const fxm_vec3 *target, const fxm_vec3 *up_hint);
FXM_API void fxm_transform_lerp(fxm_transform *out, const fxm_transform *a, const fxm_transform *b,
                                float t);
FXM_API void fxm_transform_lerp_fast(fxm_transform *out, const fxm_transform *a,
                                     const fxm_transform *b, float t);
FXM_API int32_t fxm_transform_eql(const fxm_transform *a, const fxm_transform *b);
FXM_API int32_t fxm_transform_approx_eql(const fxm_transform *a, const fxm_transform *b);
FXM_API int32_t fxm_transform_is_finite(const fxm_transform *self);
FXM_API int32_t fxm_transform_has_uniform_scale(const fxm_transform *self);
FXM_API void fxm_quat_init(fxm_quat *out, float x, float y, float z, float w);
FXM_API void fxm_quat_from_axis_angle(fxm_quat *out, const fxm_vec3 *rotation_axis, float radians);
FXM_API void fxm_quat_from_euler(fxm_quat *out, float pitch, float yaw, float roll);
FXM_API void fxm_quat_to_euler(fxm_euler *out, const fxm_quat *self);
FXM_API void fxm_quat_from_to(fxm_quat *out, const fxm_vec3 *from, const fxm_vec3 *to);
FXM_API void fxm_quat_from_mat3(fxm_quat *out, const fxm_mat3 *m);
FXM_API void fxm_quat_from_mat4(fxm_quat *out, const fxm_mat4 *m);
FXM_API void fxm_quat_mul(fxm_quat *out, const fxm_quat *a, const fxm_quat *b);
FXM_API void fxm_quat_rotate(fxm_vec3 *out, const fxm_quat *self, const fxm_vec3 *v);
FXM_API void fxm_quat_unrotate(fxm_vec3 *out, const fxm_quat *self, const fxm_vec3 *v);
FXM_API void fxm_quat_conj(fxm_quat *out, const fxm_quat *self);
FXM_API void fxm_quat_inverse(fxm_quat *out, const fxm_quat *self);
FXM_API void fxm_quat_delta(fxm_quat *out, const fxm_quat *from, const fxm_quat *to);
FXM_API float fxm_quat_dot(const fxm_quat *a, const fxm_quat *b);
FXM_API float fxm_quat_len_sq(const fxm_quat *self);
FXM_API float fxm_quat_len(const fxm_quat *self);
FXM_API void fxm_quat_norm(fxm_quat *out, const fxm_quat *self);
FXM_API void fxm_quat_scale(fxm_quat *out, const fxm_quat *self, float s);
FXM_API void fxm_quat_add(fxm_quat *out, const fxm_quat *a, const fxm_quat *b);
FXM_API void fxm_quat_neg(fxm_quat *out, const fxm_quat *self);
FXM_API void fxm_quat_slerp(fxm_quat *out, const fxm_quat *a, const fxm_quat *b, float t);
FXM_API void fxm_quat_nlerp(fxm_quat *out, const fxm_quat *a, const fxm_quat *b, float t);
FXM_API float fxm_quat_angle(const fxm_quat *self);
FXM_API void fxm_quat_axis(fxm_vec3 *out, const fxm_quat *self);
FXM_API float fxm_quat_angle_between(const fxm_quat *a, const fxm_quat *b);
FXM_API void fxm_quat_to_mat3(fxm_mat3 *out, const fxm_quat *self);
FXM_API void fxm_quat_to_mat4(fxm_mat4 *out, const fxm_quat *self);
FXM_API int32_t fxm_quat_eql(const fxm_quat *a, const fxm_quat *b);
FXM_API int32_t fxm_quat_approx_eql(const fxm_quat *a, const fxm_quat *b);
FXM_API int32_t fxm_quat_same_rotation(const fxm_quat *a, const fxm_quat *b);
FXM_API int32_t fxm_quat_is_finite(const fxm_quat *self);
FXM_API void fxm_quat_vec4(fxm_vec4 *out, const fxm_quat *self);
FXM_API void fxm_quat_from_vec4(fxm_quat *out, const fxm_vec4 *v);
FXM_API void fxm_quat_array(fxm_float4 *out, const fxm_quat *self);
FXM_API void fxm_quat_from_array(fxm_quat *out, const float a[4]);
#ifdef __cplusplus
}
#endif
#endif
