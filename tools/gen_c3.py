# Writes the function part of Code/Foundation/Math/C3/fluxion_math.c3 from the C header: python tools/gen_c3.py Code/Foundation/Math/fluxion_math.h
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
TYPES = {"vec2": "Vec2", "vec3": "Vec3", "vec4": "Vec4", "mat2": "Mat2", "mat3": "Mat3", "mat4": "Mat4",
         "quat": "Quat", "transform": "Transform", "aabb": "Aabb", "sphere": "Sphere", "plane": "Plane",
         "ray": "Ray", "frustum": "Frustum", "clip": "Clip", "ease": "Ease"}
CT = {"float": "float", "bool": "bool", "uint32_t": "uint", "size_t": "usz", "void": "void",
      "fx_math_euler": "Euler", "fx_math_triangle_hit": "TriangleHit", "fx_math_containment": "Containment",
      "fx_math_plane_side": "PlaneSide", "fx_math_handedness": "Handedness", "fx_math_perspective_desc": "PerspectiveDesc",
      "fx_math_infinite_perspective_desc": "InfinitePerspectiveDesc", "fx_math_box_projection": "BoxProjection"}
for k, v in TYPES.items(): CT["fx_math_" + k] = v
OPS = {("Vec2", "add"): "+", ("Vec2", "sub"): "-", ("Vec2", "neg"): "-", ("Vec2", "mul"): "*", ("Vec2", "scale"): "*", ("Vec2", "div"): "/",
       ("Vec3", "add"): "+", ("Vec3", "sub"): "-", ("Vec3", "neg"): "-", ("Vec3", "mul"): "*", ("Vec3", "scale"): "*", ("Vec3", "div"): "/",
       ("Vec4", "add"): "+", ("Vec4", "sub"): "-", ("Vec4", "neg"): "-", ("Vec4", "mul"): "*", ("Vec4", "scale"): "*",
       ("Mat2", "mul"): "*", ("Mat2", "mul_vec2"): "*", ("Mat3", "mul"): "*", ("Mat3", "mul_vec3"): "*",
       ("Mat4", "mul"): "*", ("Mat4", "mul_vec4"): "*", ("Quat", "mul"): "*", ("Quat", "rotate"): "*",
       ("Transform", "mul"): "*"}
RENAME = {"union": "union_with"}
SPECIAL = {
    "fx_math_clip_depth_range": "fn float[2] Clip.depth_range(self) { float[2] r; fx_math_clip_depth_range(self, &r[0], &r[1]); return r; }",
    "fx_math_aabb_from_points": "fn Aabb aabb_from_points(Vec3[] points) => fx_math_aabb_from_points(points.ptr, points.len);",
    "fx_math_sphere_from_points": "fn Sphere sphere_from_points(Vec3[] points) => fx_math_sphere_from_points(points.ptr, points.len);",
    "fx_math_aabb_corners": "fn Vec3[8] Aabb.corners(self) { Vec3[8] r; fx_math_aabb_corners(self, &r); return r; }",
}


def param(p):
    p = p.strip()
    m = re.match(r"(const\s+)?(\w+)\s*(\*?)\s*(\w+)(\[\d+\])?$", p)
    const, t, ptr, name, arr = m.groups()
    if name == "out": name = "output"
    return CT[t], bool(ptr or arr), name


def sig(pp):
    return ", ".join(f"{t}{'*' if p else ''} {n}" for t, p, n in pp)


banners = [(b.start(), b.group(1).strip()) for b in re.finditer(r"/\* -{20,}\n \* (.+?)\n", src)]
out = []
for m in re.finditer(r"^FX_MATH_API (\w+) (fx_\w+)\((.*?)\) \{", src, re.M):
    while banners and banners[0][0] < m.start():
        title = banners.pop(0)[1].lower()
        out += ["", "// " + "-" * (73 - len(title)) + " " + title, ""]
    ret, cname, params = CT[m.group(1)], m.group(2), m.group(3)
    ps = [] if params.strip() == "void" else [param(p) for p in params.split(",")]
    body = cname[len("fx_math_"):]
    owner = None
    for k, v in TYPES.items():
        if body.startswith(k + "_") and ps and ps[0][0] == v:
            owner, name = v, body[len(k) + 1:]
    outp = ret == "bool" and ps and ps[-1][1] and ps[-1][2] in ("output", "t_out")
    if cname == "fx_math_abi_version":
        out.append(f'extern fn uint abi_version() @cname("{cname}");')
        continue
    if outp or cname in SPECIAL:
        out.append(f"extern fn {ret} {cname}({sig(ps)});")
        if cname in SPECIAL:
            out.append(SPECIAL[cname])
            continue
        t = ps[-1][0]
        fault = "MISS" if "intersect" in cname else "DEGENERATE"
        args = ps[:-1]
        call = ", ".join(("self" if (owner and i == 0) else n) for i, (_, _, n) in enumerate(args))
        if owner:
            rest = sig(args[1:])
            head = f"{owner}.{RENAME.get(name, name)}(self{', ' if rest else ''}{rest})"
        else:
            head = f"{body}({sig(args)})"
        out.append(f"fn {t}? {head} {{ {t} r; return {cname}({call}, &r) ? r : {fault}~; }}")
        continue
    if owner:
        first = "&self" if ps[0][1] else "self"
        rest = sig(ps[1:])
        op = OPS.get((owner, name))
        attr = f" @operator({op})" if op else ""
        out.append(f'extern fn {ret} {owner}.{RENAME.get(name, name)}({first}{", " if rest else ""}{rest}) @cname("{cname}"){attr};')
    else:
        out.append(f'extern fn {ret} {body}({sig(ps)}) @cname("{cname}");')
print("\n".join(out))
