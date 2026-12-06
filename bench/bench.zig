// SPDX-License-Identifier: BSL-1.0

//! Vector, matrix, quaternion and bounds work in bulk, timed, on values made
//! here from a fixed seed.
//!
//!   zig build bench                          timings, printed
//!   zig build bench -- --out math.json       and written as fluxion-bench-v1
//!   zig build bench -- --only mat4           only the cases whose name has "mat4"
//!   zig build bench -- --rounds 15           more rounds (default 9, --quick 5)
//!
//! Each operation runs over an array of 4096 (one 65536 case to leave the
//! cache), as an engine's per-frame passes do: particles integrated, model
//! matrices built and multiplied, points transformed, skeletons rotated and
//! blended, a scene hierarchy composed, bounds culled against a frustum and
//! rays cast. Two cases do the same sums by hand with `@Vector` beside the
//! library's, so how well the library's calls vectorise can be read off as
//! a ratio.

const std = @import("std");
const builtin = @import("builtin");
const math = @import("fluxion_math");

const Allocator = std.mem.Allocator;
const Io = std.Io;

const Vec3 = math.Vec3;
const Vec4 = math.Vec4;
const Mat4 = math.Mat4;
const Quat = math.Quat;
const Transform = math.Transform;
const Aabb = math.Aabb;
const Sphere = math.Sphere;

const lib_name = "math";

const count = 4096;
const large_count = 65536;

/// Everything the cases read and write, made once.
const Data = struct {
    positions: []Vec3,
    velocities: []const Vec3,
    directions: []const Vec3,
    vectors4: []Vec4,
    vectors4_out: []Vec4,
    points_out: []Vec3,
    large_points: []const Vec3,
    large_points_out: []Vec3,
    models: []const Mat4,
    matrices_out: []Mat4,
    rotations: []const Quat,
    rotations_other: []const Quat,
    rotations_out: []Quat,
    scales: []const Vec3,
    locals: []const Transform,
    parents: []const u32,
    worlds: []Transform,
    boxes: []const Aabb,
    spheres: []const Sphere,
    boxes_out: []Aabb,
    triangles: []const [3]Vec3,
    view_projection: Mat4,
    frustum: math.Frustum,
    ray_origin: Vec3,
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var bench = try Bench.fromArgs(init, lib_name);

    var prng = std.Random.DefaultPrng.init(0x5eed_3a70);
    const random = prng.random();
    const data = try makeData(arena, random);
    const vec3_bytes = count * @sizeOf(Vec3);
    const mat4_bytes = count * @sizeOf(Mat4);

    // ------------------------------------------------------------- vectors
    try bench.run("vec3-integrate-muladd-x4096", .{ .items = count, .bytes = 2 * vec3_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.positions, input.velocities) |*position, velocity| position.* = position.mulAdd(velocity, 1.0 / 60.0);
            std.mem.doNotOptimizeAway(input.positions[count - 1]);
        }
    }.operation);
    try bench.run("vec3-dot-sum-x4096", .{ .items = count, .bytes = 2 * vec3_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            var sum: f32 = 0;
            for (input.positions, input.directions) |position, direction| sum += position.dot(direction);
            std.mem.doNotOptimizeAway(sum);
        }
    }.operation);
    try bench.run("vec3-cross-norm-x4096", .{ .items = count, .bytes = 3 * vec3_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.points_out, input.velocities, input.directions) |*out, velocity, direction| out.* = velocity.cross(direction).norm();
            std.mem.doNotOptimizeAway(input.points_out[count - 1]);
        }
    }.operation);
    try bench.run("vec4-muladd-x4096", .{ .items = count, .bytes = 2 * count * @sizeOf(Vec4) }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.vectors4_out, input.vectors4) |*out, vector| out.* = out.mulAdd(vector, 0.5);
            std.mem.doNotOptimizeAway(input.vectors4_out[count - 1]);
        }
    }.operation);

    // ------------------------------------------------------------- matrices
    try bench.run("mat4-mul-x4096", .{ .items = count, .bytes = 2 * mat4_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.matrices_out, input.models) |*out, model| out.* = input.view_projection.mul(model);
            std.mem.doNotOptimizeAway(input.matrices_out[count - 1]);
        }
    }.operation);
    try bench.run("reference-simd-mat4-mul-x4096", .{ .items = count, .bytes = 2 * mat4_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.matrices_out, input.models) |*out, model| out.* = referenceMul(input.view_projection, model);
            std.mem.doNotOptimizeAway(input.matrices_out[count - 1]);
        }
    }.operation);
    try bench.run("mat4-mulvec4-x4096", .{ .items = count, .bytes = 2 * count * @sizeOf(Vec4) }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.vectors4_out, input.vectors4) |*out, vector| out.* = input.view_projection.mulVec4(vector);
            std.mem.doNotOptimizeAway(input.vectors4_out[count - 1]);
        }
    }.operation);
    try bench.run("reference-simd-mat4-mulvec4-x4096", .{ .items = count, .bytes = 2 * count * @sizeOf(Vec4) }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.vectors4_out, input.vectors4) |*out, vector| out.* = referenceMulVec4(input.view_projection, vector);
            std.mem.doNotOptimizeAway(input.vectors4_out[count - 1]);
        }
    }.operation);
    try bench.run("mat4-mulpoint-x4096", .{ .items = count, .bytes = 2 * vec3_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            const model = input.models[0];
            for (input.points_out, input.positions) |*out, point| out.* = model.mulPoint(point);
            std.mem.doNotOptimizeAway(input.points_out[count - 1]);
        }
    }.operation);
    try bench.run("mat4-mulpoint-x65536", .{ .items = large_count, .bytes = 2 * large_count * @sizeOf(Vec3) }, &data, struct {
        fn operation(input: *const Data) void {
            const model = input.models[0];
            for (input.large_points_out, input.large_points) |*out, point| out.* = model.mulPoint(point);
            std.mem.doNotOptimizeAway(input.large_points_out[large_count - 1]);
        }
    }.operation);
    try bench.run("mat4-from-trs-x4096", .{ .items = count, .bytes = mat4_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.matrices_out, input.positions, input.rotations, input.scales) |*out, position, rotation, scale| out.* = Mat4.fromTrs(position, rotation, scale);
            std.mem.doNotOptimizeAway(input.matrices_out[count - 1]);
        }
    }.operation);
    try bench.run("mat4-inverse-x4096", .{ .items = count, .bytes = 2 * mat4_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.matrices_out, input.models) |*out, model| out.* = model.inverse() orelse Mat4.identity;
            std.mem.doNotOptimizeAway(input.matrices_out[count - 1]);
        }
    }.operation);
    try bench.run("mat4-inverse-affine-x4096", .{ .items = count, .bytes = 2 * mat4_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.matrices_out, input.models) |*out, model| out.* = model.inverseAffine() orelse Mat4.identity;
            std.mem.doNotOptimizeAway(input.matrices_out[count - 1]);
        }
    }.operation);

    // ------------------------------------------------------------- quaternions
    try bench.run("quat-mul-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.rotations_out, input.rotations, input.rotations_other) |*out, first, second| out.* = first.mul(second);
            std.mem.doNotOptimizeAway(input.rotations_out[count - 1]);
        }
    }.operation);
    try bench.run("quat-rotate-vec3-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.points_out, input.rotations, input.directions) |*out, rotation, direction| out.* = rotation.rotate(direction);
            std.mem.doNotOptimizeAway(input.points_out[count - 1]);
        }
    }.operation);
    try bench.run("quat-slerp-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.rotations_out, input.rotations, input.rotations_other, 0..) |*out, first, second, index| out.* = first.slerp(second, blendFor(index));
            std.mem.doNotOptimizeAway(input.rotations_out[count - 1]);
        }
    }.operation);
    try bench.run("quat-nlerp-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.rotations_out, input.rotations, input.rotations_other, 0..) |*out, first, second, index| out.* = first.nlerp(second, blendFor(index));
            std.mem.doNotOptimizeAway(input.rotations_out[count - 1]);
        }
    }.operation);

    // ------------------------------------------------------------- transforms
    // A scene hierarchy: each node's parent comes before it.
    try bench.run("transform-hierarchy-compose-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            input.worlds[0] = input.locals[0];
            for (input.locals[1..], input.parents[1..], 1..) |local, parent, index| input.worlds[index] = input.worlds[parent].mul(local);
            std.mem.doNotOptimizeAway(input.worlds[count - 1]);
        }
    }.operation);
    try bench.run("transform-to-mat4-x4096", .{ .items = count, .bytes = mat4_bytes }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.matrices_out, input.locals) |*out, local| out.* = local.toMat4();
            std.mem.doNotOptimizeAway(input.matrices_out[count - 1]);
        }
    }.operation);
    try bench.run("transform-lerp-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.worlds[1..], input.locals[1..], input.locals[0 .. count - 1], 0..) |*out, first, second, index| out.* = first.lerp(second, blendFor(index));
            std.mem.doNotOptimizeAway(input.worlds[count - 1]);
        }
    }.operation);

    // ------------------------------------------------------------- bounds
    try bench.run("frustum-cull-aabb-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            var visible: usize = 0;
            for (input.boxes) |box| visible += @intFromBool(input.frustum.testAabb(box) != .outside);
            std.mem.doNotOptimizeAway(visible);
        }
    }.operation);
    try bench.run("frustum-cull-sphere-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            var visible: usize = 0;
            for (input.spheres) |sphere| visible += @intFromBool(input.frustum.testSphere(sphere) != .outside);
            std.mem.doNotOptimizeAway(visible);
        }
    }.operation);
    try bench.run("aabb-transformed-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            for (input.boxes_out, input.boxes, input.models) |*out, box, model| out.* = box.transformed(model);
            std.mem.doNotOptimizeAway(input.boxes_out[count - 1]);
        }
    }.operation);
    try bench.run("ray-intersect-aabb-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            var hits: usize = 0;
            for (input.boxes, input.directions) |box, direction| hits += @intFromBool(math.Ray.init(input.ray_origin, direction).intersectAabb(box) != null);
            std.mem.doNotOptimizeAway(hits);
        }
    }.operation);
    try bench.run("ray-intersect-triangle-x4096", .{ .items = count }, &data, struct {
        fn operation(input: *const Data) void {
            var hits: usize = 0;
            for (input.triangles, input.directions) |triangle, direction| hits += @intFromBool(math.Ray.init(input.ray_origin, direction).intersectTriangle(triangle[0], triangle[1], triangle[2]) != null);
            std.mem.doNotOptimizeAway(hits);
        }
    }.operation);

    try bench.finish();
}

fn blendFor(index: usize) f32 {
    return @as(f32, @floatFromInt(index % 97)) / 97.0;
}

/// The same sum as `Mat4.mul`, by hand with `@Vector`: what the library's
/// call is measured against.
fn referenceMul(left: Mat4, right: Mat4) Mat4 {
    var out: Mat4 = undefined;
    inline for (0..4) |column| out.cols[column] = referenceMulVec4(left, right.cols[column]);
    return out;
}

fn referenceMulVec4(matrix: Mat4, vector: Vec4) Vec4 {
    const Lanes = @Vector(4, f32);
    var columns: [4]Lanes = undefined;
    for (&columns, matrix.cols) |*lanes, column| lanes.* = .{ column.x, column.y, column.z, column.w };
    // Two roundings per lane, as the library does: no fused multiply-add.
    var sum: Lanes = columns[0] * @as(Lanes, @splat(vector.x));
    sum = sum + columns[1] * @as(Lanes, @splat(vector.y));
    sum = sum + columns[2] * @as(Lanes, @splat(vector.z));
    sum = sum + columns[3] * @as(Lanes, @splat(vector.w));
    return .init(sum[0], sum[1], sum[2], sum[3]);
}

fn randomVec3(random: std.Random, range: f32) Vec3 {
    return .init((random.float(f32) * 2 - 1) * range, (random.float(f32) * 2 - 1) * range, (random.float(f32) * 2 - 1) * range);
}

fn randomUnit(random: std.Random) Vec3 {
    while (true) {
        const candidate = randomVec3(random, 1);
        const length_squared = candidate.dot(candidate);
        if (length_squared > 0.01 and length_squared <= 1) return candidate.norm();
    }
}

fn randomRotation(random: std.Random) Quat {
    return Quat.fromAxisAngle(randomUnit(random), random.float(f32) * std.math.tau);
}

fn makeData(arena: Allocator, random: std.Random) !Data {
    const positions = try arena.alloc(Vec3, count);
    const velocities = try arena.alloc(Vec3, count);
    const directions = try arena.alloc(Vec3, count);
    const vectors4 = try arena.alloc(Vec4, count);
    const vectors4_out = try arena.alloc(Vec4, count);
    const rotations = try arena.alloc(Quat, count);
    const rotations_other = try arena.alloc(Quat, count);
    const scales = try arena.alloc(Vec3, count);
    const models = try arena.alloc(Mat4, count);
    const locals = try arena.alloc(Transform, count);
    const parents = try arena.alloc(u32, count);
    const boxes = try arena.alloc(Aabb, count);
    const spheres = try arena.alloc(Sphere, count);
    const triangles = try arena.alloc([3]Vec3, count);
    for (0..count) |index| {
        positions[index] = randomVec3(random, 200);
        velocities[index] = randomVec3(random, 5);
        directions[index] = randomUnit(random);
        vectors4[index] = .init(random.float(f32), random.float(f32), random.float(f32), 1);
        vectors4_out[index] = .init(0, 0, 0, 0);
        rotations[index] = randomRotation(random);
        rotations_other[index] = randomRotation(random);
        scales[index] = .splat(0.5 + random.float(f32));
        models[index] = Mat4.fromTrs(positions[index], rotations[index], scales[index]);
        locals[index] = .init(randomVec3(random, 2), rotations[index], scales[index]);
        parents[index] = if (index == 0) 0 else random.uintLessThan(u32, @intCast(index));
        const centre = positions[index];
        const extent = Vec3.splat(0.5 + random.float(f32) * 4);
        boxes[index] = .init(centre.sub(extent), centre.add(extent));
        spheres[index] = .init(centre, 0.5 + random.float(f32) * 4);
        // Triangles around where the rays point, about half of them hit.
        const ahead = directions[index].scale(10);
        triangles[index] = .{ ahead.add(randomVec3(random, 2)), ahead.add(randomVec3(random, 2)), ahead.add(randomVec3(random, 2)) };
    }
    const large_points = try arena.alloc(Vec3, large_count);
    for (large_points) |*point| point.* = randomVec3(random, 200);

    const projection = math.perspective(.{ .fov_y = math.radians(60), .aspect = 16.0 / 9.0, .near = 0.1, .far = 500, .clip = math.Clip.vulkan });
    const view = math.lookAt(.init(0, 20, 150), .zero, .unit_y, .right);
    const view_projection = projection.mul(view);
    return .{
        .positions = positions,
        .velocities = velocities,
        .directions = directions,
        .vectors4 = vectors4,
        .vectors4_out = vectors4_out,
        .points_out = try arena.alloc(Vec3, count),
        .large_points = large_points,
        .large_points_out = try arena.alloc(Vec3, large_count),
        .models = models,
        .matrices_out = try arena.alloc(Mat4, count),
        .rotations = rotations,
        .rotations_other = rotations_other,
        .rotations_out = try arena.alloc(Quat, count),
        .scales = scales,
        .locals = locals,
        .parents = parents,
        .worlds = try arena.alloc(Transform, count),
        .boxes = boxes,
        .spheres = spheres,
        .boxes_out = try arena.alloc(Aabb, count),
        .triangles = triangles,
        .view_projection = view_projection,
        .frustum = .fromViewProjection(view_projection, math.Clip.vulkan),
        .ray_origin = .zero,
    };
}

// -------------------------------------------------------------------------
// The timing harness: the same in every Fluxion library's bench.
// -------------------------------------------------------------------------

/// How much one operation does, for the throughput figures.
const Work = struct {
    /// Bytes read or written per operation; gives GB/s when non-zero.
    bytes: u64 = 0,
    /// Things done per operation (keys hashed, vectors transformed); gives
    /// ns per item and items a second when more than one.
    items: u64 = 1,
    /// Further figures of the case's own, written into `extra` as they are.
    extra: []const Extra = &.{},
};

const Extra = struct { key: []const u8, value: f64 };

const Result = struct {
    case: []const u8,
    ns_median: f64,
    ns_p95: f64,
    iters: u64,
    work: Work,
};

const Bench = struct {
    lib: []const u8,
    gpa: Allocator,
    arena: Allocator,
    io: Io,
    rounds: usize,
    only: ?[]const u8,
    out_path: ?[]const u8,
    stdout: Io.File.Writer,
    stdout_buffer: [4096]u8,
    results: std.ArrayList(Result),

    const max_rounds = 64;
    const round_target_ns: u64 = 30 * std.time.ns_per_ms;

    fn fromArgs(init: std.process.Init, lib: []const u8) !*Bench {
        const arena = init.arena.allocator();
        const args = try init.minimal.args.toSlice(arena);
        const bench = try arena.create(Bench);
        bench.* = .{
            .lib = lib,
            .gpa = init.gpa,
            .arena = arena,
            .io = init.io,
            .rounds = 9,
            .only = null,
            .out_path = null,
            .stdout = undefined,
            .stdout_buffer = undefined,
            .results = .empty,
        };
        bench.stdout = .init(.stdout(), init.io, &bench.stdout_buffer);
        var index: usize = 1;
        while (index < args.len) : (index += 1) {
            const argument = args[index];
            const value = if (index + 1 < args.len) args[index + 1] else "";
            if (std.mem.eql(u8, argument, "--out")) {
                bench.out_path = value;
                index += 1;
            } else if (std.mem.eql(u8, argument, "--only")) {
                bench.only = value;
                index += 1;
            } else if (std.mem.eql(u8, argument, "--rounds")) {
                bench.rounds = std.math.clamp(try std.fmt.parseInt(usize, value, 10), 1, max_rounds);
                index += 1;
            } else if (std.mem.eql(u8, argument, "--quick")) {
                bench.rounds = 5;
            } else {
                std.debug.print("unknown argument: {s}\n", .{argument});
                return error.BadArgument;
            }
        }
        try bench.writer().print("{s:<44}{s:>12}{s:>12}{s:>9}{s:>12}\n", .{ "case", "median", "p95", "spread", "throughput" });
        return bench;
    }

    fn writer(bench: *Bench) *Io.Writer {
        return &bench.stdout.interface;
    }

    fn nanosSince(bench: *Bench, start: Io.Timestamp) u64 {
        const elapsed = start.durationTo(Io.Timestamp.now(bench.io, .awake));
        return @intCast(@max(elapsed.nanoseconds, 0));
    }

    /// Times `operation(context)`: each round repeats it until the round
    /// takes at least 30 ms, and the result is the time of one operation.
    fn run(bench: *Bench, name: []const u8, work: Work, context: anytype, comptime operation: anytype) !void {
        if (bench.only) |filter| if (std.mem.indexOf(u8, name, filter) == null) return;

        // Warm up, then double the repetitions until a batch is long enough
        // to time, and scale that up to a round.
        var repetitions: u64 = 1;
        while (true) {
            const start = Io.Timestamp.now(bench.io, .awake);
            for (0..repetitions) |_| try call(operation, context);
            const elapsed = bench.nanosSince(start);
            if (elapsed >= round_target_ns / 16) {
                repetitions = @max(1, (repetitions * round_target_ns + elapsed - 1) / elapsed);
                break;
            }
            repetitions *= 2;
        }

        var samples: [max_rounds]f64 = undefined;
        for (samples[0..bench.rounds]) |*sample| {
            const start = Io.Timestamp.now(bench.io, .awake);
            for (0..repetitions) |_| try call(operation, context);
            sample.* = @as(f64, @floatFromInt(bench.nanosSince(start))) / @as(f64, @floatFromInt(repetitions));
        }
        const sorted = samples[0..bench.rounds];
        std.mem.sort(f64, sorted, {}, std.sort.asc(f64));
        const p95_index = @min(sorted.len - 1, (sorted.len * 95 + 99) / 100 - 1);
        // A floor of a picosecond keeps the rates finite.
        const result: Result = .{
            .case = name,
            .ns_median = @max(sorted[sorted.len / 2], 1e-3),
            .ns_p95 = @max(sorted[p95_index], 1e-3),
            .iters = repetitions * bench.rounds,
            .work = work,
        };
        try bench.results.append(bench.arena, result);
        try bench.print(result);
    }

    /// Adds figures measured after the fact (how fragmented a heap ended up)
    /// to the case just run; nothing when `--only` skipped it.
    fn annotateLast(bench: *Bench, name: []const u8, extra: []const Extra) !void {
        if (bench.results.items.len == 0) return;
        const last = &bench.results.items[bench.results.items.len - 1];
        if (!std.mem.eql(u8, last.case, name)) return;
        const joined = try bench.arena.alloc(Extra, last.work.extra.len + extra.len);
        @memcpy(joined[0..last.work.extra.len], last.work.extra);
        @memcpy(joined[last.work.extra.len..], extra);
        last.work.extra = joined;
        for (extra) |figure| try bench.writer().print("{s:<44}{s} = {d:.4}\n", .{ "", figure.key, figure.value });
        try bench.writer().flush();
    }

    fn call(comptime operation: anytype, context: anytype) !void {
        const ReturnType = @typeInfo(@TypeOf(operation)).@"fn".return_type.?;
        if (@typeInfo(ReturnType) == .error_union) {
            try operation(context);
        } else {
            operation(context);
        }
    }

    fn print(bench: *Bench, result: Result) !void {
        const out = bench.writer();
        try out.print("{s:<44}{d:>9.3} us{d:>9.3} us{d:>8.1}%", .{
            result.case, result.ns_median / 1e3, result.ns_p95 / 1e3, spreadPercent(result),
        });
        if (result.work.bytes > 0) {
            try out.print("{d:>8.2} GB/s", .{gigabytesPerSecond(result)});
        } else if (result.work.items > 1) {
            try out.print("{d:>8.2} ns/item", .{result.ns_median / @as(f64, @floatFromInt(result.work.items))});
        } else {
            try out.print("{d:>8.2} Mop/s", .{1e3 / result.ns_median});
        }
        try out.writeAll("\n");
        try out.flush();
    }

    fn spreadPercent(result: Result) f64 {
        return if (result.ns_median > 0) 100 * (result.ns_p95 - result.ns_median) / result.ns_median else 0;
    }

    fn gigabytesPerSecond(result: Result) f64 {
        return @as(f64, @floatFromInt(result.work.bytes)) / result.ns_median;
    }

    fn finish(bench: *Bench) !void {
        defer bench.writer().flush() catch {};
        const path = bench.out_path orelse return;
        var json: Io.Writer.Allocating = .init(bench.gpa);
        defer json.deinit();
        const w = &json.writer;
        try w.print("{{\"schema\": \"fluxion-bench-v1\", \"lib\": \"{s}\", \"machine\": {{\"cpu\": \"{s}\", \"arch\": \"{s}\", \"os\": \"{s}\"}}, \"optimize\": \"{s}\", \"rounds\": {d},\n \"results\": [\n", .{
            bench.lib, builtin.cpu.model.name, @tagName(builtin.cpu.arch), @tagName(builtin.os.tag), @tagName(builtin.mode), bench.rounds,
        });
        for (bench.results.items, 0..) |result, index| {
            const items: f64 = @floatFromInt(result.work.items);
            try w.print("  {{\"lib\": \"{s}\", \"case\": \"{s}\", \"better\": \"lower\", \"ns_median\": {d}, \"ns_p95\": {d}, \"bytes\": {d}, \"iters\": {d}, \"extra\": {{\"spread_pct\": {d:.2}, \"ns_per_op\": {d:.3}, \"ops_per_s\": {d:.1}", .{
                bench.lib,                                         result.case,
                @as(u64, @intFromFloat(@round(result.ns_median))), @as(u64, @intFromFloat(@round(result.ns_p95))),
                result.work.bytes,                                 result.iters,
                spreadPercent(result),                             result.ns_median,
                1e9 / result.ns_median,
            });
            if (result.work.bytes > 0) try w.print(", \"gb_per_s\": {d:.3}", .{gigabytesPerSecond(result)});
            if (result.work.items > 1) try w.print(", \"items\": {d}, \"ns_per_item\": {d:.3}, \"items_per_s\": {d:.1}", .{
                result.work.items, result.ns_median / items, 1e9 * items / result.ns_median,
            });
            for (result.work.extra) |extra| try w.print(", \"{s}\": {d:.4}", .{ extra.key, extra.value });
            try w.print("}}}}{s}\n", .{if (index + 1 < bench.results.items.len) "," else ""});
        }
        try w.writeAll(" ]}\n");
        try Io.Dir.cwd().writeFile(bench.io, .{ .sub_path = path, .data = json.written() });
        try bench.writer().print("wrote {s}\n", .{path});
    }
};
