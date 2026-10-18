// SPDX-License-Identifier: BSL-1.0
namespace Fluxion.Math;

// .NET value equality treats NaNs as equal, so collection keys remain reflexive.
// Eql and the arithmetic comparison operators retain the C API's IEEE equality.

public partial struct Vec2 : IEquatable<Vec2>
{
    public readonly bool Equals(Vec2 other) => X.Equals(other.X) && Y.Equals(other.Y);
    public override readonly bool Equals(object? other) => other is Vec2 value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(X, Y);
    public static bool operator ==(Vec2 a, Vec2 b) => Eql(a, b);
    public static bool operator !=(Vec2 a, Vec2 b) => !Eql(a, b);
    public static Vec2 operator +(Vec2 a, Vec2 b) => Add(a, b);
    public static Vec2 operator -(Vec2 a) => Neg(a);
    public static Vec2 operator *(Vec2 a, float s) => Scale(a, s);
    public static Vec2 operator *(float s, Vec2 a) => Scale(a, s);
    public static Vec2 operator -(Vec2 a, Vec2 b) => Sub(a, b);
    public static Vec2 operator *(Vec2 a, Vec2 b) => Mul(a, b);
    public static Vec2 operator /(Vec2 a, Vec2 b) => Div(a, b);
    public static Vec2 operator /(Vec2 a, float s) => Div(a, Splat(s));
    public override readonly string ToString() => FormattableString.Invariant($"({X:F3}, {Y:F3})");
}
public partial struct Vec3 : IEquatable<Vec3>
{
    public readonly bool Equals(Vec3 other) => X.Equals(other.X) && Y.Equals(other.Y) && Z.Equals(other.Z);
    public override readonly bool Equals(object? other) => other is Vec3 value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(X, Y, Z);
    public static bool operator ==(Vec3 a, Vec3 b) => Eql(a, b);
    public static bool operator !=(Vec3 a, Vec3 b) => !Eql(a, b);
    public static Vec3 operator +(Vec3 a, Vec3 b) => Add(a, b);
    public static Vec3 operator -(Vec3 a) => Neg(a);
    public static Vec3 operator *(Vec3 a, float s) => Scale(a, s);
    public static Vec3 operator *(float s, Vec3 a) => Scale(a, s);
    public static Vec3 operator -(Vec3 a, Vec3 b) => Sub(a, b);
    public static Vec3 operator *(Vec3 a, Vec3 b) => Mul(a, b);
    public static Vec3 operator /(Vec3 a, Vec3 b) => Div(a, b);
    public static Vec3 operator /(Vec3 a, float s) => Div(a, Splat(s));
    public override readonly string ToString() => FormattableString.Invariant($"({X:F3}, {Y:F3}, {Z:F3})");
}
public partial struct Vec4 : IEquatable<Vec4>
{
    public readonly bool Equals(Vec4 other) => X.Equals(other.X) && Y.Equals(other.Y) && Z.Equals(other.Z) && W.Equals(other.W);
    public override readonly bool Equals(object? other) => other is Vec4 value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(X, Y, Z, W);
    public static bool operator ==(Vec4 a, Vec4 b) => Eql(a, b);
    public static bool operator !=(Vec4 a, Vec4 b) => !Eql(a, b);
    public static Vec4 operator +(Vec4 a, Vec4 b) => Add(a, b);
    public static Vec4 operator -(Vec4 a) => Neg(a);
    public static Vec4 operator *(Vec4 a, float s) => Scale(a, s);
    public static Vec4 operator *(float s, Vec4 a) => Scale(a, s);
    public static Vec4 operator -(Vec4 a, Vec4 b) => Sub(a, b);
    public static Vec4 operator *(Vec4 a, Vec4 b) => Mul(a, b);
    public static Vec4 operator /(Vec4 a, Vec4 b) => Div(a, b);
    public static Vec4 operator /(Vec4 a, float s) => Div(a, Splat(s));
    public override readonly string ToString() => FormattableString.Invariant($"({X:F3}, {Y:F3}, {Z:F3}, {W:F3})");
}
public partial struct Quat : IEquatable<Quat>
{
    public readonly bool Equals(Quat other) => X.Equals(other.X) && Y.Equals(other.Y) && Z.Equals(other.Z) && W.Equals(other.W);
    public override readonly bool Equals(object? other) => other is Quat value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(X, Y, Z, W);
    public static bool operator ==(Quat a, Quat b) => Eql(a, b);
    public static bool operator !=(Quat a, Quat b) => !Eql(a, b);
    public static Quat operator +(Quat a, Quat b) => Add(a, b);
    public static Quat operator -(Quat a) => Neg(a);
    public static Quat operator *(Quat a, float s) => Scale(a, s);
    public static Quat operator *(float s, Quat a) => Scale(a, s);
    public static Quat operator *(Quat a, Quat b) => Mul(a, b);
    public override readonly string ToString() => FormattableString.Invariant($"({X:F3}, {Y:F3}, {Z:F3}, {W:F3})");
}
public partial struct Mat2 : IEquatable<Mat2>
{
    public readonly bool Equals(Mat2 other) => Cols[0].Equals(other.Cols[0]) && Cols[1].Equals(other.Cols[1]);
    public override readonly bool Equals(object? other) => other is Mat2 value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(Cols[0], Cols[1]);
    public static bool operator ==(Mat2 a, Mat2 b) => Eql(a, b);
    public static bool operator !=(Mat2 a, Mat2 b) => !Eql(a, b);
    public static Mat2 operator *(Mat2 a, Mat2 b) => Mul(a, b);
    public static Vec2 operator *(Mat2 a, Vec2 v) => MulVec2(a, v);
}
public partial struct Mat3 : IEquatable<Mat3>
{
    public readonly bool Equals(Mat3 other) => Cols[0].Equals(other.Cols[0]) && Cols[1].Equals(other.Cols[1]) && Cols[2].Equals(other.Cols[2]);
    public override readonly bool Equals(object? other) => other is Mat3 value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(Cols[0], Cols[1], Cols[2]);
    public static bool operator ==(Mat3 a, Mat3 b) => Eql(a, b);
    public static bool operator !=(Mat3 a, Mat3 b) => !Eql(a, b);
    public static Mat3 operator *(Mat3 a, Mat3 b) => Mul(a, b);
    public static Vec3 operator *(Mat3 a, Vec3 v) => MulVec3(a, v);
}
public partial struct Mat4 : IEquatable<Mat4>
{
    public readonly bool Equals(Mat4 other) => Cols[0].Equals(other.Cols[0]) && Cols[1].Equals(other.Cols[1]) && Cols[2].Equals(other.Cols[2]) && Cols[3].Equals(other.Cols[3]);
    public override readonly bool Equals(object? other) => other is Mat4 value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(Cols[0], Cols[1], Cols[2], Cols[3]);
    public static bool operator ==(Mat4 a, Mat4 b) => Eql(a, b);
    public static bool operator !=(Mat4 a, Mat4 b) => !Eql(a, b);
    public static Mat4 operator *(Mat4 a, Mat4 b) => Mul(a, b);
    public static Vec4 operator *(Mat4 a, Vec4 v) => MulVec4(a, v);
}
public partial struct Transform : IEquatable<Transform>
{
    public readonly bool Equals(Transform other) => Translation.Equals(other.Translation) && Rotation.Equals(other.Rotation) && Scale.Equals(other.Scale);
    public override readonly bool Equals(object? other) => other is Transform value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(Translation, Rotation, Scale);
    public static bool operator ==(Transform a, Transform b) => Eql(a, b);
    public static bool operator !=(Transform a, Transform b) => !Eql(a, b);
}
public partial struct Aabb : IEquatable<Aabb>
{
    public readonly bool Equals(Aabb other) => Min.Equals(other.Min) && Max.Equals(other.Max);
    public override readonly bool Equals(object? other) => other is Aabb value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(Min, Max);
    public static bool operator ==(Aabb a, Aabb b) => Eql(a, b);
    public static bool operator !=(Aabb a, Aabb b) => !Eql(a, b);
}
public partial struct Sphere : IEquatable<Sphere>
{
    public readonly bool Equals(Sphere other) => Center.Equals(other.Center) && Radius.Equals(other.Radius);
    public override readonly bool Equals(object? other) => other is Sphere value && Equals(value);
    public override readonly int GetHashCode() => HashCode.Combine(Center, Radius);
    public static bool operator ==(Sphere a, Sphere b) => Eql(a, b);
    public static bool operator !=(Sphere a, Sphere b) => !Eql(a, b);
}
