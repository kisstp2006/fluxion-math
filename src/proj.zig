// SPDX-License-Identifier: CC0-1.0

//! Projections, and the one place the three graphics APIs disagree.
//!
//! A projection matrix has to answer two questions that have nothing to do
//! with each other, and almost every bug in one comes from having answered
//! them in the wrong place:
//!
//!   `Clip`         what the API this is going to expects of clip space.
//!                  Not yours to choose - `vulkan` wants what Vulkan wants.
//!   `Handedness`   which way your world is wound. Entirely yours to choose,
//!                  and the same on every backend you ship on.
//!
//! Depth is where they differ. OpenGL takes a clip `z` of `-1` at the near
//! plane and `+1` at the far one; Vulkan, Direct3D, Metal and WebGPU take `0`
//! and `+1`. A matrix built for one and handed to the other does not fail -
//! it renders, with everything nearer than the middle distance clipped away,
//! which is a bad afternoon.
//!
//! Vulkan adds a second: its framebuffer origin is the top left, so a matrix
//! that is right way up in OpenGL is upside down there. `Clip.vulkan` carries
//! `flip_y`, which is the `proj[1][1] *= -1` every Vulkan tutorial mentions on
//! page nine.
//!
//! Handedness is not an API's business. Right-handed is the usual choice - it
//! is what glTF, Blender and OpenGL's own conventions use - and means the
//! camera looks down `-z` with `+y` up. Left-handed points the camera down
//! `+z`, which is the older Direct3D house style. Pick one, keep it, and pass
//! the same `Handedness` on every backend.
//!
//! So the shape of a renderer's startup is one line:
//!
//! ```zig
//! const clip: proj.Clip = switch (backend) {
//!     .gl => .gl,
//!     .vulkan => .vulkan,
//!     .d3d => .d3d,
//! };
//! ```
//!
//! and everything after it is the same code.

const std = @import("std");
const testing = std.testing;

const scalar = @import("scalar.zig");
const vec = @import("vec.zig");
const mat = @import("mat.zig");

const Vec3 = vec.Vec3;
const Vec4 = vec.Vec4;
const Mat4 = mat.Mat4;

// -------------------------------------------------------------------------
// The two conventions
// -------------------------------------------------------------------------

/// Which way the world is wound. Yours to choose; see the note above.
pub const Handedness = enum {
    /// The camera looks down `-z`, with `+x` right and `+y` up. What glTF,
    /// Blender and OpenGL's own conventions use.
    right,
    /// The camera looks down `+z`. The older Direct3D house style.
    left,
};

/// What an API expects of clip space. Not yours to choose.
pub const Depth = enum {
    /// `-1` at the near plane, `+1` at the far one. OpenGL and OpenGL ES.
    neg_one_to_one,
    /// `0` at the near plane, `+1` at the far one. Vulkan, Direct3D, Metal
    /// and WebGPU - and OpenGL too, where `glClipControl` is available and
    /// has been called.
    zero_to_one,
};

/// The clip-space convention of one graphics API, as the two facts that
/// differ between them.
///
/// Take the preset for whichever backend started, and pass it to every
/// projection. Nothing else in a renderer has to know which API it got.
pub const Clip = struct {
    depth: Depth,

    /// Negate the second row, for an API whose framebuffer origin is the top
    /// left rather than the bottom left. Vulkan only.
    flip_y: bool = false,

    /// Swap the near and far planes, so the near plane maps to the far end of
    /// the depth range.
    ///
    /// This is not a convention any API imposes - it is a precision trick,
    /// and a large one. A floating-point depth buffer has most of its
    /// resolution near zero, and a perspective divide puts most of *its*
    /// resolution near the camera; reversing the range lines the two up
    /// instead of fighting them, and turns z-fighting in the distance into
    /// nothing at all. Only worth it with `zero_to_one` and a float depth
    /// buffer, and remember to flip the depth test and clear to zero.
    reverse_z: bool = false,

    /// OpenGL and OpenGL ES: `-1` to `+1`, origin at the bottom left.
    pub const gl: Clip = .{ .depth = .neg_one_to_one };

    /// Vulkan: `0` to `+1`, and the framebuffer's origin at the top left.
    pub const vulkan: Clip = .{ .depth = .zero_to_one, .flip_y = true };

    /// Direct3D 11 and 12: `0` to `+1`, origin at the top left - but the
    /// viewport transform already accounts for that, so no `flip_y` here.
    pub const d3d: Clip = .{ .depth = .zero_to_one };

    /// Metal, and WebGPU, which took Metal's convention.
    pub const metal: Clip = .{ .depth = .zero_to_one };
    pub const webgpu: Clip = .{ .depth = .zero_to_one };

    /// The same convention with reverse depth turned on.
    pub fn reversed(self: Clip) Clip {
        var out = self;
        out.reverse_z = true;
        return out;
    }

    /// The clip-space `z` of the near and far planes, in that order - which
    /// is what to clear a depth buffer to, and which way round to compare.
    pub fn depthRange(self: Clip) struct { near: f32, far: f32 } {
        const lo: f32 = switch (self.depth) {
            .neg_one_to_one => -1,
            .zero_to_one => 0,
        };
        return if (self.reverse_z)
            .{ .near = 1, .far = lo }
        else
            .{ .near = lo, .far = 1 };
    }
};

/// `flip_y` and nothing else: the second row negated, in place.
fn applyFlipY(m: Mat4, clip: Clip) Mat4 {
    if (!clip.flip_y) return m;
    var out = m;
    out.cols[0].y = -out.cols[0].y;
    out.cols[1].y = -out.cols[1].y;
    out.cols[2].y = -out.cols[2].y;
    out.cols[3].y = -out.cols[3].y;
    return out;
}

/// The near and far planes as the projection formulae should see them, with
/// `reverse_z` applied by swapping them - which is all reversing the depth
/// range amounts to for a finite projection.
fn planes(near: f32, far: f32, clip: Clip) struct { near: f32, far: f32 } {
    return if (clip.reverse_z)
        .{ .near = far, .far = near }
    else
        .{ .near = near, .far = far };
}

// -------------------------------------------------------------------------
// Perspective
// -------------------------------------------------------------------------

pub const Perspective = struct {
    /// Vertical field of view, in radians. `scalar.radians(60)` is a usual
    /// starting point; much more than 90 looks like a fisheye.
    fov_y: f32,
    /// Width divided by height. Recompute it when the window resizes - a
    /// stale one is the stretched-looking bug.
    aspect: f32,
    /// Distance to the near plane. Greater than zero, and as large as the
    /// scene will tolerate: this number sets the depth precision, and moving
    /// it from `0.01` to `0.1` is worth more than any number of depth bits.
    near: f32,
    /// Distance to the far plane. See `infinitePerspective` for none.
    far: f32,
    /// What the API wants. See `Clip`.
    clip: Clip,
    /// What your world does. See `Handedness`.
    handedness: Handedness = .right,
};

/// The usual camera projection: things further away are smaller.
pub fn perspective(opts: Perspective) Mat4 {
    const p = planes(opts.near, opts.far, opts.clip);
    const near = p.near;
    const far = p.far;

    const f = 1.0 / @tan(opts.fov_y * 0.5);
    const x = f / opts.aspect;

    // The third row is the whole of the disagreement, and the fourth row is
    // the handedness: it is what ends up in `w`, and so what the divide is by.
    const depth_row: Vec4, const w_row: Vec4 = switch (opts.handedness) {
        .right => switch (opts.clip.depth) {
            .neg_one_to_one => .{
                .init(0, 0, (far + near) / (near - far), 2 * far * near / (near - far)),
                .init(0, 0, -1, 0),
            },
            .zero_to_one => .{
                .init(0, 0, far / (near - far), far * near / (near - far)),
                .init(0, 0, -1, 0),
            },
        },
        .left => switch (opts.clip.depth) {
            .neg_one_to_one => .{
                .init(0, 0, (far + near) / (far - near), -2 * far * near / (far - near)),
                .init(0, 0, 1, 0),
            },
            .zero_to_one => .{
                .init(0, 0, far / (far - near), -far * near / (far - near)),
                .init(0, 0, 1, 0),
            },
        },
    };

    return applyFlipY(.fromRows(
        .init(x, 0, 0, 0),
        .init(0, f, 0, 0),
        depth_row,
        w_row,
    ), opts.clip);
}

pub const InfinitePerspective = struct {
    fov_y: f32,
    aspect: f32,
    near: f32,
    clip: Clip,
    handedness: Handedness = .right,
};

/// A perspective with no far plane at all.
///
/// Nothing is ever clipped for being too distant, which is what an outdoor
/// scene with a skybox wants. Paired with `reverse_z` this is the projection
/// with the best depth precision there is: the near plane maps to one, the
/// horizon to zero, and the float depth buffer's resolution sits where the
/// geometry is.
pub fn infinitePerspective(opts: InfinitePerspective) Mat4 {
    const f = 1.0 / @tan(opts.fov_y * 0.5);
    const x = f / opts.aspect;
    const near = opts.near;
    const sign: f32 = switch (opts.handedness) {
        .right => -1,
        .left => 1,
    };

    // With `w` of `sign * z`, a depth row of `(0, 0, a, b)` gives a device
    // depth of `a/sign + b/(sign*z)`. The limit as `z` runs away is `a/sign`,
    // and the value at the near plane fixes `b`.
    const depth_row: Vec4 = if (opts.clip.reverse_z)
        // Near maps to the far end of the range, infinity to the near end.
        switch (opts.clip.depth) {
            .zero_to_one => .init(0, 0, 0, near),
            .neg_one_to_one => .init(0, 0, -sign, 2 * near),
        }
    else switch (opts.clip.depth) {
        .zero_to_one => .init(0, 0, sign, -near),
        .neg_one_to_one => .init(0, 0, sign, -2 * near),
    };

    return applyFlipY(.fromRows(
        .init(x, 0, 0, 0),
        .init(0, f, 0, 0),
        depth_row,
        .init(0, 0, sign, 0),
    ), opts.clip);
}

pub const Frustum = struct {
    left: f32,
    right: f32,
    bottom: f32,
    top: f32,
    near: f32,
    far: f32,
    clip: Clip,
    handedness: Handedness = .right,
};

/// A perspective that is not centred on the view axis.
///
/// `perspective` is this with a symmetric window. The asymmetric case is what
/// a stereo pair needs - each eye's frustum is off to one side - and what a
/// portal or a mirror renders through.
pub fn frustum(opts: Frustum) Mat4 {
    const p = planes(opts.near, opts.far, opts.clip);
    const near = p.near;
    const far = p.far;

    const rl = opts.right - opts.left;
    const tb = opts.top - opts.bottom;
    const fnr = far - near;

    // The window is measured on the real near plane, so these use `opts.near`
    // rather than the possibly swapped `near` that the depth row wants.
    const x = 2 * opts.near / rl;
    const y = 2 * opts.near / tb;
    const a = (opts.right + opts.left) / rl;
    const b = (opts.top + opts.bottom) / tb;

    return applyFlipY(switch (opts.handedness) {
        .right => .fromRows(
            .init(x, 0, a, 0),
            .init(0, y, b, 0),
            switch (opts.clip.depth) {
                .neg_one_to_one => .init(0, 0, -(far + near) / fnr, -2 * far * near / fnr),
                .zero_to_one => .init(0, 0, -far / fnr, -far * near / fnr),
            },
            .init(0, 0, -1, 0),
        ),
        .left => .fromRows(
            .init(x, 0, -a, 0),
            .init(0, y, -b, 0),
            switch (opts.clip.depth) {
                .neg_one_to_one => .init(0, 0, (far + near) / fnr, -2 * far * near / fnr),
                .zero_to_one => .init(0, 0, far / fnr, -far * near / fnr),
            },
            .init(0, 0, 1, 0),
        ),
    }, opts.clip);
}

// -------------------------------------------------------------------------
// Orthographic
// -------------------------------------------------------------------------

pub const Orthographic = struct {
    left: f32,
    right: f32,
    bottom: f32,
    top: f32,
    near: f32,
    far: f32,
    clip: Clip,
    handedness: Handedness = .right,
};

/// No perspective: distance does not change size.
///
/// What a 2D game, a UI layer, a CAD view and a directional light's shadow
/// map all project through. Unlike `perspective`, `near` may be negative -
/// there is no divide, so there is no plane the maths falls apart on.
pub fn orthographic(opts: Orthographic) Mat4 {
    const p = planes(opts.near, opts.far, opts.clip);
    const near = p.near;
    const far = p.far;

    const rl = opts.right - opts.left;
    const tb = opts.top - opts.bottom;
    const fnr = far - near;

    const tx = -(opts.right + opts.left) / rl;
    const ty = -(opts.top + opts.bottom) / tb;

    const depth_row: Vec4 = switch (opts.handedness) {
        .right => switch (opts.clip.depth) {
            .neg_one_to_one => .init(0, 0, -2 / fnr, -(far + near) / fnr),
            .zero_to_one => .init(0, 0, -1 / fnr, -near / fnr),
        },
        .left => switch (opts.clip.depth) {
            .neg_one_to_one => .init(0, 0, 2 / fnr, -(far + near) / fnr),
            .zero_to_one => .init(0, 0, 1 / fnr, -near / fnr),
        },
    };

    return applyFlipY(.fromRows(
        .init(2 / rl, 0, 0, tx),
        .init(0, 2 / tb, 0, ty),
        depth_row,
        .init(0, 0, 0, 1),
    ), opts.clip);
}

/// An orthographic projection for a screen of this many pixels, with the
/// origin at the top left and `+y` downwards - the coordinate system a UI is
/// laid out in.
pub fn screen(width: f32, height: f32, clip: Clip) Mat4 {
    return orthographic(.{
        .left = 0,
        .right = width,
        .bottom = height,
        .top = 0,
        .near = -1,
        .far = 1,
        .clip = clip,
    });
}

// -------------------------------------------------------------------------
// View
// -------------------------------------------------------------------------

/// The view matrix for a camera at `eye` pointed at `target`.
///
/// `up` is a hint, not an instruction: only the part of it perpendicular to
/// the view direction is used, so it need not be exactly at right angles.
/// What it must not be is parallel to the view direction - a camera looking
/// straight down with `up` of `+y` has no way to know which way is left, and
/// the result is the degenerate matrix that says so.
pub fn lookAt(eye: Vec3, target: Vec3, up: Vec3, handedness: Handedness) Mat4 {
    return lookTowards(eye, target.sub(eye), up, handedness);
}

/// The same, given a direction rather than a place to look at.
pub fn lookTowards(eye: Vec3, direction: Vec3, up: Vec3, handedness: Handedness) Mat4 {
    const f = direction.norm();
    const s = switch (handedness) {
        .right => f.cross(up).norm(),
        .left => up.cross(f).norm(),
    };
    const u = switch (handedness) {
        .right => s.cross(f),
        .left => f.cross(s),
    };
    // The forward row points backwards in a right-handed view, because the
    // camera looks down -z there.
    const fwd = switch (handedness) {
        .right => f.neg(),
        .left => f,
    };

    return .fromRows(
        s.vec4(-s.dot(eye)),
        u.vec4(-u.dot(eye)),
        fwd.vec4(-fwd.dot(eye)),
        .init(0, 0, 0, 1),
    );
}

// -------------------------------------------------------------------------
// Going back
// -------------------------------------------------------------------------

/// A point in normalised device coordinates, back into whichever space the
/// matrix came from.
///
/// `inverse_view_proj` is `viewProjection.inverse().?` - compute it once per
/// frame, not once per call. Null where the point has no position to go back
/// to, which is the plane the camera itself sits on.
///
/// Expect to lose precision here, and more of it the further out the point
/// is. A projection packs the whole depth range into a divide, and `f32`
/// through that and back gives about four decimal digits at a hundred units
/// out with a near plane of `0.1`. That is fine for picking something under
/// the cursor and not fine for anything that has to agree with itself twice;
/// a larger near plane is the fix, and it is the same fix as for z-fighting.
pub fn unproject(inverse_view_proj: Mat4, ndc: Vec3) ?Vec3 {
    return inverse_view_proj.project(ndc);
}

/// Where a pixel is, in normalised device coordinates.
///
/// `pixel` is measured from the top left, which is what every windowing
/// system reports and what `fluxion-platform` hands over. The `y` flip that
/// turns one into the other is here rather than at each call site, because
/// getting it wrong gives a picture that is subtly upside down rather than an
/// error.
pub fn pixelToNdc(pixel: vec.Vec2, width: f32, height: f32, clip: Clip) vec.Vec2 {
    const x = (pixel.x / width) * 2 - 1;
    const y = 1 - (pixel.y / height) * 2;
    return .init(x, if (clip.flip_y) -y else y);
}

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

/// Every combination this library claims to support, for the tests that
/// should hold across all of them.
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
