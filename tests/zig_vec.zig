// SPDX-License-Identifier: BSL-1.0
const std = @import("std");
const testing = std.testing;
const math = @import("fluxion_math");
const scalar = math.scalar;
const vec = math.vec;
const mat = math.mat;
const proj = math.proj;
const ease = math.ease;
const Vec2 = math.Vec2;
const Vec3 = math.Vec3;
const Vec4 = math.Vec4;
const Mat2 = math.Mat2;
const Mat3 = math.Mat3;
const Mat4 = math.Mat4;
const Quat = math.Quat;
const Transform = math.Transform;
const Aabb = math.Aabb;
const Sphere = math.Sphere;
const Plane = math.Plane;
const Ray = math.Ray;
const Frustum = math.Frustum;
const Clip = math.Clip;
const Handedness = math.Handedness;
const Containment = math.Containment;
const vec2 = math.vec.vec2;
const vec3 = math.vec.vec3;
const vec4 = math.vec.vec4;

test "the layout is the one a GPU expects" {
    // An array of these goes into a buffer with a memcpy. If any of this
    // changes, that stops being true silently.
    try testing.expectEqual(@as(usize, 8), @sizeOf(Vec2));
    try testing.expectEqual(@as(usize, 12), @sizeOf(Vec3));
    try testing.expectEqual(@as(usize, 16), @sizeOf(Vec4));

    try testing.expectEqual(@as(usize, 0), @offsetOf(Vec3, "x"));
    try testing.expectEqual(@as(usize, 4), @offsetOf(Vec3, "y"));
    try testing.expectEqual(@as(usize, 8), @offsetOf(Vec3, "z"));
    try testing.expectEqual(@as(usize, 12), @offsetOf(Vec4, "w"));

    // And the bytes read back as the floats that went in.
    const points = [_]Vec3{ .init(1, 2, 3), .init(4, 5, 6) };
    const bytes = std.mem.asBytes(&points);
    try testing.expectEqual(@as(usize, 24), bytes.len);
    const back: []const f32 = std.mem.bytesAsSlice(f32, bytes);
    try testing.expectEqualSlices(f32, &.{ 1, 2, 3, 4, 5, 6 }, back);
}

test "defaults are zero" {
    try testing.expect(Vec2.eql(.{}, .zero));
    try testing.expect(Vec3.eql(.{}, .zero));
    try testing.expect(Vec4.eql(.{}, .zero));
    // A partly written literal keeps the rest at zero.
    try testing.expect(Vec3.eql(.{ .y = 5 }, .init(0, 5, 0)));
}

test "arithmetic, on all three widths" {
    const a2: Vec2 = .init(1, 2);
    const b2: Vec2 = .init(10, 20);
    try testing.expect(a2.add(b2).approxEql(.init(11, 22)));
    try testing.expect(b2.sub(a2).approxEql(.init(9, 18)));
    try testing.expect(a2.mul(b2).approxEql(.init(10, 40)));
    try testing.expect(b2.div(a2).approxEql(.init(10, 10)));
    try testing.expect(a2.scale(3).approxEql(.init(3, 6)));
    try testing.expect(a2.neg().approxEql(.init(-1, -2)));

    const a3: Vec3 = .init(1, 2, 3);
    const b3: Vec3 = .init(10, 20, 30);
    try testing.expect(a3.add(b3).approxEql(.init(11, 22, 33)));
    try testing.expect(b3.sub(a3).approxEql(.init(9, 18, 27)));
    try testing.expect(a3.mul(b3).approxEql(.init(10, 40, 90)));
    try testing.expect(a3.scale(2).approxEql(.init(2, 4, 6)));
    try testing.expect(a3.neg().approxEql(.init(-1, -2, -3)));

    const a4: Vec4 = .init(1, 2, 3, 4);
    const b4: Vec4 = .init(10, 20, 30, 40);
    try testing.expect(a4.add(b4).approxEql(.init(11, 22, 33, 44)));
    try testing.expect(a4.mul(b4).approxEql(.init(10, 40, 90, 160)));
    try testing.expect(a4.scale(0.5).approxEql(.init(0.5, 1, 1.5, 2)));
    try testing.expect(a4.neg().approxEql(.init(-1, -2, -3, -4)));
}

test "mulAdd is a + b * s" {
    const a: Vec3 = .init(1, 1, 1);
    const b: Vec3 = .init(2, 4, 8);
    try testing.expect(a.mulAdd(b, 0.5).approxEql(.init(2, 3, 5)));
    try testing.expect(a.mulAdd(b, 0).approxEql(a));

    const a4: Vec4 = .init(1, 1, 1, 1);
    try testing.expect(a4.mulAdd(.init(2, 4, 6, 8), 0.25).approxEql(.init(1.5, 2, 2.5, 3)));
}

test "dot and length agree with each other" {
    const v: Vec3 = .init(3, 4, 12);
    try testing.expectApproxEqAbs(13, v.len(), 1e-5);
    try testing.expectApproxEqAbs(169, v.lenSq(), 1e-4);
    try testing.expectApproxEqAbs(v.lenSq(), v.dot(v), 1e-4);

    try testing.expectApproxEqAbs(5, Vec2.init(3, 4).len(), 1e-5);
    try testing.expectApproxEqAbs(2, Vec4.init(1, 1, 1, 1).len(), 1e-5);

    // Perpendicular vectors have a dot of zero, opposite ones of -|a||b|.
    try testing.expectApproxEqAbs(0, Vec3.unit_x.dot(Vec3.unit_y), 1e-6);
    try testing.expectApproxEqAbs(-1, Vec3.unit_x.dot(Vec3.unit_x.neg()), 1e-6);

    // Distance is the length of the difference, both ways round.
    const a: Vec3 = .init(1, 2, 3);
    const b: Vec3 = .init(4, 6, 15);
    try testing.expectApproxEqAbs(13, a.dist(b), 1e-4);
    try testing.expectApproxEqAbs(a.dist(b), b.dist(a), 1e-5);
}

test "cross follows the right-hand rule" {
    try testing.expect(Vec3.unit_x.cross(.unit_y).approxEql(.unit_z));
    try testing.expect(Vec3.unit_y.cross(.unit_z).approxEql(.unit_x));
    try testing.expect(Vec3.unit_z.cross(.unit_x).approxEql(.unit_y));

    // Anticommutative, and zero with itself.
    const a: Vec3 = .init(1, 2, 3);
    const b: Vec3 = .init(-4, 5, 6);
    try testing.expect(a.cross(b).approxEql(b.cross(a).neg()));
    try testing.expect(a.cross(a).approxEql(.zero));

    // And perpendicular to both.
    try testing.expectApproxEqAbs(0, a.cross(b).dot(a), 1e-4);
    try testing.expectApproxEqAbs(0, a.cross(b).dot(b), 1e-4);
}

test "crossZ and perp, in two dimensions" {
    try testing.expectApproxEqAbs(1, Vec2.unit_x.crossZ(.unit_y), 1e-6);
    try testing.expectApproxEqAbs(-1, Vec2.unit_y.crossZ(.unit_x), 1e-6);
    try testing.expect(Vec2.unit_x.perp().approxEql(.unit_y));
    try testing.expectApproxEqAbs(0, Vec2.init(3, 4).dot(Vec2.init(3, 4).perp()), 1e-5);
}

test "norm gives length one, and zero has no direction" {
    const v: Vec3 = .init(3, 0, 4);
    try testing.expectApproxEqAbs(1, v.norm().len(), 1e-6);
    try testing.expect(v.norm().approxEql(.init(0.6, 0, 0.8)));

    // The zero vector answers zero rather than NaN, and `tryNorm` says why.
    try testing.expect(Vec3.zero.norm().approxEql(.zero));
    try testing.expect(Vec3.zero.tryNorm() == null);
    try testing.expect(Vec2.zero.tryNorm() == null);
    try testing.expect(Vec4.zero.tryNorm() == null);
    try testing.expect(v.tryNorm() != null);
    try testing.expect(Vec3.zero.norm().isFinite());
}

test "clampLen caps a velocity without changing its direction" {
    const v: Vec3 = .init(3, 4, 0); // length 5
    const capped = v.clampLen(2.5);
    try testing.expectApproxEqAbs(2.5, capped.len(), 1e-5);
    try testing.expectApproxEqAbs(0, capped.norm().angleBetween(v.norm()), 1e-4);
    // Under the cap, it is left exactly alone.
    try testing.expect(v.clampLen(100).eql(v));
    try testing.expect(Vec3.zero.clampLen(1).eql(.zero));
}

test "component-wise min, max, clamp and rounding" {
    const a: Vec3 = .init(1, 5, -3);
    const b: Vec3 = .init(4, 2, 0);
    try testing.expect(a.min(b).approxEql(.init(1, 2, -3)));
    try testing.expect(a.max(b).approxEql(.init(4, 5, 0)));
    try testing.expect(a.clamp(.splat(0), .splat(4)).approxEql(.init(1, 4, 0)));
    try testing.expect(a.abs().approxEql(.init(1, 5, 3)));

    const f: Vec3 = .init(1.7, -1.2, 2.5);
    try testing.expect(f.floor().approxEql(.init(1, -2, 2)));
    try testing.expect(f.ceil().approxEql(.init(2, -1, 3)));
    try testing.expect(f.round().approxEql(.init(2, -1, 3)));

    try testing.expectApproxEqAbs(5, a.maxComp(), 1e-6);
    try testing.expectApproxEqAbs(-3, a.minComp(), 1e-6);
    try testing.expectApproxEqAbs(4, Vec4.init(1, 4, 2, 3).maxComp(), 1e-6);
    try testing.expectApproxEqAbs(1, Vec4.init(1, 4, 2, 3).minComp(), 1e-6);
    try testing.expectApproxEqAbs(2, Vec2.init(2, 7).minComp(), 1e-6);
}

test "lerp hits both ends exactly, on every width" {
    const a: Vec3 = .init(1, 2, 3);
    const b: Vec3 = .init(9, 8, 7);
    try testing.expect(Vec3.lerp(a, b, 0).eql(a));
    try testing.expect(Vec3.lerp(a, b, 1).eql(b));
    try testing.expect(Vec3.lerp(a, b, 0.5).approxEql(.init(5, 5, 5)));

    try testing.expect(Vec2.lerp(.init(0, 0), .init(2, 4), 0.25).approxEql(.init(0.5, 1)));
    try testing.expect(Vec4.lerp(.zero, .one, 1).eql(.one));
}

test "reflect bounces off a plane" {
    // Straight down onto a floor comes straight back up.
    const down: Vec3 = .init(0, -1, 0);
    try testing.expect(down.reflect(.unit_y).approxEql(.init(0, 1, 0)));

    // At an angle, the tangential part is kept and the normal part flips.
    const v: Vec3 = .init(1, -1, 0);
    const r = v.reflect(.unit_y);
    try testing.expect(r.approxEql(.init(1, 1, 0)));
    // Reflection preserves length.
    try testing.expectApproxEqAbs(v.len(), r.len(), 1e-5);
    // And reflecting twice returns to where it started.
    try testing.expect(r.reflect(.unit_y).approxEql(v));
}

test "project and reject split a vector in two" {
    const v: Vec3 = .init(3, 4, 5);
    const onto: Vec3 = .init(0, 2, 0);

    const along = v.project(onto);
    const across = v.reject(onto);

    try testing.expect(along.approxEql(.init(0, 4, 0)));
    // The two halves add back up to the whole.
    try testing.expect(along.add(across).approxEql(v));
    // And they are at right angles.
    try testing.expectApproxEqAbs(0, along.dot(across), 1e-4);

    // Projecting onto nothing gives nothing, rather than NaN.
    try testing.expect(v.project(.zero).approxEql(.zero));
    try testing.expect(Vec2.init(1, 1).project(.zero).approxEql(.zero));
}

test "angleBetween is always in [0, pi]" {
    try testing.expectApproxEqAbs(0, Vec3.unit_x.angleBetween(.unit_x), 1e-4);
    try testing.expectApproxEqAbs(scalar.pi / 2.0, Vec3.unit_x.angleBetween(.unit_y), 1e-5);
    try testing.expectApproxEqAbs(scalar.pi, Vec3.unit_x.angleBetween(Vec3.unit_x.neg()), 1e-3);

    // Length does not matter, only direction.
    try testing.expectApproxEqAbs(
        scalar.pi / 2.0,
        Vec3.init(50, 0, 0).angleBetween(.init(0, 0.001, 0)),
        1e-4,
    );
    // And a zero vector has no angle to report rather than a NaN.
    try testing.expectEqual(@as(f32, 0), Vec3.zero.angleBetween(.unit_x));
    try testing.expectEqual(@as(f32, 0), Vec2.zero.angleBetween(.unit_x));
}

test "angle and fromAngle invert each other" {
    var a: f32 = -3.0;
    while (a <= 3.0) : (a += 0.25) {
        try testing.expectApproxEqAbs(a, Vec2.fromAngle(a).angle(), 1e-4);
        try testing.expectApproxEqAbs(1, Vec2.fromAngle(a).len(), 1e-6);
    }
    try testing.expect(Vec2.fromAngle(0).approxEql(.unit_x));
    try testing.expect(Vec2.fromAngle(scalar.pi / 2.0).approxEql(.unit_y));
}

test "rotate turns anticlockwise and keeps length" {
    const v: Vec2 = .init(2, 0);
    try testing.expect(v.rotate(scalar.pi / 2.0).approxEql(.init(0, 2)));
    try testing.expect(v.rotate(scalar.pi).approxEql(.init(-2, 0)));

    // Four quarter turns is where it started.
    var r = v;
    for (0..4) |_| r = r.rotate(scalar.pi / 2.0);
    try testing.expect(r.approxEql(v));

    // And rotation never changes length.
    try testing.expectApproxEqAbs(2, v.rotate(0.7).len(), 1e-5);
}

test "moveTowards arrives and stops" {
    var p: Vec3 = .zero;
    const target: Vec3 = .init(0, 0, 10);
    for (0..100) |_| p = p.moveTowards(target, 0.5);
    try testing.expect(p.eql(target));

    // It never overshoots.
    try testing.expect(Vec3.zero.moveTowards(target, 1000).eql(target));
    try testing.expect(Vec2.zero.moveTowards(.init(3, 4), 2.5).approxEql(.init(1.5, 2)));
}

test "anyPerp is perpendicular, whichever way the input points" {
    const cases = [_]Vec3{
        .unit_x,           .unit_y,            .unit_z,
        Vec3.unit_x.neg(), Vec3.unit_y.neg(),  Vec3.unit_z.neg(),
        .init(1, 1, 1),    .init(0.001, 0, 0), .init(-3, 7, 0.5),
    };
    for (cases) |v| {
        const p = v.norm().anyPerp();
        try testing.expectApproxEqAbs(1, p.len(), 1e-4);
        try testing.expectApproxEqAbs(0, p.dot(v.norm()), 1e-4);
    }
}

test "widening and narrowing keep the components" {
    const v3: Vec3 = .init(1, 2, 3);
    try testing.expect(v3.xy().approxEql(.init(1, 2)));
    try testing.expect(v3.vec4(9).approxEql(.init(1, 2, 3, 9)));
    try testing.expect(v3.point().approxEql(.init(1, 2, 3, 1)));
    try testing.expect(v3.direction().approxEql(.init(1, 2, 3, 0)));
    try testing.expect(v3.point().xyz().approxEql(v3));

    const v2: Vec2 = .init(4, 5);
    try testing.expect(v2.vec3(6).approxEql(.init(4, 5, 6)));
    try testing.expect(v2.vec4(6, 7).approxEql(.init(4, 5, 6, 7)));
    try testing.expect(Vec4.init(1, 2, 3, 4).xy().approxEql(.init(1, 2)));
}

test "the perspective divide, and the direction that has none" {
    const clip: Vec4 = .init(2, 4, 6, 2);
    try testing.expect(clip.perspectiveDivide().?.approxEql(.init(1, 2, 3)));

    // w of zero is a point at infinity: a direction, with no position.
    try testing.expect(Vec4.init(1, 2, 3, 0).perspectiveDivide() == null);
}

test "arrays round-trip" {
    try testing.expect(Vec2.fromArray(.{ 1, 2 }).approxEql(.init(1, 2)));
    try testing.expect(Vec3.fromArray(.{ 1, 2, 3 }).approxEql(.init(1, 2, 3)));
    try testing.expect(Vec4.fromArray(.{ 1, 2, 3, 4 }).approxEql(.init(1, 2, 3, 4)));

    try testing.expectEqual([2]f32{ 1, 2 }, Vec2.init(1, 2).array());
    try testing.expectEqual([3]f32{ 1, 2, 3 }, Vec3.init(1, 2, 3).array());
    try testing.expectEqual([4]f32{ 1, 2, 3, 4 }, Vec4.init(1, 2, 3, 4).array());

    // And so do the simd forms, which is the seam the arithmetic goes through.
    try testing.expect(Vec3.fromSimd(Vec3.init(7, 8, 9).simd()).eql(.init(7, 8, 9)));
    try testing.expect(Vec4.fromSimd(Vec4.init(7, 8, 9, 10).simd()).eql(.init(7, 8, 9, 10)));
    try testing.expect(Vec2.fromSimd(Vec2.init(7, 8).simd()).eql(.init(7, 8)));
}

test "splat and the named constants" {
    try testing.expect(Vec3.splat(2).approxEql(.init(2, 2, 2)));
    try testing.expect(Vec2.splat(2).approxEql(.init(2, 2)));
    try testing.expect(Vec4.splat(2).approxEql(.init(2, 2, 2, 2)));
    try testing.expect(Vec3.one.approxEql(.splat(1)));
    try testing.expect(Vec4.unit_w.approxEql(.init(0, 0, 0, 1)));
}

test "eql is exact and approxEql is not" {
    const a: Vec3 = .init(1, 2, 3);
    try testing.expect(a.eql(.init(1, 2, 3)));
    try testing.expect(!a.eql(.init(1, 2, 3.0000005)));
    try testing.expect(a.approxEql(.init(1, 2, 3.0000005)));
    try testing.expect(!a.approxEql(.init(1, 2, 3.1)));

    try testing.expect(Vec4.init(1, 2, 3, 4).eql(.init(1, 2, 3, 4)));
    try testing.expect(!Vec4.init(1, 2, 3, 4).eql(.init(1, 2, 3, 5)));
    try testing.expect(Vec2.init(1, 2).eql(.init(1, 2)));

    try testing.expect(!Vec3.init(std.math.nan(f32), 0, 0).isFinite());
    try testing.expect(!Vec4.init(std.math.inf(f32), 0, 0, 0).isFinite());
    try testing.expect(!Vec2.init(std.math.nan(f32), 0).isFinite());
    try testing.expect(a.isFinite());
}

test "shorthands build the same values" {
    try testing.expect(vec2(1, 2).eql(.init(1, 2)));
    try testing.expect(vec3(1, 2, 3).eql(.init(1, 2, 3)));
    try testing.expect(vec4(1, 2, 3, 4).eql(.init(1, 2, 3, 4)));
}

test "printing" {
    var buf: [128]u8 = undefined;
    var w = std.Io.Writer.fixed(&buf);
    try w.print("{f} {f} {f}", .{ vec2(1, 2), vec3(1, 2, 3), vec4(1, 2, 3, 4) });
    try testing.expectEqualStrings(
        "(1.000, 2.000) (1.000, 2.000, 3.000) (1.000, 2.000, 3.000, 4.000)",
        w.buffered(),
    );
}
