// SPDX-License-Identifier: BSL-1.0

//! Where the Zig face of the library meets the C one: `Code/Foundation/Math/fluxion_math.h`
//! as Zig sees it, and the two helpers every method goes through.
//!
//! The header's functions are `static inline`, so its translation is Zig
//! source, not a list of symbols: a call into it inlines like any Zig call,
//! and runs at compile time like one too - which is why `Vec3.zero.add(...)`
//! still works in a `const` at file scope.
//!
//! A Zig type and its C twin have the same fields under the same names, so
//! one becomes the other field by field. `Quat` and `Transform` are files, and
//! a file is a struct Zig lays out as it likes, so reading one's bytes as the
//! other's would not do; the copy is the moves the value takes anyway once
//! inlined. Neither helper loops: an `inline for` here would be counted against
//! the branch quota of every function these are inlined into.

const std = @import("std");
const builtin = @import("builtin");

/// `Code/Foundation/Math/fluxion_math.h`, translated.
pub const c = @import("fluxion_math_c");

/// `value`, a Zig type or its C twin, as `T`. Both have the fields of one of
/// the library's types under the same names.
pub inline fn fxAs(comptime T: type, value: anytype) T {
    const V = @TypeOf(value);
    if (V == T) return value;
    if (comptime @typeInfo(T) != .@"struct") return value;
    if (comptime @hasField(T, "w")) return .{ .x = value.x, .y = value.y, .z = value.z, .w = value.w };
    if (comptime @hasField(T, "z")) return .{ .x = value.x, .y = value.y, .z = value.z };
    if (comptime @hasField(T, "y")) return .{ .x = value.x, .y = value.y };
    if (comptime @hasField(T, "cols")) {
        const Col = @typeInfo(@FieldType(T, "cols")).array.child;
        return switch (comptime @typeInfo(@FieldType(T, "cols")).array.len) {
            2 => .{ .cols = .{ fxAs(Col, value.cols[0]), fxAs(Col, value.cols[1]) } },
            3 => .{ .cols = .{ fxAs(Col, value.cols[0]), fxAs(Col, value.cols[1]), fxAs(Col, value.cols[2]) } },
            4 => .{ .cols = .{ fxAs(Col, value.cols[0]), fxAs(Col, value.cols[1]), fxAs(Col, value.cols[2]), fxAs(Col, value.cols[3]) } },
            else => comptime unreachable,
        };
    }
    if (comptime @hasField(T, "translation")) return .{
        .translation = fxAs(@FieldType(T, "translation"), value.translation),
        .rotation = fxAs(@FieldType(T, "rotation"), value.rotation),
        .scale = fxAs(@FieldType(T, "scale"), value.scale),
    };
    if (comptime @hasField(T, "min")) return .{
        .min = fxAs(@FieldType(T, "min"), value.min),
        .max = fxAs(@FieldType(T, "max"), value.max),
    };
    if (comptime @hasField(T, "radius")) return .{
        .center = fxAs(@FieldType(T, "center"), value.center),
        .radius = value.radius,
    };
    if (comptime @hasField(T, "normal")) return .{
        .normal = fxAs(@FieldType(T, "normal"), value.normal),
        .d = value.d,
    };
    if (comptime @hasField(T, "origin")) return .{
        .origin = fxAs(@FieldType(T, "origin"), value.origin),
        .direction = fxAs(@FieldType(T, "direction"), value.direction),
    };
    if (comptime @hasField(T, "planes")) {
        const P = @typeInfo(@FieldType(T, "planes")).array.child;
        const p = value.planes;
        return .{ .planes = .{ fxAs(P, p[0]), fxAs(P, p[1]), fxAs(P, p[2]), fxAs(P, p[3]), fxAs(P, p[4]), fxAs(P, p[5]) } };
    }
    @compileError("fluxion-math has no C twin for " ++ @typeName(T));
}

/// One argument as the C parameter of type `P` takes it: a value read as
/// its twin, a pointer cast, an enum its number.
inline fn arg(comptime P: type, value: anytype) P {
    const A = @TypeOf(value);
    if (A == P) return value;
    return switch (@typeInfo(A)) {
        .pointer => @ptrCast(value),
        .comptime_float, .comptime_int => value,
        .int => @intCast(value),
        .@"enum" => @intCast(@backingInt(value)),
        else => fxAs(P, value),
    };
}

fn Return(comptime f: anytype) type {
    return @typeInfo(@TypeOf(f)).@"fn".return_type.?;
}

/// `f`, a function of the C header, called with Zig values.
pub inline fn fxCall(comptime f: anytype, args: anytype) Return(f) {
    const P = @typeInfo(@TypeOf(f)).@"fn".param_types;
    comptime std.debug.assert(P.len == args.len);
    return switch (comptime P.len) {
        0 => f(),
        1 => f(arg(P[0].?, args[0])),
        2 => f(arg(P[0].?, args[0]), arg(P[1].?, args[1])),
        3 => f(arg(P[0].?, args[0]), arg(P[1].?, args[1]), arg(P[2].?, args[2])),
        4 => f(arg(P[0].?, args[0]), arg(P[1].?, args[1]), arg(P[2].?, args[2]), arg(P[3].?, args[3])),
        5 => f(arg(P[0].?, args[0]), arg(P[1].?, args[1]), arg(P[2].?, args[2]), arg(P[3].?, args[3]), arg(P[4].?, args[4])),
        6 => f(arg(P[0].?, args[0]), arg(P[1].?, args[1]), arg(P[2].?, args[2]), arg(P[3].?, args[3]), arg(P[4].?, args[4]), arg(P[5].?, args[5])),
        else => @compileError("fxCall takes up to six arguments"),
    };
}

// Without a C library - wasm32-freestanding - the header's acosf, asinf and
// atan2f come from here; tanf and fmodf are compiler_rt's already.
comptime {
    if (!builtin.link_libc) {
        @export(&acosf, .{ .name = "acosf", .linkage = .weak });
        @export(&asinf, .{ .name = "asinf", .linkage = .weak });
        @export(&atan2f, .{ .name = "atan2f", .linkage = .weak });
    }
}
fn acosf(x: f32) callconv(.c) f32 {
    return std.math.acos(x);
}
fn asinf(x: f32) callconv(.c) f32 {
    return std.math.asin(x);
}
fn atan2f(y: f32, x: f32) callconv(.c) f32 {
    return std.math.atan2(y, x);
}
