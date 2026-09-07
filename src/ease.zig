// SPDX-License-Identifier: CC0-1.0

//! Curves that turn a number between zero and one into a different number
//! between zero and one.
//!
//! Everything that moves in a user interface, and most of what moves in a
//! game, is a straight-line interpolation with one of these on the front of
//! it. A menu that slides in linearly looks like a machine; the same slide
//! through `cubicOut` looks like it was thrown and caught.
//!
//! Every curve here passes through `(0, 0)` and `(1, 1)`, so `lerp(a, b,
//! ease.cubicOut(t))` still arrives exactly at `b`. `t` is clamped on the way
//! in, so a timer that has run past its end holds at the end rather than
//! flying off it - which is what `expo` and `elastic` would otherwise do,
//! spectacularly.
//!
//! Three of them leave the interval in the middle and come back: `back`
//! overshoots a little, `elastic` overshoots a lot and wobbles, and `bounce`
//! never exceeds one but lands several times. Interpolating a colour or an
//! opacity through those will produce values outside the range you started
//! with, which is worth knowing before it happens.
//!
//! `Kind` is the same set as an enum, for a curve that arrives from a file
//! or an editor rather than from the source.

const std = @import("std");
const testing = std.testing;

const scalar = @import("scalar.zig");

/// The overshoot constants Robert Penner's originals use. Named rather than
/// spelled out, because `1.70158` appearing three times in a file is a
/// question and this is the answer: it is the constant that makes `back`
/// overshoot by ten per cent.
const back_overshoot: f32 = 1.70158;
const back_overshoot_in_out: f32 = back_overshoot * 1.525;

/// The period of `elastic`'s wobble.
const elastic_period: f32 = scalar.tau / 3.0;
const elastic_period_in_out: f32 = scalar.tau / 4.5;

/// `bounce`'s piecewise fall: the steepness, and where each landing is.
const bounce_n: f32 = 7.5625;
const bounce_d: f32 = 2.75;

// -------------------------------------------------------------------------
// Linear
// -------------------------------------------------------------------------

/// No easing at all: `t`, held between zero and one.
pub inline fn linear(t: f32) f32 {
    return scalar.saturate(t);
}

// -------------------------------------------------------------------------
// Polynomial
// -------------------------------------------------------------------------
//
// Starts slowly and finishes fast (`In`), starts fast and settles (`Out`), or
// both (`InOut`). The higher the power the more pronounced it is: `quad` is
// barely there, `quint` is emphatic.

pub fn quadIn(t: f32) f32 {
    const x = scalar.saturate(t);
    return x * x;
}

pub fn quadOut(t: f32) f32 {
    const x = 1 - scalar.saturate(t);
    return 1 - x * x;
}

pub fn quadInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x < 0.5) return 2 * x * x;
    const y = -2 * x + 2;
    return 1 - (y * y) / 2;
}

pub fn cubicIn(t: f32) f32 {
    const x = scalar.saturate(t);
    return x * x * x;
}

pub fn cubicOut(t: f32) f32 {
    const x = 1 - scalar.saturate(t);
    return 1 - x * x * x;
}

pub fn cubicInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x < 0.5) return 4 * x * x * x;
    const y = -2 * x + 2;
    return 1 - (y * y * y) / 2;
}

pub fn quartIn(t: f32) f32 {
    const x = scalar.saturate(t);
    return x * x * x * x;
}

pub fn quartOut(t: f32) f32 {
    const x = 1 - scalar.saturate(t);
    return 1 - x * x * x * x;
}

pub fn quartInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x < 0.5) return 8 * x * x * x * x;
    const y = -2 * x + 2;
    return 1 - (y * y * y * y) / 2;
}

pub fn quintIn(t: f32) f32 {
    const x = scalar.saturate(t);
    return x * x * x * x * x;
}

pub fn quintOut(t: f32) f32 {
    const x = 1 - scalar.saturate(t);
    return 1 - x * x * x * x * x;
}

pub fn quintInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x < 0.5) return 16 * x * x * x * x * x;
    const y = -2 * x + 2;
    return 1 - (y * y * y * y * y) / 2;
}

// -------------------------------------------------------------------------
// Trigonometric
// -------------------------------------------------------------------------
//
// The gentlest of them: a quarter of a cosine. `sineInOut` is the one to
// reach for when something should move without drawing attention to how.

pub fn sineIn(t: f32) f32 {
    return 1 - @cos(scalar.saturate(t) * scalar.pi / 2.0);
}

pub fn sineOut(t: f32) f32 {
    return @sin(scalar.saturate(t) * scalar.pi / 2.0);
}

pub fn sineInOut(t: f32) f32 {
    return -(@cos(scalar.pi * scalar.saturate(t)) - 1) / 2;
}

// -------------------------------------------------------------------------
// Exponential and circular
// -------------------------------------------------------------------------

/// Nearly still, then all at once. The most dramatic of the ordinary curves.
pub fn expoIn(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x == 0) return 0;
    return std.math.exp2(10 * x - 10);
}

pub fn expoOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x == 1) return 1;
    return 1 - std.math.exp2(-10 * x);
}

pub fn expoInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x == 0) return 0;
    if (x == 1) return 1;
    if (x < 0.5) return std.math.exp2(20 * x - 10) / 2;
    return (2 - std.math.exp2(-20 * x + 10)) / 2;
}

/// A quarter circle: it arrives at the end travelling straight up.
pub fn circIn(t: f32) f32 {
    const x = scalar.saturate(t);
    return 1 - @sqrt(@max(0, 1 - x * x));
}

pub fn circOut(t: f32) f32 {
    const x = scalar.saturate(t) - 1;
    return @sqrt(@max(0, 1 - x * x));
}

pub fn circInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x < 0.5) {
        const y = 2 * x;
        return (1 - @sqrt(@max(0, 1 - y * y))) / 2;
    }
    const y = -2 * x + 2;
    return (@sqrt(@max(0, 1 - y * y)) + 1) / 2;
}

// -------------------------------------------------------------------------
// The ones that leave the interval
// -------------------------------------------------------------------------

/// Pulls back before it starts, or runs past before it settles. Reads as
/// anticipation - a thing gathering itself before it moves.
pub fn backIn(t: f32) f32 {
    const x = scalar.saturate(t);
    const c3 = back_overshoot + 1;
    return c3 * x * x * x - back_overshoot * x * x;
}

pub fn backOut(t: f32) f32 {
    const x = scalar.saturate(t) - 1;
    const c3 = back_overshoot + 1;
    return 1 + c3 * x * x * x + back_overshoot * x * x;
}

pub fn backInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    const c2 = back_overshoot_in_out;
    if (x < 0.5) {
        const y = 2 * x;
        return (y * y * ((c2 + 1) * y - c2)) / 2;
    }
    const y = 2 * x - 2;
    return (y * y * ((c2 + 1) * y + c2) + 2) / 2;
}

/// Overshoots and wobbles to a stop, like something on a spring.
pub fn elasticIn(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x == 0) return 0;
    if (x == 1) return 1;
    return -std.math.exp2(10 * x - 10) * @sin((10 * x - 10.75) * elastic_period);
}

pub fn elasticOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x == 0) return 0;
    if (x == 1) return 1;
    return std.math.exp2(-10 * x) * @sin((10 * x - 0.75) * elastic_period) + 1;
}

pub fn elasticInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x == 0) return 0;
    if (x == 1) return 1;
    if (x < 0.5) {
        return -(std.math.exp2(20 * x - 10) *
            @sin((20 * x - 11.125) * elastic_period_in_out)) / 2;
    }
    return (std.math.exp2(-20 * x + 10) *
        @sin((20 * x - 11.125) * elastic_period_in_out)) / 2 + 1;
}

/// Lands, and lands again, and again - each time less far. Never leaves
/// `[0, 1]`, unlike the other two here.
pub fn bounceOut(t: f32) f32 {
    var x = scalar.saturate(t);
    if (x < 1.0 / bounce_d) {
        return bounce_n * x * x;
    } else if (x < 2.0 / bounce_d) {
        x -= 1.5 / bounce_d;
        return bounce_n * x * x + 0.75;
    } else if (x < 2.5 / bounce_d) {
        x -= 2.25 / bounce_d;
        return bounce_n * x * x + 0.9375;
    }
    x -= 2.625 / bounce_d;
    return bounce_n * x * x + 0.984375;
}

pub fn bounceIn(t: f32) f32 {
    return 1 - bounceOut(1 - scalar.saturate(t));
}

pub fn bounceInOut(t: f32) f32 {
    const x = scalar.saturate(t);
    if (x < 0.5) return (1 - bounceOut(1 - 2 * x)) / 2;
    return (1 + bounceOut(2 * x - 1)) / 2;
}

// -------------------------------------------------------------------------
// As data
// -------------------------------------------------------------------------

/// The same set, as a value.
///
/// A curve chosen in an editor, stored in a scene file or picked at run time
/// is a `Kind`; one written in the source is the function. They are the same
/// curves, and `apply` is the bridge.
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
        return switch (self) {
            .linear => linear(t),

            .quad_in => quadIn(t),
            .quad_out => quadOut(t),
            .quad_in_out => quadInOut(t),
            .cubic_in => cubicIn(t),
            .cubic_out => cubicOut(t),
            .cubic_in_out => cubicInOut(t),
            .quart_in => quartIn(t),
            .quart_out => quartOut(t),
            .quart_in_out => quartInOut(t),
            .quint_in => quintIn(t),
            .quint_out => quintOut(t),
            .quint_in_out => quintInOut(t),

            .sine_in => sineIn(t),
            .sine_out => sineOut(t),
            .sine_in_out => sineInOut(t),

            .expo_in => expoIn(t),
            .expo_out => expoOut(t),
            .expo_in_out => expoInOut(t),
            .circ_in => circIn(t),
            .circ_out => circOut(t),
            .circ_in_out => circInOut(t),

            .back_in => backIn(t),
            .back_out => backOut(t),
            .back_in_out => backInOut(t),
            .elastic_in => elasticIn(t),
            .elastic_out => elasticOut(t),
            .elastic_in_out => elasticInOut(t),
            .bounce_in => bounceIn(t),
            .bounce_out => bounceOut(t),
            .bounce_in_out => bounceInOut(t),
        };
    }

    /// Does this curve leave `[0, 1]` on its way? True for `back` and
    /// `elastic`, which is worth asking before easing a colour or an opacity
    /// through one.
    pub fn overshoots(self: Kind) bool {
        return switch (self) {
            .back_in,
            .back_out,
            .back_in_out,
            .elastic_in,
            .elastic_out,
            .elastic_in_out,
            => true,
            else => false,
        };
    }

    /// Does it only ever move forwards?
    ///
    /// Not the opposite of `overshoots`: `bounce` never leaves `[0, 1]` and
    /// is still not monotonic, because landing and coming back off the ground
    /// is the whole of what it is. Anything driving a value that must not go
    /// backwards - a progress bar, a loading counter - wants this rather than
    /// `overshoots`.
    pub fn isMonotonic(self: Kind) bool {
        return switch (self) {
            .back_in,
            .back_out,
            .back_in_out,
            .elastic_in,
            .elastic_out,
            .elastic_in_out,
            .bounce_in,
            .bounce_out,
            .bounce_in_out,
            => false,
            else => true,
        };
    }
};

/// Every kind, for a menu, a test, or a chart of all of them.
pub const all_kinds = std.enums.values(Kind);

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

test "every curve starts at zero and ends at one" {
    for (all_kinds) |kind| {
        try testing.expectApproxEqAbs(0, kind.apply(0), 1e-5);
        try testing.expectApproxEqAbs(1, kind.apply(1), 1e-5);
    }
}

test "t is clamped, so a timer that overran holds at the end" {
    for (all_kinds) |kind| {
        for ([_]f32{ -100, -1, -0.001 }) |t| {
            try testing.expectApproxEqAbs(0, kind.apply(t), 1e-5);
        }
        for ([_]f32{ 1.001, 2, 100 }) |t| {
            try testing.expectApproxEqAbs(1, kind.apply(t), 1e-5);
        }
    }
}

test "every curve is finite everywhere in between" {
    for (all_kinds) |kind| {
        var t: f32 = 0;
        while (t <= 1.0001) : (t += 1.0 / 256.0) {
            const v = kind.apply(t);
            try testing.expect(std.math.isFinite(v));
        }
    }
}

test "the ones that say they do not overshoot, do not" {
    for (all_kinds) |kind| {
        if (kind.overshoots()) continue;
        var t: f32 = 0;
        while (t <= 1.0001) : (t += 1.0 / 512.0) {
            const v = kind.apply(t);
            try testing.expect(v >= -1e-5);
            try testing.expect(v <= 1 + 1e-5);
        }
    }
}

test "the ones that say they do overshoot, do" {
    for (all_kinds) |kind| {
        if (!kind.overshoots()) continue;
        var lowest: f32 = 1;
        var highest: f32 = 0;
        var t: f32 = 0;
        while (t <= 1.0001) : (t += 1.0 / 512.0) {
            const v = kind.apply(t);
            lowest = @min(lowest, v);
            highest = @max(highest, v);
        }
        try testing.expect(lowest < -1e-3 or highest > 1 + 1e-3);
    }
}

test "the ones that do not overshoot only ever move forwards" {
    for (all_kinds) |kind| {
        if (!kind.isMonotonic()) continue;
        var previous: f32 = kind.apply(0);
        var t: f32 = 0;
        while (t <= 1.0001) : (t += 1.0 / 512.0) {
            const v = kind.apply(t);
            // `bounce` lands and takes off again, so it is flat in places -
            // but it never goes backwards by more than rounding.
            try testing.expect(v >= previous - 1e-4);
            previous = v;
        }
    }
}

test "In starts slowly and Out finishes slowly" {
    // Ten per cent of the way through an `In` curve, almost nothing has
    // happened; ten per cent from the end of an `Out` one, almost everything
    // has.
    const ins = [_]Kind{ .quad_in, .cubic_in, .quart_in, .quint_in, .expo_in, .circ_in };
    for (ins) |kind| {
        try testing.expect(kind.apply(0.1) < 0.1);
        try testing.expect(kind.apply(0.9) < 0.9 or kind == .circ_in);
    }

    const outs = [_]Kind{ .quad_out, .cubic_out, .quart_out, .quint_out, .expo_out, .circ_out };
    for (outs) |kind| {
        try testing.expect(kind.apply(0.1) > 0.1);
        try testing.expect(kind.apply(0.9) > 0.9);
    }
}

test "InOut curves pass through the middle at the middle" {
    const in_outs = [_]Kind{
        .quad_in_out,   .cubic_in_out, .quart_in_out, .quint_in_out,
        .sine_in_out,   .expo_in_out,  .circ_in_out,  .back_in_out,
        .bounce_in_out,
    };
    for (in_outs) |kind| {
        try testing.expectApproxEqAbs(0.5, kind.apply(0.5), 1e-4);
    }
}

test "InOut curves are symmetric about the middle" {
    // f(t) + f(1-t) == 1, which is what "eases in and out the same way" means.
    const in_outs = [_]Kind{
        .quad_in_out, .cubic_in_out, .quart_in_out, .quint_in_out,
        .sine_in_out, .circ_in_out,  .back_in_out,  .bounce_in_out,
    };
    for (in_outs) |kind| {
        var t: f32 = 0;
        while (t <= 0.5) : (t += 1.0 / 64.0) {
            try testing.expectApproxEqAbs(1, kind.apply(t) + kind.apply(1 - t), 1e-3);
        }
    }
}

test "Out is In, mirrored" {
    // The identity every Penner pair satisfies: out(t) == 1 - in(1-t).
    const pairs = [_][2]Kind{
        .{ .quad_in, .quad_out },
        .{ .cubic_in, .cubic_out },
        .{ .quart_in, .quart_out },
        .{ .quint_in, .quint_out },
        .{ .sine_in, .sine_out },
        .{ .circ_in, .circ_out },
        .{ .back_in, .back_out },
        .{ .bounce_in, .bounce_out },
    };
    for (pairs) |pair| {
        var t: f32 = 0;
        while (t <= 1.0001) : (t += 1.0 / 64.0) {
            try testing.expectApproxEqAbs(
                pair[1].apply(t),
                1 - pair[0].apply(1 - t),
                1e-4,
            );
        }
    }
}

test "the higher the power the more pronounced the curve" {
    // A quarter of the way through, each polynomial has moved less than the
    // one below it, and sine is gentler than all of them.
    const t: f32 = 0.25;
    try testing.expect(sineIn(t) > quadIn(t));
    try testing.expect(quadIn(t) > cubicIn(t));
    try testing.expect(cubicIn(t) > quartIn(t));
    try testing.expect(quartIn(t) > quintIn(t));

    // `expo` is not on that ladder. It crosses `quint` exactly at the
    // halfway point - slower than it before, faster after - which is why it
    // reads as a different kind of movement rather than a stronger one.
    try testing.expect(expoIn(0.25) > quintIn(0.25));
    try testing.expectApproxEqAbs(quintIn(0.5), expoIn(0.5), 1e-6);
    try testing.expect(expoIn(0.75) < quintIn(0.75));
}

test "bounce lands, and comes back off the ground" {
    // Four arcs. It reaches the target and rebounds away from it three times,
    // by less each time - which is why it stays inside [0, 1] and is still
    // not monotonic.
    try testing.expectApproxEqAbs(1, bounceOut(1.0 / bounce_d), 1e-4);
    try testing.expectApproxEqAbs(0.75, bounceOut(1.5 / bounce_d), 1e-4);
    try testing.expectApproxEqAbs(1, bounceOut(2.0 / bounce_d), 1e-4);
    try testing.expectApproxEqAbs(0.9375, bounceOut(2.25 / bounce_d), 1e-4);
    try testing.expectApproxEqAbs(1, bounceOut(2.5 / bounce_d), 1e-4);
    try testing.expectApproxEqAbs(0.984375, bounceOut(2.625 / bounce_d), 1e-4);
    try testing.expectApproxEqAbs(1, bounceOut(1), 1e-5);

    // Each rebound is smaller than the one before it.
    try testing.expect(bounceOut(1.5 / bounce_d) < bounceOut(2.25 / bounce_d));
    try testing.expect(bounceOut(2.25 / bounce_d) < bounceOut(2.625 / bounce_d));

    // It never leaves the interval, which is what separates it from `back`
    // and `elastic` - but it does go backwards, which is what separates it
    // from everything else.
    var went_backwards = false;
    var previous: f32 = 0;
    var t: f32 = 0;
    while (t <= 1.0001) : (t += 1.0 / 1024.0) {
        const v = bounceOut(t);
        try testing.expect(v >= 0 and v <= 1 + 1e-5);
        if (v < previous - 1e-4) went_backwards = true;
        previous = v;
    }
    try testing.expect(went_backwards);
    try testing.expect(!Kind.bounce_out.isMonotonic());
    try testing.expect(!Kind.bounce_out.overshoots());

    // And its mirror image is bounceIn.
    try testing.expectApproxEqAbs(bounceOut(0.3), 1 - bounceIn(0.7), 1e-5);
}

test "elastic wobbles about the end before settling on it" {
    // It crosses one more than once on the way, which is what "wobble" means.
    var crossings: usize = 0;
    var previous = elasticOut(0);
    var t: f32 = 0;
    while (t <= 1.0) : (t += 1.0 / 512.0) {
        const v = elasticOut(t);
        if ((previous < 1 and v > 1) or (previous > 1 and v < 1)) crossings += 1;
        previous = v;
    }
    try testing.expect(crossings >= 2);
}

test "back pulls away before it starts" {
    // backIn dips below zero early on.
    try testing.expect(backIn(0.1) < 0);
    // backOut runs past one late on.
    try testing.expect(backOut(0.9) > 1);
    // By about ten per cent, which is what the constant is chosen for.
    var lowest: f32 = 0;
    var t: f32 = 0;
    while (t <= 1.0) : (t += 1.0 / 512.0) lowest = @min(lowest, backIn(t));
    try testing.expect(lowest < -0.05 and lowest > -0.2);
}

test "the enum and the functions are the same curves" {
    const pairs = .{
        .{ Kind.linear, linear },
        .{ Kind.quad_in, quadIn },
        .{ Kind.quad_out, quadOut },
        .{ Kind.quad_in_out, quadInOut },
        .{ Kind.cubic_in, cubicIn },
        .{ Kind.cubic_out, cubicOut },
        .{ Kind.cubic_in_out, cubicInOut },
        .{ Kind.quart_in, quartIn },
        .{ Kind.quart_out, quartOut },
        .{ Kind.quart_in_out, quartInOut },
        .{ Kind.quint_in, quintIn },
        .{ Kind.quint_out, quintOut },
        .{ Kind.quint_in_out, quintInOut },
        .{ Kind.sine_in, sineIn },
        .{ Kind.sine_out, sineOut },
        .{ Kind.sine_in_out, sineInOut },
        .{ Kind.expo_in, expoIn },
        .{ Kind.expo_out, expoOut },
        .{ Kind.expo_in_out, expoInOut },
        .{ Kind.circ_in, circIn },
        .{ Kind.circ_out, circOut },
        .{ Kind.circ_in_out, circInOut },
        .{ Kind.back_in, backIn },
        .{ Kind.back_out, backOut },
        .{ Kind.back_in_out, backInOut },
        .{ Kind.elastic_in, elasticIn },
        .{ Kind.elastic_out, elasticOut },
        .{ Kind.elastic_in_out, elasticInOut },
        .{ Kind.bounce_in, bounceIn },
        .{ Kind.bounce_out, bounceOut },
        .{ Kind.bounce_in_out, bounceInOut },
    };
    // Every kind is covered, so a new one cannot be added without being
    // wired up here too.
    try testing.expectEqual(all_kinds.len, pairs.len);

    inline for (pairs) |pair| {
        var t: f32 = -0.5;
        while (t <= 1.5) : (t += 1.0 / 32.0) {
            try testing.expectEqual(pair[1](t), pair[0].apply(t));
        }
    }
}

test "eased interpolation still arrives exactly" {
    for (all_kinds) |kind| {
        try testing.expectEqual(@as(f32, 10), scalar.lerp(10, 90, kind.apply(0)));
        try testing.expectEqual(@as(f32, 90), scalar.lerp(10, 90, kind.apply(1)));
    }
}
