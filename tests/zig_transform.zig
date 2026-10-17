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
const init = math.Transform.init;
const fromTranslation = math.Transform.fromTranslation;
const fromRotation = math.Transform.fromRotation;
const fromScale = math.Transform.fromScale;
const fromUniformScale = math.Transform.fromUniformScale;
const fromMat4 = math.Transform.fromMat4;
const toMat4 = math.Transform.toMat4;
const toMat3 = math.Transform.toMat3;
const apply = math.Transform.apply;
const applyDir = math.Transform.applyDir;
const applyInverse = math.Transform.applyInverse;
const mul = math.Transform.mul;
const inverse = math.Transform.inverse;
const relativeTo = math.Transform.relativeTo;
const translated = math.Transform.translated;
const movedLocally = math.Transform.movedLocally;
const rotated = math.Transform.rotated;
const scaledBy = math.Transform.scaledBy;
const right = math.Transform.right;
const up = math.Transform.up;
const forward = math.Transform.forward;
const back = math.Transform.back;
const facing = math.Transform.facing;
const lerp = math.Transform.lerp;
const lerpFast = math.Transform.lerpFast;
const eql = math.Transform.eql;
const approxEql = math.Transform.approxEql;
const isFinite = math.Transform.isFinite;
const hasUniformScale = math.Transform.hasUniformScale;
const format = math.Transform.format;
const identity = math.Transform.identity;
fn makeSample() Transform {
    return .init(
        .init(3, -4, 5),
        .fromEuler(0.4, -1.1, 0.7),
        .splat(2),
    );
}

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
        makeSample(),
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
        makeSample(),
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
        makeSample(),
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
        makeSample(),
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
