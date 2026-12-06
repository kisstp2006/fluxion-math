// SPDX-License-Identifier: BSL-1.0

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
const native = @import("native.zig");
const fxc = native.c;
const fxCall = native.fxCall;
const fxAs = native.fxAs;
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
        return fxAs(Mat2, fxCall(fxc.fx_math_mat2_from_angle, .{radians}));
    }

    pub inline fn fromScale(s: Vec2) Mat2 {
        return .{ .cols = .{ .init(s.x, 0), .init(0, s.y) } };
    }

    pub fn mul(a: Mat2, b: Mat2) Mat2 {
        return fxAs(Mat2, fxCall(fxc.fx_math_mat2_mul, .{ a, b }));
    }

    pub inline fn mulVec2(self: Mat2, v: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_mat2_mul_vec2, .{ self, v }));
    }

    pub inline fn scale(self: Mat2, s: f32) Mat2 {
        return fxAs(Mat2, fxCall(fxc.fx_math_mat2_scale, .{ self, s }));
    }

    pub inline fn transpose(self: Mat2) Mat2 {
        return fxAs(Mat2, fxCall(fxc.fx_math_mat2_transpose, .{self}));
    }

    pub inline fn det(self: Mat2) f32 {
        return fxCall(fxc.fx_math_mat2_det, .{self});
    }

    /// Null where the matrix flattens the plane and has no inverse.
    pub fn inverse(self: Mat2) ?Mat2 {
        var out: Mat2 = undefined;
        if (!fxCall(fxc.fx_math_mat2_inverse, .{ self, &out })) return null;
        return out;
    }

    pub fn eql(a: Mat2, b: Mat2) bool {
        return fxCall(fxc.fx_math_mat2_eql, .{ a, b });
    }

    pub fn approxEql(a: Mat2, b: Mat2) bool {
        return fxCall(fxc.fx_math_mat2_approx_eql, .{ a, b });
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
        return fxAs(Mat3, fxCall(fxc.fx_math_mat3_from_quat, .{q}));
    }

    pub fn fromAxisAngle(axis: Vec3, radians: f32) Mat3 {
        return fxAs(Mat3, fxCall(fxc.fx_math_mat3_from_axis_angle, .{ axis, radians }));
    }

    pub fn mul(a: Mat3, b: Mat3) Mat3 {
        return fxAs(Mat3, fxCall(fxc.fx_math_mat3_mul, .{ a, b }));
    }

    pub inline fn mulVec3(self: Mat3, v: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_mat3_mul_vec3, .{ self, v }));
    }

    pub inline fn scale(self: Mat3, s: f32) Mat3 {
        return fxAs(Mat3, fxCall(fxc.fx_math_mat3_scale, .{ self, s }));
    }

    pub inline fn transpose(self: Mat3) Mat3 {
        return fxAs(Mat3, fxCall(fxc.fx_math_mat3_transpose, .{self}));
    }

    pub fn det(self: Mat3) f32 {
        return fxCall(fxc.fx_math_mat3_det, .{self});
    }

    /// Null where the matrix flattens space and has no inverse.
    pub fn inverse(self: Mat3) ?Mat3 {
        var out: Mat3 = undefined;
        if (!fxCall(fxc.fx_math_mat3_inverse, .{ self, &out })) return null;
        return out;
    }

    /// The matrix that takes normals where this one takes positions.
    ///
    /// A normal is not a direction that survives a squash: scale a sphere flat
    /// and its normals tip the wrong way. The inverse transpose is the matrix
    /// that keeps them perpendicular to the surface. For a rotation - where
    /// the inverse *is* the transpose - it is the same matrix back, so this is
    /// only worth calling where a non-uniform scale is in play.
    pub fn normalMatrix(self: Mat3) ?Mat3 {
        var out: Mat3 = undefined;
        if (!fxCall(fxc.fx_math_mat3_normal_matrix, .{ self, &out })) return null;
        return out;
    }

    /// The upper-left of a 4x4, which for a model matrix is its rotation and
    /// scale without its translation.
    pub inline fn mat4(self: Mat3) Mat4 {
        return fxAs(Mat4, fxCall(fxc.fx_math_mat3_to_mat4, .{self}));
    }

    pub fn eql(a: Mat3, b: Mat3) bool {
        return fxCall(fxc.fx_math_mat3_eql, .{ a, b });
    }

    pub fn approxEql(a: Mat3, b: Mat3) bool {
        return fxCall(fxc.fx_math_mat3_approx_eql, .{ a, b });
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
        return fxAs(Mat4, fxCall(fxc.fx_math_mat4_from_quat, .{q}));
    }

    pub fn fromAxisAngle(axis: Vec3, radians: f32) Mat4 {
        return fxAs(Mat4, fxCall(fxc.fx_math_mat4_from_axis_angle, .{ axis, radians }));
    }

    /// Translation, rotation and scale in the order that means "scale it,
    /// then turn it, then put it there" - which is the order a scene graph
    /// wants and the only one that does not shear.
    pub fn fromTrs(position: Vec3, rotation: Quat, s: Vec3) Mat4 {
        return fxAs(Mat4, fxCall(fxc.fx_math_mat4_from_trs, .{ position, rotation, s }));
    }

    // -- applying one --

    // The four below are the header's fx_math_mat4_mul_vec4 written here with
    // `@Vector`: ((c0 x + c1 y) + c2 z) + c3 w, two roundings a term and no
    // fused multiply-add, which is the header's sum in the header's order, so
    // the same bits. Zig contracts nothing unless asked (`@setFloatMode`), and
    // this keeps the columns in registers where the call through the C twin
    // copies them field by field.

    inline fn mulLanes(m: Mat4, v: Vec4) Vec4.Simd {
        var sum = m.cols[0].simd() * @as(Vec4.Simd, @splat(v.x)) + m.cols[1].simd() * @as(Vec4.Simd, @splat(v.y));
        sum = sum + m.cols[2].simd() * @as(Vec4.Simd, @splat(v.z));
        sum = sum + m.cols[3].simd() * @as(Vec4.Simd, @splat(v.w));
        return sum;
    }

    pub fn mul(a: Mat4, b: Mat4) Mat4 {
        return .{ .cols = .{
            .fromSimd(mulLanes(a, b.cols[0])), .fromSimd(mulLanes(a, b.cols[1])),
            .fromSimd(mulLanes(a, b.cols[2])), .fromSimd(mulLanes(a, b.cols[3])),
        } };
    }

    pub inline fn mulVec4(self: Mat4, v: Vec4) Vec4 {
        return .fromSimd(mulLanes(self, v));
    }

    /// A position: `w` is one, so the translation applies. The result is not
    /// divided through by `w` - for a projection matrix, which is the only
    /// kind that changes it, see `project`.
    pub inline fn mulPoint(self: Mat4, v: Vec3) Vec3 {
        return Vec4.fromSimd(mulLanes(self, v.point())).xyz();
    }

    /// A direction: `w` is zero, so the translation does not apply.
    pub inline fn mulDir(self: Mat4, v: Vec3) Vec3 {
        return Vec4.fromSimd(mulLanes(self, v.direction())).xyz();
    }

    /// A position, all the way through the perspective divide - so for a
    /// projection this is the point in normalised device coordinates. Null
    /// where the point lands on the eye plane and has no projection.
    pub fn project(self: Mat4, v: Vec3) ?Vec3 {
        var out: Vec3 = undefined;
        if (!fxCall(fxc.fx_math_mat4_project, .{ self, v, &out })) return null;
        return out;
    }

    pub inline fn scaleBy(self: Mat4, s: f32) Mat4 {
        return fxAs(Mat4, fxCall(fxc.fx_math_mat4_scale_by, .{ self, s }));
    }

    pub fn add(a: Mat4, b: Mat4) Mat4 {
        return fxAs(Mat4, fxCall(fxc.fx_math_mat4_add, .{ a, b }));
    }

    pub inline fn transpose(self: Mat4) Mat4 {
        return fxAs(Mat4, fxCall(fxc.fx_math_mat4_transpose, .{self}));
    }

    // -- taking one apart --

    /// The upper-left 3x3: the rotation and scale, with the translation left
    /// behind.
    pub inline fn mat3(self: Mat4) Mat3 {
        return fxAs(Mat3, fxCall(fxc.fx_math_mat4_to_mat3, .{self}));
    }

    /// Where this matrix puts the origin.
    pub inline fn translation(self: Mat4) Vec3 {
        return self.cols[3].xyz();
    }

    /// The length of each of the first three columns: how much this matrix
    /// stretches along each of its own axes.
    pub fn scaleOf(self: Mat4) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_mat4_scale_of, .{self}));
    }

    /// The matrix that takes normals where this one takes positions. See
    /// `Mat3.normalMatrix`.
    pub fn normalMatrix(self: Mat4) ?Mat3 {
        var out: Mat3 = undefined;
        if (!fxCall(fxc.fx_math_mat4_normal_matrix, .{ self, &out })) return null;
        return out;
    }

    // -- inverses --

    pub fn det(self: Mat4) f32 {
        return fxCall(fxc.fx_math_mat4_det, .{self});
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
        var out: Mat4 = undefined;
        if (!fxCall(fxc.fx_math_mat4_inverse, .{ self, &out })) return null;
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
        var out: Mat4 = undefined;
        if (!fxCall(fxc.fx_math_mat4_inverse_affine, .{ self, &out })) return null;
        return out;
    }

    /// The inverse of a rotation and a translation with no scale, which is a
    /// transpose and a negation and nothing else. The cheapest of the three,
    /// and the right one for a view matrix.
    ///
    /// A matrix with a scale in it will come back wrong. `inverseAffine`
    /// costs a little more and does not care.
    pub fn inverseRigid(self: Mat4) Mat4 {
        return fxAs(Mat4, fxCall(fxc.fx_math_mat4_inverse_rigid, .{self}));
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
        return fxCall(fxc.fx_math_mat4_eql, .{ a, b });
    }

    pub fn approxEql(a: Mat4, b: Mat4) bool {
        return fxCall(fxc.fx_math_mat4_approx_eql, .{ a, b });
    }

    pub fn isFinite(self: Mat4) bool {
        return fxCall(fxc.fx_math_mat4_is_finite, .{self});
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

test "Mat4 products are the header's, bit for bit" {
    // Random matrices, with every tenth element a value that is easy to get
    // wrong: signed zeros, infinities, a subnormal, the largest float. NaN is
    // left out: which of two NaNs a sum keeps is the compiler's to choose,
    // here and in the C alike.
    const specials = [_]f32{ 0.0, -0.0, std.math.inf(f32), -std.math.inf(f32), std.math.floatTrueMin(f32), std.math.floatMax(f32), 1e-30, -1e30 };
    var prng = std.Random.DefaultPrng.init(0x3a7_4c0);
    const random = prng.random();
    const element = struct {
        fn f(r: std.Random) f32 {
            if (r.uintLessThan(u8, 10) == 0) return specials[r.uintLessThan(usize, specials.len)];
            return (r.float(f32) * 2 - 1) * std.math.pow(f32, 10, @floatFromInt(r.intRangeAtMost(i32, -3, 3)));
        }
    }.f;
    const bits = struct {
        fn of(value: anytype) [@sizeOf(@TypeOf(value)) / 4]u32 {
            return @bitCast(std.mem.toBytes(value));
        }
    }.of;
    for (0..2000) |_| {
        var a: [16]f32 = undefined;
        var b: [16]f32 = undefined;
        for (&a, &b) |*x, *y| {
            x.* = element(random);
            y.* = element(random);
        }
        const m = Mat4.fromArray(a);
        const n = Mat4.fromArray(b);
        const v = Vec4.init(element(random), element(random), element(random), element(random));
        const p = v.xyz();
        try testing.expectEqual(bits(fxAs(Mat4, fxCall(fxc.fx_math_mat4_mul, .{ m, n }))), bits(m.mul(n)));
        try testing.expectEqual(bits(fxAs(Vec4, fxCall(fxc.fx_math_mat4_mul_vec4, .{ m, v }))), bits(m.mulVec4(v)));
        try testing.expectEqual(bits(fxAs(Vec3, fxCall(fxc.fx_math_mat4_mul_point, .{ m, p }))), bits(m.mulPoint(p)));
        try testing.expectEqual(bits(fxAs(Vec3, fxCall(fxc.fx_math_mat4_mul_dir, .{ m, p }))), bits(m.mulDir(p)));
    }
}
