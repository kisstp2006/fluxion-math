// SPDX-License-Identifier: BSL-1.0
// What ManagedChecks.g.cs needs: random values, and sameness bit for bit.
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Fluxion.Math;

static unsafe partial class Checks
{
    /// <summary>Every function Fluxion.Math does in C#, against the library
    /// on the same random inputs: the same bits, or a failure per function.</summary>
    public static int ManagedAgainstNative()
    {
        var failed = new SortedSet<string>();
        var checkedNames = new HashSet<string>();
        Managed((name, ok) =>
        {
            checkedNames.Add(name);
            if (!ok) failed.Add(name);
        });
        foreach (var name in failed) Console.WriteLine($"FAIL {name}: C# and the C library give different bits");
        foreach (var name in ManagedFunctions.Names)
            if (!checkedNames.Contains(name)) { Console.WriteLine($"FAIL {name}: not checked"); failed.Add(name); }
        Console.WriteLine($"{checkedNames.Count} functions done in C#, checked against the C library: {checkedNames.Count - failed.Count} the same bit for bit");
        return failed.Count;
    }

    static bool Same<T>(T a, T b) where T : unmanaged =>
        MemoryMarshal.AsBytes(new ReadOnlySpan<T>(ref a)).SequenceEqual(MemoryMarshal.AsBytes(new ReadOnlySpan<T>(ref b)));

    static class R
    {
        static readonly Random random = new(1234);

        // Mostly ordinary numbers, some zeros, some very small and very large:
        // where the edges of the C's branches are.
        public static float F() => random.Next(10) switch
        {
            0 => 0.0f,
            1 => (float)(random.NextDouble() - 0.5) * 1e-6f,
            2 => (float)(random.NextDouble() - 0.5) * 1e6f,
            _ => (float)(random.NextDouble() - 0.5) * 200.0f,
        };
        public static bool B() => random.Next(2) == 0;
        public static Vec2 Vec2() => random.Next(8) == 0 ? default : new(F(), F());
        public static Vec3 Vec3() => random.Next(8) == 0 ? default : new(F(), F(), F());
        public static Vec4 Vec4() => random.Next(8) == 0 ? default : new(F(), F(), F(), F());
        public static Quat Quat() => new(F(), F(), F(), F());
        public static Aabb Aabb() => new(Vec3(), Vec3());
        public static Transform Transform() => new(Vec3(), Quat(), Vec3());
        public static Mat3 Mat3()
        {
            var m = default(Mat3);
            for (var i = 0; i < 3; i++) m.Cols[i] = Vec3();
            return m;
        }
        public static Mat4 Mat4()
        {
            var m = default(Mat4);
            for (var i = 0; i < 4; i++) m.Cols[i] = Vec4();
            return m;
        }
    }
}
