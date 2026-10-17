pub const PlaneClass = enum { front, back, on };
// SPDX-License-Identifier: BSL-1.0
const bridge = @import("c.zig");
const native = bridge.api;

const std = @import("std");

const scalar = @import("scalars.zig");
const vec = @import("vectors.zig");
const mat = @import("matrices.zig");
const proj = @import("projections.zig");

const Vec3 = vec.Vec3;
const Vec4 = vec.Vec4;
const Mat4 = mat.Mat4;

pub const Containment = enum {
    outside,

    intersecting,

    inside,
};

pub const Aabb = extern struct {
    min: Vec3,
    max: Vec3,

    pub const empty: Aabb = .{
        .min = .splat(std.math.inf(f32)),
        .max = .splat(-std.math.inf(f32)),
    };

    pub const infinite: Aabb = .{
        .min = .splat(-std.math.inf(f32)),
        .max = .splat(std.math.inf(f32)),
    };

    pub inline fn init(min_corner: Vec3, max_corner: Vec3) Aabb {
        return .{ .min = min_corner, .max = max_corner };
    }

    pub inline fn fromCenterExtents(centre: Vec3, half_size: Vec3) Aabb {
        const c_centre = bridge.convert(native.fxm_vec3, centre);
        const c_half_size = bridge.convert(native.fxm_vec3, half_size);
        if (@inComptime()) return bridge.convert(Aabb, native.m_aabb_from_center_extents(c_centre, c_half_size));
        var out: native.fxm_aabb = undefined;
        native.fxm_aabb_from_center_extents(&out, &c_centre, &c_half_size);
        return bridge.convert(Aabb, out);
    }

    pub fn fromPoints(points: []const Vec3) Aabb {
        if (@inComptime()) return bridge.convert(Aabb, native.m_aabb_from_points(@ptrCast(points.ptr), points.len));
        var out: native.fxm_aabb = undefined;
        native.fxm_aabb_from_points(&out, @ptrCast(points.ptr), points.len);
        return bridge.convert(Aabb, out);
    }

    pub inline fn center(self: Aabb) Vec3 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_aabb_center(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_aabb_center(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn extents(self: Aabb) Vec3 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_aabb_extents(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_aabb_extents(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub inline fn size(self: Aabb) Vec3 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_aabb_size(c_self));
        var out: native.fxm_vec3 = undefined;
        native.fxm_aabb_size(&out, &c_self);
        return bridge.convert(Vec3, out);
    }

    pub fn isEmpty(self: Aabb) bool {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const out = if (@inComptime()) native.m_aabb_is_empty(c_self) else native.fxm_aabb_is_empty(&c_self);
        return bridge.convert(bool, out);
    }

    pub fn volume(self: Aabb) f32 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const out = if (@inComptime()) native.m_aabb_volume(c_self) else native.fxm_aabb_volume(&c_self);
        return bridge.convert(f32, out);
    }

    pub fn surfaceArea(self: Aabb) f32 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const out = if (@inComptime()) native.m_aabb_surface_area(c_self) else native.fxm_aabb_surface_area(&c_self);
        return bridge.convert(f32, out);
    }

    pub fn corners(self: Aabb) [8]Vec3 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        if (@inComptime()) return bridge.convert([8]Vec3, native.m_aabb_corners(c_self).values);
        var out: native.fxm_corners = undefined;
        native.fxm_aabb_corners(&out, &c_self);
        return bridge.convert([8]Vec3, out.values);
    }

    pub fn contains(self: Aabb, p: Vec3) bool {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_aabb_contains(c_self, c_p) else native.fxm_aabb_contains(&c_self, &c_p);
        return bridge.convert(bool, out);
    }

    pub fn containsAabb(self: Aabb, other: Aabb) bool {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const c_other = bridge.convert(native.fxm_aabb, other);
        const out = if (@inComptime()) native.m_aabb_contains_aabb(c_self, c_other) else native.fxm_aabb_contains_aabb(&c_self, &c_other);
        return bridge.convert(bool, out);
    }

    pub fn intersects(a: Aabb, b: Aabb) bool {
        const c_a = bridge.convert(native.fxm_aabb, a);
        const c_b = bridge.convert(native.fxm_aabb, b);
        const out = if (@inComptime()) native.m_aabb_intersects(c_a, c_b) else native.fxm_aabb_intersects(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub inline fn expand(self: Aabb, p: Vec3) Aabb {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        if (@inComptime()) return bridge.convert(Aabb, native.m_aabb_expand(c_self, c_p));
        var out: native.fxm_aabb = undefined;
        native.fxm_aabb_expand(&out, &c_self, &c_p);
        return bridge.convert(Aabb, out);
    }

    pub inline fn grow(self: Aabb, amount: f32) Aabb {
        const c_self = bridge.convert(native.fxm_aabb, self);
        if (@inComptime()) return bridge.convert(Aabb, native.m_aabb_grow(c_self, bridge.convert(f32, amount)));
        var out: native.fxm_aabb = undefined;
        native.fxm_aabb_grow(&out, &c_self, bridge.convert(f32, amount));
        return bridge.convert(Aabb, out);
    }

    pub inline fn unionWith(a: Aabb, b: Aabb) Aabb {
        const c_a = bridge.convert(native.fxm_aabb, a);
        const c_b = bridge.convert(native.fxm_aabb, b);
        if (@inComptime()) return bridge.convert(Aabb, native.m_aabb_union_with(c_a, c_b));
        var out: native.fxm_aabb = undefined;
        native.fxm_aabb_union_with(&out, &c_a, &c_b);
        return bridge.convert(Aabb, out);
    }

    pub inline fn intersection(a: Aabb, b: Aabb) Aabb {
        const c_a = bridge.convert(native.fxm_aabb, a);
        const c_b = bridge.convert(native.fxm_aabb, b);
        if (@inComptime()) return bridge.convert(Aabb, native.m_aabb_intersection(c_a, c_b));
        var out: native.fxm_aabb = undefined;
        native.fxm_aabb_intersection(&out, &c_a, &c_b);
        return bridge.convert(Aabb, out);
    }

    pub inline fn closestPoint(self: Aabb, p: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        if (@inComptime()) return bridge.convert(Vec3, native.m_aabb_closest_point(c_self, c_p));
        var out: native.fxm_vec3 = undefined;
        native.fxm_aabb_closest_point(&out, &c_self, &c_p);
        return bridge.convert(Vec3, out);
    }

    pub inline fn distance(self: Aabb, p: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_aabb_distance(c_self, c_p) else native.fxm_aabb_distance(&c_self, &c_p);
        return bridge.convert(f32, out);
    }

    pub inline fn distanceSq(self: Aabb, p: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_aabb_distance_sq(c_self, c_p) else native.fxm_aabb_distance_sq(&c_self, &c_p);
        return bridge.convert(f32, out);
    }

    pub fn transformed(self: Aabb, m: Mat4) Aabb {
        const c_self = bridge.convert(native.fxm_aabb, self);
        const c_m = bridge.convert(native.fxm_mat4, m);
        if (@inComptime()) return bridge.convert(Aabb, native.m_aabb_transformed(c_self, c_m));
        var out: native.fxm_aabb = undefined;
        native.fxm_aabb_transformed(&out, &c_self, &c_m);
        return bridge.convert(Aabb, out);
    }

    pub fn eql(a: Aabb, b: Aabb) bool {
        const c_a = bridge.convert(native.fxm_aabb, a);
        const c_b = bridge.convert(native.fxm_aabb, b);
        const out = if (@inComptime()) native.m_aabb_eql(c_a, c_b) else native.fxm_aabb_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn approxEql(a: Aabb, b: Aabb) bool {
        const c_a = bridge.convert(native.fxm_aabb, a);
        const c_b = bridge.convert(native.fxm_aabb, b);
        const out = if (@inComptime()) native.m_aabb_approx_eql(c_a, c_b) else native.fxm_aabb_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn format(self: Aabb, w: *std.Io.Writer) std.Io.Writer.Error!void {
        if (self.isEmpty()) {
            try w.writeAll("empty box");
            return;
        }
        try w.print("box {f} to {f}", .{ self.min, self.max });
    }
};

pub const Sphere = extern struct {
    center: Vec3,
    radius: f32,

    pub const empty: Sphere = .{ .center = .zero, .radius = -1 };

    pub inline fn init(centre: Vec3, r: f32) Sphere {
        return .{ .center = centre, .radius = r };
    }

    pub fn fromPoints(points: []const Vec3) Sphere {
        if (@inComptime()) return bridge.convert(Sphere, native.m_sphere_from_points(@ptrCast(points.ptr), points.len));
        var out: native.fxm_sphere = undefined;
        native.fxm_sphere_from_points(&out, @ptrCast(points.ptr), points.len);
        return bridge.convert(Sphere, out);
    }

    pub fn fromAabb(box: Aabb) Sphere {
        const c_box = bridge.convert(native.fxm_aabb, box);
        if (@inComptime()) return bridge.convert(Sphere, native.m_sphere_from_aabb(c_box));
        var out: native.fxm_sphere = undefined;
        native.fxm_sphere_from_aabb(&out, &c_box);
        return bridge.convert(Sphere, out);
    }

    pub fn aabb(self: Sphere) Aabb {
        const c_self = bridge.convert(native.fxm_sphere, self);
        if (@inComptime()) return bridge.convert(Aabb, native.m_sphere_aabb(c_self));
        var out: native.fxm_aabb = undefined;
        native.fxm_sphere_aabb(&out, &c_self);
        return bridge.convert(Aabb, out);
    }

    pub inline fn isEmpty(self: Sphere) bool {
        const c_self = bridge.convert(native.fxm_sphere, self);
        const out = if (@inComptime()) native.m_sphere_is_empty(c_self) else native.fxm_sphere_is_empty(&c_self);
        return bridge.convert(bool, out);
    }

    pub inline fn contains(self: Sphere, p: Vec3) bool {
        const c_self = bridge.convert(native.fxm_sphere, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_sphere_contains(c_self, c_p) else native.fxm_sphere_contains(&c_self, &c_p);
        return bridge.convert(bool, out);
    }

    pub fn containsSphere(self: Sphere, other: Sphere) bool {
        const c_self = bridge.convert(native.fxm_sphere, self);
        const c_other = bridge.convert(native.fxm_sphere, other);
        const out = if (@inComptime()) native.m_sphere_contains_sphere(c_self, c_other) else native.fxm_sphere_contains_sphere(&c_self, &c_other);
        return bridge.convert(bool, out);
    }

    pub fn intersects(a: Sphere, b: Sphere) bool {
        const c_a = bridge.convert(native.fxm_sphere, a);
        const c_b = bridge.convert(native.fxm_sphere, b);
        const out = if (@inComptime()) native.m_sphere_intersects(c_a, c_b) else native.fxm_sphere_intersects(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn intersectsAabb(self: Sphere, box: Aabb) bool {
        const c_self = bridge.convert(native.fxm_sphere, self);
        const c_box = bridge.convert(native.fxm_aabb, box);
        const out = if (@inComptime()) native.m_sphere_intersects_aabb(c_self, c_box) else native.fxm_sphere_intersects_aabb(&c_self, &c_box);
        return bridge.convert(bool, out);
    }

    pub fn closestPoint(self: Sphere, p: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_sphere, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        if (@inComptime()) return bridge.convert(Vec3, native.m_sphere_closest_point(c_self, c_p));
        var out: native.fxm_vec3 = undefined;
        native.fxm_sphere_closest_point(&out, &c_self, &c_p);
        return bridge.convert(Vec3, out);
    }

    pub inline fn distance(self: Sphere, p: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_sphere, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_sphere_distance(c_self, c_p) else native.fxm_sphere_distance(&c_self, &c_p);
        return bridge.convert(f32, out);
    }

    pub fn transformed(self: Sphere, m: Mat4) Sphere {
        const c_self = bridge.convert(native.fxm_sphere, self);
        const c_m = bridge.convert(native.fxm_mat4, m);
        if (@inComptime()) return bridge.convert(Sphere, native.m_sphere_transformed(c_self, c_m));
        var out: native.fxm_sphere = undefined;
        native.fxm_sphere_transformed(&out, &c_self, &c_m);
        return bridge.convert(Sphere, out);
    }

    pub fn eql(a: Sphere, b: Sphere) bool {
        const c_a = bridge.convert(native.fxm_sphere, a);
        const c_b = bridge.convert(native.fxm_sphere, b);
        const out = if (@inComptime()) native.m_sphere_eql(c_a, c_b) else native.fxm_sphere_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn approxEql(a: Sphere, b: Sphere) bool {
        const c_a = bridge.convert(native.fxm_sphere, a);
        const c_b = bridge.convert(native.fxm_sphere, b);
        const out = if (@inComptime()) native.m_sphere_approx_eql(c_a, c_b) else native.fxm_sphere_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn format(self: Sphere, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("sphere {f} r {d:.3}", .{ self.center, self.radius });
    }
};

pub const Plane = extern struct {
    normal: Vec3,
    d: f32,

    pub inline fn init(unit_normal: Vec3, distance_from_origin: f32) Plane {
        return .{ .normal = unit_normal, .d = distance_from_origin };
    }

    pub fn fromPointNormal(point: Vec3, normal: Vec3) Plane {
        const c_point = bridge.convert(native.fxm_vec3, point);
        const c_normal = bridge.convert(native.fxm_vec3, normal);
        if (@inComptime()) return bridge.convert(Plane, native.m_plane_from_point_normal(c_point, c_normal));
        var out: native.fxm_plane = undefined;
        native.fxm_plane_from_point_normal(&out, &c_point, &c_normal);
        return bridge.convert(Plane, out);
    }

    pub fn fromPoints(a: Vec3, b: Vec3, c: Vec3) Plane {
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        const c_c = bridge.convert(native.fxm_vec3, c);
        if (@inComptime()) return bridge.convert(Plane, native.m_plane_from_points(c_a, c_b, c_c));
        var out: native.fxm_plane = undefined;
        native.fxm_plane_from_points(&out, &c_a, &c_b, &c_c);
        return bridge.convert(Plane, out);
    }

    pub fn normalized(self: Plane) Plane {
        const c_self = bridge.convert(native.fxm_plane, self);
        if (@inComptime()) return bridge.convert(Plane, native.m_plane_normalized(c_self));
        var out: native.fxm_plane = undefined;
        native.fxm_plane_normalized(&out, &c_self);
        return bridge.convert(Plane, out);
    }

    pub inline fn distance(self: Plane, p: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_plane, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_plane_distance(c_self, c_p) else native.fxm_plane_distance(&c_self, &c_p);
        return bridge.convert(f32, out);
    }

    pub fn classify(self: Plane, p: Vec3, tolerance: f32) PlaneClass {
        const c_self = bridge.convert(native.fxm_plane, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_plane_classify(c_self, c_p, bridge.convert(f32, tolerance)) else native.fxm_plane_classify(&c_self, &c_p, bridge.convert(f32, tolerance));
        return bridge.convert(PlaneClass, out);
    }

    pub inline fn project(self: Plane, p: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_plane, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        if (@inComptime()) return bridge.convert(Vec3, native.m_plane_project(c_self, c_p));
        var out: native.fxm_vec3 = undefined;
        native.fxm_plane_project(&out, &c_self, &c_p);
        return bridge.convert(Vec3, out);
    }

    pub inline fn reflectPoint(self: Plane, p: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_plane, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        if (@inComptime()) return bridge.convert(Vec3, native.m_plane_reflect_point(c_self, c_p));
        var out: native.fxm_vec3 = undefined;
        native.fxm_plane_reflect_point(&out, &c_self, &c_p);
        return bridge.convert(Vec3, out);
    }

    pub inline fn flipped(self: Plane) Plane {
        const c_self = bridge.convert(native.fxm_plane, self);
        if (@inComptime()) return bridge.convert(Plane, native.m_plane_flipped(c_self));
        var out: native.fxm_plane = undefined;
        native.fxm_plane_flipped(&out, &c_self);
        return bridge.convert(Plane, out);
    }

    pub fn approxEql(a: Plane, b: Plane) bool {
        const c_a = bridge.convert(native.fxm_plane, a);
        const c_b = bridge.convert(native.fxm_plane, b);
        const out = if (@inComptime()) native.m_plane_approx_eql(c_a, c_b) else native.fxm_plane_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn format(self: Plane, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("plane {f} d {d:.3}", .{ self.normal, self.d });
    }
};

pub const TriangleHit = struct {
    t: f32,

    u: f32,
    v: f32,

    front_facing: bool,
};

pub const Ray = extern struct {
    origin: Vec3,
    direction: Vec3,

    const parallel_epsilon: f32 = 1e-7;

    pub fn init(origin: Vec3, direction: Vec3) Ray {
        return .{ .origin = origin, .direction = direction.norm() };
    }

    pub fn between(from: Vec3, to: Vec3) Ray {
        const c_from = bridge.convert(native.fxm_vec3, from);
        const c_to = bridge.convert(native.fxm_vec3, to);
        if (@inComptime()) return bridge.convert(Ray, native.m_ray_between(c_from, c_to));
        var out: native.fxm_ray = undefined;
        native.fxm_ray_between(&out, &c_from, &c_to);
        return bridge.convert(Ray, out);
    }

    pub inline fn at(self: Ray, t: f32) Vec3 {
        const c_self = bridge.convert(native.fxm_ray, self);
        if (@inComptime()) return bridge.convert(Vec3, native.m_ray_at(c_self, bridge.convert(f32, t)));
        var out: native.fxm_vec3 = undefined;
        native.fxm_ray_at(&out, &c_self, bridge.convert(f32, t));
        return bridge.convert(Vec3, out);
    }

    pub fn closestPoint(self: Ray, p: Vec3) Vec3 {
        const c_self = bridge.convert(native.fxm_ray, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        if (@inComptime()) return bridge.convert(Vec3, native.m_ray_closest_point(c_self, c_p));
        var out: native.fxm_vec3 = undefined;
        native.fxm_ray_closest_point(&out, &c_self, &c_p);
        return bridge.convert(Vec3, out);
    }

    pub inline fn distance(self: Ray, p: Vec3) f32 {
        const c_self = bridge.convert(native.fxm_ray, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_ray_distance(c_self, c_p) else native.fxm_ray_distance(&c_self, &c_p);
        return bridge.convert(f32, out);
    }

    pub fn intersectPlane(self: Ray, plane: Plane) ?f32 {
        const c_self = bridge.convert(native.fxm_ray, self);
        const c_plane = bridge.convert(native.fxm_plane, plane);
        var out: f32 = undefined;
        const valid = if (@inComptime()) native.m_ray_intersect_plane(&out, c_self, c_plane) else native.fxm_ray_intersect_plane(&out, &c_self, &c_plane);
        return if (valid != 0) bridge.convert(f32, out) else null;
    }

    pub fn intersectSphere(self: Ray, sphere: Sphere) ?f32 {
        const c_self = bridge.convert(native.fxm_ray, self);
        const c_sphere = bridge.convert(native.fxm_sphere, sphere);
        var out: f32 = undefined;
        const valid = if (@inComptime()) native.m_ray_intersect_sphere(&out, c_self, c_sphere) else native.fxm_ray_intersect_sphere(&out, &c_self, &c_sphere);
        return if (valid != 0) bridge.convert(f32, out) else null;
    }

    pub fn intersectAabb(self: Ray, box: Aabb) ?f32 {
        const c_self = bridge.convert(native.fxm_ray, self);
        const c_box = bridge.convert(native.fxm_aabb, box);
        var out: f32 = undefined;
        const valid = if (@inComptime()) native.m_ray_intersect_aabb(&out, c_self, c_box) else native.fxm_ray_intersect_aabb(&out, &c_self, &c_box);
        return if (valid != 0) bridge.convert(f32, out) else null;
    }

    pub fn intersectTriangle(self: Ray, a: Vec3, b: Vec3, c: Vec3) ?TriangleHit {
        const c_self = bridge.convert(native.fxm_ray, self);
        const c_a = bridge.convert(native.fxm_vec3, a);
        const c_b = bridge.convert(native.fxm_vec3, b);
        const c_c = bridge.convert(native.fxm_vec3, c);
        var out: native.fxm_triangle_hit = undefined;
        const valid = if (@inComptime()) native.m_ray_intersect_triangle(&out, c_self, c_a, c_b, c_c) else native.fxm_ray_intersect_triangle(&out, &c_self, &c_a, &c_b, &c_c);
        return if (valid != 0) bridge.convert(TriangleHit, out) else null;
    }

    pub fn throughPixel(
        inverse_view_proj: Mat4,
        pixel: vec.Vec2,
        width: f32,
        height: f32,
        clip: proj.Clip,
    ) ?Ray {
        const c_inverse_view_proj = bridge.convert(native.fxm_mat4, inverse_view_proj);
        const c_pixel = bridge.convert(native.fxm_vec2, pixel);
        const c_clip = bridge.convert(native.fxm_clip, clip);
        var out: native.fxm_ray = undefined;
        const valid = if (@inComptime()) native.m_ray_through_pixel(&out, c_inverse_view_proj, c_pixel, bridge.convert(f32, width), bridge.convert(f32, height), c_clip) else native.fxm_ray_through_pixel(&out, &c_inverse_view_proj, &c_pixel, bridge.convert(f32, width), bridge.convert(f32, height), &c_clip);
        return if (valid != 0) bridge.convert(Ray, out) else null;
    }

    pub fn approxEql(a: Ray, b: Ray) bool {
        const c_a = bridge.convert(native.fxm_ray, a);
        const c_b = bridge.convert(native.fxm_ray, b);
        const out = if (@inComptime()) native.m_ray_approx_eql(c_a, c_b) else native.fxm_ray_approx_eql(&c_a, &c_b);
        return bridge.convert(bool, out);
    }

    pub fn format(self: Ray, w: *std.Io.Writer) std.Io.Writer.Error!void {
        try w.print("ray from {f} along {f}", .{ self.origin, self.direction });
    }
};

pub const Frustum = struct {
    planes: [6]Plane,

    pub const Side = enum(u3) {
        left = 0,
        right = 1,
        bottom = 2,
        top = 3,
        near = 4,
        far = 5,
    };

    pub fn fromViewProjection(m: Mat4, clip: proj.Clip) Frustum {
        const c_m = bridge.convert(native.fxm_mat4, m);
        const c_clip = bridge.convert(native.fxm_clip, clip);
        if (@inComptime()) return bridge.convert(Frustum, native.m_frustum_from_view_projection(c_m, c_clip));
        var out: native.fxm_frustum = undefined;
        native.fxm_frustum_from_view_projection(&out, &c_m, &c_clip);
        return bridge.convert(Frustum, out);
    }

    pub inline fn plane(self: Frustum, side: Side) Plane {
        const c_self = bridge.convert(native.fxm_frustum, self);
        if (@inComptime()) return bridge.convert(Plane, native.m_frustum_plane(c_self, bridge.convert(u32, side)));
        var out: native.fxm_plane = undefined;
        native.fxm_frustum_plane(&out, &c_self, bridge.convert(u32, side));
        return bridge.convert(Plane, out);
    }

    pub fn containsPoint(self: Frustum, p: Vec3) bool {
        const c_self = bridge.convert(native.fxm_frustum, self);
        const c_p = bridge.convert(native.fxm_vec3, p);
        const out = if (@inComptime()) native.m_frustum_contains_point(c_self, c_p) else native.fxm_frustum_contains_point(&c_self, &c_p);
        return bridge.convert(bool, out);
    }

    pub fn testSphere(self: Frustum, sphere: Sphere) Containment {
        const c_self = bridge.convert(native.fxm_frustum, self);
        const c_sphere = bridge.convert(native.fxm_sphere, sphere);
        const out = if (@inComptime()) native.m_frustum_test_sphere(c_self, c_sphere) else native.fxm_frustum_test_sphere(&c_self, &c_sphere);
        return bridge.convert(Containment, out);
    }

    pub fn testAabb(self: Frustum, box: Aabb) Containment {
        const c_self = bridge.convert(native.fxm_frustum, self);
        const c_box = bridge.convert(native.fxm_aabb, box);
        const out = if (@inComptime()) native.m_frustum_test_aabb(c_self, c_box) else native.fxm_frustum_test_aabb(&c_self, &c_box);
        return bridge.convert(Containment, out);
    }

    pub inline fn intersectsAabb(self: Frustum, box: Aabb) bool {
        const c_self = bridge.convert(native.fxm_frustum, self);
        const c_box = bridge.convert(native.fxm_aabb, box);
        const out = if (@inComptime()) native.m_frustum_intersects_aabb(c_self, c_box) else native.fxm_frustum_intersects_aabb(&c_self, &c_box);
        return bridge.convert(bool, out);
    }

    pub inline fn intersectsSphere(self: Frustum, sphere: Sphere) bool {
        const c_self = bridge.convert(native.fxm_frustum, self);
        const c_sphere = bridge.convert(native.fxm_sphere, sphere);
        const out = if (@inComptime()) native.m_frustum_intersects_sphere(c_self, c_sphere) else native.fxm_frustum_intersects_sphere(&c_self, &c_sphere);
        return bridge.convert(bool, out);
    }
};

const unit_box: Aabb = .init(.splat(-1), .splat(1));
