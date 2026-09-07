// SPDX-License-Identifier: CC0-1.0

//! Square matrices of two, three and four columns.
//!
//! **Column-major, with column vectors.** A matrix is stored as its columns,
//! one after another, and a vector is a column that a matrix is applied to
//! from the left: `M * v`. Composition therefore reads right to left -
//! `projection.mul(view).mul(model)` applies the model matrix first - which is
//! the order every graphics text, GLSL, and HLSL with the default flags all
//! use.
//!
//! That layout is also the one `glUniformMatrix4fv`, a Vulkan uniform block
//! and a D3D constant buffer expect, so `&m.cols[0].x` is sixteen floats a
//! driver takes as they are. There is no transpose on the way out and no
//! `transpose = GL_TRUE` anywhere.
//!
//! `at(row, col)` reads an element in the order a person writes one, whichever
//! way round the storage is.
//!
//! **Inverses come in two.** `inverse` is the general one and answers null for
//! a singular matrix. `inverseAffine` is for the matrices an engine actually
//! has - a model or a view, with a bottom row of `(0, 0, 0, 1)` - and is a
//! 3x3 inverse and a negated translation rather than sixteen cofactors.

const std = @import("std");
const testing = std.testing;

const scalar = @import("scalar.zig");
const vec = @import("vec.zig");
const Quat = @import("Quat.zig");

const Vec2 = vec.Vec2;
const Vec3 = vec.Vec3;
const Vec4 = vec.Vec4;

/// One element of a `Vec4` by index, for the places that walk a matrix
/// generically. Written as a switch so it stays a register move.
inline fn at4(v: Vec4, i: usize) f32 {
    return switch (i) {
        0 => v.x,
        1 => v.y,
        2 => v.z,
        else => v.w,
    };
}

inline fn at3(v: Vec3, i: usize) f32 {
    return switch (i) {
        0 => v.x,
        1 => v.y,
        else => v.z,
    };
}

inline fn at2(v: Vec2, i: usize) f32 {
    return switch (i) {
        0 => v.x,
        else => v.y,
    };
}

// -------------------------------------------------------------------------
// Mat2
// -------------------------------------------------------------------------

pub const Mat2 = extern struct {
    cols: [2]Vec2,

    pub const identity: Mat2 = .{ .cols = .{ .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 } } };
    pub const zero: Mat2 = .{ .cols = .{ .zero, .zero } };

    /// The columns, in order. `M * unit_x` is the first of them.
    pub inline fn fromCols(c0: Vec2, c1: Vec2) Mat2 {
        return .{ .cols = .{ c0, c1 } };
    }

    /// The rows, in the order a person writes them down.
    pub inline fn fromRows(r0: Vec2, r1: Vec2) Mat2 {
        return .{ .cols = .{ .init(r0.x, r1.x), .init(r0.y, r1.y) } };
    }

    pub inline fn at(self: Mat2, row_index: usize, col: usize) f32 {
        return at2(self.cols[col], row_index);
    }

    pub inline fn row(self: Mat2, i: usize) Vec2 {
        return .init(self.at(i, 0), self.at(i, 1));
    }

    /// A turn of `radians` anticlockwise.
    pub fn fromAngle(radians: f32) Mat2 {
        const c = @cos(radians);
        const s = @sin(radians);
        return .{ .cols = .{ .init(c, s), .init(-s, c) } };
    }

    pub inline fn fromScale(s: Vec2) Mat2 {
        return .{ .cols = .{ .init(s.x, 0), .init(0, s.y) } };
    }

    pub fn mul(a: Mat2, b: Mat2) Mat2 {
        return .{ .cols = .{
            a.mulVec2(b.cols[0]),
            a.mulVec2(b.cols[1]),
        } };
    }

    pub inline fn mulVec2(self: Mat2, v: Vec2) Vec2 {
        return self.cols[0].scale(v.x).add(self.cols[1].scale(v.y));
    }

    pub inline fn scale(self: Mat2, s: f32) Mat2 {
        return .{ .cols = .{ self.cols[0].scale(s), self.cols[1].scale(s) } };
    }

    pub inline fn transpose(self: Mat2) Mat2 {
        return .fromRows(self.cols[0], self.cols[1]);
    }

    pub inline fn det(self: Mat2) f32 {
        return self.at(0, 0) * self.at(1, 1) - self.at(0, 1) * self.at(1, 0);
    }

    /// Null where the matrix flattens the plane and has no inverse.
    pub fn inverse(self: Mat2) ?Mat2 {
        const d = self.det();
        if (d == 0) return null;
        const inv = 1.0 / d;
        return .{ .cols = .{
            .init(self.at(1, 1) * inv, -self.at(1, 0) * inv),
            .init(-self.at(0, 1) * inv, self.at(0, 0) * inv),
        } };
    }

    pub fn eql(a: Mat2, b: Mat2) bool {
        return a.cols[0].eql(b.cols[0]) and a.cols[1].eql(b.cols[1]);
    }

    pub fn approxEql(a: Mat2, b: Mat2) bool {
        return a.cols[0].approxEql(b.cols[0]) and a.cols[1].approxEql(b.cols[1]);
    }

    pub fn format(self: Mat2, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("| {d:7.3} {d:7.3} |\n| {d:7.3} {d:7.3} |", .{
            self.at(0, 0), self.at(0, 1),
            self.at(1, 0), self.at(1, 1),
        });
    }
};

// -------------------------------------------------------------------------
// Mat3
// -------------------------------------------------------------------------

pub const Mat3 = extern struct {
    cols: [3]Vec3,

    pub const identity: Mat3 = .{ .cols = .{
        .{ .x = 1, .y = 0, .z = 0 },
        .{ .x = 0, .y = 1, .z = 0 },
        .{ .x = 0, .y = 0, .z = 1 },
    } };
    pub const zero: Mat3 = .{ .cols = .{ .zero, .zero, .zero } };

    pub inline fn fromCols(c0: Vec3, c1: Vec3, c2: Vec3) Mat3 {
        return .{ .cols = .{ c0, c1, c2 } };
    }

    pub inline fn fromRows(r0: Vec3, r1: Vec3, r2: Vec3) Mat3 {
        return .{ .cols = .{
            .init(r0.x, r1.x, r2.x),
            .init(r0.y, r1.y, r2.y),
            .init(r0.z, r1.z, r2.z),
        } };
    }

    pub inline fn at(self: Mat3, row_index: usize, col: usize) f32 {
        return at3(self.cols[col], row_index);
    }

    pub inline fn row(self: Mat3, i: usize) Vec3 {
        return .init(self.at(i, 0), self.at(i, 1), self.at(i, 2));
    }

    pub inline fn fromScale(s: Vec3) Mat3 {
        return .{ .cols = .{ .init(s.x, 0, 0), .init(0, s.y, 0), .init(0, 0, s.z) } };
    }

    /// The rotation a quaternion names, as a matrix. The quaternion is
    /// normalised first, so one that has drifted still gives a rotation rather
    /// than a rotation with a scale baked into it.
    pub fn fromQuat(q: Quat) Mat3 {
        const n = q.norm();
        const x = n.x;
        const y = n.y;
        const z = n.z;
        const w = n.w;

        const xx = x * x;
        const yy = y * y;
        const zz = z * z;
        const xy = x * y;
        const xz = x * z;
        const yz = y * z;
        const wx = w * x;
        const wy = w * y;
        const wz = w * z;

        return .{ .cols = .{
            .init(1 - 2 * (yy + zz), 2 * (xy + wz), 2 * (xz - wy)),
            .init(2 * (xy - wz), 1 - 2 * (xx + zz), 2 * (yz + wx)),
            .init(2 * (xz + wy), 2 * (yz - wx), 1 - 2 * (xx + yy)),
        } };
    }

    pub fn fromAxisAngle(axis: Vec3, radians: f32) Mat3 {
        return fromQuat(.fromAxisAngle(axis, radians));
    }

    pub fn mul(a: Mat3, b: Mat3) Mat3 {
        return .{ .cols = .{
            a.mulVec3(b.cols[0]),
            a.mulVec3(b.cols[1]),
            a.mulVec3(b.cols[2]),
        } };
    }

    pub inline fn mulVec3(self: Mat3, v: Vec3) Vec3 {
        return self.cols[0].scale(v.x)
            .add(self.cols[1].scale(v.y))
            .add(self.cols[2].scale(v.z));
    }

    pub inline fn scale(self: Mat3, s: f32) Mat3 {
        return .{ .cols = .{
            self.cols[0].scale(s),
            self.cols[1].scale(s),
            self.cols[2].scale(s),
        } };
    }

    pub inline fn transpose(self: Mat3) Mat3 {
        return .fromRows(self.cols[0], self.cols[1], self.cols[2]);
    }

    pub fn det(self: Mat3) f32 {
        return self.cols[0].dot(self.cols[1].cross(self.cols[2]));
    }

    /// Null where the matrix flattens space and has no inverse.
    pub fn inverse(self: Mat3) ?Mat3 {
        // The adjugate is the cross products of the columns, transposed.
        const r0 = self.cols[1].cross(self.cols[2]);
        const r1 = self.cols[2].cross(self.cols[0]);
        const r2 = self.cols[0].cross(self.cols[1]);

        const d = self.cols[0].dot(r0);
        if (d == 0) return null;
        const inv = 1.0 / d;

        return .fromRows(r0.scale(inv), r1.scale(inv), r2.scale(inv));
    }

    /// The matrix that takes normals where this one takes positions.
    ///
    /// A normal is not a direction that survives a squash: scale a sphere flat
    /// and its normals tip the wrong way. The inverse transpose is the matrix
    /// that keeps them perpendicular to the surface. For a rotation - where
    /// the inverse *is* the transpose - it is the same matrix back, so this is
    /// only worth calling where a non-uniform scale is in play.
    pub fn normalMatrix(self: Mat3) ?Mat3 {
        const inv = self.inverse() orelse return null;
        return inv.transpose();
    }

    /// The upper-left of a 4x4, which for a model matrix is its rotation and
    /// scale without its translation.
    pub inline fn mat4(self: Mat3) Mat4 {
        return .{ .cols = .{
            self.cols[0].vec4(0),
            self.cols[1].vec4(0),
            self.cols[2].vec4(0),
            .init(0, 0, 0, 1),
        } };
    }

    pub fn eql(a: Mat3, b: Mat3) bool {
        return a.cols[0].eql(b.cols[0]) and a.cols[1].eql(b.cols[1]) and
            a.cols[2].eql(b.cols[2]);
    }

    pub fn approxEql(a: Mat3, b: Mat3) bool {
        return a.cols[0].approxEql(b.cols[0]) and a.cols[1].approxEql(b.cols[1]) and
            a.cols[2].approxEql(b.cols[2]);
    }

    pub fn format(self: Mat3, w: *std.Io.Writer) std.Io.Writer.Error!void {
        for (0..3) |i| {
            if (i != 0) try w.writeByte('\n');
            try w.print("| {d:7.3} {d:7.3} {d:7.3} |", .{
                self.at(i, 0), self.at(i, 1), self.at(i, 2),
            });
        }
    }
};

// -------------------------------------------------------------------------
// Mat4
// -------------------------------------------------------------------------

pub const Mat4 = extern struct {
    cols: [4]Vec4,

    pub const identity: Mat4 = .{ .cols = .{
        .{ .x = 1, .y = 0, .z = 0, .w = 0 },
        .{ .x = 0, .y = 1, .z = 0, .w = 0 },
        .{ .x = 0, .y = 0, .z = 1, .w = 0 },
        .{ .x = 0, .y = 0, .z = 0, .w = 1 },
    } };
    pub const zero: Mat4 = .{ .cols = .{ .zero, .zero, .zero, .zero } };

    pub inline fn fromCols(c0: Vec4, c1: Vec4, c2: Vec4, c3: Vec4) Mat4 {
        return .{ .cols = .{ c0, c1, c2, c3 } };
    }

    /// The rows, in the order a person writes them down - which is the order
    /// a textbook prints a projection matrix in.
    pub inline fn fromRows(r0: Vec4, r1: Vec4, r2: Vec4, r3: Vec4) Mat4 {
        return .{ .cols = .{
            .init(r0.x, r1.x, r2.x, r3.x),
            .init(r0.y, r1.y, r2.y, r3.y),
            .init(r0.z, r1.z, r2.z, r3.z),
            .init(r0.w, r1.w, r2.w, r3.w),
        } };
    }

    pub inline fn at(self: Mat4, row_index: usize, col: usize) f32 {
        return at4(self.cols[col], row_index);
    }

    pub inline fn row(self: Mat4, i: usize) Vec4 {
        return .init(self.at(i, 0), self.at(i, 1), self.at(i, 2), self.at(i, 3));
    }

    // -- building one --

    pub inline fn fromTranslation(t: Vec3) Mat4 {
        var m: Mat4 = .identity;
        m.cols[3] = t.point();
        return m;
    }

    pub inline fn fromScale(s: Vec3) Mat4 {
        return .{ .cols = .{
            .init(s.x, 0, 0, 0),
            .init(0, s.y, 0, 0),
            .init(0, 0, s.z, 0),
            .init(0, 0, 0, 1),
        } };
    }

    pub fn fromQuat(q: Quat) Mat4 {
        return Mat3.fromQuat(q).mat4();
    }

    pub fn fromAxisAngle(axis: Vec3, radians: f32) Mat4 {
        return fromQuat(.fromAxisAngle(axis, radians));
    }

    /// Translation, rotation and scale in the order that means "scale it,
    /// then turn it, then put it there" - which is the order a scene graph
    /// wants and the only one that does not shear.
    pub fn fromTrs(position: Vec3, rotation: Quat, s: Vec3) Mat4 {
        const r = Mat3.fromQuat(rotation);
        return .{ .cols = .{
            r.cols[0].scale(s.x).vec4(0),
            r.cols[1].scale(s.y).vec4(0),
            r.cols[2].scale(s.z).vec4(0),
            position.point(),
        } };
    }

    // -- applying one --

    pub fn mul(a: Mat4, b: Mat4) Mat4 {
        return .{ .cols = .{
            a.mulVec4(b.cols[0]),
            a.mulVec4(b.cols[1]),
            a.mulVec4(b.cols[2]),
            a.mulVec4(b.cols[3]),
        } };
    }

    pub inline fn mulVec4(self: Mat4, v: Vec4) Vec4 {
        return self.cols[0].scale(v.x)
            .add(self.cols[1].scale(v.y))
            .add(self.cols[2].scale(v.z))
            .add(self.cols[3].scale(v.w));
    }

    /// A position: `w` is one, so the translation applies. The result is not
    /// divided through by `w` - for a projection matrix, which is the only
    /// kind that changes it, see `project`.
    pub inline fn mulPoint(self: Mat4, v: Vec3) Vec3 {
        return self.mulVec4(v.point()).xyz();
    }

    /// A direction: `w` is zero, so the translation does not apply.
    pub inline fn mulDir(self: Mat4, v: Vec3) Vec3 {
        return self.mulVec4(v.direction()).xyz();
    }

    /// A position, all the way through the perspective divide - so for a
    /// projection this is the point in normalised device coordinates. Null
    /// where the point lands on the eye plane and has no projection.
    pub fn project(self: Mat4, v: Vec3) ?Vec3 {
        return self.mulVec4(v.point()).perspectiveDivide();
    }

    pub inline fn scaleBy(self: Mat4, s: f32) Mat4 {
        return .{ .cols = .{
            self.cols[0].scale(s),
            self.cols[1].scale(s),
            self.cols[2].scale(s),
            self.cols[3].scale(s),
        } };
    }

    pub fn add(a: Mat4, b: Mat4) Mat4 {
        return .{ .cols = .{
            a.cols[0].add(b.cols[0]), a.cols[1].add(b.cols[1]),
            a.cols[2].add(b.cols[2]), a.cols[3].add(b.cols[3]),
        } };
    }

    pub inline fn transpose(self: Mat4) Mat4 {
        return .fromRows(self.cols[0], self.cols[1], self.cols[2], self.cols[3]);
    }

    // -- taking one apart --

    /// The upper-left 3x3: the rotation and scale, with the translation left
    /// behind.
    pub inline fn mat3(self: Mat4) Mat3 {
        return .{ .cols = .{ self.cols[0].xyz(), self.cols[1].xyz(), self.cols[2].xyz() } };
    }

    /// Where this matrix puts the origin.
    pub inline fn translation(self: Mat4) Vec3 {
        return self.cols[3].xyz();
    }

    /// The length of each of the first three columns: how much this matrix
    /// stretches along each of its own axes.
    pub fn scaleOf(self: Mat4) Vec3 {
        return .init(
            self.cols[0].xyz().len(),
            self.cols[1].xyz().len(),
            self.cols[2].xyz().len(),
        );
    }

    /// The matrix that takes normals where this one takes positions. See
    /// `Mat3.normalMatrix`.
    pub fn normalMatrix(self: Mat4) ?Mat3 {
        return self.mat3().normalMatrix();
    }

    // -- inverses --

    pub fn det(self: Mat4) f32 {
        var result: f32 = 0;
        var sign: f32 = 1;
        for (0..4) |col| {
            result += sign * self.at(0, col) * minorDet(self, 0, col);
            sign = -sign;
        }
        return result;
    }

    /// The determinant of the 3x3 left when one row and one column are struck
    /// out. The building block of both the determinant and the adjugate.
    fn minorDet(m: Mat4, skip_row: usize, skip_col: usize) f32 {
        var sub: [3][3]f32 = undefined;
        var r: usize = 0;
        for (0..4) |row_index| {
            if (row_index == skip_row) continue;
            var c: usize = 0;
            for (0..4) |col| {
                if (col == skip_col) continue;
                sub[r][c] = m.at(row_index, col);
                c += 1;
            }
            r += 1;
        }
        return sub[0][0] * (sub[1][1] * sub[2][2] - sub[1][2] * sub[2][1]) -
            sub[0][1] * (sub[1][0] * sub[2][2] - sub[1][2] * sub[2][0]) +
            sub[0][2] * (sub[1][0] * sub[2][1] - sub[1][1] * sub[2][0]);
    }

    /// The general inverse, by cofactors. Null for a singular matrix.
    ///
    /// This is the one that works on anything, including a projection. For
    /// the model and view matrices - which have a bottom row of
    /// `(0, 0, 0, 1)` - `inverseAffine` is the same answer for a fraction of
    /// the work.
    pub fn inverse(self: Mat4) ?Mat4 {
        const d = self.det();
        if (d == 0) return null;
        const inv_det = 1.0 / d;

        var out: Mat4 = undefined;
        for (0..4) |row_index| {
            for (0..4) |col| {
                // The adjugate is the cofactor matrix transposed, so the
                // indices are swapped on the way in.
                const cofactor_sign: f32 = if ((row_index + col) % 2 == 0) 1 else -1;
                const value = cofactor_sign * minorDet(self, col, row_index) * inv_det;
                switch (row_index) {
                    0 => out.cols[col].x = value,
                    1 => out.cols[col].y = value,
                    2 => out.cols[col].z = value,
                    else => out.cols[col].w = value,
                }
            }
        }
        return out;
    }

    /// The inverse of a matrix whose bottom row is `(0, 0, 0, 1)`: every
    /// model matrix, every view matrix, every bone.
    ///
    /// Invert the 3x3 and move the translation back through it. Null where
    /// the 3x3 is singular - a scale of zero on some axis.
    ///
    /// Passing a projection matrix here gives a wrong answer rather than an
    /// error, because the bottom row is not checked: it is the caller who
    /// knows which kind of matrix this is.
    pub fn inverseAffine(self: Mat4) ?Mat4 {
        const inv3 = self.mat3().inverse() orelse return null;
        const t = inv3.mulVec3(self.translation()).neg();
        return .{ .cols = .{
            inv3.cols[0].vec4(0),
            inv3.cols[1].vec4(0),
            inv3.cols[2].vec4(0),
            t.point(),
        } };
    }

    /// The inverse of a rotation and a translation with no scale, which is a
    /// transpose and a negation and nothing else. The cheapest of the three,
    /// and the right one for a view matrix.
    ///
    /// A matrix with a scale in it will come back wrong. `inverseAffine`
    /// costs a little more and does not care.
    pub fn inverseRigid(self: Mat4) Mat4 {
        const r = self.mat3().transpose();
        const t = r.mulVec3(self.translation()).neg();
        return .{ .cols = .{
            r.cols[0].vec4(0),
            r.cols[1].vec4(0),
            r.cols[2].vec4(0),
            t.point(),
        } };
    }

    // -- interop --

    /// The sixteen floats, columns first: what a uniform upload wants.
    pub fn array(self: Mat4) [16]f32 {
        var out: [16]f32 = undefined;
        for (0..4) |col| {
            const c = self.cols[col].array();
            @memcpy(out[col * 4 ..][0..4], &c);
        }
        return out;
    }

    pub fn fromArray(a: [16]f32) Mat4 {
        return .{ .cols = .{
            .fromArray(a[0..4].*),  .fromArray(a[4..8].*),
            .fromArray(a[8..12].*), .fromArray(a[12..16].*),
        } };
    }

    pub fn eql(a: Mat4, b: Mat4) bool {
        for (0..4) |i| if (!a.cols[i].eql(b.cols[i])) return false;
        return true;
    }

    pub fn approxEql(a: Mat4, b: Mat4) bool {
        for (0..4) |i| if (!a.cols[i].approxEql(b.cols[i])) return false;
        return true;
    }

    pub fn isFinite(self: Mat4) bool {
        for (self.cols) |c| if (!c.isFinite()) return false;
        return true;
    }

    /// Printed as rows, because that is how a matrix is read - even though
    /// that is not how it is stored.
    pub fn format(self: Mat4, w: *std.Io.Writer) std.Io.Writer.Error!void {
        for (0..4) |i| {
            if (i != 0) try w.writeByte('\n');
            try w.print("| {d:8.3} {d:8.3} {d:8.3} {d:8.3} |", .{
                self.at(i, 0), self.at(i, 1), self.at(i, 2), self.at(i, 3),
            });
        }
    }
};

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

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
