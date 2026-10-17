// SPDX-License-Identifier: BSL-1.0
const bridge = @import("c.zig");
const native = bridge.api;

const std = @import("std");

const scalar = @import("scalars.zig");
const vec = @import("vectors.zig");
const Quat = @import("rotation.zig");

const Vec2 = vec.Vec2;
const Vec3 = vec.Vec3;
const Vec4 = vec.Vec4;

pub const Mat2 = extern struct {
    cols: [2]Vec2,

    pub const identity: Mat2 = .{ .cols = .{ .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 } } };
    pub const zero: Mat2 = .{ .cols = .{ .zero, .zero } };

    pub inline fn fromCols(c0: Vec2, c1: Vec2) Mat2 {
        return .{ .cols = .{ c0, c1 } };
    }

    pub inline fn fromRows(r0: Vec2, r1: Vec2) Mat2 {
        return .{ .cols = .{ .init(r0.x, r1.x), .init(r0.y, r1.y) } };
    }

    pub inline fn at(self: Mat2, row_index: usize, col: usize) f32 {
        return self.cols[col].array()[row_index];
    }

    pub inline fn row(self: Mat2, i: usize) Vec2 {
        return .init(self.at(i, 0), self.at(i, 1));
    }

    pub fn fromAngle(radians: f32) Mat2 {
        if (@inComptime()) return bridge.convert(Mat2, native.m_mat2_from_angle(bridge.convert(f32, radians)));
        var out: native.fxm_mat2 = undefined;
        native.fxm_mat2_from_angle(&out, bridge.convert(f32, radians));
        return bridge.convert(Mat2, out);
    }

    pub inline fn fromScale(s: Vec2) Mat2 {
        return .{ .cols = .{ .init(s.x, 0), .init(0, s.y) } };
    }

    pub fn mul(a: Mat2, b: Mat2) Mat2 {
        const c_a = bridge.convert(native.fxm_mat2, a);
        const c_b = bridge.convert(native.fxm_mat2, b);
        if (@inComptime()) return bridge.convert(Mat2, native.m_mat2_mul(c_a, c_b));
        var out: native.fxm_mat2 = undefined;
        native.fxm_mat2_mul(&out, &c_a, &c_b);
        return bridge.convert(Mat2, out);
    }

    pub inline fn mulVec2(self: Mat2, v: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_mat2, self);
        const c_v = bridge.convert(native.fxm_vec2, v);
        if (@inComptime()) return bridge.convert(Vec2, native.m_mat2_mul_vec2(c_self, c_v));
        var out: native.fxm_vec2 = undefined;
        native.fxm_mat2_mul_vec2(&out, &c_self, &c_v);
        return bridge.convert(Vec2, out);
    }

    pub inline fn scale(self: Mat2, s: f32) Mat2 {
        const c_self = bridge.convert(native.fxm_mat2, self);
        if (@inComptime()) return bridge.convert(Mat2, native.m_mat2_scale(c_self, bridge.convert(f32, s)));
        var out: native.fxm_mat2 = undefined;
        native.fxm_mat2_scale(&out, &c_self, bridge.convert(f32, s));
        return bridge.convert(Mat2, out);
    }

    pub inline fn transpose(self: Mat2) Mat2 {
        const c_self = bridge.convert(native.fxm_mat2, self);
        if (@inComptime()) return bridge.convert(Mat2, native.m_mat2_transpose(c_self));
        var out: native.fxm_mat2 = undefined;
        native.fxm_mat2_transpose(&out, &c_self);
        return bridge.convert(Mat2, out);
    }

    pub inline fn det(self: Mat2) f32 {
        const c_self = bridge.convert(native.fxm_mat2, self);
        const out = if (@inComptime()) native.m_mat2_det(c_self) else native.fxm_mat2_det(&c_self);
        return bridge.convert(f32, out);
    }

    pub fn inverse(self: Mat2) ?Mat2 {
        const c_self = bridge.convert(native.fxm_mat2, self);
        var out: native.fxm_mat2 = undefined;
        const valid = if (@inComptime()) native.m_mat2_inverse(&out, c_self) else native.fxm_mat2_inverse(&out, &c_self);
        return if (valid != 0) bridge.convert(Mat2, out) else null;
    }

    pub fn eql(a: Mat2, b: Mat2) bool {
        const c_a = bridge.convert(native.fxm_mat2, a);
        const c_b = bridge.convert(native.fxm_mat2, b);
        const out = if (@inComptime()) native.m_mat2_eql(c_a, c_b) else native.fxm_mat2_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn approxEql(a: Mat2, b: Mat2) bool {
        const c_a = bridge.convert(native.fxm_mat2, a);
        const c_b = bridge.convert(native.fxm_mat2, b);
        const out = if (@inComptime()) native.m_mat2_approx_eql(c_a, c_b) else native.fxm_mat2_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn format(self: Mat2, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("| {d:7.3} {d:7.3} |\n| {d:7.3} {d:7.3} |", .{
            self.at(0, 0), self.at(0, 1),
            self.at(1, 0), self.at(1, 1),
        });
    }
};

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
        return self.cols[col].array()[row_index];
    }

    pub inline fn row(self: Mat3, i: usize) Vec3 {
        return .init(self.at(i, 0), self.at(i, 1), self.at(i, 2));
    }

    pub inline fn fromScale(s: Vec3) Mat3 {
        return .{ .cols = .{ .init(s.x, 0, 0), .init(0, s.y, 0), .init(0, 0, s.z) } };
    }

    pub fn fromQuat(q: Quat) Mat3 {
        const c_q = bridge.convert(native.fxm_quat, q);
        if (@inComptime()) return bridge.convert(Mat3, native.m_mat3_from_quat(c_q));
        var out: native.fxm_mat3 = undefined;
        native.fxm_mat3_from_quat(&out, &c_q);
        return bridge.convert(Mat3, out);
    }

    pub fn fromAxisAngle(axis: Vec3, radians: f32) Mat3 {
        const c_axis = bridge.convert(native.fxm_vec3, axis);
        if (@inComptime()) return bridge.convert(Mat3, native.m_mat3_from_axis_angle(c_axis, bridge.convert(f32, radians)));
        var out: native.fxm_mat3 = undefined;
        native.fxm_mat3_from_axis_angle(&out, &c_axis, bridge.convert(f32, radians));
        return bridge.convert(Mat3, out);
    }

    pub fn mul(a: Mat3, b: Mat3) Mat3 {
        const c_a = bridge.convert(native.fxm_mat3, a);
        const c_b = bridge.convert(native.fxm_mat3, b);
        if (@inComptime()) return bridge.convert(Mat3, native.m_mat3_mul(c_a, c_b));
        var out: native.fxm_mat3 = undefined;
        native.fxm_mat3_mul(&out, &c_a, &c_b);
        return bridge.convert(Mat3, out);
    }

    pub inline fn mulVec3(self: Mat3, v: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_mat3, self);
        const c_v = bridge.convert(native.fxm_vec3, v);
        if (@inComptime()) return bridge.convert(Vec3, native.m_mat3_mul_vec3(c_self, c_v));
        var out: native.fxm_vec3 = undefined;
        native.fxm_mat3_mul_vec3(&out, &c_self, &c_v);
        return bridge.convert(Vec3, out);
    }

    pub inline fn scale(self: Mat3, s: f32) Mat3 {
        const c_self = bridge.convert(native.fxm_mat3, self);
        if (@inComptime()) return bridge.convert(Mat3, native.m_mat3_scale(c_self, bridge.convert(f32, s)));
        var out: native.fxm_mat3 = undefined;
        native.fxm_mat3_scale(&out, &c_self, bridge.convert(f32, s));
        return bridge.convert(Mat3, out);
    }

    pub inline fn transpose(self: Mat3) Mat3 {
        const c_self = bridge.convert(native.fxm_mat3, self);
        if (@inComptime()) return bridge.convert(Mat3, native.m_mat3_transpose(c_self));
        var out: native.fxm_mat3 = undefined;
        native.fxm_mat3_transpose(&out, &c_self);
        return bridge.convert(Mat3, out);
    }

    pub fn det(self: Mat3) f32 {
        const c_self = bridge.convert(native.fxm_mat3, self);
        const out = if (@inComptime()) native.m_mat3_det(c_self) else native.fxm_mat3_det(&c_self);
        return bridge.convert(f32, out);
    }

    pub fn inverse(self: Mat3) ?Mat3 {
        const c_self = bridge.convert(native.fxm_mat3, self);
        var out: native.fxm_mat3 = undefined;
        const valid = if (@inComptime()) native.m_mat3_inverse(&out, c_self) else native.fxm_mat3_inverse(&out, &c_self);
        return if (valid != 0) bridge.convert(Mat3, out) else null;
    }

    pub fn normalMatrix(self: Mat3) ?Mat3 {
        const c_self = bridge.convert(native.fxm_mat3, self);
        var out: native.fxm_mat3 = undefined;
        const valid = if (@inComptime()) native.m_mat3_normal_matrix(&out, c_self) else native.fxm_mat3_normal_matrix(&out, &c_self);
        return if (valid != 0) bridge.convert(Mat3, out) else null;
    }

    pub inline fn mat4(self: Mat3) Mat4 {
        return .{ .cols = .{
            self.cols[0].vec4(0),
            self.cols[1].vec4(0),
            self.cols[2].vec4(0),
            .init(0, 0, 0, 1),
        } };
    }

    pub fn eql(a: Mat3, b: Mat3) bool {
        const c_a = bridge.convert(native.fxm_mat3, a);
        const c_b = bridge.convert(native.fxm_mat3, b);
        const out = if (@inComptime()) native.m_mat3_eql(c_a, c_b) else native.fxm_mat3_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn approxEql(a: Mat3, b: Mat3) bool {
        const c_a = bridge.convert(native.fxm_mat3, a);
        const c_b = bridge.convert(native.fxm_mat3, b);
        const out = if (@inComptime()) native.m_mat3_approx_eql(c_a, c_b) else native.fxm_mat3_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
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

    pub inline fn fromRows(r0: Vec4, r1: Vec4, r2: Vec4, r3: Vec4) Mat4 {
        return .{ .cols = .{
            .init(r0.x, r1.x, r2.x, r3.x),
            .init(r0.y, r1.y, r2.y, r3.y),
            .init(r0.z, r1.z, r2.z, r3.z),
            .init(r0.w, r1.w, r2.w, r3.w),
        } };
    }

    pub inline fn at(self: Mat4, row_index: usize, col: usize) f32 {
        return self.cols[col].array()[row_index];
    }

    pub inline fn row(self: Mat4, i: usize) Vec4 {
        return .init(self.at(i, 0), self.at(i, 1), self.at(i, 2), self.at(i, 3));
    }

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
        const c_q = bridge.convert(native.fxm_quat, q);
        if (@inComptime()) return bridge.convert(Mat4, native.m_mat4_from_quat(c_q));
        var out: native.fxm_mat4 = undefined;
        native.fxm_mat4_from_quat(&out, &c_q);
        return bridge.convert(Mat4, out);
    }

    pub fn fromAxisAngle(axis: Vec3, radians: f32) Mat4 {
        const c_axis = bridge.convert(native.fxm_vec3, axis);
        if (@inComptime()) return bridge.convert(Mat4, native.m_mat4_from_axis_angle(c_axis, bridge.convert(f32, radians)));
        var out: native.fxm_mat4 = undefined;
        native.fxm_mat4_from_axis_angle(&out, &c_axis, bridge.convert(f32, radians));
        return bridge.convert(Mat4, out);
    }

    pub fn fromTrs(position: Vec3, rotation: Quat, s: Vec3) Mat4 {
        const c_position = bridge.convert(native.fxm_vec3, position);
        const c_rotation = bridge.convert(native.fxm_quat, rotation);
        const c_s = bridge.convert(native.fxm_vec3, s);
        if (@inComptime()) return bridge.convert(Mat4, native.m_mat4_from_trs(c_position, c_rotation, c_s));
        var out: native.fxm_mat4 = undefined;
        native.fxm_mat4_from_trs(&out, &c_position, &c_rotation, &c_s);
        return bridge.convert(Mat4, out);
    }

    pub fn mul(a: Mat4, b: Mat4) Mat4 {
        const c_a = bridge.convert(native.fxm_mat4, a);
        const c_b = bridge.convert(native.fxm_mat4, b);
        if (@inComptime()) return bridge.convert(Mat4, native.m_mat4_mul(c_a, c_b));
        var out: native.fxm_mat4 = undefined;
        native.fxm_mat4_mul(&out, &c_a, &c_b);
        return bridge.convert(Mat4, out);
    }

    pub inline fn mulVec4(self: Mat4, v: Vec4) Vec4 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        const c_v = bridge.convert(native.fxm_vec4, v);
        if (@inComptime()) return bridge.convert(Vec4, native.m_mat4_mul_vec4(c_self, c_v));
        var out: native.fxm_vec4 = undefined;
        native.fxm_mat4_mul_vec4(&out, &c_self, &c_v);
        return bridge.convert(Vec4, out);
    }

    pub inline fn mulPoint(self: Mat4, v: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        const c_v = bridge.convert(native.fxm_vec3, v);
        if (@inComptime()) return bridge.convert(Vec3, native.m_mat4_mul_point(c_self, c_v));
        var out: native.fxm_vec3 = undefined;
        native.fxm_mat4_mul_point(&out, &c_self, &c_v);
        return bridge.convert(Vec3, out);
    }

    pub inline fn mulDir(self: Mat4, v: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        const c_v = bridge.convert(native.fxm_vec3, v);
        if (@inComptime()) return bridge.convert(Vec3, native.m_mat4_mul_dir(c_self, c_v));
        var out: native.fxm_vec3 = undefined;
        native.fxm_mat4_mul_dir(&out, &c_self, &c_v);
        return bridge.convert(Vec3, out);
    }

    pub fn project(self: Mat4, v: Vec3) ?Vec3 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        const c_v = bridge.convert(native.fxm_vec3, v);
        var out: native.fxm_vec3 = undefined;
        const valid = if (@inComptime()) native.m_mat4_project(&out, c_self, c_v) else native.fxm_mat4_project(&out, &c_self, &c_v);
        return if (valid != 0) bridge.convert(Vec3, out) else null;
    }

    pub inline fn scaleBy(self: Mat4, s: f32) Mat4 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        if (@inComptime()) return bridge.convert(Mat4, native.m_mat4_scale_by(c_self, bridge.convert(f32, s)));
        var out: native.fxm_mat4 = undefined;
        native.fxm_mat4_scale_by(&out, &c_self, bridge.convert(f32, s));
        return bridge.convert(Mat4, out);
    }

    pub fn add(a: Mat4, b: Mat4) Mat4 {
        const c_a = bridge.convert(native.fxm_mat4, a);
        const c_b = bridge.convert(native.fxm_mat4, b);
        if (@inComptime()) return bridge.convert(Mat4, native.m_mat4_add(c_a, c_b));
        var out: native.fxm_mat4 = undefined;
        native.fxm_mat4_add(&out, &c_a, &c_b);
        return bridge.convert(Mat4, out);
    }

    pub inline fn transpose(self: Mat4) Mat4 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        if (@inComptime()) return bridge.convert(Mat4, native.m_mat4_transpose(c_self));
        var out: native.fxm_mat4 = undefined;
        native.fxm_mat4_transpose(&out, &c_self);
        return bridge.convert(Mat4, out);
    }

    pub inline fn mat3(self: Mat4) Mat3 {
        return .{ .cols = .{ self.cols[0].xyz(), self.cols[1].xyz(), self.cols[2].xyz() } };
    }

    pub inline fn translation(self: Mat4) Vec3 {
        return self.cols[3].xyz();
    }

    pub fn scaleOf(self: Mat4) Vec3 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_mat4_scale_of(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_mat4_scale_of(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub fn normalMatrix(self: Mat4) ?Mat3 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        var out: native.fxm_mat3 = undefined;
        const valid = if (@inComptime()) native.m_mat4_normal_matrix(&out, c_self) else native.fxm_mat4_normal_matrix(&out, &c_self);
        return if (valid != 0) bridge.convert(Mat3, out) else null;
    }

    pub fn det(self: Mat4) f32 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        const out = if (@inComptime()) native.m_mat4_det(c_self) else native.fxm_mat4_det(&c_self);
        return bridge.convert(f32, out);
    }

    pub fn inverse(self: Mat4) ?Mat4 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        var out: native.fxm_mat4 = undefined;
        const valid = if (@inComptime()) native.m_mat4_inverse(&out, c_self) else native.fxm_mat4_inverse(&out, &c_self);
        return if (valid != 0) bridge.convert(Mat4, out) else null;
    }

    pub fn inverseAffine(self: Mat4) ?Mat4 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        var out: native.fxm_mat4 = undefined;
        const valid = if (@inComptime()) native.m_mat4_inverse_affine(&out, c_self) else native.fxm_mat4_inverse_affine(&out, &c_self);
        return if (valid != 0) bridge.convert(Mat4, out) else null;
    }

    pub fn inverseRigid(self: Mat4) Mat4 {
        const c_self = bridge.convert(native.fxm_mat4, self);
        if (@inComptime()) return bridge.convert(Mat4, native.m_mat4_inverse_rigid(c_self));
        var out: native.fxm_mat4 = undefined;
        native.fxm_mat4_inverse_rigid(&out, &c_self);
        return bridge.convert(Mat4, out);
    }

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
        const c_a = bridge.convert(native.fxm_mat4, a);
        const c_b = bridge.convert(native.fxm_mat4, b);
        const out = if (@inComptime()) native.m_mat4_eql(c_a, c_b) else native.fxm_mat4_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn approxEql(a: Mat4, b: Mat4) bool {
        const c_a = bridge.convert(native.fxm_mat4, a);
        const c_b = bridge.convert(native.fxm_mat4, b);
        const out = if (@inComptime()) native.m_mat4_approx_eql(c_a, c_b) else native.fxm_mat4_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn isFinite(self: Mat4) bool {
        const c_self = bridge.convert(native.fxm_mat4, self);
        const out = if (@inComptime()) native.m_mat4_is_finite(c_self) else native.fxm_mat4_is_finite(&c_self);
        return bridge.convert(bool, out);
    }

    pub fn format(self: Mat4, w: *std.Io.Writer) std.Io.Writer.Error!void {
        for (0..4) |i| {
            if (i != 0) try w.writeByte('\n');
            try w.print("| {d:8.3} {d:8.3} {d:8.3} {d:8.3} |", .{
                self.at(i, 0), self.at(i, 1), self.at(i, 2), self.at(i, 3),
            });
        }
    }
};
