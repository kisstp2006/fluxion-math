// SPDX-License-Identifier: BSL-1.0
//! What `zig build test` builds for wasm32-freestanding and never runs: the
//! library as a browser build has it, with no C library under it, so that a
//! call into the C that has nothing to link against there fails the suite.
const math = @import("fluxion_math");

const Vec3 = extern struct { x: f32, y: f32, z: f32 };
const Quat = extern struct { x: f32, y: f32, z: f32, w: f32 };
const Euler = extern struct { pitch: f32, yaw: f32, roll: f32 };
extern fn fxm_vec3_angle_between(self: *const Vec3, b: *const Vec3) f32;
extern fn fxm_quat_to_euler(out: *Euler, self: *const Quat) void;
extern fn fxm_quat_slerp(out: *Quat, a: *const Quat, b: *const Quat, t: f32) void;

export fn check(x: f32, y: f32, z: f32) f32 {
    const v = math.vec3(x, y, z);
    const m = math.perspective(.{ .fov_y = 1.2, .aspect = x, .near = 0.1, .far = 100, .clip = .gl }).mul(math.lookAt(v, math.vec3(0, 0, 0), math.vec3(0, 1, 0), .right));
    const q = math.Quat.fromAxisAngle(math.vec3(0, 1, 0), y);
    const r = q.slerp(math.Quat.identity, z);
    // The C's own functions, which the Zig above does not reach.
    const a: Vec3 = .{ .x = x, .y = y, .z = z };
    const b: Vec3 = .{ .x = z, .y = x, .z = y };
    var euler: Euler = undefined;
    fxm_quat_to_euler(&euler, &.{ .x = r.x, .y = r.y, .z = r.z, .w = r.w });
    var s: Quat = undefined;
    fxm_quat_slerp(&s, &.{ .x = 0, .y = 0, .z = 0, .w = 1 }, &.{ .x = x, .y = y, .z = z, .w = 1 }, 0.5);
    return m.cols[0].x + r.w + v.angleBetween(math.vec3(1, 0, 0)) + fxm_vec3_angle_between(&a, &b) + euler.yaw + s.w;
}
