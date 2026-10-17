const bounce_d: f32 = 2.75;
const bounce_n: f32 = 7.5625;
// SPDX-License-Identifier: BSL-1.0
const std = @import("std");
const testing = std.testing;
const math = @import("fluxion_math");
const scalar = math.scalar;
const vec = math.vec;
const mat = math.mat;
const proj = math.proj;
const ease = math.ease;
const Vec2 = math.Vec2;
const Vec3 = math.Vec3;
const Vec4 = math.Vec4;
const Mat2 = math.Mat2;
const Mat3 = math.Mat3;
const Mat4 = math.Mat4;
const Quat = math.Quat;
const Transform = math.Transform;
const Aabb = math.Aabb;
const Sphere = math.Sphere;
const Plane = math.Plane;
const Ray = math.Ray;
const Frustum = math.Frustum;
const Clip = math.Clip;
const Handedness = math.Handedness;
const Containment = math.Containment;
const linear = math.ease.linear;
const quadIn = math.ease.quadIn;
const quadOut = math.ease.quadOut;
const quadInOut = math.ease.quadInOut;
const cubicIn = math.ease.cubicIn;
const cubicOut = math.ease.cubicOut;
const cubicInOut = math.ease.cubicInOut;
const quartIn = math.ease.quartIn;
const quartOut = math.ease.quartOut;
const quartInOut = math.ease.quartInOut;
const quintIn = math.ease.quintIn;
const quintOut = math.ease.quintOut;
const quintInOut = math.ease.quintInOut;
const sineIn = math.ease.sineIn;
const sineOut = math.ease.sineOut;
const sineInOut = math.ease.sineInOut;
const expoIn = math.ease.expoIn;
const expoOut = math.ease.expoOut;
const expoInOut = math.ease.expoInOut;
const circIn = math.ease.circIn;
const circOut = math.ease.circOut;
const circInOut = math.ease.circInOut;
const backIn = math.ease.backIn;
const backOut = math.ease.backOut;
const backInOut = math.ease.backInOut;
const elasticIn = math.ease.elasticIn;
const elasticOut = math.ease.elasticOut;
const elasticInOut = math.ease.elasticInOut;
const bounceOut = math.ease.bounceOut;
const bounceIn = math.ease.bounceIn;
const bounceInOut = math.ease.bounceInOut;
const Kind = math.ease.Kind;
const all_kinds = math.ease.all_kinds;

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
