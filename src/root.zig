// SPDX-License-Identifier: BSL-1.0

//! Fluxion Math - the arithmetic a renderer and a scene graph are made of.
//!
//! Eight pieces that fit together:
//!
//!   `scalar`     angles, ranges, and comparing two floats that have been
//!                through something
//!   `vec`        `Vec2`, `Vec3`, `Vec4`
//!   `mat`        `Mat2`, `Mat3`, `Mat4`, column-major
//!   `Quat`       a rotation, as four numbers
//!   `Transform`  where a thing is, which way it faces, and how big it is
//!   `proj`       projections, and the one place the graphics APIs disagree
//!   `bounds`     `Aabb`, `Sphere`, `Plane`, `Ray`, `Frustum`, and the tests
//!                between them
//!   `ease`       curves, for the things that move
//!
//! **Everything is `f32`.** Not a generic parameter, not `comptime T`. A GPU
//! takes `f32`, a vertex buffer holds `f32`, and a type that could have been
//! either would have to be spelled out at every call site for the sake of a
//! second instantiation almost nobody wants. A world large enough to need
//! `f64` positions needs a different answer than a wider float anyway -
//! usually camera-relative rendering, which keeps the `f32` and moves the
//! origin.
//!
//! **Every type is an `extern struct`.** `Vec3` is twelve bytes, `Mat4` is
//! sixty-four, and an array of either goes into a vertex buffer or a uniform
//! block with a `memcpy` and no repacking. `&m.cols[0].x` is sixteen floats a
//! driver takes as they are.
//!
//! **The arithmetic is plain C, lane by lane**, written so the compiler can see
//! it whole: every function is inline, so `a.add(b).scale(s)` reaches the
//! optimiser as six multiplies and adds, which it packs into SSE on x86 and NEON
//! on ARM where that pays. There are no intrinsics in this library and no
//! `cpu.arch` switch: the same source is the fast path on a desktop, on a phone
//! and on a Raspberry Pi.
//!
//! **The work is done in C**, in `Code/Foundation/Math/fluxion_math.h`; this is the Zig
//! face of it. See `native.zig` for how the two meet.
//!
//! **Nothing here allocates.** There is no `Allocator` parameter in the whole
//! library, because there is nothing in it that outlives a stack frame.
//!
//! The conventions are HandmadeMath's, which are OpenGL's, which are most
//! textbooks': column-major matrices applied to column vectors, so
//! `projection.mul(view).mul(model)` applies the model matrix first;
//! right-handed by default, with left-handed available everywhere it means
//! something; and the four ways a projection can be spelled - two handednesses
//! by two depth ranges - all present and all named. Where this differs is that
//! the choice is a value rather than four function names: see `proj.Clip`.

const std = @import("std");
const testing = std.testing;

pub const scalar = @import("scalar.zig");
pub const vec = @import("vec.zig");
pub const mat = @import("mat.zig");
pub const proj = @import("proj.zig");
pub const bounds = @import("bounds.zig");
pub const ease = @import("ease.zig");

/// A rotation, as four numbers. See `Quat`.
pub const Quat = @import("Quat.zig");

/// Where a thing is, which way it faces, and how big it is. See `Transform`.
pub const Transform = @import("Transform.zig");

// -------------------------------------------------------------------------
// The types, at the top level
// -------------------------------------------------------------------------

pub const Vec2 = vec.Vec2;
pub const Vec3 = vec.Vec3;
pub const Vec4 = vec.Vec4;

pub const Mat2 = mat.Mat2;
pub const Mat3 = mat.Mat3;
pub const Mat4 = mat.Mat4;

pub const Aabb = bounds.Aabb;
pub const Sphere = bounds.Sphere;
pub const Plane = bounds.Plane;
pub const Ray = bounds.Ray;
pub const Frustum = bounds.Frustum;
pub const Containment = bounds.Containment;

/// What an API expects of clip space. See `proj`.
pub const Clip = proj.Clip;

/// Which way your world is wound. See `proj`.
pub const Handedness = proj.Handedness;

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

/// Degrees in, radians out. Every angle in this library is in radians, and
/// this is how a number a person typed becomes one.
pub const radians = scalar.radians;

/// Radians in, degrees out, for a log line.
pub const degrees = scalar.degrees;

pub const lerp = scalar.lerp;
pub const clamp = scalar.clamp;
pub const saturate = scalar.saturate;

/// Are these two floats the same, allowing for the drift of having been
/// computed? See `scalar.approxEql` for the tolerance.
pub const approx = scalar.approx;

pub const perspective = proj.perspective;
pub const orthographic = proj.orthographic;
pub const lookAt = proj.lookAt;

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

test {
    // Pull each module in so `zig build test` runs its tests too.
    _ = scalar;
    _ = vec;
    _ = mat;
    _ = Quat;
    _ = Transform;
    _ = proj;
    _ = bounds;
    _ = ease;
}

test "the pieces compose" {
    // One frame of a renderer, from a camera to a culling decision.

    // The backend that started decides the clip convention, and nothing else
    // in the frame has to know which one it was.
    const clip: Clip = .vulkan;

    // A camera, looking at the origin from up and back.
    const eye: Vec3 = .init(0, 8, 20);
    const view = lookAt(eye, .zero, .unit_y, .right);
    const projection = perspective(.{
        .fov_y = radians(60),
        .aspect = 1920.0 / 1080.0,
        .near = 0.5,
        .far = 500,
        .clip = clip,
    });
    const view_proj = projection.mul(view);

    // A thing in the world, and the box it lives in.
    const model: Transform = .init(
        .init(4, 0, -10),
        .fromAxisAngle(.unit_y, radians(30)),
        .splat(2),
    );
    const local_box: Aabb = .init(.splat(-1), .splat(1));
    const world_box = local_box.transformed(model.toMat4());

    // Is it worth drawing?
    const frustum: Frustum = .fromViewProjection(view_proj, clip);
    try testing.expectEqual(Containment.inside, frustum.testAabb(world_box));

    // Something behind the camera is not.
    const behind = local_box.transformed(Mat4.fromTranslation(.init(0, 0, 60)));
    try testing.expectEqual(Containment.outside, frustum.testAabb(behind));

    // The whole camera as one matrix, and a point through it and back.
    const centre = model.translation;
    const ndc = view_proj.project(centre).?;
    try testing.expect(@abs(ndc.x) <= 1 and @abs(ndc.y) <= 1);
    try testing.expect(ndc.z >= 0 and ndc.z <= 1); // Vulkan's depth range

    // A click in the middle of the screen, out into the world.
    const inverse_view_proj = view_proj.inverse().?;
    const pick = Ray.throughPixel(inverse_view_proj, .init(960, 540), 1920, 1080, clip).?;
    try testing.expect(pick.direction.approxEql(eye.neg().norm()));

    // The thing is turned 30 degrees, so its own forward is not the world's.
    try testing.expect(!model.forward().approxEql(.init(0, 0, -1)));
    try testing.expectApproxEqAbs(30, degrees(
        model.forward().angleBetween(.init(0, 0, -1)),
    ), 1e-2);

    // And halfway through an eased move to somewhere else is a pose, not a
    // shear: still a rotation, still a scale.
    const target: Transform = .init(.init(-6, 3, -4), .fromEuler(0.2, -1.4, 0), .splat(2));
    const halfway = Transform.lerp(model, target, ease.cubicInOut(0.5));
    try testing.expectApproxEqAbs(1, halfway.rotation.len(), 1e-5);
    try testing.expect(halfway.hasUniformScale());
    try testing.expect(halfway.translation.approxEql(.init(-1, 1.5, -7)));
}

test "one program, three backends" {
    // The same scene, built once and projected three ways. Only the `Clip`
    // differs, and every backend agrees about where things are.
    const view = lookAt(.init(0, 0, 12), .zero, .unit_y, .right);
    const point: Vec3 = .init(1, 2, -3);

    for ([_]Clip{ .gl, .vulkan, .d3d }) |clip| {
        const projection = perspective(.{
            .fov_y = radians(50),
            .aspect = 1,
            .near = 1,
            .far = 100,
            .clip = clip,
        });
        const ndc = projection.mul(view).project(point).?;

        // Horizontally, every API agrees.
        try testing.expect(@abs(ndc.x) <= 1);
        // Vertically too, once Vulkan's flip is accounted for.
        try testing.expect(@abs(ndc.y) <= 1);
        // And the depth lands inside whatever range that API uses.
        const range = clip.depthRange();
        try testing.expect(ndc.z >= @min(range.near, range.far) - 1e-4);
        try testing.expect(ndc.z <= @max(range.near, range.far) + 1e-4);
    }
}

test "shorthands" {
    try testing.expect(vec2(1, 2).eql(.init(1, 2)));
    try testing.expect(vec3(1, 2, 3).eql(.init(1, 2, 3)));
    try testing.expect(vec4(1, 2, 3, 4).eql(.init(1, 2, 3, 4)));

    try testing.expectApproxEqAbs(scalar.pi, radians(180), 1e-6);
    try testing.expectApproxEqAbs(90, degrees(scalar.pi / 2.0), 1e-4);
    try testing.expectEqual(@as(f32, 5), lerp(0, 10, 0.5));
    try testing.expectEqual(@as(f32, 1), clamp(9, 0, 1));
    try testing.expectEqual(@as(f32, 1), saturate(9));
    try testing.expect(approx(0.1 + 0.2, 0.3));

    // The aliases are the same types, not copies of them.
    try testing.expect(Vec3 == vec.Vec3);
    try testing.expect(Mat4 == mat.Mat4);
    try testing.expect(Aabb == bounds.Aabb);
    try testing.expect(Clip == proj.Clip);
}

test "the layouts a GPU is handed" {
    // If any of these change, an upload starts sending the wrong bytes and
    // nothing says so.
    try testing.expectEqual(@as(usize, 8), @sizeOf(Vec2));
    try testing.expectEqual(@as(usize, 12), @sizeOf(Vec3));
    try testing.expectEqual(@as(usize, 16), @sizeOf(Vec4));
    try testing.expectEqual(@as(usize, 16), @sizeOf(Quat));
    try testing.expectEqual(@as(usize, 64), @sizeOf(Mat4));
    try testing.expectEqual(@as(usize, 4), @alignOf(Vec3));
}
