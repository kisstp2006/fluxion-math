// SPDX-License-Identifier: BSL-1.0
<*
 Fluxion Math for C3: vectors, matrices, quaternions, transforms,
 projections, bounds and easing, through its C library
 (Code/Foundation/Math/fluxion_math.h). Link the static library (`zig build native` ->
 zig-out/lib/fluxion_math_static.lib or libfluxion_math_static.a) or the
 shared one.

 Every type is the C struct field for field - `Vec3` twelve bytes, `Mat4`
 sixty-four, column after column - so it goes to the C, to a vertex buffer
 or to a uniform block as it is. Every function is the C library's, called
 as a method where its first argument is the type (`v.cross(w)`,
 `m.inverse()`) and as a module function where it is not
 (`math::mat4_from_trs(...)`, `math::perspective(...)`), so C, Zig, C# and
 C3 give the same bits. A function of the C that answers false and fills
 an out-pointer is an Optional here: `math::DEGENERATE` for a zero vector,
 a singular matrix or a point at infinity, `math::MISS` for a ray that
 misses.

 ```c3
 import fluxion::foundation::math;

 Mat4 model = math::mat4_from_trs({ 1, 2, 3 }, math::quat_from_euler(0.3, -1.1, 0.7), { 2, 2, 2 });
 Mat4 inverse = model.inverse()!;
 Vec3 p = model.mul_point({ 0, 1, 0 }) + (Vec3){ 1, 0, 0 } * 2;
 ```

 Imported with std::math, the module is `fluxion::foundation::math::`.
*>
module fluxion::foundation::math;

const uint ABI_VERSION = 1;
const float PI = 3.14159265358979323846f;
const float TAU = 6.28318530717958647692f;
const float EPSILON = 1.1920928955078125e-07f;

excuse
{
	<* A zero vector, a singular matrix, a point at infinity. *>
	DEGENERATE,
	<* A ray that meets nothing. *>
	MISS,
}

// -------------------------------------------------------------------- types

struct Vec2 { float x, y; }
struct Vec3 { float x, y, z; }
struct Vec4 { float x, y, z, w; }

<* Column-major: cols[c] is column c. *>
struct Mat2 { Vec2[2] cols; }
struct Mat3 { Vec3[3] cols; }
struct Mat4 { Vec4[4] cols; }

<* x, y, z the axis times the sine of half the angle, w its cosine. *>
struct Quat { float x, y, z, w; }

<* Scale first, then rotation, then translation. *>
struct Transform
{
	Vec3 translation;
	Quat rotation;
	Vec3 scale;
}

struct Euler { float pitch, yaw, roll; }

struct Aabb { Vec3 min, max; }
<* A negative radius is the empty sphere. *>
struct Sphere { Vec3 center; float radius; }
<* The points p with dot(normal, p) + d == 0. *>
struct Plane { Vec3 normal; float d; }
<* The direction is length one. *>
struct Ray { Vec3 origin, direction; }
<* Left, right, bottom, top, near, far, every normal pointing in. *>
struct Frustum { Plane[6] planes; }

struct TriangleHit
{
	float t, u, v;
	bool front_facing;
}

enum Containment : int { OUTSIDE, INTERSECTING, INSIDE }
enum PlaneSide : int { FRONT, BACK, ON }
enum Handedness : int { RIGHT_HANDED, LEFT_HANDED }
enum Depth : int { NEG_ONE_TO_ONE, ZERO_TO_ONE }

<* A graphics API's clip space: its depth range, y down (Vulkan), depth reversed (near at 1). *>
struct Clip
{
	Depth depth;
	bool flip_y;
	bool reverse_z;
}

struct PerspectiveDesc
{
	float fov_y, aspect, z_near, z_far;
	Clip clip;
	Handedness handedness;
}

struct InfinitePerspectiveDesc
{
	float fov_y, aspect, z_near;
	Clip clip;
	Handedness handedness;
}

<* A box: what `frustum_matrix` and `orthographic` take. *>
struct BoxProjection
{
	float left, right, bottom, top, z_near, z_far;
	Clip clip;
	Handedness handedness;
}

enum Ease : int
{
	LINEAR,
	QUAD_IN, QUAD_OUT, QUAD_IN_OUT,
	CUBIC_IN, CUBIC_OUT, CUBIC_IN_OUT,
	QUART_IN, QUART_OUT, QUART_IN_OUT,
	QUINT_IN, QUINT_OUT, QUINT_IN_OUT,
	SINE_IN, SINE_OUT, SINE_IN_OUT,
	EXPO_IN, EXPO_OUT, EXPO_IN_OUT,
	CIRC_IN, CIRC_OUT, CIRC_IN_OUT,
	BACK_IN, BACK_OUT, BACK_IN_OUT,
	ELASTIC_IN, ELASTIC_OUT, ELASTIC_IN_OUT,
	BOUNCE_IN, BOUNCE_OUT, BOUNCE_IN_OUT,
}

// ------------------------------------------------------------------- scalar

extern fn uint abi_version() @cname("fx_math_abi_version");
extern fn float minf(float a, float b) @cname("fx_math_minf");
extern fn float maxf(float a, float b) @cname("fx_math_maxf");
extern fn float absf(float a) @cname("fx_math_absf");
extern fn float sqrtf(float a) @cname("fx_math_sqrtf");
extern fn bool is_finite(float a) @cname("fx_math_is_finite");
extern fn float inf() @cname("fx_math_inf");
extern fn float radians(float degrees) @cname("fx_math_radians");
extern fn float degrees(float radians) @cname("fx_math_degrees");
extern fn float turns(float turns) @cname("fx_math_turns");
extern fn float wrap_angle(float value) @cname("fx_math_wrap_angle");
extern fn float angle_delta(float from, float to) @cname("fx_math_angle_delta");
extern fn float lerp_angle(float from, float to, float t) @cname("fx_math_lerp_angle");
extern fn float clampf(float value, float low, float high) @cname("fx_math_clampf");
extern fn float saturate(float value) @cname("fx_math_saturate");
extern fn float lerpf(float a, float b, float t) @cname("fx_math_lerpf");
extern fn float unlerp(float a, float b, float value) @cname("fx_math_unlerp");
extern fn float remap(float value, float in_low, float in_high, float out_low, float out_high) @cname("fx_math_remap");
extern fn float step(float edge, float value) @cname("fx_math_step");
extern fn float smoothstep(float low, float high, float value) @cname("fx_math_smoothstep");
extern fn float smootherstep(float low, float high, float value) @cname("fx_math_smootherstep");
extern fn float signf(float value) @cname("fx_math_signf");
extern fn float move_towards(float value, float target, float max_delta) @cname("fx_math_move_towards");
extern fn float damp(float current, float target, float half_life, float dt) @cname("fx_math_damp");
extern fn bool approx_eql(float a, float b, float tolerance) @cname("fx_math_approx_eql");
extern fn bool approx(float a, float b) @cname("fx_math_approx");

// --------------------------------------------------------------------- vec2

extern fn Vec2 vec2_make(float x, float y) @cname("fx_math_vec2_make");
extern fn Vec2 vec2_splat(float v) @cname("fx_math_vec2_splat");
extern fn Vec2 Vec2.add(self, Vec2 b) @cname("fx_math_vec2_add") @operator(+);
extern fn Vec2 Vec2.sub(self, Vec2 b) @cname("fx_math_vec2_sub") @operator(-);
extern fn Vec2 Vec2.mul(self, Vec2 b) @cname("fx_math_vec2_mul") @operator(*);
extern fn Vec2 Vec2.div(self, Vec2 b) @cname("fx_math_vec2_div") @operator(/);
extern fn Vec2 Vec2.scale(self, float s) @cname("fx_math_vec2_scale") @operator(*);
extern fn Vec2 Vec2.neg(self) @cname("fx_math_vec2_neg") @operator(-);
extern fn Vec2 Vec2.mul_add(self, Vec2 b, float s) @cname("fx_math_vec2_mul_add");
extern fn float Vec2.dot(self, Vec2 b) @cname("fx_math_vec2_dot");
extern fn float Vec2.cross_z(self, Vec2 b) @cname("fx_math_vec2_cross_z");
extern fn Vec2 Vec2.perp(self) @cname("fx_math_vec2_perp");
extern fn float Vec2.len_sq(self) @cname("fx_math_vec2_len_sq");
extern fn float Vec2.len(self) @cname("fx_math_vec2_len");
extern fn float Vec2.dist_sq(self, Vec2 b) @cname("fx_math_vec2_dist_sq");
extern fn float Vec2.dist(self, Vec2 b) @cname("fx_math_vec2_dist");
extern fn bool fx_math_vec2_try_norm(Vec2 v, Vec2* output);
fn Vec2? Vec2.try_norm(self) { Vec2 r; return fx_math_vec2_try_norm(self, &r) ? r : DEGENERATE~; }
extern fn Vec2 Vec2.norm(self) @cname("fx_math_vec2_norm");
extern fn Vec2 Vec2.clamp_len(self, float max_len) @cname("fx_math_vec2_clamp_len");
extern fn Vec2 Vec2.min(self, Vec2 b) @cname("fx_math_vec2_min");
extern fn Vec2 Vec2.max(self, Vec2 b) @cname("fx_math_vec2_max");
extern fn Vec2 Vec2.clamp(self, Vec2 low, Vec2 high) @cname("fx_math_vec2_clamp");
extern fn Vec2 Vec2.abs(self) @cname("fx_math_vec2_abs");
extern fn Vec2 Vec2.floor(self) @cname("fx_math_vec2_floor");
extern fn Vec2 Vec2.ceil(self) @cname("fx_math_vec2_ceil");
extern fn Vec2 Vec2.round(self) @cname("fx_math_vec2_round");
extern fn float Vec2.max_comp(self) @cname("fx_math_vec2_max_comp");
extern fn float Vec2.min_comp(self) @cname("fx_math_vec2_min_comp");
extern fn Vec2 Vec2.lerp(self, Vec2 b, float t) @cname("fx_math_vec2_lerp");
extern fn Vec2 Vec2.reflect(self, Vec2 normal) @cname("fx_math_vec2_reflect");
extern fn Vec2 Vec2.project(self, Vec2 onto) @cname("fx_math_vec2_project");
extern fn Vec2 Vec2.reject(self, Vec2 from) @cname("fx_math_vec2_reject");
extern fn float Vec2.angle_between(self, Vec2 b) @cname("fx_math_vec2_angle_between");
extern fn float Vec2.angle(self) @cname("fx_math_vec2_angle");
extern fn Vec2 vec2_from_angle(float radians) @cname("fx_math_vec2_from_angle");
extern fn Vec2 Vec2.rotate(self, float radians) @cname("fx_math_vec2_rotate");
extern fn Vec2 Vec2.move_towards(self, Vec2 target, float max_delta) @cname("fx_math_vec2_move_towards");
extern fn bool Vec2.eql(self, Vec2 b) @cname("fx_math_vec2_eql");
extern fn bool Vec2.approx_eql(self, Vec2 b) @cname("fx_math_vec2_approx_eql");
extern fn bool Vec2.is_finite(self) @cname("fx_math_vec2_is_finite");

// --------------------------------------------------------------------- vec3

extern fn Vec3 vec3_make(float x, float y, float z) @cname("fx_math_vec3_make");
extern fn Vec3 vec3_splat(float v) @cname("fx_math_vec3_splat");
extern fn Vec3 Vec3.add(self, Vec3 b) @cname("fx_math_vec3_add") @operator(+);
extern fn Vec3 Vec3.sub(self, Vec3 b) @cname("fx_math_vec3_sub") @operator(-);
extern fn Vec3 Vec3.mul(self, Vec3 b) @cname("fx_math_vec3_mul") @operator(*);
extern fn Vec3 Vec3.div(self, Vec3 b) @cname("fx_math_vec3_div") @operator(/);
extern fn Vec3 Vec3.scale(self, float s) @cname("fx_math_vec3_scale") @operator(*);
extern fn Vec3 Vec3.neg(self) @cname("fx_math_vec3_neg") @operator(-);
extern fn Vec3 Vec3.mul_add(self, Vec3 b, float s) @cname("fx_math_vec3_mul_add");
extern fn float Vec3.dot(self, Vec3 b) @cname("fx_math_vec3_dot");
extern fn Vec3 Vec3.cross(self, Vec3 b) @cname("fx_math_vec3_cross");
extern fn float Vec3.len_sq(self) @cname("fx_math_vec3_len_sq");
extern fn float Vec3.len(self) @cname("fx_math_vec3_len");
extern fn float Vec3.dist_sq(self, Vec3 b) @cname("fx_math_vec3_dist_sq");
extern fn float Vec3.dist(self, Vec3 b) @cname("fx_math_vec3_dist");
extern fn bool fx_math_vec3_try_norm(Vec3 v, Vec3* output);
fn Vec3? Vec3.try_norm(self) { Vec3 r; return fx_math_vec3_try_norm(self, &r) ? r : DEGENERATE~; }
extern fn Vec3 Vec3.norm(self) @cname("fx_math_vec3_norm");
extern fn Vec3 Vec3.clamp_len(self, float max_len) @cname("fx_math_vec3_clamp_len");
extern fn Vec3 Vec3.min(self, Vec3 b) @cname("fx_math_vec3_min");
extern fn Vec3 Vec3.max(self, Vec3 b) @cname("fx_math_vec3_max");
extern fn Vec3 Vec3.clamp(self, Vec3 low, Vec3 high) @cname("fx_math_vec3_clamp");
extern fn Vec3 Vec3.abs(self) @cname("fx_math_vec3_abs");
extern fn Vec3 Vec3.floor(self) @cname("fx_math_vec3_floor");
extern fn Vec3 Vec3.ceil(self) @cname("fx_math_vec3_ceil");
extern fn Vec3 Vec3.round(self) @cname("fx_math_vec3_round");
extern fn float Vec3.max_comp(self) @cname("fx_math_vec3_max_comp");
extern fn float Vec3.min_comp(self) @cname("fx_math_vec3_min_comp");
extern fn Vec3 Vec3.lerp(self, Vec3 b, float t) @cname("fx_math_vec3_lerp");
extern fn Vec3 Vec3.reflect(self, Vec3 normal) @cname("fx_math_vec3_reflect");
extern fn Vec3 Vec3.project(self, Vec3 onto) @cname("fx_math_vec3_project");
extern fn Vec3 Vec3.reject(self, Vec3 from) @cname("fx_math_vec3_reject");
extern fn float Vec3.angle_between(self, Vec3 b) @cname("fx_math_vec3_angle_between");
extern fn Vec3 Vec3.move_towards(self, Vec3 target, float max_delta) @cname("fx_math_vec3_move_towards");
extern fn Vec3 Vec3.any_perp(self) @cname("fx_math_vec3_any_perp");
extern fn bool Vec3.eql(self, Vec3 b) @cname("fx_math_vec3_eql");
extern fn bool Vec3.approx_eql(self, Vec3 b) @cname("fx_math_vec3_approx_eql");
extern fn bool Vec3.is_finite(self) @cname("fx_math_vec3_is_finite");

// --------------------------------------------------------------------- vec4

extern fn Vec4 vec4_make(float x, float y, float z, float w) @cname("fx_math_vec4_make");
extern fn Vec4 vec4_splat(float v) @cname("fx_math_vec4_splat");
extern fn Vec4 vec4_from_vec3(Vec3 v, float w) @cname("fx_math_vec4_from_vec3");
extern fn Vec3 Vec4.xyz(self) @cname("fx_math_vec4_xyz");
extern fn Vec4 Vec4.add(self, Vec4 b) @cname("fx_math_vec4_add") @operator(+);
extern fn Vec4 Vec4.sub(self, Vec4 b) @cname("fx_math_vec4_sub") @operator(-);
extern fn Vec4 Vec4.mul(self, Vec4 b) @cname("fx_math_vec4_mul") @operator(*);
extern fn Vec4 Vec4.div(self, Vec4 b) @cname("fx_math_vec4_div");
extern fn Vec4 Vec4.scale(self, float s) @cname("fx_math_vec4_scale") @operator(*);
extern fn Vec4 Vec4.neg(self) @cname("fx_math_vec4_neg") @operator(-);
extern fn Vec4 Vec4.mul_add(self, Vec4 b, float s) @cname("fx_math_vec4_mul_add");
extern fn float Vec4.dot(self, Vec4 b) @cname("fx_math_vec4_dot");
extern fn float Vec4.len_sq(self) @cname("fx_math_vec4_len_sq");
extern fn float Vec4.len(self) @cname("fx_math_vec4_len");
extern fn float Vec4.dist_sq(self, Vec4 b) @cname("fx_math_vec4_dist_sq");
extern fn float Vec4.dist(self, Vec4 b) @cname("fx_math_vec4_dist");
extern fn bool fx_math_vec4_try_norm(Vec4 v, Vec4* output);
fn Vec4? Vec4.try_norm(self) { Vec4 r; return fx_math_vec4_try_norm(self, &r) ? r : DEGENERATE~; }
extern fn Vec4 Vec4.norm(self) @cname("fx_math_vec4_norm");
extern fn Vec4 Vec4.min(self, Vec4 b) @cname("fx_math_vec4_min");
extern fn Vec4 Vec4.max(self, Vec4 b) @cname("fx_math_vec4_max");
extern fn Vec4 Vec4.clamp(self, Vec4 low, Vec4 high) @cname("fx_math_vec4_clamp");
extern fn Vec4 Vec4.abs(self) @cname("fx_math_vec4_abs");
extern fn Vec4 Vec4.floor(self) @cname("fx_math_vec4_floor");
extern fn Vec4 Vec4.ceil(self) @cname("fx_math_vec4_ceil");
extern fn Vec4 Vec4.round(self) @cname("fx_math_vec4_round");
extern fn float Vec4.max_comp(self) @cname("fx_math_vec4_max_comp");
extern fn float Vec4.min_comp(self) @cname("fx_math_vec4_min_comp");
extern fn Vec4 Vec4.lerp(self, Vec4 b, float t) @cname("fx_math_vec4_lerp");
extern fn bool Vec4.eql(self, Vec4 b) @cname("fx_math_vec4_eql");
extern fn bool Vec4.approx_eql(self, Vec4 b) @cname("fx_math_vec4_approx_eql");
extern fn bool Vec4.is_finite(self) @cname("fx_math_vec4_is_finite");
extern fn bool fx_math_vec4_perspective_divide(Vec4 v, Vec3* output);
fn Vec3? Vec4.perspective_divide(self) { Vec3 r; return fx_math_vec4_perspective_divide(self, &r) ? r : DEGENERATE~; }

// --------------------------------------------------------------------- mat2

extern fn float Vec2.at(self, usz i) @cname("fx_math_vec2_at");
extern fn float Vec3.at(self, usz i) @cname("fx_math_vec3_at");
extern fn float Vec4.at(self, usz i) @cname("fx_math_vec4_at");
extern fn Mat2 mat2_identity() @cname("fx_math_mat2_identity");
extern fn Mat2 mat2_from_cols(Vec2 c0, Vec2 c1) @cname("fx_math_mat2_from_cols");
extern fn Mat2 mat2_from_rows(Vec2 r0, Vec2 r1) @cname("fx_math_mat2_from_rows");
extern fn float Mat2.at(self, usz row, usz col) @cname("fx_math_mat2_at");
extern fn Mat2 mat2_from_angle(float radians) @cname("fx_math_mat2_from_angle");
extern fn Mat2 mat2_from_scale(Vec2 s) @cname("fx_math_mat2_from_scale");
extern fn Vec2 Mat2.mul_vec2(self, Vec2 v) @cname("fx_math_mat2_mul_vec2") @operator(*);
extern fn Mat2 Mat2.mul(self, Mat2 b) @cname("fx_math_mat2_mul") @operator(*);
extern fn Mat2 Mat2.scale(self, float s) @cname("fx_math_mat2_scale");
extern fn Mat2 Mat2.transpose(self) @cname("fx_math_mat2_transpose");
extern fn float Mat2.det(self) @cname("fx_math_mat2_det");
extern fn bool fx_math_mat2_inverse(Mat2 m, Mat2* output);
fn Mat2? Mat2.inverse(self) { Mat2 r; return fx_math_mat2_inverse(self, &r) ? r : DEGENERATE~; }
extern fn bool Mat2.eql(self, Mat2 b) @cname("fx_math_mat2_eql");
extern fn bool Mat2.approx_eql(self, Mat2 b) @cname("fx_math_mat2_approx_eql");

// ---------------------------------------- quat (the parts mat3 needs first)

extern fn Quat quat_make(float x, float y, float z, float w) @cname("fx_math_quat_make");
extern fn Quat quat_identity() @cname("fx_math_quat_identity");
extern fn float Quat.dot(self, Quat b) @cname("fx_math_quat_dot");
extern fn float Quat.len_sq(self) @cname("fx_math_quat_len_sq");
extern fn float Quat.len(self) @cname("fx_math_quat_len");
extern fn Quat Quat.norm(self) @cname("fx_math_quat_norm");
extern fn Quat quat_from_axis_angle(Vec3 axis, float radians) @cname("fx_math_quat_from_axis_angle");

// --------------------------------------------------------------------- mat3

extern fn Mat3 mat3_identity() @cname("fx_math_mat3_identity");
extern fn Mat3 mat3_from_cols(Vec3 c0, Vec3 c1, Vec3 c2) @cname("fx_math_mat3_from_cols");
extern fn Mat3 mat3_from_rows(Vec3 r0, Vec3 r1, Vec3 r2) @cname("fx_math_mat3_from_rows");
extern fn float Mat3.at(self, usz row, usz col) @cname("fx_math_mat3_at");
extern fn Mat3 mat3_from_scale(Vec3 s) @cname("fx_math_mat3_from_scale");
extern fn Mat3 mat3_from_quat(Quat q) @cname("fx_math_mat3_from_quat");
extern fn Mat3 mat3_from_axis_angle(Vec3 axis, float radians) @cname("fx_math_mat3_from_axis_angle");
extern fn Vec3 Mat3.mul_vec3(self, Vec3 v) @cname("fx_math_mat3_mul_vec3") @operator(*);
extern fn Mat3 Mat3.mul(self, Mat3 b) @cname("fx_math_mat3_mul") @operator(*);
extern fn Mat3 Mat3.scale(self, float s) @cname("fx_math_mat3_scale");
extern fn Mat3 Mat3.transpose(self) @cname("fx_math_mat3_transpose");
extern fn float Mat3.det(self) @cname("fx_math_mat3_det");
extern fn bool fx_math_mat3_inverse(Mat3 m, Mat3* output);
fn Mat3? Mat3.inverse(self) { Mat3 r; return fx_math_mat3_inverse(self, &r) ? r : DEGENERATE~; }
extern fn bool fx_math_mat3_normal_matrix(Mat3 m, Mat3* output);
fn Mat3? Mat3.normal_matrix(self) { Mat3 r; return fx_math_mat3_normal_matrix(self, &r) ? r : DEGENERATE~; }
extern fn Mat4 Mat3.to_mat4(self) @cname("fx_math_mat3_to_mat4");
extern fn bool Mat3.eql(self, Mat3 b) @cname("fx_math_mat3_eql");
extern fn bool Mat3.approx_eql(self, Mat3 b) @cname("fx_math_mat3_approx_eql");

// --------------------------------------------------------------------- mat4

extern fn Mat4 mat4_identity() @cname("fx_math_mat4_identity");
extern fn Mat4 mat4_from_cols(Vec4 c0, Vec4 c1, Vec4 c2, Vec4 c3) @cname("fx_math_mat4_from_cols");
extern fn Mat4 mat4_from_rows(Vec4 r0, Vec4 r1, Vec4 r2, Vec4 r3) @cname("fx_math_mat4_from_rows");
extern fn float Mat4.at(self, usz row, usz col) @cname("fx_math_mat4_at");
extern fn Vec4 Mat4.row(self, usz i) @cname("fx_math_mat4_row");
extern fn Mat4 mat4_from_translation(Vec3 t) @cname("fx_math_mat4_from_translation");
extern fn Mat4 mat4_from_scale(Vec3 s) @cname("fx_math_mat4_from_scale");
extern fn Mat4 mat4_from_quat(Quat q) @cname("fx_math_mat4_from_quat");
extern fn Mat4 mat4_from_axis_angle(Vec3 axis, float radians) @cname("fx_math_mat4_from_axis_angle");
extern fn Mat4 mat4_from_trs(Vec3 position, Quat rotation, Vec3 s) @cname("fx_math_mat4_from_trs");
extern fn Vec4 Mat4.mul_vec4(self, Vec4 v) @cname("fx_math_mat4_mul_vec4") @operator(*);
extern fn Mat4 Mat4.mul(self, Mat4 b) @cname("fx_math_mat4_mul") @operator(*);
extern fn Vec3 Mat4.mul_point(self, Vec3 v) @cname("fx_math_mat4_mul_point");
extern fn Vec3 Mat4.mul_dir(self, Vec3 v) @cname("fx_math_mat4_mul_dir");
extern fn bool fx_math_mat4_project(Mat4 m, Vec3 v, Vec3* output);
fn Vec3? Mat4.project(self, Vec3 v) { Vec3 r; return fx_math_mat4_project(self, v, &r) ? r : DEGENERATE~; }
extern fn Mat4 Mat4.scale_by(self, float s) @cname("fx_math_mat4_scale_by");
extern fn Mat4 Mat4.add(self, Mat4 b) @cname("fx_math_mat4_add");
extern fn Mat4 Mat4.transpose(self) @cname("fx_math_mat4_transpose");
extern fn Mat3 Mat4.to_mat3(self) @cname("fx_math_mat4_to_mat3");
extern fn Vec3 Mat4.translation(self) @cname("fx_math_mat4_translation");
extern fn Vec3 Mat4.scale_of(self) @cname("fx_math_mat4_scale_of");
extern fn bool fx_math_mat4_normal_matrix(Mat4 m, Mat3* output);
fn Mat3? Mat4.normal_matrix(self) { Mat3 r; return fx_math_mat4_normal_matrix(self, &r) ? r : DEGENERATE~; }
extern fn float Mat4.minor_det(self, usz skip_row, usz skip_col) @cname("fx_math_mat4_minor_det");
extern fn float Mat4.det(self) @cname("fx_math_mat4_det");
extern fn bool fx_math_mat4_inverse(Mat4 m, Mat4* output);
fn Mat4? Mat4.inverse(self) { Mat4 r; return fx_math_mat4_inverse(self, &r) ? r : DEGENERATE~; }
extern fn bool fx_math_mat4_inverse_affine(Mat4 m, Mat4* output);
fn Mat4? Mat4.inverse_affine(self) { Mat4 r; return fx_math_mat4_inverse_affine(self, &r) ? r : DEGENERATE~; }
extern fn Mat4 Mat4.inverse_rigid(self) @cname("fx_math_mat4_inverse_rigid");
extern fn bool Mat4.eql(self, Mat4 b) @cname("fx_math_mat4_eql");
extern fn bool Mat4.approx_eql(self, Mat4 b) @cname("fx_math_mat4_approx_eql");
extern fn bool Mat4.is_finite(self) @cname("fx_math_mat4_is_finite");

// --------------------------------------------------------------------- quat

extern fn Quat Quat.mul(self, Quat b) @cname("fx_math_quat_mul") @operator(*);
extern fn Quat quat_from_euler(float pitch, float yaw, float roll) @cname("fx_math_quat_from_euler");
extern fn Mat3 Quat.to_mat3(self) @cname("fx_math_quat_to_mat3");
extern fn Mat4 Quat.to_mat4(self) @cname("fx_math_quat_to_mat4");
extern fn Euler Quat.to_euler(self) @cname("fx_math_quat_to_euler");
extern fn Quat quat_from_to(Vec3 from, Vec3 to) @cname("fx_math_quat_from_to");
extern fn Quat quat_from_mat3(Mat3 m) @cname("fx_math_quat_from_mat3");
extern fn Quat quat_from_mat4(Mat4 m) @cname("fx_math_quat_from_mat4");
extern fn Vec3 Quat.rotate(self, Vec3 v) @cname("fx_math_quat_rotate") @operator(*);
extern fn Quat Quat.conj(self) @cname("fx_math_quat_conj");
extern fn Vec3 Quat.unrotate(self, Vec3 v) @cname("fx_math_quat_unrotate");
extern fn Quat Quat.inverse(self) @cname("fx_math_quat_inverse");
extern fn Quat Quat.delta(self, Quat to) @cname("fx_math_quat_delta");
extern fn Quat Quat.scale(self, float s) @cname("fx_math_quat_scale");
extern fn Quat Quat.add(self, Quat b) @cname("fx_math_quat_add");
extern fn Quat Quat.neg(self) @cname("fx_math_quat_neg");
extern fn Quat Quat.nlerp_raw(self, Quat b, float t) @cname("fx_math_quat_nlerp_raw");
extern fn Quat Quat.slerp(self, Quat b, float t) @cname("fx_math_quat_slerp");
extern fn Quat Quat.nlerp(self, Quat b, float t) @cname("fx_math_quat_nlerp");
extern fn float Quat.angle(self) @cname("fx_math_quat_angle");
extern fn Vec3 Quat.axis(self) @cname("fx_math_quat_axis");
extern fn float Quat.angle_between(self, Quat b) @cname("fx_math_quat_angle_between");
extern fn bool Quat.eql(self, Quat b) @cname("fx_math_quat_eql");
extern fn bool Quat.approx_eql(self, Quat b) @cname("fx_math_quat_approx_eql");
extern fn bool Quat.same_rotation(self, Quat b) @cname("fx_math_quat_same_rotation");
extern fn bool Quat.is_finite(self) @cname("fx_math_quat_is_finite");

// ---------------------------------------------------------------- transform

extern fn Transform transform_identity() @cname("fx_math_transform_identity");
extern fn Transform transform_make(Vec3 translation, Quat rotation, Vec3 scale) @cname("fx_math_transform_make");
extern fn Transform transform_from_mat4(Mat4 m) @cname("fx_math_transform_from_mat4");
extern fn Mat4 Transform.to_mat4(self) @cname("fx_math_transform_to_mat4");
extern fn Mat3 Transform.to_mat3(self) @cname("fx_math_transform_to_mat3");
extern fn Vec3 Transform.apply(self, Vec3 p) @cname("fx_math_transform_apply");
extern fn Vec3 Transform.apply_dir(self, Vec3 d) @cname("fx_math_transform_apply_dir");
extern fn Vec3 Transform.apply_inverse(self, Vec3 p) @cname("fx_math_transform_apply_inverse");
extern fn Transform Transform.mul(self, Transform b) @cname("fx_math_transform_mul") @operator(*);
extern fn Transform Transform.inverse(self) @cname("fx_math_transform_inverse");
extern fn Transform Transform.relative_to(self, Transform parent) @cname("fx_math_transform_relative_to");
extern fn Transform Transform.moved_locally(self, Vec3 delta) @cname("fx_math_transform_moved_locally");
extern fn Transform Transform.facing(self, Vec3 target, Vec3 up_hint) @cname("fx_math_transform_facing");
extern fn Transform Transform.lerp(self, Transform b, float t) @cname("fx_math_transform_lerp");
extern fn Transform Transform.lerp_fast(self, Transform b, float t) @cname("fx_math_transform_lerp_fast");
extern fn bool Transform.eql(self, Transform b) @cname("fx_math_transform_eql");
extern fn bool Transform.approx_eql(self, Transform b) @cname("fx_math_transform_approx_eql");
extern fn bool Transform.is_finite(self) @cname("fx_math_transform_is_finite");
extern fn bool Transform.has_uniform_scale(self) @cname("fx_math_transform_has_uniform_scale");

// -------------------------------------------------------------- projections

extern fn Clip clip_gl() @cname("fx_math_clip_gl");
extern fn Clip clip_vulkan() @cname("fx_math_clip_vulkan");
extern fn Clip clip_d3d() @cname("fx_math_clip_d3d");
extern fn void fx_math_clip_depth_range(Clip clip, float* near_depth, float* far_depth);
fn float[2] Clip.depth_range(self) { float[2] r; fx_math_clip_depth_range(self, &r[0], &r[1]); return r; }
extern fn Mat4 proj_flip_y(Mat4 m, Clip clip) @cname("fx_math_proj_flip_y");
extern fn Mat4 perspective(PerspectiveDesc o) @cname("fx_math_perspective");
extern fn Mat4 infinite_perspective(InfinitePerspectiveDesc o) @cname("fx_math_infinite_perspective");
extern fn Mat4 frustum_matrix(BoxProjection o) @cname("fx_math_frustum_matrix");
extern fn Mat4 orthographic(BoxProjection o) @cname("fx_math_orthographic");
extern fn Mat4 screen(float width, float height, Clip clip) @cname("fx_math_screen");
extern fn Mat4 look_towards(Vec3 eye, Vec3 direction, Vec3 up, Handedness handedness) @cname("fx_math_look_towards");
extern fn Mat4 look_at(Vec3 eye, Vec3 target, Vec3 up, Handedness handedness) @cname("fx_math_look_at");
extern fn bool fx_math_unproject(Mat4 inverse_view_proj, Vec3 ndc, Vec3* output);
fn Vec3? unproject(Mat4 inverse_view_proj, Vec3 ndc) { Vec3 r; return fx_math_unproject(inverse_view_proj, ndc, &r) ? r : DEGENERATE~; }
extern fn Vec2 pixel_to_ndc(Vec2 pixel, float width, float height, Clip clip) @cname("fx_math_pixel_to_ndc");

// --------------------------------------------------------------------- aabb

extern fn Aabb aabb_empty() @cname("fx_math_aabb_empty");
extern fn Aabb aabb_infinite() @cname("fx_math_aabb_infinite");
extern fn Aabb aabb_make(Vec3 min, Vec3 max) @cname("fx_math_aabb_make");
extern fn Aabb aabb_from_center_extents(Vec3 center, Vec3 half_size) @cname("fx_math_aabb_from_center_extents");
extern fn Aabb Aabb.expand(self, Vec3 p) @cname("fx_math_aabb_expand");
extern fn Aabb fx_math_aabb_from_points(Vec3* points, usz count);
fn Aabb aabb_from_points(Vec3[] points) => fx_math_aabb_from_points(points.ptr, points.len);
extern fn Vec3 Aabb.center(self) @cname("fx_math_aabb_center");
extern fn Vec3 Aabb.extents(self) @cname("fx_math_aabb_extents");
extern fn Vec3 Aabb.size(self) @cname("fx_math_aabb_size");
extern fn bool Aabb.is_empty(self) @cname("fx_math_aabb_is_empty");
extern fn float Aabb.volume(self) @cname("fx_math_aabb_volume");
extern fn float Aabb.surface_area(self) @cname("fx_math_aabb_surface_area");
extern fn void fx_math_aabb_corners(Aabb b, Vec3* output);
fn Vec3[8] Aabb.corners(self) { Vec3[8] r; fx_math_aabb_corners(self, &r); return r; }
extern fn bool Aabb.contains(self, Vec3 p) @cname("fx_math_aabb_contains");
extern fn bool Aabb.contains_aabb(self, Aabb other) @cname("fx_math_aabb_contains_aabb");
extern fn bool Aabb.intersects(self, Aabb b) @cname("fx_math_aabb_intersects");
extern fn Aabb Aabb.grow(self, float amount) @cname("fx_math_aabb_grow");
extern fn Aabb Aabb.union_with(self, Aabb b) @cname("fx_math_aabb_union");
extern fn Aabb Aabb.intersection(self, Aabb b) @cname("fx_math_aabb_intersection");
extern fn Vec3 Aabb.closest_point(self, Vec3 p) @cname("fx_math_aabb_closest_point");
extern fn float Aabb.distance_sq(self, Vec3 p) @cname("fx_math_aabb_distance_sq");
extern fn float Aabb.distance(self, Vec3 p) @cname("fx_math_aabb_distance");
extern fn Aabb Aabb.transformed(self, Mat4 m) @cname("fx_math_aabb_transformed");
extern fn bool Aabb.eql(self, Aabb b) @cname("fx_math_aabb_eql");
extern fn bool Aabb.approx_eql(self, Aabb b) @cname("fx_math_aabb_approx_eql");

// ------------------------------------------------------------------- sphere

extern fn Sphere sphere_make(Vec3 center, float radius) @cname("fx_math_sphere_make");
extern fn Sphere sphere_empty() @cname("fx_math_sphere_empty");
extern fn bool Sphere.is_empty(self) @cname("fx_math_sphere_is_empty");
extern fn Sphere fx_math_sphere_from_points(Vec3* points, usz count);
fn Sphere sphere_from_points(Vec3[] points) => fx_math_sphere_from_points(points.ptr, points.len);
extern fn Sphere sphere_from_aabb(Aabb b) @cname("fx_math_sphere_from_aabb");
extern fn Aabb Sphere.aabb(self) @cname("fx_math_sphere_aabb");
extern fn bool Sphere.contains(self, Vec3 p) @cname("fx_math_sphere_contains");
extern fn bool Sphere.contains_sphere(self, Sphere other) @cname("fx_math_sphere_contains_sphere");
extern fn bool Sphere.intersects(self, Sphere b) @cname("fx_math_sphere_intersects");
extern fn bool Sphere.intersects_aabb(self, Aabb b) @cname("fx_math_sphere_intersects_aabb");
extern fn Vec3 Sphere.closest_point(self, Vec3 p) @cname("fx_math_sphere_closest_point");
extern fn float Sphere.distance(self, Vec3 p) @cname("fx_math_sphere_distance");
extern fn Sphere Sphere.transformed(self, Mat4 m) @cname("fx_math_sphere_transformed");
extern fn bool Sphere.eql(self, Sphere b) @cname("fx_math_sphere_eql");
extern fn bool Sphere.approx_eql(self, Sphere b) @cname("fx_math_sphere_approx_eql");

// -------------------------------------------------------------------- plane

extern fn Plane plane_make(Vec3 unit_normal, float d) @cname("fx_math_plane_make");
extern fn Plane plane_from_point_normal(Vec3 point, Vec3 normal) @cname("fx_math_plane_from_point_normal");
extern fn Plane plane_from_points(Vec3 a, Vec3 b, Vec3 c) @cname("fx_math_plane_from_points");
extern fn Plane Plane.normalized(self) @cname("fx_math_plane_normalized");
extern fn float Plane.distance(self, Vec3 point) @cname("fx_math_plane_distance");
extern fn PlaneSide Plane.classify(self, Vec3 point, float tolerance) @cname("fx_math_plane_classify");
extern fn Vec3 Plane.project(self, Vec3 point) @cname("fx_math_plane_project");
extern fn Vec3 Plane.reflect_point(self, Vec3 point) @cname("fx_math_plane_reflect_point");
extern fn Plane Plane.flipped(self) @cname("fx_math_plane_flipped");
extern fn bool Plane.approx_eql(self, Plane b) @cname("fx_math_plane_approx_eql");

// ---------------------------------------------------------------------- ray

extern fn Ray ray_make(Vec3 origin, Vec3 direction) @cname("fx_math_ray_make");
extern fn Ray ray_between(Vec3 from, Vec3 to) @cname("fx_math_ray_between");
extern fn Vec3 Ray.at(self, float t) @cname("fx_math_ray_at");
extern fn Vec3 Ray.closest_point(self, Vec3 p) @cname("fx_math_ray_closest_point");
extern fn float Ray.distance(self, Vec3 p) @cname("fx_math_ray_distance");
extern fn bool fx_math_ray_intersect_plane(Ray r, Plane p, float* t_out);
fn float? Ray.intersect_plane(self, Plane p) { float r; return fx_math_ray_intersect_plane(self, p, &r) ? r : MISS~; }
extern fn bool fx_math_ray_intersect_sphere(Ray r, Sphere s, float* t_out);
fn float? Ray.intersect_sphere(self, Sphere s) { float r; return fx_math_ray_intersect_sphere(self, s, &r) ? r : MISS~; }
extern fn bool fx_math_ray_intersect_aabb(Ray r, Aabb b, float* t_out);
fn float? Ray.intersect_aabb(self, Aabb b) { float r; return fx_math_ray_intersect_aabb(self, b, &r) ? r : MISS~; }
extern fn bool fx_math_ray_intersect_triangle(Ray r, Vec3 a, Vec3 b, Vec3 c, TriangleHit* output);
fn TriangleHit? Ray.intersect_triangle(self, Vec3 a, Vec3 b, Vec3 c) { TriangleHit r; return fx_math_ray_intersect_triangle(self, a, b, c, &r) ? r : MISS~; }
extern fn bool fx_math_ray_through_pixel(Mat4 inverse_view_proj, Vec2 pixel, float width, float height, Clip clip, Ray* output);
fn Ray? ray_through_pixel(Mat4 inverse_view_proj, Vec2 pixel, float width, float height, Clip clip) { Ray r; return fx_math_ray_through_pixel(inverse_view_proj, pixel, width, height, clip, &r) ? r : DEGENERATE~; }
extern fn bool Ray.approx_eql(self, Ray b) @cname("fx_math_ray_approx_eql");

// ------------------------------------------------------------------ frustum

extern fn Frustum frustum_from_view_projection(Mat4 m, Clip clip) @cname("fx_math_frustum_from_view_projection");
extern fn bool Frustum.contains_point(&self, Vec3 p) @cname("fx_math_frustum_contains_point");
extern fn Containment Frustum.test_sphere(&self, Sphere s) @cname("fx_math_frustum_test_sphere");
extern fn Containment Frustum.test_aabb(&self, Aabb b) @cname("fx_math_frustum_test_aabb");

// --------------------------- easing: t clamped to [0, 1], 0 at 0 and 1 at 1

extern fn float ease_linear(float t) @cname("fx_math_ease_linear");
extern fn float ease_quad_in(float t) @cname("fx_math_ease_quad_in");
extern fn float ease_quad_out(float t) @cname("fx_math_ease_quad_out");
extern fn float ease_quad_in_out(float t) @cname("fx_math_ease_quad_in_out");
extern fn float ease_cubic_in(float t) @cname("fx_math_ease_cubic_in");
extern fn float ease_cubic_out(float t) @cname("fx_math_ease_cubic_out");
extern fn float ease_cubic_in_out(float t) @cname("fx_math_ease_cubic_in_out");
extern fn float ease_quart_in(float t) @cname("fx_math_ease_quart_in");
extern fn float ease_quart_out(float t) @cname("fx_math_ease_quart_out");
extern fn float ease_quart_in_out(float t) @cname("fx_math_ease_quart_in_out");
extern fn float ease_quint_in(float t) @cname("fx_math_ease_quint_in");
extern fn float ease_quint_out(float t) @cname("fx_math_ease_quint_out");
extern fn float ease_quint_in_out(float t) @cname("fx_math_ease_quint_in_out");
extern fn float ease_sine_in(float t) @cname("fx_math_ease_sine_in");
extern fn float ease_sine_out(float t) @cname("fx_math_ease_sine_out");
extern fn float ease_sine_in_out(float t) @cname("fx_math_ease_sine_in_out");
extern fn float ease_expo_in(float t) @cname("fx_math_ease_expo_in");
extern fn float ease_expo_out(float t) @cname("fx_math_ease_expo_out");
extern fn float ease_expo_in_out(float t) @cname("fx_math_ease_expo_in_out");
extern fn float ease_circ_in(float t) @cname("fx_math_ease_circ_in");
extern fn float ease_circ_out(float t) @cname("fx_math_ease_circ_out");
extern fn float ease_circ_in_out(float t) @cname("fx_math_ease_circ_in_out");
extern fn float ease_back_in(float t) @cname("fx_math_ease_back_in");
extern fn float ease_back_out(float t) @cname("fx_math_ease_back_out");
extern fn float ease_back_in_out(float t) @cname("fx_math_ease_back_in_out");
extern fn float ease_elastic_in(float t) @cname("fx_math_ease_elastic_in");
extern fn float ease_elastic_out(float t) @cname("fx_math_ease_elastic_out");
extern fn float ease_elastic_in_out(float t) @cname("fx_math_ease_elastic_in_out");
extern fn float ease_bounce_out(float t) @cname("fx_math_ease_bounce_out");
extern fn float ease_bounce_in(float t) @cname("fx_math_ease_bounce_in");
extern fn float ease_bounce_in_out(float t) @cname("fx_math_ease_bounce_in_out");
extern fn float Ease.apply(self, float t) @cname("fx_math_ease_apply");
extern fn bool Ease.overshoots(self) @cname("fx_math_ease_overshoots");
extern fn bool Ease.is_monotonic(self) @cname("fx_math_ease_is_monotonic");
