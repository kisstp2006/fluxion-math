// SPDX-License-Identifier: BSL-1.0

//! Vectors of two, three and four `f32`, as values with named fields.
//!
//! Each one is an `extern struct`, so the layout is the one C fixes and the
//! one a GPU expects: `Vec3` is twelve bytes with nothing between them, `Vec4`
//! is sixteen. An array of these goes into a vertex buffer or a uniform block
//! with a `memcpy` and no repacking, which is the whole reason not to hide the
//! fields behind accessors.
//!
//! **Where the work is.** Every method is a call into `Code/Foundation/Math/fluxion_math.h`,
//! whose functions are inline C written lane by lane; translated, they inline
//! here like Zig, and the optimiser packs the lanes into SSE or NEON where that
//! pays. `simd` and `fromSimd` remain for code of its own that wants `@Vector`.
//!
//! `Vec3` is three lanes wide, not four. A padded fourth lane would make some
//! operations cheaper and every `@sizeOf` a lie, and the buffer layout is
//! worth more than the shuffle.

const std = @import("std");
const native = @import("native.zig");
const fxc = native.c;
const fxCall = native.fxCall;
const fxAs = native.fxAs;
const testing = std.testing;

const scalar = @import("scalar.zig");

// -------------------------------------------------------------------------
// Vec2
// -------------------------------------------------------------------------

pub const Vec2 = extern struct {
    x: f32 = 0,
    y: f32 = 0,

    /// The lane type the arithmetic goes through.
    pub const Simd = @Vector(2, f32);

    pub const zero: Vec2 = .{ .x = 0, .y = 0 };
    pub const one: Vec2 = .{ .x = 1, .y = 1 };
    pub const unit_x: Vec2 = .{ .x = 1, .y = 0 };
    pub const unit_y: Vec2 = .{ .x = 0, .y = 1 };

    pub inline fn init(x: f32, y: f32) Vec2 {
        return .{ .x = x, .y = y };
    }

    /// The same number in every lane.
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

    // -- arithmetic --

    pub inline fn add(a: Vec2, b: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_add, .{ a, b }));
    }

    pub inline fn sub(a: Vec2, b: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_sub, .{ a, b }));
    }

    /// Component-wise. For the scalar kind, see `scale`.
    pub inline fn mul(a: Vec2, b: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_mul, .{ a, b }));
    }

    pub inline fn div(a: Vec2, b: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_div, .{ a, b }));
    }

    pub inline fn scale(self: Vec2, s: f32) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_scale, .{ self, s }));
    }

    pub inline fn neg(self: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_neg, .{self}));
    }

    /// `a + b * s`, in one call because it is the shape every integrator has.
    pub inline fn mulAdd(a: Vec2, b: Vec2, s: f32) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_mul_add, .{ a, b, s }));
    }

    // -- reductions --

    pub inline fn dot(a: Vec2, b: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_dot, .{ a, b });
    }

    /// The z of the 3D cross product these two would have. Positive when `b`
    /// is anticlockwise of `a`, which is how a 2D game decides which way to
    /// turn.
    pub inline fn crossZ(a: Vec2, b: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_cross_z, .{ a, b });
    }

    /// Rotated a quarter turn anticlockwise. The 2D stand-in for a normal.
    pub inline fn perp(self: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_perp, .{self}));
    }

    pub inline fn lenSq(self: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_len_sq, .{self});
    }

    pub inline fn len(self: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_len, .{self});
    }

    pub inline fn distSq(a: Vec2, b: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_dist_sq, .{ a, b });
    }

    pub inline fn dist(a: Vec2, b: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_dist, .{ a, b });
    }

    /// Length one, in the same direction. A zero-length vector has no
    /// direction to keep, and comes back as `zero` rather than as NaN.
    pub inline fn norm(self: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_norm, .{self}));
    }

    /// The same, but says so instead of choosing for you.
    pub inline fn tryNorm(self: Vec2) ?Vec2 {
        var out: Vec2 = undefined;
        if (!fxCall(fxc.fx_math_vec2_try_norm, .{ self, &out })) return null;
        return out;
    }

    /// Length one where it has a direction, and shortened where it is longer
    /// than `max_len`. A velocity cap, in one call.
    pub fn clampLen(self: Vec2, max_len: f32) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_clamp_len, .{ self, max_len }));
    }

    // -- component-wise --

    pub inline fn min(a: Vec2, b: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_min, .{ a, b }));
    }

    pub inline fn max(a: Vec2, b: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_max, .{ a, b }));
    }

    pub inline fn clamp(self: Vec2, low: Vec2, high: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_clamp, .{ self, low, high }));
    }

    pub inline fn abs(self: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_abs, .{self}));
    }

    pub inline fn floor(self: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_floor, .{self}));
    }

    pub inline fn ceil(self: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_ceil, .{self}));
    }

    pub inline fn round(self: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_round, .{self}));
    }

    /// The largest component. `minComp` is its mirror.
    pub inline fn maxComp(self: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_max_comp, .{self});
    }

    pub inline fn minComp(self: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_min_comp, .{self});
    }

    pub inline fn lerp(a: Vec2, b: Vec2, t: f32) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_lerp, .{ a, b, t }));
    }

    // -- geometry --

    /// `self` bounced off a surface with the given unit normal.
    pub inline fn reflect(self: Vec2, normal: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_reflect, .{ self, normal }));
    }

    /// The part of `self` that lies along `onto`.
    pub fn project(self: Vec2, onto: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_project, .{ self, onto }));
    }

    /// The rest of it: `self - project(self, from)`, perpendicular to `from`.
    pub inline fn reject(self: Vec2, from: Vec2) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_reject, .{ self, from }));
    }

    /// The angle from `self` to `b`, in radians, always in `[0, pi]`.
    pub fn angleBetween(self: Vec2, b: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_angle_between, .{ self, b });
    }

    /// The direction `self` points, in radians, measured from +x
    /// anticlockwise. The inverse of `fromAngle`.
    pub inline fn angle(self: Vec2) f32 {
        return fxCall(fxc.fx_math_vec2_angle, .{self});
    }

    /// A unit vector pointing `radians` anticlockwise from +x.
    pub inline fn fromAngle(radians: f32) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_from_angle, .{radians}));
    }

    /// Turned anticlockwise about the origin.
    pub fn rotate(self: Vec2, radians: f32) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_rotate, .{ self, radians }));
    }

    /// `self` moved towards `target` by at most `max_delta`, arriving exactly.
    pub fn moveTowards(self: Vec2, target: Vec2, max_delta: f32) Vec2 {
        return fxAs(Vec2, fxCall(fxc.fx_math_vec2_move_towards, .{ self, target, max_delta }));
    }

    // -- comparison --

    pub inline fn eql(a: Vec2, b: Vec2) bool {
        return fxCall(fxc.fx_math_vec2_eql, .{ a, b });
    }

    pub fn approxEql(a: Vec2, b: Vec2) bool {
        return fxCall(fxc.fx_math_vec2_approx_eql, .{ a, b });
    }

    pub fn isFinite(self: Vec2) bool {
        return fxCall(fxc.fx_math_vec2_is_finite, .{self});
    }

    // -- widening --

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

// -------------------------------------------------------------------------
// Vec3
// -------------------------------------------------------------------------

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

    // -- arithmetic --

    pub inline fn add(a: Vec3, b: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_add, .{ a, b }));
    }

    pub inline fn sub(a: Vec3, b: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_sub, .{ a, b }));
    }

    /// Component-wise. For the scalar kind, see `scale`.
    pub inline fn mul(a: Vec3, b: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_mul, .{ a, b }));
    }

    pub inline fn div(a: Vec3, b: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_div, .{ a, b }));
    }

    pub inline fn scale(self: Vec3, s: f32) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_scale, .{ self, s }));
    }

    pub inline fn neg(self: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_neg, .{self}));
    }

    /// `a + b * s`, in one call because it is the shape every integrator has.
    pub inline fn mulAdd(a: Vec3, b: Vec3, s: f32) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_mul_add, .{ a, b, s }));
    }

    // -- reductions --

    pub inline fn dot(a: Vec3, b: Vec3) f32 {
        return fxCall(fxc.fx_math_vec3_dot, .{ a, b });
    }

    /// The vector perpendicular to both, by the right-hand rule.
    pub inline fn cross(a: Vec3, b: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_cross, .{ a, b }));
    }

    pub inline fn lenSq(self: Vec3) f32 {
        return fxCall(fxc.fx_math_vec3_len_sq, .{self});
    }

    pub inline fn len(self: Vec3) f32 {
        return fxCall(fxc.fx_math_vec3_len, .{self});
    }

    pub inline fn distSq(a: Vec3, b: Vec3) f32 {
        return fxCall(fxc.fx_math_vec3_dist_sq, .{ a, b });
    }

    pub inline fn dist(a: Vec3, b: Vec3) f32 {
        return fxCall(fxc.fx_math_vec3_dist, .{ a, b });
    }

    /// Length one, in the same direction. A zero-length vector has no
    /// direction to keep, and comes back as `zero` rather than as NaN.
    pub inline fn norm(self: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_norm, .{self}));
    }

    /// The same, but says so instead of choosing for you.
    pub inline fn tryNorm(self: Vec3) ?Vec3 {
        var out: Vec3 = undefined;
        if (!fxCall(fxc.fx_math_vec3_try_norm, .{ self, &out })) return null;
        return out;
    }

    pub fn clampLen(self: Vec3, max_len: f32) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_clamp_len, .{ self, max_len }));
    }

    // -- component-wise --

    pub inline fn min(a: Vec3, b: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_min, .{ a, b }));
    }

    pub inline fn max(a: Vec3, b: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_max, .{ a, b }));
    }

    pub inline fn clamp(self: Vec3, low: Vec3, high: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_clamp, .{ self, low, high }));
    }

    pub inline fn abs(self: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_abs, .{self}));
    }

    pub inline fn floor(self: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_floor, .{self}));
    }

    pub inline fn ceil(self: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_ceil, .{self}));
    }

    pub inline fn round(self: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_round, .{self}));
    }

    pub inline fn maxComp(self: Vec3) f32 {
        return fxCall(fxc.fx_math_vec3_max_comp, .{self});
    }

    pub inline fn minComp(self: Vec3) f32 {
        return fxCall(fxc.fx_math_vec3_min_comp, .{self});
    }

    pub inline fn lerp(a: Vec3, b: Vec3, t: f32) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_lerp, .{ a, b, t }));
    }

    // -- geometry --

    /// `self` bounced off a surface with the given unit normal.
    pub inline fn reflect(self: Vec3, normal: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_reflect, .{ self, normal }));
    }

    /// The part of `self` that lies along `onto`.
    pub fn project(self: Vec3, onto: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_project, .{ self, onto }));
    }

    /// The rest of it: perpendicular to `from`.
    pub inline fn reject(self: Vec3, from: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_reject, .{ self, from }));
    }

    pub fn angleBetween(self: Vec3, b: Vec3) f32 {
        return fxCall(fxc.fx_math_vec3_angle_between, .{ self, b });
    }

    pub fn moveTowards(self: Vec3, target: Vec3, max_delta: f32) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_move_towards, .{ self, target, max_delta }));
    }

    /// Any unit vector at right angles to this one.
    ///
    /// There is a circle of them and this picks one, by crossing with
    /// whichever axis this vector is least aligned with - so the result is
    /// never the zero vector, which is what the obvious `cross(self, up)`
    /// gives when `self` happens to be `up`.
    pub fn anyPerp(self: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_vec3_any_perp, .{self}));
    }

    // -- comparison --

    pub inline fn eql(a: Vec3, b: Vec3) bool {
        return fxCall(fxc.fx_math_vec3_eql, .{ a, b });
    }

    pub fn approxEql(a: Vec3, b: Vec3) bool {
        return fxCall(fxc.fx_math_vec3_approx_eql, .{ a, b });
    }

    pub fn isFinite(self: Vec3) bool {
        return fxCall(fxc.fx_math_vec3_is_finite, .{self});
    }

    // -- narrowing and widening --

    pub inline fn xy(self: Vec3) Vec2 {
        return .{ .x = self.x, .y = self.y };
    }

    pub inline fn vec4(self: Vec3, w: f32) Vec4 {
        return .{ .x = self.x, .y = self.y, .z = self.z, .w = w };
    }

    /// As a point: `w` is one, so a translation applies to it.
    pub inline fn point(self: Vec3) Vec4 {
        return self.vec4(1);
    }

    /// As a direction: `w` is zero, so a translation does not.
    pub inline fn direction(self: Vec3) Vec4 {
        return self.vec4(0);
    }

    pub fn format(self: Vec3, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("({d:.3}, {d:.3}, {d:.3})", .{ self.x, self.y, self.z });
    }
};

// -------------------------------------------------------------------------
// Vec4
// -------------------------------------------------------------------------

pub const Vec4 = extern struct {
    x: f32 = 0,
    y: f32 = 0,
    z: f32 = 0,
    w: f32 = 0,

    /// Four lanes: one SSE or NEON register, and the only width where the
    /// element-wise operations map to exactly one instruction each.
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

    // -- arithmetic --

    pub inline fn add(a: Vec4, b: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_add, .{ a, b }));
    }

    pub inline fn sub(a: Vec4, b: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_sub, .{ a, b }));
    }

    pub inline fn mul(a: Vec4, b: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_mul, .{ a, b }));
    }

    pub inline fn div(a: Vec4, b: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_div, .{ a, b }));
    }

    pub inline fn scale(self: Vec4, s: f32) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_scale, .{ self, s }));
    }

    pub inline fn neg(self: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_neg, .{self}));
    }

    pub inline fn mulAdd(a: Vec4, b: Vec4, s: f32) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_mul_add, .{ a, b, s }));
    }

    // -- reductions --

    pub inline fn dot(a: Vec4, b: Vec4) f32 {
        return fxCall(fxc.fx_math_vec4_dot, .{ a, b });
    }

    pub inline fn lenSq(self: Vec4) f32 {
        return fxCall(fxc.fx_math_vec4_len_sq, .{self});
    }

    pub inline fn len(self: Vec4) f32 {
        return fxCall(fxc.fx_math_vec4_len, .{self});
    }

    pub inline fn distSq(a: Vec4, b: Vec4) f32 {
        return fxCall(fxc.fx_math_vec4_dist_sq, .{ a, b });
    }

    pub inline fn dist(a: Vec4, b: Vec4) f32 {
        return fxCall(fxc.fx_math_vec4_dist, .{ a, b });
    }

    pub inline fn norm(self: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_norm, .{self}));
    }

    pub inline fn tryNorm(self: Vec4) ?Vec4 {
        var out: Vec4 = undefined;
        if (!fxCall(fxc.fx_math_vec4_try_norm, .{ self, &out })) return null;
        return out;
    }

    // -- component-wise --

    pub inline fn min(a: Vec4, b: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_min, .{ a, b }));
    }

    pub inline fn max(a: Vec4, b: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_max, .{ a, b }));
    }

    pub inline fn clamp(self: Vec4, low: Vec4, high: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_clamp, .{ self, low, high }));
    }

    pub inline fn abs(self: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_abs, .{self}));
    }

    pub inline fn floor(self: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_floor, .{self}));
    }

    pub inline fn ceil(self: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_ceil, .{self}));
    }

    pub inline fn round(self: Vec4) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_round, .{self}));
    }

    pub inline fn maxComp(self: Vec4) f32 {
        return fxCall(fxc.fx_math_vec4_max_comp, .{self});
    }

    pub inline fn minComp(self: Vec4) f32 {
        return fxCall(fxc.fx_math_vec4_min_comp, .{self});
    }

    pub inline fn lerp(a: Vec4, b: Vec4, t: f32) Vec4 {
        return fxAs(Vec4, fxCall(fxc.fx_math_vec4_lerp, .{ a, b, t }));
    }

    // -- comparison --

    pub inline fn eql(a: Vec4, b: Vec4) bool {
        return fxCall(fxc.fx_math_vec4_eql, .{ a, b });
    }

    pub fn approxEql(a: Vec4, b: Vec4) bool {
        return fxCall(fxc.fx_math_vec4_approx_eql, .{ a, b });
    }

    pub fn isFinite(self: Vec4) bool {
        return fxCall(fxc.fx_math_vec4_is_finite, .{self});
    }

    // -- narrowing --

    pub inline fn xy(self: Vec4) Vec2 {
        return .{ .x = self.x, .y = self.y };
    }

    pub inline fn xyz(self: Vec4) Vec3 {
        return .{ .x = self.x, .y = self.y, .z = self.z };
    }

    /// The point this represents, divided through by `w`.
    ///
    /// This is the step between clip space and normalised device coordinates,
    /// and the reason a projected vertex has a `w` at all. A `w` of zero is a
    /// point at infinity - a direction - and has no position to divide to.
    pub fn perspectiveDivide(self: Vec4) ?Vec3 {
        var out: Vec3 = undefined;
        if (!fxCall(fxc.fx_math_vec4_perspective_divide, .{ self, &out })) return null;
        return out;
    }

    pub fn format(self: Vec4, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("({d:.3}, {d:.3}, {d:.3}, {d:.3})", .{ self.x, self.y, self.z, self.w });
    }
};

// -------------------------------------------------------------------------
// Shorthands
// -------------------------------------------------------------------------

pub inline fn vec2(x: f32, y: f32) Vec2 {
    return .{ .x = x, .y = y };
}

pub inline fn vec3(x: f32, y: f32, z: f32) Vec3 {
    return .{ .x = x, .y = y, .z = z };
}

pub inline fn vec4(x: f32, y: f32, z: f32, w: f32) Vec4 {
    return .{ .x = x, .y = y, .z = z, .w = w };
}

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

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
