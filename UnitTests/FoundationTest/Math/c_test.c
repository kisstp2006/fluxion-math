/* SPDX-License-Identifier: BSL-1.0 */

/* The header from C: that it compiles clean at -Wpedantic, and a few
 * results a C caller would check first. The Zig tests in src/ go through
 * every function. */
#include "fluxion_test.h"
#include "fluxion_math.h"
#include <stdio.h>

int main(void) {
    FX_CHECK(fx_math_abi_version() == FX_MATH_ABI_VERSION);
    FX_CHECK(fx_math_approx(fx_math_vec3_len(fx_math_vec3_make(3, 4, 0)), 5));
    fx_math_vec3 n;
    FX_CHECK(!fx_math_vec3_try_norm(fx_math_vec3_make(0, 0, 0), &n));
    fx_math_mat4 m = fx_math_mat4_from_trs(fx_math_vec3_make(1, 2, 3), fx_math_quat_from_euler(0.3f, -1.1f, 0.7f), fx_math_vec3_splat(2));
    fx_math_mat4 inv;
    FX_CHECK(fx_math_mat4_inverse(m, &inv));
    FX_CHECK(fx_math_mat4_approx_eql(fx_math_mat4_mul(m, inv), fx_math_mat4_identity()));
    fx_math_transform t = fx_math_transform_from_mat4(m);
    FX_CHECK(fx_math_transform_approx_eql(t, fx_math_transform_make(fx_math_vec3_make(1, 2, 3), fx_math_quat_from_euler(0.3f, -1.1f, 0.7f), fx_math_vec3_splat(2))));
    fx_math_perspective_desc p = { fx_math_radians(60), 1, 1, 100, fx_math_clip_d3d(), FX_MATH_RIGHT_HANDED };
    fx_math_mat4 vp = fx_math_mat4_mul(fx_math_perspective(p), fx_math_look_at(fx_math_vec3_make(0, 0, 10), fx_math_vec3_make(0, 0, 0), fx_math_vec3_make(0, 1, 0), FX_MATH_RIGHT_HANDED));
    fx_math_frustum f = fx_math_frustum_from_view_projection(vp, fx_math_clip_d3d());
    FX_CHECK(fx_math_frustum_test_aabb(&f, fx_math_aabb_make(fx_math_vec3_splat(-1), fx_math_vec3_splat(1))) == FX_MATH_INSIDE);
    FX_CHECK(fx_math_frustum_test_sphere(&f, fx_math_sphere_make(fx_math_vec3_make(0, 0, 200), 1)) == FX_MATH_OUTSIDE);
    FX_CHECK(fx_math_ease_apply(FX_MATH_EASE_BOUNCE_OUT, 1) == 1);
    FX_CHECK(fx_math_approx(fx_math_wrap_angle(3 * FX_MATH_PI), -FX_MATH_PI));
    return fx_test_result("fluxion_math.h");
}
