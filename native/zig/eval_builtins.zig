// SPDX-License-Identifier: BSL-1.0
const std = @import("std");

// Only libm/compiler primitives live here. All Fluxion algorithms are translated from C.
pub fn tanf(value: f32) f32 {
    return @tan(value);
}
pub fn fminf(a: f32, b: f32) f32 {
    return @min(a, b);
}
pub fn fmaxf(a: f32, b: f32) f32 {
    return @max(a, b);
}
pub fn fmaf(a: f32, b: f32, c: f32) f32 {
    return @mulAdd(f32, a, b, c);
}
pub fn acosf(value: f32) f32 {
    return std.math.acos(value);
}
pub fn asinf(value: f32) f32 {
    return std.math.asin(value);
}
pub fn atan2f(y: f32, x: f32) f32 {
    return std.math.atan2(y, x);
}
pub fn fmodf(a: f32, b: f32) f32 {
    return @rem(a, b);
}
pub fn isfinite(value: f32) c_int {
    return @intFromBool(std.math.isFinite(value));
}
