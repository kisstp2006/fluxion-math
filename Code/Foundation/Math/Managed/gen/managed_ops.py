"""The functions of fluxion_math.h the C# binding does in C# instead of
calling into the library: the small ones, where the call would cost ten
times the work. A Mat4 times a Mat4 is not here: measured, the library's is
faster than the best C# for it, the matrices crossing by value. Each body is the C one, operation for operation in the same
order, so it gives the same bits; Fluxion.Math.Tests holds every one of them
to the library's result.

A body is C# written with the C function's parameter names. For a method on
a type, the first parameter is `this`, and is bound to its name first."""

FIELDS = {"Vec2": ["X", "Y"], "Vec3": ["X", "Y", "Z"], "Vec4": ["X", "Y", "Z", "W"]}

OPS = {}


def new(t, parts):
    return f"return new {t}({', '.join(parts)});"


for t, fs in FIELDS.items():
    p = "fx_math_" + t.lower() + "_"
    OPS[p + "make"] = new(t, [f.lower() for f in fs])
    OPS[p + "splat"] = new(t, ["v"] * len(fs))
    for name, op in (("add", "+"), ("sub", "-"), ("mul", "*"), ("div", "/")):
        OPS[p + name] = new(t, [f"a.{f} {op} b.{f}" for f in fs])
    OPS[p + "scale"] = new(t, [f"v.{f} * s" for f in fs])
    OPS[p + "neg"] = new(t, [f"-v.{f}" for f in fs])
    OPS[p + "mul_add"] = new(t, [f"b.{f} * s + a.{f}" for f in fs])
    OPS[p + "dot"] = "return " + " + ".join(f"a.{f} * b.{f}" for f in fs) + ";"
    OPS[p + "len_sq"] = "return v.Dot(v);"
    OPS[p + "len"] = "return MathF.Sqrt(v.LenSq());"
    OPS[p + "dist_sq"] = "return a.Sub(b).LenSq();"
    OPS[p + "dist"] = "return a.Sub(b).Len();"
    OPS[p + "try_norm"] = ("var l = v.Len();\nif (l == 0) { @out = default; return false; }\n"
                           "@out = v.Scale(1.0f / l);\nreturn true;")
    OPS[p + "norm"] = f"return v.TryNorm(out var r) ? r : default;"
    OPS[p + "min"] = new(t, [f"FxMath.Minf(a.{f}, b.{f})" for f in fs])
    OPS[p + "max"] = new(t, [f"FxMath.Maxf(a.{f}, b.{f})" for f in fs])
    OPS[p + "clamp"] = "return v.Max(low).Min(high);"
    OPS[p + "abs"] = new(t, [f"MathF.Abs(v.{f})" for f in fs])
    OPS[p + "lerp"] = "var inv = 1.0f - t;\n" + new(t, [f"a.{f} * inv + b.{f} * t" for f in fs])
    OPS[p + "eql"] = "return " + " && ".join(f"a.{f} == b.{f}" for f in fs) + ";"

OPS.update({
    "fx_math_minf": "return (a < b || float.IsNaN(b)) ? a : b;",
    "fx_math_maxf": "return (a > b || float.IsNaN(b)) ? a : b;",
    "fx_math_absf": "return MathF.Abs(a);",
    "fx_math_sqrtf": "return MathF.Sqrt(a);",
    "fx_math_clampf": "return Minf(Maxf(value, low), high);",
    "fx_math_saturate": "return Clampf(value, 0.0f, 1.0f);",
    "fx_math_lerpf": "return a * (1.0f - t) + b * t;",
    "fx_math_vec3_cross": "return new Vec3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X);",
    "fx_math_vec2_cross_z": "return a.X * b.Y - a.Y * b.X;",
    "fx_math_vec2_perp": "return new Vec2(-v.Y, v.X);",
    "fx_math_vec4_from_vec3": "return new Vec4(v.X, v.Y, v.Z, w);",
    "fx_math_vec4_xyz": "return new Vec3(v.X, v.Y, v.Z);",
    "fx_math_quat_make": "return new Quat(x, y, z, w);",
    "fx_math_quat_identity": "return new Quat(0, 0, 0, 1);",
    "fx_math_quat_dot": "return a.X * b.X + a.Y * b.Y + a.Z * b.Z + a.W * b.W;",
    "fx_math_quat_conj": "return new Quat(-q.X, -q.Y, -q.Z, q.W);",
    "fx_math_quat_mul": ("return new Quat(\n"
                    "    a.W * b.X + a.X * b.W + a.Y * b.Z - a.Z * b.Y,\n"
                    "    a.W * b.Y - a.X * b.Z + a.Y * b.W + a.Z * b.X,\n"
                    "    a.W * b.Z + a.X * b.Y - a.Y * b.X + a.Z * b.W,\n"
                    "    a.W * b.W - a.X * b.X - a.Y * b.Y - a.Z * b.Z);"),
    "fx_math_quat_rotate": ("var u = new Vec3(q.X, q.Y, q.Z);\nvar t = u.Cross(v).Scale(2.0f);\n"
                       "return v.Add(t.Scale(q.W)).Add(u.Cross(t));"),
    "fx_math_quat_unrotate": "return q.Conj().Rotate(v);",
    "fx_math_mat3_mul_vec3": ("Vec3 c0 = m.Cols[0], c1 = m.Cols[1], c2 = m.Cols[2];\n"
                         "return new Vec3(c0.X * v.X + c1.X * v.Y + c2.X * v.Z, c0.Y * v.X + c1.Y * v.Y + c2.Y * v.Z,\n"
                         "    c0.Z * v.X + c1.Z * v.Y + c2.Z * v.Z);"),
    "fx_math_mat4_identity": ("var m = default(Mat4);\nm.Cols[0] = new Vec4(1, 0, 0, 0);\nm.Cols[1] = new Vec4(0, 1, 0, 0);\n"
                         "m.Cols[2] = new Vec4(0, 0, 1, 0);\nm.Cols[3] = new Vec4(0, 0, 0, 1);\nreturn m;"),
    # Four lanes at once, multiplied then added in the C's order (the JIT
    # does not fuse a multiply into an add, so the bits are the C's), on
    # `this` where it is rather than a copy of its sixty-four bytes.
    "fx_math_mat4_mul_vec4": ("@this\n"
        "ref var c = ref Unsafe.As<Cols4, Vector128<float>>(ref Unsafe.AsRef(in Cols));\n"
        "var x = Unsafe.As<Vec4, Vector128<float>>(ref v);\n"
        "var r = c * Vector128.Shuffle(x, Vector128.Create(0)) + Unsafe.Add(ref c, 1) * Vector128.Shuffle(x, Vector128.Create(1)) + Unsafe.Add(ref c, 2) * Vector128.Shuffle(x, Vector128.Create(2)) + Unsafe.Add(ref c, 3) * Vector128.Shuffle(x, Vector128.Create(3));\n"
        "return Unsafe.As<Vector128<float>, Vec4>(ref r);"),
    "fx_math_mat4_mul_point": ("@this\n"
        "ref var c = ref Unsafe.As<Cols4, Vector128<float>>(ref Unsafe.AsRef(in Cols));\n"
        "var x = Vector128.Create(v.X, v.Y, v.Z, 1.0f);\n"
        "var r = c * Vector128.Shuffle(x, Vector128.Create(0)) + Unsafe.Add(ref c, 1) * Vector128.Shuffle(x, Vector128.Create(1)) + Unsafe.Add(ref c, 2) * Vector128.Shuffle(x, Vector128.Create(2)) + Unsafe.Add(ref c, 3) * Vector128.Shuffle(x, Vector128.Create(3));\n"
        "return new Vec3(r.GetElement(0), r.GetElement(1), r.GetElement(2));"),
    "fx_math_mat4_mul_dir": ("@this\n"
        "ref var c = ref Unsafe.As<Cols4, Vector128<float>>(ref Unsafe.AsRef(in Cols));\n"
        "var x = Vector128.Create(v.X, v.Y, v.Z, 0.0f);\n"
        "var r = c * Vector128.Shuffle(x, Vector128.Create(0)) + Unsafe.Add(ref c, 1) * Vector128.Shuffle(x, Vector128.Create(1)) + Unsafe.Add(ref c, 2) * Vector128.Shuffle(x, Vector128.Create(2)) + Unsafe.Add(ref c, 3) * Vector128.Shuffle(x, Vector128.Create(3));\n"
        "return new Vec3(r.GetElement(0), r.GetElement(1), r.GetElement(2));"),
    "fx_math_mat4_translation": "return m.Cols[3].Xyz();",
    "fx_math_transform_apply": "return t.Rotation.Rotate(p.Mul(t.Scale)).Add(t.Translation);",
    "fx_math_transform_apply_dir": "return t.Rotation.Rotate(d.Mul(t.Scale));",
    "fx_math_aabb_expand": "return new Aabb(b.Min.Min(p), b.Max.Max(p));",
    "fx_math_aabb_center": "return b.Min.Add(b.Max).Scale(0.5f);",
    "fx_math_aabb_extents": "return b.Max.Sub(b.Min).Scale(0.5f);",
})
