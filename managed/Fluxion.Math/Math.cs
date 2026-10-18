// SPDX-License-Identifier: BSL-1.0
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
namespace Fluxion.Math;

public enum Handedness : uint { Right = 0, Left = 1 }
public enum Depth : uint { NegOneToOne = 0, ZeroToOne = 1 }
public enum Containment : uint { Outside = 0, Intersecting = 1, Inside = 2 }
public enum PlaneClass : uint { Front = 0, Back = 1, On = 2 }
public enum Side : uint { Left = 0, Right = 1, Bottom = 2, Top = 3, Near = 4, Far = 5 }
public enum EaseKind : uint { Linear = 0, QuadIn = 1, QuadOut = 2, QuadInOut = 3, CubicIn = 4, CubicOut = 5, CubicInOut = 6, QuartIn = 7, QuartOut = 8, QuartInOut = 9, QuintIn = 10, QuintOut = 11, QuintInOut = 12, SineIn = 13, SineOut = 14, SineInOut = 15, ExpoIn = 16, ExpoOut = 17, ExpoInOut = 18, CircIn = 19, CircOut = 20, CircInOut = 21, BackIn = 22, BackOut = 23, BackInOut = 24, ElasticIn = 25, ElasticOut = 26, ElasticInOut = 27, BounceIn = 28, BounceOut = 29, BounceInOut = 30 }
[InlineArray(2)] public struct Vec2Array2 { private Vec2 element; }
[InlineArray(3)] public struct Vec3Array3 { private Vec3 element; }
[InlineArray(4)] public struct Vec4Array4 { private Vec4 element; }
[InlineArray(6)] public struct PlaneArray6 { private Plane element; }
[InlineArray(2)] public struct FloatArray2 { private float element; }
[InlineArray(3)] public struct FloatArray3 { private float element; }
[InlineArray(4)] public struct FloatArray4 { private float element; }
[InlineArray(16)] public struct FloatArray16 { private float element; }
[InlineArray(8)] public struct Vec3Array8 { private Vec3 element; }
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Vec2
{
    public float X;
    public float Y;
    public Vec2(float x, float y) { X = x; Y = y; }
    public static Vec2 Zero => default;
    public static Vec2 One => new(1, 1);
    public static Vec2 UnitX => new(1, 0);
    public static Vec2 UnitY => new(0, 1);
    public static Vec2 Init(float x, float y) { Vec2 result; Native.fxm_vec2_init(&result, x, y); return result; }
    public static Vec2 Splat(float value) { Vec2 result; Native.fxm_vec2_splat(&result, value); return result; }
    public static float[] Array(Vec2 self) { Native.Float2 result; Native.fxm_vec2_array(&result, &self); var array = new float[2]; for (int i = 0; i < array.Length; i++) array[i] = result.Values[i]; return array; }
    public readonly float[] Array() => Array(this);
    public static Vec2 FromArray(ReadOnlySpan<float> a) { if (a.Length != 2) throw new ArgumentException("Expected 2 elements", nameof(a)); fixed (float* a_ptr = a) { Vec2 result; Native.fxm_vec2_from_array(&result, a_ptr); return result; } }
    public static Vec2 Add(Vec2 a, Vec2 b) { Vec2 result; Native.fxm_vec2_add(&result, &a, &b); return result; }
    public readonly Vec2 Add(Vec2 b) => Add(this, b);
    public static Vec2 Sub(Vec2 a, Vec2 b) { Vec2 result; Native.fxm_vec2_sub(&result, &a, &b); return result; }
    public readonly Vec2 Sub(Vec2 b) => Sub(this, b);
    public static Vec2 Mul(Vec2 a, Vec2 b) { Vec2 result; Native.fxm_vec2_mul(&result, &a, &b); return result; }
    public readonly Vec2 Mul(Vec2 b) => Mul(this, b);
    public static Vec2 Div(Vec2 a, Vec2 b) { Vec2 result; Native.fxm_vec2_div(&result, &a, &b); return result; }
    public readonly Vec2 Div(Vec2 b) => Div(this, b);
    public static Vec2 Scale(Vec2 self, float s) { Vec2 result; Native.fxm_vec2_scale(&result, &self, s); return result; }
    public readonly Vec2 Scale(float s) => Scale(this, s);
    public static Vec2 Neg(Vec2 self) { Vec2 result; Native.fxm_vec2_neg(&result, &self); return result; }
    public readonly Vec2 Neg() => Neg(this);
    public static Vec2 MulAdd(Vec2 a, Vec2 b, float s) { Vec2 result; Native.fxm_vec2_mul_add(&result, &a, &b, s); return result; }
    public readonly Vec2 MulAdd(Vec2 b, float s) => MulAdd(this, b, s);
    public static float Dot(Vec2 a, Vec2 b) { return (float)Native.fxm_vec2_dot(&a, &b); }
    public readonly float Dot(Vec2 b) => Dot(this, b);
    public static float CrossZ(Vec2 a, Vec2 b) { return (float)Native.fxm_vec2_cross_z(&a, &b); }
    public readonly float CrossZ(Vec2 b) => CrossZ(this, b);
    public static Vec2 Perp(Vec2 self) { Vec2 result; Native.fxm_vec2_perp(&result, &self); return result; }
    public readonly Vec2 Perp() => Perp(this);
    public static float LenSq(Vec2 self) { return (float)Native.fxm_vec2_len_sq(&self); }
    public readonly float LenSq() => LenSq(this);
    public static float Len(Vec2 self) { return (float)Native.fxm_vec2_len(&self); }
    public readonly float Len() => Len(this);
    public static float DistSq(Vec2 a, Vec2 b) { return (float)Native.fxm_vec2_dist_sq(&a, &b); }
    public readonly float DistSq(Vec2 b) => DistSq(this, b);
    public static float Dist(Vec2 a, Vec2 b) { return (float)Native.fxm_vec2_dist(&a, &b); }
    public readonly float Dist(Vec2 b) => Dist(this, b);
    public static Vec2 Norm(Vec2 self) { Vec2 result; Native.fxm_vec2_norm(&result, &self); return result; }
    public readonly Vec2 Norm() => Norm(this);
    public static Vec2? TryNorm(Vec2 self) { Vec2 result; if (Native.fxm_vec2_try_norm(&result, &self) == 0) return null; return result; }
    public readonly Vec2? TryNorm() => TryNorm(this);
    public static Vec2 ClampLen(Vec2 self, float max_len) { Vec2 result; Native.fxm_vec2_clamp_len(&result, &self, max_len); return result; }
    public readonly Vec2 ClampLen(float max_len) => ClampLen(this, max_len);
    public static Vec2 Min(Vec2 a, Vec2 b) { Vec2 result; Native.fxm_vec2_min(&result, &a, &b); return result; }
    public readonly Vec2 Min(Vec2 b) => Min(this, b);
    public static Vec2 Max(Vec2 a, Vec2 b) { Vec2 result; Native.fxm_vec2_max(&result, &a, &b); return result; }
    public readonly Vec2 Max(Vec2 b) => Max(this, b);
    public static Vec2 Clamp(Vec2 self, Vec2 low, Vec2 high) { Vec2 result; Native.fxm_vec2_clamp(&result, &self, &low, &high); return result; }
    public readonly Vec2 Clamp(Vec2 low, Vec2 high) => Clamp(this, low, high);
    public static Vec2 Abs(Vec2 self) { Vec2 result; Native.fxm_vec2_abs(&result, &self); return result; }
    public readonly Vec2 Abs() => Abs(this);
    public static Vec2 Floor(Vec2 self) { Vec2 result; Native.fxm_vec2_floor(&result, &self); return result; }
    public readonly Vec2 Floor() => Floor(this);
    public static Vec2 Ceil(Vec2 self) { Vec2 result; Native.fxm_vec2_ceil(&result, &self); return result; }
    public readonly Vec2 Ceil() => Ceil(this);
    public static Vec2 Round(Vec2 self) { Vec2 result; Native.fxm_vec2_round(&result, &self); return result; }
    public readonly Vec2 Round() => Round(this);
    public static float MaxComp(Vec2 self) { return (float)Native.fxm_vec2_max_comp(&self); }
    public readonly float MaxComp() => MaxComp(this);
    public static float MinComp(Vec2 self) { return (float)Native.fxm_vec2_min_comp(&self); }
    public readonly float MinComp() => MinComp(this);
    public static Vec2 Lerp(Vec2 a, Vec2 b, float t) { Vec2 result; Native.fxm_vec2_lerp(&result, &a, &b, t); return result; }
    public readonly Vec2 Lerp(Vec2 b, float t) => Lerp(this, b, t);
    public static Vec2 Reflect(Vec2 self, Vec2 normal) { Vec2 result; Native.fxm_vec2_reflect(&result, &self, &normal); return result; }
    public readonly Vec2 Reflect(Vec2 normal) => Reflect(this, normal);
    public static Vec2 Project(Vec2 self, Vec2 onto) { Vec2 result; Native.fxm_vec2_project(&result, &self, &onto); return result; }
    public readonly Vec2 Project(Vec2 onto) => Project(this, onto);
    public static Vec2 Reject(Vec2 self, Vec2 @from) { Vec2 result; Native.fxm_vec2_reject(&result, &self, &@from); return result; }
    public readonly Vec2 Reject(Vec2 @from) => Reject(this, @from);
    public static float AngleBetween(Vec2 self, Vec2 b) { return (float)Native.fxm_vec2_angle_between(&self, &b); }
    public readonly float AngleBetween(Vec2 b) => AngleBetween(this, b);
    public static float Angle(Vec2 self) { return (float)Native.fxm_vec2_angle(&self); }
    public readonly float Angle() => Angle(this);
    public static Vec2 FromAngle(float radians) { Vec2 result; Native.fxm_vec2_from_angle(&result, radians); return result; }
    public static Vec2 Rotate(Vec2 self, float radians) { Vec2 result; Native.fxm_vec2_rotate(&result, &self, radians); return result; }
    public readonly Vec2 Rotate(float radians) => Rotate(this, radians);
    public static Vec2 MoveTowards(Vec2 self, Vec2 target, float max_delta) { Vec2 result; Native.fxm_vec2_move_towards(&result, &self, &target, max_delta); return result; }
    public readonly Vec2 MoveTowards(Vec2 target, float max_delta) => MoveTowards(this, target, max_delta);
    public static bool Eql(Vec2 a, Vec2 b) { return Native.fxm_vec2_eql(&a, &b) != 0; }
    public readonly bool Eql(Vec2 b) => Eql(this, b);
    public static bool ApproxEql(Vec2 a, Vec2 b) { return Native.fxm_vec2_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Vec2 b) => ApproxEql(this, b);
    public static bool IsFinite(Vec2 self) { return Native.fxm_vec2_is_finite(&self) != 0; }
    public readonly bool IsFinite() => IsFinite(this);
    public static Vec3 Vec3(Vec2 self, float z) { Vec3 result; Native.fxm_vec2_vec3(&result, &self, z); return result; }
    public readonly Vec3 Vec3(float z) => Vec3(this, z);
    public static Vec4 Vec4(Vec2 self, float z, float w) { Vec4 result; Native.fxm_vec2_vec4(&result, &self, z, w); return result; }
    public readonly Vec4 Vec4(float z, float w) => Vec4(this, z, w);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Vec3
{
    public float X;
    public float Y;
    public float Z;
    public Vec3(float x, float y, float z) { X = x; Y = y; Z = z; }
    public static Vec3 Zero => default;
    public static Vec3 One => new(1, 1, 1);
    public static Vec3 UnitX => new(1, 0, 0);
    public static Vec3 UnitY => new(0, 1, 0);
    public static Vec3 UnitZ => new(0, 0, 1);
    public static Vec3 Init(float x, float y, float z) { Vec3 result; Native.fxm_vec3_init(&result, x, y, z); return result; }
    public static Vec3 Splat(float value) { Vec3 result; Native.fxm_vec3_splat(&result, value); return result; }
    public static float[] Array(Vec3 self) { Native.Float3 result; Native.fxm_vec3_array(&result, &self); var array = new float[3]; for (int i = 0; i < array.Length; i++) array[i] = result.Values[i]; return array; }
    public readonly float[] Array() => Array(this);
    public static Vec3 FromArray(ReadOnlySpan<float> a) { if (a.Length != 3) throw new ArgumentException("Expected 3 elements", nameof(a)); fixed (float* a_ptr = a) { Vec3 result; Native.fxm_vec3_from_array(&result, a_ptr); return result; } }
    public static Vec3 Add(Vec3 a, Vec3 b) { Vec3 result; Native.fxm_vec3_add(&result, &a, &b); return result; }
    public readonly Vec3 Add(Vec3 b) => Add(this, b);
    public static Vec3 Sub(Vec3 a, Vec3 b) { Vec3 result; Native.fxm_vec3_sub(&result, &a, &b); return result; }
    public readonly Vec3 Sub(Vec3 b) => Sub(this, b);
    public static Vec3 Mul(Vec3 a, Vec3 b) { Vec3 result; Native.fxm_vec3_mul(&result, &a, &b); return result; }
    public readonly Vec3 Mul(Vec3 b) => Mul(this, b);
    public static Vec3 Div(Vec3 a, Vec3 b) { Vec3 result; Native.fxm_vec3_div(&result, &a, &b); return result; }
    public readonly Vec3 Div(Vec3 b) => Div(this, b);
    public static Vec3 Scale(Vec3 self, float s) { Vec3 result; Native.fxm_vec3_scale(&result, &self, s); return result; }
    public readonly Vec3 Scale(float s) => Scale(this, s);
    public static Vec3 Neg(Vec3 self) { Vec3 result; Native.fxm_vec3_neg(&result, &self); return result; }
    public readonly Vec3 Neg() => Neg(this);
    public static Vec3 MulAdd(Vec3 a, Vec3 b, float s) { Vec3 result; Native.fxm_vec3_mul_add(&result, &a, &b, s); return result; }
    public readonly Vec3 MulAdd(Vec3 b, float s) => MulAdd(this, b, s);
    public static float Dot(Vec3 a, Vec3 b) { return (float)Native.fxm_vec3_dot(&a, &b); }
    public readonly float Dot(Vec3 b) => Dot(this, b);
    public static Vec3 Cross(Vec3 a, Vec3 b) { Vec3 result; Native.fxm_vec3_cross(&result, &a, &b); return result; }
    public readonly Vec3 Cross(Vec3 b) => Cross(this, b);
    public static float LenSq(Vec3 self) { return (float)Native.fxm_vec3_len_sq(&self); }
    public readonly float LenSq() => LenSq(this);
    public static float Len(Vec3 self) { return (float)Native.fxm_vec3_len(&self); }
    public readonly float Len() => Len(this);
    public static float DistSq(Vec3 a, Vec3 b) { return (float)Native.fxm_vec3_dist_sq(&a, &b); }
    public readonly float DistSq(Vec3 b) => DistSq(this, b);
    public static float Dist(Vec3 a, Vec3 b) { return (float)Native.fxm_vec3_dist(&a, &b); }
    public readonly float Dist(Vec3 b) => Dist(this, b);
    public static Vec3 Norm(Vec3 self) { Vec3 result; Native.fxm_vec3_norm(&result, &self); return result; }
    public readonly Vec3 Norm() => Norm(this);
    public static Vec3? TryNorm(Vec3 self) { Vec3 result; if (Native.fxm_vec3_try_norm(&result, &self) == 0) return null; return result; }
    public readonly Vec3? TryNorm() => TryNorm(this);
    public static Vec3 ClampLen(Vec3 self, float max_len) { Vec3 result; Native.fxm_vec3_clamp_len(&result, &self, max_len); return result; }
    public readonly Vec3 ClampLen(float max_len) => ClampLen(this, max_len);
    public static Vec3 Min(Vec3 a, Vec3 b) { Vec3 result; Native.fxm_vec3_min(&result, &a, &b); return result; }
    public readonly Vec3 Min(Vec3 b) => Min(this, b);
    public static Vec3 Max(Vec3 a, Vec3 b) { Vec3 result; Native.fxm_vec3_max(&result, &a, &b); return result; }
    public readonly Vec3 Max(Vec3 b) => Max(this, b);
    public static Vec3 Clamp(Vec3 self, Vec3 low, Vec3 high) { Vec3 result; Native.fxm_vec3_clamp(&result, &self, &low, &high); return result; }
    public readonly Vec3 Clamp(Vec3 low, Vec3 high) => Clamp(this, low, high);
    public static Vec3 Abs(Vec3 self) { Vec3 result; Native.fxm_vec3_abs(&result, &self); return result; }
    public readonly Vec3 Abs() => Abs(this);
    public static Vec3 Floor(Vec3 self) { Vec3 result; Native.fxm_vec3_floor(&result, &self); return result; }
    public readonly Vec3 Floor() => Floor(this);
    public static Vec3 Ceil(Vec3 self) { Vec3 result; Native.fxm_vec3_ceil(&result, &self); return result; }
    public readonly Vec3 Ceil() => Ceil(this);
    public static Vec3 Round(Vec3 self) { Vec3 result; Native.fxm_vec3_round(&result, &self); return result; }
    public readonly Vec3 Round() => Round(this);
    public static float MaxComp(Vec3 self) { return (float)Native.fxm_vec3_max_comp(&self); }
    public readonly float MaxComp() => MaxComp(this);
    public static float MinComp(Vec3 self) { return (float)Native.fxm_vec3_min_comp(&self); }
    public readonly float MinComp() => MinComp(this);
    public static Vec3 Lerp(Vec3 a, Vec3 b, float t) { Vec3 result; Native.fxm_vec3_lerp(&result, &a, &b, t); return result; }
    public readonly Vec3 Lerp(Vec3 b, float t) => Lerp(this, b, t);
    public static Vec3 Reflect(Vec3 self, Vec3 normal) { Vec3 result; Native.fxm_vec3_reflect(&result, &self, &normal); return result; }
    public readonly Vec3 Reflect(Vec3 normal) => Reflect(this, normal);
    public static Vec3 Project(Vec3 self, Vec3 onto) { Vec3 result; Native.fxm_vec3_project(&result, &self, &onto); return result; }
    public readonly Vec3 Project(Vec3 onto) => Project(this, onto);
    public static Vec3 Reject(Vec3 self, Vec3 @from) { Vec3 result; Native.fxm_vec3_reject(&result, &self, &@from); return result; }
    public readonly Vec3 Reject(Vec3 @from) => Reject(this, @from);
    public static float AngleBetween(Vec3 self, Vec3 b) { return (float)Native.fxm_vec3_angle_between(&self, &b); }
    public readonly float AngleBetween(Vec3 b) => AngleBetween(this, b);
    public static Vec3 MoveTowards(Vec3 self, Vec3 target, float max_delta) { Vec3 result; Native.fxm_vec3_move_towards(&result, &self, &target, max_delta); return result; }
    public readonly Vec3 MoveTowards(Vec3 target, float max_delta) => MoveTowards(this, target, max_delta);
    public static Vec3 AnyPerp(Vec3 self) { Vec3 result; Native.fxm_vec3_any_perp(&result, &self); return result; }
    public readonly Vec3 AnyPerp() => AnyPerp(this);
    public static bool Eql(Vec3 a, Vec3 b) { return Native.fxm_vec3_eql(&a, &b) != 0; }
    public readonly bool Eql(Vec3 b) => Eql(this, b);
    public static bool ApproxEql(Vec3 a, Vec3 b) { return Native.fxm_vec3_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Vec3 b) => ApproxEql(this, b);
    public static bool IsFinite(Vec3 self) { return Native.fxm_vec3_is_finite(&self) != 0; }
    public readonly bool IsFinite() => IsFinite(this);
    public static Vec2 Xy(Vec3 self) { Vec2 result; Native.fxm_vec3_xy(&result, &self); return result; }
    public readonly Vec2 Xy() => Xy(this);
    public static Vec4 Vec4(Vec3 self, float w) { Vec4 result; Native.fxm_vec3_vec4(&result, &self, w); return result; }
    public readonly Vec4 Vec4(float w) => Vec4(this, w);
    public static Vec4 Point(Vec3 self) { Vec4 result; Native.fxm_vec3_point(&result, &self); return result; }
    public readonly Vec4 Point() => Point(this);
    public static Vec4 Direction(Vec3 self) { Vec4 result; Native.fxm_vec3_direction(&result, &self); return result; }
    public readonly Vec4 Direction() => Direction(this);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Vec4
{
    public float X;
    public float Y;
    public float Z;
    public float W;
    public Vec4(float x, float y, float z, float w) { X = x; Y = y; Z = z; W = w; }
    public static Vec4 Zero => default;
    public static Vec4 One => new(1, 1, 1, 1);
    public static Vec4 UnitX => new(1, 0, 0, 0);
    public static Vec4 UnitY => new(0, 1, 0, 0);
    public static Vec4 UnitZ => new(0, 0, 1, 0);
    public static Vec4 UnitW => new(0, 0, 0, 1);
    public static Vec4 Init(float x, float y, float z, float w) { Vec4 result; Native.fxm_vec4_init(&result, x, y, z, w); return result; }
    public static Vec4 Splat(float value) { Vec4 result; Native.fxm_vec4_splat(&result, value); return result; }
    public static float[] Array(Vec4 self) { Native.Float4 result; Native.fxm_vec4_array(&result, &self); var array = new float[4]; for (int i = 0; i < array.Length; i++) array[i] = result.Values[i]; return array; }
    public readonly float[] Array() => Array(this);
    public static Vec4 FromArray(ReadOnlySpan<float> a) { if (a.Length != 4) throw new ArgumentException("Expected 4 elements", nameof(a)); fixed (float* a_ptr = a) { Vec4 result; Native.fxm_vec4_from_array(&result, a_ptr); return result; } }
    public static Vec4 Add(Vec4 a, Vec4 b) { Vec4 result; Native.fxm_vec4_add(&result, &a, &b); return result; }
    public readonly Vec4 Add(Vec4 b) => Add(this, b);
    public static Vec4 Sub(Vec4 a, Vec4 b) { Vec4 result; Native.fxm_vec4_sub(&result, &a, &b); return result; }
    public readonly Vec4 Sub(Vec4 b) => Sub(this, b);
    public static Vec4 Mul(Vec4 a, Vec4 b) { Vec4 result; Native.fxm_vec4_mul(&result, &a, &b); return result; }
    public readonly Vec4 Mul(Vec4 b) => Mul(this, b);
    public static Vec4 Div(Vec4 a, Vec4 b) { Vec4 result; Native.fxm_vec4_div(&result, &a, &b); return result; }
    public readonly Vec4 Div(Vec4 b) => Div(this, b);
    public static Vec4 Scale(Vec4 self, float s) { Vec4 result; Native.fxm_vec4_scale(&result, &self, s); return result; }
    public readonly Vec4 Scale(float s) => Scale(this, s);
    public static Vec4 Neg(Vec4 self) { Vec4 result; Native.fxm_vec4_neg(&result, &self); return result; }
    public readonly Vec4 Neg() => Neg(this);
    public static Vec4 MulAdd(Vec4 a, Vec4 b, float s) { Vec4 result; Native.fxm_vec4_mul_add(&result, &a, &b, s); return result; }
    public readonly Vec4 MulAdd(Vec4 b, float s) => MulAdd(this, b, s);
    public static float Dot(Vec4 a, Vec4 b) { return (float)Native.fxm_vec4_dot(&a, &b); }
    public readonly float Dot(Vec4 b) => Dot(this, b);
    public static float LenSq(Vec4 self) { return (float)Native.fxm_vec4_len_sq(&self); }
    public readonly float LenSq() => LenSq(this);
    public static float Len(Vec4 self) { return (float)Native.fxm_vec4_len(&self); }
    public readonly float Len() => Len(this);
    public static float DistSq(Vec4 a, Vec4 b) { return (float)Native.fxm_vec4_dist_sq(&a, &b); }
    public readonly float DistSq(Vec4 b) => DistSq(this, b);
    public static float Dist(Vec4 a, Vec4 b) { return (float)Native.fxm_vec4_dist(&a, &b); }
    public readonly float Dist(Vec4 b) => Dist(this, b);
    public static Vec4 Norm(Vec4 self) { Vec4 result; Native.fxm_vec4_norm(&result, &self); return result; }
    public readonly Vec4 Norm() => Norm(this);
    public static Vec4? TryNorm(Vec4 self) { Vec4 result; if (Native.fxm_vec4_try_norm(&result, &self) == 0) return null; return result; }
    public readonly Vec4? TryNorm() => TryNorm(this);
    public static Vec4 Min(Vec4 a, Vec4 b) { Vec4 result; Native.fxm_vec4_min(&result, &a, &b); return result; }
    public readonly Vec4 Min(Vec4 b) => Min(this, b);
    public static Vec4 Max(Vec4 a, Vec4 b) { Vec4 result; Native.fxm_vec4_max(&result, &a, &b); return result; }
    public readonly Vec4 Max(Vec4 b) => Max(this, b);
    public static Vec4 Clamp(Vec4 self, Vec4 low, Vec4 high) { Vec4 result; Native.fxm_vec4_clamp(&result, &self, &low, &high); return result; }
    public readonly Vec4 Clamp(Vec4 low, Vec4 high) => Clamp(this, low, high);
    public static Vec4 Abs(Vec4 self) { Vec4 result; Native.fxm_vec4_abs(&result, &self); return result; }
    public readonly Vec4 Abs() => Abs(this);
    public static Vec4 Floor(Vec4 self) { Vec4 result; Native.fxm_vec4_floor(&result, &self); return result; }
    public readonly Vec4 Floor() => Floor(this);
    public static Vec4 Ceil(Vec4 self) { Vec4 result; Native.fxm_vec4_ceil(&result, &self); return result; }
    public readonly Vec4 Ceil() => Ceil(this);
    public static Vec4 Round(Vec4 self) { Vec4 result; Native.fxm_vec4_round(&result, &self); return result; }
    public readonly Vec4 Round() => Round(this);
    public static float MaxComp(Vec4 self) { return (float)Native.fxm_vec4_max_comp(&self); }
    public readonly float MaxComp() => MaxComp(this);
    public static float MinComp(Vec4 self) { return (float)Native.fxm_vec4_min_comp(&self); }
    public readonly float MinComp() => MinComp(this);
    public static Vec4 Lerp(Vec4 a, Vec4 b, float t) { Vec4 result; Native.fxm_vec4_lerp(&result, &a, &b, t); return result; }
    public readonly Vec4 Lerp(Vec4 b, float t) => Lerp(this, b, t);
    public static bool Eql(Vec4 a, Vec4 b) { return Native.fxm_vec4_eql(&a, &b) != 0; }
    public readonly bool Eql(Vec4 b) => Eql(this, b);
    public static bool ApproxEql(Vec4 a, Vec4 b) { return Native.fxm_vec4_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Vec4 b) => ApproxEql(this, b);
    public static bool IsFinite(Vec4 self) { return Native.fxm_vec4_is_finite(&self) != 0; }
    public readonly bool IsFinite() => IsFinite(this);
    public static Vec2 Xy(Vec4 self) { Vec2 result; Native.fxm_vec4_xy(&result, &self); return result; }
    public readonly Vec2 Xy() => Xy(this);
    public static Vec3 Xyz(Vec4 self) { Vec3 result; Native.fxm_vec4_xyz(&result, &self); return result; }
    public readonly Vec3 Xyz() => Xyz(this);
    public static Vec3? PerspectiveDivide(Vec4 self) { Vec3 result; if (Native.fxm_vec4_perspective_divide(&result, &self) == 0) return null; return result; }
    public readonly Vec3? PerspectiveDivide() => PerspectiveDivide(this);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Quat
{
    public float X;
    public float Y;
    public float Z;
    public float W;
    public Quat() { W = 1; }
    public Quat(float x, float y, float z, float w) { X = x; Y = y; Z = z; W = w; }
    public static Quat Identity => new();
    public static Quat Init(float x, float y, float z, float w) { Quat result; Native.fxm_quat_init(&result, x, y, z, w); return result; }
    public static Quat FromAxisAngle(Vec3 rotation_axis, float radians) { Quat result; Native.fxm_quat_from_axis_angle(&result, &rotation_axis, radians); return result; }
    public static Quat FromEuler(float pitch, float yaw, float roll) { Quat result; Native.fxm_quat_from_euler(&result, pitch, yaw, roll); return result; }
    public static Euler ToEuler(Quat self) { Euler result; Native.fxm_quat_to_euler(&result, &self); return result; }
    public readonly Euler ToEuler() => ToEuler(this);
    public static Quat FromTo(Vec3 @from, Vec3 to) { Quat result; Native.fxm_quat_from_to(&result, &@from, &to); return result; }
    public static Quat FromMat3(Mat3 m) { Quat result; Native.fxm_quat_from_mat3(&result, &m); return result; }
    public static Quat FromMat4(Mat4 m) { Quat result; Native.fxm_quat_from_mat4(&result, &m); return result; }
    public static Quat Mul(Quat a, Quat b) { Quat result; Native.fxm_quat_mul(&result, &a, &b); return result; }
    public readonly Quat Mul(Quat b) => Mul(this, b);
    public static Vec3 Rotate(Quat self, Vec3 v) { Vec3 result; Native.fxm_quat_rotate(&result, &self, &v); return result; }
    public readonly Vec3 Rotate(Vec3 v) => Rotate(this, v);
    public static Vec3 Unrotate(Quat self, Vec3 v) { Vec3 result; Native.fxm_quat_unrotate(&result, &self, &v); return result; }
    public readonly Vec3 Unrotate(Vec3 v) => Unrotate(this, v);
    public static Quat Conj(Quat self) { Quat result; Native.fxm_quat_conj(&result, &self); return result; }
    public readonly Quat Conj() => Conj(this);
    public static Quat Inverse(Quat self) { Quat result; Native.fxm_quat_inverse(&result, &self); return result; }
    public readonly Quat Inverse() => Inverse(this);
    public static Quat Delta(Quat @from, Quat to) { Quat result; Native.fxm_quat_delta(&result, &@from, &to); return result; }
    public readonly Quat Delta(Quat to) => Delta(this, to);
    public static float Dot(Quat a, Quat b) { return (float)Native.fxm_quat_dot(&a, &b); }
    public readonly float Dot(Quat b) => Dot(this, b);
    public static float LenSq(Quat self) { return (float)Native.fxm_quat_len_sq(&self); }
    public readonly float LenSq() => LenSq(this);
    public static float Len(Quat self) { return (float)Native.fxm_quat_len(&self); }
    public readonly float Len() => Len(this);
    public static Quat Norm(Quat self) { Quat result; Native.fxm_quat_norm(&result, &self); return result; }
    public readonly Quat Norm() => Norm(this);
    public static Quat Scale(Quat self, float s) { Quat result; Native.fxm_quat_scale(&result, &self, s); return result; }
    public readonly Quat Scale(float s) => Scale(this, s);
    public static Quat Add(Quat a, Quat b) { Quat result; Native.fxm_quat_add(&result, &a, &b); return result; }
    public readonly Quat Add(Quat b) => Add(this, b);
    public static Quat Neg(Quat self) { Quat result; Native.fxm_quat_neg(&result, &self); return result; }
    public readonly Quat Neg() => Neg(this);
    public static Quat Slerp(Quat a, Quat b, float t) { Quat result; Native.fxm_quat_slerp(&result, &a, &b, t); return result; }
    public readonly Quat Slerp(Quat b, float t) => Slerp(this, b, t);
    public static Quat Nlerp(Quat a, Quat b, float t) { Quat result; Native.fxm_quat_nlerp(&result, &a, &b, t); return result; }
    public readonly Quat Nlerp(Quat b, float t) => Nlerp(this, b, t);
    public static float Angle(Quat self) { return (float)Native.fxm_quat_angle(&self); }
    public readonly float Angle() => Angle(this);
    public static Vec3 Axis(Quat self) { Vec3 result; Native.fxm_quat_axis(&result, &self); return result; }
    public readonly Vec3 Axis() => Axis(this);
    public static float AngleBetween(Quat a, Quat b) { return (float)Native.fxm_quat_angle_between(&a, &b); }
    public readonly float AngleBetween(Quat b) => AngleBetween(this, b);
    public static Mat3 ToMat3(Quat self) { Mat3 result; Native.fxm_quat_to_mat3(&result, &self); return result; }
    public readonly Mat3 ToMat3() => ToMat3(this);
    public static Mat4 ToMat4(Quat self) { Mat4 result; Native.fxm_quat_to_mat4(&result, &self); return result; }
    public readonly Mat4 ToMat4() => ToMat4(this);
    public static bool Eql(Quat a, Quat b) { return Native.fxm_quat_eql(&a, &b) != 0; }
    public readonly bool Eql(Quat b) => Eql(this, b);
    public static bool ApproxEql(Quat a, Quat b) { return Native.fxm_quat_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Quat b) => ApproxEql(this, b);
    public static bool SameRotation(Quat a, Quat b) { return Native.fxm_quat_same_rotation(&a, &b) != 0; }
    public readonly bool SameRotation(Quat b) => SameRotation(this, b);
    public static bool IsFinite(Quat self) { return Native.fxm_quat_is_finite(&self) != 0; }
    public readonly bool IsFinite() => IsFinite(this);
    public static Vec4 Vec4(Quat self) { Vec4 result; Native.fxm_quat_vec4(&result, &self); return result; }
    public readonly Vec4 Vec4() => Vec4(this);
    public static Quat FromVec4(Vec4 v) { Quat result; Native.fxm_quat_from_vec4(&result, &v); return result; }
    public static float[] Array(Quat self) { Native.Float4 result; Native.fxm_quat_array(&result, &self); var array = new float[4]; for (int i = 0; i < array.Length; i++) array[i] = result.Values[i]; return array; }
    public readonly float[] Array() => Array(this);
    public static Quat FromArray(ReadOnlySpan<float> a) { if (a.Length != 4) throw new ArgumentException("Expected 4 elements", nameof(a)); fixed (float* a_ptr = a) { Quat result; Native.fxm_quat_from_array(&result, a_ptr); return result; } }
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Mat2
{
    public Vec2Array2 Cols;
    public static Mat2 Zero => default;
    public static Mat2 Identity { get { var m = new Mat2(); m.Cols[0].X = 1; m.Cols[1].Y = 1; return m; } }
    public static Mat2 FromCols(Vec2 c0, Vec2 c1) { Mat2 result; Native.fxm_mat2_from_cols(&result, &c0, &c1); return result; }
    public static Mat2 FromRows(Vec2 r0, Vec2 r1) { Mat2 result; Native.fxm_mat2_from_rows(&result, &r0, &r1); return result; }
    public static float At(Mat2 self, nuint row_index, nuint col) { if (row_index >= 2 || col >= 2) throw new ArgumentOutOfRangeException(); return (float)Native.fxm_mat2_at(&self, row_index, col); }
    public readonly float At(nuint row_index, nuint col) => At(this, row_index, col);
    public static Vec2 Row(Mat2 self, nuint i) { if (i >= 2) throw new ArgumentOutOfRangeException(); Vec2 result; Native.fxm_mat2_row(&result, &self, i); return result; }
    public readonly Vec2 Row(nuint i) => Row(this, i);
    public static Mat2 FromAngle(float radians) { Mat2 result; Native.fxm_mat2_from_angle(&result, radians); return result; }
    public static Mat2 FromScale(Vec2 s) { Mat2 result; Native.fxm_mat2_from_scale(&result, &s); return result; }
    public static Mat2 Mul(Mat2 a, Mat2 b) { Mat2 result; Native.fxm_mat2_mul(&result, &a, &b); return result; }
    public readonly Mat2 Mul(Mat2 b) => Mul(this, b);
    public static Vec2 MulVec2(Mat2 self, Vec2 v) { Vec2 result; Native.fxm_mat2_mul_vec2(&result, &self, &v); return result; }
    public readonly Vec2 MulVec2(Vec2 v) => MulVec2(this, v);
    public static Mat2 Scale(Mat2 self, float s) { Mat2 result; Native.fxm_mat2_scale(&result, &self, s); return result; }
    public readonly Mat2 Scale(float s) => Scale(this, s);
    public static Mat2 Transpose(Mat2 self) { Mat2 result; Native.fxm_mat2_transpose(&result, &self); return result; }
    public readonly Mat2 Transpose() => Transpose(this);
    public static float Det(Mat2 self) { return (float)Native.fxm_mat2_det(&self); }
    public readonly float Det() => Det(this);
    public static Mat2? Inverse(Mat2 self) { Mat2 result; if (Native.fxm_mat2_inverse(&result, &self) == 0) return null; return result; }
    public readonly Mat2? Inverse() => Inverse(this);
    public static bool Eql(Mat2 a, Mat2 b) { return Native.fxm_mat2_eql(&a, &b) != 0; }
    public readonly bool Eql(Mat2 b) => Eql(this, b);
    public static bool ApproxEql(Mat2 a, Mat2 b) { return Native.fxm_mat2_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Mat2 b) => ApproxEql(this, b);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Mat3
{
    public Vec3Array3 Cols;
    public static Mat3 Zero => default;
    public static Mat3 Identity { get { var m = new Mat3(); m.Cols[0].X = 1; m.Cols[1].Y = 1; m.Cols[2].Z = 1; return m; } }
    public static Mat3 FromCols(Vec3 c0, Vec3 c1, Vec3 c2) { Mat3 result; Native.fxm_mat3_from_cols(&result, &c0, &c1, &c2); return result; }
    public static Mat3 FromRows(Vec3 r0, Vec3 r1, Vec3 r2) { Mat3 result; Native.fxm_mat3_from_rows(&result, &r0, &r1, &r2); return result; }
    public static float At(Mat3 self, nuint row_index, nuint col) { if (row_index >= 3 || col >= 3) throw new ArgumentOutOfRangeException(); return (float)Native.fxm_mat3_at(&self, row_index, col); }
    public readonly float At(nuint row_index, nuint col) => At(this, row_index, col);
    public static Vec3 Row(Mat3 self, nuint i) { if (i >= 3) throw new ArgumentOutOfRangeException(); Vec3 result; Native.fxm_mat3_row(&result, &self, i); return result; }
    public readonly Vec3 Row(nuint i) => Row(this, i);
    public static Mat3 FromScale(Vec3 s) { Mat3 result; Native.fxm_mat3_from_scale(&result, &s); return result; }
    public static Mat3 FromQuat(Quat q) { Mat3 result; Native.fxm_mat3_from_quat(&result, &q); return result; }
    public static Mat3 FromAxisAngle(Vec3 axis, float radians) { Mat3 result; Native.fxm_mat3_from_axis_angle(&result, &axis, radians); return result; }
    public static Mat3 Mul(Mat3 a, Mat3 b) { Mat3 result; Native.fxm_mat3_mul(&result, &a, &b); return result; }
    public readonly Mat3 Mul(Mat3 b) => Mul(this, b);
    public static Vec3 MulVec3(Mat3 self, Vec3 v) { Vec3 result; Native.fxm_mat3_mul_vec3(&result, &self, &v); return result; }
    public readonly Vec3 MulVec3(Vec3 v) => MulVec3(this, v);
    public static Mat3 Scale(Mat3 self, float s) { Mat3 result; Native.fxm_mat3_scale(&result, &self, s); return result; }
    public readonly Mat3 Scale(float s) => Scale(this, s);
    public static Mat3 Transpose(Mat3 self) { Mat3 result; Native.fxm_mat3_transpose(&result, &self); return result; }
    public readonly Mat3 Transpose() => Transpose(this);
    public static float Det(Mat3 self) { return (float)Native.fxm_mat3_det(&self); }
    public readonly float Det() => Det(this);
    public static Mat3? Inverse(Mat3 self) { Mat3 result; if (Native.fxm_mat3_inverse(&result, &self) == 0) return null; return result; }
    public readonly Mat3? Inverse() => Inverse(this);
    public static Mat3? NormalMatrix(Mat3 self) { Mat3 result; if (Native.fxm_mat3_normal_matrix(&result, &self) == 0) return null; return result; }
    public readonly Mat3? NormalMatrix() => NormalMatrix(this);
    public static Mat4 Mat4(Mat3 self) { Mat4 result; Native.fxm_mat3_mat4(&result, &self); return result; }
    public readonly Mat4 Mat4() => Mat4(this);
    public static bool Eql(Mat3 a, Mat3 b) { return Native.fxm_mat3_eql(&a, &b) != 0; }
    public readonly bool Eql(Mat3 b) => Eql(this, b);
    public static bool ApproxEql(Mat3 a, Mat3 b) { return Native.fxm_mat3_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Mat3 b) => ApproxEql(this, b);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Mat4
{
    public Vec4Array4 Cols;
    public static Mat4 Zero => default;
    public static Mat4 Identity { get { var m = new Mat4(); m.Cols[0].X = 1; m.Cols[1].Y = 1; m.Cols[2].Z = 1; m.Cols[3].W = 1; return m; } }
    public static Mat4 FromCols(Vec4 c0, Vec4 c1, Vec4 c2, Vec4 c3) { Mat4 result; Native.fxm_mat4_from_cols(&result, &c0, &c1, &c2, &c3); return result; }
    public static Mat4 FromRows(Vec4 r0, Vec4 r1, Vec4 r2, Vec4 r3) { Mat4 result; Native.fxm_mat4_from_rows(&result, &r0, &r1, &r2, &r3); return result; }
    public static float At(Mat4 self, nuint row_index, nuint col) { if (row_index >= 4 || col >= 4) throw new ArgumentOutOfRangeException(); return (float)Native.fxm_mat4_at(&self, row_index, col); }
    public readonly float At(nuint row_index, nuint col) => At(this, row_index, col);
    public static Vec4 Row(Mat4 self, nuint i) { if (i >= 4) throw new ArgumentOutOfRangeException(); Vec4 result; Native.fxm_mat4_row(&result, &self, i); return result; }
    public readonly Vec4 Row(nuint i) => Row(this, i);
    public static Mat4 FromTranslation(Vec3 t) { Mat4 result; Native.fxm_mat4_from_translation(&result, &t); return result; }
    public static Mat4 FromScale(Vec3 s) { Mat4 result; Native.fxm_mat4_from_scale(&result, &s); return result; }
    public static Mat4 FromQuat(Quat q) { Mat4 result; Native.fxm_mat4_from_quat(&result, &q); return result; }
    public static Mat4 FromAxisAngle(Vec3 axis, float radians) { Mat4 result; Native.fxm_mat4_from_axis_angle(&result, &axis, radians); return result; }
    public static Mat4 FromTrs(Vec3 position, Quat rotation, Vec3 s) { Mat4 result; Native.fxm_mat4_from_trs(&result, &position, &rotation, &s); return result; }
    public static Mat4 Mul(Mat4 a, Mat4 b) { Mat4 result; Native.fxm_mat4_mul(&result, &a, &b); return result; }
    public readonly Mat4 Mul(Mat4 b) => Mul(this, b);
    public static Vec4 MulVec4(Mat4 self, Vec4 v) { Vec4 result; Native.fxm_mat4_mul_vec4(&result, &self, &v); return result; }
    public readonly Vec4 MulVec4(Vec4 v) => MulVec4(this, v);
    public static Vec3 MulPoint(Mat4 self, Vec3 v) { Vec3 result; Native.fxm_mat4_mul_point(&result, &self, &v); return result; }
    public readonly Vec3 MulPoint(Vec3 v) => MulPoint(this, v);
    public static Vec3 MulDir(Mat4 self, Vec3 v) { Vec3 result; Native.fxm_mat4_mul_dir(&result, &self, &v); return result; }
    public readonly Vec3 MulDir(Vec3 v) => MulDir(this, v);
    public static Vec3? Project(Mat4 self, Vec3 v) { Vec3 result; if (Native.fxm_mat4_project(&result, &self, &v) == 0) return null; return result; }
    public readonly Vec3? Project(Vec3 v) => Project(this, v);
    public static Mat4 ScaleBy(Mat4 self, float s) { Mat4 result; Native.fxm_mat4_scale_by(&result, &self, s); return result; }
    public readonly Mat4 ScaleBy(float s) => ScaleBy(this, s);
    public static Mat4 Add(Mat4 a, Mat4 b) { Mat4 result; Native.fxm_mat4_add(&result, &a, &b); return result; }
    public readonly Mat4 Add(Mat4 b) => Add(this, b);
    public static Mat4 Transpose(Mat4 self) { Mat4 result; Native.fxm_mat4_transpose(&result, &self); return result; }
    public readonly Mat4 Transpose() => Transpose(this);
    public static Mat3 Mat3(Mat4 self) { Mat3 result; Native.fxm_mat4_mat3(&result, &self); return result; }
    public readonly Mat3 Mat3() => Mat3(this);
    public static Vec3 Translation(Mat4 self) { Vec3 result; Native.fxm_mat4_translation(&result, &self); return result; }
    public readonly Vec3 Translation() => Translation(this);
    public static Vec3 ScaleOf(Mat4 self) { Vec3 result; Native.fxm_mat4_scale_of(&result, &self); return result; }
    public readonly Vec3 ScaleOf() => ScaleOf(this);
    public static Mat3? NormalMatrix(Mat4 self) { Mat3 result; if (Native.fxm_mat4_normal_matrix(&result, &self) == 0) return null; return result; }
    public readonly Mat3? NormalMatrix() => NormalMatrix(this);
    public static float Det(Mat4 self) { return (float)Native.fxm_mat4_det(&self); }
    public readonly float Det() => Det(this);
    public static Mat4? Inverse(Mat4 self) { Mat4 result; if (Native.fxm_mat4_inverse(&result, &self) == 0) return null; return result; }
    public readonly Mat4? Inverse() => Inverse(this);
    public static Mat4? InverseAffine(Mat4 self) { Mat4 result; if (Native.fxm_mat4_inverse_affine(&result, &self) == 0) return null; return result; }
    public readonly Mat4? InverseAffine() => InverseAffine(this);
    public static Mat4 InverseRigid(Mat4 self) { Mat4 result; Native.fxm_mat4_inverse_rigid(&result, &self); return result; }
    public readonly Mat4 InverseRigid() => InverseRigid(this);
    public static float[] Array(Mat4 self) { Native.Float16 result; Native.fxm_mat4_array(&result, &self); var array = new float[16]; for (int i = 0; i < array.Length; i++) array[i] = result.Values[i]; return array; }
    public readonly float[] Array() => Array(this);
    public static Mat4 FromArray(ReadOnlySpan<float> a) { if (a.Length != 16) throw new ArgumentException("Expected 16 elements", nameof(a)); fixed (float* a_ptr = a) { Mat4 result; Native.fxm_mat4_from_array(&result, a_ptr); return result; } }
    public static bool Eql(Mat4 a, Mat4 b) { return Native.fxm_mat4_eql(&a, &b) != 0; }
    public readonly bool Eql(Mat4 b) => Eql(this, b);
    public static bool ApproxEql(Mat4 a, Mat4 b) { return Native.fxm_mat4_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Mat4 b) => ApproxEql(this, b);
    public static bool IsFinite(Mat4 self) { return Native.fxm_mat4_is_finite(&self) != 0; }
    public readonly bool IsFinite() => IsFinite(this);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Transform
{
    public Vec3 Translation;
    public Quat Rotation;
    public Vec3 Scale;
    public Transform() { Rotation = Quat.Identity; Scale = Vec3.One; }
    public static Transform Identity => new();
    public static Transform Init(Vec3 translation, Quat rotation, Vec3 s) { Transform result; Native.fxm_transform_init(&result, &translation, &rotation, &s); return result; }
    public static Transform FromTranslation(Vec3 t) { Transform result; Native.fxm_transform_from_translation(&result, &t); return result; }
    public static Transform FromRotation(Quat r) { Transform result; Native.fxm_transform_from_rotation(&result, &r); return result; }
    public static Transform FromScale(Vec3 s) { Transform result; Native.fxm_transform_from_scale(&result, &s); return result; }
    public static Transform FromUniformScale(float s) { Transform result; Native.fxm_transform_from_uniform_scale(&result, s); return result; }
    public static Transform FromMat4(Mat4 m) { Transform result; Native.fxm_transform_from_mat4(&result, &m); return result; }
    public static Mat4 ToMat4(Transform self) { Mat4 result; Native.fxm_transform_to_mat4(&result, &self); return result; }
    public readonly Mat4 ToMat4() => ToMat4(this);
    public static Mat3 ToMat3(Transform self) { Mat3 result; Native.fxm_transform_to_mat3(&result, &self); return result; }
    public readonly Mat3 ToMat3() => ToMat3(this);
    public static Vec3 Apply(Transform self, Vec3 p) { Vec3 result; Native.fxm_transform_apply(&result, &self, &p); return result; }
    public readonly Vec3 Apply(Vec3 p) => Apply(this, p);
    public static Vec3 ApplyDir(Transform self, Vec3 d) { Vec3 result; Native.fxm_transform_apply_dir(&result, &self, &d); return result; }
    public readonly Vec3 ApplyDir(Vec3 d) => ApplyDir(this, d);
    public static Vec3 ApplyInverse(Transform self, Vec3 p) { Vec3 result; Native.fxm_transform_apply_inverse(&result, &self, &p); return result; }
    public readonly Vec3 ApplyInverse(Vec3 p) => ApplyInverse(this, p);
    public static Transform Mul(Transform a, Transform b) { Transform result; Native.fxm_transform_mul(&result, &a, &b); return result; }
    public readonly Transform Mul(Transform b) => Mul(this, b);
    public static Transform Inverse(Transform self) { Transform result; Native.fxm_transform_inverse(&result, &self); return result; }
    public readonly Transform Inverse() => Inverse(this);
    public static Transform RelativeTo(Transform self, Transform parent) { Transform result; Native.fxm_transform_relative_to(&result, &self, &parent); return result; }
    public readonly Transform RelativeTo(Transform parent) => RelativeTo(this, parent);
    public static Transform Translated(Transform self, Vec3 delta) { Transform result; Native.fxm_transform_translated(&result, &self, &delta); return result; }
    public readonly Transform Translated(Vec3 delta) => Translated(this, delta);
    public static Transform MovedLocally(Transform self, Vec3 delta) { Transform result; Native.fxm_transform_moved_locally(&result, &self, &delta); return result; }
    public readonly Transform MovedLocally(Vec3 delta) => MovedLocally(this, delta);
    public static Transform Rotated(Transform self, Quat q) { Transform result; Native.fxm_transform_rotated(&result, &self, &q); return result; }
    public readonly Transform Rotated(Quat q) => Rotated(this, q);
    public static Transform ScaledBy(Transform self, Vec3 s) { Transform result; Native.fxm_transform_scaled_by(&result, &self, &s); return result; }
    public readonly Transform ScaledBy(Vec3 s) => ScaledBy(this, s);
    public static Vec3 Right(Transform self) { Vec3 result; Native.fxm_transform_right(&result, &self); return result; }
    public readonly Vec3 Right() => Right(this);
    public static Vec3 Up(Transform self) { Vec3 result; Native.fxm_transform_up(&result, &self); return result; }
    public readonly Vec3 Up() => Up(this);
    public static Vec3 Forward(Transform self) { Vec3 result; Native.fxm_transform_forward(&result, &self); return result; }
    public readonly Vec3 Forward() => Forward(this);
    public static Vec3 Back(Transform self) { Vec3 result; Native.fxm_transform_back(&result, &self); return result; }
    public readonly Vec3 Back() => Back(this);
    public static Transform Facing(Transform self, Vec3 target, Vec3 up_hint) { Transform result; Native.fxm_transform_facing(&result, &self, &target, &up_hint); return result; }
    public readonly Transform Facing(Vec3 target, Vec3 up_hint) => Facing(this, target, up_hint);
    public static Transform Lerp(Transform a, Transform b, float t) { Transform result; Native.fxm_transform_lerp(&result, &a, &b, t); return result; }
    public readonly Transform Lerp(Transform b, float t) => Lerp(this, b, t);
    public static Transform LerpFast(Transform a, Transform b, float t) { Transform result; Native.fxm_transform_lerp_fast(&result, &a, &b, t); return result; }
    public readonly Transform LerpFast(Transform b, float t) => LerpFast(this, b, t);
    public static bool Eql(Transform a, Transform b) { return Native.fxm_transform_eql(&a, &b) != 0; }
    public readonly bool Eql(Transform b) => Eql(this, b);
    public static bool ApproxEql(Transform a, Transform b) { return Native.fxm_transform_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Transform b) => ApproxEql(this, b);
    public static bool IsFinite(Transform self) { return Native.fxm_transform_is_finite(&self) != 0; }
    public readonly bool IsFinite() => IsFinite(this);
    public static bool HasUniformScale(Transform self) { return Native.fxm_transform_has_uniform_scale(&self) != 0; }
    public readonly bool HasUniformScale() => HasUniformScale(this);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Aabb
{
    public Vec3 Min;
    public Vec3 Max;
    public static Aabb Empty => new() { Min = Vec3.Splat(float.PositiveInfinity), Max = Vec3.Splat(float.NegativeInfinity) };
    public static Aabb Infinite => new() { Min = Vec3.Splat(float.NegativeInfinity), Max = Vec3.Splat(float.PositiveInfinity) };
    public static Aabb Init(Vec3 min_corner, Vec3 max_corner) { Aabb result; Native.fxm_aabb_init(&result, &min_corner, &max_corner); return result; }
    public static Aabb FromCenterExtents(Vec3 centre, Vec3 half_size) { Aabb result; Native.fxm_aabb_from_center_extents(&result, &centre, &half_size); return result; }
    public static Aabb FromPoints(ReadOnlySpan<Vec3> points) { fixed (Vec3* points_ptr = points) { Aabb result; Native.fxm_aabb_from_points(&result, points_ptr, (nuint)points.Length); return result; } }
    public static Vec3 Center(Aabb self) { Vec3 result; Native.fxm_aabb_center(&result, &self); return result; }
    public readonly Vec3 Center() => Center(this);
    public static Vec3 Extents(Aabb self) { Vec3 result; Native.fxm_aabb_extents(&result, &self); return result; }
    public readonly Vec3 Extents() => Extents(this);
    public static Vec3 Size(Aabb self) { Vec3 result; Native.fxm_aabb_size(&result, &self); return result; }
    public readonly Vec3 Size() => Size(this);
    public static bool IsEmpty(Aabb self) { return Native.fxm_aabb_is_empty(&self) != 0; }
    public readonly bool IsEmpty() => IsEmpty(this);
    public static float Volume(Aabb self) { return (float)Native.fxm_aabb_volume(&self); }
    public readonly float Volume() => Volume(this);
    public static float SurfaceArea(Aabb self) { return (float)Native.fxm_aabb_surface_area(&self); }
    public readonly float SurfaceArea() => SurfaceArea(this);
    public static Vec3[] Corners(Aabb self) { Native.Corners result; Native.fxm_aabb_corners(&result, &self); var array = new Vec3[8]; for (int i = 0; i < array.Length; i++) array[i] = result.Values[i]; return array; }
    public readonly Vec3[] Corners() => Corners(this);
    public static bool Contains(Aabb self, Vec3 p) { return Native.fxm_aabb_contains(&self, &p) != 0; }
    public readonly bool Contains(Vec3 p) => Contains(this, p);
    public static bool ContainsAabb(Aabb self, Aabb other) { return Native.fxm_aabb_contains_aabb(&self, &other) != 0; }
    public readonly bool ContainsAabb(Aabb other) => ContainsAabb(this, other);
    public static bool Intersects(Aabb a, Aabb b) { return Native.fxm_aabb_intersects(&a, &b) != 0; }
    public readonly bool Intersects(Aabb b) => Intersects(this, b);
    public static Aabb Expand(Aabb self, Vec3 p) { Aabb result; Native.fxm_aabb_expand(&result, &self, &p); return result; }
    public readonly Aabb Expand(Vec3 p) => Expand(this, p);
    public static Aabb Grow(Aabb self, float amount) { Aabb result; Native.fxm_aabb_grow(&result, &self, amount); return result; }
    public readonly Aabb Grow(float amount) => Grow(this, amount);
    public static Aabb UnionWith(Aabb a, Aabb b) { Aabb result; Native.fxm_aabb_union_with(&result, &a, &b); return result; }
    public readonly Aabb UnionWith(Aabb b) => UnionWith(this, b);
    public static Aabb Intersection(Aabb a, Aabb b) { Aabb result; Native.fxm_aabb_intersection(&result, &a, &b); return result; }
    public readonly Aabb Intersection(Aabb b) => Intersection(this, b);
    public static Vec3 ClosestPoint(Aabb self, Vec3 p) { Vec3 result; Native.fxm_aabb_closest_point(&result, &self, &p); return result; }
    public readonly Vec3 ClosestPoint(Vec3 p) => ClosestPoint(this, p);
    public static float Distance(Aabb self, Vec3 p) { return (float)Native.fxm_aabb_distance(&self, &p); }
    public readonly float Distance(Vec3 p) => Distance(this, p);
    public static float DistanceSq(Aabb self, Vec3 p) { return (float)Native.fxm_aabb_distance_sq(&self, &p); }
    public readonly float DistanceSq(Vec3 p) => DistanceSq(this, p);
    public static Aabb Transformed(Aabb self, Mat4 m) { Aabb result; Native.fxm_aabb_transformed(&result, &self, &m); return result; }
    public readonly Aabb Transformed(Mat4 m) => Transformed(this, m);
    public static bool Eql(Aabb a, Aabb b) { return Native.fxm_aabb_eql(&a, &b) != 0; }
    public readonly bool Eql(Aabb b) => Eql(this, b);
    public static bool ApproxEql(Aabb a, Aabb b) { return Native.fxm_aabb_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Aabb b) => ApproxEql(this, b);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Sphere
{
    public Vec3 Center;
    public float Radius;
    public static Sphere Empty => new() { Radius = -1 };
    public static Sphere Init(Vec3 centre, float r) { Sphere result; Native.fxm_sphere_init(&result, &centre, r); return result; }
    public static Sphere FromPoints(ReadOnlySpan<Vec3> points) { fixed (Vec3* points_ptr = points) { Sphere result; Native.fxm_sphere_from_points(&result, points_ptr, (nuint)points.Length); return result; } }
    public static Sphere FromAabb(Aabb box) { Sphere result; Native.fxm_sphere_from_aabb(&result, &box); return result; }
    public static Aabb Aabb(Sphere self) { Aabb result; Native.fxm_sphere_aabb(&result, &self); return result; }
    public readonly Aabb Aabb() => Aabb(this);
    public static bool IsEmpty(Sphere self) { return Native.fxm_sphere_is_empty(&self) != 0; }
    public readonly bool IsEmpty() => IsEmpty(this);
    public static bool Contains(Sphere self, Vec3 p) { return Native.fxm_sphere_contains(&self, &p) != 0; }
    public readonly bool Contains(Vec3 p) => Contains(this, p);
    public static bool ContainsSphere(Sphere self, Sphere other) { return Native.fxm_sphere_contains_sphere(&self, &other) != 0; }
    public readonly bool ContainsSphere(Sphere other) => ContainsSphere(this, other);
    public static bool Intersects(Sphere a, Sphere b) { return Native.fxm_sphere_intersects(&a, &b) != 0; }
    public readonly bool Intersects(Sphere b) => Intersects(this, b);
    public static bool IntersectsAabb(Sphere self, Aabb box) { return Native.fxm_sphere_intersects_aabb(&self, &box) != 0; }
    public readonly bool IntersectsAabb(Aabb box) => IntersectsAabb(this, box);
    public static Vec3 ClosestPoint(Sphere self, Vec3 p) { Vec3 result; Native.fxm_sphere_closest_point(&result, &self, &p); return result; }
    public readonly Vec3 ClosestPoint(Vec3 p) => ClosestPoint(this, p);
    public static float Distance(Sphere self, Vec3 p) { return (float)Native.fxm_sphere_distance(&self, &p); }
    public readonly float Distance(Vec3 p) => Distance(this, p);
    public static Sphere Transformed(Sphere self, Mat4 m) { Sphere result; Native.fxm_sphere_transformed(&result, &self, &m); return result; }
    public readonly Sphere Transformed(Mat4 m) => Transformed(this, m);
    public static bool Eql(Sphere a, Sphere b) { return Native.fxm_sphere_eql(&a, &b) != 0; }
    public readonly bool Eql(Sphere b) => Eql(this, b);
    public static bool ApproxEql(Sphere a, Sphere b) { return Native.fxm_sphere_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Sphere b) => ApproxEql(this, b);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Plane
{
    public Vec3 Normal;
    public float D;
    public static Plane Init(Vec3 unit_normal, float distance_from_origin) { Plane result; Native.fxm_plane_init(&result, &unit_normal, distance_from_origin); return result; }
    public static Plane FromPointNormal(Vec3 point, Vec3 normal) { Plane result; Native.fxm_plane_from_point_normal(&result, &point, &normal); return result; }
    public static Plane FromPoints(Vec3 a, Vec3 b, Vec3 c) { Plane result; Native.fxm_plane_from_points(&result, &a, &b, &c); return result; }
    public static Plane Normalized(Plane self) { Plane result; Native.fxm_plane_normalized(&result, &self); return result; }
    public readonly Plane Normalized() => Normalized(this);
    public static float Distance(Plane self, Vec3 p) { return (float)Native.fxm_plane_distance(&self, &p); }
    public readonly float Distance(Vec3 p) => Distance(this, p);
    public static PlaneClass Classify(Plane self, Vec3 p, float tolerance) { return (PlaneClass)Native.fxm_plane_classify(&self, &p, tolerance); }
    public readonly PlaneClass Classify(Vec3 p, float tolerance) => Classify(this, p, tolerance);
    public static Vec3 Project(Plane self, Vec3 p) { Vec3 result; Native.fxm_plane_project(&result, &self, &p); return result; }
    public readonly Vec3 Project(Vec3 p) => Project(this, p);
    public static Vec3 ReflectPoint(Plane self, Vec3 p) { Vec3 result; Native.fxm_plane_reflect_point(&result, &self, &p); return result; }
    public readonly Vec3 ReflectPoint(Vec3 p) => ReflectPoint(this, p);
    public static Plane Flipped(Plane self) { Plane result; Native.fxm_plane_flipped(&result, &self); return result; }
    public readonly Plane Flipped() => Flipped(this);
    public static bool ApproxEql(Plane a, Plane b) { return Native.fxm_plane_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Plane b) => ApproxEql(this, b);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Ray
{
    public Vec3 Origin;
    public Vec3 Direction;
    public static Ray Init(Vec3 origin, Vec3 direction) { Ray result; Native.fxm_ray_init(&result, &origin, &direction); return result; }
    public static Ray Between(Vec3 @from, Vec3 to) { Ray result; Native.fxm_ray_between(&result, &@from, &to); return result; }
    public static Vec3 At(Ray self, float t) { Vec3 result; Native.fxm_ray_at(&result, &self, t); return result; }
    public readonly Vec3 At(float t) => At(this, t);
    public static Vec3 ClosestPoint(Ray self, Vec3 p) { Vec3 result; Native.fxm_ray_closest_point(&result, &self, &p); return result; }
    public readonly Vec3 ClosestPoint(Vec3 p) => ClosestPoint(this, p);
    public static float Distance(Ray self, Vec3 p) { return (float)Native.fxm_ray_distance(&self, &p); }
    public readonly float Distance(Vec3 p) => Distance(this, p);
    public static float? IntersectPlane(Ray self, Plane plane) { float result; if (Native.fxm_ray_intersect_plane(&result, &self, &plane) == 0) return null; return result; }
    public readonly float? IntersectPlane(Plane plane) => IntersectPlane(this, plane);
    public static float? IntersectSphere(Ray self, Sphere sphere) { float result; if (Native.fxm_ray_intersect_sphere(&result, &self, &sphere) == 0) return null; return result; }
    public readonly float? IntersectSphere(Sphere sphere) => IntersectSphere(this, sphere);
    public static float? IntersectAabb(Ray self, Aabb box) { float result; if (Native.fxm_ray_intersect_aabb(&result, &self, &box) == 0) return null; return result; }
    public readonly float? IntersectAabb(Aabb box) => IntersectAabb(this, box);
    public static TriangleHit? IntersectTriangle(Ray self, Vec3 a, Vec3 b, Vec3 c) { TriangleHit result; if (Native.fxm_ray_intersect_triangle(&result, &self, &a, &b, &c) == 0) return null; return result; }
    public readonly TriangleHit? IntersectTriangle(Vec3 a, Vec3 b, Vec3 c) => IntersectTriangle(this, a, b, c);
    public static Ray? ThroughPixel(Mat4 inverse_view_proj, Vec2 pixel, float width, float height, Clip clip) { Ray result; if (Native.fxm_ray_through_pixel(&result, &inverse_view_proj, &pixel, width, height, &clip) == 0) return null; return result; }
    public static bool ApproxEql(Ray a, Ray b) { return Native.fxm_ray_approx_eql(&a, &b) != 0; }
    public readonly bool ApproxEql(Ray b) => ApproxEql(this, b);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Frustum
{
    public PlaneArray6 Planes;
    public static Frustum FromViewProjection(Mat4 m, Clip clip) { Frustum result; Native.fxm_frustum_from_view_projection(&result, &m, &clip); return result; }
    public static Plane Plane(Frustum self, Side side) { if ((uint)side >= 6) throw new ArgumentOutOfRangeException(nameof(side)); Plane result; Native.fxm_frustum_plane(&result, &self, (uint)side); return result; }
    public readonly Plane Plane(Side side) => Plane(this, side);
    public static bool ContainsPoint(Frustum self, Vec3 p) { return Native.fxm_frustum_contains_point(&self, &p) != 0; }
    public readonly bool ContainsPoint(Vec3 p) => ContainsPoint(this, p);
    public static Containment TestSphere(Frustum self, Sphere sphere) { return (Containment)Native.fxm_frustum_test_sphere(&self, &sphere); }
    public readonly Containment TestSphere(Sphere sphere) => TestSphere(this, sphere);
    public static Containment TestAabb(Frustum self, Aabb box) { return (Containment)Native.fxm_frustum_test_aabb(&self, &box); }
    public readonly Containment TestAabb(Aabb box) => TestAabb(this, box);
    public static bool IntersectsAabb(Frustum self, Aabb box) { return Native.fxm_frustum_intersects_aabb(&self, &box) != 0; }
    public readonly bool IntersectsAabb(Aabb box) => IntersectsAabb(this, box);
    public static bool IntersectsSphere(Frustum self, Sphere sphere) { return Native.fxm_frustum_intersects_sphere(&self, &sphere) != 0; }
    public readonly bool IntersectsSphere(Sphere sphere) => IntersectsSphere(this, sphere);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Clip
{
    public Depth Depth;
    private uint flip_y; public bool FlipY { readonly get => flip_y != 0; set => flip_y = value ? 1u : 0u; }
    private uint reverse_z; public bool ReverseZ { readonly get => reverse_z != 0; set => reverse_z = value ? 1u : 0u; }
    public static Clip Gl => new() { Depth = Depth.NegOneToOne, FlipY = false };
    public static Clip D3d => new() { Depth = Depth.ZeroToOne, FlipY = false };
    public static Clip Metal => new() { Depth = Depth.ZeroToOne, FlipY = false };
    public static Clip Webgpu => new() { Depth = Depth.ZeroToOne, FlipY = false };
    public static Clip Vulkan => new() { Depth = Depth.ZeroToOne, FlipY = true };
    public static Clip Reversed(Clip self) { Clip result; Native.fxm_clip_reversed(&result, &self); return result; }
    public readonly Clip Reversed() => Reversed(this);
    public static DepthRange DepthRange(Clip self) { DepthRange result; Native.fxm_clip_depth_range(&result, &self); return result; }
    public readonly DepthRange DepthRange() => DepthRange(this);
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Perspective
{
    public float FovY;
    public float Aspect;
    public float Near;
    public float Far;
    public Clip Clip;
    public Handedness Handedness;
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct InfinitePerspective
{
    public float FovY;
    public float Aspect;
    public float Near;
    public Clip Clip;
    public Handedness Handedness;
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct FrustumOptions
{
    public float Left;
    public float Right;
    public float Bottom;
    public float Top;
    public float Near;
    public float Far;
    public Clip Clip;
    public Handedness Handedness;
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Orthographic
{
    public float Left;
    public float Right;
    public float Bottom;
    public float Top;
    public float Near;
    public float Far;
    public Clip Clip;
    public Handedness Handedness;
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct TriangleHit
{
    public float T;
    public float U;
    public float V;
    private uint front_facing; public bool FrontFacing { readonly get => front_facing != 0; set => front_facing = value ? 1u : 0u; }
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct Euler
{
    public float Pitch;
    public float Yaw;
    public float Roll;
}
[StructLayout(LayoutKind.Sequential)]
public unsafe partial struct DepthRange
{
    public float Near;
    public float Far;
}
public static unsafe class Scalar
{
    public const float Pi = 3.1415927410125732421875f, Tau = 6.283185482025146484375f, Epsilon = 1.1920928955078125e-7f;
    public static float Radians(float degrees_value) { return (float)Native.fxm_scalar_radians(degrees_value); }
    public static float Degrees(float radians_value) { return (float)Native.fxm_scalar_degrees(radians_value); }
    public static float Turns(float turns_value) { return (float)Native.fxm_scalar_turns(turns_value); }
    public static float WrapAngle(float value) { return (float)Native.fxm_scalar_wrap_angle(value); }
    public static float AngleDelta(float @from, float to) { return (float)Native.fxm_scalar_angle_delta(@from, to); }
    public static float LerpAngle(float @from, float to, float t) { return (float)Native.fxm_scalar_lerp_angle(@from, to, t); }
    public static float Clamp(float value, float low, float high) { return (float)Native.fxm_scalar_clamp(value, low, high); }
    public static float Saturate(float value) { return (float)Native.fxm_scalar_saturate(value); }
    public static float Lerp(float a, float b, float t) { return (float)Native.fxm_scalar_lerp(a, b, t); }
    public static float Unlerp(float a, float b, float value) { return (float)Native.fxm_scalar_unlerp(a, b, value); }
    public static float Remap(float value, float in_low, float in_high, float out_low, float out_high) { return (float)Native.fxm_scalar_remap(value, in_low, in_high, out_low, out_high); }
    public static float Step(float edge, float value) { return (float)Native.fxm_scalar_step(edge, value); }
    public static float Smoothstep(float low, float high, float value) { return (float)Native.fxm_scalar_smoothstep(low, high, value); }
    public static float Smootherstep(float low, float high, float value) { return (float)Native.fxm_scalar_smootherstep(low, high, value); }
    public static float MoveTowards(float value, float target, float max_delta) { return (float)Native.fxm_scalar_move_towards(value, target, max_delta); }
    public static float Damp(float current, float target, float half_life, float dt) { return (float)Native.fxm_scalar_damp(current, target, half_life, dt); }
    public static bool ApproxEql(float a, float b, float tolerance) { return Native.fxm_scalar_approx_eql(a, b, tolerance) != 0; }
    public static bool Approx(float a, float b) { return Native.fxm_scalar_approx(a, b) != 0; }
    public static float Sign(float value) { return (float)Native.fxm_scalar_sign(value); }
}
public static unsafe class Ease
{
    public static float Linear(float t) { return (float)Native.fxm_ease_linear(t); }
    public static float QuadIn(float t) { return (float)Native.fxm_ease_quad_in(t); }
    public static float QuadOut(float t) { return (float)Native.fxm_ease_quad_out(t); }
    public static float QuadInOut(float t) { return (float)Native.fxm_ease_quad_in_out(t); }
    public static float CubicIn(float t) { return (float)Native.fxm_ease_cubic_in(t); }
    public static float CubicOut(float t) { return (float)Native.fxm_ease_cubic_out(t); }
    public static float CubicInOut(float t) { return (float)Native.fxm_ease_cubic_in_out(t); }
    public static float QuartIn(float t) { return (float)Native.fxm_ease_quart_in(t); }
    public static float QuartOut(float t) { return (float)Native.fxm_ease_quart_out(t); }
    public static float QuartInOut(float t) { return (float)Native.fxm_ease_quart_in_out(t); }
    public static float QuintIn(float t) { return (float)Native.fxm_ease_quint_in(t); }
    public static float QuintOut(float t) { return (float)Native.fxm_ease_quint_out(t); }
    public static float QuintInOut(float t) { return (float)Native.fxm_ease_quint_in_out(t); }
    public static float SineIn(float t) { return (float)Native.fxm_ease_sine_in(t); }
    public static float SineOut(float t) { return (float)Native.fxm_ease_sine_out(t); }
    public static float SineInOut(float t) { return (float)Native.fxm_ease_sine_in_out(t); }
    public static float ExpoIn(float t) { return (float)Native.fxm_ease_expo_in(t); }
    public static float ExpoOut(float t) { return (float)Native.fxm_ease_expo_out(t); }
    public static float ExpoInOut(float t) { return (float)Native.fxm_ease_expo_in_out(t); }
    public static float CircIn(float t) { return (float)Native.fxm_ease_circ_in(t); }
    public static float CircOut(float t) { return (float)Native.fxm_ease_circ_out(t); }
    public static float CircInOut(float t) { return (float)Native.fxm_ease_circ_in_out(t); }
    public static float BackIn(float t) { return (float)Native.fxm_ease_back_in(t); }
    public static float BackOut(float t) { return (float)Native.fxm_ease_back_out(t); }
    public static float BackInOut(float t) { return (float)Native.fxm_ease_back_in_out(t); }
    public static float ElasticIn(float t) { return (float)Native.fxm_ease_elastic_in(t); }
    public static float ElasticOut(float t) { return (float)Native.fxm_ease_elastic_out(t); }
    public static float ElasticInOut(float t) { return (float)Native.fxm_ease_elastic_in_out(t); }
    public static float BounceOut(float t) { return (float)Native.fxm_ease_bounce_out(t); }
    public static float BounceIn(float t) { return (float)Native.fxm_ease_bounce_in(t); }
    public static float BounceInOut(float t) { return (float)Native.fxm_ease_bounce_in_out(t); }
    public static float Apply(EaseKind self, float t) { return (float)Native.fxm_ease_apply((uint)self, t); }
    public static bool Overshoots(EaseKind self) { return Native.fxm_ease_overshoots((uint)self) != 0; }
    public static bool IsMonotonic(EaseKind self) { return Native.fxm_ease_is_monotonic((uint)self) != 0; }
}
public static unsafe class Projection
{
    public static Mat4 Perspective(Perspective opts) { Mat4 result; Native.fxm_projection_perspective(&result, &opts); return result; }
    public static Mat4 InfinitePerspective(InfinitePerspective opts) { Mat4 result; Native.fxm_projection_infinite_perspective(&result, &opts); return result; }
    public static Mat4 Frustum(FrustumOptions opts) { Mat4 result; Native.fxm_projection_frustum(&result, &opts); return result; }
    public static Mat4 Orthographic(Orthographic opts) { Mat4 result; Native.fxm_projection_orthographic(&result, &opts); return result; }
    public static Mat4 Screen(float width, float height, Clip clip) { Mat4 result; Native.fxm_projection_screen(&result, width, height, &clip); return result; }
    public static Mat4 LookAt(Vec3 eye, Vec3 target, Vec3 up, Handedness handedness) { Mat4 result; Native.fxm_projection_look_at(&result, &eye, &target, &up, (uint)handedness); return result; }
    public static Mat4 LookTowards(Vec3 eye, Vec3 direction, Vec3 up, Handedness handedness) { Mat4 result; Native.fxm_projection_look_towards(&result, &eye, &direction, &up, (uint)handedness); return result; }
    public static Vec3? Unproject(Mat4 inverse_view_proj, Vec3 ndc) { Vec3 result; if (Native.fxm_projection_unproject(&result, &inverse_view_proj, &ndc) == 0) return null; return result; }
    public static Vec2 PixelToNdc(Vec2 pixel, float width, float height, Clip clip) { Vec2 result; Native.fxm_projection_pixel_to_ndc(&result, &pixel, width, height, &clip); return result; }
}
public static unsafe class Vectors
{
    public static Vec2 Vec2(float x, float y) { Vec2 result; Native.fxm_vec_vec2(&result, x, y); return result; }
    public static Vec3 Vec3(float x, float y, float z) { Vec3 result; Native.fxm_vec_vec3(&result, x, y, z); return result; }
    public static Vec4 Vec4(float x, float y, float z, float w) { Vec4 result; Native.fxm_vec_vec4(&result, x, y, z, w); return result; }
}
