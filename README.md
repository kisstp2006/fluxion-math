# Fluxion Math

The arithmetic a renderer and a scene graph are made of. Written in C
(`Code/Foundation/Math/fluxion_math.h`), with a Zig API over it for Zig 0.17, a C# one for
.NET 10 and a C3 one. Eight pieces that fit together:

| Module | What it is |
| --- | --- |
| `scalar` | Angles in whichever unit they were typed in, ranges, frame-rate-independent smoothing, and comparing two floats that have been through a matrix. |
| `vec` | `Vec2`, `Vec3`, `Vec4`, as `extern struct`s with named fields. |
| `mat` | `Mat2`, `Mat3`, `Mat4`, column-major, with the three inverses an engine actually uses. |
| `Quat` | A rotation, as four numbers: composes with a multiply, interpolates along the shortest arc, and has no gimbal lock. |
| `Transform` | Where a thing is, which way it faces, and how big it is - the ten floats a scene graph should store instead of sixteen. |
| `proj` | Projections, and the one place OpenGL, Vulkan and Direct3D disagree. |
| `bounds` | `Aabb`, `Sphere`, `Plane`, `Ray`, `Frustum`, and the tests between them. |
| `ease` | The thirty-one curves that turn a number between zero and one into a different number between zero and one. |

Four decisions run through all of it:

**Everything is `f32`.** Not a generic parameter. A GPU takes `f32`, a vertex
buffer holds `f32`, and a type that could have been either has to be spelled
out at every call site for the sake of a second instantiation almost nobody
wants. A world large enough to need `f64` positions needs camera-relative
rendering, not a wider float.

**Every type is an `extern struct`.** `Vec3` is twelve bytes, `Mat4` is
sixty-four, and an array of either goes into a vertex buffer or a uniform
block with a `memcpy` and no repacking. `&m.cols[0].x` is sixteen floats a
driver takes as they are - no transpose on the way out, and no
`transpose = GL_TRUE` anywhere.

**The arithmetic is plain C, lane by lane**, written so the compiler can see
it whole: every function is inline, so `a.add(b).scale(s)` reaches the
optimiser as six multiplies and adds, which it packs into SSE on x86 and NEON
on ARM where that pays. There are no intrinsics in this library and no
`cpu.arch` switch: the same source is the fast path on a desktop, on a phone
and on a Raspberry Pi.

**Nothing here allocates.** There is no `Allocator` parameter in the whole
library, because there is nothing in it that outlives a stack frame.

## Four languages, one implementation

Every function is written once, in C, in `Code/Foundation/Math/fluxion_math.h`:
`static inline`, so a C caller pays nothing a hand-written expression would
not. Everything that is not Zig sits where the engine keeps its foundation
modules:

| Path | What it is |
| --- | --- |
| `Code/Foundation/Math/fluxion_math.h` | The C API. |
| `Code/Foundation/Math/Implementation/` | The translation unit that defines every function once more as a symbol (`FX_MATH_BUILD`, and `FX_MATH_SHARED` for the DLL). |
| `Code/Foundation/Math/C3/` | The C3 module, `fluxion::foundation::math`. |
| `Code/Foundation/Math/Managed/` | The C# binding, `Fluxion.Math`, and its generator. |
| `UnitTests/FoundationTest/Math/` | The C, C3 and C# tests. |
| `Tools/` | The build's helper scripts and generators, and the benchmark (`Tools/Bench/`, `zig build bench`). |
| `Data/Samples/` | The examples. |

- **Zig** (`src/`) is that header translated (`addTranslateC`), with the
  methods, optionals and enums Zig code expects over it. The translation is Zig
  source, so the calls inline and run at compile time like Zig's own; the Zig
  tests in `src/` check the C through it. `Mat4`'s products with a matrix, a
  vector, a point and a direction are written in Zig with `@Vector`, the C's
  sums in the C's order, so they keep the columns in registers and give the
  same bits.
- **C** callers include the header. `Implementation/fluxion_math.c` compiles every
  function once more as an exported symbol: `zig build native` makes a shared
  and a static library.
- **C#** (`Managed/Fluxion.Math`) calls that library: `Native.cs` and
  `Methods.g.cs` are generated from the header by `Managed/gen/gen_cs.py`, the
  types (`Types.cs`) are the C structs field for field. A call into native
  code costs about 10 ns, ten times a `Vec3` add, so the 96 smallest functions
  (`Managed/gen/managed_ops.py`: vector arithmetic, dot and cross, length and
  normalising, min and max, lerp, the quaternion product and rotation, a
  matrix times a vector or a point, `Transform.Apply`) are done in C#, the C's
  operations in the C's order. The tests run every one of them against the
  library on random inputs and fail on a single differing bit, so the two
  cannot drift apart.
- **C3** (`C3/fluxion_math.c3`, `module fluxion::foundation::math`) links the static
  library. Its types are the C structs field for field (the tests assert every
  size and offset), every function the C's: a method where the first argument
  is the type, a module function where it is not, `+ - * /` where the C#
  has them, and an Optional where the C answers false and fills an
  out-pointer (`math::DEGENERATE`, `math::MISS`). The tests check the bits
  against the header's own.

```c3
Mat4 model = math::mat4_from_trs({ 1, 2, 3 }, math::quat_from_euler(0.3, -1.1, 0.7), { 2, 2, 2 });
Mat4 inverse = model.inverse()!;
float t = math::ray_make(eye, forward).intersect_aabb(box)!;
```

`zig build test` runs the Zig tests and `c_test.c`; `zig build
test-managed` builds the library and runs the C# tests, and `zig build
test-c3` the C3 module's.

## Install

```bash
zig fetch --save git+https://github.com/kisstp2006/fluxion-math
```

Or, for a checkout next to your project, add to `build.zig.zon`:

```zig
.dependencies = .{
    .fluxion_math = .{ .path = "../fluxion-math" },
},
```

Either way, wire it up in `build.zig`:

```zig
const fluxion = b.dependency("fluxion_math", .{
    .target = target,
    .optimize = optimize,
});
exe.root_module.addImport("fluxion_math", fluxion.module("fluxion_math"));
```

```zig
const math = @import("fluxion_math");
```

## The one that matters: `proj`

A projection matrix has to answer two questions that have nothing to do with
each other, and almost every bug in one comes from having answered them in the
wrong place.

**`Clip` is what the API wants.** Not yours to choose. OpenGL takes a clip `z`
of `-1` at the near plane and `+1` at the far one; Vulkan, Direct3D, Metal and
WebGPU take `0` and `+1`. A matrix built for one and handed to the other does
not fail - it renders, with everything nearer than the middle distance clipped
away.

**`Handedness` is what your world does.** Entirely yours to choose, and the
same on every backend you ship on.

So a renderer picks the convention once, at startup, from whichever backend it
got:

```zig
const clip: math.Clip = switch (backend) {
    .gl     => .gl,       // -1 .. +1
    .vulkan => .vulkan,   //  0 .. +1, and y flipped
    .d3d    => .d3d,      //  0 .. +1
};
```

and every line after it is the same code:

```zig
const view = math.lookAt(eye, target, .unit_y, .right);
const projection = math.perspective(.{
    .fov_y = math.radians(60),
    .aspect = @as(f32, @floatFromInt(w)) / @as(f32, @floatFromInt(h)),
    .near = 0.5,
    .far = 500,
    .clip = clip,
});
```

`Clip` also carries `reverse_z`, which is not a convention any API imposes -
it is a precision trick, and a large one. A float depth buffer has most of its
resolution near zero and a perspective divide puts most of *its* resolution
near the camera; reversing the range lines the two up instead of fighting
them:

```zig
const projection = math.perspective(.{ ..., .clip = clip.reversed() });
const clear_depth = clip.reversed().depthRange().far;  // 0, not 1
```

There is `infinitePerspective` for a scene with no far plane, `frustum` for an
off-centre one (a stereo pair, a portal, a mirror), `orthographic` for a UI or
a shadow map, and `screen` for pixel coordinates with the origin at the top
left. Every one of them takes the same `clip` and the same `handedness`.

## Tour

### vec

```zig
const a = math.vec3(3, 4, 12);

a.len();                    // 13
a.norm();                   // length one, and `zero` for a zero vector
a.tryNorm();                // ...or null, if you would rather decide
a.dot(b);
a.cross(b);
a.reflect(surface_normal);  // bouncing off something
a.project(onto);            // the part of `a` along `onto`
a.reject(from);             // the rest of it, at right angles
a.clampLen(max_speed);      // a velocity cap, in one call
a.moveTowards(target, dt * speed);
```

Three widths, one shape. `Vec2` adds `crossZ`, `perp`, `angle`, `fromAngle`
and `rotate` for the two-dimensional cases; `Vec3` adds `cross` and `anyPerp`;
`Vec4` adds `perspectiveDivide`, which is the step between clip space and
normalised device coordinates.

`Vec3` is three lanes wide, not four. A padded fourth lane would make some
operations cheaper and every `@sizeOf` a lie, and the buffer layout is worth
more than the shuffle.

### mat

Column-major, applied to column vectors, so composition reads right to left:

```zig
const mvp = projection.mul(view).mul(model);   // model applies first
```

```zig
Mat4.fromTrs(position, rotation, scale);       // scale, then rotate, then move
m.mulPoint(p);                                 // w = 1: translation applies
m.mulDir(d);                                   // w = 0: it does not
m.project(p);                                  // ...and through the divide
m.normalMatrix();                              // for normals under a squash
```

Inverses come in three, because an engine's matrices are not general:

| Call | For | Cost |
| --- | --- | --- |
| `inverse` | anything, including a projection | sixteen cofactors |
| `inverseAffine` | a bottom row of `(0,0,0,1)`: every model, view and bone | a 3x3 inverse |
| `inverseRigid` | a rotation and a translation, no scale: a view matrix | a transpose |

### Quat

```zig
Quat.fromAxisAngle(.unit_y, math.radians(90));
Quat.fromEuler(pitch, yaw, roll);      // at the edges only
Quat.fromTo(from_direction, to_direction);
a.mul(b);                              // b first, like the matrices
q.rotate(v);
Quat.slerp(a, b, t);                   // shortest arc, constant rate
Quat.nlerp(a, b, t);                   // cheaper, indistinguishable up close
```

Printed as the turn it is, rather than as its four components:

```
90.0 deg about (0.000, 1.000, 0.000)
```

### Transform

Ten floats, not sixteen - because a matrix is the wrong thing to keep. You
cannot blend two matrices (halfway between them is a shear), and you cannot
ask one which way it is facing without pulling it apart.

```zig
const world = tank.mul(turret).mul(barrel);   // a scene graph chain
world.apply(point);
world.applyInverse(point);                    // exact, whatever the scale
world.forward();                              // its own -z, in world space
world.facing(target, .unit_y);
Transform.lerp(pose_a, pose_b, t);            // a pose, not a shear
```

Non-uniform scale is where composing two transforms stops being exact, and the
library says so where it happens: scaling along one axis and then turning is a
shear, and a shear is not a scale, a rotation and a position. `toMat4().mul()`
is the way out when the general answer is needed. This is what glTF and every
other scene graph do; the alternative is storing a matrix and losing
interpolation.

### bounds

```zig
const world_box = local_box.transformed(model.toMat4());
const frustum: math.Frustum = .fromViewProjection(projection.mul(view), clip);

switch (frustum.testAabb(world_box)) {
    .outside      => {},                    // never reaches the GPU
    .intersecting => testChildren(),
    .inside       => drawAllOfIt(),         // no more tests needed
}
```

Planes face inwards, and so does everything built on them, which is what makes
the frustum test six dot products and nothing else. The frustum comes out of
the matrix by Gribb and Hartmann's method, so it works for any projection this
library can build - perspective, orthographic, off-centre, infinite, reversed -
without being told which.

Picking is a ray:

```zig
const inverse_view_proj = view_proj.inverse().?;   // once a frame

const ray = math.Ray.throughPixel(inverse_view_proj, mouse, w, h, clip).?;
if (ray.intersectAabb(box)) |t| { ... }
if (ray.intersectSphere(s)) |t| { ... }
if (ray.intersectTriangle(a, b, c)) |hit| {
    // hit.t, and hit.u / hit.v for the texture lookup at that point
}
```

Every ray test answers `?f32` - the distance along the ray, or nothing. A ray
that starts inside a shape answers zero, because "how far until I hit
something" has no other sensible answer when you are already in it.

### ease

```zig
const x = math.lerp(from, to, math.ease.cubicOut(t));
```

All thirty-one Penner curves, and the same set as an enum for a curve that
comes from a file or an editor rather than from the source:

```zig
const kind: math.ease.Kind = .bounce_out;
const x = math.lerp(from, to, kind.apply(t));

kind.overshoots();    // does it leave [0, 1]? back and elastic do
kind.isMonotonic();   // does it only ever move forwards? bounce does not
```

`t` is clamped on the way in, so a timer that has run past its end holds there
rather than flying off it. `zig build example` draws all of them.

### scalar

The parts `std.math` stops just short of:

```zig
math.radians(90);  math.degrees(x);  math.scalar.turns(0.25);
math.scalar.wrapAngle(a);            // onto [-pi, pi]
math.scalar.lerpAngle(from, to, t);  // the short way round the seam
math.scalar.damp(current, target, half_life, dt);   // same at 60 and 144 Hz
math.approx(a, b);                   // relative, with an absolute floor
```

`damp` is the one worth knowing about: `lerp(current, target, 0.1)` every frame
moves at a speed that depends on how often it is called, so the same scene
feels different at 60 and 144 Hz. `damp` takes the time the gap should halve
in, which is a number that means something on its own.

## Everything together

```zig
const clip: math.Clip = .vulkan;   // whichever backend started

const view = math.lookAt(eye, .zero, .unit_y, .right);
const projection = math.perspective(.{
    .fov_y = math.radians(60),
    .aspect = 16.0 / 9.0,
    .near = 0.5,
    .far = 500,
    .clip = clip,
});
const view_proj = projection.mul(view);
const frustum: math.Frustum = .fromViewProjection(view_proj, clip);

for (objects) |object| {
    const model = object.transform.toMat4();
    if (frustum.testAabb(object.bounds.transformed(model)) == .outside) continue;

    const mvp = view_proj.mul(model);
    uploadUniform(&mvp.cols[0].x);   // sixteen floats, as they are
    draw(object);
}
```

`zig build example` runs the whole of that, prints the same camera under four
clip conventions side by side, walks a turret up a scene graph, culls five
objects, fires a ray through three pixels, and draws the easing curves in
ASCII.

## Build

```bash
zig build test          # the Zig tests and the C header test
zig build native        # the C library, shared (for C and .NET) and static (for C3)
zig build test-managed  # the C# binding's tests (.NET 10 SDK)
zig build test-c3       # the C3 module's tests (-Dc3c=<path> if c3c is not on PATH)
zig build example       # build and run the demo tour
zig build docs        # generate API docs into zig-out/docs
zig build bench         # time the bulk work (-- --out math.json writes fluxion-bench-v1)
```

## Conventions, and where they came from

The conventions are [HandmadeMath](https://github.com/HandmadeMath/HandmadeMath)'s,
which are OpenGL's, which are most textbooks': column-major matrices applied to
column vectors; right-handed by default with left-handed available everywhere
it means something; `w` last in a quaternion; and all four ways a projection
can be spelled - two handednesses by two depth ranges - present and named.
HandmadeMath is public domain, as is this.

Where this differs is that the choice is a value rather than four function
names. `HMM_Perspective_RH_NO` and its three siblings become one `perspective`
that takes a `Clip` and a `Handedness`, because in an engine with three
backends that choice is made once at startup and then carried, not written out
at every call site.

## Requirements

Zig 0.17.0, which also compiles the C. No dependencies; the C library's
`tanf`, `acosf`, `asinf`, `atan2f` and `fmodf` are the only things linked. The
C# binding needs the .NET 10 SDK.

## License


`SPDX-License-Identifier: BSL-1.0`

[Boost Software License 1.0](LICENSE) - permissive, and short enough to read
in a minute: use it, change it, ship it, in anything. The one obligation is
that the copyright notice and the licence text travel with the *source*; a
binary built from it carries nothing, which is the difference from MIT and
BSD and the reason this is the usual choice for a library that ends up
compiled into somebody else's program.

Fluxion libraries are licensed by layer: the foundation is CC0, the engine
infrastructure this one belongs to is BSL-1.0, and what builds on top of it
is BSD.
