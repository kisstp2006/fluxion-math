// SPDX-License-Identifier: BSL-1.0
#include "fluxion_math.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define REQUIRE(x)                                                                                 \
    do {                                                                                           \
        if (!(x)) {                                                                                \
            fprintf(stderr, "line %d: %s\n", __LINE__, #x);                                        \
            exit(1);                                                                               \
        }                                                                                          \
    } while (0)
int main(void) {
    _Static_assert(sizeof(fxm_vec3) == 12, "vec3 layout");
    _Static_assert(sizeof(fxm_mat4) == 64, "mat4 layout");
    _Static_assert(sizeof(fxm_transform) == 40, "transform layout");
    REQUIRE(fxm_abi_version() == 1);
    fxm_vec3 x = {1, 0, 0}, y = {0, 1, 0}, z;
    fxm_vec3_cross(&z, &x, &y);
    REQUIRE(z.x == 0 && z.y == 0 && z.z == 1);
    fxm_vec3_cross(&x, &x, &y);
    REQUIRE(x.z == 1);
    fxm_vec3 zero = {0, 0, 0}, saved = x;
    REQUIRE(!fxm_vec3_try_norm(&x, &zero));
    REQUIRE(!memcmp(&x, &saved, sizeof(x)));
    fxm_quat rotation;
    fxm_quat_from_euler(&rotation, 0.3f, 0.7f, -0.2f);
    fxm_vec3 pos = {3, 4, 5}, scale = {2, 3, 4}, point = {1, 2, 3}, world, restored;
    fxm_mat4 m, inverse, product;
    fxm_mat4_from_trs(&m, &pos, &rotation, &scale);
    REQUIRE(fxm_mat4_inverse(&inverse, &m));
    fxm_mat4_mul(&product, &m, &inverse);
    float values[16];
    memcpy(values, &product, sizeof(values));
    for (size_t i = 0; i < 16; i++)
        REQUIRE(fabsf(values[i] - (i % 5 == 0 ? 1.0f : 0.0f)) < 1e-4f);
    fxm_mat4_mul_point(&world, &m, &point);
    fxm_mat4_mul_point(&restored, &inverse, &world);
    REQUIRE(fxm_vec3_approx_eql(&point, &restored));
    fxm_mat4 singular = {0};
    inverse = m;
    REQUIRE(!fxm_mat4_inverse(&inverse, &singular));
    REQUIRE(!memcmp(&inverse, &m, sizeof(m)));
    fxm_vec3 points[3] = {{1, 2, 3}, {-1, 7, 2}, {3, 0, 0}};
    fxm_aabb box;
    fxm_aabb_from_points(&box, points, 3);
    REQUIRE(box.min.x == -1 && box.max.y == 7);
    fxm_sphere sphere;
    fxm_sphere_from_points(&sphere, points, 3);
    for (size_t i = 0; i < 3; i++)
        REQUIRE(fxm_sphere_contains(&sphere, &points[i]));
    fxm_aabb_from_points(&box, NULL, 0);
    REQUIRE(fxm_aabb_is_empty(&box));
    for (uint32_t kind = 0; kind < 31; kind++) {
        REQUIRE(fabsf(fxm_ease_apply(kind, 0)) < 1e-6f);
        REQUIRE(fabsf(fxm_ease_apply(kind, 1) - 1) < 1e-6f);
    }
    REQUIRE(isnan(fxm_ease_apply(31, 0.5f)));
    puts("C Math: layout, aliasing, inverses, optional outputs and geometry passed");
    return 0;
}
