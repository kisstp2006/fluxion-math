// SPDX-License-Identifier: BSL-1.0
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace Fluxion.Math;

// The types of fluxion_math.h, field for field: each is the C struct's
// bytes, so a Vec3[] is a vertex buffer and a Mat4 a uniform block as they
// are. Their methods are in Methods.g.cs, every one a call into the C.

[StructLayout(LayoutKind.Sequential)]
public partial struct Vec2(float x, float y)
{
    public float X = x, Y = y;
    public static readonly Vec2 Zero = new(0, 0);
    public static readonly Vec2 One = new(1, 1);
    public static Vec2 operator +(Vec2 a, Vec2 b) => a.Add(b);
    public static Vec2 operator -(Vec2 a, Vec2 b) => a.Sub(b);
    public static Vec2 operator -(Vec2 v) => v.Neg();
    public static Vec2 operator *(Vec2 a, Vec2 b) => a.Mul(b);
    public static Vec2 operator *(Vec2 v, float s) => v.Scale(s);
    public static Vec2 operator /(Vec2 a, Vec2 b) => a.Div(b);
    public override readonly string ToString() => $"({X:0.###}, {Y:0.###})";
}

[StructLayout(LayoutKind.Sequential)]
public partial struct Vec3(float x, float y, float z)
{
    public float X = x, Y = y, Z = z;
    public static readonly Vec3 Zero = new(0, 0, 0);
    public static readonly Vec3 One = new(1, 1, 1);
    public static readonly Vec3 UnitX = new(1, 0, 0);
    public static readonly Vec3 UnitY = new(0, 1, 0);
    public static readonly Vec3 UnitZ = new(0, 0, 1);
    public static Vec3 operator +(Vec3 a, Vec3 b) => a.Add(b);
    public static Vec3 operator -(Vec3 a, Vec3 b) => a.Sub(b);
    public static Vec3 operator -(Vec3 v) => v.Neg();
    public static Vec3 operator *(Vec3 a, Vec3 b) => a.Mul(b);
    public static Vec3 operator *(Vec3 v, float s) => v.Scale(s);
    public static Vec3 operator /(Vec3 a, Vec3 b) => a.Div(b);
    public override readonly string ToString() => $"({X:0.###}, {Y:0.###}, {Z:0.###})";
}

[StructLayout(LayoutKind.Sequential)]
public partial struct Vec4(float x, float y, float z, float w)
{
    public float X = x, Y = y, Z = z, W = w;
    public static readonly Vec4 Zero = new(0, 0, 0, 0);
    public static readonly Vec4 One = new(1, 1, 1, 1);
    public static Vec4 operator +(Vec4 a, Vec4 b) => a.Add(b);
    public static Vec4 operator -(Vec4 a, Vec4 b) => a.Sub(b);
    public static Vec4 operator -(Vec4 v) => v.Neg();
    public static Vec4 operator *(Vec4 a, Vec4 b) => a.Mul(b);
    public static Vec4 operator *(Vec4 v, float s) => v.Scale(s);
    public override readonly string ToString() => $"({X:0.###}, {Y:0.###}, {Z:0.###}, {W:0.###})";
}

[InlineArray(2)] public struct Cols2 { private Vec2 _c; }
[InlineArray(3)] public struct Cols3 { private Vec3 _c; }
[InlineArray(4)] public struct Cols4 { private Vec4 _c; }
[InlineArray(6)] public struct Planes6 { private Plane _p; }

/// <summary>Column-major: Cols[c] is column c.</summary>
[StructLayout(LayoutKind.Sequential)]
public partial struct Mat2
{
    public Cols2 Cols;
    public static Mat2 operator *(Mat2 a, Mat2 b) => a.Mul(b);
    public static Vec2 operator *(Mat2 m, Vec2 v) => m.MulVec2(v);
}

[StructLayout(LayoutKind.Sequential)]
public partial struct Mat3
{
    public Cols3 Cols;
    public static Mat3 operator *(Mat3 a, Mat3 b) => a.Mul(b);
    public static Vec3 operator *(Mat3 m, Vec3 v) => m.MulVec3(v);
}

[StructLayout(LayoutKind.Sequential)]
public partial struct Mat4
{
    public Cols4 Cols;
    public static Mat4 operator *(Mat4 a, Mat4 b) => a.Mul(b);
    public static Vec4 operator *(Mat4 m, Vec4 v) => m.MulVec4(v);
}

/// <summary>A rotation: x, y, z the axis times the sine of half the angle, w its cosine.</summary>
[StructLayout(LayoutKind.Sequential)]
public partial struct Quat(float x, float y, float z, float w)
{
    public float X = x, Y = y, Z = z, W = w;
    public static Quat operator *(Quat a, Quat b) => a.Mul(b);
    public static Vec3 operator *(Quat q, Vec3 v) => q.Rotate(v);
}

/// <summary>Scale first, then rotation, then translation.</summary>
[StructLayout(LayoutKind.Sequential)]
public partial struct Transform(Vec3 translation, Quat rotation, Vec3 scale)
{
    public Vec3 Translation = translation;
    public Quat Rotation = rotation;
    public Vec3 Scale = scale;
    public static Transform operator *(Transform a, Transform b) => a.Mul(b);
}

[StructLayout(LayoutKind.Sequential)]
public struct Euler
{
    public float Pitch, Yaw, Roll;
}

[StructLayout(LayoutKind.Sequential)]
public partial struct Aabb(Vec3 min, Vec3 max)
{
    public Vec3 Min = min, Max = max;
}

/// <summary>A negative radius is the empty sphere.</summary>
[StructLayout(LayoutKind.Sequential)]
public partial struct Sphere(Vec3 center, float radius)
{
    public Vec3 Center = center;
    public float Radius = radius;
}

/// <summary>The points p with Normal.Dot(p) + D == 0.</summary>
[StructLayout(LayoutKind.Sequential)]
public partial struct Plane(Vec3 normal, float d)
{
    public Vec3 Normal = normal;
    public float D = d;
}

/// <summary>The direction is length one.</summary>
[StructLayout(LayoutKind.Sequential)]
public partial struct Ray
{
    public Vec3 Origin, Direction;
}

/// <summary>Left, right, bottom, top, near, far, every normal pointing in.</summary>
[StructLayout(LayoutKind.Sequential)]
public partial struct Frustum
{
    public Planes6 Planes;
}

[StructLayout(LayoutKind.Sequential)]
public struct TriangleHit
{
    public float T, U, V;
    private byte frontFacing;
    public readonly bool FrontFacing => frontFacing != 0;
}

public enum Containment : uint { Outside = 0, Intersecting = 1, Inside = 2 }
public enum PlaneSide : uint { Front = 0, Back = 1, On = 2 }
public enum Handedness : uint { Right = 0, Left = 1 }
public enum Depth : uint { NegOneToOne = 0, ZeroToOne = 1 }

public enum Ease : uint
{
    Linear,
    QuadIn, QuadOut, QuadInOut,
    CubicIn, CubicOut, CubicInOut,
    QuartIn, QuartOut, QuartInOut,
    QuintIn, QuintOut, QuintInOut,
    SineIn, SineOut, SineInOut,
    ExpoIn, ExpoOut, ExpoInOut,
    CircIn, CircOut, CircInOut,
    BackIn, BackOut, BackInOut,
    ElasticIn, ElasticOut, ElasticInOut,
    BounceIn, BounceOut, BounceInOut,
}

/// <summary>A graphics API's clip space.</summary>
[StructLayout(LayoutKind.Sequential)]
public partial struct Clip(Depth depth, bool flipY = false, bool reverseZ = false)
{
    public Depth Depth = depth;
    private byte flipY = flipY ? (byte)1 : (byte)0;
    private byte reverseZ = reverseZ ? (byte)1 : (byte)0;
    public readonly bool FlipY => flipY != 0;
    public readonly bool ReverseZ => reverseZ != 0;
}

[StructLayout(LayoutKind.Sequential)]
public struct PerspectiveDesc
{
    public float FovY, Aspect, ZNear, ZFar;
    public Clip Clip;
    public Handedness Handedness;
}

[StructLayout(LayoutKind.Sequential)]
public struct InfinitePerspectiveDesc
{
    public float FovY, Aspect, ZNear;
    public Clip Clip;
    public Handedness Handedness;
}

[StructLayout(LayoutKind.Sequential)]
public struct BoxProjection
{
    public float Left, Right, Bottom, Top, ZNear, ZFar;
    public Clip Clip;
    public Handedness Handedness;
}

/// <summary>The curves of fluxion_math.h: t clamped to [0, 1].</summary>
public static partial class Easing { }

/// <summary>The scalar functions, the projections and the camera of fluxion_math.h.</summary>
public static partial class FxMath
{
    public const float Pi = 3.14159265358979323846f;
    public const float Tau = 6.28318530717958647692f;
    public const uint AbiVersion = 1;

    /// <summary>Throws when the loaded library is not the one this binding was made for.</summary>
    public static void CheckLibrary()
    {
        if (MathAbiVersion() != AbiVersion)
            throw new BadImageFormatException("The fluxion_math library does not match Fluxion.Math.");
        if (Unsafe.SizeOf<Mat4>() != 64 || Unsafe.SizeOf<Transform>() != 40 || Unsafe.SizeOf<Clip>() != 8)
            throw new BadImageFormatException("Fluxion.Math's types are not the C layout.");
    }
}
