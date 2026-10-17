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
const radians = math.scalar.radians;
const degrees = math.scalar.degrees;
const turns = math.scalar.turns;
const wrapAngle = math.scalar.wrapAngle;
const angleDelta = math.scalar.angleDelta;
const lerpAngle = math.scalar.lerpAngle;
const clamp = math.scalar.clamp;
const saturate = math.scalar.saturate;
const lerp = math.scalar.lerp;
const unlerp = math.scalar.unlerp;
const remap = math.scalar.remap;
const step = math.scalar.step;
const smoothstep = math.scalar.smoothstep;
const smootherstep = math.scalar.smootherstep;
const moveTowards = math.scalar.moveTowards;
const damp = math.scalar.damp;
const approxEql = math.scalar.approxEql;
const approx = math.scalar.approx;
const sign = math.scalar.sign;
const pi = math.scalar.pi;
const tau = math.scalar.tau;
const epsilon = math.scalar.epsilon;

test "angles convert both ways" {
    try testing.expectApproxEqAbs(pi, radians(180), 1e-6);
    try testing.expectApproxEqAbs(180, degrees(pi), 1e-4);
    try testing.expectApproxEqAbs(pi / 2.0, turns(0.25), 1e-6);
    try testing.expectApproxEqAbs(radians(90), turns(0.25), 1e-6);

    // Round trip, over the whole circle.
    var d: f32 = -360;
    while (d <= 360) : (d += 7.5) {
        try testing.expectApproxEqAbs(d, degrees(radians(d)), 1e-3);
    }
}

test "wrapAngle folds onto [-pi, pi]" {
    try testing.expectApproxEqAbs(0, wrapAngle(0), 1e-6);
    try testing.expectApproxEqAbs(0, wrapAngle(tau), 1e-5);
    try testing.expectApproxEqAbs(0, wrapAngle(-tau), 1e-5);
    try testing.expectApproxEqAbs(pi / 2.0, wrapAngle(pi / 2.0 + tau * 3), 1e-4);

    var a: f32 = -20;
    while (a <= 20) : (a += 0.37) {
        const w = wrapAngle(a);
        try testing.expect(w >= -pi - 1e-4 and w <= pi + 1e-4);
        // Same direction on the circle as where it started.
        try testing.expectApproxEqAbs(@sin(a), @sin(w), 1e-4);
        try testing.expectApproxEqAbs(@cos(a), @cos(w), 1e-4);
    }
}

test "the seam at pi is crossed the short way" {
    const from = pi - 0.1;
    const to = -pi + 0.1;
    // Not 2pi - 0.2 the long way round.
    try testing.expectApproxEqAbs(0.2, angleDelta(from, to), 1e-4);
    try testing.expect(@abs(angleDelta(from, to)) < 0.3);

    const mid = lerpAngle(from, to, 0.5);
    try testing.expect(@abs(wrapAngle(mid - pi)) < 1e-3 or @abs(wrapAngle(mid + pi)) < 1e-3);
}

test "lerp hits both ends exactly" {
    try testing.expectEqual(@as(f32, 3), lerp(3, 9, 0));
    try testing.expectEqual(@as(f32, 9), lerp(3, 9, 1));
    try testing.expectApproxEqAbs(6, lerp(3, 9, 0.5), 1e-6);
    // And extrapolates when asked to.
    try testing.expectApproxEqAbs(15, lerp(3, 9, 2), 1e-5);
}

test "unlerp inverts lerp" {
    var t: f32 = 0;
    while (t <= 1.0) : (t += 0.05) {
        try testing.expectApproxEqAbs(t, unlerp(-7, 23, lerp(-7, 23, t)), 1e-5);
    }
    // An empty interval has no position in it to report.
    try testing.expectEqual(@as(f32, 0), unlerp(5, 5, 5));
}

test "remap moves between intervals" {
    try testing.expectApproxEqAbs(0, remap(-1, -1, 1, 0, 100), 1e-5);
    try testing.expectApproxEqAbs(50, remap(0, -1, 1, 0, 100), 1e-5);
    try testing.expectApproxEqAbs(100, remap(1, -1, 1, 0, 100), 1e-5);
}

test "the smooth steps leave and arrive flat" {
    for ([_]f32{ 0, 0.25, 0.5, 0.75, 1 }) |t| {
        try testing.expect(smoothstep(0, 1, t) >= 0);
        try testing.expect(smoothstep(0, 1, t) <= 1);
    }
    try testing.expectApproxEqAbs(0, smoothstep(0, 1, 0), 1e-6);
    try testing.expectApproxEqAbs(1, smoothstep(0, 1, 1), 1e-6);
    try testing.expectApproxEqAbs(0.5, smoothstep(0, 1, 0.5), 1e-6);
    try testing.expectApproxEqAbs(0.5, smootherstep(0, 1, 0.5), 1e-6);

    // Flat at both ends: the first step away from the edge is tiny.
    try testing.expect(smoothstep(0, 1, 0.01) < 0.01);
    try testing.expect(smootherstep(0, 1, 0.01) < smoothstep(0, 1, 0.01));

    // Outside the interval it saturates rather than extrapolating.
    try testing.expectEqual(@as(f32, 0), smoothstep(0, 1, -5));
    try testing.expectEqual(@as(f32, 1), smoothstep(0, 1, 5));
}

test "step is the sharp edge" {
    try testing.expectEqual(@as(f32, 0), step(0.5, 0.49));
    try testing.expectEqual(@as(f32, 1), step(0.5, 0.5));
    try testing.expectEqual(@as(f32, 1), step(0.5, 0.51));
}

test "moveTowards arrives and stops" {
    var value: f32 = 0;
    for (0..100) |_| value = moveTowards(value, 10, 0.5);
    try testing.expectEqual(@as(f32, 10), value);

    // It never overshoots, in either direction.
    try testing.expectEqual(@as(f32, 10), moveTowards(0, 10, 1000));
    try testing.expectEqual(@as(f32, -10), moveTowards(0, -10, 1000));
    try testing.expectApproxEqAbs(-0.5, moveTowards(0, -10, 0.5), 1e-6);
}

test "damp is the same motion at any frame rate" {
    const half_life: f32 = 0.25;
    const total: f32 = 1.0;

    // A second of smoothing, taken in 60 steps and in 144.
    var slow: f32 = 0;
    for (0..60) |_| slow = damp(slow, 100, half_life, total / 60.0);

    var fast: f32 = 0;
    for (0..144) |_| fast = damp(fast, 100, half_life, total / 144.0);

    try testing.expectApproxEqAbs(slow, fast, 0.01);

    // And after one half life, the gap is half what it was.
    try testing.expectApproxEqAbs(50, damp(0, 100, half_life, half_life), 1e-3);
}

test "approxEql is relative, with an absolute floor" {
    try testing.expect(approx(1.0, 1.0));
    try testing.expect(approx(0.1 + 0.2, 0.3));
    try testing.expect(!approx(1.0, 1.1));

    // Large numbers compare by proportion, not by absolute gap.
    try testing.expect(approx(1_000_000.0, 1_000_000.01));
    try testing.expect(!approx(1_000_000.0, 1_100_000.0));

    // Small ones still compare, which a purely relative test would fail at.
    try testing.expect(approx(0.0, 1e-9));
    try testing.expect(!approx(0.0, 1.0));

    // Infinities of the same sign are equal; NaN is equal to nothing.
    try testing.expect(approx(std.math.inf(f32), std.math.inf(f32)));
    try testing.expect(!approx(std.math.nan(f32), std.math.nan(f32)));
}

test "sign has no opinion about zero or NaN" {
    try testing.expectEqual(@as(f32, 1), sign(3));
    try testing.expectEqual(@as(f32, -1), sign(-3));
    try testing.expectEqual(@as(f32, 0), sign(0));
    try testing.expectEqual(@as(f32, 0), sign(-0.0));
    try testing.expectEqual(@as(f32, 0), sign(std.math.nan(f32)));
}

test "clamp and saturate" {
    try testing.expectEqual(@as(f32, 5), clamp(9, 0, 5));
    try testing.expectEqual(@as(f32, 0), clamp(-9, 0, 5));
    try testing.expectEqual(@as(f32, 3), clamp(3, 0, 5));
    try testing.expectEqual(@as(f32, 1), saturate(1.5));
    try testing.expectEqual(@as(f32, 0), saturate(-0.5));
}
