// SPDX-License-Identifier: BSL-1.0

//! Shapes that stand in for other shapes, and the tests between them.
//!
//! Nothing here describes anything a player sees. These are the coarse
//! volumes a renderer and a physics step ask their questions of first,
//! because the real question - does this mesh of forty thousand triangles
//! touch that one - is one you only want to ask about the few pairs that got
//! this far.
//!
//!   `Aabb`      a box aligned to the axes: two corners, six floats
//!   `Sphere`    a centre and a radius, and the only shape a rotation leaves
//!               alone
//!   `Plane`     an infinite flat, as a normal and a distance
//!   `Ray`       a place and a direction, for picking and for line of sight
//!   `Frustum`   the six planes a camera can see between
//!
//! **Planes face inwards, and so does everything that uses them.** A point is
//! inside where `plane.distance(p)` is positive, and a `Frustum` is the
//! intersection of six such half-spaces. That is one convention picked once,
//! and it is why `Frustum.test` can be six dot products and nothing else.
//!
//! The ray tests answer `?f32` - the distance along the ray, or nothing.
//! A ray that starts inside a shape answers zero rather than the distance to
//! the far side, because "how far until I hit something" is the question, and
//! the answer when you are already in it is none.

const std = @import("std");
const native = @import("native.zig");
const fxc = native.c;
const fxCall = native.fxCall;
const fxAs = native.fxAs;
const testing = std.testing;

const scalar = @import("scalar.zig");
const vec = @import("vec.zig");
const mat = @import("mat.zig");
const proj = @import("proj.zig");

const Vec3 = vec.Vec3;
const Vec4 = vec.Vec4;
const Mat4 = mat.Mat4;

/// Where a volume sits relative to another - the answer a culling test gives,
/// because "partly" is worth knowing: a node that is wholly inside needs no
/// further testing of its children.
pub const Containment = enum {
    /// No overlap at all. Cull it.
    outside,
    /// Some overlap. Test the children.
    intersecting,
    /// Wholly within. Draw it, and everything under it, with no more tests.
    inside,
};

// -------------------------------------------------------------------------
// Aabb
// -------------------------------------------------------------------------

/// A box with its faces along the axes.
///
/// The cheapest useful volume there is: an overlap test is six comparisons,
/// and a union is two `min`s and two `max`s. What it is bad at is rotating -
/// a turned box is not a box, and `transformed` gives the box around the
/// turned one, which is always at least as big and sometimes much bigger.
pub const Aabb = extern struct {
    min: Vec3,
    max: Vec3,

    /// The box that contains nothing, and which `expand` and `unionWith`
    /// build from: inverted, so the first point put into it becomes both
    /// corners.
    pub const empty: Aabb = .{
        .min = .splat(std.math.inf(f32)),
        .max = .splat(-std.math.inf(f32)),
    };

    /// Everything.
    pub const infinite: Aabb = .{
        .min = .splat(-std.math.inf(f32)),
        .max = .splat(std.math.inf(f32)),
    };

    pub inline fn init(min_corner: Vec3, max_corner: Vec3) Aabb {
        return .{ .min = min_corner, .max = max_corner };
    }

    /// From the middle and the half-width on each axis - which is how a box
    /// is usually described, and never how it is stored.
    pub inline fn fromCenterExtents(centre: Vec3, half_size: Vec3) Aabb {
        return fxAs(Aabb, fxCall(fxc.fx_math_aabb_from_center_extents, .{ centre, half_size }));
    }

    /// The smallest box holding all of them. An empty slice gives `empty`.
    pub fn fromPoints(points: []const Vec3) Aabb {
        return fxAs(Aabb, fxc.fx_math_aabb_from_points(@ptrCast(points.ptr), points.len));
    }

    pub inline fn center(self: Aabb) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_aabb_center, .{self}));
    }

    /// Half the width on each axis.
    pub inline fn extents(self: Aabb) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_aabb_extents, .{self}));
    }

    /// The full width on each axis.
    pub inline fn size(self: Aabb) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_aabb_size, .{self}));
    }

    /// Nothing in it: `empty`, or any box whose corners have crossed over.
    pub fn isEmpty(self: Aabb) bool {
        return fxCall(fxc.fx_math_aabb_is_empty, .{self});
    }

    pub fn volume(self: Aabb) f32 {
        return fxCall(fxc.fx_math_aabb_volume, .{self});
    }

    /// The area of the six faces - what a bounding volume hierarchy is built
    /// to make small, because it is proportional to the chance a ray hits it.
    pub fn surfaceArea(self: Aabb) f32 {
        return fxCall(fxc.fx_math_aabb_surface_area, .{self});
    }

    /// The eight corners, in the order the bits of the index give: bit 0 is
    /// x, bit 1 is y, bit 2 is z, set meaning `max`.
    pub fn corners(self: Aabb) [8]Vec3 {
        var out: [8]Vec3 = undefined;
        fxCall(fxc.fx_math_aabb_corners, .{ self, &out });
        return out;
    }

    pub fn contains(self: Aabb, p: Vec3) bool {
        return fxCall(fxc.fx_math_aabb_contains, .{ self, p });
    }

    pub fn containsAabb(self: Aabb, other: Aabb) bool {
        return fxCall(fxc.fx_math_aabb_contains_aabb, .{ self, other });
    }

    /// Do they overlap? Touching exactly counts.
    pub fn intersects(a: Aabb, b: Aabb) bool {
        return fxCall(fxc.fx_math_aabb_intersects, .{ a, b });
    }

    /// The smallest box holding this one and that point.
    pub inline fn expand(self: Aabb, p: Vec3) Aabb {
        return fxAs(Aabb, fxCall(fxc.fx_math_aabb_expand, .{ self, p }));
    }

    /// Grown by `amount` on every side.
    pub inline fn grow(self: Aabb, amount: f32) Aabb {
        return fxAs(Aabb, fxCall(fxc.fx_math_aabb_grow, .{ self, amount }));
    }

    /// The smallest box holding both.
    pub inline fn unionWith(a: Aabb, b: Aabb) Aabb {
        return fxAs(Aabb, fxCall(fxc.fx_math_aabb_union, .{ a, b }));
    }

    /// The part they share, which is `isEmpty` where they do not meet.
    pub inline fn intersection(a: Aabb, b: Aabb) Aabb {
        return fxAs(Aabb, fxCall(fxc.fx_math_aabb_intersection, .{ a, b }));
    }

    /// The point of the box nearest `p` - which is `p` itself when `p` is
    /// inside.
    pub inline fn closestPoint(self: Aabb, p: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_aabb_closest_point, .{ self, p }));
    }

    /// How far `p` is from the box, and zero when it is inside.
    pub inline fn distance(self: Aabb, p: Vec3) f32 {
        return fxCall(fxc.fx_math_aabb_distance, .{ self, p });
    }

    pub inline fn distanceSq(self: Aabb, p: Vec3) f32 {
        return fxCall(fxc.fx_math_aabb_distance_sq, .{ self, p });
    }

    /// The box around the transformed box.
    ///
    /// Not the transform of the box, which is not a box once anything has
    /// been turned. This grows - a cube turned forty-five degrees needs a box
    /// forty per cent wider - and it grows every time, so transforming
    /// repeatedly through a chain inflates. Transform the points and rebuild
    /// where that matters.
    pub fn transformed(self: Aabb, m: Mat4) Aabb {
        return fxAs(Aabb, fxCall(fxc.fx_math_aabb_transformed, .{ self, m }));
    }

    pub fn eql(a: Aabb, b: Aabb) bool {
        return fxCall(fxc.fx_math_aabb_eql, .{ a, b });
    }

    pub fn approxEql(a: Aabb, b: Aabb) bool {
        return fxCall(fxc.fx_math_aabb_approx_eql, .{ a, b });
    }

    pub fn format(self: Aabb, w: *std.Io.Writer) std.Io.Writer.Error!void {
        if (self.isEmpty()) {
            try w.writeAll("empty box");
            return;
        }
        try w.print("box {f} to {f}", .{ self.min, self.max });
    }
};

// -------------------------------------------------------------------------
// Sphere
// -------------------------------------------------------------------------

/// A centre and a radius.
///
/// The one volume a rotation does not change, which makes it the right
/// bound for anything that turns. Four floats against an `Aabb`'s six, and
/// an overlap test that is one distance and one comparison.
pub const Sphere = extern struct {
    center: Vec3,
    radius: f32,

    pub const empty: Sphere = .{ .center = .zero, .radius = -1 };

    pub inline fn init(centre: Vec3, r: f32) Sphere {
        return .{ .center = centre, .radius = r };
    }

    /// A sphere around all of them.
    ///
    /// Not the smallest such sphere - finding that is a harder problem than
    /// this is worth. This takes the centre of the points' bounding box and
    /// the distance to the furthest point, which is within a few per cent and
    /// is one pass.
    pub fn fromPoints(points: []const Vec3) Sphere {
        return fxAs(Sphere, fxc.fx_math_sphere_from_points(@ptrCast(points.ptr), points.len));
    }

    /// The sphere around a box.
    pub fn fromAabb(box: Aabb) Sphere {
        return fxAs(Sphere, fxCall(fxc.fx_math_sphere_from_aabb, .{box}));
    }

    /// The box around this sphere.
    pub fn aabb(self: Sphere) Aabb {
        return fxAs(Aabb, fxCall(fxc.fx_math_sphere_aabb, .{self}));
    }

    pub inline fn isEmpty(self: Sphere) bool {
        return fxCall(fxc.fx_math_sphere_is_empty, .{self});
    }

    pub inline fn contains(self: Sphere, p: Vec3) bool {
        return fxCall(fxc.fx_math_sphere_contains, .{ self, p });
    }

    pub fn containsSphere(self: Sphere, other: Sphere) bool {
        return fxCall(fxc.fx_math_sphere_contains_sphere, .{ self, other });
    }

    pub fn intersects(a: Sphere, b: Sphere) bool {
        return fxCall(fxc.fx_math_sphere_intersects, .{ a, b });
    }

    /// Sphere against box, which is a distance to the box's nearest point.
    pub fn intersectsAabb(self: Sphere, box: Aabb) bool {
        if (self.isEmpty() or box.isEmpty()) return false;
        return box.distanceSq(self.center) <= self.radius * self.radius;
    }

    /// The point on or in the sphere nearest `p`.
    pub fn closestPoint(self: Sphere, p: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_sphere_closest_point, .{ self, p }));
    }

    pub inline fn distance(self: Sphere, p: Vec3) f32 {
        return fxCall(fxc.fx_math_sphere_distance, .{ self, p });
    }

    /// Moved and scaled by a matrix.
    ///
    /// A non-uniform scale turns a sphere into an ellipsoid, which this
    /// cannot hold, so the radius takes the largest of the three scales - a
    /// sphere that still contains the shape, and is loose on the other axes.
    pub fn transformed(self: Sphere, m: Mat4) Sphere {
        return fxAs(Sphere, fxCall(fxc.fx_math_sphere_transformed, .{ self, m }));
    }

    pub fn eql(a: Sphere, b: Sphere) bool {
        return fxCall(fxc.fx_math_sphere_eql, .{ a, b });
    }

    pub fn approxEql(a: Sphere, b: Sphere) bool {
        return fxCall(fxc.fx_math_sphere_approx_eql, .{ a, b });
    }

    pub fn format(self: Sphere, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("sphere {f} r {d:.3}", .{ self.center, self.radius });
    }
};

// -------------------------------------------------------------------------
// Plane
// -------------------------------------------------------------------------

/// An infinite flat surface, as `dot(normal, p) + d = 0`.
///
/// The normal points at the side the plane calls in front, and `distance` is
/// positive there. A `Frustum`'s planes all face inwards, which is what makes
/// its containment test six of the same comparison.
pub const Plane = extern struct {
    normal: Vec3,
    d: f32,

    pub inline fn init(unit_normal: Vec3, distance_from_origin: f32) Plane {
        return .{ .normal = unit_normal, .d = distance_from_origin };
    }

    /// Through `point`, facing along `normal`.
    pub fn fromPointNormal(point: Vec3, normal: Vec3) Plane {
        return fxAs(Plane, fxCall(fxc.fx_math_plane_from_point_normal, .{ point, normal }));
    }

    /// Through three points, facing the side they are wound anticlockwise
    /// from - the same winding as a front face. Three points on a line name
    /// no plane, and give a normal of zero.
    pub fn fromPoints(a: Vec3, b: Vec3, c: Vec3) Plane {
        return fxAs(Plane, fxCall(fxc.fx_math_plane_from_points, .{ a, b, c }));
    }

    /// The same plane with a unit normal, which is what `distance` needs to
    /// be a distance rather than a number that is merely the right sign.
    pub fn normalized(self: Plane) Plane {
        return fxAs(Plane, fxCall(fxc.fx_math_plane_normalized, .{self}));
    }

    /// How far `p` is in front of the plane: positive in front, negative
    /// behind, zero on it.
    pub inline fn distance(self: Plane, p: Vec3) f32 {
        return fxCall(fxc.fx_math_plane_distance, .{ self, p });
    }

    /// Which side `p` is on, with a tolerance so that a point which should be
    /// on the plane is not reported as being a hair in front of it.
    pub fn classify(self: Plane, p: Vec3, tolerance: f32) enum { front, back, on } {
        return @fromBackingInt(@intCast(fxCall(fxc.fx_math_plane_classify, .{ self, p, tolerance })));
    }

    /// `p` moved onto the plane, along the normal.
    pub inline fn project(self: Plane, p: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_plane_project, .{ self, p }));
    }

    /// `p` mirrored through the plane.
    pub inline fn reflectPoint(self: Plane, p: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_plane_reflect_point, .{ self, p }));
    }

    /// Facing the other way, describing the same flat surface.
    pub inline fn flipped(self: Plane) Plane {
        return fxAs(Plane, fxCall(fxc.fx_math_plane_flipped, .{self}));
    }

    pub fn approxEql(a: Plane, b: Plane) bool {
        return fxCall(fxc.fx_math_plane_approx_eql, .{ a, b });
    }

    pub fn format(self: Plane, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("plane {f} d {d:.3}", .{ self.normal, self.d });
    }
};

// -------------------------------------------------------------------------
// Ray
// -------------------------------------------------------------------------

/// Where a hit happened on a triangle: the distance, and where in the
/// triangle - which is what a texture lookup at the hit point needs.
pub const TriangleHit = struct {
    /// Distance along the ray.
    t: f32,
    /// Barycentric coordinates: the hit is `a*(1-u-v) + b*u + c*v`.
    u: f32,
    v: f32,
    /// False where the ray hit the triangle from behind.
    front_facing: bool,
};

/// A place and a direction, with no end.
///
/// The direction should be unit length - every distance this returns is
/// measured in it, so one that is not turns every `t` into a number in units
/// of nothing in particular. `init` normalises; the struct literal does not.
pub const Ray = extern struct {
    origin: Vec3,
    direction: Vec3,

    /// Below this, a ray and a surface are parallel and the division that
    /// finds where they meet is one to stay away from.
    const parallel_epsilon: f32 = 1e-7;

    /// Normalises the direction, which is what every distance here is
    /// measured in.
    pub fn init(origin: Vec3, direction: Vec3) Ray {
        return fxAs(Ray, fxCall(fxc.fx_math_ray_make, .{ origin, direction }));
    }

    /// From one place towards another.
    pub fn between(from: Vec3, to: Vec3) Ray {
        return fxAs(Ray, fxCall(fxc.fx_math_ray_between, .{ from, to }));
    }

    /// The point `t` along the ray.
    pub inline fn at(self: Ray, t: f32) Vec3 {
        return self.origin.mulAdd(self.direction, t);
    }

    /// The point on the ray nearest `p`. Never behind the origin.
    pub fn closestPoint(self: Ray, p: Vec3) Vec3 {
        return fxAs(Vec3, fxCall(fxc.fx_math_ray_closest_point, .{ self, p }));
    }

    pub inline fn distance(self: Ray, p: Vec3) f32 {
        return fxCall(fxc.fx_math_ray_distance, .{ self, p });
    }

    /// Where the ray meets the plane, or nothing where it runs parallel to it
    /// or points away.
    pub fn intersectPlane(self: Ray, plane: Plane) ?f32 {
        var out: f32 = undefined;
        if (!fxCall(fxc.fx_math_ray_intersect_plane, .{ self, plane, &out })) return null;
        return out;
    }

    /// Where the ray enters the sphere, or zero if it starts inside one.
    pub fn intersectSphere(self: Ray, sphere: Sphere) ?f32 {
        var out: f32 = undefined;
        if (!fxCall(fxc.fx_math_ray_intersect_sphere, .{ self, sphere, &out })) return null;
        return out;
    }

    /// Where the ray enters the box, by the slab method, or zero if it starts
    /// inside one.
    pub fn intersectAabb(self: Ray, box: Aabb) ?f32 {
        var out: f32 = undefined;
        if (!fxCall(fxc.fx_math_ray_intersect_aabb, .{ self, box, &out })) return null;
        return out;
    }

    /// Where the ray meets the triangle, by Moller-Trumbore - which finds the
    /// barycentric coordinates on the way, and so never builds the plane.
    pub fn intersectTriangle(self: Ray, a: Vec3, b: Vec3, c: Vec3) ?TriangleHit {
        var hit: fxc.fx_math_triangle_hit = undefined;
        if (!fxCall(fxc.fx_math_ray_intersect_triangle, .{ self, a, b, c, &hit })) return null;
        return .{ .t = hit.t, .u = hit.u, .v = hit.v, .front_facing = hit.front_facing };
    }

    /// The ray through a pixel, out into the world.
    ///
    /// This is what turns a click into something to select. `pixel` is
    /// measured from the top left, as every windowing system reports it, and
    /// `inverse_view_proj` is the whole camera inverted - see
    /// `proj.unproject` for what that costs in precision.
    ///
    /// Null where the camera matrix cannot be undone at that pixel, which in
    /// practice means it was singular.
    pub fn throughPixel(
        inverse_view_proj: Mat4,
        pixel: vec.Vec2,
        width: f32,
        height: f32,
        clip: proj.Clip,
    ) ?Ray {
        var out: Ray = undefined;
        if (!fxCall(fxc.fx_math_ray_through_pixel, .{ inverse_view_proj, pixel, width, height, clip.toC(), &out })) return null;
        return out;
    }

    pub fn approxEql(a: Ray, b: Ray) bool {
        return fxCall(fxc.fx_math_ray_approx_eql, .{ a, b });
    }

    pub fn format(self: Ray, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("ray from {f} along {f}", .{ self.origin, self.direction });
    }
};

// -------------------------------------------------------------------------
// Frustum
// -------------------------------------------------------------------------

/// The six planes a camera can see between, all facing inwards.
///
/// Built from a view-projection matrix by Gribb and Hartmann's method: the
/// clip-space inequalities that define the unit cube, read back through the
/// matrix as combinations of its rows. That means it works for any projection
/// this library can build - perspective, orthographic, off-centre, infinite,
/// reversed - without knowing which it was given.
pub const Frustum = extern struct {
    /// Indexed by `Side`. All six face inwards, so a point is inside the
    /// frustum exactly where all six distances are positive.
    planes: [6]Plane,

    pub const Side = enum(u3) {
        left = 0,
        right = 1,
        bottom = 2,
        top = 3,
        near = 4,
        far = 5,
    };

    /// The frustum a camera sees, from its view-projection matrix.
    ///
    /// The planes come out in whatever space the matrix's input was: pass
    /// `projection * view` for world space, or `projection * view * model`
    /// to test a mesh in its own space without transforming it first, which
    /// is the cheaper way round for a mesh with many bounds to check.
    ///
    /// Under `reverse_z` the entries named `near` and `far` are the other way
    /// about. The six planes still bound the same volume and every test here
    /// is unaffected; it matters only if you read one out by name.
    pub fn fromViewProjection(m: Mat4, clip: proj.Clip) Frustum {
        return fxAs(Frustum, fxc.fx_math_frustum_from_view_projection(fxAs(fxc.fx_math_mat4, m), clip.toC()));
    }

    pub inline fn plane(self: Frustum, side: Side) Plane {
        return self.planes[@backingInt(side)];
    }

    pub fn containsPoint(self: Frustum, p: Vec3) bool {
        return fxCall(fxc.fx_math_frustum_contains_point, .{ &self, p });
    }

    /// Where a sphere sits. One dot product per plane and nothing else.
    pub fn testSphere(self: Frustum, sphere: Sphere) Containment {
        return @fromBackingInt(@intCast(fxCall(fxc.fx_math_frustum_test_sphere, .{ &self, sphere })));
    }

    /// Where a box sits.
    ///
    /// Each plane is checked against the two corners furthest along its
    /// normal in each direction, which is the whole box's worth of answer for
    /// two dot products rather than eight.
    ///
    /// A box that straddles two planes without touching the frustum can come
    /// back `intersecting` when it is really outside. That is the known cost
    /// of this test, it is rare, and the price of being wrong is drawing
    /// something that turns out not to be visible.
    pub fn testAabb(self: Frustum, box: Aabb) Containment {
        return @fromBackingInt(@intCast(fxCall(fxc.fx_math_frustum_test_aabb, .{ &self, box })));
    }

    /// The quick form of `testAabb`, for a caller that only wants to know
    /// whether to draw.
    pub inline fn intersectsAabb(self: Frustum, box: Aabb) bool {
        return self.testAabb(box) != .outside;
    }

    pub inline fn intersectsSphere(self: Frustum, sphere: Sphere) bool {
        return self.testSphere(sphere) != .outside;
    }
};

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

const unit_box: Aabb = .init(.splat(-1), .splat(1));

test "the layouts are the ones a buffer wants" {
    try testing.expectEqual(@as(usize, 24), @sizeOf(Aabb));
    try testing.expectEqual(@as(usize, 16), @sizeOf(Sphere));
    try testing.expectEqual(@as(usize, 16), @sizeOf(Plane));
    try testing.expectEqual(@as(usize, 24), @sizeOf(Ray));
}

test "an empty box takes the shape of the first point put in it" {
    try testing.expect(Aabb.empty.isEmpty());
    try testing.expectEqual(@as(f32, 0), Aabb.empty.volume());
    try testing.expectEqual(@as(f32, 0), Aabb.empty.surfaceArea());

    const one = Aabb.empty.expand(.init(3, 4, 5));
    try testing.expect(!one.isEmpty());
    try testing.expect(one.min.approxEql(.init(3, 4, 5)));
    try testing.expect(one.max.approxEql(.init(3, 4, 5)));
    try testing.expectEqual(@as(f32, 0), one.volume());

    // And a second point stretches it.
    const two = one.expand(.init(-1, 0, 9));
    try testing.expect(two.min.approxEql(.init(-1, 0, 5)));
    try testing.expect(two.max.approxEql(.init(3, 4, 9)));
}

test "fromPoints wraps them all" {
    const points = [_]Vec3{
        .init(1, 2, 3),  .init(-4, 0, 7),
        .init(0, -9, 1), .init(2, 5, -3),
    };
    const box: Aabb = .fromPoints(&points);
    for (points) |p| try testing.expect(box.contains(p));
    try testing.expect(box.min.approxEql(.init(-4, -9, -3)));
    try testing.expect(box.max.approxEql(.init(2, 5, 7)));

    try testing.expect(Aabb.fromPoints(&.{}).isEmpty());
}

test "centre, extents, volume and area" {
    const box: Aabb = .init(.init(0, 0, 0), .init(2, 4, 6));
    try testing.expect(box.center().approxEql(.init(1, 2, 3)));
    try testing.expect(box.extents().approxEql(.init(1, 2, 3)));
    try testing.expect(box.size().approxEql(.init(2, 4, 6)));
    try testing.expectApproxEqAbs(48, box.volume(), 1e-4);
    try testing.expectApproxEqAbs(2 * (8 + 24 + 12), box.surfaceArea(), 1e-3);

    // And fromCenterExtents is its inverse.
    try testing.expect(Aabb.fromCenterExtents(box.center(), box.extents()).approxEql(box));
}

test "containment and overlap" {
    try testing.expect(unit_box.contains(.zero));
    try testing.expect(unit_box.contains(.init(1, 1, 1))); // on the corner
    try testing.expect(!unit_box.contains(.init(1.01, 0, 0)));

    try testing.expect(unit_box.containsAabb(.init(.splat(-0.5), .splat(0.5))));
    try testing.expect(!unit_box.containsAabb(.init(.splat(-2), .splat(2))));
    try testing.expect(unit_box.containsAabb(.empty));

    // Touching counts as overlapping.
    try testing.expect(unit_box.intersects(.init(.init(1, 0, 0), .init(2, 1, 1))));
    try testing.expect(!unit_box.intersects(.init(.init(1.01, 0, 0), .init(2, 1, 1))));
    try testing.expect(!unit_box.intersects(.empty));
}

test "union and intersection" {
    const a: Aabb = .init(.init(0, 0, 0), .init(2, 2, 2));
    const b: Aabb = .init(.init(1, 1, 1), .init(3, 3, 3));

    try testing.expect(a.unionWith(b).approxEql(.init(.zero, .splat(3))));
    try testing.expect(a.intersection(b).approxEql(.init(.splat(1), .splat(2))));

    // Boxes that do not meet have an empty intersection rather than a
    // negative one.
    const far_away: Aabb = .init(.splat(10), .splat(12));
    try testing.expect(a.intersection(far_away).isEmpty());

    // Union with empty leaves a box alone.
    try testing.expect(a.unionWith(.empty).approxEql(a));
    try testing.expect(Aabb.empty.unionWith(a).approxEql(a));

    try testing.expect(a.grow(1).approxEql(.init(.splat(-1), .splat(3))));
}

test "closestPoint and distance to a box" {
    try testing.expect(unit_box.closestPoint(.init(5, 0, 0)).approxEql(.init(1, 0, 0)));
    try testing.expect(unit_box.closestPoint(.init(0.5, 0, 0)).approxEql(.init(0.5, 0, 0)));
    try testing.expectApproxEqAbs(4, unit_box.distance(.init(5, 0, 0)), 1e-5);
    try testing.expectApproxEqAbs(0, unit_box.distance(.zero), 1e-6);
    // Diagonally out from a corner.
    try testing.expectApproxEqAbs(
        @sqrt(3.0),
        unit_box.distance(.init(2, 2, 2)),
        1e-4,
    );
}

test "the eight corners are the eight corners" {
    const cs = unit_box.corners();
    try testing.expectEqual(@as(usize, 8), cs.len);
    for (cs) |c| try testing.expect(unit_box.contains(c));
    // All different, and they rebuild the box they came from.
    try testing.expect(Aabb.fromPoints(&cs).approxEql(unit_box));
    try testing.expect(cs[0].approxEql(.splat(-1)));
    try testing.expect(cs[7].approxEql(.splat(1)));
}

test "a transformed box wraps the transformed corners" {
    const cases = [_]Mat4{
        .identity,
        .fromTranslation(.init(5, -2, 1)),
        .fromScale(.init(2, 3, 0.5)),
        .fromAxisAngle(.unit_y, 0.7),
        .fromTrs(.init(1, 2, 3), .fromEuler(0.4, 1.2, -0.3), .init(2, 1, 3)),
    };
    for (cases) |m| {
        const moved = unit_box.transformed(m);

        // Every transformed corner is inside the new box...
        var by_corner: Aabb = .empty;
        for (unit_box.corners()) |c| by_corner = by_corner.expand(m.mulPoint(c));
        for (unit_box.corners()) |c| {
            try testing.expect(moved.grow(1e-4).contains(m.mulPoint(c)));
        }
        // ...and it is exactly the box those corners make.
        try testing.expect(moved.approxEql(by_corner));
    }

    try testing.expect(Aabb.empty.transformed(.identity).isEmpty());
}

test "a turned box needs a bigger box" {
    // A unit cube turned 45 degrees about y is wider than it was.
    const turned = unit_box.transformed(.fromAxisAngle(.unit_y, scalar.pi / 4.0));
    try testing.expectApproxEqAbs(@sqrt(2.0), turned.max.x, 1e-4);
    try testing.expectApproxEqAbs(1, turned.max.y, 1e-5);
    try testing.expect(turned.volume() > unit_box.volume());
}

test "spheres" {
    const s: Sphere = .init(.init(1, 0, 0), 2);
    try testing.expect(s.contains(.init(1, 0, 0)));
    try testing.expect(s.contains(.init(3, 0, 0))); // on the surface
    try testing.expect(!s.contains(.init(3.01, 0, 0)));

    try testing.expect(s.intersects(.init(.init(5, 0, 0), 2))); // just touching
    try testing.expect(!s.intersects(.init(.init(5.01, 0, 0), 2)));
    try testing.expect(s.containsSphere(.init(.init(1, 0, 0), 1)));
    try testing.expect(!s.containsSphere(.init(.init(1, 0, 0), 3)));

    try testing.expect(s.closestPoint(.init(9, 0, 0)).approxEql(.init(3, 0, 0)));
    try testing.expect(s.closestPoint(.init(1, 0, 0)).approxEql(.init(1, 0, 0)));
    try testing.expectApproxEqAbs(6, s.distance(.init(9, 0, 0)), 1e-4);
    try testing.expectApproxEqAbs(0, s.distance(.init(1, 0, 0)), 1e-6);

    // The empty sphere touches nothing and holds nothing.
    try testing.expect(Sphere.empty.isEmpty());
    try testing.expect(!Sphere.empty.intersects(s));
    try testing.expect(!s.intersects(.empty));
    try testing.expect(s.containsSphere(.empty));
    try testing.expect(!Sphere.empty.containsSphere(s));
}

test "spheres and boxes meet" {
    try testing.expect(Sphere.init(.init(2, 0, 0), 1.5).intersectsAabb(unit_box));
    try testing.expect(!Sphere.init(.init(2, 0, 0), 0.5).intersectsAabb(unit_box));
    // A sphere just reaching a corner counts.
    try testing.expect(Sphere.init(.splat(2), @sqrt(3.0) + 1e-3).intersectsAabb(unit_box));
    try testing.expect(!Sphere.init(.splat(2), @sqrt(3.0) - 1e-2).intersectsAabb(unit_box));
    try testing.expect(!Sphere.empty.intersectsAabb(unit_box));
    try testing.expect(!Sphere.init(.zero, 1).intersectsAabb(.empty));
}

test "spheres and boxes convert between each other" {
    const s = Sphere.fromAabb(unit_box);
    try testing.expect(s.center.approxEql(.zero));
    try testing.expectApproxEqAbs(@sqrt(3.0), s.radius, 1e-4);
    // The sphere holds every corner of the box it came from.
    for (unit_box.corners()) |c| try testing.expect(s.contains(c));

    // And its own box holds the sphere.
    try testing.expect(s.aabb().contains(.init(s.radius, 0, 0)));
    try testing.expect(Sphere.fromAabb(.empty).isEmpty());
    try testing.expect(Sphere.empty.aabb().isEmpty());

    const points = [_]Vec3{ .init(0, 0, 0), .init(4, 0, 0), .init(0, 3, 0) };
    const around: Sphere = .fromPoints(&points);
    for (points) |p| try testing.expect(around.contains(p));
    try testing.expect(Sphere.fromPoints(&.{}).isEmpty());
}

test "a transformed sphere still holds what it held" {
    const s: Sphere = .init(.init(1, 0, 0), 2);
    const m: Mat4 = .fromTrs(.init(5, 5, 5), .fromEuler(0.4, 1.1, 0), .splat(3));
    const moved = s.transformed(m);

    // A point on the original surface is inside the transformed sphere.
    for ([_]Vec3{ .init(3, 0, 0), .init(1, 2, 0), .init(-1, 0, 0), .init(1, 0, 2) }) |p| {
        try testing.expect(moved.contains(m.mulPoint(p)));
    }
    // A uniform scale is exact.
    try testing.expectApproxEqAbs(6, moved.radius, 1e-3);

    // A non-uniform one takes the largest, so the sphere still contains
    // everything and is loose elsewhere.
    const squashed = s.transformed(.fromScale(.init(3, 1, 1)));
    try testing.expectApproxEqAbs(6, squashed.radius, 1e-4);
    try testing.expect(Sphere.empty.transformed(.identity).isEmpty());
}

test "a plane has a front and a back" {
    // The ground: y = 0, facing up.
    const ground: Plane = .fromPointNormal(.zero, .unit_y);
    try testing.expectApproxEqAbs(5, ground.distance(.init(0, 5, 0)), 1e-5);
    try testing.expectApproxEqAbs(-5, ground.distance(.init(0, -5, 0)), 1e-5);
    try testing.expectApproxEqAbs(0, ground.distance(.init(9, 0, -4)), 1e-5);

    try testing.expectEqual(.front, ground.classify(.init(0, 1, 0), 1e-4));
    try testing.expectEqual(.back, ground.classify(.init(0, -1, 0), 1e-4));
    try testing.expectEqual(.on, ground.classify(.init(3, 0, 3), 1e-4));

    try testing.expect(ground.project(.init(2, 7, 3)).approxEql(.init(2, 0, 3)));
    try testing.expect(ground.reflectPoint(.init(2, 7, 3)).approxEql(.init(2, -7, 3)));

    // Flipped, it describes the same surface facing the other way.
    try testing.expectApproxEqAbs(-5, ground.flipped().distance(.init(0, 5, 0)), 1e-5);
    try testing.expect(ground.flipped().project(.init(2, 7, 3)).approxEql(.init(2, 0, 3)));
}

test "a plane through three points faces the way they are wound" {
    // Anticlockwise seen from +y, so the normal points up.
    const p: Plane = .fromPoints(.init(0, 0, 0), .init(1, 0, 0), .init(0, 0, -1));
    try testing.expect(p.normal.approxEql(.unit_y));
    try testing.expectApproxEqAbs(0, p.distance(.init(5, 0, 5)), 1e-5);
    try testing.expect(p.distance(.init(0, 1, 0)) > 0);

    // Three points on a line name no plane.
    const degenerate: Plane = .fromPoints(.zero, .init(1, 0, 0), .init(2, 0, 0));
    try testing.expect(degenerate.normal.approxEql(.zero));

    // And a plane built by hand is normalised on request.
    const unnormalised: Plane = .{ .normal = .init(0, 5, 0), .d = -10 };
    const n = unnormalised.normalized();
    try testing.expectApproxEqAbs(1, n.normal.len(), 1e-5);
    try testing.expectApproxEqAbs(0, n.distance(.init(0, 2, 0)), 1e-5);
    try testing.expect(Plane.approxEql(
        (Plane{ .normal = .zero, .d = 1 }).normalized(),
        .{ .normal = .zero, .d = 1 },
    ));
}

test "a ray goes where it points" {
    const r: Ray = .init(.init(1, 2, 3), .init(0, 0, -5));
    try testing.expectApproxEqAbs(1, r.direction.len(), 1e-6);
    try testing.expect(r.at(0).approxEql(.init(1, 2, 3)));
    try testing.expect(r.at(2).approxEql(.init(1, 2, 1)));

    try testing.expect(Ray.between(.zero, .init(10, 0, 0)).direction.approxEql(.unit_x));

    // The nearest point is never behind the origin.
    const along: Ray = .init(.zero, .unit_x);
    try testing.expect(along.closestPoint(.init(5, 3, 0)).approxEql(.init(5, 0, 0)));
    try testing.expect(along.closestPoint(.init(-5, 3, 0)).approxEql(.zero));
    try testing.expectApproxEqAbs(3, along.distance(.init(5, 3, 0)), 1e-5);
}

test "ray against plane" {
    const ground: Plane = .fromPointNormal(.zero, .unit_y);

    // Straight down from ten up.
    const down: Ray = .init(.init(0, 10, 0), .init(0, -1, 0));
    try testing.expectApproxEqAbs(10, down.intersectPlane(ground).?, 1e-4);
    try testing.expect(down.at(down.intersectPlane(ground).?).approxEql(.zero));

    // Pointing away from it.
    try testing.expect(Ray.init(.init(0, 10, 0), .unit_y).intersectPlane(ground) == null);
    // Running parallel to it.
    try testing.expect(Ray.init(.init(0, 10, 0), .unit_x).intersectPlane(ground) == null);
    // Starting on it counts as a hit at zero.
    try testing.expectApproxEqAbs(0, Ray.init(.zero, .init(0, -1, 0)).intersectPlane(ground).?, 1e-6);
}

test "ray against sphere" {
    const s: Sphere = .init(.zero, 1);

    // Straight at it from five away: hits at four.
    const at_it: Ray = .init(.init(-5, 0, 0), .unit_x);
    try testing.expectApproxEqAbs(4, at_it.intersectSphere(s).?, 1e-4);

    // Just grazing the top.
    try testing.expect(Ray.init(.init(-5, 0.999, 0), .unit_x).intersectSphere(s) != null);
    try testing.expect(Ray.init(.init(-5, 1.001, 0), .unit_x).intersectSphere(s) == null);

    // Pointing away.
    try testing.expect(Ray.init(.init(-5, 0, 0), Vec3.unit_x.neg()).intersectSphere(s) == null);
    // Starting inside: the answer is here.
    try testing.expectApproxEqAbs(0, Ray.init(.zero, .unit_x).intersectSphere(s).?, 1e-6);
    try testing.expect(at_it.intersectSphere(.empty) == null);
}

test "ray against box" {
    // From outside, straight in.
    try testing.expectApproxEqAbs(
        4,
        Ray.init(.init(-5, 0, 0), .unit_x).intersectAabb(unit_box).?,
        1e-4,
    );
    // From inside.
    try testing.expectApproxEqAbs(
        0,
        Ray.init(.zero, .unit_x).intersectAabb(unit_box).?,
        1e-6,
    );
    // Past it.
    try testing.expect(Ray.init(.init(-5, 2, 0), .unit_x).intersectAabb(unit_box) == null);
    // Away from it.
    try testing.expect(Ray.init(.init(-5, 0, 0), Vec3.unit_x.neg()).intersectAabb(unit_box) == null);

    // Exactly along a face, where a direction component of zero puts an
    // infinity into the arithmetic. It must not answer NaN.
    const grazing: Ray = .init(.init(-5, 1, 0), .unit_x);
    const hit = grazing.intersectAabb(unit_box);
    try testing.expect(hit == null or std.math.isFinite(hit.?));

    // Along an edge, two components zero.
    try testing.expect(Ray.init(.init(0, 5, 0), .init(0, -1, 0)).intersectAabb(unit_box) != null);
    try testing.expect(Ray.init(.zero, .unit_x).intersectAabb(.empty) == null);

    // The hit point is on the surface of the box.
    const r: Ray = .init(.init(-5, 0.5, 0.25), .unit_x);
    const t = r.intersectAabb(unit_box).?;
    try testing.expectApproxEqAbs(-1, r.at(t).x, 1e-4);
}

test "ray against triangle" {
    const a: Vec3 = .init(0, 0, 0);
    const b: Vec3 = .init(1, 0, 0);
    const c: Vec3 = .init(0, 1, 0);

    // Straight down through the middle.
    const middle: Ray = .init(.init(0.25, 0.25, 5), .init(0, 0, -1));
    const hit = middle.intersectTriangle(a, b, c).?;
    try testing.expectApproxEqAbs(5, hit.t, 1e-4);
    try testing.expectApproxEqAbs(0.25, hit.u, 1e-5);
    try testing.expectApproxEqAbs(0.25, hit.v, 1e-5);
    try testing.expect(hit.front_facing);

    // The barycentric coordinates rebuild the hit point.
    const rebuilt = a.scale(1 - hit.u - hit.v).add(b.scale(hit.u)).add(c.scale(hit.v));
    try testing.expect(rebuilt.approxEql(middle.at(hit.t)));

    // Outside the triangle, but still in its plane.
    try testing.expect(Ray.init(.init(0.9, 0.9, 5), .init(0, 0, -1))
        .intersectTriangle(a, b, c) == null);
    try testing.expect(Ray.init(.init(-0.1, 0.5, 5), .init(0, 0, -1))
        .intersectTriangle(a, b, c) == null);

    // From behind: still a hit, and it says so.
    const behind = Ray.init(.init(0.25, 0.25, -5), .unit_z).intersectTriangle(a, b, c).?;
    try testing.expect(!behind.front_facing);

    // Parallel to the plane, and a triangle with no area.
    try testing.expect(Ray.init(.init(0.25, 0.25, 5), .unit_x)
        .intersectTriangle(a, b, c) == null);
    try testing.expect(middle.intersectTriangle(a, b, b) == null);

    // Pointing away.
    try testing.expect(Ray.init(.init(0.25, 0.25, 5), .unit_z)
        .intersectTriangle(a, b, c) == null);

    // The corners themselves.
    try testing.expect(Ray.init(.init(0, 0, 5), .init(0, 0, -1))
        .intersectTriangle(a, b, c) != null);
}

/// A camera looking at the origin from ten units back, for the frustum tests.
fn testCamera(clip: proj.Clip) Mat4 {
    const view = proj.lookAt(.init(0, 0, 10), .zero, .unit_y, .right);
    const projection = proj.perspective(.{
        .fov_y = scalar.radians(60),
        .aspect = 1,
        .near = 1,
        .far = 100,
        .clip = clip,
    });
    return projection.mul(view);
}

test "a frustum knows what the camera can see" {
    for ([_]proj.Clip{ .gl, .vulkan, .d3d, Clip_reverse }) |clip| {
        const f: Frustum = .fromViewProjection(testCamera(clip), clip);

        // In front, in the middle: visible.
        try testing.expect(f.containsPoint(.zero));
        try testing.expect(f.containsPoint(.init(0, 0, 5)));

        // Behind the camera.
        try testing.expect(!f.containsPoint(.init(0, 0, 20)));
        // Past the far plane.
        try testing.expect(!f.containsPoint(.init(0, 0, -95)));
        // Off to the side, well outside a 60-degree cone.
        try testing.expect(!f.containsPoint(.init(50, 0, 0)));
        try testing.expect(!f.containsPoint(.init(0, 50, 0)));

        // All six planes came out unit length, or the distances are not
        // distances.
        for (f.planes) |pl| try testing.expectApproxEqAbs(1, pl.normal.len(), 1e-4);
    }
}

const Clip_reverse: proj.Clip = .{ .depth = .zero_to_one, .reverse_z = true };

test "the frustum agrees with the matrix it came from" {
    // The definitive check: a point is in the frustum exactly when it
    // projects inside the clip volume.
    for ([_]proj.Clip{ .gl, .vulkan, .d3d, Clip_reverse }) |clip| {
        const vp = testCamera(clip);
        const f: Frustum = .fromViewProjection(vp, clip);
        const range = clip.depthRange();
        const lo = @min(range.near, range.far);
        const hi = @max(range.near, range.far);

        var prng: std.Random.DefaultPrng = .init(0xB0537);
        const rng = prng.random();

        for (0..3000) |_| {
            const p: Vec3 = .init(
                (rng.float(f32) - 0.5) * 60,
                (rng.float(f32) - 0.5) * 60,
                (rng.float(f32) - 0.5) * 60,
            );

            const clip_pos = vp.mulVec4(p.point());
            const visible = clip_pos.w > 0 and
                @abs(clip_pos.x) <= clip_pos.w and
                @abs(clip_pos.y) <= clip_pos.w and
                clip_pos.z >= lo * clip_pos.w - 1e-4 and
                clip_pos.z <= hi * clip_pos.w + 1e-4;

            const in_frustum = f.containsPoint(p);
            // Points within a whisker of a plane may fall either way; only
            // disagreements further in than that are worth failing on.
            var margin: f32 = std.math.inf(f32);
            for (f.planes) |pl| margin = @min(margin, @abs(pl.distance(p)));
            if (margin > 1e-2) {
                try testing.expectEqual(visible, in_frustum);
            }
        }
    }
}

test "frustum against spheres and boxes" {
    const clip: proj.Clip = .vulkan;
    const f: Frustum = .fromViewProjection(testCamera(clip), clip);

    // Wholly inside.
    try testing.expectEqual(Containment.inside, f.testSphere(.init(.zero, 0.5)));
    try testing.expectEqual(Containment.inside, f.testAabb(.init(.splat(-0.5), .splat(0.5))));

    // Wholly outside.
    try testing.expectEqual(Containment.outside, f.testSphere(.init(.init(0, 0, 500), 1)));
    try testing.expectEqual(Containment.outside, f.testAabb(
        .fromCenterExtents(.init(0, 0, 500), .splat(1)),
    ));

    // Straddling the far plane.
    try testing.expectEqual(Containment.intersecting, f.testSphere(.init(.init(0, 0, -90), 30)));

    // A huge box that swallows the whole frustum is not outside it.
    try testing.expect(f.testAabb(.init(.splat(-1000), .splat(1000))) != .outside);

    // Empty volumes are outside by definition.
    try testing.expectEqual(Containment.outside, f.testSphere(.empty));
    try testing.expectEqual(Containment.outside, f.testAabb(.empty));

    try testing.expect(f.intersectsSphere(.init(.zero, 1)));
    try testing.expect(!f.intersectsAabb(.fromCenterExtents(.init(0, 0, 500), .splat(1))));
}

test "the sphere and box tests agree with the point test" {
    const clip: proj.Clip = .gl;
    const f: Frustum = .fromViewProjection(testCamera(clip), clip);

    var prng: std.Random.DefaultPrng = .init(0x5EED5);
    const rng = prng.random();

    for (0..2000) |_| {
        const centre: Vec3 = .init(
            (rng.float(f32) - 0.5) * 80,
            (rng.float(f32) - 0.5) * 80,
            (rng.float(f32) - 0.5) * 80,
        );
        // A zero-radius sphere is a point, and must agree exactly.
        const as_point = f.testSphere(.init(centre, 0));
        try testing.expectEqual(f.containsPoint(centre), as_point != .outside);

        // Nothing reported inside may have a corner outside.
        const box: Aabb = .fromCenterExtents(centre, .splat(2));
        if (f.testAabb(box) == .inside) {
            for (box.corners()) |c| try testing.expect(f.containsPoint(c));
        }
        // And nothing containing a visible point may be reported outside.
        if (f.containsPoint(centre)) {
            try testing.expect(f.testAabb(box) != .outside);
            try testing.expect(f.testSphere(.init(centre, 2)) != .outside);
        }
    }
}

test "a named side is the side it is named" {
    const clip: proj.Clip = .gl;
    const f: Frustum = .fromViewProjection(testCamera(clip), clip);

    // The near plane faces into the scene, away from the camera at +z.
    try testing.expect(f.plane(.near).normal.z < 0);
    try testing.expect(f.plane(.far).normal.z > 0);
    // The left plane faces right, into the frustum.
    try testing.expect(f.plane(.left).normal.x > 0);
    try testing.expect(f.plane(.right).normal.x < 0);
    try testing.expect(f.plane(.bottom).normal.y > 0);
    try testing.expect(f.plane(.top).normal.y < 0);
}

test "an orthographic frustum is a box" {
    const clip: proj.Clip = .gl;
    const m = proj.orthographic(.{
        .left = -10,
        .right = 10,
        .bottom = -5,
        .top = 5,
        .near = 1,
        .far = 50,
        .clip = clip,
    });
    const f: Frustum = .fromViewProjection(m, clip);

    try testing.expect(f.containsPoint(.init(0, 0, -25)));
    try testing.expect(f.containsPoint(.init(9.9, 4.9, -2)));
    try testing.expect(!f.containsPoint(.init(10.1, 0, -25)));
    try testing.expect(!f.containsPoint(.init(0, 5.1, -25)));
    try testing.expect(!f.containsPoint(.init(0, 0, -60)));
    try testing.expect(!f.containsPoint(.init(0, 0, 5)));
}

test "a ray through a pixel goes where the pixel is" {
    const width: f32 = 800;
    const height: f32 = 600;

    for ([_]proj.Clip{ .gl, .vulkan, .d3d }) |clip| {
        const view = proj.lookAt(.init(0, 0, 10), .zero, .unit_y, .right);
        const projection = proj.perspective(.{
            .fov_y = scalar.radians(60),
            .aspect = width / height,
            .near = 0.5,
            .far = 200,
            .clip = clip,
        });
        const vp = projection.mul(view);
        const inv = vp.inverse().?;

        // The middle of the screen looks straight down the view axis.
        const middle = Ray.throughPixel(inv, .init(width / 2, height / 2), width, height, clip).?;
        try testing.expect(middle.direction.approxEql(.init(0, 0, -1)));
        try testing.expectApproxEqAbs(1, middle.direction.len(), 1e-4);

        // A ray fired at a point in front of the camera comes back to that
        // point on the screen.
        const target: Vec3 = .init(2, -1, 0);
        const ndc = vp.project(target).?;
        const pixel: vec.Vec2 = .init(
            (ndc.x * 0.5 + 0.5) * width,
            if (clip.flip_y) (ndc.y * 0.5 + 0.5) * height else (0.5 - ndc.y * 0.5) * height,
        );
        const r = Ray.throughPixel(inv, pixel, width, height, clip).?;
        try testing.expect(r.distance(target) < 0.05);

        // Above the middle of the screen points upwards in the world.
        const upper = Ray.throughPixel(inv, .init(width / 2, 10), width, height, clip).?;
        try testing.expect(upper.direction.y > 0);
    }

    // A camera matrix that cannot be undone gives no ray.
    try testing.expect(Ray.throughPixel(.zero, .init(1, 1), 800, 600, .gl) == null);
}

test "printing" {
    var buf: [256]u8 = undefined;

    var w = std.Io.Writer.fixed(&buf);
    try w.print("{f}", .{unit_box});
    try testing.expectEqualStrings(
        "box (-1.000, -1.000, -1.000) to (1.000, 1.000, 1.000)",
        w.buffered(),
    );

    var w2 = std.Io.Writer.fixed(&buf);
    try w2.print("{f}", .{Aabb.empty});
    try testing.expectEqualStrings("empty box", w2.buffered());

    var w3 = std.Io.Writer.fixed(&buf);
    try w3.print("{f}", .{Sphere.init(.zero, 2)});
    try testing.expectEqualStrings("sphere (0.000, 0.000, 0.000) r 2.000", w3.buffered());

    var w4 = std.Io.Writer.fixed(&buf);
    try w4.print("{f}", .{Plane.fromPointNormal(.zero, .unit_y)});
    try testing.expectEqualStrings("plane (0.000, 1.000, 0.000) d 0.000", w4.buffered());

    var w5 = std.Io.Writer.fixed(&buf);
    try w5.print("{f}", .{Ray.init(.zero, .unit_x)});
    try testing.expectEqualStrings(
        "ray from (0.000, 0.000, 0.000) along (1.000, 0.000, 0.000)",
        w5.buffered(),
    );
}
