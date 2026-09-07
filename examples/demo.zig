// SPDX-License-Identifier: CC0-1.0

//! A tour of Fluxion Math. Run it with `zig build example`.
//!
//! It builds one frame of a renderer: a camera, a small scene graph, the
//! culling decision for each object in it, and the ray under the cursor. The
//! same scene is projected for OpenGL, Vulkan and Direct3D, side by side,
//! which is the whole argument for `proj.Clip` in one table.

const std = @import("std");
const Io = std.Io;
const math = @import("fluxion_math");

const Vec3 = math.Vec3;
const Transform = math.Transform;
const Aabb = math.Aabb;

const width: f32 = 1920;
const height: f32 = 1080;

/// One thing in the scene: where it is, and the box it fills in its own space.
const Object = struct {
    name: []const u8,
    transform: Transform,
    local_bounds: Aabb,

    fn worldBounds(self: Object) Aabb {
        return self.local_bounds.transformed(self.transform.toMat4());
    }
};

const unit_cube: Aabb = .init(.splat(-1), .splat(1));

const scene = [_]Object{
    .{
        .name = "player",
        .transform = .init(.zero, .fromAxisAngle(.unit_y, math.radians(30)), .one),
        .local_bounds = unit_cube,
    },
    .{
        .name = "crate",
        .transform = .init(.init(6, 0, -14), .identity, .splat(2)),
        .local_bounds = unit_cube,
    },
    .{
        .name = "far tower",
        .transform = .init(.init(0, 20, -180), .identity, .init(4, 20, 4)),
        .local_bounds = unit_cube,
    },
    .{
        .name = "behind camera",
        .transform = .fromTranslation(.init(0, 0, 40)),
        .local_bounds = unit_cube,
    },
    .{
        .name = "over the horizon",
        .transform = .fromTranslation(.init(0, 0, -900)),
        .local_bounds = unit_cube,
    },
};

pub fn main(init: std.process.Init) !void {
    var stdout_buffer: [8192]u8 = undefined;
    var stdout: Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const out = &stdout.interface;

    try vectors(out);
    try theThreeBackends(out);
    try theSceneGraph(out);
    try culling(out);
    try picking(out);
    try easing(out);

    try out.flush();
}

// -------------------------------------------------------------------------
// Vectors
// -------------------------------------------------------------------------

fn vectors(out: *Io.Writer) !void {
    try out.writeAll("\n--- vectors ---\n");

    const a: Vec3 = .init(3, 4, 12);
    const b: Vec3 = .init(1, 0, 0);

    try out.print(
        \\a          {f}
        \\b          {f}
        \\a + b      {f}
        \\a . b      {d:.3}
        \\a x b      {f}
        \\|a|        {d:.3}
        \\norm(a)    {f}
        \\angle(a,b) {d:.1} deg
        \\
    , .{
        a,          b,
        a.add(b),   a.dot(b),
        a.cross(b), a.len(),
        a.norm(),   math.degrees(a.angleBetween(b)),
    });

    // The layout is the reason these can go straight into a buffer.
    const vertices = [_]Vec3{ .init(0, 0, 0), .init(1, 0, 0), .init(0, 1, 0) };
    try out.print(
        "\n{d} vertices is {d} bytes, and @sizeOf(Vec3) is {d} - no padding, " ++
            "so this array is a vertex buffer already.\n",
        .{ vertices.len, @sizeOf(@TypeOf(vertices)), @sizeOf(Vec3) },
    );
}

// -------------------------------------------------------------------------
// The three backends
// -------------------------------------------------------------------------

fn theThreeBackends(out: *Io.Writer) !void {
    try out.writeAll("\n--- the same camera, three clip conventions ---\n\n");

    const named = [_]struct { name: []const u8, clip: math.Clip }{
        .{ .name = "OpenGL", .clip = .gl },
        .{ .name = "Vulkan", .clip = .vulkan },
        .{ .name = "Direct3D", .clip = .d3d },
        .{ .name = "Vulkan, reverse-Z", .clip = math.Clip.vulkan.reversed() },
    };

    try out.print("{s: <18} {s: <14} {s: <7} {s: <9} {s}\n", .{
        "backend", "depth range", "flip y", "near -> z", "far -> z",
    });

    for (named) |entry| {
        const projection = math.perspective(.{
            .fov_y = math.radians(60),
            .aspect = width / height,
            .near = 0.5,
            .far = 500,
            .clip = entry.clip,
        });

        // Where the near and far planes actually land, measured rather than
        // asserted: a point half a unit in front of the camera, and one 500
        // units out.
        const at_near = projection.project(.init(0, 0, -0.5)).?;
        const at_far = projection.project(.init(0, 0, -500)).?;
        const range = entry.clip.depthRange();

        try out.print("{s: <18} {s: <14} {s: <7} {d: <9.3} {d:.3}\n", .{
            entry.name,
            switch (entry.clip.depth) {
                .neg_one_to_one => "-1 .. +1",
                .zero_to_one => "0 .. +1",
            },
            if (entry.clip.flip_y) "yes" else "no",
            at_near.z,
            at_far.z,
        });
        std.debug.assert(math.approx(at_near.z, range.near));
        std.debug.assert(math.approx(at_far.z, range.far));
    }

    try out.writeAll(
        \\
        \\Every other line of the renderer is the same. Only the `Clip` that
        \\went into the projection differed, and it came from whichever backend
        \\started.
        \\
    );
}

// -------------------------------------------------------------------------
// A scene graph
// -------------------------------------------------------------------------

fn theSceneGraph(out: *Io.Writer) !void {
    try out.writeAll("\n--- a turret on a tank ---\n\n");

    // Three transforms in a chain. Each is written in its parent's space,
    // which is the only way a person can reason about it.
    const tank: Transform = .init(
        .init(20, 0, 5),
        .fromAxisAngle(.unit_y, math.radians(45)),
        .one,
    );
    const turret: Transform = .init(
        .init(0, 2, 0),
        .fromAxisAngle(.unit_y, math.radians(30)),
        .one,
    );
    const barrel: Transform = .fromTranslation(.init(0, 0.5, -3));

    const world = tank.mul(turret).mul(barrel);
    const muzzle = world.apply(.init(0, 0, -2));

    try out.print(
        \\tank      {f}
        \\turret    {f}
        \\barrel    {f}
        \\
        \\barrel in world space
        \\          {f}
        \\muzzle    {f}
        \\aiming    {f}
        \\
    , .{ tank, turret, barrel, world, muzzle, world.forward() });

    // And back down the chain: where is that muzzle, in the barrel's own
    // space? Where it always was.
    const local = world.applyInverse(muzzle);
    try out.print("\nand back into the barrel's own space: {f}\n", .{local});
}

// -------------------------------------------------------------------------
// Culling
// -------------------------------------------------------------------------

fn culling(out: *Io.Writer) !void {
    try out.writeAll("\n--- what the camera can see ---\n\n");

    const clip: math.Clip = .vulkan;
    const view = math.lookAt(.init(0, 8, 20), .zero, .unit_y, .right);
    const projection = math.perspective(.{
        .fov_y = math.radians(60),
        .aspect = width / height,
        .near = 0.5,
        .far = 500,
        .clip = clip,
    });
    const frustum: math.Frustum = .fromViewProjection(projection.mul(view), clip);

    try out.print("{s: <18} {s: <14} {s}\n", .{ "object", "verdict", "world bounds" });
    for (scene) |object| {
        const box = object.worldBounds();
        try out.print("{s: <18} {s: <14} {f}\n", .{
            object.name,
            @tagName(frustum.testAabb(box)),
            box,
        });
    }

    try out.writeAll(
        \\
        \\`inside` needs no further testing - nor do any of its children.
        \\`intersecting` is the one that has to be looked at more closely.
        \\`outside` is the whole point: it never reaches the GPU.
        \\
    );
}

// -------------------------------------------------------------------------
// Picking
// -------------------------------------------------------------------------

fn picking(out: *Io.Writer) !void {
    try out.writeAll("\n--- a click, turned into a thing ---\n\n");

    const clip: math.Clip = .vulkan;
    const view = math.lookAt(.init(0, 8, 20), .zero, .unit_y, .right);
    const projection = math.perspective(.{
        .fov_y = math.radians(60),
        .aspect = width / height,
        .near = 0.5,
        .far = 500,
        .clip = clip,
    });
    // Once per frame, not once per click.
    const inverse_view_proj = projection.mul(view).inverse().?;

    const pixels = [_]math.Vec2{
        .init(width / 2, height / 2),
        .init(1400, 700),
        .init(100, 100),
    };

    for (pixels) |pixel| {
        const ray = math.Ray.throughPixel(
            inverse_view_proj,
            pixel,
            width,
            height,
            clip,
        ).?;

        try out.print("pixel ({d:.0}, {d:.0})  {f}\n", .{ pixel.x, pixel.y, ray });

        // What did it hit? Nearest first, which is what a picker wants.
        var nearest: ?struct { name: []const u8, t: f32 } = null;
        for (scene) |object| {
            const t = ray.intersectAabb(object.worldBounds()) orelse continue;
            if (nearest == null or t < nearest.?.t) {
                nearest = .{ .name = object.name, .t = t };
            }
        }

        if (nearest) |hit| {
            try out.print("    hit {s} at {d:.2} units, {f}\n", .{
                hit.name,
                hit.t,
                ray.at(hit.t),
            });
        } else {
            try out.writeAll("    hit nothing\n");
        }
    }

    // The same ray against a triangle, which is where a mesh-accurate pick
    // ends up.
    const ray = math.Ray.throughPixel(
        inverse_view_proj,
        .init(width / 2, height / 2),
        width,
        height,
        clip,
    ).?;
    const a: Vec3 = .init(-2, -2, 0);
    const b: Vec3 = .init(2, -2, 0);
    const c: Vec3 = .init(0, 2, 0);
    if (ray.intersectTriangle(a, b, c)) |hit| {
        try out.print(
            "\nagainst one triangle: {d:.2} units, barycentric ({d:.3}, {d:.3}), {s}\n",
            .{
                hit.t,
                hit.u,
                hit.v,
                if (hit.front_facing) "front facing" else "back facing",
            },
        );
    }
}

// -------------------------------------------------------------------------
// Easing
// -------------------------------------------------------------------------

fn easing(out: *Io.Writer) !void {
    try out.writeAll("\n--- the curves, drawn ---\n\n");

    const shown = [_]math.ease.Kind{
        .linear,   .quad_in,  .cubic_out,   .sine_in_out,
        .expo_out, .back_out, .elastic_out, .bounce_out,
    };

    const rows: usize = 12;
    const cols: usize = 44;
    // The chart runs from -0.3 to 1.3, so the curves that overshoot have room
    // to show that they do.
    const top: f32 = 1.3;
    const span: f32 = 1.6;
    const row_height: f32 = span / @as(f32, rows);

    for (shown) |kind| {
        try out.print("{s} ({s})\n", .{
            @tagName(kind),
            if (kind.isMonotonic()) "only ever forwards" else "goes backwards",
        });

        var row: usize = 0;
        while (row < rows) : (row += 1) {
            // The top row is the highest value the curve reaches, so the
            // overshooting ones have room to show it.
            const level = top - (@as(f32, @floatFromInt(row)) + 0.5) * row_height;
            try out.writeAll("  ");
            var col: usize = 0;
            while (col < cols) : (col += 1) {
                const t = @as(f32, @floatFromInt(col)) / @as(f32, cols - 1);
                const value = kind.apply(t);
                const band = row_height / 2;
                try out.writeByte(if (@abs(value - level) < band)
                    '#'
                else if (@abs(level) < band)
                    '-'
                else if (@abs(level - 1) < band)
                    '-'
                else
                    ' ');
            }
            try out.writeByte('\n');
        }
        try out.writeByte('\n');
    }

    // And what one is actually for.
    const from: Vec3 = .init(0, 0, 0);
    const to: Vec3 = .init(10, 0, 0);
    try out.writeAll("a move from (0,0,0) to (10,0,0), eased:\n");
    var i: usize = 0;
    while (i <= 10) : (i += 1) {
        const t = @as(f32, @floatFromInt(i)) / 10;
        const eased = Vec3.lerp(from, to, math.ease.cubicInOut(t));
        try out.print("  t {d:.1}  x {d:6.3}\n", .{ t, eased.x });
    }
}
