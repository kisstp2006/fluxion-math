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
const perspective = math.proj.perspective;
const infinitePerspective = math.proj.infinitePerspective;
const frustum = math.proj.frustum;
const orthographic = math.proj.orthographic;
const screen = math.proj.screen;
const lookAt = math.proj.lookAt;
const lookTowards = math.proj.lookTowards;
const unproject = math.proj.unproject;
const pixelToNdc = math.proj.pixelToNdc;
const Depth = math.proj.Depth;
const Perspective = math.proj.Perspective;
const InfinitePerspective = math.proj.InfinitePerspective;
const Orthographic = math.proj.Orthographic;
const all_clips = [_]Clip{
    .gl,
    .vulkan,
    .d3d,
    .{ .depth = .zero_to_one, .reverse_z = true },
    .{ .depth = .zero_to_one, .flip_y = true, .reverse_z = true },
    .{ .depth = .neg_one_to_one, .reverse_z = true },
};

const both_hands = [_]Handedness{ .right, .left };

/// A point on the view axis at `distance` in front of the camera, for
/// whichever way that handedness points.
fn forwardPoint(handedness: Handedness, distance: f32) Vec3 {
    return switch (handedness) {
        .right => .init(0, 0, -distance),
        .left => .init(0, 0, distance),
    };
}

test "perspective puts the near and far planes exactly where the API wants" {
    const near: f32 = 0.5;
    const far: f32 = 100;

    for (all_clips) |clip| {
        for (both_hands) |hand| {
            const m = perspective(.{
                .fov_y = scalar.radians(60),
                .aspect = 16.0 / 9.0,
                .near = near,
                .far = far,
                .clip = clip,
                .handedness = hand,
            });

            const range = clip.depthRange();
            const at_near = m.project(forwardPoint(hand, near)).?;
            const at_far = m.project(forwardPoint(hand, far)).?;

            try testing.expectApproxEqAbs(range.near, at_near.z, 1e-4);
            try testing.expectApproxEqAbs(range.far, at_far.z, 1e-4);

            // A point on the axis lands in the middle of the screen.
            try testing.expectApproxEqAbs(0, at_near.x, 1e-5);
            try testing.expectApproxEqAbs(0, at_near.y, 1e-5);
        }
    }
}

test "the depth ranges are the ones each API documents" {
    try testing.expectEqual(@as(f32, -1), Clip.gl.depthRange().near);
    try testing.expectEqual(@as(f32, 1), Clip.gl.depthRange().far);
    try testing.expectEqual(@as(f32, 0), Clip.vulkan.depthRange().near);
    try testing.expectEqual(@as(f32, 1), Clip.vulkan.depthRange().far);
    try testing.expectEqual(@as(f32, 0), Clip.d3d.depthRange().near);

    // Reversed, the near plane is at one and the far plane at the other end.
    const rev = Clip.vulkan.reversed();
    try testing.expectEqual(@as(f32, 1), rev.depthRange().near);
    try testing.expectEqual(@as(f32, 0), rev.depthRange().far);
    try testing.expect(rev.reverse_z);
    try testing.expectEqual(@as(f32, 1), Clip.gl.reversed().depthRange().near);
    try testing.expectEqual(@as(f32, -1), Clip.gl.reversed().depthRange().far);
}

test "depth increases away from the camera, and reverses when asked to" {
    for (both_hands) |hand| {
        for ([_]Depth{ .neg_one_to_one, .zero_to_one }) |depth| {
            const forward: Clip = .{ .depth = depth };
            const backward: Clip = .{ .depth = depth, .reverse_z = true };

            const opts: Perspective = .{
                .fov_y = 1.0,
                .aspect = 1,
                .near = 0.1,
                .far = 50,
                .clip = forward,
                .handedness = hand,
            };
            var reversed_opts = opts;
            reversed_opts.clip = backward;

            const f = perspective(opts);
            const b = perspective(reversed_opts);

            const close = f.project(forwardPoint(hand, 1)).?.z;
            const distant = f.project(forwardPoint(hand, 30)).?.z;
            try testing.expect(close < distant);

            const close_rev = b.project(forwardPoint(hand, 1)).?.z;
            const distant_rev = b.project(forwardPoint(hand, 30)).?.z;
            try testing.expect(close_rev > distant_rev);
        }
    }
}

test "the camera looks the way its handedness says it does" {
    const opts: Perspective = .{
        .fov_y = 1.0,
        .aspect = 1,
        .near = 0.1,
        .far = 100,
        .clip = .gl,
    };

    // Right-handed: -z is in front and lands inside the depth range, +z is
    // behind the camera and lands outside it. (Outside on which side is not
    // worth asserting: behind the camera `w` is negative, so the divide puts
    // the point past +1 rather than past -1.)
    const rh = perspective(opts);
    const rh_front = rh.project(.init(0, 0, -1)).?.z;
    try testing.expect(rh_front > -1.001 and rh_front < 1.001);
    try testing.expect(@abs(rh.project(.init(0, 0, 1)).?.z) > 1);

    // Left-handed: the other way.
    var left_opts = opts;
    left_opts.handedness = .left;
    const lh = perspective(left_opts);
    const lh_front = lh.project(.init(0, 0, 1)).?.z;
    try testing.expect(lh_front > -1.001 and lh_front < 1.001);
    try testing.expect(@abs(lh.project(.init(0, 0, -1)).?.z) > 1);
}

test "the field of view is the angle it says it is" {
    const fov = scalar.radians(90);
    const m = perspective(.{
        .fov_y = fov,
        .aspect = 1,
        .near = 1,
        .far = 100,
        .clip = .gl,
    });

    // At 90 degrees and a distance of one, the top of the screen is one unit
    // up: that point should land exactly on the edge of the frustum.
    const edge = m.project(.init(0, 1, -1)).?;
    try testing.expectApproxEqAbs(1, edge.y, 1e-4);
    try testing.expectApproxEqAbs(-1, m.project(.init(0, -1, -1)).?.y, 1e-4);

    // Aspect widens the horizontal field, not the vertical one.
    const wide = perspective(.{
        .fov_y = fov,
        .aspect = 2,
        .near = 1,
        .far = 100,
        .clip = .gl,
    });
    try testing.expectApproxEqAbs(1, wide.project(.init(2, 0, -1)).?.x, 1e-4);
    try testing.expectApproxEqAbs(1, wide.project(.init(0, 1, -1)).?.y, 1e-4);
}

test "flip_y turns the picture over, and nothing else" {
    const base: Perspective = .{
        .fov_y = 1.0,
        .aspect = 1.5,
        .near = 0.1,
        .far = 100,
        .clip = .{ .depth = .zero_to_one },
    };
    var flipped = base;
    flipped.clip = .{ .depth = .zero_to_one, .flip_y = true };

    const up: Vec3 = .init(0, 1, -2);
    const a = perspective(base).project(up).?;
    const b = perspective(flipped).project(up).?;

    try testing.expectApproxEqAbs(a.y, -b.y, 1e-5);
    try testing.expectApproxEqAbs(a.x, b.x, 1e-5);
    try testing.expectApproxEqAbs(a.z, b.z, 1e-5);
}

test "orthographic keeps size with distance" {
    for (all_clips) |clip| {
        for (both_hands) |hand| {
            const m = orthographic(.{
                .left = -10,
                .right = 10,
                .bottom = -5,
                .top = 5,
                .near = 1,
                .far = 100,
                .clip = clip,
                .handedness = hand,
            });

            // The same x at two depths projects to the same place.
            const near_pt = m.project(.init(10, 0, if (hand == .right) -1 else 1)).?;
            const far_pt = m.project(.init(10, 0, if (hand == .right) -90 else 90)).?;
            try testing.expectApproxEqAbs(near_pt.x, far_pt.x, 1e-5);
            try testing.expectApproxEqAbs(1, near_pt.x, 1e-5);

            // And the planes still land where the API wants them.
            const range = clip.depthRange();
            const at_near = m.project(forwardPoint(hand, 1)).?;
            const at_far = m.project(forwardPoint(hand, 100)).?;
            try testing.expectApproxEqAbs(range.near, at_near.z, 1e-4);
            try testing.expectApproxEqAbs(range.far, at_far.z, 1e-4);
        }
    }
}

test "orthographic maps the window corners onto the corners of the screen" {
    const m = orthographic(.{
        .left = -4,
        .right = 12,
        .bottom = -3,
        .top = 9,
        .near = -1,
        .far = 1,
        .clip = .gl,
    });
    try testing.expect(m.project(.init(-4, -3, 0)).?.approxEql(.init(-1, -1, 0)));
    try testing.expect(m.project(.init(12, 9, 0)).?.approxEql(.init(1, 1, 0)));
    try testing.expect(m.project(.init(4, 3, 0)).?.approxEql(.init(0, 0, 0)));
}

test "screen puts the origin at the top left" {
    const m = screen(800, 600, .gl);
    // Top left of the window is the top left of the screen.
    try testing.expectApproxEqAbs(-1, m.project(.zero).?.x, 1e-5);
    try testing.expectApproxEqAbs(1, m.project(.zero).?.y, 1e-5);
    // And the bottom right is the bottom right.
    const br = m.project(.init(800, 600, 0)).?;
    try testing.expectApproxEqAbs(1, br.x, 1e-5);
    try testing.expectApproxEqAbs(-1, br.y, 1e-5);
}

test "frustum with a symmetric window is perspective" {
    const fov = scalar.radians(50);
    const aspect: f32 = 4.0 / 3.0;
    const near: f32 = 0.25;
    const far: f32 = 75;

    const top = near * @tan(fov * 0.5);
    const right = top * aspect;

    for (all_clips) |clip| {
        for (both_hands) |hand| {
            const a = perspective(.{
                .fov_y = fov,
                .aspect = aspect,
                .near = near,
                .far = far,
                .clip = clip,
                .handedness = hand,
            });
            const b = frustum(.{
                .left = -right,
                .right = right,
                .bottom = -top,
                .top = top,
                .near = near,
                .far = far,
                .clip = clip,
                .handedness = hand,
            });
            try testing.expect(a.approxEql(b));
        }
    }
}

test "an off-centre frustum is off centre" {
    // A window shifted to the right: the view axis no longer lands in the
    // middle of the screen.
    const m = frustum(.{
        .left = 0,
        .right = 2,
        .bottom = -1,
        .top = 1,
        .near = 1,
        .far = 100,
        .clip = .gl,
    });
    const axis = m.project(.init(0, 0, -1)).?;
    try testing.expectApproxEqAbs(-1, axis.x, 1e-4);
    try testing.expectApproxEqAbs(0, axis.y, 1e-4);
    // And the far edge of the window is the right edge of the screen.
    try testing.expectApproxEqAbs(1, m.project(.init(2, 0, -1)).?.x, 1e-4);
}

test "the infinite perspective has a near plane and no far one" {
    for ([_]Clip{
        .gl,
        .vulkan,
        .d3d,
        .{ .depth = .zero_to_one, .reverse_z = true },
        .{ .depth = .neg_one_to_one, .reverse_z = true },
    }) |clip| {
        for (both_hands) |hand| {
            const m = infinitePerspective(.{
                .fov_y = 1.0,
                .aspect = 1,
                .near = 0.5,
                .clip = clip,
                .handedness = hand,
            });
            const range = clip.depthRange();

            try testing.expectApproxEqAbs(range.near, m.project(forwardPoint(hand, 0.5)).?.z, 1e-4);

            // Very distant geometry approaches the far end of the range and
            // never passes it, so nothing is ever clipped for being far away.
            const far_z = m.project(forwardPoint(hand, 1_000_000)).?.z;
            try testing.expectApproxEqAbs(range.far, far_z, 1e-3);

            // Monotonic in between.
            const a = m.project(forwardPoint(hand, 1)).?.z;
            const b = m.project(forwardPoint(hand, 1000)).?.z;
            if (clip.reverse_z) try testing.expect(a > b) else try testing.expect(a < b);
        }
    }
}

test "lookAt puts the camera where it says and points it where it says" {
    const eye: Vec3 = .init(4, 5, 6);
    const target: Vec3 = .init(0, 0, 0);

    for (both_hands) |hand| {
        const view = lookAt(eye, target, .unit_y, hand);

        // The camera itself lands at the origin of view space.
        try testing.expect(view.mulPoint(eye).approxEql(.zero));

        // And the target is straight ahead: on the view axis, the right way.
        const seen = view.mulPoint(target);
        try testing.expectApproxEqAbs(0, seen.x, 1e-4);
        try testing.expectApproxEqAbs(0, seen.y, 1e-4);
        switch (hand) {
            .right => try testing.expect(seen.z < 0),
            .left => try testing.expect(seen.z > 0),
        }
        try testing.expectApproxEqAbs(eye.dist(target), @abs(seen.z), 1e-3);

        // A view matrix is rigid: it turns and moves, and never stretches.
        try testing.expectApproxEqAbs(1, view.mat3().det(), 1e-4);
        try testing.expect(view.inverseRigid().mulPoint(.zero).approxEql(eye));
    }
}

test "lookAt keeps up upwards" {
    const view = lookAt(.init(0, 0, 10), .zero, .unit_y, .right);
    // Something above the target is above the middle of the screen.
    try testing.expect(view.mulPoint(.init(0, 1, 0)).y > 0);
    // Something to the target's right, seen from +z looking back, is on the
    // left of the screen.
    try testing.expect(view.mulPoint(.init(1, 0, 0)).x > 0);

    // lookTowards is the same thing given a direction.
    try testing.expect(lookTowards(.init(0, 0, 10), .init(0, 0, -1), .unit_y, .right)
        .approxEql(view));
}

test "a whole view-projection round-trips through unproject" {
    for (all_clips) |clip| {
        const view = lookAt(.init(3, 4, 5), .init(1, 0, -2), .unit_y, .right);
        const projection = perspective(.{
            .fov_y = scalar.radians(55),
            .aspect = 1.75,
            .near = 0.1,
            .far = 500,
            .clip = clip,
        });
        const view_proj = projection.mul(view);
        const inv = view_proj.inverse().?;

        for ([_]Vec3{
            .init(1, 0, -2),
            .init(0, 0, 0),
            .init(-5, 2, 8),
            .init(20, -30, 4),
        }) |world| {
            const ndc = view_proj.project(world).?;
            const back = unproject(inv, ndc).?;
            // Not `approxEql`: the trip through a projection and its inverse
            // in `f32` costs real precision, and this is the size it actually
            // is - a thousandth of a unit, growing with distance. See the note
            // on `unproject`.
            try testing.expect(back.dist(world) <= 1e-3 * @max(1, world.len()));
        }
    }
}

test "pixelToNdc puts the top left of the window at the top left of the screen" {
    // A window measured from its top left corner, as every windowing system
    // reports it.
    try testing.expect(pixelToNdc(.init(0, 0), 800, 600, .gl).approxEql(.init(-1, 1)));
    try testing.expect(pixelToNdc(.init(800, 600), 800, 600, .gl).approxEql(.init(1, -1)));
    try testing.expect(pixelToNdc(.init(400, 300), 800, 600, .gl).approxEql(.init(0, 0)));

    // Under Vulkan's flipped y, the top of the window is the top of clip
    // space rather than the bottom of it.
    try testing.expect(pixelToNdc(.init(0, 0), 800, 600, .vulkan).approxEql(.init(-1, -1)));
    try testing.expect(pixelToNdc(.init(800, 600), 800, 600, .vulkan).approxEql(.init(1, 1)));
}

test "the presets are what each API's specification says" {
    try testing.expectEqual(Depth.neg_one_to_one, Clip.gl.depth);
    try testing.expect(!Clip.gl.flip_y);

    try testing.expectEqual(Depth.zero_to_one, Clip.vulkan.depth);
    try testing.expect(Clip.vulkan.flip_y);

    try testing.expectEqual(Depth.zero_to_one, Clip.d3d.depth);
    try testing.expect(!Clip.d3d.flip_y);

    try testing.expectEqual(Depth.zero_to_one, Clip.metal.depth);
    try testing.expectEqual(Depth.zero_to_one, Clip.webgpu.depth);

    // None of them reverse depth unless asked: that is a choice, not a
    // convention.
    for ([_]Clip{ .gl, .vulkan, .d3d, .metal, .webgpu }) |c| {
        try testing.expect(!c.reverse_z);
    }
}

test "the matrices are finite, on every combination" {
    for (all_clips) |clip| {
        for (both_hands) |hand| {
            try testing.expect(perspective(.{
                .fov_y = 1.0,
                .aspect = 1.333,
                .near = 0.01,
                .far = 10_000,
                .clip = clip,
                .handedness = hand,
            }).isFinite());
            try testing.expect(orthographic(.{
                .left = -1,
                .right = 1,
                .bottom = -1,
                .top = 1,
                .near = -100,
                .far = 100,
                .clip = clip,
                .handedness = hand,
            }).isFinite());
        }
    }
}
