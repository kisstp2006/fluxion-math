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

test "the layout is the one a uniform upload wants" {
    try testing.expectEqual(@as(usize, 16), @sizeOf(Mat2));
    try testing.expectEqual(@as(usize, 36), @sizeOf(Mat3));
    try testing.expectEqual(@as(usize, 64), @sizeOf(Mat4));

    // Sixteen floats, columns first, straight out of the struct.
    const m: Mat4 = .fromRows(
        .init(1, 2, 3, 4),
        .init(5, 6, 7, 8),
        .init(9, 10, 11, 12),
        .init(13, 14, 15, 16),
    );
    const flat: []const f32 = std.mem.bytesAsSlice(f32, std.mem.asBytes(&m));
    // Column 0 is the first column of the matrix, not its first row.
    try testing.expectEqualSlices(f32, &.{ 1, 5, 9, 13 }, flat[0..4]);
    try testing.expectEqualSlices(f32, &.{ 4, 8, 12, 16 }, flat[12..16]);
    try testing.expectEqualSlices(f32, &m.array(), flat);
}

test "at reads in row, column order whichever way it is stored" {
    const m: Mat4 = .fromRows(
        .init(1, 2, 3, 4),
        .init(5, 6, 7, 8),
        .init(9, 10, 11, 12),
        .init(13, 14, 15, 16),
    );
    try testing.expectEqual(@as(f32, 1), m.at(0, 0));
    try testing.expectEqual(@as(f32, 2), m.at(0, 1));
    try testing.expectEqual(@as(f32, 5), m.at(1, 0));
    try testing.expectEqual(@as(f32, 16), m.at(3, 3));
    try testing.expect(m.row(1).approxEql(.init(5, 6, 7, 8)));
    try testing.expect(m.cols[1].approxEql(.init(2, 6, 10, 14)));

    // And fromCols is its mirror.
    const byCols: Mat4 = .fromCols(
        .init(1, 5, 9, 13),
        .init(2, 6, 10, 14),
        .init(3, 7, 11, 15),
        .init(4, 8, 12, 16),
    );
    try testing.expect(byCols.eql(m));
}

test "identity does nothing" {
    const v: Vec4 = .init(1, -2, 3, 1);
    try testing.expect(Mat4.identity.mulVec4(v).approxEql(v));
    try testing.expect(Mat3.identity.mulVec3(.init(1, 2, 3)).approxEql(.init(1, 2, 3)));
    try testing.expect(Mat2.identity.mulVec2(.init(1, 2)).approxEql(.init(1, 2)));

    const m: Mat4 = .fromTrs(.init(1, 2, 3), .fromAxisAngle(.unit_y, 0.5), .init(2, 2, 2));
    try testing.expect(m.mul(.identity).approxEql(m));
    try testing.expect(Mat4.identity.mul(m).approxEql(m));
}

test "mul composes right to left" {
    const t: Mat4 = .fromTranslation(.init(10, 0, 0));
    const s: Mat4 = .fromScale(.splat(2));
    const p: Vec3 = .init(1, 0, 0);

    // t.mul(s) scales first, then translates: (1*2) + 10 = 12.
    try testing.expect(t.mul(s).mulPoint(p).approxEql(.init(12, 0, 0)));
    // s.mul(t) translates first, then scales: (1 + 10) * 2 = 22.
    try testing.expect(s.mul(t).mulPoint(p).approxEql(.init(22, 0, 0)));

    // Which is exactly "apply the right-hand one first".
    try testing.expect(t.mul(s).mulPoint(p).approxEql(t.mulPoint(s.mulPoint(p))));

    // And it is associative.
    const r: Mat4 = .fromAxisAngle(.unit_z, 0.6);
    try testing.expect(t.mul(s).mul(r).approxEql(t.mul(s.mul(r))));
}

test "points feel translation and directions do not" {
    const m: Mat4 = .fromTranslation(.init(5, 6, 7));
    try testing.expect(m.mulPoint(.init(1, 1, 1)).approxEql(.init(6, 7, 8)));
    try testing.expect(m.mulDir(.init(1, 1, 1)).approxEql(.init(1, 1, 1)));
    try testing.expect(m.translation().approxEql(.init(5, 6, 7)));
}

test "fromTrs scales, then rotates, then translates" {
    const t: Vec3 = .init(100, 0, 0);
    const q: Quat = .fromAxisAngle(.unit_z, scalar.pi / 2.0);
    const s: Vec3 = .init(2, 3, 1);
    const m: Mat4 = .fromTrs(t, q, s);

    // +x is scaled by 2, turned onto +y, and moved to (100, 0, 0).
    try testing.expect(m.mulPoint(.unit_x).approxEql(.init(100, 2, 0)));
    // +y is scaled by 3 and turned onto -x.
    try testing.expect(m.mulPoint(.unit_y).approxEql(.init(97, 0, 0)));
    // The origin lands on the translation.
    try testing.expect(m.mulPoint(.zero).approxEql(t));

    // Which is the same as the three matrices multiplied in that order.
    const built = Mat4.fromTranslation(t).mul(Mat4.fromQuat(q)).mul(Mat4.fromScale(s));
    try testing.expect(m.approxEql(built));

    // And the scale is readable back off the columns.
    try testing.expect(m.scaleOf().approxEql(s));
}

test "transpose is its own inverse and flips the product" {
    const a: Mat4 = .fromTrs(.init(1, 2, 3), .fromEuler(0.3, 0.7, -0.2), .init(1, 2, 3));
    const b: Mat4 = .fromTrs(.init(-4, 0, 1), .fromEuler(-1.0, 0.2, 0.9), .splat(2));

    try testing.expect(a.transpose().transpose().approxEql(a));
    // (AB)^T = B^T A^T
    try testing.expect(a.mul(b).transpose().approxEql(b.transpose().mul(a.transpose())));

    try testing.expect(Mat3.identity.transpose().approxEql(.identity));
    try testing.expect(Mat2.fromAngle(0.5).transpose().transpose().approxEql(.fromAngle(0.5)));

    // A rotation's transpose is its inverse.
    const r: Mat3 = .fromQuat(.fromEuler(0.4, 1.1, -0.3));
    try testing.expect(r.transpose().mul(r).approxEql(.identity));
}

test "determinants say what a matrix does to volume" {
    try testing.expectApproxEqAbs(1, Mat4.identity.det(), 1e-5);
    try testing.expectApproxEqAbs(1, Mat3.identity.det(), 1e-6);
    try testing.expectApproxEqAbs(1, Mat2.identity.det(), 1e-6);

    // A scale multiplies volume by the product of its factors.
    try testing.expectApproxEqAbs(24, Mat4.fromScale(.init(2, 3, 4)).det(), 1e-4);
    try testing.expectApproxEqAbs(24, Mat3.fromScale(.init(2, 3, 4)).det(), 1e-4);

    // A rotation does not change it.
    try testing.expectApproxEqAbs(1, fromEulerTest().det(), 1e-4);

    // Nor does a translation.
    try testing.expectApproxEqAbs(1, Mat4.fromTranslation(.init(9, -3, 4)).det(), 1e-4);

    // A matrix that flattens space has none.
    try testing.expectApproxEqAbs(0, Mat4.fromScale(.init(1, 0, 1)).det(), 1e-5);
    try testing.expectApproxEqAbs(0, Mat3.fromScale(.init(1, 0, 1)).det(), 1e-6);
    try testing.expectApproxEqAbs(0, Mat2.fromScale(.init(0, 1)).det(), 1e-6);
}

/// A rotation matrix for the determinant test, built where the test can see
/// what went into it.
fn fromEulerTest() Mat4 {
    return .fromQuat(.fromEuler(0.3, -1.2, 0.8));
}

test "the general inverse undoes any invertible matrix" {
    const cases = [_]Mat4{
        .identity,
        .fromTranslation(.init(3, -4, 5)),
        .fromScale(.init(2, 0.5, -3)),
        .fromQuat(.fromEuler(0.4, -1.1, 2.2)),
        .fromTrs(.init(1, 2, 3), .fromEuler(0.1, 0.2, 0.3), .init(2, 3, 4)),
        // A bottom row that is not (0,0,0,1): only the general inverse copes.
        .fromRows(
            .init(2, 0, 0, 0),
            .init(0, 3, 0, 0),
            .init(0, 0, 1, -1),
            .init(0, 0, -1, 0),
        ),
    };
    for (cases) |m| {
        const inv = m.inverse().?;
        try testing.expect(m.mul(inv).approxEql(.identity));
        try testing.expect(inv.mul(m).approxEql(.identity));
    }

    // And a singular one has none.
    try testing.expect(Mat4.fromScale(.init(1, 0, 1)).inverse() == null);
    try testing.expect(Mat4.zero.inverse() == null);
}

test "the affine and rigid inverses agree with the general one" {
    const rigid: Mat4 = .fromTrs(.init(3, -4, 5), .fromEuler(0.4, -1.1, 2.2), .one);
    try testing.expect(rigid.inverseRigid().approxEql(rigid.inverse().?));
    try testing.expect(rigid.inverseAffine().?.approxEql(rigid.inverse().?));
    try testing.expect(rigid.mul(rigid.inverseRigid()).approxEql(.identity));

    // With a scale, the affine one still works and the rigid one does not.
    const scaled: Mat4 = .fromTrs(.init(1, 2, 3), .fromEuler(0.2, 0.5, 0), .init(2, 3, 4));
    try testing.expect(scaled.inverseAffine().?.approxEql(scaled.inverse().?));
    try testing.expect(scaled.mul(scaled.inverseAffine().?).approxEql(.identity));
    try testing.expect(!scaled.inverseRigid().approxEql(scaled.inverse().?));

    // A flattened one has no affine inverse either.
    try testing.expect(Mat4.fromScale(.init(1, 0, 1)).inverseAffine() == null);
}

test "Mat3 and Mat2 inverses" {
    const m3: Mat3 = .fromRows(.init(1, 2, 3), .init(0, 1, 4), .init(5, 6, 0));
    const inv3 = m3.inverse().?;
    try testing.expect(m3.mul(inv3).approxEql(.identity));
    try testing.expect(inv3.mul(m3).approxEql(.identity));
    try testing.expect(Mat3.fromScale(.init(1, 0, 1)).inverse() == null);

    const m2: Mat2 = .fromRows(.init(4, 7), .init(2, 6));
    const inv2 = m2.inverse().?;
    try testing.expect(m2.mul(inv2).approxEql(.identity));
    try testing.expect(Mat2.fromScale(.init(0, 0)).inverse() == null);
}

test "the normal matrix keeps normals perpendicular under a squash" {
    // Squash along y: a surface tilted at 45 degrees keeps its shape but its
    // normal must tip the other way.
    const m: Mat3 = .fromScale(.init(1, 0.25, 1));
    const n = m.normalMatrix().?;

    const tangent: Vec3 = .init(1, 1, 0);
    const normal: Vec3 = .init(-1, 1, 0); // perpendicular to the tangent

    const moved_tangent = m.mulVec3(tangent);
    const moved_normal = n.mulVec3(normal);

    try testing.expectApproxEqAbs(0, moved_tangent.norm().dot(moved_normal.norm()), 1e-4);
    // Transforming the normal by the matrix itself would not have worked.
    try testing.expect(@abs(moved_tangent.norm().dot(m.mulVec3(normal).norm())) > 0.1);

    // For a rotation, the normal matrix is the rotation again.
    const r: Mat3 = .fromQuat(.fromEuler(0.5, 1.0, -0.5));
    try testing.expect(r.normalMatrix().?.approxEql(r));

    try testing.expect(Mat4.fromScale(.init(1, 0, 1)).normalMatrix() == null);
}

test "rotation matrices agree with the quaternions they came from" {
    const qs = [_]Quat{
        .identity,
        .fromAxisAngle(.unit_x, 0.7),
        .fromAxisAngle(.unit_y, -2.1),
        .fromEuler(0.3, 0.6, -0.9),
    };
    const v: Vec3 = .init(1, -2, 3);
    for (qs) |q| {
        try testing.expect(Mat3.fromQuat(q).mulVec3(v).approxEql(q.rotate(v)));
        try testing.expect(Mat4.fromQuat(q).mulPoint(v).approxEql(q.rotate(v)));
        // Rotation matrices are orthonormal: columns of length one, at right
        // angles, and a determinant of exactly +1.
        const m: Mat3 = .fromQuat(q);
        try testing.expectApproxEqAbs(1, m.det(), 1e-4);
        for (m.cols) |c| try testing.expectApproxEqAbs(1, c.len(), 1e-5);
        try testing.expectApproxEqAbs(0, m.cols[0].dot(m.cols[1]), 1e-5);
        try testing.expectApproxEqAbs(0, m.cols[1].dot(m.cols[2]), 1e-5);
    }

    // And the axis-angle shorthands agree too.
    try testing.expect(Mat4.fromAxisAngle(.unit_z, 0.4)
        .approxEql(Mat4.fromQuat(.fromAxisAngle(.unit_z, 0.4))));
    try testing.expect(Mat3.fromAxisAngle(.unit_z, 0.4)
        .approxEql(Mat3.fromQuat(.fromAxisAngle(.unit_z, 0.4))));
}

test "Mat2 turns the plane anticlockwise" {
    const r: Mat2 = .fromAngle(scalar.pi / 2.0);
    try testing.expect(r.mulVec2(.unit_x).approxEql(.unit_y));
    try testing.expect(r.mulVec2(.unit_y).approxEql(Vec2.unit_x.neg()));
    try testing.expectApproxEqAbs(1, r.det(), 1e-6);

    // Four quarter turns is the identity.
    try testing.expect(r.mul(r).mul(r).mul(r).approxEql(.identity));

    // The same turn a Vec2 does on its own.
    try testing.expect(r.mulVec2(.init(3, 4)).approxEql(Vec2.init(3, 4).rotate(scalar.pi / 2.0)));

    try testing.expect(Mat2.fromScale(.init(2, 3)).mulVec2(.one).approxEql(.init(2, 3)));
    try testing.expect(Mat2.fromRows(.init(1, 2), .init(3, 4)).row(0).approxEql(.init(1, 2)));
    try testing.expect(Mat2.fromCols(.init(1, 3), .init(2, 4))
        .eql(.fromRows(.init(1, 2), .init(3, 4))));
    try testing.expect(Mat2.zero.mulVec2(.one).approxEql(.zero));
    try testing.expect(Mat2.identity.scale(3).approxEql(.fromScale(.splat(3))));
}

test "mat3 and mat4 convert between each other" {
    const m: Mat4 = .fromTrs(.init(9, 9, 9), .fromEuler(0.2, 0.4, 0.6), .init(2, 2, 2));
    // Going down drops the translation, going back up leaves it at zero.
    try testing.expect(m.mat3().mat4().translation().approxEql(.zero));
    try testing.expect(m.mat3().mat4().mat3().approxEql(m.mat3()));
    try testing.expect(m.mat3().mulVec3(.unit_x).approxEql(m.mulDir(.unit_x)));

    try testing.expect(Mat3.identity.mat4().approxEql(.identity));
    try testing.expect(Mat3.identity.scale(2).approxEql(.fromScale(.splat(2))));
    try testing.expect(Mat3.fromRows(.init(1, 2, 3), .init(4, 5, 6), .init(7, 8, 9))
        .row(2).approxEql(.init(7, 8, 9)));
}

test "arrays round-trip through the upload shape" {
    const m: Mat4 = .fromTrs(.init(1, 2, 3), .fromEuler(0.4, 0.5, 0.6), .init(1, 2, 3));
    try testing.expect(Mat4.fromArray(m.array()).approxEql(m));
    try testing.expect(m.add(.zero).approxEql(m));
    try testing.expect(m.scaleBy(1).approxEql(m));
    try testing.expect(m.isFinite());
    try testing.expect(m.eql(m));
}

test "project runs a point all the way to device coordinates" {
    // A matrix that divides by z: the smallest thing that is not affine.
    const m: Mat4 = .fromRows(
        .init(1, 0, 0, 0),
        .init(0, 1, 0, 0),
        .init(0, 0, 1, 0),
        .init(0, 0, 1, 0),
    );
    try testing.expect(m.project(.init(4, 6, 2)).?.approxEql(.init(2, 3, 1)));
    // On the plane where w would be zero there is no projection.
    try testing.expect(m.project(.init(1, 1, 0)) == null);
}

test "printing lays a matrix out in rows" {
    var buf: [512]u8 = undefined;
    var w = std.Io.Writer.fixed(&buf);
    try w.print("{f}", .{Mat4.identity});
    try testing.expectEqualStrings(
        \\|    1.000    0.000    0.000    0.000 |
        \\|    0.000    1.000    0.000    0.000 |
        \\|    0.000    0.000    1.000    0.000 |
        \\|    0.000    0.000    0.000    1.000 |
    , w.buffered());

    var w3 = std.Io.Writer.fixed(&buf);
    try w3.print("{f}", .{Mat3.identity});
    try testing.expectEqualStrings(
        \\|   1.000   0.000   0.000 |
        \\|   0.000   1.000   0.000 |
        \\|   0.000   0.000   1.000 |
    , w3.buffered());

    var w2 = std.Io.Writer.fixed(&buf);
    try w2.print("{f}", .{Mat2.identity});
    try testing.expectEqualStrings(
        \\|   1.000   0.000 |
        \\|   0.000   1.000 |
    , w2.buffered());
}
