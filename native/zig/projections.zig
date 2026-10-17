pub const DepthRange = struct { near: f32, far: f32 };
// SPDX-License-Identifier: BSL-1.0
const bridge = @import("c.zig");
const native = bridge.api;

const std = @import("std");

const scalar = @import("scalars.zig");
const vec = @import("vectors.zig");
const mat = @import("matrices.zig");

const Vec2 = vec.Vec2;
const Vec3 = vec.Vec3;
const Vec4 = vec.Vec4;
const Mat4 = mat.Mat4;

pub const Handedness = enum {
    right,

    left,
};

pub const Depth = enum {
    neg_one_to_one,

    zero_to_one,
};

pub const Clip = struct {
    depth: Depth,

    flip_y: bool = false,

    reverse_z: bool = false,

    pub const gl: Clip = .{ .depth = .neg_one_to_one };

    pub const vulkan: Clip = .{ .depth = .zero_to_one, .flip_y = true };

    pub const d3d: Clip = .{ .depth = .zero_to_one };

    pub const metal: Clip = .{ .depth = .zero_to_one };
    pub const webgpu: Clip = .{ .depth = .zero_to_one };

    pub fn reversed(self: Clip) Clip {
        const c_self = bridge.convert(native.fxm_clip, self);
        if (@inComptime()) return bridge.convert(Clip, native.m_clip_reversed(c_self));
        var out: native.fxm_clip = undefined;
        native.fxm_clip_reversed(&out, &c_self);
        return bridge.convert(Clip, out);
    }

    pub fn depthRange(self: Clip) DepthRange {
        const c_self = bridge.convert(native.fxm_clip, self);
        if (@inComptime()) return bridge.convert(DepthRange, native.m_clip_depth_range(c_self));
        var out: native.fxm_depth_range = undefined;
        native.fxm_clip_depth_range(&out, &c_self);
        return bridge.convert(DepthRange, out);
    }
};

pub const Perspective = struct {
    fov_y: f32,

    aspect: f32,

    near: f32,

    far: f32,

    clip: Clip,

    handedness: Handedness = .right,
};

pub fn perspective(opts: Perspective) Mat4 {
    const c_opts = bridge.convert(native.fxm_perspective, opts);
    if (@inComptime()) return bridge.convert(Mat4, native.m_projection_perspective(c_opts));
    var out: native.fxm_mat4 = undefined;
    native.fxm_projection_perspective(&out, &c_opts);
    return bridge.convert(Mat4, out);
}

pub const InfinitePerspective = struct {
    fov_y: f32,
    aspect: f32,
    near: f32,
    clip: Clip,
    handedness: Handedness = .right,
};

pub fn infinitePerspective(opts: InfinitePerspective) Mat4 {
    const c_opts = bridge.convert(native.fxm_infinite_perspective, opts);
    if (@inComptime()) return bridge.convert(Mat4, native.m_projection_infinite_perspective(c_opts));
    var out: native.fxm_mat4 = undefined;
    native.fxm_projection_infinite_perspective(&out, &c_opts);
    return bridge.convert(Mat4, out);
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

pub fn frustum(opts: Frustum) Mat4 {
    const c_opts = bridge.convert(native.fxm_frustum_options, opts);
    if (@inComptime()) return bridge.convert(Mat4, native.m_projection_frustum(c_opts));
    var out: native.fxm_mat4 = undefined;
    native.fxm_projection_frustum(&out, &c_opts);
    return bridge.convert(Mat4, out);
}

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

pub fn orthographic(opts: Orthographic) Mat4 {
    const c_opts = bridge.convert(native.fxm_orthographic, opts);
    if (@inComptime()) return bridge.convert(Mat4, native.m_projection_orthographic(c_opts));
    var out: native.fxm_mat4 = undefined;
    native.fxm_projection_orthographic(&out, &c_opts);
    return bridge.convert(Mat4, out);
}

pub fn screen(width: f32, height: f32, clip: Clip) Mat4 {
    const c_clip = bridge.convert(native.fxm_clip, clip);
    if (@inComptime()) return bridge.convert(Mat4, native.m_projection_screen(bridge.convert(f32, width), bridge.convert(f32, height), c_clip));
    var out: native.fxm_mat4 = undefined;
    native.fxm_projection_screen(&out, bridge.convert(f32, width), bridge.convert(f32, height), &c_clip);
    return bridge.convert(Mat4, out);
}

pub fn lookAt(eye: Vec3, target: Vec3, up: Vec3, handedness: Handedness) Mat4 {
    const c_eye = bridge.convert(native.fxm_vec3, eye);
    const c_target = bridge.convert(native.fxm_vec3, target);
    const c_up = bridge.convert(native.fxm_vec3, up);
    if (@inComptime()) return bridge.convert(Mat4, native.m_projection_look_at(c_eye, c_target, c_up, bridge.convert(u32, handedness)));
    var out: native.fxm_mat4 = undefined;
    native.fxm_projection_look_at(&out, &c_eye, &c_target, &c_up, bridge.convert(u32, handedness));
    return bridge.convert(Mat4, out);
}

pub fn lookTowards(eye: Vec3, direction: Vec3, up: Vec3, handedness: Handedness) Mat4 {
    const c_eye = bridge.convert(native.fxm_vec3, eye);
    const c_direction = bridge.convert(native.fxm_vec3, direction);
    const c_up = bridge.convert(native.fxm_vec3, up);
    if (@inComptime()) return bridge.convert(Mat4, native.m_projection_look_towards(c_eye, c_direction, c_up, bridge.convert(u32, handedness)));
    var out: native.fxm_mat4 = undefined;
    native.fxm_projection_look_towards(&out, &c_eye, &c_direction, &c_up, bridge.convert(u32, handedness));
    return bridge.convert(Mat4, out);
}

pub fn unproject(inverse_view_proj: Mat4, ndc: Vec3) ?Vec3 {
    const c_inverse_view_proj = bridge.convert(native.fxm_mat4, inverse_view_proj);
    const c_ndc = bridge.convert(native.fxm_vec3, ndc);
    var out: native.fxm_vec3 = undefined;
    const valid = if (@inComptime()) native.m_projection_unproject(&out, c_inverse_view_proj, c_ndc) else native.fxm_projection_unproject(&out, &c_inverse_view_proj, &c_ndc);
    return if (valid != 0) bridge.convert(Vec3, out) else null;
}

pub fn pixelToNdc(pixel: vec.Vec2, width: f32, height: f32, clip: Clip) vec.Vec2 {
    const c_pixel = bridge.convert(native.fxm_vec2, pixel);
    const c_clip = bridge.convert(native.fxm_clip, clip);
    if (@inComptime()) return bridge.convert(Vec2, native.m_projection_pixel_to_ndc(c_pixel, bridge.convert(f32, width), bridge.convert(f32, height), c_clip));
    var out: native.fxm_vec2 = undefined;
    native.fxm_projection_pixel_to_ndc(&out, &c_pixel, bridge.convert(f32, width), bridge.convert(f32, height), &c_clip);
    return bridge.convert(Vec2, out);
}
