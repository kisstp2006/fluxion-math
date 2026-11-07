// SPDX-License-Identifier: BSL-1.0

//! Links the library for wasm32-freestanding, where there is no C library:
//! every function the header takes from one has to be found anyway.

const math = @import("fluxion_math");

export fn check(x: f32) f32 {
    const q = math.Quat.fromEuler(x, 0.5, 0.25);
    const e = q.toEuler();
    const p = math.proj.perspective(.{ .fov_y = x, .aspect = 1, .near = 1, .far = 10, .clip = .d3d });
    return e.pitch + q.angle() + math.scalar.wrapAngle(x * 9) + p.cols[0].x +
        math.Vec2.init(x, 1).angle() + math.Vec3.unit_x.angleBetween(.init(x, 1, 0));
}
