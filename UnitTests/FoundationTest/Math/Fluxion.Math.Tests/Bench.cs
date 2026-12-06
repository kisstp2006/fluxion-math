// SPDX-License-Identifier: BSL-1.0
// What a call costs, each loop in a method of its own that the JIT optimises
// fully from the start.
using System.Diagnostics;
using System.Runtime.CompilerServices;
using Fluxion.Math;

static class Bench
{
    const int N = 10_000_000;
    static readonly Vec3 Step = new(1e-7f, 2e-7f, 3e-7f);

    public static void Run(Mat4 m)
    {
        Report("Vec3 add, Fluxion.Math (C#)", AddManaged);
        Report("Vec3 add, through the C library", AddNative);
        // A rotation: multiplied by itself ten million times it stays a rotation.
        var turn = Mat4.FromQuat(Quat.FromEuler(0.3f, -1.1f, 0.7f));
        Report("Mat4 mul, Fluxion.Math (C#)", () => MulManaged(turn));
        Report("Mat4 mul, through the C library", () => MulNative(turn));
        Report("Mat4 mul point, Fluxion.Math (C#)", () => PointManaged(turn));
        Report("Mat4 mul point, through the C library", () => PointNative(turn));
        Report("Mat4 inverse, through the C library", () => InverseNative(m));
    }

    static void Report(string what, Func<float> loop)
    {
        loop();
        var clock = Stopwatch.StartNew();
        var sink = loop();
        clock.Stop();
        Console.WriteLine($"{what}: {clock.Elapsed.TotalNanoseconds / N:0.0} ns a call ({sink:0.###})");
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    static float AddManaged()
    {
        var acc = Vec3.Zero;
        for (var i = 0; i < N; i++) acc = acc + Step;
        return acc.X;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    static float AddNative()
    {
        var acc = Vec3.Zero;
        for (var i = 0; i < N; i++) acc = Native.fx_math_vec3_add(acc, Step);
        return acc.X;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    static float MulManaged(Mat4 m)
    {
        var acc = Mat4.Identity();
        for (var i = 0; i < N; i++) acc = acc * m;
        return acc.Cols[0].X;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    static float MulNative(Mat4 m)
    {
        var acc = Mat4.Identity();
        for (var i = 0; i < N; i++) acc = Native.fx_math_mat4_mul(acc, m);
        return acc.Cols[0].X;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    static float PointManaged(Mat4 m)
    {
        var p = new Vec3(1, 2, 3);
        for (var i = 0; i < N; i++) p = m.MulPoint(p);
        return p.X;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    static float PointNative(Mat4 m)
    {
        var p = new Vec3(1, 2, 3);
        for (var i = 0; i < N; i++) p = Native.fx_math_mat4_mul_point(m, p);
        return p.X;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    static float InverseNative(Mat4 m)
    {
        var sum = 0.0f;
        for (var i = 0; i < N; i++)
        {
            m.Inverse(out var inv);
            sum += inv.Cols[0].X;
        }
        return sum;
    }
}
