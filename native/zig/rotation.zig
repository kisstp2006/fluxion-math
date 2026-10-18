pub const Euler = struct { pitch: f32, yaw: f32, roll: f32 };
// SPDX-License-Identifier: BSL-1.0
const bridge = @import("c.zig");
const native = bridge.api;

const std = @import("std");

const scalar = @import("scalars.zig");
const vec = @import("vectors.zig");
const mat = @import("matrices.zig");

const Vec3 = vec.Vec3;
const Vec4 = vec.Vec4;
const Mat3 = mat.Mat3;
const Mat4 = mat.Mat4;

const Quat = @This();

x: f32 = 0,
y: f32 = 0,
z: f32 = 0,
w: f32 = 1,

pub const identity: Quat = .{ .x = 0, .y = 0, .z = 0, .w = 1 };

pub inline fn init(x: f32, y: f32, z: f32, w: f32) Quat {
    return .{ .x = x, .y = y, .z = z, .w = w };
}

pub fn fromAxisAngle(rotation_axis: Vec3, radians: f32) Quat {
    const c_rotation_axis = bridge.convert(native.fxm_vec3, rotation_axis);
    return bridge.convert(Quat, native.m_quat_from_axis_angle(c_rotation_axis, bridge.convert(f32, radians)));
}

pub fn fromEuler(pitch: f32, yaw: f32, roll: f32) Quat {
    return bridge.convert(Quat, native.m_quat_from_euler(bridge.convert(f32, pitch), bridge.convert(f32, yaw), bridge.convert(f32, roll)));
}

pub fn toEuler(self: Quat) Euler {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Euler, native.m_quat_to_euler(c_self));
}

pub fn fromTo(from: Vec3, to: Vec3) Quat {
    const c_from = bridge.convert(native.fxm_vec3, from);
    const c_to = bridge.convert(native.fxm_vec3, to);
    return bridge.convert(Quat, native.m_quat_from_to(c_from, c_to));
}

pub fn fromMat3(m: Mat3) Quat {
    const c_m = bridge.convert(native.fxm_mat3, m);
    return bridge.convert(Quat, native.m_quat_from_mat3(c_m));
}

pub fn fromMat4(m: Mat4) Quat {
    const c_m = bridge.convert(native.fxm_mat4, m);
    return bridge.convert(Quat, native.m_quat_from_mat4(c_m));
}

pub fn mul(a: Quat, b: Quat) Quat {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    return bridge.convert(Quat, native.m_quat_mul(c_a, c_b));
}

pub fn rotate(self: Quat, v: Vec3) Vec3 {
    const c_self = bridge.convert(native.fxm_quat, self);
    const c_v = bridge.convert(native.fxm_vec3, v);
    return bridge.convert(Vec3, native.m_quat_rotate(c_self, c_v));
}

pub fn unrotate(self: Quat, v: Vec3) Vec3 {
    const c_self = bridge.convert(native.fxm_quat, self);
    const c_v = bridge.convert(native.fxm_vec3, v);
    return bridge.convert(Vec3, native.m_quat_unrotate(c_self, c_v));
}

pub inline fn conj(self: Quat) Quat {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Quat, native.m_quat_conj(c_self));
}

pub fn inverse(self: Quat) Quat {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Quat, native.m_quat_inverse(c_self));
}

pub fn delta(from: Quat, to: Quat) Quat {
    const c_from = bridge.convert(native.fxm_quat, from);
    const c_to = bridge.convert(native.fxm_quat, to);
    return bridge.convert(Quat, native.m_quat_delta(c_from, c_to));
}

pub inline fn dot(a: Quat, b: Quat) f32 {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    const out = native.m_quat_dot(c_a, c_b);
    return bridge.convert(f32, out);
}

pub inline fn lenSq(self: Quat) f32 {
    const c_self = bridge.convert(native.fxm_quat, self);
    const out = native.m_quat_len_sq(c_self);
    return bridge.convert(f32, out);
}

pub inline fn len(self: Quat) f32 {
    const c_self = bridge.convert(native.fxm_quat, self);
    const out = native.m_quat_len(c_self);
    return bridge.convert(f32, out);
}

pub fn norm(self: Quat) Quat {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Quat, native.m_quat_norm(c_self));
}

pub inline fn scale(self: Quat, s: f32) Quat {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Quat, native.m_quat_scale(c_self, bridge.convert(f32, s)));
}

pub inline fn add(a: Quat, b: Quat) Quat {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    return bridge.convert(Quat, native.m_quat_add(c_a, c_b));
}

pub inline fn neg(self: Quat) Quat {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Quat, native.m_quat_neg(c_self));
}

pub fn slerp(a: Quat, b: Quat, t: f32) Quat {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    return bridge.convert(Quat, native.m_quat_slerp(c_a, c_b, bridge.convert(f32, t)));
}

pub fn nlerp(a: Quat, b: Quat, t: f32) Quat {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    return bridge.convert(Quat, native.m_quat_nlerp(c_a, c_b, bridge.convert(f32, t)));
}

pub fn angle(self: Quat) f32 {
    const c_self = bridge.convert(native.fxm_quat, self);
    const out = native.m_quat_angle(c_self);
    return bridge.convert(f32, out);
}

pub fn axis(self: Quat) Vec3 {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Vec3, native.m_quat_axis(c_self));
}

pub fn angleBetween(a: Quat, b: Quat) f32 {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    const out = native.m_quat_angle_between(c_a, c_b);
    return bridge.convert(f32, out);
}

pub fn toMat3(self: Quat) Mat3 {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Mat3, native.m_quat_to_mat3(c_self));
}

pub fn toMat4(self: Quat) Mat4 {
    const c_self = bridge.convert(native.fxm_quat, self);
    return bridge.convert(Mat4, native.m_quat_to_mat4(c_self));
}

pub inline fn eql(a: Quat, b: Quat) bool {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    const out = native.m_quat_eql(c_a, c_b);
    return bridge.convert(bool, out);
}

pub fn approxEql(a: Quat, b: Quat) bool {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    const out = native.m_quat_approx_eql(c_a, c_b);
    return bridge.convert(bool, out);
}

pub fn sameRotation(a: Quat, b: Quat) bool {
    const c_a = bridge.convert(native.fxm_quat, a);
    const c_b = bridge.convert(native.fxm_quat, b);
    const out = native.m_quat_same_rotation(c_a, c_b);
    return bridge.convert(bool, out);
}

pub fn isFinite(self: Quat) bool {
    const c_self = bridge.convert(native.fxm_quat, self);
    const out = native.m_quat_is_finite(c_self);
    return bridge.convert(bool, out);
}

pub inline fn vec4(self: Quat) Vec4 {
    return .{ .x = self.x, .y = self.y, .z = self.z, .w = self.w };
}

pub inline fn fromVec4(v: Vec4) Quat {
    return .{ .x = v.x, .y = v.y, .z = v.z, .w = v.w };
}

pub inline fn array(self: Quat) [4]f32 {
    return .{ self.x, self.y, self.z, self.w };
}

pub inline fn fromArray(a: [4]f32) Quat {
    return .{ .x = a[0], .y = a[1], .z = a[2], .w = a[3] };
}

pub fn format(self: Quat, w: *std.Io.Writer) std.Io.Writer.Error!void {
    const a = self.angle();
    if (a < 1e-6) {
        try w.writeAll("no rotation");
        return;
    }
    try w.print("{d:.1} deg about {f}", .{ scalar.degrees(a), self.axis() });
}
