// SPDX-License-Identifier: BSL-1.0
const bridge = @import("c.zig");
const native = bridge.api;

const std = @import("std");

const scalar = @import("scalars.zig");

pub const Vec2 = extern struct {
    x: f32 = 0,
    y: f32 = 0,

    pub const Simd = @Vector(2, f32);

    pub const zero: Vec2 = .{ .x = 0, .y = 0 };
    pub const one: Vec2 = .{ .x = 1, .y = 1 };
    pub const unit_x: Vec2 = .{ .x = 1, .y = 0 };
    pub const unit_y: Vec2 = .{ .x = 0, .y = 1 };

    pub inline fn init(x: f32, y: f32) Vec2 {
        return .{ .x = x, .y = y };
    }

    pub inline fn splat(value: f32) Vec2 {
        return .{ .x = value, .y = value };
    }

    pub inline fn simd(self: Vec2) Simd {
        return .{ self.x, self.y };
    }

    pub inline fn fromSimd(v: Simd) Vec2 {
        return .{ .x = v[0], .y = v[1] };
    }

    pub inline fn array(self: Vec2) [2]f32 {
        return .{ self.x, self.y };
    }

    pub inline fn fromArray(a: [2]f32) Vec2 {
        return .{ .x = a[0], .y = a[1] };
    }

    pub inline fn add(a: Vec2, b: Vec2) Vec2 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_add(c_a, c_b));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_add(&out, &c_a, &c_b);
        return bridge.convert(Vec2, out);
    }

    pub inline fn sub(a: Vec2, b: Vec2) Vec2 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_sub(c_a, c_b));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_sub(&out, &c_a, &c_b);
        return bridge.convert(Vec2, out);
    }

    pub inline fn mul(a: Vec2, b: Vec2) Vec2 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_mul(c_a, c_b));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_mul(&out, &c_a, &c_b);
        return bridge.convert(Vec2, out);
    }

    pub inline fn div(a: Vec2, b: Vec2) Vec2 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_div(c_a, c_b));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_div(&out, &c_a, &c_b);
        return bridge.convert(Vec2, out);
    }

    pub inline fn scale(self: Vec2, s: f32) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_scale(c_self, bridge.convert(f32, s)));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_scale(&out, &c_self, bridge.convert(f32, s));
        return bridge.convert(Vec2, out);
    }

    pub inline fn neg(self: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_neg(c_self));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_neg(&out, &c_self);
        return bridge.convert(Vec2, out);
    }

    pub inline fn mulAdd(a: Vec2, b: Vec2, s: f32) Vec2 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_mul_add(c_a, c_b, bridge.convert(f32, s)));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_mul_add(&out, &c_a, &c_b, bridge.convert(f32, s));
        return bridge.convert(Vec2, out);
    }

    pub inline fn dot(a: Vec2, b: Vec2) f32 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        const out = if (@inComptime()) native.m_vec2_dot(c_a, c_b) else native.fxm_vec2_dot(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn crossZ(a: Vec2, b: Vec2) f32 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        const out = if (@inComptime()) native.m_vec2_cross_z(c_a, c_b) else native.fxm_vec2_cross_z(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn perp(self: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_perp(c_self));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_perp(&out, &c_self);
        return bridge.convert(Vec2, out);
    }

    pub inline fn lenSq(self: Vec2) f32 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const out = if (@inComptime()) native.m_vec2_len_sq(c_self) else native.fxm_vec2_len_sq(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn len(self: Vec2) f32 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const out = if (@inComptime()) native.m_vec2_len(c_self) else native.fxm_vec2_len(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn distSq(a: Vec2, b: Vec2) f32 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        const out = if (@inComptime()) native.m_vec2_dist_sq(c_a, c_b) else native.fxm_vec2_dist_sq(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn dist(a: Vec2, b: Vec2) f32 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        const out = if (@inComptime()) native.m_vec2_dist(c_a, c_b) else native.fxm_vec2_dist(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn norm(self: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_norm(c_self));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_norm(&out, &c_self);
        return bridge.convert(Vec2, out);
    }

    pub inline fn tryNorm(self: Vec2) ?Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        var out: native.fxm_vec2 = undefined;
        const valid = if (@inComptime()) native.m_vec2_try_norm(&out, c_self) else native.fxm_vec2_try_norm(&out, &c_self);
        return if (valid != 0) bridge.convert(Vec2, out) else null;
    }

    pub fn clampLen(self: Vec2, max_len: f32) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_clamp_len(c_self, bridge.convert(f32, max_len)));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_clamp_len(&out, &c_self, bridge.convert(f32, max_len));
        return bridge.convert(Vec2, out);
    }

    pub inline fn min(a: Vec2, b: Vec2) Vec2 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_min(c_a, c_b));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_min(&out, &c_a, &c_b);
        return bridge.convert(Vec2, out);
    }

    pub inline fn max(a: Vec2, b: Vec2) Vec2 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_max(c_a, c_b));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_max(&out, &c_a, &c_b);
        return bridge.convert(Vec2, out);
    }

    pub inline fn clamp(self: Vec2, low: Vec2, high: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const c_low = bridge.convert(native.fxm_vec2, low);
        const c_high = bridge.convert(native.fxm_vec2, high);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_clamp(c_self, c_low, c_high));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_clamp(&out, &c_self, &c_low, &c_high);
        return bridge.convert(Vec2, out);
    }

    pub inline fn abs(self: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_abs(c_self));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_abs(&out, &c_self);
        return bridge.convert(Vec2, out);
    }

    pub inline fn floor(self: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_floor(c_self));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_floor(&out, &c_self);
        return bridge.convert(Vec2, out);
    }

    pub inline fn ceil(self: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_ceil(c_self));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_ceil(&out, &c_self);
        return bridge.convert(Vec2, out);
    }

    pub inline fn round(self: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_round(c_self));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_round(&out, &c_self);
        return bridge.convert(Vec2, out);
    }

    pub inline fn maxComp(self: Vec2) f32 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const out = if (@inComptime()) native.m_vec2_max_comp(c_self) else native.fxm_vec2_max_comp(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn minComp(self: Vec2) f32 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const out = if (@inComptime()) native.m_vec2_min_comp(c_self) else native.fxm_vec2_min_comp(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn lerp(a: Vec2, b: Vec2, t: f32) Vec2 {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_lerp(c_a, c_b, bridge.convert(f32, t)));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_lerp(&out, &c_a, &c_b, bridge.convert(f32, t));
        return bridge.convert(Vec2, out);
    }

    pub inline fn reflect(self: Vec2, normal: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const c_normal = bridge.convert(native.fxm_vec2, normal);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_reflect(c_self, c_normal));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_reflect(&out, &c_self, &c_normal);
        return bridge.convert(Vec2, out);
    }

    pub fn project(self: Vec2, onto: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const c_onto = bridge.convert(native.fxm_vec2, onto);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_project(c_self, c_onto));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_project(&out, &c_self, &c_onto);
        return bridge.convert(Vec2, out);
    }

    pub inline fn reject(self: Vec2, from: Vec2) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const c_from = bridge.convert(native.fxm_vec2, from);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_reject(c_self, c_from));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_reject(&out, &c_self, &c_from);
        return bridge.convert(Vec2, out);
    }

    pub fn angleBetween(self: Vec2, b: Vec2) f32 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const c_b = bridge.convert(native.fxm_vec2, b);
        const out = if (@inComptime()) native.m_vec2_angle_between(c_self, c_b) else native.fxm_vec2_angle_between(&c_self, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn angle(self: Vec2) f32 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const out = if (@inComptime()) native.m_vec2_angle(c_self) else native.fxm_vec2_angle(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn fromAngle(radians: f32) Vec2 {
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_from_angle(bridge.convert(f32, radians)));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_from_angle(&out, bridge.convert(f32, radians));
        return bridge.convert(Vec2, out);
    }

    pub fn rotate(self: Vec2, radians: f32) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_rotate(c_self, bridge.convert(f32, radians)));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_rotate(&out, &c_self, bridge.convert(f32, radians));
        return bridge.convert(Vec2, out);
    }

    pub fn moveTowards(self: Vec2, target: Vec2, max_delta: f32) Vec2 {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const c_target = bridge.convert(native.fxm_vec2, target);
        if (@inComptime()) return bridge.convert(Vec2, native.m_vec2_move_towards(c_self, c_target, bridge.convert(f32, max_delta)));
        var out: native.fxm_vec2 = undefined;
        native.fxm_vec2_move_towards(&out, &c_self, &c_target, bridge.convert(f32, max_delta));
        return bridge.convert(Vec2, out);
    }

    pub inline fn eql(a: Vec2, b: Vec2) bool {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        const out = if (@inComptime()) native.m_vec2_eql(c_a, c_b) else native.fxm_vec2_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn approxEql(a: Vec2, b: Vec2) bool {
        const c_a = bridge.convert(native.fxm_vec2, a);
        const c_b = bridge.convert(native.fxm_vec2, b);
        const out = if (@inComptime()) native.m_vec2_approx_eql(c_a, c_b) else native.fxm_vec2_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn isFinite(self: Vec2) bool {
        const c_self = bridge.convert(native.fxm_vec2, self);
        const out = if (@inComptime()) native.m_vec2_is_finite(c_self) else native.fxm_vec2_is_finite(&c_self);
        return bridge.convert(bool, out);
    }

    pub inline fn vec3(self: Vec2, z: f32) Vec3 {
        return .{ .x = self.x, .y = self.y, .z = z };
    }

    pub inline fn vec4(self: Vec2, z: f32, w: f32) Vec4 {
        return .{ .x = self.x, .y = self.y, .z = z, .w = w };
    }

    pub fn format(self: Vec2, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("({d:.3}, {d:.3})", .{ self.x, self.y });
    }
};

pub const Vec3 = extern struct {
    x: f32 = 0,
    y: f32 = 0,
    z: f32 = 0,

    pub const Simd = @Vector(3, f32);

    pub const zero: Vec3 = .{ .x = 0, .y = 0, .z = 0 };
    pub const one: Vec3 = .{ .x = 1, .y = 1, .z = 1 };
    pub const unit_x: Vec3 = .{ .x = 1, .y = 0, .z = 0 };
    pub const unit_y: Vec3 = .{ .x = 0, .y = 1, .z = 0 };
    pub const unit_z: Vec3 = .{ .x = 0, .y = 0, .z = 1 };

    pub inline fn init(x: f32, y: f32, z: f32) Vec3 {
        return .{ .x = x, .y = y, .z = z };
    }

    pub inline fn splat(value: f32) Vec3 {
        return .{ .x = value, .y = value, .z = value };
    }

    pub inline fn simd(self: Vec3) Simd {
        return .{ self.x, self.y, self.z };
    }

    pub inline fn fromSimd(v: Simd) Vec3 {
        return .{ .x = v[0], .y = v[1], .z = v[2] };
    }

    pub inline fn array(self: Vec3) [3]f32 {
        return .{ self.x, self.y, self.z };
    }

    pub inline fn fromArray(a: [3]f32) Vec3 {
        return .{ .x = a[0], .y = a[1], .z = a[2] };
    }

    pub inline fn add(a: Vec3, b: Vec3) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_add(c_a, c_b));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_add(&out, &c_a, &c_b);
        return bridge.convert(Vec3, out);
    }

    pub inline fn sub(a: Vec3, b: Vec3) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_sub(c_a, c_b));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_sub(&out, &c_a, &c_b);
        return bridge.convert(Vec3, out);
    }

    pub inline fn mul(a: Vec3, b: Vec3) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_mul(c_a, c_b));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_mul(&out, &c_a, &c_b);
        return bridge.convert(Vec3, out);
    }

    pub inline fn div(a: Vec3, b: Vec3) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_div(c_a, c_b));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_div(&out, &c_a, &c_b);
        return bridge.convert(Vec3, out);
    }

    pub inline fn scale(self: Vec3, s: f32) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_scale(c_self, bridge.convert(f32, s)));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_scale(&out, &c_self, bridge.convert(f32, s));
        return bridge.convert(Vec3, out);
    }

    pub inline fn neg(self: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_neg(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_neg(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn mulAdd(a: Vec3, b: Vec3, s: f32) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_mul_add(c_a, c_b, bridge.convert(f32, s)));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_mul_add(&out, &c_a, &c_b, bridge.convert(f32, s));
        return bridge.convert(Vec3, out);
    }

    pub inline fn dot(a: Vec3, b: Vec3) f32 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        const out = if (@inComptime()) native.m_vec3_dot(c_a, c_b) else native.fxm_vec3_dot(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn cross(a: Vec3, b: Vec3) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_cross(c_a, c_b));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_cross(&out, &c_a, &c_b);
        return bridge.convert(Vec3, out);
    }

    pub inline fn lenSq(self: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const out = if (@inComptime()) native.m_vec3_len_sq(c_self) else native.fxm_vec3_len_sq(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn len(self: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const out = if (@inComptime()) native.m_vec3_len(c_self) else native.fxm_vec3_len(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn distSq(a: Vec3, b: Vec3) f32 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        const out = if (@inComptime()) native.m_vec3_dist_sq(c_a, c_b) else native.fxm_vec3_dist_sq(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn dist(a: Vec3, b: Vec3) f32 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        const out = if (@inComptime()) native.m_vec3_dist(c_a, c_b) else native.fxm_vec3_dist(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn norm(self: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_norm(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_norm(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn tryNorm(self: Vec3) ?Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        var out: native.fxm_vec3 = undefined;
        const valid = if (@inComptime()) native.m_vec3_try_norm(&out, c_self) else native.fxm_vec3_try_norm(&out, &c_self);
        return if (valid != 0) bridge.convert(Vec3, out) else null;
    }

    pub fn clampLen(self: Vec3, max_len: f32) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_clamp_len(c_self, bridge.convert(f32, max_len)));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_clamp_len(&out, &c_self, bridge.convert(f32, max_len));
        return bridge.convert(Vec3, out);
    }

    pub inline fn min(a: Vec3, b: Vec3) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_min(c_a, c_b));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_min(&out, &c_a, &c_b);
        return bridge.convert(Vec3, out);
    }

    pub inline fn max(a: Vec3, b: Vec3) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_max(c_a, c_b));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_max(&out, &c_a, &c_b);
        return bridge.convert(Vec3, out);
    }

    pub inline fn clamp(self: Vec3, low: Vec3, high: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const c_low = bridge.convert(native.fxm_vec3, low);
        const c_high = bridge.convert(native.fxm_vec3, high);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_clamp(c_self, c_low, c_high));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_clamp(&out, &c_self, &c_low, &c_high);
        return bridge.convert(Vec3, out);
    }

    pub inline fn abs(self: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_abs(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_abs(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn floor(self: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_floor(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_floor(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn ceil(self: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_ceil(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_ceil(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn round(self: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_round(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_round(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn maxComp(self: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const out = if (@inComptime()) native.m_vec3_max_comp(c_self) else native.fxm_vec3_max_comp(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn minComp(self: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const out = if (@inComptime()) native.m_vec3_min_comp(c_self) else native.fxm_vec3_min_comp(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn lerp(a: Vec3, b: Vec3, t: f32) Vec3 {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_lerp(c_a, c_b, bridge.convert(f32, t)));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_lerp(&out, &c_a, &c_b, bridge.convert(f32, t));
        return bridge.convert(Vec3, out);
    }

    pub inline fn reflect(self: Vec3, normal: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const c_normal = bridge.convert(native.fxm_vec3, normal);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_reflect(c_self, c_normal));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_reflect(&out, &c_self, &c_normal);
        return bridge.convert(Vec3, out);
    }

    pub fn project(self: Vec3, onto: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const c_onto = bridge.convert(native.fxm_vec3, onto);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_project(c_self, c_onto));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_project(&out, &c_self, &c_onto);
        return bridge.convert(Vec3, out);
    }

    pub inline fn reject(self: Vec3, from: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const c_from = bridge.convert(native.fxm_vec3, from);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_reject(c_self, c_from));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_reject(&out, &c_self, &c_from);
        return bridge.convert(Vec3, out);
    }

    pub fn angleBetween(self: Vec3, b: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const c_b = bridge.convert(native.fxm_vec3, b);
        const out = if (@inComptime()) native.m_vec3_angle_between(c_self, c_b) else native.fxm_vec3_angle_between(&c_self, &c_b);
        return bridge.convert(f32, out);
    }

    pub fn moveTowards(self: Vec3, target: Vec3, max_delta: f32) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const c_target = bridge.convert(native.fxm_vec3, target);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_move_towards(c_self, c_target, bridge.convert(f32, max_delta)));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_move_towards(&out, &c_self, &c_target, bridge.convert(f32, max_delta));
        return bridge.convert(Vec3, out);
    }

    pub fn anyPerp(self: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_vec3, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_vec3_any_perp(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_vec3_any_perp(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn eql(a: Vec3, b: Vec3) bool {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        const out = if (@inComptime()) native.m_vec3_eql(c_a, c_b) else native.fxm_vec3_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn approxEql(a: Vec3, b: Vec3) bool {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        const out = if (@inComptime()) native.m_vec3_approx_eql(c_a, c_b) else native.fxm_vec3_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn isFinite(self: Vec3) bool {
        const c_self = bridge.convert(native.fxm_vec3, self);
        const out = if (@inComptime()) native.m_vec3_is_finite(c_self) else native.fxm_vec3_is_finite(&c_self);
        return bridge.convert(bool, out);
    }

    pub inline fn xy(self: Vec3) Vec2 {
        return .{ .x = self.x, .y = self.y };
    }

    pub inline fn vec4(self: Vec3, w: f32) Vec4 {
        return .{ .x = self.x, .y = self.y, .z = self.z, .w = w };
    }

    pub inline fn point(self: Vec3) Vec4 {
        return self.vec4(1);
    }

    pub inline fn direction(self: Vec3) Vec4 {
        return self.vec4(0);
    }

    pub fn format(self: Vec3, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("({d:.3}, {d:.3}, {d:.3})", .{ self.x, self.y, self.z });
    }
};

pub const Vec4 = extern struct {
    x: f32 = 0,
    y: f32 = 0,
    z: f32 = 0,
    w: f32 = 0,

    pub const Simd = @Vector(4, f32);

    pub const zero: Vec4 = .{ .x = 0, .y = 0, .z = 0, .w = 0 };
    pub const one: Vec4 = .{ .x = 1, .y = 1, .z = 1, .w = 1 };
    pub const unit_x: Vec4 = .{ .x = 1, .y = 0, .z = 0, .w = 0 };
    pub const unit_y: Vec4 = .{ .x = 0, .y = 1, .z = 0, .w = 0 };
    pub const unit_z: Vec4 = .{ .x = 0, .y = 0, .z = 1, .w = 0 };
    pub const unit_w: Vec4 = .{ .x = 0, .y = 0, .z = 0, .w = 1 };

    pub inline fn init(x: f32, y: f32, z: f32, w: f32) Vec4 {
        return .{ .x = x, .y = y, .z = z, .w = w };
    }

    pub inline fn splat(value: f32) Vec4 {
        return .{ .x = value, .y = value, .z = value, .w = value };
    }

    pub inline fn simd(self: Vec4) Simd {
        return .{ self.x, self.y, self.z, self.w };
    }

    pub inline fn fromSimd(v: Simd) Vec4 {
        return .{ .x = v[0], .y = v[1], .z = v[2], .w = v[3] };
    }

    pub inline fn array(self: Vec4) [4]f32 {
        return .{ self.x, self.y, self.z, self.w };
    }

    pub inline fn fromArray(a: [4]f32) Vec4 {
        return .{ .x = a[0], .y = a[1], .z = a[2], .w = a[3] };
    }

    pub inline fn add(a: Vec4, b: Vec4) Vec4 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_add(c_a, c_b));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_add(&out, &c_a, &c_b);
        return bridge.convert(Vec4, out);
    }

    pub inline fn sub(a: Vec4, b: Vec4) Vec4 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_sub(c_a, c_b));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_sub(&out, &c_a, &c_b);
        return bridge.convert(Vec4, out);
    }

    pub inline fn mul(a: Vec4, b: Vec4) Vec4 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_mul(c_a, c_b));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_mul(&out, &c_a, &c_b);
        return bridge.convert(Vec4, out);
    }

    pub inline fn div(a: Vec4, b: Vec4) Vec4 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_div(c_a, c_b));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_div(&out, &c_a, &c_b);
        return bridge.convert(Vec4, out);
    }

    pub inline fn scale(self: Vec4, s: f32) Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_scale(c_self, bridge.convert(f32, s)));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_scale(&out, &c_self, bridge.convert(f32, s));
        return bridge.convert(Vec4, out);
    }

    pub inline fn neg(self: Vec4) Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_neg(c_self));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_neg(&out, &c_self);
        return bridge.convert(Vec4, out);
    }

    pub inline fn mulAdd(a: Vec4, b: Vec4, s: f32) Vec4 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_mul_add(c_a, c_b, bridge.convert(f32, s)));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_mul_add(&out, &c_a, &c_b, bridge.convert(f32, s));
        return bridge.convert(Vec4, out);
    }

    pub inline fn dot(a: Vec4, b: Vec4) f32 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        const out = if (@inComptime()) native.m_vec4_dot(c_a, c_b) else native.fxm_vec4_dot(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn lenSq(self: Vec4) f32 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        const out = if (@inComptime()) native.m_vec4_len_sq(c_self) else native.fxm_vec4_len_sq(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn len(self: Vec4) f32 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        const out = if (@inComptime()) native.m_vec4_len(c_self) else native.fxm_vec4_len(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn distSq(a: Vec4, b: Vec4) f32 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        const out = if (@inComptime()) native.m_vec4_dist_sq(c_a, c_b) else native.fxm_vec4_dist_sq(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn dist(a: Vec4, b: Vec4) f32 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        const out = if (@inComptime()) native.m_vec4_dist(c_a, c_b) else native.fxm_vec4_dist(&c_a, &c_b);
        return bridge.convert(f32, out);
    }

    pub inline fn norm(self: Vec4) Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_norm(c_self));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_norm(&out, &c_self);
        return bridge.convert(Vec4, out);
    }

    pub inline fn tryNorm(self: Vec4) ?Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        var out: native.fxm_vec4 = undefined;
        const valid = if (@inComptime()) native.m_vec4_try_norm(&out, c_self) else native.fxm_vec4_try_norm(&out, &c_self);
        return if (valid != 0) bridge.convert(Vec4, out) else null;
    }

    pub inline fn min(a: Vec4, b: Vec4) Vec4 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_min(c_a, c_b));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_min(&out, &c_a, &c_b);
        return bridge.convert(Vec4, out);
    }

    pub inline fn max(a: Vec4, b: Vec4) Vec4 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_max(c_a, c_b));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_max(&out, &c_a, &c_b);
        return bridge.convert(Vec4, out);
    }

    pub inline fn clamp(self: Vec4, low: Vec4, high: Vec4) Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        const c_low = bridge.convert(native.fxm_vec4, low);
        const c_high = bridge.convert(native.fxm_vec4, high);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_clamp(c_self, c_low, c_high));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_clamp(&out, &c_self, &c_low, &c_high);
        return bridge.convert(Vec4, out);
    }

    pub inline fn abs(self: Vec4) Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_abs(c_self));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_abs(&out, &c_self);
        return bridge.convert(Vec4, out);
    }

    pub inline fn floor(self: Vec4) Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_floor(c_self));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_floor(&out, &c_self);
        return bridge.convert(Vec4, out);
    }

    pub inline fn ceil(self: Vec4) Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_ceil(c_self));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_ceil(&out, &c_self);
        return bridge.convert(Vec4, out);
    }

    pub inline fn round(self: Vec4) Vec4 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_round(c_self));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_round(&out, &c_self);
        return bridge.convert(Vec4, out);
    }

    pub inline fn maxComp(self: Vec4) f32 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        const out = if (@inComptime()) native.m_vec4_max_comp(c_self) else native.fxm_vec4_max_comp(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn minComp(self: Vec4) f32 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        const out = if (@inComptime()) native.m_vec4_min_comp(c_self) else native.fxm_vec4_min_comp(&c_self);
        return bridge.convert(f32, out);
    }

    pub inline fn lerp(a: Vec4, b: Vec4, t: f32) Vec4 {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        if (@inComptime()) return bridge.convert(Vec4, native.m_vec4_lerp(c_a, c_b, bridge.convert(f32, t)));
        var out: native.fxm_vec4 = undefined;
        native.fxm_vec4_lerp(&out, &c_a, &c_b, bridge.convert(f32, t));
        return bridge.convert(Vec4, out);
    }

    pub inline fn eql(a: Vec4, b: Vec4) bool {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        const out = if (@inComptime()) native.m_vec4_eql(c_a, c_b) else native.fxm_vec4_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn approxEql(a: Vec4, b: Vec4) bool {
        const c_a = bridge.convert(native.fxm_vec4, a);
        const c_b = bridge.convert(native.fxm_vec4, b);
        const out = if (@inComptime()) native.m_vec4_approx_eql(c_a, c_b) else native.fxm_vec4_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn isFinite(self: Vec4) bool {
        const c_self = bridge.convert(native.fxm_vec4, self);
        const out = if (@inComptime()) native.m_vec4_is_finite(c_self) else native.fxm_vec4_is_finite(&c_self);
        return bridge.convert(bool, out);
    }

    pub inline fn xy(self: Vec4) Vec2 {
        return .{ .x = self.x, .y = self.y };
    }

    pub inline fn xyz(self: Vec4) Vec3 {
        return .{ .x = self.x, .y = self.y, .z = self.z };
    }

    pub fn perspectiveDivide(self: Vec4) ?Vec3 {
        const c_self = bridge.convert(native.fxm_vec4, self);
        var out: native.fxm_vec3 = undefined;
        const valid = if (@inComptime()) native.m_vec4_perspective_divide(&out, c_self) else native.fxm_vec4_perspective_divide(&out, &c_self);
        return if (valid != 0) bridge.convert(Vec3, out) else null;
    }

    pub fn format(self: Vec4, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("({d:.3}, {d:.3}, {d:.3}, {d:.3})", .{ self.x, self.y, self.z, self.w });
    }
};

pub inline fn vec2(x: f32, y: f32) Vec2 {
    return .{ .x = x, .y = y };
}

pub inline fn vec3(x: f32, y: f32, z: f32) Vec3 {
    return .{ .x = x, .y = y, .z = z };
}

pub inline fn vec4(x: f32, y: f32, z: f32, w: f32) Vec4 {
    return .{ .x = x, .y = y, .z = z, .w = w };
}
