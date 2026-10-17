// SPDX-License-Identifier: BSL-1.0
const bridge = @import("c.zig");
const native = bridge.api;

const std = @import("std");

pub const pi: f32 = std.math.pi;
pub const tau: f32 = std.math.tau;

pub const epsilon: f32 = std.math.floatEps(f32);

pub inline fn radians(degrees_value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_radians(bridge.convert(f32, degrees_value)) else native.fxm_scalar_radians(bridge.convert(f32, degrees_value));
    return bridge.convert(f32, out);
}

pub inline fn degrees(radians_value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_degrees(bridge.convert(f32, radians_value)) else native.fxm_scalar_degrees(bridge.convert(f32, radians_value));
    return bridge.convert(f32, out);
}

pub inline fn turns(turns_value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_turns(bridge.convert(f32, turns_value)) else native.fxm_scalar_turns(bridge.convert(f32, turns_value));
    return bridge.convert(f32, out);
}

pub fn wrapAngle(value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_wrap_angle(bridge.convert(f32, value)) else native.fxm_scalar_wrap_angle(bridge.convert(f32, value));
    return bridge.convert(f32, out);
}

pub fn angleDelta(from: f32, to: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_angle_delta(bridge.convert(f32, from), bridge.convert(f32, to)) else native.fxm_scalar_angle_delta(bridge.convert(f32, from), bridge.convert(f32, to));
    return bridge.convert(f32, out);
}

pub fn lerpAngle(from: f32, to: f32, t: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_lerp_angle(bridge.convert(f32, from), bridge.convert(f32, to), bridge.convert(f32, t)) else native.fxm_scalar_lerp_angle(bridge.convert(f32, from), bridge.convert(f32, to), bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub inline fn clamp(value: f32, low: f32, high: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_clamp(bridge.convert(f32, value), bridge.convert(f32, low), bridge.convert(f32, high)) else native.fxm_scalar_clamp(bridge.convert(f32, value), bridge.convert(f32, low), bridge.convert(f32, high));
    return bridge.convert(f32, out);
}

pub inline fn saturate(value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_saturate(bridge.convert(f32, value)) else native.fxm_scalar_saturate(bridge.convert(f32, value));
    return bridge.convert(f32, out);
}

pub inline fn lerp(a: f32, b: f32, t: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_lerp(bridge.convert(f32, a), bridge.convert(f32, b), bridge.convert(f32, t)) else native.fxm_scalar_lerp(bridge.convert(f32, a), bridge.convert(f32, b), bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub inline fn unlerp(a: f32, b: f32, value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_unlerp(bridge.convert(f32, a), bridge.convert(f32, b), bridge.convert(f32, value)) else native.fxm_scalar_unlerp(bridge.convert(f32, a), bridge.convert(f32, b), bridge.convert(f32, value));
    return bridge.convert(f32, out);
}

pub inline fn remap(value: f32, in_low: f32, in_high: f32, out_low: f32, out_high: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_remap(bridge.convert(f32, value), bridge.convert(f32, in_low), bridge.convert(f32, in_high), bridge.convert(f32, out_low), bridge.convert(f32, out_high)) else native.fxm_scalar_remap(bridge.convert(f32, value), bridge.convert(f32, in_low), bridge.convert(f32, in_high), bridge.convert(f32, out_low), bridge.convert(f32, out_high));
    return bridge.convert(f32, out);
}

pub inline fn step(edge: f32, value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_step(bridge.convert(f32, edge), bridge.convert(f32, value)) else native.fxm_scalar_step(bridge.convert(f32, edge), bridge.convert(f32, value));
    return bridge.convert(f32, out);
}

pub fn smoothstep(low: f32, high: f32, value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_smoothstep(bridge.convert(f32, low), bridge.convert(f32, high), bridge.convert(f32, value)) else native.fxm_scalar_smoothstep(bridge.convert(f32, low), bridge.convert(f32, high), bridge.convert(f32, value));
    return bridge.convert(f32, out);
}

pub fn smootherstep(low: f32, high: f32, value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_smootherstep(bridge.convert(f32, low), bridge.convert(f32, high), bridge.convert(f32, value)) else native.fxm_scalar_smootherstep(bridge.convert(f32, low), bridge.convert(f32, high), bridge.convert(f32, value));
    return bridge.convert(f32, out);
}

pub fn moveTowards(value: f32, target: f32, max_delta: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_move_towards(bridge.convert(f32, value), bridge.convert(f32, target), bridge.convert(f32, max_delta)) else native.fxm_scalar_move_towards(bridge.convert(f32, value), bridge.convert(f32, target), bridge.convert(f32, max_delta));
    return bridge.convert(f32, out);
}

pub fn damp(current: f32, target: f32, half_life: f32, dt: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_damp(bridge.convert(f32, current), bridge.convert(f32, target), bridge.convert(f32, half_life), bridge.convert(f32, dt)) else native.fxm_scalar_damp(bridge.convert(f32, current), bridge.convert(f32, target), bridge.convert(f32, half_life), bridge.convert(f32, dt));
    return bridge.convert(f32, out);
}

pub fn approxEql(a: f32, b: f32, tolerance: f32) bool {
    const out = if (@inComptime()) native.m_scalar_approx_eql(bridge.convert(f32, a), bridge.convert(f32, b), bridge.convert(f32, tolerance)) else native.fxm_scalar_approx_eql(bridge.convert(f32, a), bridge.convert(f32, b), bridge.convert(f32, tolerance));
    return bridge.convert(bool, out);
}

pub inline fn approx(a: f32, b: f32) bool {
    const out = if (@inComptime()) native.m_scalar_approx(bridge.convert(f32, a), bridge.convert(f32, b)) else native.fxm_scalar_approx(bridge.convert(f32, a), bridge.convert(f32, b));
    return bridge.convert(bool, out);
}

pub inline fn sign(value: f32) f32 {
    const out = if (@inComptime()) native.m_scalar_sign(bridge.convert(f32, value)) else native.fxm_scalar_sign(bridge.convert(f32, value));
    return bridge.convert(f32, out);
}
