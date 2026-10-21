// SPDX-License-Identifier: BSL-1.0
const std = @import("std");
const fx_meta = @import("fx_meta.zig");
const math = @import("fluxion_math");
fn emit(out: [*]f32, at: *usize, value: anytype) void {
    const T = @TypeOf(value);
    switch (@typeInfo(T)) {
        .float => {
            out[at.*] = value;
            at.* += 1;
        },
        .bool => {
            out[at.*] = @floatFromInt(@intFromBool(value));
            at.* += 1;
        },
        .@"enum" => {
            out[at.*] = @floatFromInt(@backingInt(value));
            at.* += 1;
        },
        .array => for (value) |v| emit(out, at, v),
        .@"struct" => inline for (fx_meta.fields(T)) |field| emit(out, at, @field(value, field.name)),
        .optional => |info| {
            emit(out, at, value != null);
            emit(out, at, value orelse std.mem.zeroes(info.child));
        },
        else => @compileError("unhandled result"),
    }
}
fn vector(comptime N: usize, input: [*]const f32, offset: usize) switch (N) {
    2 => math.Vec2,
    3 => math.Vec3,
    4 => math.Vec4,
    else => unreachable,
} {
    const T = switch (N) {
        2 => math.Vec2,
        3 => math.Vec3,
        4 => math.Vec4,
        else => unreachable,
    };
    var result: T = undefined;
    inline for (fx_meta.fields(T), 0..) |field, i| @field(result, field.name) = input[(offset + i) % 32];
    return result;
}
fn rotation(input: [*]const f32, offset: usize) math.Quat {
    return .fromEuler(input[offset % 32], input[(offset + 1) % 32], input[(offset + 2) % 32]);
}
fn matrix(comptime N: usize, input: [*]const f32, offset: usize) switch (N) {
    2 => math.Mat2,
    3 => math.Mat3,
    4 => math.Mat4,
    else => unreachable,
} {
    const s = vector(3, input, offset).abs().add(.splat(0.2));
    if (N == 2) return math.Mat2.fromAngle(input[offset % 32]).mul(.fromScale(s.xy()));
    if (N == 3) return math.Mat3.fromQuat(rotation(input, offset)).mul(.fromScale(s));
    return math.Mat4.fromTrs(vector(3, input, offset + 4), rotation(input, offset), s);
}
fn sample(out: [*]f32, input: [*]const f32, case: u32) usize {
    @setEvalBranchQuota(1000000);
    var at: usize = 0;
    const clip = math.Clip{ .depth = @fromBackingInt(@intCast(case % 2)), .flip_y = (case & 2) != 0, .reverse_z = (case & 4) != 0 };
    const handedness: math.Handedness = @fromBackingInt(@intCast((case >> 3) % 2));
    const points = [_]math.Vec3{ vector(3, input, 0), vector(3, input, 4), vector(3, input, 8) };
    emit(out, &at, math.Vec2.init(input[20], input[21]));
    emit(out, &at, math.Vec2.splat(input[20]));
    emit(out, &at, math.Vec2.array(vector(2, input, 0)));
    emit(out, &at, math.Vec2.fromArray(input[0..2].*));
    emit(out, &at, math.Vec2.add(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.sub(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.mul(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.div(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.scale(vector(2, input, 0), input[21]));
    emit(out, &at, math.Vec2.neg(vector(2, input, 0)));
    emit(out, &at, math.Vec2.mulAdd(vector(2, input, 0), vector(2, input, 4), input[22]));
    emit(out, &at, math.Vec2.dot(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.crossZ(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.perp(vector(2, input, 0)));
    emit(out, &at, math.Vec2.lenSq(vector(2, input, 0)));
    emit(out, &at, math.Vec2.len(vector(2, input, 0)));
    emit(out, &at, math.Vec2.distSq(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.dist(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.norm(vector(2, input, 0)));
    emit(out, &at, math.Vec2.tryNorm(vector(2, input, 0)));
    emit(out, &at, math.Vec2.clampLen(vector(2, input, 0), input[21]));
    emit(out, &at, math.Vec2.min(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.max(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.clamp(vector(2, input, 0), vector(2, input, 4), vector(2, input, 8)));
    emit(out, &at, math.Vec2.abs(vector(2, input, 0)));
    emit(out, &at, math.Vec2.floor(vector(2, input, 0)));
    emit(out, &at, math.Vec2.ceil(vector(2, input, 0)));
    emit(out, &at, math.Vec2.round(vector(2, input, 0)));
    emit(out, &at, math.Vec2.maxComp(vector(2, input, 0)));
    emit(out, &at, math.Vec2.minComp(vector(2, input, 0)));
    emit(out, &at, math.Vec2.lerp(vector(2, input, 0), vector(2, input, 4), input[16]));
    emit(out, &at, math.Vec2.reflect(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.project(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.reject(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.angleBetween(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.angle(vector(2, input, 0)));
    emit(out, &at, math.Vec2.fromAngle(input[20]));
    emit(out, &at, math.Vec2.rotate(vector(2, input, 0), input[21]));
    emit(out, &at, math.Vec2.moveTowards(vector(2, input, 0), vector(2, input, 4), input[22]));
    emit(out, &at, math.Vec2.eql(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.approxEql(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Vec2.isFinite(vector(2, input, 0)));
    emit(out, &at, math.Vec2.vec3(vector(2, input, 0), input[21]));
    emit(out, &at, math.Vec2.vec4(vector(2, input, 0), input[21], input[22]));
    emit(out, &at, math.Vec3.init(input[20], input[21], input[22]));
    emit(out, &at, math.Vec3.splat(input[20]));
    emit(out, &at, math.Vec3.array(vector(3, input, 0)));
    emit(out, &at, math.Vec3.fromArray(input[0..3].*));
    emit(out, &at, math.Vec3.add(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.sub(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.mul(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.div(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.scale(vector(3, input, 0), input[21]));
    emit(out, &at, math.Vec3.neg(vector(3, input, 0)));
    emit(out, &at, math.Vec3.mulAdd(vector(3, input, 0), vector(3, input, 4), input[22]));
    emit(out, &at, math.Vec3.dot(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.cross(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.lenSq(vector(3, input, 0)));
    emit(out, &at, math.Vec3.len(vector(3, input, 0)));
    emit(out, &at, math.Vec3.distSq(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.dist(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.norm(vector(3, input, 0)));
    emit(out, &at, math.Vec3.tryNorm(vector(3, input, 0)));
    emit(out, &at, math.Vec3.clampLen(vector(3, input, 0), input[21]));
    emit(out, &at, math.Vec3.min(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.max(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.clamp(vector(3, input, 0), vector(3, input, 4), vector(3, input, 8)));
    emit(out, &at, math.Vec3.abs(vector(3, input, 0)));
    emit(out, &at, math.Vec3.floor(vector(3, input, 0)));
    emit(out, &at, math.Vec3.ceil(vector(3, input, 0)));
    emit(out, &at, math.Vec3.round(vector(3, input, 0)));
    emit(out, &at, math.Vec3.maxComp(vector(3, input, 0)));
    emit(out, &at, math.Vec3.minComp(vector(3, input, 0)));
    emit(out, &at, math.Vec3.lerp(vector(3, input, 0), vector(3, input, 4), input[16]));
    emit(out, &at, math.Vec3.reflect(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.project(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.reject(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.angleBetween(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.moveTowards(vector(3, input, 0), vector(3, input, 4), input[22]));
    emit(out, &at, math.Vec3.anyPerp(vector(3, input, 0)));
    emit(out, &at, math.Vec3.eql(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.approxEql(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Vec3.isFinite(vector(3, input, 0)));
    emit(out, &at, math.Vec3.xy(vector(3, input, 0)));
    emit(out, &at, math.Vec3.vec4(vector(3, input, 0), input[21]));
    emit(out, &at, math.Vec3.point(vector(3, input, 0)));
    emit(out, &at, math.Vec3.direction(vector(3, input, 0)));
    emit(out, &at, math.Vec4.init(input[20], input[21], input[22], input[23]));
    emit(out, &at, math.Vec4.splat(input[20]));
    emit(out, &at, math.Vec4.array(vector(4, input, 0)));
    emit(out, &at, math.Vec4.fromArray(input[0..4].*));
    emit(out, &at, math.Vec4.add(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.sub(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.mul(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.div(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.scale(vector(4, input, 0), input[21]));
    emit(out, &at, math.Vec4.neg(vector(4, input, 0)));
    emit(out, &at, math.Vec4.mulAdd(vector(4, input, 0), vector(4, input, 4), input[22]));
    emit(out, &at, math.Vec4.dot(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.lenSq(vector(4, input, 0)));
    emit(out, &at, math.Vec4.len(vector(4, input, 0)));
    emit(out, &at, math.Vec4.distSq(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.dist(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.norm(vector(4, input, 0)));
    emit(out, &at, math.Vec4.tryNorm(vector(4, input, 0)));
    emit(out, &at, math.Vec4.min(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.max(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.clamp(vector(4, input, 0), vector(4, input, 4), vector(4, input, 8)));
    emit(out, &at, math.Vec4.abs(vector(4, input, 0)));
    emit(out, &at, math.Vec4.floor(vector(4, input, 0)));
    emit(out, &at, math.Vec4.ceil(vector(4, input, 0)));
    emit(out, &at, math.Vec4.round(vector(4, input, 0)));
    emit(out, &at, math.Vec4.maxComp(vector(4, input, 0)));
    emit(out, &at, math.Vec4.minComp(vector(4, input, 0)));
    emit(out, &at, math.Vec4.lerp(vector(4, input, 0), vector(4, input, 4), input[16]));
    emit(out, &at, math.Vec4.eql(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.approxEql(vector(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Vec4.isFinite(vector(4, input, 0)));
    emit(out, &at, math.Vec4.xy(vector(4, input, 0)));
    emit(out, &at, math.Vec4.xyz(vector(4, input, 0)));
    emit(out, &at, math.Vec4.perspectiveDivide(vector(4, input, 0)));
    emit(out, &at, math.vec.vec2(input[20], input[21]));
    emit(out, &at, math.vec.vec3(input[20], input[21], input[22]));
    emit(out, &at, math.vec.vec4(input[20], input[21], input[22], input[23]));
    emit(out, &at, math.scalar.radians(input[20]));
    emit(out, &at, math.scalar.degrees(input[20]));
    emit(out, &at, math.scalar.turns(input[20]));
    emit(out, &at, math.scalar.wrapAngle(input[20]));
    emit(out, &at, math.scalar.angleDelta(input[20], input[21]));
    emit(out, &at, math.scalar.lerpAngle(input[20], input[21], input[16]));
    emit(out, &at, math.scalar.clamp(input[20], input[21], input[22]));
    emit(out, &at, math.scalar.saturate(input[20]));
    emit(out, &at, math.scalar.lerp(input[20], input[21], input[16]));
    emit(out, &at, math.scalar.unlerp(input[20], input[21], input[22]));
    emit(out, &at, math.scalar.remap(input[20], input[21], input[22], input[23], input[24]));
    emit(out, &at, math.scalar.step(input[20], input[21]));
    emit(out, &at, math.scalar.smoothstep(input[20], input[21], input[22]));
    emit(out, &at, math.scalar.smootherstep(input[20], input[21], input[22]));
    emit(out, &at, math.scalar.moveTowards(input[20], input[21], input[22]));
    emit(out, &at, math.scalar.damp(input[20], input[21], @abs(input[17]) + 0.2, @as(f32, 0.016)));
    emit(out, &at, math.scalar.approxEql(input[20], input[21], input[22]));
    emit(out, &at, math.scalar.approx(input[20], input[21]));
    emit(out, &at, math.scalar.sign(input[20]));
    emit(out, &at, math.Clip.reversed(clip));
    emit(out, &at, math.Clip.depthRange(clip));
    emit(out, &at, math.proj.perspective(.{ .fov_y = @abs(input[0]) * 0.3 + 0.2, .aspect = 1.3, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }));
    emit(out, &at, math.proj.infinitePerspective(.{ .fov_y = @abs(input[0]) * 0.3 + 0.2, .aspect = 1.3, .near = 0.1, .clip = clip, .handedness = handedness }));
    emit(out, &at, math.proj.frustum(.{ .left = -1, .right = 2, .bottom = -2, .top = 1, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }));
    emit(out, &at, math.proj.orthographic(.{ .left = -1, .right = 2, .bottom = -2, .top = 1, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }));
    emit(out, &at, math.proj.screen(@as(f32, 640), @as(f32, 640), clip));
    emit(out, &at, math.proj.lookAt(vector(3, input, 0), vector(3, input, 4), vector(3, input, 8), handedness));
    emit(out, &at, math.proj.lookTowards(vector(3, input, 0), vector(3, input, 4), vector(3, input, 8), handedness));
    emit(out, &at, math.proj.unproject(matrix(4, input, 0), vector(3, input, 4)));
    emit(out, &at, math.proj.pixelToNdc(vector(2, input, 0), @as(f32, 640), @as(f32, 640), clip));
    emit(out, &at, math.Mat2.fromCols(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Mat2.fromRows(vector(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Mat2.at(matrix(2, input, 0), @intCast(case % 2), @intCast(case % 2)));
    emit(out, &at, math.Mat2.row(matrix(2, input, 0), @intCast(case % 2)));
    emit(out, &at, math.Mat2.fromAngle(input[20]));
    emit(out, &at, math.Mat2.fromScale(vector(2, input, 0)));
    emit(out, &at, math.Mat2.mul(matrix(2, input, 0), matrix(2, input, 4)));
    emit(out, &at, math.Mat2.mulVec2(matrix(2, input, 0), vector(2, input, 4)));
    emit(out, &at, math.Mat2.scale(matrix(2, input, 0), input[21]));
    emit(out, &at, math.Mat2.transpose(matrix(2, input, 0)));
    emit(out, &at, math.Mat2.det(matrix(2, input, 0)));
    emit(out, &at, math.Mat2.inverse(matrix(2, input, 0)));
    emit(out, &at, math.Mat2.eql(matrix(2, input, 0), matrix(2, input, 4)));
    emit(out, &at, math.Mat2.approxEql(matrix(2, input, 0), matrix(2, input, 4)));
    emit(out, &at, math.Mat3.fromCols(vector(3, input, 0), vector(3, input, 4), vector(3, input, 8)));
    emit(out, &at, math.Mat3.fromRows(vector(3, input, 0), vector(3, input, 4), vector(3, input, 8)));
    emit(out, &at, math.Mat3.at(matrix(3, input, 0), @intCast(case % 3), @intCast(case % 3)));
    emit(out, &at, math.Mat3.row(matrix(3, input, 0), @intCast(case % 3)));
    emit(out, &at, math.Mat3.fromScale(vector(3, input, 0)));
    emit(out, &at, math.Mat3.fromQuat(rotation(input, 0)));
    emit(out, &at, math.Mat3.fromAxisAngle(vector(3, input, 0), input[21]));
    emit(out, &at, math.Mat3.mul(matrix(3, input, 0), matrix(3, input, 4)));
    emit(out, &at, math.Mat3.mulVec3(matrix(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Mat3.scale(matrix(3, input, 0), input[21]));
    emit(out, &at, math.Mat3.transpose(matrix(3, input, 0)));
    emit(out, &at, math.Mat3.det(matrix(3, input, 0)));
    emit(out, &at, math.Mat3.inverse(matrix(3, input, 0)));
    emit(out, &at, math.Mat3.normalMatrix(matrix(3, input, 0)));
    emit(out, &at, math.Mat3.mat4(matrix(3, input, 0)));
    emit(out, &at, math.Mat3.eql(matrix(3, input, 0), matrix(3, input, 4)));
    emit(out, &at, math.Mat3.approxEql(matrix(3, input, 0), matrix(3, input, 4)));
    emit(out, &at, math.Mat4.fromCols(vector(4, input, 0), vector(4, input, 4), vector(4, input, 8), vector(4, input, 12)));
    emit(out, &at, math.Mat4.fromRows(vector(4, input, 0), vector(4, input, 4), vector(4, input, 8), vector(4, input, 12)));
    emit(out, &at, math.Mat4.at(matrix(4, input, 0), @intCast(case % 4), @intCast(case % 4)));
    emit(out, &at, math.Mat4.row(matrix(4, input, 0), @intCast(case % 4)));
    emit(out, &at, math.Mat4.fromTranslation(vector(3, input, 0)));
    emit(out, &at, math.Mat4.fromScale(vector(3, input, 0)));
    emit(out, &at, math.Mat4.fromQuat(rotation(input, 0)));
    emit(out, &at, math.Mat4.fromAxisAngle(vector(3, input, 0), input[21]));
    emit(out, &at, math.Mat4.fromTrs(vector(3, input, 0), rotation(input, 4), vector(3, input, 8)));
    emit(out, &at, math.Mat4.mul(matrix(4, input, 0), matrix(4, input, 4)));
    emit(out, &at, math.Mat4.mulVec4(matrix(4, input, 0), vector(4, input, 4)));
    emit(out, &at, math.Mat4.mulPoint(matrix(4, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Mat4.mulDir(matrix(4, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Mat4.project(matrix(4, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Mat4.scaleBy(matrix(4, input, 0), input[21]));
    emit(out, &at, math.Mat4.add(matrix(4, input, 0), matrix(4, input, 4)));
    emit(out, &at, math.Mat4.transpose(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.mat3(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.translation(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.scaleOf(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.normalMatrix(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.det(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.inverse(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.inverseAffine(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.inverseRigid(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.array(matrix(4, input, 0)));
    emit(out, &at, math.Mat4.fromArray(input[0..16].*));
    emit(out, &at, math.Mat4.eql(matrix(4, input, 0), matrix(4, input, 4)));
    emit(out, &at, math.Mat4.approxEql(matrix(4, input, 0), matrix(4, input, 4)));
    emit(out, &at, math.Mat4.isFinite(matrix(4, input, 0)));
    emit(out, &at, math.ease.linear(input[16]));
    emit(out, &at, math.ease.quadIn(input[16]));
    emit(out, &at, math.ease.quadOut(input[16]));
    emit(out, &at, math.ease.quadInOut(input[16]));
    emit(out, &at, math.ease.cubicIn(input[16]));
    emit(out, &at, math.ease.cubicOut(input[16]));
    emit(out, &at, math.ease.cubicInOut(input[16]));
    emit(out, &at, math.ease.quartIn(input[16]));
    emit(out, &at, math.ease.quartOut(input[16]));
    emit(out, &at, math.ease.quartInOut(input[16]));
    emit(out, &at, math.ease.quintIn(input[16]));
    emit(out, &at, math.ease.quintOut(input[16]));
    emit(out, &at, math.ease.quintInOut(input[16]));
    emit(out, &at, math.ease.sineIn(input[16]));
    emit(out, &at, math.ease.sineOut(input[16]));
    emit(out, &at, math.ease.sineInOut(input[16]));
    emit(out, &at, math.ease.expoIn(input[16]));
    emit(out, &at, math.ease.expoOut(input[16]));
    emit(out, &at, math.ease.expoInOut(input[16]));
    emit(out, &at, math.ease.circIn(input[16]));
    emit(out, &at, math.ease.circOut(input[16]));
    emit(out, &at, math.ease.circInOut(input[16]));
    emit(out, &at, math.ease.backIn(input[16]));
    emit(out, &at, math.ease.backOut(input[16]));
    emit(out, &at, math.ease.backInOut(input[16]));
    emit(out, &at, math.ease.elasticIn(input[16]));
    emit(out, &at, math.ease.elasticOut(input[16]));
    emit(out, &at, math.ease.elasticInOut(input[16]));
    emit(out, &at, math.ease.bounceOut(input[16]));
    emit(out, &at, math.ease.bounceIn(input[16]));
    emit(out, &at, math.ease.bounceInOut(input[16]));
    emit(out, &at, math.ease.Kind.apply(@fromBackingInt(@intCast(case % 31)), input[16]));
    emit(out, &at, math.ease.Kind.overshoots(@fromBackingInt(@intCast(case % 31))));
    emit(out, &at, math.ease.Kind.isMonotonic(@fromBackingInt(@intCast(case % 31))));
    emit(out, &at, math.Aabb.init(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Aabb.fromCenterExtents(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Aabb.fromPoints(&points));
    emit(out, &at, math.Aabb.center(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one))));
    emit(out, &at, math.Aabb.extents(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one))));
    emit(out, &at, math.Aabb.size(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one))));
    emit(out, &at, math.Aabb.isEmpty(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one))));
    emit(out, &at, math.Aabb.volume(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one))));
    emit(out, &at, math.Aabb.surfaceArea(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one))));
    emit(out, &at, math.Aabb.corners(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one))));
    emit(out, &at, math.Aabb.contains(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), vector(3, input, 4)));
    emit(out, &at, math.Aabb.containsAabb(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Aabb.intersects(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Aabb.expand(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), vector(3, input, 4)));
    emit(out, &at, math.Aabb.grow(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), input[21]));
    emit(out, &at, math.Aabb.unionWith(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Aabb.intersection(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Aabb.closestPoint(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), vector(3, input, 4)));
    emit(out, &at, math.Aabb.distance(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), vector(3, input, 4)));
    emit(out, &at, math.Aabb.distanceSq(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), vector(3, input, 4)));
    emit(out, &at, math.Aabb.transformed(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), matrix(4, input, 4)));
    emit(out, &at, math.Aabb.eql(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Aabb.approxEql(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one)), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Sphere.init(vector(3, input, 0), input[21]));
    emit(out, &at, math.Sphere.fromPoints(&points));
    emit(out, &at, math.Sphere.fromAabb(math.Aabb.init(vector(3, input, 0).abs().neg().sub(.one), vector(3, input, 4).abs().add(.one))));
    emit(out, &at, math.Sphere.aabb(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1)));
    emit(out, &at, math.Sphere.isEmpty(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1)));
    emit(out, &at, math.Sphere.contains(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), vector(3, input, 4)));
    emit(out, &at, math.Sphere.containsSphere(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), math.Sphere.init(vector(3, input, 4), @abs(input[4]) + 1)));
    emit(out, &at, math.Sphere.intersects(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), math.Sphere.init(vector(3, input, 4), @abs(input[4]) + 1)));
    emit(out, &at, math.Sphere.intersectsAabb(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Sphere.closestPoint(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), vector(3, input, 4)));
    emit(out, &at, math.Sphere.distance(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), vector(3, input, 4)));
    emit(out, &at, math.Sphere.transformed(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), matrix(4, input, 4)));
    emit(out, &at, math.Sphere.eql(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), math.Sphere.init(vector(3, input, 4), @abs(input[4]) + 1)));
    emit(out, &at, math.Sphere.approxEql(math.Sphere.init(vector(3, input, 0), @abs(input[0]) + 1), math.Sphere.init(vector(3, input, 4), @abs(input[4]) + 1)));
    emit(out, &at, math.Plane.init(vector(3, input, 0), input[21]));
    emit(out, &at, math.Plane.fromPointNormal(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Plane.fromPoints(vector(3, input, 0), vector(3, input, 4), vector(3, input, 8)));
    emit(out, &at, math.Plane.normalized(math.Plane.fromPointNormal(vector(3, input, 0), vector(3, input, 4))));
    emit(out, &at, math.Plane.distance(math.Plane.fromPointNormal(vector(3, input, 0), vector(3, input, 4)), vector(3, input, 4)));
    emit(out, &at, math.Plane.classify(math.Plane.fromPointNormal(vector(3, input, 0), vector(3, input, 4)), vector(3, input, 4), input[22]));
    emit(out, &at, math.Plane.project(math.Plane.fromPointNormal(vector(3, input, 0), vector(3, input, 4)), vector(3, input, 4)));
    emit(out, &at, math.Plane.reflectPoint(math.Plane.fromPointNormal(vector(3, input, 0), vector(3, input, 4)), vector(3, input, 4)));
    emit(out, &at, math.Plane.flipped(math.Plane.fromPointNormal(vector(3, input, 0), vector(3, input, 4))));
    emit(out, &at, math.Plane.approxEql(math.Plane.fromPointNormal(vector(3, input, 0), vector(3, input, 4)), math.Plane.fromPointNormal(vector(3, input, 4), vector(3, input, 8))));
    emit(out, &at, math.Ray.init(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Ray.between(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Ray.at(math.Ray.init(vector(3, input, 0), vector(3, input, 4)), input[16]));
    emit(out, &at, math.Ray.closestPoint(math.Ray.init(vector(3, input, 0), vector(3, input, 4)), vector(3, input, 4)));
    emit(out, &at, math.Ray.distance(math.Ray.init(vector(3, input, 0), vector(3, input, 4)), vector(3, input, 4)));
    emit(out, &at, math.Ray.intersectPlane(math.Ray.init(vector(3, input, 0), vector(3, input, 4)), math.Plane.fromPointNormal(vector(3, input, 4), vector(3, input, 8))));
    emit(out, &at, math.Ray.intersectSphere(math.Ray.init(vector(3, input, 0), vector(3, input, 4)), math.Sphere.init(vector(3, input, 4), @abs(input[4]) + 1)));
    emit(out, &at, math.Ray.intersectAabb(math.Ray.init(vector(3, input, 0), vector(3, input, 4)), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Ray.intersectTriangle(math.Ray.init(vector(3, input, 0), vector(3, input, 4)), vector(3, input, 4), vector(3, input, 8), vector(3, input, 12)));
    emit(out, &at, math.Ray.throughPixel(matrix(4, input, 0), vector(2, input, 4), @as(f32, 640), @as(f32, 640), clip));
    emit(out, &at, math.Ray.approxEql(math.Ray.init(vector(3, input, 0), vector(3, input, 4)), math.Ray.init(vector(3, input, 4), vector(3, input, 8))));
    emit(out, &at, math.Frustum.fromViewProjection(matrix(4, input, 0), clip));
    emit(out, &at, math.Frustum.plane(math.Frustum.fromViewProjection(math.perspective(.{ .fov_y = 1, .aspect = 1.3, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }), clip), @fromBackingInt(@intCast(case % 6))));
    emit(out, &at, math.Frustum.containsPoint(math.Frustum.fromViewProjection(math.perspective(.{ .fov_y = 1, .aspect = 1.3, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }), clip), vector(3, input, 4)));
    emit(out, &at, math.Frustum.testSphere(math.Frustum.fromViewProjection(math.perspective(.{ .fov_y = 1, .aspect = 1.3, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }), clip), math.Sphere.init(vector(3, input, 4), @abs(input[4]) + 1)));
    emit(out, &at, math.Frustum.testAabb(math.Frustum.fromViewProjection(math.perspective(.{ .fov_y = 1, .aspect = 1.3, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }), clip), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Frustum.intersectsAabb(math.Frustum.fromViewProjection(math.perspective(.{ .fov_y = 1, .aspect = 1.3, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }), clip), math.Aabb.init(vector(3, input, 4).abs().neg().sub(.one), vector(3, input, 8).abs().add(.one))));
    emit(out, &at, math.Frustum.intersectsSphere(math.Frustum.fromViewProjection(math.perspective(.{ .fov_y = 1, .aspect = 1.3, .near = 0.1, .far = 100, .clip = clip, .handedness = handedness }), clip), math.Sphere.init(vector(3, input, 4), @abs(input[4]) + 1)));
    emit(out, &at, math.Transform.init(vector(3, input, 0), rotation(input, 4), vector(3, input, 8)));
    emit(out, &at, math.Transform.fromTranslation(vector(3, input, 0)));
    emit(out, &at, math.Transform.fromRotation(rotation(input, 0)));
    emit(out, &at, math.Transform.fromScale(vector(3, input, 0)));
    emit(out, &at, math.Transform.fromUniformScale(input[20]));
    emit(out, &at, math.Transform.fromMat4(matrix(4, input, 0)));
    emit(out, &at, math.Transform.toMat4(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.toMat3(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.apply(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), vector(3, input, 4)));
    emit(out, &at, math.Transform.applyDir(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), vector(3, input, 4)));
    emit(out, &at, math.Transform.applyInverse(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), vector(3, input, 4)));
    emit(out, &at, math.Transform.mul(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), math.Transform.init(vector(3, input, 4), rotation(input, 4), vector(3, input, 8).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.inverse(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.relativeTo(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), math.Transform.init(vector(3, input, 4), rotation(input, 4), vector(3, input, 8).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.translated(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), vector(3, input, 4)));
    emit(out, &at, math.Transform.movedLocally(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), vector(3, input, 4)));
    emit(out, &at, math.Transform.rotated(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), rotation(input, 4)));
    emit(out, &at, math.Transform.scaledBy(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), vector(3, input, 4)));
    emit(out, &at, math.Transform.right(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.up(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.forward(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.back(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.facing(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), vector(3, input, 4), vector(3, input, 8)));
    emit(out, &at, math.Transform.lerp(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), math.Transform.init(vector(3, input, 4), rotation(input, 4), vector(3, input, 8).abs().add(.splat(0.2))), input[16]));
    emit(out, &at, math.Transform.lerpFast(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), math.Transform.init(vector(3, input, 4), rotation(input, 4), vector(3, input, 8).abs().add(.splat(0.2))), input[16]));
    emit(out, &at, math.Transform.eql(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), math.Transform.init(vector(3, input, 4), rotation(input, 4), vector(3, input, 8).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.approxEql(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2))), math.Transform.init(vector(3, input, 4), rotation(input, 4), vector(3, input, 8).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.isFinite(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Transform.hasUniformScale(math.Transform.init(vector(3, input, 0), rotation(input, 0), vector(3, input, 4).abs().add(.splat(0.2)))));
    emit(out, &at, math.Quat.init(input[20], input[21], input[22], input[23]));
    emit(out, &at, math.Quat.fromAxisAngle(vector(3, input, 0), input[21]));
    emit(out, &at, math.Quat.fromEuler(input[20], input[21], input[22]));
    emit(out, &at, math.Quat.toEuler(rotation(input, 0)));
    emit(out, &at, math.Quat.fromTo(vector(3, input, 0), vector(3, input, 4)));
    emit(out, &at, math.Quat.fromMat3(matrix(3, input, 0)));
    emit(out, &at, math.Quat.fromMat4(matrix(4, input, 0)));
    emit(out, &at, math.Quat.mul(rotation(input, 0), rotation(input, 4)));
    emit(out, &at, math.Quat.rotate(rotation(input, 0), vector(3, input, 4)));
    emit(out, &at, math.Quat.unrotate(rotation(input, 0), vector(3, input, 4)));
    emit(out, &at, math.Quat.conj(rotation(input, 0)));
    emit(out, &at, math.Quat.inverse(rotation(input, 0)));
    emit(out, &at, math.Quat.delta(rotation(input, 0), rotation(input, 4)));
    emit(out, &at, math.Quat.dot(rotation(input, 0), rotation(input, 4)));
    emit(out, &at, math.Quat.lenSq(rotation(input, 0)));
    emit(out, &at, math.Quat.len(rotation(input, 0)));
    emit(out, &at, math.Quat.norm(rotation(input, 0)));
    emit(out, &at, math.Quat.scale(rotation(input, 0), input[21]));
    emit(out, &at, math.Quat.add(rotation(input, 0), rotation(input, 4)));
    emit(out, &at, math.Quat.neg(rotation(input, 0)));
    emit(out, &at, math.Quat.slerp(rotation(input, 0), rotation(input, 4), input[16]));
    emit(out, &at, math.Quat.nlerp(rotation(input, 0), rotation(input, 4), input[16]));
    emit(out, &at, math.Quat.angle(rotation(input, 0)));
    emit(out, &at, math.Quat.axis(rotation(input, 0)));
    emit(out, &at, math.Quat.angleBetween(rotation(input, 0), rotation(input, 4)));
    emit(out, &at, math.Quat.toMat3(rotation(input, 0)));
    emit(out, &at, math.Quat.toMat4(rotation(input, 0)));
    emit(out, &at, math.Quat.eql(rotation(input, 0), rotation(input, 4)));
    emit(out, &at, math.Quat.approxEql(rotation(input, 0), rotation(input, 4)));
    emit(out, &at, math.Quat.sameRotation(rotation(input, 0), rotation(input, 4)));
    emit(out, &at, math.Quat.isFinite(rotation(input, 0)));
    emit(out, &at, math.Quat.vec4(rotation(input, 0)));
    emit(out, &at, math.Quat.fromVec4(vector(4, input, 0)));
    emit(out, &at, math.Quat.array(rotation(input, 0)));
    emit(out, &at, math.Quat.fromArray(input[0..4].*));
    return at;
}

test "original Zig reference for every C math operation" {
    const data = @embedFile("fixtures/legacy_math.bin");
    try std.testing.expectEqualStrings("FXMT", data[0..4]);
    const cases = std.mem.readInt(u32, data[4..8], .little);
    const input_count = std.mem.readInt(u32, data[8..12], .little);
    const output_count = std.mem.readInt(u32, data[12..16], .little);
    try std.testing.expectEqual(@as(u32, 32), input_count);
    try std.testing.expectEqual(@as(u32, 1506), output_count);
    for (0..cases) |case| {
        const bytes = data[16 + case * (32 + 1506) * 4 ..][0 .. (32 + 1506) * 4];
        var input: [32]f32 = undefined;
        for (&input, 0..) |*v, i| v.* = @bitCast(std.mem.readInt(u32, bytes[i * 4 ..][0..4], .little));
        var output: [1506]f32 = undefined;
        try std.testing.expectEqual(@as(usize, 1506), sample(&output, &input, @intCast(case)));
        for (output, 0..) |actual, i| {
            const expected: f32 = @bitCast(std.mem.readInt(u32, bytes[(32 + i) * 4 ..][0..4], .little));
            const matches = if (std.math.isNan(expected)) std.math.isNan(actual) else if (std.math.isInf(expected)) expected == actual else std.math.isFinite(actual) and @abs(expected - actual) <= 3e-5 * @max(1, @abs(expected));
            if (!matches) {
                std.debug.print("case {d}, output {d}: expected {d}, actual {d}\n", .{ case, i, expected, actual });
                return error.ReferenceMismatch;
            }
        }
    }
}
test "C source also supplies constant evaluation" {
    const v = comptime math.Vec3.init(1, 2, 3).add(.init(4, 5, 6));
    try std.testing.expect(v.eql(.init(5, 7, 9)));
    const turn = comptime math.Quat.fromEuler(0.3, -0.4, 0.7);
    try std.testing.expect(turn.sameRotation(math.Quat.fromEuler(0.3, -0.4, 0.7)));
    const m = comptime math.Mat4.fromTrs(.init(3, 4, 5), turn, .splat(2));
    try std.testing.expect(m.approxEql(math.Mat4.fromTrs(.init(3, 4, 5), turn, .splat(2))));
    try std.testing.expectEqual(@as(f32, 90), comptime math.degrees(math.radians(90)));
}

test "C compiler evaluation supports math primitives and point slices" {
    const fused = comptime math.Vec3.unit_x.mulAdd(.unit_y, 2);
    try std.testing.expect(fused.eql(.init(1, 2, 0)));
    const angle = comptime math.Vec2.unit_y.angle();
    try std.testing.expectApproxEqAbs(math.scalar.pi / 2, angle, 1e-6);
    const box = comptime math.Aabb.fromPoints(&.{ math.Vec3.zero, math.Vec3.one });
    try std.testing.expect(box.eql(.init(.zero, .one)));
}

test "all reference operations also evaluate at compile time" {
    const input = @as([32]f32, @splat(0.25));
    const compiled = comptime blk: {
        @setEvalBranchQuota(2000000);
        var out: [1506]f32 = undefined;
        if (sample(&out, &input, 5) != out.len) @compileError("unexpected result count");
        break :blk out;
    };
    var runtime: [1506]f32 = undefined;
    _ = sample(&runtime, &input, 5);
    for (compiled, runtime, 0..) |expected, actual, i| {
        if (std.math.isNan(expected)) {
            try std.testing.expect(std.math.isNan(actual));
        } else if (std.math.isInf(expected)) {
            try std.testing.expectEqual(expected, actual);
        } else {
            if (@abs(expected - actual) > 3e-5 * @max(1, @abs(expected))) std.debug.print("comptime mismatch at {d}: {d} != {d}\n", .{ i, expected, actual });
            try std.testing.expectApproxEqAbs(expected, actual, 3e-5 * @max(1, @abs(expected)));
        }
    }
}
