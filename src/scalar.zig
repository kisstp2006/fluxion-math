// SPDX-License-Identifier: CC0-1.0

//! The one-number arithmetic everything else is built out of.
//!
//! Nothing here is clever. It is here because `std.math` stops just short of
//! what a frame of animation needs: an angle in the unit a person typed it in,
//! a comparison that survives a float having been through a matrix, and the
//! handful of curves that turn a number between zero and one into a different
//! number between zero and one.
//!
//! Everything is `f32`. See the note on that in the library's own doc comment.

const std = @import("std");
const testing = std.testing;

// -------------------------------------------------------------------------
// Constants
// -------------------------------------------------------------------------

pub const pi: f32 = std.math.pi;
pub const tau: f32 = std.math.tau;

/// The gap between 1 and the next representable `f32`. The unit `approxEql`
/// counts its tolerance in.
pub const epsilon: f32 = std.math.floatEps(f32);

// -------------------------------------------------------------------------
// Angles
// -------------------------------------------------------------------------

/// Degrees in, radians out. Every angle this library takes is in radians, and
/// this is how a number a person typed becomes one.
pub inline fn radians(degrees_value: f32) f32 {
    return degrees_value * (pi / 180.0);
}

/// Radians in, degrees out - for a log line or a debug field, which is the
/// only place degrees belong.
pub inline fn degrees(radians_value: f32) f32 {
    return radians_value * (180.0 / pi);
}

/// Turns in, radians out. One turn is a full circle, which makes `0.25` a
/// right angle and spares everyone the factor of pi.
pub inline fn turns(turns_value: f32) f32 {
    return turns_value * tau;
}

/// An angle folded into `[-pi, pi]`, which is the range a difference of two
/// headings should be read in.
///
/// Without this, turning from `+3.1` to `-3.1` radians reads as most of a
/// circle the long way round rather than the hair's breadth it is.
pub fn wrapAngle(value: f32) f32 {
    const wrapped = @mod(value + pi, tau);
    return (if (wrapped < 0) wrapped + tau else wrapped) - pi;
}

/// The shortest way from `from` to `to`, signed. Always in `[-pi, pi]`.
pub fn angleDelta(from: f32, to: f32) f32 {
    return wrapAngle(to - from);
}

/// Interpolate between two angles the short way round, so a heading crossing
/// the seam at pi does not spin the long way to get there.
pub fn lerpAngle(from: f32, to: f32, t: f32) f32 {
    return wrapAngle(from + angleDelta(from, to) * t);
}

// -------------------------------------------------------------------------
// Ranges
// -------------------------------------------------------------------------

/// `value`, held between `low` and `high`.
pub inline fn clamp(value: f32, low: f32, high: f32) f32 {
    return @min(@max(value, low), high);
}

/// `value`, held between zero and one.
pub inline fn saturate(value: f32) f32 {
    return clamp(value, 0, 1);
}

/// Straight-line interpolation. `t` is not clamped: pass one outside `[0, 1]`
/// and it extrapolates, which is occasionally what you want.
pub inline fn lerp(a: f32, b: f32, t: f32) f32 {
    // Written this way rather than `a + (b - a) * t` because this form returns
    // exactly `b` at `t == 1` - which matters when the result feeds a
    // comparison or another frame of the same interpolation.
    return a * (1 - t) + b * t;
}

/// Where `value` sits between `a` and `b`, as the `t` that `lerp` would want.
/// The inverse of `lerp`, and zero where the interval is empty.
pub inline fn unlerp(a: f32, b: f32, value: f32) f32 {
    const span = b - a;
    return if (span == 0) 0 else (value - a) / span;
}

/// `value` moved from one interval onto another, keeping its position within.
pub inline fn remap(value: f32, in_low: f32, in_high: f32, out_low: f32, out_high: f32) f32 {
    return lerp(out_low, out_high, unlerp(in_low, in_high, value));
}

/// Zero below `edge`, one at or above it. The discontinuity a shader calls
/// `step`.
pub inline fn step(edge: f32, value: f32) f32 {
    return if (value < edge) 0 else 1;
}

/// The same, rounded off: zero below `low`, one above `high`, and a curve
/// between them that leaves and arrives with no slope.
pub fn smoothstep(low: f32, high: f32, value: f32) f32 {
    const t = saturate(unlerp(low, high, value));
    return t * t * (3 - 2 * t);
}

/// Smoother again: the second derivative is zero at both ends too, so a camera
/// driven by this does not visibly change its mind at the start.
pub fn smootherstep(low: f32, high: f32, value: f32) f32 {
    const t = saturate(unlerp(low, high, value));
    return t * t * t * (t * (t * 6 - 15) + 10);
}

/// `value` moved towards `target` by at most `max_delta`. What a frame of
/// "follow, but not instantly" looks like when the rate is in units a designer
/// set rather than a half-life.
pub fn moveTowards(value: f32, target: f32, max_delta: f32) f32 {
    const delta = target - value;
    if (@abs(delta) <= max_delta) return target;
    return value + std.math.sign(delta) * max_delta;
}

/// Exponential smoothing that does not change with the frame rate.
///
/// The naive `lerp(current, target, 0.1)` every frame moves at a speed that
/// depends on how often it is called, so the same scene feels different at
/// 60 and 144 Hz. This takes the time the gap should halve in instead, which
/// is a number that means something on its own.
pub fn damp(current: f32, target: f32, half_life: f32, dt: f32) f32 {
    if (half_life <= 0) return target;
    return lerp(target, current, std.math.exp2(-dt / half_life));
}

// -------------------------------------------------------------------------
// Comparison
// -------------------------------------------------------------------------

/// Are these the same number, allowing for the drift of having been computed?
///
/// The tolerance is relative to the larger of the two, with an absolute floor
/// so that numbers near zero still compare. A value that has been through a
/// matrix multiply and back will not be bit-identical to where it started, and
/// this is the comparison that says so anyway.
pub fn approxEql(a: f32, b: f32, tolerance: f32) bool {
    if (a == b) return true; // Also catches both infinities of a sign.
    const diff = @abs(a - b);
    if (diff <= tolerance) return true;
    return diff <= tolerance * @max(@abs(a), @abs(b));
}

/// `approxEql` with the tolerance most call sites want: a few ulps of room.
pub inline fn approx(a: f32, b: f32) bool {
    return approxEql(a, b, 1e-5);
}

/// -1, 0 or +1. Zero for zero, and for NaN, which has no sign worth acting on.
pub inline fn sign(value: f32) f32 {
    if (value > 0) return 1;
    if (value < 0) return -1;
    return 0;
}

// -------------------------------------------------------------------------
// Tests
// -------------------------------------------------------------------------

test "angles convert both ways" {
    try testing.expectApproxEqAbs(pi, radians(180), 1e-6);
    try testing.expectApproxEqAbs(180, degrees(pi), 1e-4);
    try testing.expectApproxEqAbs(pi / 2.0, turns(0.25), 1e-6);
    try testing.expectApproxEqAbs(radians(90), turns(0.25), 1e-6);

    // Round trip, over the whole circle.
    var d: f32 = -360;
    while (d <= 360) : (d += 7.5) {
        try testing.expectApproxEqAbs(d, degrees(radians(d)), 1e-3);
    }
}

test "wrapAngle folds onto [-pi, pi]" {
    try testing.expectApproxEqAbs(0, wrapAngle(0), 1e-6);
    try testing.expectApproxEqAbs(0, wrapAngle(tau), 1e-5);
    try testing.expectApproxEqAbs(0, wrapAngle(-tau), 1e-5);
    try testing.expectApproxEqAbs(pi / 2.0, wrapAngle(pi / 2.0 + tau * 3), 1e-4);

    var a: f32 = -20;
    while (a <= 20) : (a += 0.37) {
        const w = wrapAngle(a);
        try testing.expect(w >= -pi - 1e-4 and w <= pi + 1e-4);
        // Same direction on the circle as where it started.
        try testing.expectApproxEqAbs(@sin(a), @sin(w), 1e-4);
        try testing.expectApproxEqAbs(@cos(a), @cos(w), 1e-4);
    }
}

test "the seam at pi is crossed the short way" {
    const from = pi - 0.1;
    const to = -pi + 0.1;
    // Not 2pi - 0.2 the long way round.
    try testing.expectApproxEqAbs(0.2, angleDelta(from, to), 1e-4);
    try testing.expect(@abs(angleDelta(from, to)) < 0.3);

    const mid = lerpAngle(from, to, 0.5);
    try testing.expect(@abs(wrapAngle(mid - pi)) < 1e-3 or @abs(wrapAngle(mid + pi)) < 1e-3);
}

test "lerp hits both ends exactly" {
    try testing.expectEqual(@as(f32, 3), lerp(3, 9, 0));
    try testing.expectEqual(@as(f32, 9), lerp(3, 9, 1));
    try testing.expectApproxEqAbs(6, lerp(3, 9, 0.5), 1e-6);
    // And extrapolates when asked to.
    try testing.expectApproxEqAbs(15, lerp(3, 9, 2), 1e-5);
}

test "unlerp inverts lerp" {
    var t: f32 = 0;
    while (t <= 1.0) : (t += 0.05) {
        try testing.expectApproxEqAbs(t, unlerp(-7, 23, lerp(-7, 23, t)), 1e-5);
    }
    // An empty interval has no position in it to report.
    try testing.expectEqual(@as(f32, 0), unlerp(5, 5, 5));
}

test "remap moves between intervals" {
    try testing.expectApproxEqAbs(0, remap(-1, -1, 1, 0, 100), 1e-5);
    try testing.expectApproxEqAbs(50, remap(0, -1, 1, 0, 100), 1e-5);
    try testing.expectApproxEqAbs(100, remap(1, -1, 1, 0, 100), 1e-5);
}

test "the smooth steps leave and arrive flat" {
    for ([_]f32{ 0, 0.25, 0.5, 0.75, 1 }) |t| {
        try testing.expect(smoothstep(0, 1, t) >= 0);
        try testing.expect(smoothstep(0, 1, t) <= 1);
    }
    try testing.expectApproxEqAbs(0, smoothstep(0, 1, 0), 1e-6);
    try testing.expectApproxEqAbs(1, smoothstep(0, 1, 1), 1e-6);
    try testing.expectApproxEqAbs(0.5, smoothstep(0, 1, 0.5), 1e-6);
    try testing.expectApproxEqAbs(0.5, smootherstep(0, 1, 0.5), 1e-6);

    // Flat at both ends: the first step away from the edge is tiny.
    try testing.expect(smoothstep(0, 1, 0.01) < 0.01);
    try testing.expect(smootherstep(0, 1, 0.01) < smoothstep(0, 1, 0.01));

    // Outside the interval it saturates rather than extrapolating.
    try testing.expectEqual(@as(f32, 0), smoothstep(0, 1, -5));
    try testing.expectEqual(@as(f32, 1), smoothstep(0, 1, 5));
}

test "step is the sharp edge" {
    try testing.expectEqual(@as(f32, 0), step(0.5, 0.49));
    try testing.expectEqual(@as(f32, 1), step(0.5, 0.5));
    try testing.expectEqual(@as(f32, 1), step(0.5, 0.51));
}

test "moveTowards arrives and stops" {
    var value: f32 = 0;
    for (0..100) |_| value = moveTowards(value, 10, 0.5);
    try testing.expectEqual(@as(f32, 10), value);

    // It never overshoots, in either direction.
    try testing.expectEqual(@as(f32, 10), moveTowards(0, 10, 1000));
    try testing.expectEqual(@as(f32, -10), moveTowards(0, -10, 1000));
    try testing.expectApproxEqAbs(-0.5, moveTowards(0, -10, 0.5), 1e-6);
}

test "damp is the same motion at any frame rate" {
    const half_life: f32 = 0.25;
    const total: f32 = 1.0;

    // A second of smoothing, taken in 60 steps and in 144.
    var slow: f32 = 0;
    for (0..60) |_| slow = damp(slow, 100, half_life, total / 60.0);

    var fast: f32 = 0;
    for (0..144) |_| fast = damp(fast, 100, half_life, total / 144.0);

    try testing.expectApproxEqAbs(slow, fast, 0.01);

    // And after one half life, the gap is half what it was.
    try testing.expectApproxEqAbs(50, damp(0, 100, half_life, half_life), 1e-3);
}

test "approxEql is relative, with an absolute floor" {
    try testing.expect(approx(1.0, 1.0));
    try testing.expect(approx(0.1 + 0.2, 0.3));
    try testing.expect(!approx(1.0, 1.1));

    // Large numbers compare by proportion, not by absolute gap.
    try testing.expect(approx(1_000_000.0, 1_000_000.01));
    try testing.expect(!approx(1_000_000.0, 1_100_000.0));

    // Small ones still compare, which a purely relative test would fail at.
    try testing.expect(approx(0.0, 1e-9));
    try testing.expect(!approx(0.0, 1.0));

    // Infinities of the same sign are equal; NaN is equal to nothing.
    try testing.expect(approx(std.math.inf(f32), std.math.inf(f32)));
    try testing.expect(!approx(std.math.nan(f32), std.math.nan(f32)));
}

test "sign has no opinion about zero or NaN" {
    try testing.expectEqual(@as(f32, 1), sign(3));
    try testing.expectEqual(@as(f32, -1), sign(-3));
    try testing.expectEqual(@as(f32, 0), sign(0));
    try testing.expectEqual(@as(f32, 0), sign(-0.0));
    try testing.expectEqual(@as(f32, 0), sign(std.math.nan(f32)));
}

test "clamp and saturate" {
    try testing.expectEqual(@as(f32, 5), clamp(9, 0, 5));
    try testing.expectEqual(@as(f32, 0), clamp(-9, 0, 5));
    try testing.expectEqual(@as(f32, 3), clamp(3, 0, 5));
    try testing.expectEqual(@as(f32, 1), saturate(1.5));
    try testing.expectEqual(@as(f32, 0), saturate(-0.5));
}
