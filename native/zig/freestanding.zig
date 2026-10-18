// SPDX-License-Identifier: BSL-1.0
//! What the C asks of <math.h> where there is no C library -
//! wasm32-freestanding, a browser build - and the compiler's own runtime
//! does not have: the same functions the Zig API is built with (see
//! eval_builtins.zig). Weak, so that a C library linked beside it wins.
const std = @import("std");

fn atan2f(y: f32, x: f32) callconv(.c) f32 {
    return std.math.atan2(y, x);
}
fn acosf(value: f32) callconv(.c) f32 {
    return std.math.acos(value);
}
fn asinf(value: f32) callconv(.c) f32 {
    return std.math.asin(value);
}

comptime {
    @export(&atan2f, .{ .name = "atan2f", .linkage = .weak });
    @export(&acosf, .{ .name = "acosf", .linkage = .weak });
    @export(&asinf, .{ .name = "asinf", .linkage = .weak });
}
