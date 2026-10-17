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
const init = math.Quat.init;
const fromAxisAngle = math.Quat.fromAxisAngle;
const fromEuler = math.Quat.fromEuler;
const toEuler = math.Quat.toEuler;
const fromTo = math.Quat.fromTo;
const fromMat3 = math.Quat.fromMat3;
const fromMat4 = math.Quat.fromMat4;
const mul = math.Quat.mul;
const rotate = math.Quat.rotate;
const unrotate = math.Quat.unrotate;
const conj = math.Quat.conj;
const inverse = math.Quat.inverse;
const delta = math.Quat.delta;
const dot = math.Quat.dot;
const lenSq = math.Quat.lenSq;
const len = math.Quat.len;
const norm = math.Quat.norm;
const scale = math.Quat.scale;
const add = math.Quat.add;
const neg = math.Quat.neg;
const slerp = math.Quat.slerp;
const nlerp = math.Quat.nlerp;
const angle = math.Quat.angle;
const axis = math.Quat.axis;
const angleBetween = math.Quat.angleBetween;
const toMat3 = math.Quat.toMat3;
const toMat4 = math.Quat.toMat4;
const eql = math.Quat.eql;
const approxEql = math.Quat.approxEql;
const sameRotation = math.Quat.sameRotation;
const isFinite = math.Quat.isFinite;
const vec4 = math.Quat.vec4;
const fromVec4 = math.Quat.fromVec4;
const array = math.Quat.array;
const fromArray = math.Quat.fromArray;
const format = math.Quat.format;
const identity = math.Quat.identity;
const slerp_threshold: f32 = 0.9995;

test "the layout, and that the default is identity" {
    try testing.expectEqual(@as(usize, 16), @sizeOf(Quat));
    try testing.expectEqual(@as(usize, 12), @offsetOf(Quat, "w"));
    try testing.expect(Quat.eql(.{}, .identity));
    try testing.expectApproxEqAbs(1, identity.len(), 1e-6);
}

test "a quarter turn about each axis lands where it should" {
    const q = scalar.pi / 2.0;

    const about_x = fromAxisAngle(.unit_x, q);
    try testing.expect(about_x.rotate(.unit_y).approxEql(.unit_z));
    try testing.expect(about_x.rotate(.unit_z).approxEql(Vec3.unit_y.neg()));

    const about_y = fromAxisAngle(.unit_y, q);
    try testing.expect(about_y.rotate(.unit_z).approxEql(.unit_x));
    try testing.expect(about_y.rotate(.unit_x).approxEql(Vec3.unit_z.neg()));

    const about_z = fromAxisAngle(.unit_z, q);
    try testing.expect(about_z.rotate(.unit_x).approxEql(.unit_y));
    try testing.expect(about_z.rotate(.unit_y).approxEql(Vec3.unit_x.neg()));
}

test "a rotation about an axis leaves that axis alone" {
    const axes = [_]Vec3{ .unit_x, .unit_y, .unit_z, Vec3.init(1, 2, 3).norm() };
    for (axes) |a| {
        var angle_value: f32 = -3;
        while (angle_value <= 3) : (angle_value += 0.5) {
            const q = fromAxisAngle(a, angle_value);
            try testing.expect(q.rotate(a).approxEql(a));
        }
    }
}

test "rotation keeps lengths and angles" {
    const q = fromEuler(0.3, -1.2, 2.0);
    const a: Vec3 = .init(1, 2, 3);
    const b: Vec3 = .init(-4, 0.5, 2);

    try testing.expectApproxEqAbs(a.len(), q.rotate(a).len(), 1e-4);
    try testing.expectApproxEqAbs(a.dot(b), q.rotate(a).dot(q.rotate(b)), 1e-3);
    // And handedness: a rotation does not turn a right-handed basis into a
    // left-handed one.
    try testing.expect(q.rotate(a.cross(b)).approxEql(q.rotate(a).cross(q.rotate(b))));
}

test "an axis of nothing is no rotation at all" {
    try testing.expect(fromAxisAngle(.zero, 1.5).eql(.identity));
    // And the axis need not arrive normalised.
    const long = fromAxisAngle(.init(0, 17, 0), 0.7);
    const unit = fromAxisAngle(.unit_y, 0.7);
    try testing.expect(long.approxEql(unit));
}

test "mul composes, right to left" {
    const a = fromAxisAngle(.unit_x, 0.4);
    const b = fromAxisAngle(.unit_y, -1.1);
    const v: Vec3 = .init(1, 2, 3);

    // a.mul(b) is b first, then a.
    try testing.expect(a.mul(b).rotate(v).approxEql(a.rotate(b.rotate(v))));

    // Composition is associative but not commutative.
    const c = fromAxisAngle(.unit_z, 0.9);
    try testing.expect(a.mul(b).mul(c).approxEql(a.mul(b.mul(c))));
    try testing.expect(!a.mul(b).approxEql(b.mul(a)));

    // Identity does nothing from either side.
    try testing.expect(a.mul(.identity).approxEql(a));
    try testing.expect(Quat.identity.mul(a).approxEql(a));
}

test "conj, inverse and unrotate undo a rotation" {
    const q = fromEuler(0.5, 1.5, -0.75);
    const v: Vec3 = .init(3, -1, 2);

    try testing.expect(q.inverse().rotate(q.rotate(v)).approxEql(v));
    try testing.expect(q.unrotate(q.rotate(v)).approxEql(v));
    try testing.expect(q.mul(q.inverse()).sameRotation(.identity));

    // On a unit quaternion, conj and inverse are the same.
    try testing.expect(q.conj().approxEql(q.inverse()));

    // On one that is not, they differ - and it is `inverse` that still
    // multiplies back to the identity.
    const scaled = q.scale(3);
    try testing.expect(!scaled.conj().approxEql(scaled.inverse()));
    try testing.expect(scaled.mul(scaled.inverse()).approxEql(.identity));

    // `rotate` is only defined on the unit sphere, and `norm` is how a
    // quaternion that has left it is put back.
    try testing.expect(scaled.norm().rotate(v).approxEql(q.rotate(v)));
    try testing.expect(Quat.identity.scale(0).inverse().eql(.identity));
}

test "delta is the turn from one orientation to another" {
    const from = fromEuler(0.2, 0.4, 0.6);
    const to = fromEuler(-0.9, 1.2, 0.1);
    const d = from.delta(to);
    try testing.expect(d.mul(from).sameRotation(to));
    try testing.expectApproxEqAbs(d.angle(), from.angleBetween(to), 1e-4);
    try testing.expectApproxEqAbs(0, from.angleBetween(from), 1e-3);
}

test "fromEuler and toEuler round-trip" {
    const cases = [_][3]f32{
        .{ 0, 0, 0 },
        .{ 0.3, 0, 0 },
        .{ 0, 1.2, 0 },
        .{ 0, 0, -0.8 },
        .{ 0.3, 1.2, -0.8 },
        .{ -1.1, 2.7, 0.45 },
        .{ 1.4, -2.9, 3.0 },
    };
    for (cases) |c| {
        const q = fromEuler(c[0], c[1], c[2]);
        const e = q.toEuler();
        // The angles themselves may come back spelled differently; what has
        // to survive is the rotation they describe.
        try testing.expect(fromEuler(e.pitch, e.yaw, e.roll).sameRotation(q));
    }
}

test "gimbal lock is reported, not hidden" {
    // Pitch straight up: yaw and roll now turn about the same axis, and only
    // their sum is recoverable. The roll is given to the yaw.
    const q = fromEuler(scalar.pi / 2.0, 0.7, 0.3);
    const e = q.toEuler();
    try testing.expectApproxEqAbs(scalar.pi / 2.0, e.pitch, 1e-3);
    try testing.expectEqual(@as(f32, 0), e.roll);
    // And it still names the same rotation.
    try testing.expect(fromEuler(e.pitch, e.yaw, e.roll).sameRotation(q));
}

test "fromEuler turns about the axes it says it does" {
    const v: Vec3 = .init(0, 0, -1); // looking forward, in a -z world
    // Yaw alone turns about +y.
    try testing.expect(fromEuler(0, scalar.pi / 2.0, 0).rotate(v)
        .approxEql(Vec3.unit_x.neg()));
    // Pitch alone turns about +x.
    try testing.expect(fromEuler(scalar.pi / 2.0, 0, 0).rotate(v)
        .approxEql(.unit_y));
    // Roll alone turns about +z, which leaves a +z-aligned vector be.
    try testing.expect(fromEuler(0, 0, 1.0).rotate(.unit_z).approxEql(.unit_z));
}

test "fromTo takes one direction onto another" {
    const cases = [_][2]Vec3{
        .{ .init(1, 0, 0), .init(0, 1, 0) },
        .{ .init(0, 0, 1), .init(1, 1, 1) },
        .{ .init(-3, 2, 7), .init(0.5, -1, 0.25) },
        .{ .init(1, 0, 0), .init(1, 0, 0) }, // already there
        .{ .init(1, 0, 0), .init(-1, 0, 0) }, // exactly opposite
        .{ .init(0, 1, 0), .init(0, -1, 0) },
    };
    for (cases) |c| {
        const from = c[0].norm();
        const to = c[1].norm();
        try testing.expect(fromTo(from, to).rotate(from).approxEql(to));
    }
    // A direction of nothing is no rotation.
    try testing.expect(fromTo(.zero, .unit_x).eql(.identity));
    try testing.expect(fromTo(.unit_x, .zero).eql(.identity));
}

test "angle and axis read back what went in" {
    const cases = [_]struct { axis: Vec3, angle: f32 }{
        .{ .axis = .unit_y, .angle = 0.7 },
        .{ .axis = .unit_x, .angle = 3.0 },
        .{ .axis = Vec3.init(1, 2, -3).norm(), .angle = 1.9 },
        .{ .axis = Vec3.init(-1, 0, 4).norm(), .angle = 0.001 },
    };
    for (cases) |c| {
        const q = fromAxisAngle(c.axis, c.angle);
        try testing.expectApproxEqAbs(c.angle, q.angle(), 1e-3);
        try testing.expect(q.axis().approxEql(c.axis));
        // And the negated quaternion is the same rotation, read the same way.
        try testing.expectApproxEqAbs(c.angle, q.neg().angle(), 1e-3);
        try testing.expect(q.neg().axis().approxEql(c.axis));
    }
    try testing.expectApproxEqAbs(0, identity.angle(), 1e-6);
    try testing.expect(identity.axis().approxEql(.unit_x));
}

test "slerp travels the short way at a constant rate" {
    const a = fromAxisAngle(.unit_y, 0);
    const b = fromAxisAngle(.unit_y, scalar.pi * 0.5);

    try testing.expect(slerp(a, b, 0).sameRotation(a));
    try testing.expect(slerp(a, b, 1).sameRotation(b));

    // Halfway is halfway round, which is what "constant rate" means.
    try testing.expect(slerp(a, b, 0.5).sameRotation(fromAxisAngle(.unit_y, scalar.pi * 0.25)));

    // Equal steps of t cover equal angles.
    var prev = a;
    var t: f32 = 0.1;
    const first = slerp(a, b, 0.1).angleBetween(a);
    while (t <= 1.0001) : (t += 0.1) {
        const now = slerp(a, b, t);
        try testing.expectApproxEqAbs(first, prev.angleBetween(now), 1e-3);
        prev = now;
    }
}

test "slerp and nlerp both take the short way past the sign flip" {
    const a = fromAxisAngle(.unit_y, 0.1);
    // The same orientation as `b`, spelled the long way round.
    const b = fromAxisAngle(.unit_y, 0.5);
    const b_negated = b.neg();

    try testing.expect(slerp(a, b, 0.5).sameRotation(slerp(a, b_negated, 0.5)));
    try testing.expect(nlerp(a, b, 0.5).sameRotation(nlerp(a, b_negated, 0.5)));

    // Neither ever travels more than half a turn.
    try testing.expect(a.angleBetween(slerp(a, b_negated, 0.5)) < scalar.pi / 2.0);
}

test "slerp falls through to nlerp only where they agree" {
    // Two orientations a hair apart: the threshold branch.
    const a = fromAxisAngle(.unit_z, 1.0);
    const b = fromAxisAngle(.unit_z, 1.0 + 1e-4);
    try testing.expect(a.dot(b) > slerp_threshold);
    try testing.expect(slerp(a, b, 0.5).sameRotation(nlerp(a, b, 0.5)));
    // Both are still unit length after the branch.
    try testing.expectApproxEqAbs(1, slerp(a, b, 0.5).len(), 1e-5);
    try testing.expectApproxEqAbs(1, nlerp(a, b, 0.5).len(), 1e-5);
}

test "nlerp follows the same arc, at its own pace" {
    const a = fromAxisAngle(.unit_x, 0);
    const b = fromAxisAngle(.unit_x, 2.0);
    var t: f32 = 0;
    while (t <= 1.0001) : (t += 0.125) {
        // Always on the sphere, and always somewhere between the two.
        const n = nlerp(a, b, t);
        try testing.expectApproxEqAbs(1, n.len(), 1e-5);
        try testing.expectApproxEqAbs(2.0, a.angleBetween(n) + n.angleBetween(b), 1e-3);
    }
}

test "interpolation stays on the unit sphere over many steps" {
    var q: Quat = .identity;
    const step = fromAxisAngle(Vec3.init(1, 2, 3).norm(), 0.05);
    for (0..2000) |_| q = q.mul(step);
    // Composition drifts; norm is where it is put back.
    try testing.expectApproxEqAbs(1, q.norm().len(), 1e-5);
    try testing.expect(q.norm().isFinite());
}

test "matrices round-trip" {
    const cases = [_]Quat{
        .identity,
        fromAxisAngle(.unit_x, 0.9),
        fromAxisAngle(.unit_y, -2.2),
        fromAxisAngle(.unit_z, 3.1),
        fromEuler(0.4, -1.7, 2.3),
        fromAxisAngle(Vec3.init(-1, 4, 2).norm(), 1.234),
        // The branches of Shepperd's method: each of the four components
        // largest in turn.
        fromAxisAngle(.unit_x, scalar.pi),
        fromAxisAngle(.unit_y, scalar.pi),
        fromAxisAngle(.unit_z, scalar.pi),
    };
    for (cases) |q| {
        try testing.expect(fromMat3(q.toMat3()).sameRotation(q));
        try testing.expect(fromMat4(q.toMat4()).sameRotation(q));

        // And the matrix turns a vector to the same place the quaternion does.
        const v: Vec3 = .init(0.3, -2, 5);
        try testing.expect(q.toMat3().mulVec3(v).approxEql(q.rotate(v)));
        try testing.expect(q.toMat4().mulPoint(v).approxEql(q.rotate(v)));
    }
}

test "sameRotation sees through the sign, approxEql does not" {
    const q = fromAxisAngle(.unit_y, 1.0);
    try testing.expect(q.sameRotation(q.neg()));
    try testing.expect(!q.approxEql(q.neg()));
    try testing.expect(q.approxEql(q));
    try testing.expect(q.eql(q));
    try testing.expect(!q.sameRotation(fromAxisAngle(.unit_y, 2.0)));
}

test "vec4 and array conversions" {
    const q = init(0.1, 0.2, 0.3, 0.4);
    try testing.expect(fromVec4(q.vec4()).eql(q));
    try testing.expect(fromArray(q.array()).eql(q));
    try testing.expectEqual([4]f32{ 0.1, 0.2, 0.3, 0.4 }, q.array());
    try testing.expect(q.isFinite());
}

test "printing says what the rotation is" {
    var buf: [128]u8 = undefined;

    var w = std.Io.Writer.fixed(&buf);
    try w.print("{f}", .{fromAxisAngle(.unit_y, scalar.radians(90))});
    try testing.expectEqualStrings("90.0 deg about (0.000, 1.000, 0.000)", w.buffered());

    var w2 = std.Io.Writer.fixed(&buf);
    try w2.print("{f}", .{Quat.identity});
    try testing.expectEqualStrings("no rotation", w2.buffered());
}
