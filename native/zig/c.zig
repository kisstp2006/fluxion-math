// SPDX-License-Identifier: BSL-1.0
const std = @import("std");
const fx_meta = @import("fx_meta.zig");
pub const api = @import("math_eval");
pub inline fn convert(comptime T: type, value: anytype) T {
    @setEvalBranchQuota(100000);
    if (T == @TypeOf(value)) return value;
    return switch (@typeInfo(T)) {
        .@"enum" => @fromBackingInt(@intCast(value)),
        .bool => value != 0,
        .int => switch (@typeInfo(@TypeOf(value))) {
            .@"enum" => @backingInt(value),
            .bool => @intFromBool(value),
            else => @intCast(value),
        },
        .float => @floatCast(value),
        .array => |info| blk: {
            var result: T = undefined;
            for (0..info.len) |i| result[i] = convert(info.child, value[i]);
            break :blk result;
        },
        .@"struct" => blk: {
            var result: T = undefined;
            inline for (fx_meta.fields(T)) |field| @field(result, field.name) = convert(field.type, @field(value, field.name));
            break :blk result;
        },
        else => @compileError("unsupported C math value"),
    };
}
