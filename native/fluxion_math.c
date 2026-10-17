// SPDX-License-Identifier: BSL-1.0
#include "fluxion_math_impl.h"
uint32_t fxm_abi_version(void) { return FXM_ABI_VERSION; }
void fxm_vec2_init(fxm_vec2 *out, float x, float y) { *out = m_vec2_init(x, y); }
void fxm_vec2_splat(fxm_vec2 *out, float value) { *out = m_vec2_splat(value); }
void fxm_vec2_array(fxm_float2 *out, const fxm_vec2 *self) { *out = m_vec2_array(*self); }
void fxm_vec2_from_array(fxm_vec2 *out, const float *a) { *out = m_vec2_from_array(a); }
void fxm_vec2_add(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b) {
    *out = m_vec2_add(*a, *b);
}
void fxm_vec2_sub(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b) {
    *out = m_vec2_sub(*a, *b);
}
void fxm_vec2_mul(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b) {
    *out = m_vec2_mul(*a, *b);
}
void fxm_vec2_div(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b) {
    *out = m_vec2_div(*a, *b);
}
void fxm_vec2_scale(fxm_vec2 *out, const fxm_vec2 *self, float s) { *out = m_vec2_scale(*self, s); }
void fxm_vec2_neg(fxm_vec2 *out, const fxm_vec2 *self) { *out = m_vec2_neg(*self); }
void fxm_vec2_mul_add(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b, float s) {
    *out = m_vec2_mul_add(*a, *b, s);
}
float fxm_vec2_dot(const fxm_vec2 *a, const fxm_vec2 *b) { return m_vec2_dot(*a, *b); }
float fxm_vec2_cross_z(const fxm_vec2 *a, const fxm_vec2 *b) { return m_vec2_cross_z(*a, *b); }
void fxm_vec2_perp(fxm_vec2 *out, const fxm_vec2 *self) { *out = m_vec2_perp(*self); }
float fxm_vec2_len_sq(const fxm_vec2 *self) { return m_vec2_len_sq(*self); }
float fxm_vec2_len(const fxm_vec2 *self) { return m_vec2_len(*self); }
float fxm_vec2_dist_sq(const fxm_vec2 *a, const fxm_vec2 *b) { return m_vec2_dist_sq(*a, *b); }
float fxm_vec2_dist(const fxm_vec2 *a, const fxm_vec2 *b) { return m_vec2_dist(*a, *b); }
void fxm_vec2_norm(fxm_vec2 *out, const fxm_vec2 *self) { *out = m_vec2_norm(*self); }
int32_t fxm_vec2_try_norm(fxm_vec2 *out, const fxm_vec2 *self) {
    return m_vec2_try_norm(out, *self);
}
void fxm_vec2_clamp_len(fxm_vec2 *out, const fxm_vec2 *self, float max_len) {
    *out = m_vec2_clamp_len(*self, max_len);
}
void fxm_vec2_min(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b) {
    *out = m_vec2_min(*a, *b);
}
void fxm_vec2_max(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b) {
    *out = m_vec2_max(*a, *b);
}
void fxm_vec2_clamp(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *low,
                    const fxm_vec2 *high) {
    *out = m_vec2_clamp(*self, *low, *high);
}
void fxm_vec2_abs(fxm_vec2 *out, const fxm_vec2 *self) { *out = m_vec2_abs(*self); }
void fxm_vec2_floor(fxm_vec2 *out, const fxm_vec2 *self) { *out = m_vec2_floor(*self); }
void fxm_vec2_ceil(fxm_vec2 *out, const fxm_vec2 *self) { *out = m_vec2_ceil(*self); }
void fxm_vec2_round(fxm_vec2 *out, const fxm_vec2 *self) { *out = m_vec2_round(*self); }
float fxm_vec2_max_comp(const fxm_vec2 *self) { return m_vec2_max_comp(*self); }
float fxm_vec2_min_comp(const fxm_vec2 *self) { return m_vec2_min_comp(*self); }
void fxm_vec2_lerp(fxm_vec2 *out, const fxm_vec2 *a, const fxm_vec2 *b, float t) {
    *out = m_vec2_lerp(*a, *b, t);
}
void fxm_vec2_reflect(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *normal) {
    *out = m_vec2_reflect(*self, *normal);
}
void fxm_vec2_project(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *onto) {
    *out = m_vec2_project(*self, *onto);
}
void fxm_vec2_reject(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *from) {
    *out = m_vec2_reject(*self, *from);
}
float fxm_vec2_angle_between(const fxm_vec2 *self, const fxm_vec2 *b) {
    return m_vec2_angle_between(*self, *b);
}
float fxm_vec2_angle(const fxm_vec2 *self) { return m_vec2_angle(*self); }
void fxm_vec2_from_angle(fxm_vec2 *out, float radians) { *out = m_vec2_from_angle(radians); }
void fxm_vec2_rotate(fxm_vec2 *out, const fxm_vec2 *self, float radians) {
    *out = m_vec2_rotate(*self, radians);
}
void fxm_vec2_move_towards(fxm_vec2 *out, const fxm_vec2 *self, const fxm_vec2 *target,
                           float max_delta) {
    *out = m_vec2_move_towards(*self, *target, max_delta);
}
int32_t fxm_vec2_eql(const fxm_vec2 *a, const fxm_vec2 *b) { return m_vec2_eql(*a, *b); }
int32_t fxm_vec2_approx_eql(const fxm_vec2 *a, const fxm_vec2 *b) {
    return m_vec2_approx_eql(*a, *b);
}
int32_t fxm_vec2_is_finite(const fxm_vec2 *self) { return m_vec2_is_finite(*self); }
void fxm_vec2_vec3(fxm_vec3 *out, const fxm_vec2 *self, float z) { *out = m_vec2_vec3(*self, z); }
void fxm_vec2_vec4(fxm_vec4 *out, const fxm_vec2 *self, float z, float w) {
    *out = m_vec2_vec4(*self, z, w);
}
void fxm_vec3_init(fxm_vec3 *out, float x, float y, float z) { *out = m_vec3_init(x, y, z); }
void fxm_vec3_splat(fxm_vec3 *out, float value) { *out = m_vec3_splat(value); }
void fxm_vec3_array(fxm_float3 *out, const fxm_vec3 *self) { *out = m_vec3_array(*self); }
void fxm_vec3_from_array(fxm_vec3 *out, const float *a) { *out = m_vec3_from_array(a); }
void fxm_vec3_add(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b) {
    *out = m_vec3_add(*a, *b);
}
void fxm_vec3_sub(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b) {
    *out = m_vec3_sub(*a, *b);
}
void fxm_vec3_mul(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b) {
    *out = m_vec3_mul(*a, *b);
}
void fxm_vec3_div(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b) {
    *out = m_vec3_div(*a, *b);
}
void fxm_vec3_scale(fxm_vec3 *out, const fxm_vec3 *self, float s) { *out = m_vec3_scale(*self, s); }
void fxm_vec3_neg(fxm_vec3 *out, const fxm_vec3 *self) { *out = m_vec3_neg(*self); }
void fxm_vec3_mul_add(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b, float s) {
    *out = m_vec3_mul_add(*a, *b, s);
}
float fxm_vec3_dot(const fxm_vec3 *a, const fxm_vec3 *b) { return m_vec3_dot(*a, *b); }
void fxm_vec3_cross(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b) {
    *out = m_vec3_cross(*a, *b);
}
float fxm_vec3_len_sq(const fxm_vec3 *self) { return m_vec3_len_sq(*self); }
float fxm_vec3_len(const fxm_vec3 *self) { return m_vec3_len(*self); }
float fxm_vec3_dist_sq(const fxm_vec3 *a, const fxm_vec3 *b) { return m_vec3_dist_sq(*a, *b); }
float fxm_vec3_dist(const fxm_vec3 *a, const fxm_vec3 *b) { return m_vec3_dist(*a, *b); }
void fxm_vec3_norm(fxm_vec3 *out, const fxm_vec3 *self) { *out = m_vec3_norm(*self); }
int32_t fxm_vec3_try_norm(fxm_vec3 *out, const fxm_vec3 *self) {
    return m_vec3_try_norm(out, *self);
}
void fxm_vec3_clamp_len(fxm_vec3 *out, const fxm_vec3 *self, float max_len) {
    *out = m_vec3_clamp_len(*self, max_len);
}
void fxm_vec3_min(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b) {
    *out = m_vec3_min(*a, *b);
}
void fxm_vec3_max(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b) {
    *out = m_vec3_max(*a, *b);
}
void fxm_vec3_clamp(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *low,
                    const fxm_vec3 *high) {
    *out = m_vec3_clamp(*self, *low, *high);
}
void fxm_vec3_abs(fxm_vec3 *out, const fxm_vec3 *self) { *out = m_vec3_abs(*self); }
void fxm_vec3_floor(fxm_vec3 *out, const fxm_vec3 *self) { *out = m_vec3_floor(*self); }
void fxm_vec3_ceil(fxm_vec3 *out, const fxm_vec3 *self) { *out = m_vec3_ceil(*self); }
void fxm_vec3_round(fxm_vec3 *out, const fxm_vec3 *self) { *out = m_vec3_round(*self); }
float fxm_vec3_max_comp(const fxm_vec3 *self) { return m_vec3_max_comp(*self); }
float fxm_vec3_min_comp(const fxm_vec3 *self) { return m_vec3_min_comp(*self); }
void fxm_vec3_lerp(fxm_vec3 *out, const fxm_vec3 *a, const fxm_vec3 *b, float t) {
    *out = m_vec3_lerp(*a, *b, t);
}
void fxm_vec3_reflect(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *normal) {
    *out = m_vec3_reflect(*self, *normal);
}
void fxm_vec3_project(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *onto) {
    *out = m_vec3_project(*self, *onto);
}
void fxm_vec3_reject(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *from) {
    *out = m_vec3_reject(*self, *from);
}
float fxm_vec3_angle_between(const fxm_vec3 *self, const fxm_vec3 *b) {
    return m_vec3_angle_between(*self, *b);
}
void fxm_vec3_move_towards(fxm_vec3 *out, const fxm_vec3 *self, const fxm_vec3 *target,
                           float max_delta) {
    *out = m_vec3_move_towards(*self, *target, max_delta);
}
void fxm_vec3_any_perp(fxm_vec3 *out, const fxm_vec3 *self) { *out = m_vec3_any_perp(*self); }
int32_t fxm_vec3_eql(const fxm_vec3 *a, const fxm_vec3 *b) { return m_vec3_eql(*a, *b); }
int32_t fxm_vec3_approx_eql(const fxm_vec3 *a, const fxm_vec3 *b) {
    return m_vec3_approx_eql(*a, *b);
}
int32_t fxm_vec3_is_finite(const fxm_vec3 *self) { return m_vec3_is_finite(*self); }
void fxm_vec3_xy(fxm_vec2 *out, const fxm_vec3 *self) { *out = m_vec3_xy(*self); }
void fxm_vec3_vec4(fxm_vec4 *out, const fxm_vec3 *self, float w) { *out = m_vec3_vec4(*self, w); }
void fxm_vec3_point(fxm_vec4 *out, const fxm_vec3 *self) { *out = m_vec3_point(*self); }
void fxm_vec3_direction(fxm_vec4 *out, const fxm_vec3 *self) { *out = m_vec3_direction(*self); }
void fxm_vec4_init(fxm_vec4 *out, float x, float y, float z, float w) {
    *out = m_vec4_init(x, y, z, w);
}
void fxm_vec4_splat(fxm_vec4 *out, float value) { *out = m_vec4_splat(value); }
void fxm_vec4_array(fxm_float4 *out, const fxm_vec4 *self) { *out = m_vec4_array(*self); }
void fxm_vec4_from_array(fxm_vec4 *out, const float *a) { *out = m_vec4_from_array(a); }
void fxm_vec4_add(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b) {
    *out = m_vec4_add(*a, *b);
}
void fxm_vec4_sub(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b) {
    *out = m_vec4_sub(*a, *b);
}
void fxm_vec4_mul(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b) {
    *out = m_vec4_mul(*a, *b);
}
void fxm_vec4_div(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b) {
    *out = m_vec4_div(*a, *b);
}
void fxm_vec4_scale(fxm_vec4 *out, const fxm_vec4 *self, float s) { *out = m_vec4_scale(*self, s); }
void fxm_vec4_neg(fxm_vec4 *out, const fxm_vec4 *self) { *out = m_vec4_neg(*self); }
void fxm_vec4_mul_add(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b, float s) {
    *out = m_vec4_mul_add(*a, *b, s);
}
float fxm_vec4_dot(const fxm_vec4 *a, const fxm_vec4 *b) { return m_vec4_dot(*a, *b); }
float fxm_vec4_len_sq(const fxm_vec4 *self) { return m_vec4_len_sq(*self); }
float fxm_vec4_len(const fxm_vec4 *self) { return m_vec4_len(*self); }
float fxm_vec4_dist_sq(const fxm_vec4 *a, const fxm_vec4 *b) { return m_vec4_dist_sq(*a, *b); }
float fxm_vec4_dist(const fxm_vec4 *a, const fxm_vec4 *b) { return m_vec4_dist(*a, *b); }
void fxm_vec4_norm(fxm_vec4 *out, const fxm_vec4 *self) { *out = m_vec4_norm(*self); }
int32_t fxm_vec4_try_norm(fxm_vec4 *out, const fxm_vec4 *self) {
    return m_vec4_try_norm(out, *self);
}
void fxm_vec4_min(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b) {
    *out = m_vec4_min(*a, *b);
}
void fxm_vec4_max(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b) {
    *out = m_vec4_max(*a, *b);
}
void fxm_vec4_clamp(fxm_vec4 *out, const fxm_vec4 *self, const fxm_vec4 *low,
                    const fxm_vec4 *high) {
    *out = m_vec4_clamp(*self, *low, *high);
}
void fxm_vec4_abs(fxm_vec4 *out, const fxm_vec4 *self) { *out = m_vec4_abs(*self); }
void fxm_vec4_floor(fxm_vec4 *out, const fxm_vec4 *self) { *out = m_vec4_floor(*self); }
void fxm_vec4_ceil(fxm_vec4 *out, const fxm_vec4 *self) { *out = m_vec4_ceil(*self); }
void fxm_vec4_round(fxm_vec4 *out, const fxm_vec4 *self) { *out = m_vec4_round(*self); }
float fxm_vec4_max_comp(const fxm_vec4 *self) { return m_vec4_max_comp(*self); }
float fxm_vec4_min_comp(const fxm_vec4 *self) { return m_vec4_min_comp(*self); }
void fxm_vec4_lerp(fxm_vec4 *out, const fxm_vec4 *a, const fxm_vec4 *b, float t) {
    *out = m_vec4_lerp(*a, *b, t);
}
int32_t fxm_vec4_eql(const fxm_vec4 *a, const fxm_vec4 *b) { return m_vec4_eql(*a, *b); }
int32_t fxm_vec4_approx_eql(const fxm_vec4 *a, const fxm_vec4 *b) {
    return m_vec4_approx_eql(*a, *b);
}
int32_t fxm_vec4_is_finite(const fxm_vec4 *self) { return m_vec4_is_finite(*self); }
void fxm_vec4_xy(fxm_vec2 *out, const fxm_vec4 *self) { *out = m_vec4_xy(*self); }
void fxm_vec4_xyz(fxm_vec3 *out, const fxm_vec4 *self) { *out = m_vec4_xyz(*self); }
int32_t fxm_vec4_perspective_divide(fxm_vec3 *out, const fxm_vec4 *self) {
    return m_vec4_perspective_divide(out, *self);
}
void fxm_vec_vec2(fxm_vec2 *out, float x, float y) { *out = m_vec_vec2(x, y); }
void fxm_vec_vec3(fxm_vec3 *out, float x, float y, float z) { *out = m_vec_vec3(x, y, z); }
void fxm_vec_vec4(fxm_vec4 *out, float x, float y, float z, float w) {
    *out = m_vec_vec4(x, y, z, w);
}
float fxm_scalar_radians(float degrees_value) { return m_scalar_radians(degrees_value); }
float fxm_scalar_degrees(float radians_value) { return m_scalar_degrees(radians_value); }
float fxm_scalar_turns(float turns_value) { return m_scalar_turns(turns_value); }
float fxm_scalar_wrap_angle(float value) { return m_scalar_wrap_angle(value); }
float fxm_scalar_angle_delta(float from, float to) { return m_scalar_angle_delta(from, to); }
float fxm_scalar_lerp_angle(float from, float to, float t) {
    return m_scalar_lerp_angle(from, to, t);
}
float fxm_scalar_clamp(float value, float low, float high) {
    return m_scalar_clamp(value, low, high);
}
float fxm_scalar_saturate(float value) { return m_scalar_saturate(value); }
float fxm_scalar_lerp(float a, float b, float t) { return m_scalar_lerp(a, b, t); }
float fxm_scalar_unlerp(float a, float b, float value) { return m_scalar_unlerp(a, b, value); }
float fxm_scalar_remap(float value, float in_low, float in_high, float out_low, float out_high) {
    return m_scalar_remap(value, in_low, in_high, out_low, out_high);
}
float fxm_scalar_step(float edge, float value) { return m_scalar_step(edge, value); }
float fxm_scalar_smoothstep(float low, float high, float value) {
    return m_scalar_smoothstep(low, high, value);
}
float fxm_scalar_smootherstep(float low, float high, float value) {
    return m_scalar_smootherstep(low, high, value);
}
float fxm_scalar_move_towards(float value, float target, float max_delta) {
    return m_scalar_move_towards(value, target, max_delta);
}
float fxm_scalar_damp(float current, float target, float half_life, float dt) {
    return m_scalar_damp(current, target, half_life, dt);
}
int32_t fxm_scalar_approx_eql(float a, float b, float tolerance) {
    return m_scalar_approx_eql(a, b, tolerance);
}
int32_t fxm_scalar_approx(float a, float b) { return m_scalar_approx(a, b); }
float fxm_scalar_sign(float value) { return m_scalar_sign(value); }
void fxm_clip_reversed(fxm_clip *out, const fxm_clip *self) { *out = m_clip_reversed(*self); }
void fxm_clip_depth_range(fxm_depth_range *out, const fxm_clip *self) {
    *out = m_clip_depth_range(*self);
}
void fxm_projection_perspective(fxm_mat4 *out, const fxm_perspective *opts) {
    *out = m_projection_perspective(*opts);
}
void fxm_projection_infinite_perspective(fxm_mat4 *out, const fxm_infinite_perspective *opts) {
    *out = m_projection_infinite_perspective(*opts);
}
void fxm_projection_frustum(fxm_mat4 *out, const fxm_frustum_options *opts) {
    *out = m_projection_frustum(*opts);
}
void fxm_projection_orthographic(fxm_mat4 *out, const fxm_orthographic *opts) {
    *out = m_projection_orthographic(*opts);
}
void fxm_projection_screen(fxm_mat4 *out, float width, float height, const fxm_clip *clip) {
    *out = m_projection_screen(width, height, *clip);
}
void fxm_projection_look_at(fxm_mat4 *out, const fxm_vec3 *eye, const fxm_vec3 *target,
                            const fxm_vec3 *up, uint32_t handedness) {
    *out = m_projection_look_at(*eye, *target, *up, handedness);
}
void fxm_projection_look_towards(fxm_mat4 *out, const fxm_vec3 *eye, const fxm_vec3 *direction,
                                 const fxm_vec3 *up, uint32_t handedness) {
    *out = m_projection_look_towards(*eye, *direction, *up, handedness);
}
int32_t fxm_projection_unproject(fxm_vec3 *out, const fxm_mat4 *inverse_view_proj,
                                 const fxm_vec3 *ndc) {
    return m_projection_unproject(out, *inverse_view_proj, *ndc);
}
void fxm_projection_pixel_to_ndc(fxm_vec2 *out, const fxm_vec2 *pixel, float width, float height,
                                 const fxm_clip *clip) {
    *out = m_projection_pixel_to_ndc(*pixel, width, height, *clip);
}
void fxm_mat2_from_cols(fxm_mat2 *out, const fxm_vec2 *c0, const fxm_vec2 *c1) {
    *out = m_mat2_from_cols(*c0, *c1);
}
void fxm_mat2_from_rows(fxm_mat2 *out, const fxm_vec2 *r0, const fxm_vec2 *r1) {
    *out = m_mat2_from_rows(*r0, *r1);
}
float fxm_mat2_at(const fxm_mat2 *self, size_t row_index, size_t col) {
    return m_mat2_at(*self, row_index, col);
}
void fxm_mat2_row(fxm_vec2 *out, const fxm_mat2 *self, size_t i) { *out = m_mat2_row(*self, i); }
void fxm_mat2_from_angle(fxm_mat2 *out, float radians) { *out = m_mat2_from_angle(radians); }
void fxm_mat2_from_scale(fxm_mat2 *out, const fxm_vec2 *s) { *out = m_mat2_from_scale(*s); }
void fxm_mat2_mul(fxm_mat2 *out, const fxm_mat2 *a, const fxm_mat2 *b) {
    *out = m_mat2_mul(*a, *b);
}
void fxm_mat2_mul_vec2(fxm_vec2 *out, const fxm_mat2 *self, const fxm_vec2 *v) {
    *out = m_mat2_mul_vec2(*self, *v);
}
void fxm_mat2_scale(fxm_mat2 *out, const fxm_mat2 *self, float s) { *out = m_mat2_scale(*self, s); }
void fxm_mat2_transpose(fxm_mat2 *out, const fxm_mat2 *self) { *out = m_mat2_transpose(*self); }
float fxm_mat2_det(const fxm_mat2 *self) { return m_mat2_det(*self); }
int32_t fxm_mat2_inverse(fxm_mat2 *out, const fxm_mat2 *self) { return m_mat2_inverse(out, *self); }
int32_t fxm_mat2_eql(const fxm_mat2 *a, const fxm_mat2 *b) { return m_mat2_eql(*a, *b); }
int32_t fxm_mat2_approx_eql(const fxm_mat2 *a, const fxm_mat2 *b) {
    return m_mat2_approx_eql(*a, *b);
}
void fxm_mat3_from_cols(fxm_mat3 *out, const fxm_vec3 *c0, const fxm_vec3 *c1, const fxm_vec3 *c2) {
    *out = m_mat3_from_cols(*c0, *c1, *c2);
}
void fxm_mat3_from_rows(fxm_mat3 *out, const fxm_vec3 *r0, const fxm_vec3 *r1, const fxm_vec3 *r2) {
    *out = m_mat3_from_rows(*r0, *r1, *r2);
}
float fxm_mat3_at(const fxm_mat3 *self, size_t row_index, size_t col) {
    return m_mat3_at(*self, row_index, col);
}
void fxm_mat3_row(fxm_vec3 *out, const fxm_mat3 *self, size_t i) { *out = m_mat3_row(*self, i); }
void fxm_mat3_from_scale(fxm_mat3 *out, const fxm_vec3 *s) { *out = m_mat3_from_scale(*s); }
void fxm_mat3_from_quat(fxm_mat3 *out, const fxm_quat *q) { *out = m_mat3_from_quat(*q); }
void fxm_mat3_from_axis_angle(fxm_mat3 *out, const fxm_vec3 *axis, float radians) {
    *out = m_mat3_from_axis_angle(*axis, radians);
}
void fxm_mat3_mul(fxm_mat3 *out, const fxm_mat3 *a, const fxm_mat3 *b) {
    *out = m_mat3_mul(*a, *b);
}
void fxm_mat3_mul_vec3(fxm_vec3 *out, const fxm_mat3 *self, const fxm_vec3 *v) {
    *out = m_mat3_mul_vec3(*self, *v);
}
void fxm_mat3_scale(fxm_mat3 *out, const fxm_mat3 *self, float s) { *out = m_mat3_scale(*self, s); }
void fxm_mat3_transpose(fxm_mat3 *out, const fxm_mat3 *self) { *out = m_mat3_transpose(*self); }
float fxm_mat3_det(const fxm_mat3 *self) { return m_mat3_det(*self); }
int32_t fxm_mat3_inverse(fxm_mat3 *out, const fxm_mat3 *self) { return m_mat3_inverse(out, *self); }
int32_t fxm_mat3_normal_matrix(fxm_mat3 *out, const fxm_mat3 *self) {
    return m_mat3_normal_matrix(out, *self);
}
void fxm_mat3_mat4(fxm_mat4 *out, const fxm_mat3 *self) { *out = m_mat3_mat4(*self); }
int32_t fxm_mat3_eql(const fxm_mat3 *a, const fxm_mat3 *b) { return m_mat3_eql(*a, *b); }
int32_t fxm_mat3_approx_eql(const fxm_mat3 *a, const fxm_mat3 *b) {
    return m_mat3_approx_eql(*a, *b);
}
void fxm_mat4_from_cols(fxm_mat4 *out, const fxm_vec4 *c0, const fxm_vec4 *c1, const fxm_vec4 *c2,
                        const fxm_vec4 *c3) {
    *out = m_mat4_from_cols(*c0, *c1, *c2, *c3);
}
void fxm_mat4_from_rows(fxm_mat4 *out, const fxm_vec4 *r0, const fxm_vec4 *r1, const fxm_vec4 *r2,
                        const fxm_vec4 *r3) {
    *out = m_mat4_from_rows(*r0, *r1, *r2, *r3);
}
float fxm_mat4_at(const fxm_mat4 *self, size_t row_index, size_t col) {
    return m_mat4_at(*self, row_index, col);
}
void fxm_mat4_row(fxm_vec4 *out, const fxm_mat4 *self, size_t i) { *out = m_mat4_row(*self, i); }
void fxm_mat4_from_translation(fxm_mat4 *out, const fxm_vec3 *t) {
    *out = m_mat4_from_translation(*t);
}
void fxm_mat4_from_scale(fxm_mat4 *out, const fxm_vec3 *s) { *out = m_mat4_from_scale(*s); }
void fxm_mat4_from_quat(fxm_mat4 *out, const fxm_quat *q) { *out = m_mat4_from_quat(*q); }
void fxm_mat4_from_axis_angle(fxm_mat4 *out, const fxm_vec3 *axis, float radians) {
    *out = m_mat4_from_axis_angle(*axis, radians);
}
void fxm_mat4_from_trs(fxm_mat4 *out, const fxm_vec3 *position, const fxm_quat *rotation,
                       const fxm_vec3 *s) {
    *out = m_mat4_from_trs(*position, *rotation, *s);
}
void fxm_mat4_mul(fxm_mat4 *out, const fxm_mat4 *a, const fxm_mat4 *b) {
    *out = m_mat4_mul(*a, *b);
}
void fxm_mat4_mul_vec4(fxm_vec4 *out, const fxm_mat4 *self, const fxm_vec4 *v) {
    *out = m_mat4_mul_vec4(*self, *v);
}
void fxm_mat4_mul_point(fxm_vec3 *out, const fxm_mat4 *self, const fxm_vec3 *v) {
    *out = m_mat4_mul_point(*self, *v);
}
void fxm_mat4_mul_dir(fxm_vec3 *out, const fxm_mat4 *self, const fxm_vec3 *v) {
    *out = m_mat4_mul_dir(*self, *v);
}
int32_t fxm_mat4_project(fxm_vec3 *out, const fxm_mat4 *self, const fxm_vec3 *v) {
    return m_mat4_project(out, *self, *v);
}
void fxm_mat4_scale_by(fxm_mat4 *out, const fxm_mat4 *self, float s) {
    *out = m_mat4_scale_by(*self, s);
}
void fxm_mat4_add(fxm_mat4 *out, const fxm_mat4 *a, const fxm_mat4 *b) {
    *out = m_mat4_add(*a, *b);
}
void fxm_mat4_transpose(fxm_mat4 *out, const fxm_mat4 *self) { *out = m_mat4_transpose(*self); }
void fxm_mat4_mat3(fxm_mat3 *out, const fxm_mat4 *self) { *out = m_mat4_mat3(*self); }
void fxm_mat4_translation(fxm_vec3 *out, const fxm_mat4 *self) { *out = m_mat4_translation(*self); }
void fxm_mat4_scale_of(fxm_vec3 *out, const fxm_mat4 *self) { *out = m_mat4_scale_of(*self); }
int32_t fxm_mat4_normal_matrix(fxm_mat3 *out, const fxm_mat4 *self) {
    return m_mat4_normal_matrix(out, *self);
}
float fxm_mat4_det(const fxm_mat4 *self) { return m_mat4_det(*self); }
int32_t fxm_mat4_inverse(fxm_mat4 *out, const fxm_mat4 *self) { return m_mat4_inverse(out, *self); }
int32_t fxm_mat4_inverse_affine(fxm_mat4 *out, const fxm_mat4 *self) {
    return m_mat4_inverse_affine(out, *self);
}
void fxm_mat4_inverse_rigid(fxm_mat4 *out, const fxm_mat4 *self) {
    *out = m_mat4_inverse_rigid(*self);
}
void fxm_mat4_array(fxm_float16 *out, const fxm_mat4 *self) { *out = m_mat4_array(*self); }
void fxm_mat4_from_array(fxm_mat4 *out, const float *a) { *out = m_mat4_from_array(a); }
int32_t fxm_mat4_eql(const fxm_mat4 *a, const fxm_mat4 *b) { return m_mat4_eql(*a, *b); }
int32_t fxm_mat4_approx_eql(const fxm_mat4 *a, const fxm_mat4 *b) {
    return m_mat4_approx_eql(*a, *b);
}
int32_t fxm_mat4_is_finite(const fxm_mat4 *self) { return m_mat4_is_finite(*self); }
float fxm_ease_linear(float t) { return m_ease_linear(t); }
float fxm_ease_quad_in(float t) { return m_ease_quad_in(t); }
float fxm_ease_quad_out(float t) { return m_ease_quad_out(t); }
float fxm_ease_quad_in_out(float t) { return m_ease_quad_in_out(t); }
float fxm_ease_cubic_in(float t) { return m_ease_cubic_in(t); }
float fxm_ease_cubic_out(float t) { return m_ease_cubic_out(t); }
float fxm_ease_cubic_in_out(float t) { return m_ease_cubic_in_out(t); }
float fxm_ease_quart_in(float t) { return m_ease_quart_in(t); }
float fxm_ease_quart_out(float t) { return m_ease_quart_out(t); }
float fxm_ease_quart_in_out(float t) { return m_ease_quart_in_out(t); }
float fxm_ease_quint_in(float t) { return m_ease_quint_in(t); }
float fxm_ease_quint_out(float t) { return m_ease_quint_out(t); }
float fxm_ease_quint_in_out(float t) { return m_ease_quint_in_out(t); }
float fxm_ease_sine_in(float t) { return m_ease_sine_in(t); }
float fxm_ease_sine_out(float t) { return m_ease_sine_out(t); }
float fxm_ease_sine_in_out(float t) { return m_ease_sine_in_out(t); }
float fxm_ease_expo_in(float t) { return m_ease_expo_in(t); }
float fxm_ease_expo_out(float t) { return m_ease_expo_out(t); }
float fxm_ease_expo_in_out(float t) { return m_ease_expo_in_out(t); }
float fxm_ease_circ_in(float t) { return m_ease_circ_in(t); }
float fxm_ease_circ_out(float t) { return m_ease_circ_out(t); }
float fxm_ease_circ_in_out(float t) { return m_ease_circ_in_out(t); }
float fxm_ease_back_in(float t) { return m_ease_back_in(t); }
float fxm_ease_back_out(float t) { return m_ease_back_out(t); }
float fxm_ease_back_in_out(float t) { return m_ease_back_in_out(t); }
float fxm_ease_elastic_in(float t) { return m_ease_elastic_in(t); }
float fxm_ease_elastic_out(float t) { return m_ease_elastic_out(t); }
float fxm_ease_elastic_in_out(float t) { return m_ease_elastic_in_out(t); }
float fxm_ease_bounce_out(float t) { return m_ease_bounce_out(t); }
float fxm_ease_bounce_in(float t) { return m_ease_bounce_in(t); }
float fxm_ease_bounce_in_out(float t) { return m_ease_bounce_in_out(t); }
float fxm_ease_apply(uint32_t self, float t) { return m_ease_apply(self, t); }
int32_t fxm_ease_overshoots(uint32_t self) { return m_ease_overshoots(self); }
int32_t fxm_ease_is_monotonic(uint32_t self) { return m_ease_is_monotonic(self); }
void fxm_aabb_init(fxm_aabb *out, const fxm_vec3 *min_corner, const fxm_vec3 *max_corner) {
    *out = m_aabb_init(*min_corner, *max_corner);
}
void fxm_aabb_from_center_extents(fxm_aabb *out, const fxm_vec3 *centre,
                                  const fxm_vec3 *half_size) {
    *out = m_aabb_from_center_extents(*centre, *half_size);
}
void fxm_aabb_from_points(fxm_aabb *out, const void *points, size_t points_count) {
    *out = m_aabb_from_points(points, points_count);
}
void fxm_aabb_center(fxm_vec3 *out, const fxm_aabb *self) { *out = m_aabb_center(*self); }
void fxm_aabb_extents(fxm_vec3 *out, const fxm_aabb *self) { *out = m_aabb_extents(*self); }
void fxm_aabb_size(fxm_vec3 *out, const fxm_aabb *self) { *out = m_aabb_size(*self); }
int32_t fxm_aabb_is_empty(const fxm_aabb *self) { return m_aabb_is_empty(*self); }
float fxm_aabb_volume(const fxm_aabb *self) { return m_aabb_volume(*self); }
float fxm_aabb_surface_area(const fxm_aabb *self) { return m_aabb_surface_area(*self); }
void fxm_aabb_corners(fxm_corners *out, const fxm_aabb *self) { *out = m_aabb_corners(*self); }
int32_t fxm_aabb_contains(const fxm_aabb *self, const fxm_vec3 *p) {
    return m_aabb_contains(*self, *p);
}
int32_t fxm_aabb_contains_aabb(const fxm_aabb *self, const fxm_aabb *other) {
    return m_aabb_contains_aabb(*self, *other);
}
int32_t fxm_aabb_intersects(const fxm_aabb *a, const fxm_aabb *b) {
    return m_aabb_intersects(*a, *b);
}
void fxm_aabb_expand(fxm_aabb *out, const fxm_aabb *self, const fxm_vec3 *p) {
    *out = m_aabb_expand(*self, *p);
}
void fxm_aabb_grow(fxm_aabb *out, const fxm_aabb *self, float amount) {
    *out = m_aabb_grow(*self, amount);
}
void fxm_aabb_union_with(fxm_aabb *out, const fxm_aabb *a, const fxm_aabb *b) {
    *out = m_aabb_union_with(*a, *b);
}
void fxm_aabb_intersection(fxm_aabb *out, const fxm_aabb *a, const fxm_aabb *b) {
    *out = m_aabb_intersection(*a, *b);
}
void fxm_aabb_closest_point(fxm_vec3 *out, const fxm_aabb *self, const fxm_vec3 *p) {
    *out = m_aabb_closest_point(*self, *p);
}
float fxm_aabb_distance(const fxm_aabb *self, const fxm_vec3 *p) {
    return m_aabb_distance(*self, *p);
}
float fxm_aabb_distance_sq(const fxm_aabb *self, const fxm_vec3 *p) {
    return m_aabb_distance_sq(*self, *p);
}
void fxm_aabb_transformed(fxm_aabb *out, const fxm_aabb *self, const fxm_mat4 *m) {
    *out = m_aabb_transformed(*self, *m);
}
int32_t fxm_aabb_eql(const fxm_aabb *a, const fxm_aabb *b) { return m_aabb_eql(*a, *b); }
int32_t fxm_aabb_approx_eql(const fxm_aabb *a, const fxm_aabb *b) {
    return m_aabb_approx_eql(*a, *b);
}
void fxm_sphere_init(fxm_sphere *out, const fxm_vec3 *centre, float r) {
    *out = m_sphere_init(*centre, r);
}
void fxm_sphere_from_points(fxm_sphere *out, const void *points, size_t points_count) {
    *out = m_sphere_from_points(points, points_count);
}
void fxm_sphere_from_aabb(fxm_sphere *out, const fxm_aabb *box) { *out = m_sphere_from_aabb(*box); }
void fxm_sphere_aabb(fxm_aabb *out, const fxm_sphere *self) { *out = m_sphere_aabb(*self); }
int32_t fxm_sphere_is_empty(const fxm_sphere *self) { return m_sphere_is_empty(*self); }
int32_t fxm_sphere_contains(const fxm_sphere *self, const fxm_vec3 *p) {
    return m_sphere_contains(*self, *p);
}
int32_t fxm_sphere_contains_sphere(const fxm_sphere *self, const fxm_sphere *other) {
    return m_sphere_contains_sphere(*self, *other);
}
int32_t fxm_sphere_intersects(const fxm_sphere *a, const fxm_sphere *b) {
    return m_sphere_intersects(*a, *b);
}
int32_t fxm_sphere_intersects_aabb(const fxm_sphere *self, const fxm_aabb *box) {
    return m_sphere_intersects_aabb(*self, *box);
}
void fxm_sphere_closest_point(fxm_vec3 *out, const fxm_sphere *self, const fxm_vec3 *p) {
    *out = m_sphere_closest_point(*self, *p);
}
float fxm_sphere_distance(const fxm_sphere *self, const fxm_vec3 *p) {
    return m_sphere_distance(*self, *p);
}
void fxm_sphere_transformed(fxm_sphere *out, const fxm_sphere *self, const fxm_mat4 *m) {
    *out = m_sphere_transformed(*self, *m);
}
int32_t fxm_sphere_eql(const fxm_sphere *a, const fxm_sphere *b) { return m_sphere_eql(*a, *b); }
int32_t fxm_sphere_approx_eql(const fxm_sphere *a, const fxm_sphere *b) {
    return m_sphere_approx_eql(*a, *b);
}
void fxm_plane_init(fxm_plane *out, const fxm_vec3 *unit_normal, float distance_from_origin) {
    *out = m_plane_init(*unit_normal, distance_from_origin);
}
void fxm_plane_from_point_normal(fxm_plane *out, const fxm_vec3 *point, const fxm_vec3 *normal) {
    *out = m_plane_from_point_normal(*point, *normal);
}
void fxm_plane_from_points(fxm_plane *out, const fxm_vec3 *a, const fxm_vec3 *b,
                           const fxm_vec3 *c) {
    *out = m_plane_from_points(*a, *b, *c);
}
void fxm_plane_normalized(fxm_plane *out, const fxm_plane *self) {
    *out = m_plane_normalized(*self);
}
float fxm_plane_distance(const fxm_plane *self, const fxm_vec3 *p) {
    return m_plane_distance(*self, *p);
}
uint32_t fxm_plane_classify(const fxm_plane *self, const fxm_vec3 *p, float tolerance) {
    return m_plane_classify(*self, *p, tolerance);
}
void fxm_plane_project(fxm_vec3 *out, const fxm_plane *self, const fxm_vec3 *p) {
    *out = m_plane_project(*self, *p);
}
void fxm_plane_reflect_point(fxm_vec3 *out, const fxm_plane *self, const fxm_vec3 *p) {
    *out = m_plane_reflect_point(*self, *p);
}
void fxm_plane_flipped(fxm_plane *out, const fxm_plane *self) { *out = m_plane_flipped(*self); }
int32_t fxm_plane_approx_eql(const fxm_plane *a, const fxm_plane *b) {
    return m_plane_approx_eql(*a, *b);
}
void fxm_ray_init(fxm_ray *out, const fxm_vec3 *origin, const fxm_vec3 *direction) {
    *out = m_ray_init(*origin, *direction);
}
void fxm_ray_between(fxm_ray *out, const fxm_vec3 *from, const fxm_vec3 *to) {
    *out = m_ray_between(*from, *to);
}
void fxm_ray_at(fxm_vec3 *out, const fxm_ray *self, float t) { *out = m_ray_at(*self, t); }
void fxm_ray_closest_point(fxm_vec3 *out, const fxm_ray *self, const fxm_vec3 *p) {
    *out = m_ray_closest_point(*self, *p);
}
float fxm_ray_distance(const fxm_ray *self, const fxm_vec3 *p) { return m_ray_distance(*self, *p); }
int32_t fxm_ray_intersect_plane(float *out, const fxm_ray *self, const fxm_plane *plane) {
    return m_ray_intersect_plane(out, *self, *plane);
}
int32_t fxm_ray_intersect_sphere(float *out, const fxm_ray *self, const fxm_sphere *sphere) {
    return m_ray_intersect_sphere(out, *self, *sphere);
}
int32_t fxm_ray_intersect_aabb(float *out, const fxm_ray *self, const fxm_aabb *box) {
    return m_ray_intersect_aabb(out, *self, *box);
}
int32_t fxm_ray_intersect_triangle(fxm_triangle_hit *out, const fxm_ray *self, const fxm_vec3 *a,
                                   const fxm_vec3 *b, const fxm_vec3 *c) {
    return m_ray_intersect_triangle(out, *self, *a, *b, *c);
}
int32_t fxm_ray_through_pixel(fxm_ray *out, const fxm_mat4 *inverse_view_proj,
                              const fxm_vec2 *pixel, float width, float height,
                              const fxm_clip *clip) {
    return m_ray_through_pixel(out, *inverse_view_proj, *pixel, width, height, *clip);
}
int32_t fxm_ray_approx_eql(const fxm_ray *a, const fxm_ray *b) { return m_ray_approx_eql(*a, *b); }
void fxm_frustum_from_view_projection(fxm_frustum *out, const fxm_mat4 *m, const fxm_clip *clip) {
    *out = m_frustum_from_view_projection(*m, *clip);
}
void fxm_frustum_plane(fxm_plane *out, const fxm_frustum *self, uint32_t side) {
    *out = m_frustum_plane(*self, side);
}
int32_t fxm_frustum_contains_point(const fxm_frustum *self, const fxm_vec3 *p) {
    return m_frustum_contains_point(*self, *p);
}
uint32_t fxm_frustum_test_sphere(const fxm_frustum *self, const fxm_sphere *sphere) {
    return m_frustum_test_sphere(*self, *sphere);
}
uint32_t fxm_frustum_test_aabb(const fxm_frustum *self, const fxm_aabb *box) {
    return m_frustum_test_aabb(*self, *box);
}
int32_t fxm_frustum_intersects_aabb(const fxm_frustum *self, const fxm_aabb *box) {
    return m_frustum_intersects_aabb(*self, *box);
}
int32_t fxm_frustum_intersects_sphere(const fxm_frustum *self, const fxm_sphere *sphere) {
    return m_frustum_intersects_sphere(*self, *sphere);
}
void fxm_transform_init(fxm_transform *out, const fxm_vec3 *translation, const fxm_quat *rotation,
                        const fxm_vec3 *s) {
    *out = m_transform_init(*translation, *rotation, *s);
}
void fxm_transform_from_translation(fxm_transform *out, const fxm_vec3 *t) {
    *out = m_transform_from_translation(*t);
}
void fxm_transform_from_rotation(fxm_transform *out, const fxm_quat *r) {
    *out = m_transform_from_rotation(*r);
}
void fxm_transform_from_scale(fxm_transform *out, const fxm_vec3 *s) {
    *out = m_transform_from_scale(*s);
}
void fxm_transform_from_uniform_scale(fxm_transform *out, float s) {
    *out = m_transform_from_uniform_scale(s);
}
void fxm_transform_from_mat4(fxm_transform *out, const fxm_mat4 *m) {
    *out = m_transform_from_mat4(*m);
}
void fxm_transform_to_mat4(fxm_mat4 *out, const fxm_transform *self) {
    *out = m_transform_to_mat4(*self);
}
void fxm_transform_to_mat3(fxm_mat3 *out, const fxm_transform *self) {
    *out = m_transform_to_mat3(*self);
}
void fxm_transform_apply(fxm_vec3 *out, const fxm_transform *self, const fxm_vec3 *p) {
    *out = m_transform_apply(*self, *p);
}
void fxm_transform_apply_dir(fxm_vec3 *out, const fxm_transform *self, const fxm_vec3 *d) {
    *out = m_transform_apply_dir(*self, *d);
}
void fxm_transform_apply_inverse(fxm_vec3 *out, const fxm_transform *self, const fxm_vec3 *p) {
    *out = m_transform_apply_inverse(*self, *p);
}
void fxm_transform_mul(fxm_transform *out, const fxm_transform *a, const fxm_transform *b) {
    *out = m_transform_mul(*a, *b);
}
void fxm_transform_inverse(fxm_transform *out, const fxm_transform *self) {
    *out = m_transform_inverse(*self);
}
void fxm_transform_relative_to(fxm_transform *out, const fxm_transform *self,
                               const fxm_transform *parent) {
    *out = m_transform_relative_to(*self, *parent);
}
void fxm_transform_translated(fxm_transform *out, const fxm_transform *self,
                              const fxm_vec3 *delta) {
    *out = m_transform_translated(*self, *delta);
}
void fxm_transform_moved_locally(fxm_transform *out, const fxm_transform *self,
                                 const fxm_vec3 *delta) {
    *out = m_transform_moved_locally(*self, *delta);
}
void fxm_transform_rotated(fxm_transform *out, const fxm_transform *self, const fxm_quat *q) {
    *out = m_transform_rotated(*self, *q);
}
void fxm_transform_scaled_by(fxm_transform *out, const fxm_transform *self, const fxm_vec3 *s) {
    *out = m_transform_scaled_by(*self, *s);
}
void fxm_transform_right(fxm_vec3 *out, const fxm_transform *self) {
    *out = m_transform_right(*self);
}
void fxm_transform_up(fxm_vec3 *out, const fxm_transform *self) { *out = m_transform_up(*self); }
void fxm_transform_forward(fxm_vec3 *out, const fxm_transform *self) {
    *out = m_transform_forward(*self);
}
void fxm_transform_back(fxm_vec3 *out, const fxm_transform *self) {
    *out = m_transform_back(*self);
}
void fxm_transform_facing(fxm_transform *out, const fxm_transform *self, const fxm_vec3 *target,
                          const fxm_vec3 *up_hint) {
    *out = m_transform_facing(*self, *target, *up_hint);
}
void fxm_transform_lerp(fxm_transform *out, const fxm_transform *a, const fxm_transform *b,
                        float t) {
    *out = m_transform_lerp(*a, *b, t);
}
void fxm_transform_lerp_fast(fxm_transform *out, const fxm_transform *a, const fxm_transform *b,
                             float t) {
    *out = m_transform_lerp_fast(*a, *b, t);
}
int32_t fxm_transform_eql(const fxm_transform *a, const fxm_transform *b) {
    return m_transform_eql(*a, *b);
}
int32_t fxm_transform_approx_eql(const fxm_transform *a, const fxm_transform *b) {
    return m_transform_approx_eql(*a, *b);
}
int32_t fxm_transform_is_finite(const fxm_transform *self) { return m_transform_is_finite(*self); }
int32_t fxm_transform_has_uniform_scale(const fxm_transform *self) {
    return m_transform_has_uniform_scale(*self);
}
void fxm_quat_init(fxm_quat *out, float x, float y, float z, float w) {
    *out = m_quat_init(x, y, z, w);
}
void fxm_quat_from_axis_angle(fxm_quat *out, const fxm_vec3 *rotation_axis, float radians) {
    *out = m_quat_from_axis_angle(*rotation_axis, radians);
}
void fxm_quat_from_euler(fxm_quat *out, float pitch, float yaw, float roll) {
    *out = m_quat_from_euler(pitch, yaw, roll);
}
void fxm_quat_to_euler(fxm_euler *out, const fxm_quat *self) { *out = m_quat_to_euler(*self); }
void fxm_quat_from_to(fxm_quat *out, const fxm_vec3 *from, const fxm_vec3 *to) {
    *out = m_quat_from_to(*from, *to);
}
void fxm_quat_from_mat3(fxm_quat *out, const fxm_mat3 *m) { *out = m_quat_from_mat3(*m); }
void fxm_quat_from_mat4(fxm_quat *out, const fxm_mat4 *m) { *out = m_quat_from_mat4(*m); }
void fxm_quat_mul(fxm_quat *out, const fxm_quat *a, const fxm_quat *b) {
    *out = m_quat_mul(*a, *b);
}
void fxm_quat_rotate(fxm_vec3 *out, const fxm_quat *self, const fxm_vec3 *v) {
    *out = m_quat_rotate(*self, *v);
}
void fxm_quat_unrotate(fxm_vec3 *out, const fxm_quat *self, const fxm_vec3 *v) {
    *out = m_quat_unrotate(*self, *v);
}
void fxm_quat_conj(fxm_quat *out, const fxm_quat *self) { *out = m_quat_conj(*self); }
void fxm_quat_inverse(fxm_quat *out, const fxm_quat *self) { *out = m_quat_inverse(*self); }
void fxm_quat_delta(fxm_quat *out, const fxm_quat *from, const fxm_quat *to) {
    *out = m_quat_delta(*from, *to);
}
float fxm_quat_dot(const fxm_quat *a, const fxm_quat *b) { return m_quat_dot(*a, *b); }
float fxm_quat_len_sq(const fxm_quat *self) { return m_quat_len_sq(*self); }
float fxm_quat_len(const fxm_quat *self) { return m_quat_len(*self); }
void fxm_quat_norm(fxm_quat *out, const fxm_quat *self) { *out = m_quat_norm(*self); }
void fxm_quat_scale(fxm_quat *out, const fxm_quat *self, float s) { *out = m_quat_scale(*self, s); }
void fxm_quat_add(fxm_quat *out, const fxm_quat *a, const fxm_quat *b) {
    *out = m_quat_add(*a, *b);
}
void fxm_quat_neg(fxm_quat *out, const fxm_quat *self) { *out = m_quat_neg(*self); }
void fxm_quat_slerp(fxm_quat *out, const fxm_quat *a, const fxm_quat *b, float t) {
    *out = m_quat_slerp(*a, *b, t);
}
void fxm_quat_nlerp(fxm_quat *out, const fxm_quat *a, const fxm_quat *b, float t) {
    *out = m_quat_nlerp(*a, *b, t);
}
float fxm_quat_angle(const fxm_quat *self) { return m_quat_angle(*self); }
void fxm_quat_axis(fxm_vec3 *out, const fxm_quat *self) { *out = m_quat_axis(*self); }
float fxm_quat_angle_between(const fxm_quat *a, const fxm_quat *b) {
    return m_quat_angle_between(*a, *b);
}
void fxm_quat_to_mat3(fxm_mat3 *out, const fxm_quat *self) { *out = m_quat_to_mat3(*self); }
void fxm_quat_to_mat4(fxm_mat4 *out, const fxm_quat *self) { *out = m_quat_to_mat4(*self); }
int32_t fxm_quat_eql(const fxm_quat *a, const fxm_quat *b) { return m_quat_eql(*a, *b); }
int32_t fxm_quat_approx_eql(const fxm_quat *a, const fxm_quat *b) {
    return m_quat_approx_eql(*a, *b);
}
int32_t fxm_quat_same_rotation(const fxm_quat *a, const fxm_quat *b) {
    return m_quat_same_rotation(*a, *b);
}
int32_t fxm_quat_is_finite(const fxm_quat *self) { return m_quat_is_finite(*self); }
void fxm_quat_vec4(fxm_vec4 *out, const fxm_quat *self) { *out = m_quat_vec4(*self); }
void fxm_quat_from_vec4(fxm_quat *out, const fxm_vec4 *v) { *out = m_quat_from_vec4(*v); }
void fxm_quat_array(fxm_float4 *out, const fxm_quat *self) { *out = m_quat_array(*self); }
void fxm_quat_from_array(fxm_quat *out, const float *a) { *out = m_quat_from_array(a); }
