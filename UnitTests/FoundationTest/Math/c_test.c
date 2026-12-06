/* SPDX-License-Identifier: BSL-1.0 */

/* The header from C: that it compiles clean at -Wpedantic, and a few
 * results a C caller would check first. The Zig tests in src/ go through
 * every function. */
#include "fluxion_test.h"
#include "fluxion_math.h"
#include <stdio.h>

int main(void) {
    FX_CHECK(fx_math_abi_version() == FX_MATH_ABI_VERSION);
    FX_CHECK(fx_approx(fx_vec3_len(fx_vec3_make(3, 4, 0)), 5));
    fx_vec3 n;
    FX_CHECK(!fx_vec3_try_norm(fx_vec3_make(0, 0, 0), &n));
    fx_mat4 m = fx_mat4_from_trs(fx_vec3_make(1, 2, 3), fx_quat_from_euler(0.3f, -1.1f, 0.7f), fx_vec3_splat(2));
    fx_mat4 inv;
    FX_CHECK(fx_mat4_inverse(m, &inv));
    FX_CHECK(fx_mat4_approx_eql(fx_mat4_mul(m, inv), fx_mat4_identity()));
    fx_transform t = fx_transform_from_mat4(m);
    FX_CHECK(fx_transform_approx_eql(t, fx_transform_make(fx_vec3_make(1, 2, 3), fx_quat_from_euler(0.3f, -1.1f, 0.7f), fx_vec3_splat(2))));
    fx_perspective_desc p = { fx_radians(60), 1, 1, 100, fx_clip_d3d(), FX_RIGHT_HANDED };
    fx_mat4 vp = fx_mat4_mul(fx_perspective(p), fx_look_at(fx_vec3_make(0, 0, 10), fx_vec3_make(0, 0, 0), fx_vec3_make(0, 1, 0), FX_RIGHT_HANDED));
    fx_frustum f = fx_frustum_from_view_projection(vp, fx_clip_d3d());
    FX_CHECK(fx_frustum_test_aabb(&f, fx_aabb_make(fx_vec3_splat(-1), fx_vec3_splat(1))) == FX_INSIDE);
    FX_CHECK(fx_frustum_test_sphere(&f, fx_sphere_make(fx_vec3_make(0, 0, 200), 1)) == FX_OUTSIDE);
    FX_CHECK(fx_ease_apply(FX_EASE_BOUNCE_OUT, 1) == 1);
    FX_CHECK(fx_approx(fx_wrap_angle(3 * FX_PI), -FX_PI));
    return fx_test_result("fluxion_math.h");
}
