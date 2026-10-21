// SPDX-License-Identifier: BSL-1.0
const std = @import("std");
const builtin = @import("builtin");

pub const scalar = @import("scalars.zig");
pub const vec = @import("vectors.zig");
pub const mat = @import("matrices.zig");
pub const proj = @import("projections.zig");
pub const bounds = @import("geometry.zig");
pub const ease = @import("easing.zig");

pub const Quat = @import("rotation.zig");

pub const Transform = @import("pose.zig");

pub const Vec2 = vec.Vec2;
pub const Vec3 = vec.Vec3;
pub const Vec4 = vec.Vec4;

pub const Mat2 = mat.Mat2;
pub const Mat3 = mat.Mat3;
pub const Mat4 = mat.Mat4;

pub const Aabb = bounds.Aabb;
pub const Sphere = bounds.Sphere;
pub const Plane = bounds.Plane;
pub const Ray = bounds.Ray;
pub const Frustum = bounds.Frustum;
pub const Containment = bounds.Containment;

pub const Clip = proj.Clip;

pub const Handedness = proj.Handedness;

pub inline fn vec2(x: f32, y: f32) Vec2 {
    return .{ .x = x, .y = y };
}

pub inline fn vec3(x: f32, y: f32, z: f32) Vec3 {
    return .{ .x = x, .y = y, .z = z };
}

pub inline fn vec4(x: f32, y: f32, z: f32, w: f32) Vec4 {
    return .{ .x = x, .y = y, .z = z, .w = w };
}

pub const radians = scalar.radians;

pub const degrees = scalar.degrees;

pub const lerp = scalar.lerp;
pub const clamp = scalar.clamp;
pub const saturate = scalar.saturate;

pub const approx = scalar.approx;

pub const perspective = proj.perspective;
pub const orthographic = proj.orthographic;
pub const lookAt = proj.lookAt;

comptime {
    // What the C asks of <math.h>, where there is no C library to have it.
    if (builtin.target.os.tag == .freestanding) _ = @import("freestanding.zig");
}
