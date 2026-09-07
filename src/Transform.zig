// SPDX-License-Identifier: CC0-1.0

//! Where a thing is, which way it faces, and how big it is.
//!
//! Three fields rather than a matrix, because a matrix is the wrong thing to
//! keep. You cannot blend two matrices - halfway between them is a shear -
//! you cannot ask one which way it is facing without pulling it apart, and
//! sixteen floats is twice what these ten need. A `Transform` interpolates,
//! reads back, composes, and turns into a matrix at the last moment, which is
//! when a matrix is actually wanted.
//!
//! The order is fixed and is the only order that does not shear: **scale,
//! then rotate, then translate**. `toMat4` builds exactly that, and
//! `Mat4.fromTrs` is the same matrix.
//!
//! **Non-uniform scale is where this stops being exact.** Two transforms
//! composed give a third, and for a uniform scale that third is exactly their
//! product. For a non-uniform one it is not: scaling along one axis and then
//! turning is a shear, and a shear is not a scale, a rotation and a position.
//! `mul` and `inverse` say so where they are defined, and `toMat4().mul(...)`
//! is the way out when the general answer is needed. This is not a shortcut
//! this library took - it is what glTF, Unity and every scene graph do,
//! because the alternative is storing a matrix and losing everything above.

const std = @import("std");
const testing = std.testing;

const scalar = @import("scalar.zig");
const vec = @import("vec.zig");
const mat = @import("mat.zig");
const Quat = @import("Quat.zig");

const Vec3 = vec.Vec3;
const Mat3 = mat.Mat3;
const Mat4 = mat.Mat4;

const Transform = @This();

translation: Vec3 = .zero,
rotation: Quat = .identity,
scale: Vec3 = .one,

/// At the origin, facing along the axes, life size.
pub const identity: Transform = .{};

// -------------------------------------------------------------------------
// Making one
// -------------------------------------------------------------------------

pub inline fn init(translation: Vec3, rotation: Quat, s: Vec3) Transform {
    return .{ .translation = translation, .rotation = rotation, .scale = s };
}

pub inline fn fromTranslation(t: Vec3) Transform {
    return .{ .translation = t };
}

pub inline fn fromRotation(r: Quat) Transform {
    return .{ .rotation = r };
}

pub inline fn fromScale(s: Vec3) Transform {
    return .{ .scale = s };
}

/// The same scale on every axis, which is the only kind that composes
/// exactly. See the note at the top.
pub inline fn fromUniformScale(s: f32) Transform {
    return .{ .scale = .splat(s) };
}

/// Take a matrix apart into the three fields.
///
/// Exact for a matrix that was built out of a translation, a rotation and a
/// scale - which is to say, for one this library made. A matrix carrying a
/// shear has no such decomposition, and what comes back will be the nearest
/// thing to one rather than an error.
///
/// A negative determinant means the matrix mirrors as well as turns, and a
/// rotation cannot mirror. The sign is put on the x scale, which is a choice:
/// any one of the three axes would do, and there is no way to tell from the
/// matrix which one was meant.
pub fn fromMat4(m: Mat4) Transform {
    var basis = m.mat3();
    var s: Vec3 = .init(
        basis.cols[0].len(),
        basis.cols[1].len(),
        basis.cols[2].len(),
    );

    if (basis.det() < 0) {
        s.x = -s.x;
        basis.cols[0] = basis.cols[0].neg();
    }

    // Divide the scale out to leave a rotation. A zero axis has no direction
    // to recover, and the column is left as the axis it should have been.
    const axes = [_]Vec3{ .unit_x, .unit_y, .unit_z };
    const lengths = [_]f32{ @abs(s.x), @abs(s.y), @abs(s.z) };
    inline for (0..3) |i| {
        basis.cols[i] = if (lengths[i] == 0)
            axes[i]
        else
            basis.cols[i].scale(1.0 / lengths[i]);
    }

    return .{
        .translation = m.translation(),
        .rotation = Quat.fromMat3(basis).norm(),
        .scale = s,
    };
}

// -------------------------------------------------------------------------
// Using one
// -------------------------------------------------------------------------

/// Scale, then rotate, then translate - as one matrix.
pub fn toMat4(self: Transform) Mat4 {
    return .fromTrs(self.translation, self.rotation, self.scale);
}

/// The rotation and scale without the translation.
pub fn toMat3(self: Transform) Mat3 {
    const r = Mat3.fromQuat(self.rotation);
    return .{ .cols = .{
        r.cols[0].scale(self.scale.x),
        r.cols[1].scale(self.scale.y),
        r.cols[2].scale(self.scale.z),
    } };
}

/// A point, moved into this transform's space. The same as
/// `toMat4().mulPoint(p)`, without building the matrix.
pub inline fn apply(self: Transform, p: Vec3) Vec3 {
    return self.rotation.rotate(p.mul(self.scale)).add(self.translation);
}

/// A direction: scaled and turned, but not moved.
pub inline fn applyDir(self: Transform, d: Vec3) Vec3 {
    return self.rotation.rotate(d.mul(self.scale));
}

/// The other way: a point in this transform's space, back out into the one
/// it sits in. Exact for any scale, including a non-uniform one, because it
/// undoes the three steps in turn rather than composing a transform.
pub fn applyInverse(self: Transform, p: Vec3) Vec3 {
    const local = self.rotation.unrotate(p.sub(self.translation));
    return .init(
        if (self.scale.x == 0) 0 else local.x / self.scale.x,
        if (self.scale.y == 0) 0 else local.y / self.scale.y,
        if (self.scale.z == 0) 0 else local.z / self.scale.z,
    );
}

// -------------------------------------------------------------------------
// Composition
// -------------------------------------------------------------------------

/// Both transforms, `b` first - the same order `Mat4.mul` reads in, so a
/// child's world transform is `parent.mul(child)`.
///
/// Exact where `a`'s scale is uniform. Where it is not, the true composition
/// carries a shear that a `Transform` has nowhere to keep, and this is the
/// nearest transform to it. For the general answer, multiply the matrices.
pub fn mul(a: Transform, b: Transform) Transform {
    return .{
        .translation = a.apply(b.translation),
        .rotation = a.rotation.mul(b.rotation),
        .scale = a.scale.mul(b.scale),
    };
}

/// The transform that undoes this one.
///
/// Exact for a uniform scale. For a non-uniform one it is the nearest
/// transform to the inverse, for the same reason `mul` is - though
/// `applyInverse` is exact whatever the scale, and is what to use to move one
/// point back.
pub fn inverse(self: Transform) Transform {
    const inv_rotation = self.rotation.conj();
    const inv_scale: Vec3 = .init(
        if (self.scale.x == 0) 0 else 1.0 / self.scale.x,
        if (self.scale.y == 0) 0 else 1.0 / self.scale.y,
        if (self.scale.z == 0) 0 else 1.0 / self.scale.z,
    );
    return .{
        .translation = inv_rotation.rotate(self.translation.neg()).mul(inv_scale),
        .rotation = inv_rotation,
        .scale = inv_scale,
    };
}

/// This transform expressed relative to another: the transform which, applied
/// after `parent`, gives this one back. What a scene graph does when a thing
/// changes parent and must not appear to move.
pub fn relativeTo(self: Transform, parent: Transform) Transform {
    return parent.inverse().mul(self);
}

// -------------------------------------------------------------------------
// Moving one
// -------------------------------------------------------------------------

/// Moved by `delta`, in the space this transform sits in.
pub inline fn translated(self: Transform, delta: Vec3) Transform {
    var out = self;
    out.translation = self.translation.add(delta);
    return out;
}

/// Moved by `delta`, in its own space - so "forward" means the way it is
/// actually facing.
pub fn movedLocally(self: Transform, delta: Vec3) Transform {
    var out = self;
    out.translation = self.translation.add(self.rotation.rotate(delta.mul(self.scale)));
    return out;
}

/// Turned by `q`, about its own origin.
pub inline fn rotated(self: Transform, q: Quat) Transform {
    var out = self;
    out.rotation = q.mul(self.rotation);
    return out;
}

/// Scaled, on top of whatever scale it already had.
pub inline fn scaledBy(self: Transform, s: Vec3) Transform {
    var out = self;
    out.scale = self.scale.mul(s);
    return out;
}

// -------------------------------------------------------------------------
// Reading one
// -------------------------------------------------------------------------

/// Which way this transform's own `+x` points, in the space it sits in.
pub inline fn right(self: Transform) Vec3 {
    return self.rotation.rotate(.unit_x);
}

/// Its own `+y`.
pub inline fn up(self: Transform) Vec3 {
    return self.rotation.rotate(.unit_y);
}

/// Its own `-z`, which is forward in a right-handed world - the convention
/// glTF, Blender and this library's `proj` default all use. In a left-handed
/// one, forward is `back()`.
pub inline fn forward(self: Transform) Vec3 {
    return self.rotation.rotate(.init(0, 0, -1));
}

/// Its own `+z`.
pub inline fn back(self: Transform) Vec3 {
    return self.rotation.rotate(.unit_z);
}

/// Turned to face `target`, keeping its position and scale.
///
/// `up` is a hint: only the part of it across the view direction is used. A
/// target in the same place as the transform leaves the rotation alone,
/// because there is no direction to face.
pub fn facing(self: Transform, target: Vec3, up_hint: Vec3) Transform {
    const dir = target.sub(self.translation).tryNorm() orelse return self;
    // Build the basis a right-handed camera would have and read the rotation
    // off it: -z along the view direction.
    const f = dir.neg();
    const s = up_hint.cross(f).tryNorm() orelse f.anyPerp();
    const u = f.cross(s);

    var out = self;
    out.rotation = Quat.fromMat3(.fromCols(s, u, f)).norm();
    return out;
}

// -------------------------------------------------------------------------
// Interpolation
// -------------------------------------------------------------------------

/// Between two transforms: straight for the position and the scale, along the
/// shortest arc for the rotation.
///
/// This is the whole reason not to store a matrix. Halfway between two
/// matrices is a shear; halfway between two transforms is a pose.
pub fn lerp(a: Transform, b: Transform, t: f32) Transform {
    return .{
        .translation = Vec3.lerp(a.translation, b.translation, t),
        .rotation = Quat.slerp(a.rotation, b.rotation, t),
        .scale = Vec3.lerp(a.scale, b.scale, t),
    };
}

/// The cheaper interpolation: `nlerp` for the rotation rather than `slerp`.
/// For two poses one animation frame apart, which is every pose an animation
/// system blends, the difference cannot be seen.
pub fn lerpFast(a: Transform, b: Transform, t: f32) Transform {
    return .{
        .translation = Vec3.lerp(a.translation, b.translation, t),
        .rotation = Quat.nlerp(a.rotation, b.rotation, t),
        .scale = Vec3.lerp(a.scale, b.scale, t),
    };
}

// -------------------------------------------------------------------------
// Comparison
// -------------------------------------------------------------------------

pub fn eql(a: Transform, b: Transform) bool {
    return a.translation.eql(b.translation) and a.rotation.eql(b.rotation) and
        a.scale.eql(b.scale);
}

pub fn approxEql(a: Transform, b: Transform) bool {
    return a.translation.approxEql(b.translation) and
        a.rotation.sameRotation(b.rotation) and
        a.scale.approxEql(b.scale);
}

pub fn isFinite(self: Transform) bool {
    return self.translation.isFinite() and self.rotation.isFinite() and
        self.scale.isFinite();
}

/// Is the scale the same on all three axes? The question `mul` and `inverse`
/// are exact under.
pub fn hasUniformScale(self: Transform) bool {
    return scalar.approx(self.scale.x, self.scale.y) and
        scalar.approx(self.scale.y, self.scale.z);
}

pub fn format(self: Transform, w: *std.Io.Writer) std.Io.Writer.Error!void {
    try w.print("at {f}, {f}", .{ self.translation, self.rotation });
    if (!self.scale.approxEql(.one)) try w.print(", scaled {f}", .{self.scale});
}

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

const sample: Transform = .init(
    .init(3, -4, 5),
    .fromEuler(0.4, -1.1, 0.7),
    .splat(2),
);

test "the default is the transform that does nothing" {
    try testing.expect(Transform.eql(.{}, .identity));
    try testing.expect(identity.apply(.init(1, 2, 3)).approxEql(.init(1, 2, 3)));
    try testing.expect(identity.toMat4().approxEql(.identity));
    try testing.expect(identity.hasUniformScale());
}

test "apply is the matrix, without the matrix" {
    const cases = [_]Transform{
        .identity,
        .fromTranslation(.init(1, 2, 3)),
        .fromRotation(.fromEuler(0.3, 1.2, -0.5)),
        .fromScale(.init(2, 3, 4)),
        sample,
        .init(.init(-7, 0.5, 2), .fromAxisAngle(.init(1, 1, 1), 2.2), .init(0.5, 2, -1)),
    };
    const points = [_]Vec3{ .zero, .unit_x, .init(1, 2, 3), .init(-5, 0.25, 8) };

    for (cases) |t| {
        const m = t.toMat4();
        for (points) |p| {
            try testing.expect(t.apply(p).approxEql(m.mulPoint(p)));
            try testing.expect(t.applyDir(p).approxEql(m.mulDir(p)));
        }
        try testing.expect(t.toMat3().approxEql(m.mat3()));
    }
}

test "scale, then rotate, then translate - in that order" {
    // A quarter turn about +z, a scale of two, and a move down +x.
    const t: Transform = .init(
        .init(10, 0, 0),
        .fromAxisAngle(.unit_z, scalar.pi / 2.0),
        .splat(2),
    );
    // +x is doubled to (2,0,0), turned onto (0,2,0), then moved to (10,2,0).
    try testing.expect(t.apply(.unit_x).approxEql(.init(10, 2, 0)));
    // The origin is unaffected by scale and rotation, and lands on the
    // translation.
    try testing.expect(t.apply(.zero).approxEql(.init(10, 0, 0)));
}

test "applyInverse undoes apply, whatever the scale" {
    const cases = [_]Transform{
        sample,
        .init(.init(1, 2, 3), .fromEuler(0.1, 0.2, 0.3), .init(2, 5, 0.25)),
        .init(.zero, .identity, .init(-1, 2, 3)),
    };
    for (cases) |t| {
        for ([_]Vec3{ .zero, .init(1, 2, 3), .init(-9, 4, 0.5) }) |p| {
            try testing.expect(t.applyInverse(t.apply(p)).approxEql(p));
        }
    }
    // A flattened axis has nothing to come back to, and answers zero there
    // rather than a NaN.
    const flat: Transform = .fromScale(.init(1, 0, 1));
    try testing.expect(flat.applyInverse(.init(3, 9, 4)).isFinite());
}

test "composition matches the matrices, for a uniform scale" {
    const parent: Transform = .init(.init(1, 2, 3), .fromEuler(0.3, 0.9, -0.2), .splat(2));
    const child: Transform = .init(.init(-1, 0.5, 4), .fromEuler(-0.8, 0.1, 1.4), .splat(3));

    const composed = parent.mul(child);
    try testing.expect(composed.toMat4().approxEql(parent.toMat4().mul(child.toMat4())));

    // Which is "the child's local space, seen from outside".
    for ([_]Vec3{ .zero, .unit_y, .init(2, -3, 1) }) |p| {
        try testing.expect(composed.apply(p).approxEql(parent.apply(child.apply(p))));
    }

    // And it is associative, like the matrices it stands for.
    const third: Transform = .init(.init(0, 1, 0), .fromAxisAngle(.unit_x, 0.6), .splat(0.5));
    try testing.expect(parent.mul(child).mul(third)
        .approxEql(parent.mul(child.mul(third))));
}

test "inverse is exact for a uniform scale" {
    const cases = [_]Transform{
        .identity,
        .fromTranslation(.init(4, -2, 7)),
        .fromRotation(.fromEuler(0.7, -1.3, 0.2)),
        .fromUniformScale(3),
        sample,
    };
    for (cases) |t| {
        try testing.expect(t.mul(t.inverse()).approxEql(.identity));
        try testing.expect(t.inverse().mul(t).approxEql(.identity));
        try testing.expect(t.inverse().toMat4().approxEql(t.toMat4().inverse().?));
    }
    // A zero scale has no inverse to give, and says zero rather than infinity.
    try testing.expect(Transform.fromScale(.zero).inverse().isFinite());
}

test "a non-uniform scale is where composition stops being exact" {
    const squashed: Transform = .init(.zero, .fromAxisAngle(.unit_z, 0.7), .init(3, 1, 1));
    // The axis matters: a rotation in the y-z plane commutes with a scale of
    // (3, 1, 1) and would compose exactly. This one does not.
    const child: Transform = .init(.init(1, 1, 0), .fromAxisAngle(.init(1, 1, 1), 0.9), .one);

    // The library says so, rather than pretending otherwise.
    try testing.expect(!squashed.hasUniformScale());
    try testing.expect(!squashed.mul(child).toMat4()
        .approxEql(squashed.toMat4().mul(child.toMat4())));

    // And the matrices are the way out when the general answer is needed.
    const exact = squashed.toMat4().mul(child.toMat4());
    try testing.expect(exact.mulPoint(.unit_y)
        .approxEql(squashed.apply(child.apply(.unit_y))));

    // `applyInverse` stays exact regardless.
    try testing.expect(squashed.applyInverse(squashed.apply(.init(2, 3, 4)))
        .approxEql(.init(2, 3, 4)));
}

test "fromMat4 takes a transform apart again" {
    const cases = [_]Transform{
        .identity,
        .fromTranslation(.init(9, -1, 0.5)),
        .fromRotation(.fromEuler(0.4, 2.2, -0.9)),
        .fromScale(.init(2, 3, 4)),
        sample,
        .init(.init(-3, 8, 1), .fromAxisAngle(.init(0, 1, 1), 1.1), .init(1, 4, 0.5)),
    };
    for (cases) |t| {
        const decomposed = fromMat4(t.toMat4());
        try testing.expect(decomposed.translation.approxEql(t.translation));
        try testing.expect(decomposed.scale.approxEql(t.scale));
        try testing.expect(decomposed.rotation.sameRotation(t.rotation));
        // And the matrix it rebuilds is the one it came from.
        try testing.expect(decomposed.toMat4().approxEql(t.toMat4()));
    }
}

test "fromMat4 puts a mirror on the x axis" {
    // A matrix that mirrors: a rotation cannot, so the sign has to go on a
    // scale, and this library puts it on x.
    const mirrored: Mat4 = .fromScale(.init(1, 1, -1));
    const t = fromMat4(mirrored);
    try testing.expect(t.scale.x < 0);
    try testing.expectApproxEqAbs(-1, t.scale.x * t.scale.y * t.scale.z, 1e-4);
    // Whichever axis it lands on, the matrix rebuilds correctly.
    try testing.expect(t.toMat4().approxEql(mirrored));

    // A flattened matrix has no rotation to recover but still comes back
    // finite rather than full of NaN.
    try testing.expect(fromMat4(.fromScale(.init(1, 0, 1))).isFinite());
}

test "relativeTo re-parents without moving anything" {
    const parent: Transform = .init(.init(5, 0, -2), .fromEuler(0.2, 1.0, 0), .splat(2));
    const world: Transform = .init(.init(1, 1, 1), .fromEuler(-0.4, 0.3, 0.8), .splat(4));

    const local = world.relativeTo(parent);
    // Put it back under the parent and it is where it was.
    try testing.expect(parent.mul(local).approxEql(world));
}

test "local movement follows the way it faces" {
    // Turned a quarter turn about +y: its own -z now points down -x.
    const t: Transform = .fromRotation(.fromAxisAngle(.unit_y, scalar.pi / 2.0));
    try testing.expect(t.forward().approxEql(Vec3.unit_x.neg()));
    try testing.expect(t.right().approxEql(Vec3.unit_z.neg()));
    try testing.expect(t.up().approxEql(.unit_y));
    try testing.expect(t.back().approxEql(.unit_x));

    // Walking forward moves it along -x, not along -z.
    const walked = t.movedLocally(.init(0, 0, -1));
    try testing.expect(walked.translation.approxEql(Vec3.unit_x.neg()));

    // Where translated is in the outer space regardless.
    try testing.expect(t.translated(.init(0, 0, -1)).translation
        .approxEql(.init(0, 0, -1)));
}

test "the basis vectors are orthonormal, whatever the rotation" {
    for ([_]Quat{
        .identity,
        .fromEuler(0.3, 1.2, -0.7),
        .fromAxisAngle(.init(1, -2, 3), 2.4),
    }) |q| {
        const t: Transform = .fromRotation(q);
        try testing.expectApproxEqAbs(1, t.right().len(), 1e-5);
        try testing.expectApproxEqAbs(1, t.up().len(), 1e-5);
        try testing.expectApproxEqAbs(1, t.forward().len(), 1e-5);
        try testing.expectApproxEqAbs(0, t.right().dot(t.up()), 1e-4);
        try testing.expectApproxEqAbs(0, t.up().dot(t.forward()), 1e-4);
        // Right-handed: right x up is back, which is -forward.
        try testing.expect(t.right().cross(t.up()).approxEql(t.forward().neg()));
    }
}

test "facing turns to look at something" {
    const t: Transform = .init(.init(0, 0, 10), .identity, .splat(3));
    const looking = t.facing(.zero, .unit_y);

    // Forward now points at the target.
    try testing.expect(looking.forward().approxEql(.init(0, 0, -1)));
    // And the position and scale are left alone.
    try testing.expect(looking.translation.approxEql(t.translation));
    try testing.expect(looking.scale.approxEql(t.scale));

    // From another angle.
    const side: Transform = .fromTranslation(.init(10, 0, 0));
    try testing.expect(side.facing(.zero, .unit_y).forward().approxEql(.init(-1, 0, 0)));

    // Looking straight up, where the up hint is parallel to the view: it
    // still produces a basis rather than a NaN.
    const upward: Transform = .fromTranslation(.init(0, -5, 0));
    const gimbal = upward.facing(.zero, .unit_y);
    try testing.expect(gimbal.forward().approxEql(.unit_y));
    try testing.expect(gimbal.isFinite());

    // A target in the same place leaves the rotation alone.
    try testing.expect(t.facing(t.translation, .unit_y).approxEql(t));
}

test "rotated and scaledBy stack on what is there" {
    const q: Quat = .fromAxisAngle(.unit_y, 0.5);
    const t = Transform.identity.rotated(q).rotated(q);
    try testing.expect(t.rotation.sameRotation(.fromAxisAngle(.unit_y, 1.0)));

    const s = Transform.fromScale(.splat(2)).scaledBy(.splat(3));
    try testing.expect(s.scale.approxEql(.splat(6)));
}

test "lerp is a pose, where a matrix blend would be a shear" {
    const a: Transform = .init(.zero, .identity, .one);
    const b: Transform = .init(
        .init(10, 0, 0),
        .fromAxisAngle(.unit_y, scalar.pi / 2.0),
        .splat(3),
    );

    try testing.expect(lerp(a, b, 0).approxEql(a));
    try testing.expect(lerp(a, b, 1).approxEql(b));

    const half = lerp(a, b, 0.5);
    try testing.expect(half.translation.approxEql(.init(5, 0, 0)));
    try testing.expect(half.scale.approxEql(.splat(2)));
    try testing.expect(half.rotation.sameRotation(.fromAxisAngle(.unit_y, scalar.pi / 4.0)));

    // Still a rotation and a scale all the way along - no shear anywhere.
    var t: f32 = 0;
    while (t <= 1.0001) : (t += 0.1) {
        const step = lerp(a, b, t);
        try testing.expectApproxEqAbs(1, step.rotation.len(), 1e-4);
        try testing.expect(step.hasUniformScale());
        try testing.expect(step.isFinite());
    }

    // The fast form agrees closely enough to be the one an animation uses.
    try testing.expect(lerpFast(a, b, 0.5).translation.approxEql(half.translation));
    try testing.expect(lerpFast(a, b, 0.25).rotation.angleBetween(
        lerp(a, b, 0.25).rotation,
    ) < 0.05);
}

test "a chain of parents, as a scene graph would build it" {
    // A turret on a tank: the turret turns in the tank's space, the barrel in
    // the turret's.
    const tank: Transform = .init(.init(20, 0, 5), .fromAxisAngle(.unit_y, 0.8), .one);
    const turret: Transform = .init(.init(0, 2, 0), .fromAxisAngle(.unit_y, 0.5), .one);
    const barrel: Transform = .init(.init(0, 0.5, -3), .identity, .one);

    const world = tank.mul(turret).mul(barrel);
    const muzzle = world.apply(.init(0, 0, -2));

    // The same answer the matrices give.
    const by_matrix = tank.toMat4().mul(turret.toMat4()).mul(barrel.toMat4());
    try testing.expect(muzzle.approxEql(by_matrix.mulPoint(.init(0, 0, -2))));

    // And going back down the chain lands where it started.
    try testing.expect(world.applyInverse(muzzle).approxEql(.init(0, 0, -2)));
}

test "printing says where and which way" {
    var buf: [256]u8 = undefined;

    var w = std.Io.Writer.fixed(&buf);
    try w.print("{f}", .{Transform.identity});
    try testing.expectEqualStrings("at (0.000, 0.000, 0.000), no rotation", w.buffered());

    var w2 = std.Io.Writer.fixed(&buf);
    try w2.print("{f}", .{Transform.fromScale(.splat(2))});
    try testing.expectEqualStrings(
        "at (0.000, 0.000, 0.000), no rotation, scaled (2.000, 2.000, 2.000)",
        w2.buffered(),
    );
}
