// SPDX-License-Identifier: BSL-1.0
// The C3 module against the C header: its types the C structs byte for byte,
// and its answers the bits the header's own functions give, compiled inline
// from C (-ffp-contract=off) - for every piece, and through every function
// of the C library that does what the C library does (sin, cos, tan, acos,
// asin, atan2, fmod, exp2). Run with `zig build test-c3 -Dc3c=<path to c3c>`.
module fluxion::foundation::math::tests;
import fluxion::foundation::math;
import std::core::test;

// sizeof and offsetof of the C header's types.
$assert Vec2::size == 8 && Vec3::size == 12 && Vec4::size == 16 && Quat::size == 16;
$assert Mat2::size == 16 && Mat3::size == 36 && Mat4::size == 64 && Euler::size == 12;
$assert Transform::size == 40 && $reflect(Transform.rotation).offset == 12 && $reflect(Transform.scale).offset == 28;
$assert Aabb::size == 24 && $reflect(Aabb.max).offset == 12;
$assert Sphere::size == 16 && $reflect(Sphere.radius).offset == 12;
$assert Plane::size == 16 && $reflect(Plane.d).offset == 12;
$assert Ray::size == 24 && $reflect(Ray.direction).offset == 12;
$assert Frustum::size == 96 && TriangleHit::size == 16 && $reflect(TriangleHit.front_facing).offset == 12;
$assert Clip::size == 8 && $reflect(Clip.flip_y).offset == 4 && $reflect(Clip.reverse_z).offset == 5;
$assert PerspectiveDesc::size == 28 && $reflect(PerspectiveDesc.clip).offset == 16 && $reflect(PerspectiveDesc.handedness).offset == 24;
$assert InfinitePerspectiveDesc::size == 24 && $reflect(InfinitePerspectiveDesc.clip).offset == 12 && $reflect(InfinitePerspectiveDesc.handedness).offset == 20;
$assert BoxProjection::size == 36 && $reflect(BoxProjection.clip).offset == 24 && $reflect(BoxProjection.handedness).offset == 32;
$assert Ease::size == 4 && Containment::size == 4 && PlaneSide::size == 4 && Handedness::size == 4 && Depth::size == 4;
$assert Ease::values.len == 31;

macro uint[*] @bits(value) => bitcast(value, uint[@sizeof(value) / 4]);

fn void what_c_and_csharp_check() @test
{
	assert(math::abi_version() == math::ABI_VERSION);
	assert(math::approx(math::vec3_make(3, 4, 0).len(), 5));
	test::@error((Vec3){ 0, 0, 0 }.try_norm(), math::DEGENERATE);
	Vec3 v = { 3, 4, 0 };
	assert((v + (Vec3){ 1, 1, 1 }).approx_eql({ 4, 5, 1 }));
	assert(((Vec3){ 1, 0, 0 }).cross({ 0, 1, 0 }).approx_eql({ 0, 0, 1 }));

	Quat q = math::quat_from_euler(0.3, -1.1, 0.7);
	Mat4 m = math::mat4_from_trs({ 1, 2, 3 }, q, math::vec3_splat(2));
	assert((m * m.inverse()!!).approx_eql(math::mat4_identity()));
	assert(math::transform_from_mat4(m).approx_eql(math::transform_make({ 1, 2, 3 }, q, { 2, 2, 2 })));
	assert((q * (Vec3){ 1, 0, 0 }).approx_eql(m.mul_dir({ 1, 0, 0 }) * 0.5));

	PerspectiveDesc p = { math::radians(60), 1, 1, 100, math::clip_d3d(), RIGHT_HANDED };
	Mat4 vp = math::perspective(p) * math::look_at({ 0, 0, 10 }, { 0, 0, 0 }, { 0, 1, 0 }, RIGHT_HANDED);
	Frustum f = math::frustum_from_view_projection(vp, math::clip_d3d());
	assert(f.test_aabb(math::aabb_make(math::vec3_splat(-1), math::vec3_splat(1))) == INSIDE);
	assert(f.test_sphere(math::sphere_make({ 0, 0, 200 }, 1)) == OUTSIDE);

	Aabb box = math::aabb_from_points({ { 1, 0, 0 }, { -1, 2, 0 }, { 0, 0, 3 } });
	assert(box.min.approx_eql({ -1, 0, 0 }) && box.max.approx_eql({ 1, 2, 3 }));
	assert(box.corners()[7].approx_eql(box.max));
	assert(math::approx(math::ray_make({ 0, 1, 10 }, { 0, 0, -1 }).intersect_aabb(box)!!, 7));
	test::@error(math::ray_make({ 0, 9, 10 }, { 0, 0, -1 }).intersect_aabb(box), math::MISS);
	assert(Ease.BOUNCE_OUT.apply(1) == 1 && Ease.BACK_IN.overshoots());
	assert(math::approx(math::wrap_angle(3 * math::PI), -math::PI));
	float[2] depth = math::clip_vulkan().depth_range();
	assert(depth[0] == 0 && depth[1] == 1);
}

fn void the_bits_the_header_gives() @test
{
	Quat q = math::quat_from_euler(0.3, -1.1, 0.7);
	Mat4 m = math::mat4_from_trs({ 1, 2, 3 }, q, math::vec3_splat(2));
	assert(@bits(q) == { 0xBD6BAF0C, 0xBF0777AD, 0x3EB98F21, 0x3F43DB1E });
	assert(@bits(m) == { 0x3EB58420, 0x3F9D8DC9, 0x3FC49AE4, 0x00000000, 0xBF7CBFD3, 0x3FBB0DF4, 0xBF717677, 0x00000000,
	                     0xBFD9F58C, 0xBF174E6F, 0x3F5DDE52, 0x00000000, 0x3F800000, 0x40000000, 0x40400000, 0x3F800000 });
	assert(@bits(m.inverse()!!) == { 0x3DB5841E, 0xBE7CBFCF, 0xBED9F58B, 0x00000000, 0x3E9D8DC6, 0x3EBB0DF2, 0xBE174E70, 0x00000000,
	                                 0x3EC49AE0, 0xBE717675, 0x3E5DDE52, 0x80000000, 0xBFED934D, 0x3E64EB68, 0x3D91D9FE, 0x3F800000 });
	assert(@bits(math::transform_from_mat4(m)) == { 0x3F800000, 0x40000000, 0x40400000, 0xBD6BAF0D, 0xBF0777AD, 0x3EB98F22, 0x3F43DB1D,
	                                                0x40000001, 0x40000000, 0x40000000 });
	assert(@bits(q.to_euler()) == { 0x3E99999C, 0xBF8CCCCE, 0x3F333334 });
	assert(@bits(q.slerp(math::quat_from_axis_angle({ 0, 1, 0 }, 2.5), 0.3)) == { 0xBD41766B, 0xBF4F5A24, 0x3E985141, 0x3F00D213 });

	PerspectiveDesc p = { math::radians(60), 1.5, 0.1, 100, math::clip_vulkan(), RIGHT_HANDED };
	assert(@bits(math::perspective(p)) == { 0x3F93CD3B, 0x80000000, 0x00000000, 0x00000000, 0x00000000, 0xBFDDB3D8, 0x00000000, 0x00000000,
	                                        0x00000000, 0x80000000, 0xBF8020CD, 0xBF800000, 0x00000000, 0x80000000, 0xBDCD0148, 0x00000000 });
	assert(@bits(math::look_at({ 3, 4, 10 }, { 0, 1, 0 }, { 0, 1, 0 }, LEFT_HANDED)) == {
		0xBF75341B, 0xBDA28635, 0xBE8D6677, 0x00000000, 0x00000000, 0x3F760B2F, 0xBE8D6677, 0x00000000,
		0x3E931F43, 0xBE876FD8, 0xBF6BAAC7, 0x00000000, 0x80000000, 0xBF760B30, 0x41323926, 0x3F800000 });
	assert(@bits(((Vec2){ 3, -2 }).rotate(0.9)) == { 0x405B9D6E, 0x3F8DAA57 });
	assert(@bits(((Vec3){ 1, 2, 3 }).angle_between({ -2, 0.5, 1 })) == { 0x3FAAEC7D });
	assert(@bits(((Vec3){ 1, 2, 3 }).norm()) == { 0x3E88D677, 0x3F08D677, 0x3F4D41B2 });
	assert(@bits(math::wrap_angle(7.5)) == { 0x3F9BC096 });
	assert(@bits(math::damp(1, 5, 0.25, 0.016)) == { 0x3F963774 });
	assert(@bits(Ease.ELASTIC_OUT.apply(0.37)) == { 0x3F7DF0E4 });
	assert(@bits(math::aabb_make(math::vec3_splat(-1), { 1, 2, 3 }).transformed(m)) == {
		0xC0CE0060, 0xC01DC8B2, 0xBFA50084, 0x40816DA0, 0x40D7D43A, 0x41014474 });

	TriangleHit hit = math::ray_make({ 0.2, 0.3, 5 }, { 0, 0, -1 }).intersect_triangle({ 0, 0, 0 }, { 1, 0, 0 }, { 0, 1, 0 })!!;
	assert(@bits(hit.t) == { 0x40A00000 } && @bits(hit.u) == { 0x3E4CCCCD } && @bits(hit.v) == { 0x3E99999A } && hit.front_facing);
}
