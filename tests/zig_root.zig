const bounds = math.bounds;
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
const vec2 = math.vec2;
const vec3 = math.vec3;
const vec4 = math.vec4;
const radians = math.radians;
const degrees = math.degrees;
const lerp = math.lerp;
const clamp = math.clamp;
const saturate = math.saturate;
const approx = math.approx;
const perspective = math.perspective;
const orthographic = math.orthographic;
const lookAt = math.lookAt;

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
