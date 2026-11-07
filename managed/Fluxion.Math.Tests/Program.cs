// SPDX-License-Identifier: BSL-1.0
// The C# binding against the C library: layouts, a few results per piece,
// and what one call costs.
using System.Diagnostics;
using Fluxion.Math;

var failures = 0;
void Check(bool ok, string what)
{
    if (ok) return;
    Console.WriteLine($"FAIL {what}");
    failures++;
}

FxMath.CheckLibrary();

var v = new Vec3(3, 4, 0);
Check(FxMath.Approx(v.Len(), 5), "Vec3.Len");
Check(!Vec3.Zero.TryNorm(out _), "Vec3.TryNorm of zero");
Check((v + Vec3.One).ApproxEql(new Vec3(4, 5, 1)), "Vec3 +");
Check(Vec3.UnitX.Cross(Vec3.UnitY).ApproxEql(Vec3.UnitZ), "Vec3.Cross");

var q = Quat.FromEuler(0.3f, -1.1f, 0.7f);
var m = Mat4.FromTrs(new Vec3(1, 2, 3), q, Vec3.Make(2, 2, 2));
Check(m.Inverse(out var inv) && (m * inv).ApproxEql(Mat4.Identity()), "Mat4.Inverse");
var t = Transform.FromMat4(m);
Check(t.ApproxEql(new Transform(new Vec3(1, 2, 3), q, new Vec3(2, 2, 2))), "Transform.FromMat4");
Check((q * Vec3.UnitX).ApproxEql(m.MulDir(Vec3.UnitX).Scale(0.5f)), "Quat.Rotate");

var proj = FxMath.Perspective(new PerspectiveDesc
{
    FovY = FxMath.Radians(60), Aspect = 1, ZNear = 1, ZFar = 100, Clip = Clip.D3d(), Handedness = Handedness.Right,
});
var view = FxMath.LookAt(new Vec3(0, 0, 10), Vec3.Zero, Vec3.UnitY, Handedness.Right);
var frustum = Frustum.FromViewProjection(proj * view, Clip.D3d());
Check(frustum.TestAabb(new Aabb(Vec3.Make(-1, -1, -1), Vec3.One)) == Containment.Inside, "Frustum.TestAabb inside");
Check(frustum.TestSphere(new Sphere(new Vec3(0, 0, 200), 1)) == Containment.Outside, "Frustum.TestSphere outside");

ReadOnlySpan<Vec3> points = [new(1, 0, 0), new(-1, 2, 0), new(0, 0, 3)];
var box = Aabb.FromPoints(points);
Check(box.Min.ApproxEql(new Vec3(-1, 0, 0)) && box.Max.ApproxEql(new Vec3(1, 2, 3)), "Aabb.FromPoints");
Span<Vec3> corners = stackalloc Vec3[8];
box.Corners(corners);
Check(corners[7].ApproxEql(box.Max), "Aabb.Corners");
var ray = Ray.Make(new Vec3(0, 1, 10), new Vec3(0, 0, -1));
Check(ray.IntersectAabb(box, out var hit) && FxMath.Approx(hit, 7), "Ray.IntersectAabb");
Check(Easing.Apply(Ease.BounceOut, 1) == 1 && Easing.Overshoots(Ease.BackIn), "Easing");

// What a call costs: ten million Vec3 additions through the C library.
var acc = Vec3.Zero;
var step = new Vec3(1e-7f, 2e-7f, 3e-7f);
var clock = Stopwatch.StartNew();
for (var i = 0; i < 10_000_000; i++) acc = acc + step;
clock.Stop();
Console.WriteLine($"Vec3 add through the C library: {clock.Elapsed.TotalNanoseconds / 10_000_000:0.0} ns a call ({acc})");
var acc2 = Vec3.Zero;
clock.Restart();
for (var i = 0; i < 10_000_000; i++) acc2 = new Vec3(acc2.X + step.X, acc2.Y + step.Y, acc2.Z + step.Z);
clock.Stop();
Console.WriteLine($"Vec3 add written in C#: {clock.Elapsed.TotalNanoseconds / 10_000_000:0.0} ns ({acc2})");
var mm = Mat4.Identity();
clock.Restart();
for (var i = 0; i < 10_000_000; i++) mm = mm * m;
clock.Stop();
Console.WriteLine($"Mat4 mul through the C library: {clock.Elapsed.TotalNanoseconds / 10_000_000:0.0} ns a call");

Console.WriteLine(failures == 0 ? "Fluxion.Math: all checks passed" : $"Fluxion.Math: {failures} failed");
return failures == 0 ? 0 : 1;
