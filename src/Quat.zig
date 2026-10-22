// SPDX-License-Identifier: BSL-1.0

//! A rotation, as four numbers.
//!
//! Three numbers are enough to name an orientation and every way of doing it
//! is broken somewhere: Euler angles lose a degree of freedom when two axes
//! line up, and there is no ordering of them that does not. A quaternion has
//! one number spare and no such place. It also composes with a multiply,
//! interpolates along the shortest arc between two orientations, and inverts
//! by negating three of its four fields.
//!
//! The cost is that you cannot read one. `(0, 0.707, 0, 0.707)` is a quarter
//! turn about +y, and nothing about those digits says so - which is what
//! `fromAxisAngle`, `fromEuler` and `format` are for.
//!
//! `w` is last, and defaults to one, so `.{}` is the rotation that does
//! nothing. Multiplication reads right to left, the same way matrices do:
//! `a.mul(b)` applies `b` first.
//!
//! Every rotation here is right-handed: positive angles turn anticlockwise
//! seen from the positive end of the axis, looking back at the origin. That is
//! a fact about the maths and not about a graphics API - the handedness a
//! projection argues about lives in `proj`, not here.

const std = @import("std");
const testing = std.testing;

const scalar = @import("scalar.zig");
const vec = @import("vec.zig");
const mat = @import("mat.zig");

const Vec3 = vec.Vec3;
const Vec4 = vec.Vec4;
const Mat3 = mat.Mat3;
const Mat4 = mat.Mat4;

const Quat = @This();

x: f32 = 0,
y: f32 = 0,
z: f32 = 0,
w: f32 = 1,

/// The rotation that does nothing.
pub const identity: Quat = .{ .x = 0, .y = 0, .z = 0, .w = 1 };

/// Below this, two orientations are close enough that `slerp` divides by
/// something too small to trust, and interpolates straight instead.
const slerp_threshold: f32 = 0.9995;

// -------------------------------------------------------------------------
// Making one
// -------------------------------------------------------------------------

pub inline fn init(x: f32, y: f32, z: f32, w: f32) Quat {
    return .{ .x = x, .y = y, .z = z, .w = w };
}

/// A turn of `radians` about `axis`, anticlockwise seen from the far end of
/// the axis. `axis` is normalised here, so it need not arrive that way; a
/// zero-length one gives `identity`, because it names no axis to turn about.
pub fn fromAxisAngle(rotation_axis: Vec3, radians: f32) Quat {
    const unit = rotation_axis.tryNorm() orelse return .identity;
    const half = radians * 0.5;
    const s = @sin(half);
    return .{ .x = unit.x * s, .y = unit.y * s, .z = unit.z * s, .w = @cos(half) };
}

/// Pitch about +x, yaw about +y, roll about +z, applied roll first, then
/// pitch, then yaw - which is to say `yaw * pitch * roll`, the order a camera
/// and a character controller both want.
///
/// This is the one place Euler angles belong: at the edge, where a person or
/// a file hands over three numbers. Compose and interpolate as quaternions,
/// and convert back only to show someone.
pub fn fromEuler(pitch: f32, yaw: f32, roll: f32) Quat {
    const y = fromAxisAngle(.unit_y, yaw);
    const p = fromAxisAngle(.unit_x, pitch);
    const r = fromAxisAngle(.unit_z, roll);
    return y.mul(p).mul(r);
}

/// The three angles back out, in the same order `fromEuler` takes them.
///
/// Where the pitch is a right angle the yaw and roll turn about the same axis
/// and only their sum is determined - the gimbal lock a quaternion does not
/// have but three angles always will. There the roll is reported as zero and
/// the whole turn is given to the yaw.
pub fn toEuler(self: Quat) struct { pitch: f32, yaw: f32, roll: f32 } {
    const m = self.toMat3();
    // Column-major: at(row, col).
    const m12 = m.at(1, 2);
    const sin_pitch = scalar.clamp(-m12, -1, 1);
    const pitch = std.math.asin(sin_pitch);

    // cos(pitch) near zero is gimbal lock: yaw and roll stop being separable.
    if (@abs(sin_pitch) > 0.99999) {
        return .{
            .pitch = pitch,
            .yaw = std.math.atan2(-m.at(2, 0), m.at(0, 0)),
            .roll = 0,
        };
    }
    return .{
        .pitch = pitch,
        .yaw = std.math.atan2(m.at(0, 2), m.at(2, 2)),
        .roll = std.math.atan2(m.at(1, 0), m.at(1, 1)),
    };
}

/// The shortest rotation taking one direction onto another.
///
/// Where they are exactly opposite there is a whole circle of half turns that
/// would do, and this picks one - see `Vec3.anyPerp`.
pub fn fromTo(from: Vec3, to: Vec3) Quat {
    const f = from.tryNorm() orelse return .identity;
    const t = to.tryNorm() orelse return .identity;
    const d = f.dot(t);

    if (d >= 1.0 - 1e-6) return .identity;
    if (d <= -1.0 + 1e-6) {
        // Opposite: a half turn about anything at right angles to both.
        return fromAxisAngle(f.anyPerp(), scalar.pi);
    }

    const c = f.cross(t);
    return (Quat{ .x = c.x, .y = c.y, .z = c.z, .w = 1 + d }).norm();
}

/// The rotation a matrix represents, by Shepperd's method: whichever of the
/// four components is largest is computed from the trace first, and the other
/// three follow from it. Taking the largest keeps the division away from zero.
///
/// The matrix must be a rotation - orthonormal, no scale and no reflection.
/// Anything else has no rotation to extract, and the answer will be nonsense
/// rather than an error.
pub fn fromMat3(m: Mat3) Quat {
    const m00 = m.at(0, 0);
    const m11 = m.at(1, 1);
    const m22 = m.at(2, 2);
    const trace = m00 + m11 + m22;

    if (trace > 0) {
        const s = @sqrt(trace + 1.0) * 2.0;
        return .{
            .x = (m.at(2, 1) - m.at(1, 2)) / s,
            .y = (m.at(0, 2) - m.at(2, 0)) / s,
            .z = (m.at(1, 0) - m.at(0, 1)) / s,
            .w = 0.25 * s,
        };
    }
    if (m00 > m11 and m00 > m22) {
        const s = @sqrt(1.0 + m00 - m11 - m22) * 2.0;
        return .{
            .x = 0.25 * s,
            .y = (m.at(0, 1) + m.at(1, 0)) / s,
            .z = (m.at(0, 2) + m.at(2, 0)) / s,
            .w = (m.at(2, 1) - m.at(1, 2)) / s,
        };
    }
    if (m11 > m22) {
        const s = @sqrt(1.0 + m11 - m00 - m22) * 2.0;
        return .{
            .x = (m.at(0, 1) + m.at(1, 0)) / s,
            .y = 0.25 * s,
            .z = (m.at(1, 2) + m.at(2, 1)) / s,
            .w = (m.at(0, 2) - m.at(2, 0)) / s,
        };
    }
    const s = @sqrt(1.0 + m22 - m00 - m11) * 2.0;
    return .{
        .x = (m.at(0, 2) + m.at(2, 0)) / s,
        .y = (m.at(1, 2) + m.at(2, 1)) / s,
        .z = 0.25 * s,
        .w = (m.at(1, 0) - m.at(0, 1)) / s,
    };
}

/// The rotation part of a 4x4, ignoring its translation and its bottom row.
pub fn fromMat4(m: Mat4) Quat {
    return fromMat3(m.mat3());
}

// -------------------------------------------------------------------------
// Composition
// -------------------------------------------------------------------------

/// Both rotations, `b` first. The same order a matrix product reads in, so
/// `a.mul(b).toMat4()` and `a.toMat4().mul(b.toMat4())` are the same thing.
pub fn mul(a: Quat, b: Quat) Quat {
    return .{
        .x = a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
        .y = a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
        .z = a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
        .w = a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z,
    };
}

/// The rotation applied to a vector.
///
/// Written as `v + 2w(u x v) + 2(u x (u x v))` rather than as `q v q*`, which
/// is the same answer for a third of the multiplies.
///
/// **The quaternion must be unit length**, which every rotation built here is.
/// That identity holds only on the unit sphere, so one that has drifted -
/// after a few thousand compositions - has to go through `norm` first, and one
/// that was deliberately scaled is not a rotation at all and has no meaning
/// here.
pub fn rotate(self: Quat, v: Vec3) Vec3 {
    const u: Vec3 = .{ .x = self.x, .y = self.y, .z = self.z };
    const t = u.cross(v).scale(2);
    return v.add(t.scale(self.w)).add(u.cross(t));
}

/// The other way round: as if the world turned instead of the thing. Exactly
/// `inverse().rotate(v)`, without building the inverse - and, like `rotate`,
/// for a unit quaternion.
pub fn unrotate(self: Quat, v: Vec3) Vec3 {
    return self.conj().rotate(v);
}

/// The rotation that undoes this one, for a quaternion of length one.
pub inline fn conj(self: Quat) Quat {
    return .{ .x = -self.x, .y = -self.y, .z = -self.z, .w = self.w };
}

/// The rotation that undoes this one, for any quaternion. On a unit
/// quaternion - which every rotation is - this is `conj` with a division that
/// costs something and changes nothing.
pub fn inverse(self: Quat) Quat {
    const d = self.lenSq();
    if (d == 0) return .identity;
    const inv = 1.0 / d;
    return .{ .x = -self.x * inv, .y = -self.y * inv, .z = -self.z * inv, .w = self.w * inv };
}

/// The turn from this orientation to that one: `to * this⁻¹`, the rotation
/// which, applied after this one, arrives at that one.
pub fn delta(from: Quat, to: Quat) Quat {
    return to.mul(from.inverse());
}

// -------------------------------------------------------------------------
// Length
// -------------------------------------------------------------------------

pub inline fn dot(a: Quat, b: Quat) f32 {
    return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
}

pub inline fn lenSq(self: Quat) f32 {
    return self.dot(self);
}

pub inline fn len(self: Quat) f32 {
    return @sqrt(self.lenSq());
}

/// Length one. Rotations drift off the unit sphere as they are composed, and
/// this is where they are put back; a zero one has no direction to keep and
/// comes back as `identity`.
pub fn norm(self: Quat) Quat {
    const l = self.len();
    if (l == 0) return .identity;
    const inv = 1.0 / l;
    return .{ .x = self.x * inv, .y = self.y * inv, .z = self.z * inv, .w = self.w * inv };
}

pub inline fn scale(self: Quat, s: f32) Quat {
    return .{ .x = self.x * s, .y = self.y * s, .z = self.z * s, .w = self.w * s };
}

pub inline fn add(a: Quat, b: Quat) Quat {
    return .{ .x = a.x + b.x, .y = a.y + b.y, .z = a.z + b.z, .w = a.w + b.w };
}

pub inline fn neg(self: Quat) Quat {
    return .{ .x = -self.x, .y = -self.y, .z = -self.z, .w = -self.w };
}

// -------------------------------------------------------------------------
// Interpolation
// -------------------------------------------------------------------------

/// Along the shortest arc, at a constant angular rate.
///
/// `q` and `-q` are the same orientation reached the two ways round, so the
/// sign of `b` is flipped where that shortens the trip - without it, half of
/// all interpolations take the long way. Close to the ends the arc is too
/// short to divide by and this falls through to `nlerp`, which is
/// indistinguishable there.
pub fn slerp(a: Quat, b: Quat, t: f32) Quat {
    var end = b;
    var cosine = a.dot(b);
    if (cosine < 0) {
        end = b.neg();
        cosine = -cosine;
    }

    if (cosine > slerp_threshold) return nlerpRaw(a, end, t);

    const theta = std.math.acos(scalar.clamp(cosine, -1, 1));
    const sin_theta = @sin(theta);
    const wa = @sin((1 - t) * theta) / sin_theta;
    const wb = @sin(t * theta) / sin_theta;
    return a.scale(wa).add(end.scale(wb)).norm();
}

/// Straight-line interpolation, put back on the unit sphere.
///
/// Follows the same arc as `slerp` but not at a constant rate: it hurries
/// through the middle. Cheaper, and for two orientations close together -
/// which is every pair of consecutive animation frames - the difference is not
/// visible.
pub fn nlerp(a: Quat, b: Quat, t: f32) Quat {
    const end = if (a.dot(b) < 0) b.neg() else b;
    return nlerpRaw(a, end, t);
}

/// `nlerp` with the shortest-arc choice already made by the caller.
fn nlerpRaw(a: Quat, b: Quat, t: f32) Quat {
    return (Quat{
        .x = scalar.lerp(a.x, b.x, t),
        .y = scalar.lerp(a.y, b.y, t),
        .z = scalar.lerp(a.z, b.z, t),
        .w = scalar.lerp(a.w, b.w, t),
    }).norm();
}

// -------------------------------------------------------------------------
// Reading one
// -------------------------------------------------------------------------

/// How far this turns, in radians, always in `[0, pi]`.
///
/// From `atan2` rather than `acos(w)`, which loses its precision at exactly
/// the small angles a frame of animation is made of.
pub fn angle(self: Quat) f32 {
    const v: Vec3 = .{ .x = self.x, .y = self.y, .z = self.z };
    return 2 * std.math.atan2(v.len(), @abs(self.w));
}

/// What it turns about, as a unit vector. A rotation of nothing has no axis,
/// and answers `unit_x` so that the result is still a direction.
pub fn axis(self: Quat) Vec3 {
    const v: Vec3 = .{ .x = self.x, .y = self.y, .z = self.z };
    const unit = v.tryNorm() orelse return .unit_x;
    // For w < 0 the same rotation is spelled with the axis reversed; report
    // the one that goes with the angle in [0, pi] that `angle` returns.
    return if (self.w < 0) unit.neg() else unit;
}

/// The angle between two orientations: how far one would have to turn to
/// become the other.
pub fn angleBetween(a: Quat, b: Quat) f32 {
    return a.delta(b).angle();
}

// -------------------------------------------------------------------------
// Matrices
// -------------------------------------------------------------------------

/// The 3x3 rotation matrix this quaternion is. See `Mat3.fromQuat`, which is
/// the same call under the name a matrix-shaped call site expects.
pub fn toMat3(self: Quat) Mat3 {
    return .fromQuat(self);
}

/// The same, as a 4x4 with no translation.
pub fn toMat4(self: Quat) Mat4 {
    return .fromQuat(self);
}

// -------------------------------------------------------------------------
// Comparison
// -------------------------------------------------------------------------

pub inline fn eql(a: Quat, b: Quat) bool {
    return a.x == b.x and a.y == b.y and a.z == b.z and a.w == b.w;
}

/// The same four numbers, near enough. Note that `q` and `-q` are the same
/// *rotation* but are not equal here - for that question, see
/// `sameRotation`.
pub fn approxEql(a: Quat, b: Quat) bool {
    return scalar.approx(a.x, b.x) and scalar.approx(a.y, b.y) and
        scalar.approx(a.z, b.z) and scalar.approx(a.w, b.w);
}

/// Do these two turn a vector to the same place? True for `q` and `-q`, which
/// are the same orientation written the two ways round.
pub fn sameRotation(a: Quat, b: Quat) bool {
    return scalar.approxEql(@abs(a.dot(b)), 1, 1e-4);
}

pub fn isFinite(self: Quat) bool {
    return std.math.isFinite(self.x) and std.math.isFinite(self.y) and
        std.math.isFinite(self.z) and std.math.isFinite(self.w);
}

// -------------------------------------------------------------------------
// Conversion
// -------------------------------------------------------------------------

pub inline fn vec4(self: Quat) Vec4 {
    return .{ .x = self.x, .y = self.y, .z = self.z, .w = self.w };
}

pub inline fn fromVec4(v: Vec4) Quat {
    return .{ .x = v.x, .y = v.y, .z = v.z, .w = v.w };
}

pub inline fn array(self: Quat) [4]f32 {
    return .{ self.x, self.y, self.z, self.w };
}

pub inline fn fromArray(a: [4]f32) Quat {
    return .{ .x = a[0], .y = a[1], .z = a[2], .w = a[3] };
}

/// Printed as the turn it is, rather than as its four components - because
/// `28.6 deg about (0.000, 1.000, 0.000)` is a thing a person can check, and
/// `(0, 0.247, 0, 0.969)` is not.
pub fn format(self: Quat, w: *std.Io.Writer) std.Io.Writer.Error!void {
    const a = self.angle();
    if (a < 1e-6) {
        try w.writeAll("no rotation");
        return;
    }
    try w.print("{d:.1} deg about {f}", .{ scalar.degrees(a), self.axis() });
}

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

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
