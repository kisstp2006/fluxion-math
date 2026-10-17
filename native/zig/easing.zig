// SPDX-License-Identifier: BSL-1.0
const bridge = @import("c.zig");
const native = bridge.api;

const std = @import("std");

const scalar = @import("scalars.zig");

pub inline fn linear(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_linear(bridge.convert(f32, t)) else native.fxm_ease_linear(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quadIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quad_in(bridge.convert(f32, t)) else native.fxm_ease_quad_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quadOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quad_out(bridge.convert(f32, t)) else native.fxm_ease_quad_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quadInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quad_in_out(bridge.convert(f32, t)) else native.fxm_ease_quad_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn cubicIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_cubic_in(bridge.convert(f32, t)) else native.fxm_ease_cubic_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn cubicOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_cubic_out(bridge.convert(f32, t)) else native.fxm_ease_cubic_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn cubicInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_cubic_in_out(bridge.convert(f32, t)) else native.fxm_ease_cubic_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quartIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quart_in(bridge.convert(f32, t)) else native.fxm_ease_quart_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quartOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quart_out(bridge.convert(f32, t)) else native.fxm_ease_quart_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quartInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quart_in_out(bridge.convert(f32, t)) else native.fxm_ease_quart_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quintIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quint_in(bridge.convert(f32, t)) else native.fxm_ease_quint_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quintOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quint_out(bridge.convert(f32, t)) else native.fxm_ease_quint_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn quintInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_quint_in_out(bridge.convert(f32, t)) else native.fxm_ease_quint_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn sineIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_sine_in(bridge.convert(f32, t)) else native.fxm_ease_sine_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn sineOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_sine_out(bridge.convert(f32, t)) else native.fxm_ease_sine_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn sineInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_sine_in_out(bridge.convert(f32, t)) else native.fxm_ease_sine_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn expoIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_expo_in(bridge.convert(f32, t)) else native.fxm_ease_expo_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn expoOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_expo_out(bridge.convert(f32, t)) else native.fxm_ease_expo_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn expoInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_expo_in_out(bridge.convert(f32, t)) else native.fxm_ease_expo_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn circIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_circ_in(bridge.convert(f32, t)) else native.fxm_ease_circ_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn circOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_circ_out(bridge.convert(f32, t)) else native.fxm_ease_circ_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn circInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_circ_in_out(bridge.convert(f32, t)) else native.fxm_ease_circ_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn backIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_back_in(bridge.convert(f32, t)) else native.fxm_ease_back_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn backOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_back_out(bridge.convert(f32, t)) else native.fxm_ease_back_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn backInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_back_in_out(bridge.convert(f32, t)) else native.fxm_ease_back_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn elasticIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_elastic_in(bridge.convert(f32, t)) else native.fxm_ease_elastic_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn elasticOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_elastic_out(bridge.convert(f32, t)) else native.fxm_ease_elastic_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn elasticInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_elastic_in_out(bridge.convert(f32, t)) else native.fxm_ease_elastic_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn bounceOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_bounce_out(bridge.convert(f32, t)) else native.fxm_ease_bounce_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn bounceIn(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_bounce_in(bridge.convert(f32, t)) else native.fxm_ease_bounce_in(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub fn bounceInOut(t: f32) f32 {
    const out = if (@inComptime()) native.m_ease_bounce_in_out(bridge.convert(f32, t)) else native.fxm_ease_bounce_in_out(bridge.convert(f32, t));
    return bridge.convert(f32, out);
}

pub const Kind = enum {
    linear,

    quad_in,
    quad_out,
    quad_in_out,
    cubic_in,
    cubic_out,
    cubic_in_out,
    quart_in,
    quart_out,
    quart_in_out,
    quint_in,
    quint_out,
    quint_in_out,

    sine_in,
    sine_out,
    sine_in_out,

    expo_in,
    expo_out,
    expo_in_out,
    circ_in,
    circ_out,
    circ_in_out,

    back_in,
    back_out,
    back_in_out,
    elastic_in,
    elastic_out,
    elastic_in_out,
    bounce_in,
    bounce_out,
    bounce_in_out,

    pub fn apply(self: Kind, t: f32) f32 {
        const out = if (@inComptime()) native.m_ease_apply(bridge.convert(u32, self), bridge.convert(f32, t)) else native.fxm_ease_apply(bridge.convert(u32, self), bridge.convert(f32, t));
        return bridge.convert(f32, out);
    }

    pub fn overshoots(self: Kind) bool {
        const out = if (@inComptime()) native.m_ease_overshoots(bridge.convert(u32, self)) else native.fxm_ease_overshoots(bridge.convert(u32, self));
        return bridge.convert(bool, out);
    }

    pub fn isMonotonic(self: Kind) bool {
        const out = if (@inComptime()) native.m_ease_is_monotonic(bridge.convert(u32, self)) else native.fxm_ease_is_monotonic(bridge.convert(u32, self));
        return bridge.convert(bool, out);
    }
};

pub const all_kinds = std.enums.values(Kind);
