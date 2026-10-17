// SPDX-License-Identifier: BSL-1.0
const bridge = @import("c.zig");
const native = bridge.api;

const std = @import("std");

const scalar = @import("scalars.zig");
const vec = @import("vectors.zig");
const mat = @import("matrices.zig");
const Quat = @import("rotation.zig");

const Vec3 = vec.Vec3;
const Mat3 = mat.Mat3;
const Mat4 = mat.Mat4;

const Transform = @This();

translation: Vec3 = .zero,
rotation: Quat = .identity,
scale: Vec3 = .one,

pub const identity: Transform = .{};

pub inline fn init(translation: Vec3, rotation: Quat, s: Vec3) Transform {
    return .{ .translation = translation, .rotation = rotation, .scale = s };
}

pub inline fn fromTranslation(t: Vec3) Transform {
    return .{ .translation = t };
}

pub inline fn fromRotation(r: Quat) Transform {
    return .{ .rotation = r };
}

pub inline fn fromScale(s: Vec3) Transform {
    return .{ .scale = s };
}

pub inline fn fromUniformScale(s: f32) Transform {
    return .{ .scale = .splat(s) };
}

pub fn fromMat4(m: Mat4) Transform {
    const c_m = bridge.convert(native.fxm_mat4, m);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_from_mat4(c_m));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_from_mat4(&out, &c_m);
    return bridge.convert(Transform, out);
}

pub fn toMat4(self: Transform) Mat4 {
    const c_self = bridge.convert(native.fxm_transform, self);
    if (@inComptime()) return bridge.convert(Mat4, native.m_transform_to_mat4(c_self));
    var out: native.fxm_mat4 = undefined;
    native.fxm_transform_to_mat4(&out, &c_self);
    return bridge.convert(Mat4, out);
}

pub fn toMat3(self: Transform) Mat3 {
    const c_self = bridge.convert(native.fxm_transform, self);
    if (@inComptime()) return bridge.convert(Mat3, native.m_transform_to_mat3(c_self));
    var out: native.fxm_mat3 = undefined;
    native.fxm_transform_to_mat3(&out, &c_self);
    return bridge.convert(Mat3, out);
}

pub inline fn apply(self: Transform, p: Vec3) Vec3 {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_p = bridge.convert(native.fxm_vec3, p);
    if (@inComptime()) return bridge.convert(Vec3, native.m_transform_apply(c_self, c_p));
    var out: native.fxm_vec3 = undefined;
    native.fxm_transform_apply(&out, &c_self, &c_p);
    return bridge.convert(Vec3, out);
}

pub inline fn applyDir(self: Transform, d: Vec3) Vec3 {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_d = bridge.convert(native.fxm_vec3, d);
    if (@inComptime()) return bridge.convert(Vec3, native.m_transform_apply_dir(c_self, c_d));
    var out: native.fxm_vec3 = undefined;
    native.fxm_transform_apply_dir(&out, &c_self, &c_d);
    return bridge.convert(Vec3, out);
}

pub fn applyInverse(self: Transform, p: Vec3) Vec3 {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_p = bridge.convert(native.fxm_vec3, p);
    if (@inComptime()) return bridge.convert(Vec3, native.m_transform_apply_inverse(c_self, c_p));
    var out: native.fxm_vec3 = undefined;
    native.fxm_transform_apply_inverse(&out, &c_self, &c_p);
    return bridge.convert(Vec3, out);
}

pub fn mul(a: Transform, b: Transform) Transform {
    const c_a = bridge.convert(native.fxm_transform, a);
    const c_b = bridge.convert(native.fxm_transform, b);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_mul(c_a, c_b));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_mul(&out, &c_a, &c_b);
    return bridge.convert(Transform, out);
}

pub fn inverse(self: Transform) Transform {
    const c_self = bridge.convert(native.fxm_transform, self);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_inverse(c_self));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_inverse(&out, &c_self);
    return bridge.convert(Transform, out);
}

pub fn relativeTo(self: Transform, parent: Transform) Transform {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_parent = bridge.convert(native.fxm_transform, parent);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_relative_to(c_self, c_parent));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_relative_to(&out, &c_self, &c_parent);
    return bridge.convert(Transform, out);
}

pub inline fn translated(self: Transform, delta: Vec3) Transform {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_delta = bridge.convert(native.fxm_vec3, delta);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_translated(c_self, c_delta));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_translated(&out, &c_self, &c_delta);
    return bridge.convert(Transform, out);
}

pub fn movedLocally(self: Transform, delta: Vec3) Transform {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_delta = bridge.convert(native.fxm_vec3, delta);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_moved_locally(c_self, c_delta));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_moved_locally(&out, &c_self, &c_delta);
    return bridge.convert(Transform, out);
}

pub inline fn rotated(self: Transform, q: Quat) Transform {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_q = bridge.convert(native.fxm_quat, q);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_rotated(c_self, c_q));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_rotated(&out, &c_self, &c_q);
    return bridge.convert(Transform, out);
}

pub inline fn scaledBy(self: Transform, s: Vec3) Transform {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_s = bridge.convert(native.fxm_vec3, s);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_scaled_by(c_self, c_s));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_scaled_by(&out, &c_self, &c_s);
    return bridge.convert(Transform, out);
}

pub inline fn right(self: Transform) Vec3 {
    const c_self = bridge.convert(native.fxm_transform, self);
    if (@inComptime()) return bridge.convert(Vec3, native.m_transform_right(c_self));
    var out: native.fxm_vec3 = undefined;
    native.fxm_transform_right(&out, &c_self);
    return bridge.convert(Vec3, out);
}

pub inline fn up(self: Transform) Vec3 {
    const c_self = bridge.convert(native.fxm_transform, self);
    if (@inComptime()) return bridge.convert(Vec3, native.m_transform_up(c_self));
    var out: native.fxm_vec3 = undefined;
    native.fxm_transform_up(&out, &c_self);
    return bridge.convert(Vec3, out);
}

pub inline fn forward(self: Transform) Vec3 {
    const c_self = bridge.convert(native.fxm_transform, self);
    if (@inComptime()) return bridge.convert(Vec3, native.m_transform_forward(c_self));
    var out: native.fxm_vec3 = undefined;
    native.fxm_transform_forward(&out, &c_self);
    return bridge.convert(Vec3, out);
}

pub inline fn back(self: Transform) Vec3 {
    const c_self = bridge.convert(native.fxm_transform, self);
    if (@inComptime()) return bridge.convert(Vec3, native.m_transform_back(c_self));
    var out: native.fxm_vec3 = undefined;
    native.fxm_transform_back(&out, &c_self);
    return bridge.convert(Vec3, out);
}

pub fn facing(self: Transform, target: Vec3, up_hint: Vec3) Transform {
    const c_self = bridge.convert(native.fxm_transform, self);
    const c_target = bridge.convert(native.fxm_vec3, target);
    const c_up_hint = bridge.convert(native.fxm_vec3, up_hint);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_facing(c_self, c_target, c_up_hint));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_facing(&out, &c_self, &c_target, &c_up_hint);
    return bridge.convert(Transform, out);
}

pub fn lerp(a: Transform, b: Transform, t: f32) Transform {
    const c_a = bridge.convert(native.fxm_transform, a);
    const c_b = bridge.convert(native.fxm_transform, b);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_lerp(c_a, c_b, bridge.convert(f32, t)));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_lerp(&out, &c_a, &c_b, bridge.convert(f32, t));
    return bridge.convert(Transform, out);
}

pub fn lerpFast(a: Transform, b: Transform, t: f32) Transform {
    const c_a = bridge.convert(native.fxm_transform, a);
    const c_b = bridge.convert(native.fxm_transform, b);
    if (@inComptime()) return bridge.convert(Transform, native.m_transform_lerp_fast(c_a, c_b, bridge.convert(f32, t)));
    var out: native.fxm_transform = undefined;
    native.fxm_transform_lerp_fast(&out, &c_a, &c_b, bridge.convert(f32, t));
    return bridge.convert(Transform, out);
}

pub fn eql(a: Transform, b: Transform) bool {
    const c_a = bridge.convert(native.fxm_transform, a);
    const c_b = bridge.convert(native.fxm_transform, b);
    const out = if (@inComptime()) native.m_transform_eql(c_a, c_b) else native.fxm_transform_eql(&c_a, &c_b);
    return bridge.convert(bool, out);
}

pub fn approxEql(a: Transform, b: Transform) bool {
    const c_a = bridge.convert(native.fxm_transform, a);
    const c_b = bridge.convert(native.fxm_transform, b);
    const out = if (@inComptime()) native.m_transform_approx_eql(c_a, c_b) else native.fxm_transform_approx_eql(&c_a, &c_b);
    return bridge.convert(bool, out);
}

pub fn isFinite(self: Transform) bool {
    const c_self = bridge.convert(native.fxm_transform, self);
    const out = if (@inComptime()) native.m_transform_is_finite(c_self) else native.fxm_transform_is_finite(&c_self);
    return bridge.convert(bool, out);
}

pub fn hasUniformScale(self: Transform) bool {
    const c_self = bridge.convert(native.fxm_transform, self);
    const out = if (@inComptime()) native.m_transform_has_uniform_scale(c_self) else native.fxm_transform_has_uniform_scale(&c_self);
    return bridge.convert(bool, out);
}

pub fn format(self: Transform, w: *std.Io.Writer) std.Io.Writer.Error!void {
    try w.print("at {f}, {f}", .{ self.translation, self.rotation });
    if (!self.scale.approxEql(.one)) try w.print(", scaled {f}", .{self.scale});
}
