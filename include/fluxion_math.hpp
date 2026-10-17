// SPDX-License-Identifier: BSL-1.0
#ifndef FLUXION_MATH_HPP
#define FLUXION_MATH_HPP
#include "fluxion_math.h"
#include <array>
#include <bit>
#include <cstdint>
#include <limits>
#include <optional>
#include <ostream>
#include <span>
#include <stdexcept>
#include <type_traits>
namespace fluxion::math {
enum class Handedness : uint32_t { right = 0, left = 1 };
enum class Depth : uint32_t { neg_one_to_one = 0, zero_to_one = 1 };
enum class Containment : uint32_t { outside = 0, intersecting = 1, inside = 2 };
enum class PlaneClass : uint32_t { front = 0, back = 1, on = 2 };
enum class Side : uint32_t { left = 0, right = 1, bottom = 2, top = 3, near = 4, far = 5 };
enum class EaseKind : uint32_t {
    linear = 0,
    quad_in = 1,
    quad_out = 2,
    quad_in_out = 3,
    cubic_in = 4,
    cubic_out = 5,
    cubic_in_out = 6,
    quart_in = 7,
    quart_out = 8,
    quart_in_out = 9,
    quint_in = 10,
    quint_out = 11,
    quint_in_out = 12,
    sine_in = 13,
    sine_out = 14,
    sine_in_out = 15,
    expo_in = 16,
    expo_out = 17,
    expo_in_out = 18,
    circ_in = 19,
    circ_out = 20,
    circ_in_out = 21,
    back_in = 22,
    back_out = 23,
    back_in_out = 24,
    elastic_in = 25,
    elastic_out = 26,
    elastic_in_out = 27,
    bounce_in = 28,
    bounce_out = 29,
    bounce_in_out = 30
};
struct Vec2;
struct Vec3;
struct Vec4;
struct Quat;
struct Mat2;
struct Mat3;
struct Mat4;
struct Transform;
struct Aabb;
struct Sphere;
struct Plane;
struct Ray;
struct Frustum;
struct Clip;
struct Perspective;
struct InfinitePerspective;
struct FrustumOptions;
struct Orthographic;
struct TriangleHit;
struct Euler;
struct DepthRange;
struct Vec2 {
    float x{};
    float y{};
    static constexpr Vec2 zero() { return {}; }
    static constexpr Vec2 one() { return {1, 1}; }
    static constexpr Vec2 unit_x() { return {1, 0}; }
    static constexpr Vec2 unit_y() { return {0, 1}; }
    static Vec2 init(float x, float y);
    static Vec2 splat(float value);
    static std::array<float, 2> array(Vec2 self);
    std::array<float, 2> array() const;
    static Vec2 fromArray(std::span<const float, 2> a);
    static Vec2 add(Vec2 a, Vec2 b);
    Vec2 add(Vec2 b) const;
    static Vec2 sub(Vec2 a, Vec2 b);
    Vec2 sub(Vec2 b) const;
    static Vec2 mul(Vec2 a, Vec2 b);
    Vec2 mul(Vec2 b) const;
    static Vec2 div(Vec2 a, Vec2 b);
    Vec2 div(Vec2 b) const;
    static Vec2 scale(Vec2 self, float s);
    Vec2 scale(float s) const;
    static Vec2 neg(Vec2 self);
    Vec2 neg() const;
    static Vec2 mulAdd(Vec2 a, Vec2 b, float s);
    Vec2 mulAdd(Vec2 b, float s) const;
    static float dot(Vec2 a, Vec2 b);
    float dot(Vec2 b) const;
    static float crossZ(Vec2 a, Vec2 b);
    float crossZ(Vec2 b) const;
    static Vec2 perp(Vec2 self);
    Vec2 perp() const;
    static float lenSq(Vec2 self);
    float lenSq() const;
    static float len(Vec2 self);
    float len() const;
    static float distSq(Vec2 a, Vec2 b);
    float distSq(Vec2 b) const;
    static float dist(Vec2 a, Vec2 b);
    float dist(Vec2 b) const;
    static Vec2 norm(Vec2 self);
    Vec2 norm() const;
    static std::optional<Vec2> tryNorm(Vec2 self);
    std::optional<Vec2> tryNorm() const;
    static Vec2 clampLen(Vec2 self, float max_len);
    Vec2 clampLen(float max_len) const;
    static Vec2 min(Vec2 a, Vec2 b);
    Vec2 min(Vec2 b) const;
    static Vec2 max(Vec2 a, Vec2 b);
    Vec2 max(Vec2 b) const;
    static Vec2 clamp(Vec2 self, Vec2 low, Vec2 high);
    Vec2 clamp(Vec2 low, Vec2 high) const;
    static Vec2 abs(Vec2 self);
    Vec2 abs() const;
    static Vec2 floor(Vec2 self);
    Vec2 floor() const;
    static Vec2 ceil(Vec2 self);
    Vec2 ceil() const;
    static Vec2 round(Vec2 self);
    Vec2 round() const;
    static float maxComp(Vec2 self);
    float maxComp() const;
    static float minComp(Vec2 self);
    float minComp() const;
    static Vec2 lerp(Vec2 a, Vec2 b, float t);
    Vec2 lerp(Vec2 b, float t) const;
    static Vec2 reflect(Vec2 self, Vec2 normal);
    Vec2 reflect(Vec2 normal) const;
    static Vec2 project(Vec2 self, Vec2 onto);
    Vec2 project(Vec2 onto) const;
    static Vec2 reject(Vec2 self, Vec2 from);
    Vec2 reject(Vec2 from) const;
    static float angleBetween(Vec2 self, Vec2 b);
    float angleBetween(Vec2 b) const;
    static float angle(Vec2 self);
    float angle() const;
    static Vec2 fromAngle(float radians);
    static Vec2 rotate(Vec2 self, float radians);
    Vec2 rotate(float radians) const;
    static Vec2 moveTowards(Vec2 self, Vec2 target, float max_delta);
    Vec2 moveTowards(Vec2 target, float max_delta) const;
    static bool eql(Vec2 a, Vec2 b);
    bool eql(Vec2 b) const;
    static bool approxEql(Vec2 a, Vec2 b);
    bool approxEql(Vec2 b) const;
    static bool isFinite(Vec2 self);
    bool isFinite() const;
    static Vec3 vec3(Vec2 self, float z);
    Vec3 vec3(float z) const;
    static Vec4 vec4(Vec2 self, float z, float w);
    Vec4 vec4(float z, float w) const;
};
struct Vec3 {
    float x{};
    float y{};
    float z{};
    static constexpr Vec3 zero() { return {}; }
    static constexpr Vec3 one() { return {1, 1, 1}; }
    static constexpr Vec3 unit_x() { return {1, 0, 0}; }
    static constexpr Vec3 unit_y() { return {0, 1, 0}; }
    static constexpr Vec3 unit_z() { return {0, 0, 1}; }
    static Vec3 init(float x, float y, float z);
    static Vec3 splat(float value);
    static std::array<float, 3> array(Vec3 self);
    std::array<float, 3> array() const;
    static Vec3 fromArray(std::span<const float, 3> a);
    static Vec3 add(Vec3 a, Vec3 b);
    Vec3 add(Vec3 b) const;
    static Vec3 sub(Vec3 a, Vec3 b);
    Vec3 sub(Vec3 b) const;
    static Vec3 mul(Vec3 a, Vec3 b);
    Vec3 mul(Vec3 b) const;
    static Vec3 div(Vec3 a, Vec3 b);
    Vec3 div(Vec3 b) const;
    static Vec3 scale(Vec3 self, float s);
    Vec3 scale(float s) const;
    static Vec3 neg(Vec3 self);
    Vec3 neg() const;
    static Vec3 mulAdd(Vec3 a, Vec3 b, float s);
    Vec3 mulAdd(Vec3 b, float s) const;
    static float dot(Vec3 a, Vec3 b);
    float dot(Vec3 b) const;
    static Vec3 cross(Vec3 a, Vec3 b);
    Vec3 cross(Vec3 b) const;
    static float lenSq(Vec3 self);
    float lenSq() const;
    static float len(Vec3 self);
    float len() const;
    static float distSq(Vec3 a, Vec3 b);
    float distSq(Vec3 b) const;
    static float dist(Vec3 a, Vec3 b);
    float dist(Vec3 b) const;
    static Vec3 norm(Vec3 self);
    Vec3 norm() const;
    static std::optional<Vec3> tryNorm(Vec3 self);
    std::optional<Vec3> tryNorm() const;
    static Vec3 clampLen(Vec3 self, float max_len);
    Vec3 clampLen(float max_len) const;
    static Vec3 min(Vec3 a, Vec3 b);
    Vec3 min(Vec3 b) const;
    static Vec3 max(Vec3 a, Vec3 b);
    Vec3 max(Vec3 b) const;
    static Vec3 clamp(Vec3 self, Vec3 low, Vec3 high);
    Vec3 clamp(Vec3 low, Vec3 high) const;
    static Vec3 abs(Vec3 self);
    Vec3 abs() const;
    static Vec3 floor(Vec3 self);
    Vec3 floor() const;
    static Vec3 ceil(Vec3 self);
    Vec3 ceil() const;
    static Vec3 round(Vec3 self);
    Vec3 round() const;
    static float maxComp(Vec3 self);
    float maxComp() const;
    static float minComp(Vec3 self);
    float minComp() const;
    static Vec3 lerp(Vec3 a, Vec3 b, float t);
    Vec3 lerp(Vec3 b, float t) const;
    static Vec3 reflect(Vec3 self, Vec3 normal);
    Vec3 reflect(Vec3 normal) const;
    static Vec3 project(Vec3 self, Vec3 onto);
    Vec3 project(Vec3 onto) const;
    static Vec3 reject(Vec3 self, Vec3 from);
    Vec3 reject(Vec3 from) const;
    static float angleBetween(Vec3 self, Vec3 b);
    float angleBetween(Vec3 b) const;
    static Vec3 moveTowards(Vec3 self, Vec3 target, float max_delta);
    Vec3 moveTowards(Vec3 target, float max_delta) const;
    static Vec3 anyPerp(Vec3 self);
    Vec3 anyPerp() const;
    static bool eql(Vec3 a, Vec3 b);
    bool eql(Vec3 b) const;
    static bool approxEql(Vec3 a, Vec3 b);
    bool approxEql(Vec3 b) const;
    static bool isFinite(Vec3 self);
    bool isFinite() const;
    static Vec2 xy(Vec3 self);
    Vec2 xy() const;
    static Vec4 vec4(Vec3 self, float w);
    Vec4 vec4(float w) const;
    static Vec4 point(Vec3 self);
    Vec4 point() const;
    static Vec4 direction(Vec3 self);
    Vec4 direction() const;
};
struct Vec4 {
    float x{};
    float y{};
    float z{};
    float w{};
    static constexpr Vec4 zero() { return {}; }
    static constexpr Vec4 one() { return {1, 1, 1, 1}; }
    static constexpr Vec4 unit_x() { return {1, 0, 0, 0}; }
    static constexpr Vec4 unit_y() { return {0, 1, 0, 0}; }
    static constexpr Vec4 unit_z() { return {0, 0, 1, 0}; }
    static constexpr Vec4 unit_w() { return {0, 0, 0, 1}; }
    static Vec4 init(float x, float y, float z, float w);
    static Vec4 splat(float value);
    static std::array<float, 4> array(Vec4 self);
    std::array<float, 4> array() const;
    static Vec4 fromArray(std::span<const float, 4> a);
    static Vec4 add(Vec4 a, Vec4 b);
    Vec4 add(Vec4 b) const;
    static Vec4 sub(Vec4 a, Vec4 b);
    Vec4 sub(Vec4 b) const;
    static Vec4 mul(Vec4 a, Vec4 b);
    Vec4 mul(Vec4 b) const;
    static Vec4 div(Vec4 a, Vec4 b);
    Vec4 div(Vec4 b) const;
    static Vec4 scale(Vec4 self, float s);
    Vec4 scale(float s) const;
    static Vec4 neg(Vec4 self);
    Vec4 neg() const;
    static Vec4 mulAdd(Vec4 a, Vec4 b, float s);
    Vec4 mulAdd(Vec4 b, float s) const;
    static float dot(Vec4 a, Vec4 b);
    float dot(Vec4 b) const;
    static float lenSq(Vec4 self);
    float lenSq() const;
    static float len(Vec4 self);
    float len() const;
    static float distSq(Vec4 a, Vec4 b);
    float distSq(Vec4 b) const;
    static float dist(Vec4 a, Vec4 b);
    float dist(Vec4 b) const;
    static Vec4 norm(Vec4 self);
    Vec4 norm() const;
    static std::optional<Vec4> tryNorm(Vec4 self);
    std::optional<Vec4> tryNorm() const;
    static Vec4 min(Vec4 a, Vec4 b);
    Vec4 min(Vec4 b) const;
    static Vec4 max(Vec4 a, Vec4 b);
    Vec4 max(Vec4 b) const;
    static Vec4 clamp(Vec4 self, Vec4 low, Vec4 high);
    Vec4 clamp(Vec4 low, Vec4 high) const;
    static Vec4 abs(Vec4 self);
    Vec4 abs() const;
    static Vec4 floor(Vec4 self);
    Vec4 floor() const;
    static Vec4 ceil(Vec4 self);
    Vec4 ceil() const;
    static Vec4 round(Vec4 self);
    Vec4 round() const;
    static float maxComp(Vec4 self);
    float maxComp() const;
    static float minComp(Vec4 self);
    float minComp() const;
    static Vec4 lerp(Vec4 a, Vec4 b, float t);
    Vec4 lerp(Vec4 b, float t) const;
    static bool eql(Vec4 a, Vec4 b);
    bool eql(Vec4 b) const;
    static bool approxEql(Vec4 a, Vec4 b);
    bool approxEql(Vec4 b) const;
    static bool isFinite(Vec4 self);
    bool isFinite() const;
    static Vec2 xy(Vec4 self);
    Vec2 xy() const;
    static Vec3 xyz(Vec4 self);
    Vec3 xyz() const;
    static std::optional<Vec3> perspectiveDivide(Vec4 self);
    std::optional<Vec3> perspectiveDivide() const;
};
struct Quat {
    float x{};
    float y{};
    float z{};
    float w = 1;
    static constexpr Quat identity() { return {}; }
    static Quat init(float x, float y, float z, float w);
    static Quat fromAxisAngle(Vec3 rotation_axis, float radians);
    static Quat fromEuler(float pitch, float yaw, float roll);
    static Euler toEuler(Quat self);
    Euler toEuler() const;
    static Quat fromTo(Vec3 from, Vec3 to);
    static Quat fromMat3(Mat3 m);
    static Quat fromMat4(Mat4 m);
    static Quat mul(Quat a, Quat b);
    Quat mul(Quat b) const;
    static Vec3 rotate(Quat self, Vec3 v);
    Vec3 rotate(Vec3 v) const;
    static Vec3 unrotate(Quat self, Vec3 v);
    Vec3 unrotate(Vec3 v) const;
    static Quat conj(Quat self);
    Quat conj() const;
    static Quat inverse(Quat self);
    Quat inverse() const;
    static Quat delta(Quat from, Quat to);
    Quat delta(Quat to) const;
    static float dot(Quat a, Quat b);
    float dot(Quat b) const;
    static float lenSq(Quat self);
    float lenSq() const;
    static float len(Quat self);
    float len() const;
    static Quat norm(Quat self);
    Quat norm() const;
    static Quat scale(Quat self, float s);
    Quat scale(float s) const;
    static Quat add(Quat a, Quat b);
    Quat add(Quat b) const;
    static Quat neg(Quat self);
    Quat neg() const;
    static Quat slerp(Quat a, Quat b, float t);
    Quat slerp(Quat b, float t) const;
    static Quat nlerp(Quat a, Quat b, float t);
    Quat nlerp(Quat b, float t) const;
    static float angle(Quat self);
    float angle() const;
    static Vec3 axis(Quat self);
    Vec3 axis() const;
    static float angleBetween(Quat a, Quat b);
    float angleBetween(Quat b) const;
    static Mat3 toMat3(Quat self);
    Mat3 toMat3() const;
    static Mat4 toMat4(Quat self);
    Mat4 toMat4() const;
    static bool eql(Quat a, Quat b);
    bool eql(Quat b) const;
    static bool approxEql(Quat a, Quat b);
    bool approxEql(Quat b) const;
    static bool sameRotation(Quat a, Quat b);
    bool sameRotation(Quat b) const;
    static bool isFinite(Quat self);
    bool isFinite() const;
    static Vec4 vec4(Quat self);
    Vec4 vec4() const;
    static Quat fromVec4(Vec4 v);
    static std::array<float, 4> array(Quat self);
    std::array<float, 4> array() const;
    static Quat fromArray(std::span<const float, 4> a);
};
struct Mat2 {
    std::array<Vec2, 2> cols{};
    static constexpr Mat2 zero() { return {}; }
    static constexpr Mat2 identity() { return {{Vec2{1, 0}, Vec2{0, 1}}}; }
    static Mat2 fromCols(Vec2 c0, Vec2 c1);
    static Mat2 fromRows(Vec2 r0, Vec2 r1);
    static float at(Mat2 self, size_t row_index, size_t col);
    float at(size_t row_index, size_t col) const;
    static Vec2 row(Mat2 self, size_t i);
    Vec2 row(size_t i) const;
    static Mat2 fromAngle(float radians);
    static Mat2 fromScale(Vec2 s);
    static Mat2 mul(Mat2 a, Mat2 b);
    Mat2 mul(Mat2 b) const;
    static Vec2 mulVec2(Mat2 self, Vec2 v);
    Vec2 mulVec2(Vec2 v) const;
    static Mat2 scale(Mat2 self, float s);
    Mat2 scale(float s) const;
    static Mat2 transpose(Mat2 self);
    Mat2 transpose() const;
    static float det(Mat2 self);
    float det() const;
    static std::optional<Mat2> inverse(Mat2 self);
    std::optional<Mat2> inverse() const;
    static bool eql(Mat2 a, Mat2 b);
    bool eql(Mat2 b) const;
    static bool approxEql(Mat2 a, Mat2 b);
    bool approxEql(Mat2 b) const;
};
struct Mat3 {
    std::array<Vec3, 3> cols{};
    static constexpr Mat3 zero() { return {}; }
    static constexpr Mat3 identity() { return {{Vec3{1, 0, 0}, Vec3{0, 1, 0}, Vec3{0, 0, 1}}}; }
    static Mat3 fromCols(Vec3 c0, Vec3 c1, Vec3 c2);
    static Mat3 fromRows(Vec3 r0, Vec3 r1, Vec3 r2);
    static float at(Mat3 self, size_t row_index, size_t col);
    float at(size_t row_index, size_t col) const;
    static Vec3 row(Mat3 self, size_t i);
    Vec3 row(size_t i) const;
    static Mat3 fromScale(Vec3 s);
    static Mat3 fromQuat(Quat q);
    static Mat3 fromAxisAngle(Vec3 axis, float radians);
    static Mat3 mul(Mat3 a, Mat3 b);
    Mat3 mul(Mat3 b) const;
    static Vec3 mulVec3(Mat3 self, Vec3 v);
    Vec3 mulVec3(Vec3 v) const;
    static Mat3 scale(Mat3 self, float s);
    Mat3 scale(float s) const;
    static Mat3 transpose(Mat3 self);
    Mat3 transpose() const;
    static float det(Mat3 self);
    float det() const;
    static std::optional<Mat3> inverse(Mat3 self);
    std::optional<Mat3> inverse() const;
    static std::optional<Mat3> normalMatrix(Mat3 self);
    std::optional<Mat3> normalMatrix() const;
    static Mat4 mat4(Mat3 self);
    Mat4 mat4() const;
    static bool eql(Mat3 a, Mat3 b);
    bool eql(Mat3 b) const;
    static bool approxEql(Mat3 a, Mat3 b);
    bool approxEql(Mat3 b) const;
};
struct Mat4 {
    std::array<Vec4, 4> cols{};
    static constexpr Mat4 zero() { return {}; }
    static constexpr Mat4 identity() {
        return {{Vec4{1, 0, 0, 0}, Vec4{0, 1, 0, 0}, Vec4{0, 0, 1, 0}, Vec4{0, 0, 0, 1}}};
    }
    static Mat4 fromCols(Vec4 c0, Vec4 c1, Vec4 c2, Vec4 c3);
    static Mat4 fromRows(Vec4 r0, Vec4 r1, Vec4 r2, Vec4 r3);
    static float at(Mat4 self, size_t row_index, size_t col);
    float at(size_t row_index, size_t col) const;
    static Vec4 row(Mat4 self, size_t i);
    Vec4 row(size_t i) const;
    static Mat4 fromTranslation(Vec3 t);
    static Mat4 fromScale(Vec3 s);
    static Mat4 fromQuat(Quat q);
    static Mat4 fromAxisAngle(Vec3 axis, float radians);
    static Mat4 fromTrs(Vec3 position, Quat rotation, Vec3 s);
    static Mat4 mul(Mat4 a, Mat4 b);
    Mat4 mul(Mat4 b) const;
    static Vec4 mulVec4(Mat4 self, Vec4 v);
    Vec4 mulVec4(Vec4 v) const;
    static Vec3 mulPoint(Mat4 self, Vec3 v);
    Vec3 mulPoint(Vec3 v) const;
    static Vec3 mulDir(Mat4 self, Vec3 v);
    Vec3 mulDir(Vec3 v) const;
    static std::optional<Vec3> project(Mat4 self, Vec3 v);
    std::optional<Vec3> project(Vec3 v) const;
    static Mat4 scaleBy(Mat4 self, float s);
    Mat4 scaleBy(float s) const;
    static Mat4 add(Mat4 a, Mat4 b);
    Mat4 add(Mat4 b) const;
    static Mat4 transpose(Mat4 self);
    Mat4 transpose() const;
    static Mat3 mat3(Mat4 self);
    Mat3 mat3() const;
    static Vec3 translation(Mat4 self);
    Vec3 translation() const;
    static Vec3 scaleOf(Mat4 self);
    Vec3 scaleOf() const;
    static std::optional<Mat3> normalMatrix(Mat4 self);
    std::optional<Mat3> normalMatrix() const;
    static float det(Mat4 self);
    float det() const;
    static std::optional<Mat4> inverse(Mat4 self);
    std::optional<Mat4> inverse() const;
    static std::optional<Mat4> inverseAffine(Mat4 self);
    std::optional<Mat4> inverseAffine() const;
    static Mat4 inverseRigid(Mat4 self);
    Mat4 inverseRigid() const;
    static std::array<float, 16> array(Mat4 self);
    std::array<float, 16> array() const;
    static Mat4 fromArray(std::span<const float, 16> a);
    static bool eql(Mat4 a, Mat4 b);
    bool eql(Mat4 b) const;
    static bool approxEql(Mat4 a, Mat4 b);
    bool approxEql(Mat4 b) const;
    static bool isFinite(Mat4 self);
    bool isFinite() const;
};
struct Transform {
    Vec3 translation{};
    Quat rotation{};
    Vec3 scale = {1, 1, 1};
    static constexpr Transform identity() { return {}; }
    static Transform init(Vec3 translation, Quat rotation, Vec3 s);
    static Transform fromTranslation(Vec3 t);
    static Transform fromRotation(Quat r);
    static Transform fromScale(Vec3 s);
    static Transform fromUniformScale(float s);
    static Transform fromMat4(Mat4 m);
    static Mat4 toMat4(Transform self);
    Mat4 toMat4() const;
    static Mat3 toMat3(Transform self);
    Mat3 toMat3() const;
    static Vec3 apply(Transform self, Vec3 p);
    Vec3 apply(Vec3 p) const;
    static Vec3 applyDir(Transform self, Vec3 d);
    Vec3 applyDir(Vec3 d) const;
    static Vec3 applyInverse(Transform self, Vec3 p);
    Vec3 applyInverse(Vec3 p) const;
    static Transform mul(Transform a, Transform b);
    Transform mul(Transform b) const;
    static Transform inverse(Transform self);
    Transform inverse() const;
    static Transform relativeTo(Transform self, Transform parent);
    Transform relativeTo(Transform parent) const;
    static Transform translated(Transform self, Vec3 delta);
    Transform translated(Vec3 delta) const;
    static Transform movedLocally(Transform self, Vec3 delta);
    Transform movedLocally(Vec3 delta) const;
    static Transform rotated(Transform self, Quat q);
    Transform rotated(Quat q) const;
    static Transform scaledBy(Transform self, Vec3 s);
    Transform scaledBy(Vec3 s) const;
    static Vec3 right(Transform self);
    Vec3 right() const;
    static Vec3 up(Transform self);
    Vec3 up() const;
    static Vec3 forward(Transform self);
    Vec3 forward() const;
    static Vec3 back(Transform self);
    Vec3 back() const;
    static Transform facing(Transform self, Vec3 target, Vec3 up_hint);
    Transform facing(Vec3 target, Vec3 up_hint) const;
    static Transform lerp(Transform a, Transform b, float t);
    Transform lerp(Transform b, float t) const;
    static Transform lerpFast(Transform a, Transform b, float t);
    Transform lerpFast(Transform b, float t) const;
    static bool eql(Transform a, Transform b);
    bool eql(Transform b) const;
    static bool approxEql(Transform a, Transform b);
    bool approxEql(Transform b) const;
    static bool isFinite(Transform self);
    bool isFinite() const;
    static bool hasUniformScale(Transform self);
    bool hasUniformScale() const;
};
struct Aabb {
    Vec3 min{};
    Vec3 max{};
    static Aabb empty() {
        const float inf = std::numeric_limits<float>::infinity();
        return {{inf, inf, inf}, {-inf, -inf, -inf}};
    }
    static Aabb infinite() {
        const float inf = std::numeric_limits<float>::infinity();
        return {{-inf, -inf, -inf}, {inf, inf, inf}};
    }
    static Aabb init(Vec3 min_corner, Vec3 max_corner);
    static Aabb fromCenterExtents(Vec3 centre, Vec3 half_size);
    static Aabb fromPoints(std::span<const Vec3> points);
    static Vec3 center(Aabb self);
    Vec3 center() const;
    static Vec3 extents(Aabb self);
    Vec3 extents() const;
    static Vec3 size(Aabb self);
    Vec3 size() const;
    static bool isEmpty(Aabb self);
    bool isEmpty() const;
    static float volume(Aabb self);
    float volume() const;
    static float surfaceArea(Aabb self);
    float surfaceArea() const;
    static std::array<Vec3, 8> corners(Aabb self);
    std::array<Vec3, 8> corners() const;
    static bool contains(Aabb self, Vec3 p);
    bool contains(Vec3 p) const;
    static bool containsAabb(Aabb self, Aabb other);
    bool containsAabb(Aabb other) const;
    static bool intersects(Aabb a, Aabb b);
    bool intersects(Aabb b) const;
    static Aabb expand(Aabb self, Vec3 p);
    Aabb expand(Vec3 p) const;
    static Aabb grow(Aabb self, float amount);
    Aabb grow(float amount) const;
    static Aabb unionWith(Aabb a, Aabb b);
    Aabb unionWith(Aabb b) const;
    static Aabb intersection(Aabb a, Aabb b);
    Aabb intersection(Aabb b) const;
    static Vec3 closestPoint(Aabb self, Vec3 p);
    Vec3 closestPoint(Vec3 p) const;
    static float distance(Aabb self, Vec3 p);
    float distance(Vec3 p) const;
    static float distanceSq(Aabb self, Vec3 p);
    float distanceSq(Vec3 p) const;
    static Aabb transformed(Aabb self, Mat4 m);
    Aabb transformed(Mat4 m) const;
    static bool eql(Aabb a, Aabb b);
    bool eql(Aabb b) const;
    static bool approxEql(Aabb a, Aabb b);
    bool approxEql(Aabb b) const;
};
struct Sphere {
    Vec3 center{};
    float radius{};
    static constexpr Sphere empty() { return {{0, 0, 0}, -1}; }
    static Sphere init(Vec3 centre, float r);
    static Sphere fromPoints(std::span<const Vec3> points);
    static Sphere fromAabb(Aabb box);
    static Aabb aabb(Sphere self);
    Aabb aabb() const;
    static bool isEmpty(Sphere self);
    bool isEmpty() const;
    static bool contains(Sphere self, Vec3 p);
    bool contains(Vec3 p) const;
    static bool containsSphere(Sphere self, Sphere other);
    bool containsSphere(Sphere other) const;
    static bool intersects(Sphere a, Sphere b);
    bool intersects(Sphere b) const;
    static bool intersectsAabb(Sphere self, Aabb box);
    bool intersectsAabb(Aabb box) const;
    static Vec3 closestPoint(Sphere self, Vec3 p);
    Vec3 closestPoint(Vec3 p) const;
    static float distance(Sphere self, Vec3 p);
    float distance(Vec3 p) const;
    static Sphere transformed(Sphere self, Mat4 m);
    Sphere transformed(Mat4 m) const;
    static bool eql(Sphere a, Sphere b);
    bool eql(Sphere b) const;
    static bool approxEql(Sphere a, Sphere b);
    bool approxEql(Sphere b) const;
};
struct Plane {
    Vec3 normal{};
    float d{};
    static Plane init(Vec3 unit_normal, float distance_from_origin);
    static Plane fromPointNormal(Vec3 point, Vec3 normal);
    static Plane fromPoints(Vec3 a, Vec3 b, Vec3 c);
    static Plane normalized(Plane self);
    Plane normalized() const;
    static float distance(Plane self, Vec3 p);
    float distance(Vec3 p) const;
    static PlaneClass classify(Plane self, Vec3 p, float tolerance);
    PlaneClass classify(Vec3 p, float tolerance) const;
    static Vec3 project(Plane self, Vec3 p);
    Vec3 project(Vec3 p) const;
    static Vec3 reflectPoint(Plane self, Vec3 p);
    Vec3 reflectPoint(Vec3 p) const;
    static Plane flipped(Plane self);
    Plane flipped() const;
    static bool approxEql(Plane a, Plane b);
    bool approxEql(Plane b) const;
};
struct Ray {
    Vec3 origin{};
    Vec3 direction{};
    static Ray init(Vec3 origin, Vec3 direction);
    static Ray between(Vec3 from, Vec3 to);
    static Vec3 at(Ray self, float t);
    Vec3 at(float t) const;
    static Vec3 closestPoint(Ray self, Vec3 p);
    Vec3 closestPoint(Vec3 p) const;
    static float distance(Ray self, Vec3 p);
    float distance(Vec3 p) const;
    static std::optional<float> intersectPlane(Ray self, Plane plane);
    std::optional<float> intersectPlane(Plane plane) const;
    static std::optional<float> intersectSphere(Ray self, Sphere sphere);
    std::optional<float> intersectSphere(Sphere sphere) const;
    static std::optional<float> intersectAabb(Ray self, Aabb box);
    std::optional<float> intersectAabb(Aabb box) const;
    static std::optional<TriangleHit> intersectTriangle(Ray self, Vec3 a, Vec3 b, Vec3 c);
    std::optional<TriangleHit> intersectTriangle(Vec3 a, Vec3 b, Vec3 c) const;
    static std::optional<Ray> throughPixel(Mat4 inverse_view_proj, Vec2 pixel, float width,
                                           float height, Clip clip);
    static bool approxEql(Ray a, Ray b);
    bool approxEql(Ray b) const;
};
struct Frustum {
    std::array<Plane, 6> planes{};
    static Frustum fromViewProjection(Mat4 m, Clip clip);
    static Plane plane(Frustum self, Side side);
    Plane plane(Side side) const;
    static bool containsPoint(Frustum self, Vec3 p);
    bool containsPoint(Vec3 p) const;
    static Containment testSphere(Frustum self, Sphere sphere);
    Containment testSphere(Sphere sphere) const;
    static Containment testAabb(Frustum self, Aabb box);
    Containment testAabb(Aabb box) const;
    static bool intersectsAabb(Frustum self, Aabb box);
    bool intersectsAabb(Aabb box) const;
    static bool intersectsSphere(Frustum self, Sphere sphere);
    bool intersectsSphere(Sphere sphere) const;
};
struct Clip {
    Depth depth = Depth::neg_one_to_one;
    bool flip_y{};
    bool reverse_z{};
    static constexpr Clip gl() { return {Depth::neg_one_to_one, false, false}; }
    static constexpr Clip d3d() { return {Depth::zero_to_one, false, false}; }
    static constexpr Clip metal() { return {Depth::zero_to_one, false, false}; }
    static constexpr Clip webgpu() { return {Depth::zero_to_one, false, false}; }
    static constexpr Clip vulkan() { return {Depth::zero_to_one, true, false}; }
    static Clip reversed(Clip self);
    Clip reversed() const;
    static DepthRange depthRange(Clip self);
    DepthRange depthRange() const;
};
struct Perspective {
    float fov_y{};
    float aspect{};
    float near{};
    float far{};
    Clip clip{};
    Handedness handedness = Handedness::right;
};
struct InfinitePerspective {
    float fov_y{};
    float aspect{};
    float near{};
    Clip clip{};
    Handedness handedness = Handedness::right;
};
struct FrustumOptions {
    float left{};
    float right{};
    float bottom{};
    float top{};
    float near{};
    float far{};
    Clip clip{};
    Handedness handedness = Handedness::right;
};
struct Orthographic {
    float left{};
    float right{};
    float bottom{};
    float top{};
    float near{};
    float far{};
    Clip clip{};
    Handedness handedness = Handedness::right;
};
struct TriangleHit {
    float t{};
    float u{};
    float v{};
    bool front_facing{};
};
struct Euler {
    float pitch{};
    float yaw{};
    float roll{};
};
struct DepthRange {
    float near{};
    float far{};
};
struct Scalar {
    static constexpr float pi = FXM_PI, tau = FXM_TAU, epsilon = FXM_EPSILON;
    static float radians(float degrees_value);
    static float degrees(float radians_value);
    static float turns(float turns_value);
    static float wrapAngle(float value);
    static float angleDelta(float from, float to);
    static float lerpAngle(float from, float to, float t);
    static float clamp(float value, float low, float high);
    static float saturate(float value);
    static float lerp(float a, float b, float t);
    static float unlerp(float a, float b, float value);
    static float remap(float value, float in_low, float in_high, float out_low, float out_high);
    static float step(float edge, float value);
    static float smoothstep(float low, float high, float value);
    static float smootherstep(float low, float high, float value);
    static float moveTowards(float value, float target, float max_delta);
    static float damp(float current, float target, float half_life, float dt);
    static bool approxEql(float a, float b, float tolerance);
    static bool approx(float a, float b);
    static float sign(float value);
};
struct Ease {
    static float linear(float t);
    static float quadIn(float t);
    static float quadOut(float t);
    static float quadInOut(float t);
    static float cubicIn(float t);
    static float cubicOut(float t);
    static float cubicInOut(float t);
    static float quartIn(float t);
    static float quartOut(float t);
    static float quartInOut(float t);
    static float quintIn(float t);
    static float quintOut(float t);
    static float quintInOut(float t);
    static float sineIn(float t);
    static float sineOut(float t);
    static float sineInOut(float t);
    static float expoIn(float t);
    static float expoOut(float t);
    static float expoInOut(float t);
    static float circIn(float t);
    static float circOut(float t);
    static float circInOut(float t);
    static float backIn(float t);
    static float backOut(float t);
    static float backInOut(float t);
    static float elasticIn(float t);
    static float elasticOut(float t);
    static float elasticInOut(float t);
    static float bounceOut(float t);
    static float bounceIn(float t);
    static float bounceInOut(float t);
    static float apply(EaseKind self, float t);
    static bool overshoots(EaseKind self);
    static bool isMonotonic(EaseKind self);
};
struct Vectors {
    static Vec2 vec2(float x, float y);
    static Vec3 vec3(float x, float y, float z);
    static Vec4 vec4(float x, float y, float z, float w);
};
struct Projection {
    static Mat4 perspective(Perspective opts);
    static Mat4 infinitePerspective(InfinitePerspective opts);
    static Mat4 frustum(FrustumOptions opts);
    static Mat4 orthographic(Orthographic opts);
    static Mat4 screen(float width, float height, Clip clip);
    static Mat4 lookAt(Vec3 eye, Vec3 target, Vec3 up, Handedness handedness);
    static Mat4 lookTowards(Vec3 eye, Vec3 direction, Vec3 up, Handedness handedness);
    static std::optional<Vec3> unproject(Mat4 inverse_view_proj, Vec3 ndc);
    static Vec2 pixelToNdc(Vec2 pixel, float width, float height, Clip clip);
};
namespace detail {
template <class N, class T> N pack(T value) {
    static_assert(sizeof(N) == sizeof(T));
    return std::bit_cast<N>(value);
}
template <class T, class N> T unpack(N value) {
    static_assert(sizeof(N) == sizeof(T));
    return std::bit_cast<T>(value);
}
template <> inline fxm_clip pack<fxm_clip, Clip>(Clip v) {
    return {static_cast<uint32_t>(v.depth), v.flip_y, v.reverse_z};
}
template <> inline Clip unpack<Clip, fxm_clip>(fxm_clip v) {
    return {static_cast<Depth>(v.depth), v.flip_y != 0, v.reverse_z != 0};
}
template <> inline fxm_triangle_hit pack<fxm_triangle_hit, TriangleHit>(TriangleHit v) {
    return {v.t, v.u, v.v, v.front_facing};
}
template <> inline TriangleHit unpack<TriangleHit, fxm_triangle_hit>(fxm_triangle_hit v) {
    return {v.t, v.u, v.v, v.front_facing != 0};
}
template <> inline fxm_perspective pack<fxm_perspective, Perspective>(Perspective v) {
    return {v.fov_y,
            v.aspect,
            v.near,
            v.far,
            pack<fxm_clip>(v.clip),
            static_cast<uint32_t>(v.handedness)};
}
template <>
inline fxm_infinite_perspective
pack<fxm_infinite_perspective, InfinitePerspective>(InfinitePerspective v) {
    return {v.fov_y, v.aspect, v.near, pack<fxm_clip>(v.clip), static_cast<uint32_t>(v.handedness)};
}
template <> inline fxm_frustum_options pack<fxm_frustum_options, FrustumOptions>(FrustumOptions v) {
    return {v.left,
            v.right,
            v.bottom,
            v.top,
            v.near,
            v.far,
            pack<fxm_clip>(v.clip),
            static_cast<uint32_t>(v.handedness)};
}
template <> inline fxm_orthographic pack<fxm_orthographic, Orthographic>(Orthographic v) {
    return {v.left,
            v.right,
            v.bottom,
            v.top,
            v.near,
            v.far,
            pack<fxm_clip>(v.clip),
            static_cast<uint32_t>(v.handedness)};
}
} // namespace detail
inline Vec2 Vec2::init(float x, float y) {
    fxm_vec2 out;
    fxm_vec2_init(&out, x, y);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::splat(float value) {
    fxm_vec2 out;
    fxm_vec2_splat(&out, value);
    return detail::unpack<Vec2>(out);
}
inline std::array<float, 2> Vec2::array(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_float2 out;
    fxm_vec2_array(&out, &c_self);
    return detail::unpack<std::array<float, 2>>(out);
}
inline std::array<float, 2> Vec2::array() const { return Vec2::array(*this); }
inline Vec2 Vec2::fromArray(std::span<const float, 2> a) {
    fxm_vec2 out;
    fxm_vec2_from_array(&out, a.data());
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::add(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    fxm_vec2 out;
    fxm_vec2_add(&out, &c_a, &c_b);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::add(Vec2 b) const { return Vec2::add(*this, b); }
inline Vec2 Vec2::sub(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    fxm_vec2 out;
    fxm_vec2_sub(&out, &c_a, &c_b);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::sub(Vec2 b) const { return Vec2::sub(*this, b); }
inline Vec2 Vec2::mul(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    fxm_vec2 out;
    fxm_vec2_mul(&out, &c_a, &c_b);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::mul(Vec2 b) const { return Vec2::mul(*this, b); }
inline Vec2 Vec2::div(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    fxm_vec2 out;
    fxm_vec2_div(&out, &c_a, &c_b);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::div(Vec2 b) const { return Vec2::div(*this, b); }
inline Vec2 Vec2::scale(Vec2 self, float s) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_scale(&out, &c_self, s);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::scale(float s) const { return Vec2::scale(*this, s); }
inline Vec2 Vec2::neg(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_neg(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::neg() const { return Vec2::neg(*this); }
inline Vec2 Vec2::mulAdd(Vec2 a, Vec2 b, float s) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    fxm_vec2 out;
    fxm_vec2_mul_add(&out, &c_a, &c_b, s);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::mulAdd(Vec2 b, float s) const { return Vec2::mulAdd(*this, b, s); }
inline float Vec2::dot(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    return static_cast<float>(fxm_vec2_dot(&c_a, &c_b));
}
inline float Vec2::dot(Vec2 b) const { return Vec2::dot(*this, b); }
inline float Vec2::crossZ(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    return static_cast<float>(fxm_vec2_cross_z(&c_a, &c_b));
}
inline float Vec2::crossZ(Vec2 b) const { return Vec2::crossZ(*this, b); }
inline Vec2 Vec2::perp(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_perp(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::perp() const { return Vec2::perp(*this); }
inline float Vec2::lenSq(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    return static_cast<float>(fxm_vec2_len_sq(&c_self));
}
inline float Vec2::lenSq() const { return Vec2::lenSq(*this); }
inline float Vec2::len(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    return static_cast<float>(fxm_vec2_len(&c_self));
}
inline float Vec2::len() const { return Vec2::len(*this); }
inline float Vec2::distSq(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    return static_cast<float>(fxm_vec2_dist_sq(&c_a, &c_b));
}
inline float Vec2::distSq(Vec2 b) const { return Vec2::distSq(*this, b); }
inline float Vec2::dist(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    return static_cast<float>(fxm_vec2_dist(&c_a, &c_b));
}
inline float Vec2::dist(Vec2 b) const { return Vec2::dist(*this, b); }
inline Vec2 Vec2::norm(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_norm(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::norm() const { return Vec2::norm(*this); }
inline std::optional<Vec2> Vec2::tryNorm(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    if (!fxm_vec2_try_norm(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Vec2>(out);
}
inline std::optional<Vec2> Vec2::tryNorm() const { return Vec2::tryNorm(*this); }
inline Vec2 Vec2::clampLen(Vec2 self, float max_len) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_clamp_len(&out, &c_self, max_len);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::clampLen(float max_len) const { return Vec2::clampLen(*this, max_len); }
inline Vec2 Vec2::min(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    fxm_vec2 out;
    fxm_vec2_min(&out, &c_a, &c_b);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::min(Vec2 b) const { return Vec2::min(*this, b); }
inline Vec2 Vec2::max(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    fxm_vec2 out;
    fxm_vec2_max(&out, &c_a, &c_b);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::max(Vec2 b) const { return Vec2::max(*this, b); }
inline Vec2 Vec2::clamp(Vec2 self, Vec2 low, Vec2 high) {
    auto c_self = detail::pack<fxm_vec2>(self);
    auto c_low = detail::pack<fxm_vec2>(low);
    auto c_high = detail::pack<fxm_vec2>(high);
    fxm_vec2 out;
    fxm_vec2_clamp(&out, &c_self, &c_low, &c_high);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::clamp(Vec2 low, Vec2 high) const { return Vec2::clamp(*this, low, high); }
inline Vec2 Vec2::abs(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_abs(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::abs() const { return Vec2::abs(*this); }
inline Vec2 Vec2::floor(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_floor(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::floor() const { return Vec2::floor(*this); }
inline Vec2 Vec2::ceil(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_ceil(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::ceil() const { return Vec2::ceil(*this); }
inline Vec2 Vec2::round(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_round(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::round() const { return Vec2::round(*this); }
inline float Vec2::maxComp(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    return static_cast<float>(fxm_vec2_max_comp(&c_self));
}
inline float Vec2::maxComp() const { return Vec2::maxComp(*this); }
inline float Vec2::minComp(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    return static_cast<float>(fxm_vec2_min_comp(&c_self));
}
inline float Vec2::minComp() const { return Vec2::minComp(*this); }
inline Vec2 Vec2::lerp(Vec2 a, Vec2 b, float t) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    fxm_vec2 out;
    fxm_vec2_lerp(&out, &c_a, &c_b, t);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::lerp(Vec2 b, float t) const { return Vec2::lerp(*this, b, t); }
inline Vec2 Vec2::reflect(Vec2 self, Vec2 normal) {
    auto c_self = detail::pack<fxm_vec2>(self);
    auto c_normal = detail::pack<fxm_vec2>(normal);
    fxm_vec2 out;
    fxm_vec2_reflect(&out, &c_self, &c_normal);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::reflect(Vec2 normal) const { return Vec2::reflect(*this, normal); }
inline Vec2 Vec2::project(Vec2 self, Vec2 onto) {
    auto c_self = detail::pack<fxm_vec2>(self);
    auto c_onto = detail::pack<fxm_vec2>(onto);
    fxm_vec2 out;
    fxm_vec2_project(&out, &c_self, &c_onto);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::project(Vec2 onto) const { return Vec2::project(*this, onto); }
inline Vec2 Vec2::reject(Vec2 self, Vec2 from) {
    auto c_self = detail::pack<fxm_vec2>(self);
    auto c_from = detail::pack<fxm_vec2>(from);
    fxm_vec2 out;
    fxm_vec2_reject(&out, &c_self, &c_from);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::reject(Vec2 from) const { return Vec2::reject(*this, from); }
inline float Vec2::angleBetween(Vec2 self, Vec2 b) {
    auto c_self = detail::pack<fxm_vec2>(self);
    auto c_b = detail::pack<fxm_vec2>(b);
    return static_cast<float>(fxm_vec2_angle_between(&c_self, &c_b));
}
inline float Vec2::angleBetween(Vec2 b) const { return Vec2::angleBetween(*this, b); }
inline float Vec2::angle(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    return static_cast<float>(fxm_vec2_angle(&c_self));
}
inline float Vec2::angle() const { return Vec2::angle(*this); }
inline Vec2 Vec2::fromAngle(float radians) {
    fxm_vec2 out;
    fxm_vec2_from_angle(&out, radians);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::rotate(Vec2 self, float radians) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec2 out;
    fxm_vec2_rotate(&out, &c_self, radians);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::rotate(float radians) const { return Vec2::rotate(*this, radians); }
inline Vec2 Vec2::moveTowards(Vec2 self, Vec2 target, float max_delta) {
    auto c_self = detail::pack<fxm_vec2>(self);
    auto c_target = detail::pack<fxm_vec2>(target);
    fxm_vec2 out;
    fxm_vec2_move_towards(&out, &c_self, &c_target, max_delta);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec2::moveTowards(Vec2 target, float max_delta) const {
    return Vec2::moveTowards(*this, target, max_delta);
}
inline bool Vec2::eql(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    return fxm_vec2_eql(&c_a, &c_b) != 0;
}
inline bool Vec2::eql(Vec2 b) const { return Vec2::eql(*this, b); }
inline bool Vec2::approxEql(Vec2 a, Vec2 b) {
    auto c_a = detail::pack<fxm_vec2>(a);
    auto c_b = detail::pack<fxm_vec2>(b);
    return fxm_vec2_approx_eql(&c_a, &c_b) != 0;
}
inline bool Vec2::approxEql(Vec2 b) const { return Vec2::approxEql(*this, b); }
inline bool Vec2::isFinite(Vec2 self) {
    auto c_self = detail::pack<fxm_vec2>(self);
    return fxm_vec2_is_finite(&c_self) != 0;
}
inline bool Vec2::isFinite() const { return Vec2::isFinite(*this); }
inline Vec3 Vec2::vec3(Vec2 self, float z) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec3 out;
    fxm_vec2_vec3(&out, &c_self, z);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec2::vec3(float z) const { return Vec2::vec3(*this, z); }
inline Vec4 Vec2::vec4(Vec2 self, float z, float w) {
    auto c_self = detail::pack<fxm_vec2>(self);
    fxm_vec4 out;
    fxm_vec2_vec4(&out, &c_self, z, w);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec2::vec4(float z, float w) const { return Vec2::vec4(*this, z, w); }
inline Vec3 Vec3::init(float x, float y, float z) {
    fxm_vec3 out;
    fxm_vec3_init(&out, x, y, z);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::splat(float value) {
    fxm_vec3 out;
    fxm_vec3_splat(&out, value);
    return detail::unpack<Vec3>(out);
}
inline std::array<float, 3> Vec3::array(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_float3 out;
    fxm_vec3_array(&out, &c_self);
    return detail::unpack<std::array<float, 3>>(out);
}
inline std::array<float, 3> Vec3::array() const { return Vec3::array(*this); }
inline Vec3 Vec3::fromArray(std::span<const float, 3> a) {
    fxm_vec3 out;
    fxm_vec3_from_array(&out, a.data());
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::add(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_add(&out, &c_a, &c_b);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::add(Vec3 b) const { return Vec3::add(*this, b); }
inline Vec3 Vec3::sub(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_sub(&out, &c_a, &c_b);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::sub(Vec3 b) const { return Vec3::sub(*this, b); }
inline Vec3 Vec3::mul(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_mul(&out, &c_a, &c_b);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::mul(Vec3 b) const { return Vec3::mul(*this, b); }
inline Vec3 Vec3::div(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_div(&out, &c_a, &c_b);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::div(Vec3 b) const { return Vec3::div(*this, b); }
inline Vec3 Vec3::scale(Vec3 self, float s) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_scale(&out, &c_self, s);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::scale(float s) const { return Vec3::scale(*this, s); }
inline Vec3 Vec3::neg(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_neg(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::neg() const { return Vec3::neg(*this); }
inline Vec3 Vec3::mulAdd(Vec3 a, Vec3 b, float s) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_mul_add(&out, &c_a, &c_b, s);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::mulAdd(Vec3 b, float s) const { return Vec3::mulAdd(*this, b, s); }
inline float Vec3::dot(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    return static_cast<float>(fxm_vec3_dot(&c_a, &c_b));
}
inline float Vec3::dot(Vec3 b) const { return Vec3::dot(*this, b); }
inline Vec3 Vec3::cross(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_cross(&out, &c_a, &c_b);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::cross(Vec3 b) const { return Vec3::cross(*this, b); }
inline float Vec3::lenSq(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    return static_cast<float>(fxm_vec3_len_sq(&c_self));
}
inline float Vec3::lenSq() const { return Vec3::lenSq(*this); }
inline float Vec3::len(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    return static_cast<float>(fxm_vec3_len(&c_self));
}
inline float Vec3::len() const { return Vec3::len(*this); }
inline float Vec3::distSq(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    return static_cast<float>(fxm_vec3_dist_sq(&c_a, &c_b));
}
inline float Vec3::distSq(Vec3 b) const { return Vec3::distSq(*this, b); }
inline float Vec3::dist(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    return static_cast<float>(fxm_vec3_dist(&c_a, &c_b));
}
inline float Vec3::dist(Vec3 b) const { return Vec3::dist(*this, b); }
inline Vec3 Vec3::norm(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_norm(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::norm() const { return Vec3::norm(*this); }
inline std::optional<Vec3> Vec3::tryNorm(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    if (!fxm_vec3_try_norm(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Vec3>(out);
}
inline std::optional<Vec3> Vec3::tryNorm() const { return Vec3::tryNorm(*this); }
inline Vec3 Vec3::clampLen(Vec3 self, float max_len) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_clamp_len(&out, &c_self, max_len);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::clampLen(float max_len) const { return Vec3::clampLen(*this, max_len); }
inline Vec3 Vec3::min(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_min(&out, &c_a, &c_b);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::min(Vec3 b) const { return Vec3::min(*this, b); }
inline Vec3 Vec3::max(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_max(&out, &c_a, &c_b);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::max(Vec3 b) const { return Vec3::max(*this, b); }
inline Vec3 Vec3::clamp(Vec3 self, Vec3 low, Vec3 high) {
    auto c_self = detail::pack<fxm_vec3>(self);
    auto c_low = detail::pack<fxm_vec3>(low);
    auto c_high = detail::pack<fxm_vec3>(high);
    fxm_vec3 out;
    fxm_vec3_clamp(&out, &c_self, &c_low, &c_high);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::clamp(Vec3 low, Vec3 high) const { return Vec3::clamp(*this, low, high); }
inline Vec3 Vec3::abs(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_abs(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::abs() const { return Vec3::abs(*this); }
inline Vec3 Vec3::floor(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_floor(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::floor() const { return Vec3::floor(*this); }
inline Vec3 Vec3::ceil(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_ceil(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::ceil() const { return Vec3::ceil(*this); }
inline Vec3 Vec3::round(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_round(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::round() const { return Vec3::round(*this); }
inline float Vec3::maxComp(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    return static_cast<float>(fxm_vec3_max_comp(&c_self));
}
inline float Vec3::maxComp() const { return Vec3::maxComp(*this); }
inline float Vec3::minComp(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    return static_cast<float>(fxm_vec3_min_comp(&c_self));
}
inline float Vec3::minComp() const { return Vec3::minComp(*this); }
inline Vec3 Vec3::lerp(Vec3 a, Vec3 b, float t) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    fxm_vec3 out;
    fxm_vec3_lerp(&out, &c_a, &c_b, t);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::lerp(Vec3 b, float t) const { return Vec3::lerp(*this, b, t); }
inline Vec3 Vec3::reflect(Vec3 self, Vec3 normal) {
    auto c_self = detail::pack<fxm_vec3>(self);
    auto c_normal = detail::pack<fxm_vec3>(normal);
    fxm_vec3 out;
    fxm_vec3_reflect(&out, &c_self, &c_normal);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::reflect(Vec3 normal) const { return Vec3::reflect(*this, normal); }
inline Vec3 Vec3::project(Vec3 self, Vec3 onto) {
    auto c_self = detail::pack<fxm_vec3>(self);
    auto c_onto = detail::pack<fxm_vec3>(onto);
    fxm_vec3 out;
    fxm_vec3_project(&out, &c_self, &c_onto);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::project(Vec3 onto) const { return Vec3::project(*this, onto); }
inline Vec3 Vec3::reject(Vec3 self, Vec3 from) {
    auto c_self = detail::pack<fxm_vec3>(self);
    auto c_from = detail::pack<fxm_vec3>(from);
    fxm_vec3 out;
    fxm_vec3_reject(&out, &c_self, &c_from);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::reject(Vec3 from) const { return Vec3::reject(*this, from); }
inline float Vec3::angleBetween(Vec3 self, Vec3 b) {
    auto c_self = detail::pack<fxm_vec3>(self);
    auto c_b = detail::pack<fxm_vec3>(b);
    return static_cast<float>(fxm_vec3_angle_between(&c_self, &c_b));
}
inline float Vec3::angleBetween(Vec3 b) const { return Vec3::angleBetween(*this, b); }
inline Vec3 Vec3::moveTowards(Vec3 self, Vec3 target, float max_delta) {
    auto c_self = detail::pack<fxm_vec3>(self);
    auto c_target = detail::pack<fxm_vec3>(target);
    fxm_vec3 out;
    fxm_vec3_move_towards(&out, &c_self, &c_target, max_delta);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::moveTowards(Vec3 target, float max_delta) const {
    return Vec3::moveTowards(*this, target, max_delta);
}
inline Vec3 Vec3::anyPerp(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec3 out;
    fxm_vec3_any_perp(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec3::anyPerp() const { return Vec3::anyPerp(*this); }
inline bool Vec3::eql(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    return fxm_vec3_eql(&c_a, &c_b) != 0;
}
inline bool Vec3::eql(Vec3 b) const { return Vec3::eql(*this, b); }
inline bool Vec3::approxEql(Vec3 a, Vec3 b) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    return fxm_vec3_approx_eql(&c_a, &c_b) != 0;
}
inline bool Vec3::approxEql(Vec3 b) const { return Vec3::approxEql(*this, b); }
inline bool Vec3::isFinite(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    return fxm_vec3_is_finite(&c_self) != 0;
}
inline bool Vec3::isFinite() const { return Vec3::isFinite(*this); }
inline Vec2 Vec3::xy(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec2 out;
    fxm_vec3_xy(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec3::xy() const { return Vec3::xy(*this); }
inline Vec4 Vec3::vec4(Vec3 self, float w) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec4 out;
    fxm_vec3_vec4(&out, &c_self, w);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec3::vec4(float w) const { return Vec3::vec4(*this, w); }
inline Vec4 Vec3::point(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec4 out;
    fxm_vec3_point(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec3::point() const { return Vec3::point(*this); }
inline Vec4 Vec3::direction(Vec3 self) {
    auto c_self = detail::pack<fxm_vec3>(self);
    fxm_vec4 out;
    fxm_vec3_direction(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec3::direction() const { return Vec3::direction(*this); }
inline Vec4 Vec4::init(float x, float y, float z, float w) {
    fxm_vec4 out;
    fxm_vec4_init(&out, x, y, z, w);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::splat(float value) {
    fxm_vec4 out;
    fxm_vec4_splat(&out, value);
    return detail::unpack<Vec4>(out);
}
inline std::array<float, 4> Vec4::array(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_float4 out;
    fxm_vec4_array(&out, &c_self);
    return detail::unpack<std::array<float, 4>>(out);
}
inline std::array<float, 4> Vec4::array() const { return Vec4::array(*this); }
inline Vec4 Vec4::fromArray(std::span<const float, 4> a) {
    fxm_vec4 out;
    fxm_vec4_from_array(&out, a.data());
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::add(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    fxm_vec4 out;
    fxm_vec4_add(&out, &c_a, &c_b);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::add(Vec4 b) const { return Vec4::add(*this, b); }
inline Vec4 Vec4::sub(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    fxm_vec4 out;
    fxm_vec4_sub(&out, &c_a, &c_b);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::sub(Vec4 b) const { return Vec4::sub(*this, b); }
inline Vec4 Vec4::mul(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    fxm_vec4 out;
    fxm_vec4_mul(&out, &c_a, &c_b);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::mul(Vec4 b) const { return Vec4::mul(*this, b); }
inline Vec4 Vec4::div(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    fxm_vec4 out;
    fxm_vec4_div(&out, &c_a, &c_b);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::div(Vec4 b) const { return Vec4::div(*this, b); }
inline Vec4 Vec4::scale(Vec4 self, float s) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec4 out;
    fxm_vec4_scale(&out, &c_self, s);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::scale(float s) const { return Vec4::scale(*this, s); }
inline Vec4 Vec4::neg(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec4 out;
    fxm_vec4_neg(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::neg() const { return Vec4::neg(*this); }
inline Vec4 Vec4::mulAdd(Vec4 a, Vec4 b, float s) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    fxm_vec4 out;
    fxm_vec4_mul_add(&out, &c_a, &c_b, s);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::mulAdd(Vec4 b, float s) const { return Vec4::mulAdd(*this, b, s); }
inline float Vec4::dot(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    return static_cast<float>(fxm_vec4_dot(&c_a, &c_b));
}
inline float Vec4::dot(Vec4 b) const { return Vec4::dot(*this, b); }
inline float Vec4::lenSq(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    return static_cast<float>(fxm_vec4_len_sq(&c_self));
}
inline float Vec4::lenSq() const { return Vec4::lenSq(*this); }
inline float Vec4::len(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    return static_cast<float>(fxm_vec4_len(&c_self));
}
inline float Vec4::len() const { return Vec4::len(*this); }
inline float Vec4::distSq(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    return static_cast<float>(fxm_vec4_dist_sq(&c_a, &c_b));
}
inline float Vec4::distSq(Vec4 b) const { return Vec4::distSq(*this, b); }
inline float Vec4::dist(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    return static_cast<float>(fxm_vec4_dist(&c_a, &c_b));
}
inline float Vec4::dist(Vec4 b) const { return Vec4::dist(*this, b); }
inline Vec4 Vec4::norm(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec4 out;
    fxm_vec4_norm(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::norm() const { return Vec4::norm(*this); }
inline std::optional<Vec4> Vec4::tryNorm(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec4 out;
    if (!fxm_vec4_try_norm(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Vec4>(out);
}
inline std::optional<Vec4> Vec4::tryNorm() const { return Vec4::tryNorm(*this); }
inline Vec4 Vec4::min(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    fxm_vec4 out;
    fxm_vec4_min(&out, &c_a, &c_b);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::min(Vec4 b) const { return Vec4::min(*this, b); }
inline Vec4 Vec4::max(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    fxm_vec4 out;
    fxm_vec4_max(&out, &c_a, &c_b);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::max(Vec4 b) const { return Vec4::max(*this, b); }
inline Vec4 Vec4::clamp(Vec4 self, Vec4 low, Vec4 high) {
    auto c_self = detail::pack<fxm_vec4>(self);
    auto c_low = detail::pack<fxm_vec4>(low);
    auto c_high = detail::pack<fxm_vec4>(high);
    fxm_vec4 out;
    fxm_vec4_clamp(&out, &c_self, &c_low, &c_high);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::clamp(Vec4 low, Vec4 high) const { return Vec4::clamp(*this, low, high); }
inline Vec4 Vec4::abs(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec4 out;
    fxm_vec4_abs(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::abs() const { return Vec4::abs(*this); }
inline Vec4 Vec4::floor(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec4 out;
    fxm_vec4_floor(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::floor() const { return Vec4::floor(*this); }
inline Vec4 Vec4::ceil(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec4 out;
    fxm_vec4_ceil(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::ceil() const { return Vec4::ceil(*this); }
inline Vec4 Vec4::round(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec4 out;
    fxm_vec4_round(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::round() const { return Vec4::round(*this); }
inline float Vec4::maxComp(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    return static_cast<float>(fxm_vec4_max_comp(&c_self));
}
inline float Vec4::maxComp() const { return Vec4::maxComp(*this); }
inline float Vec4::minComp(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    return static_cast<float>(fxm_vec4_min_comp(&c_self));
}
inline float Vec4::minComp() const { return Vec4::minComp(*this); }
inline Vec4 Vec4::lerp(Vec4 a, Vec4 b, float t) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    fxm_vec4 out;
    fxm_vec4_lerp(&out, &c_a, &c_b, t);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Vec4::lerp(Vec4 b, float t) const { return Vec4::lerp(*this, b, t); }
inline bool Vec4::eql(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    return fxm_vec4_eql(&c_a, &c_b) != 0;
}
inline bool Vec4::eql(Vec4 b) const { return Vec4::eql(*this, b); }
inline bool Vec4::approxEql(Vec4 a, Vec4 b) {
    auto c_a = detail::pack<fxm_vec4>(a);
    auto c_b = detail::pack<fxm_vec4>(b);
    return fxm_vec4_approx_eql(&c_a, &c_b) != 0;
}
inline bool Vec4::approxEql(Vec4 b) const { return Vec4::approxEql(*this, b); }
inline bool Vec4::isFinite(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    return fxm_vec4_is_finite(&c_self) != 0;
}
inline bool Vec4::isFinite() const { return Vec4::isFinite(*this); }
inline Vec2 Vec4::xy(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec2 out;
    fxm_vec4_xy(&out, &c_self);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Vec4::xy() const { return Vec4::xy(*this); }
inline Vec3 Vec4::xyz(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec3 out;
    fxm_vec4_xyz(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Vec4::xyz() const { return Vec4::xyz(*this); }
inline std::optional<Vec3> Vec4::perspectiveDivide(Vec4 self) {
    auto c_self = detail::pack<fxm_vec4>(self);
    fxm_vec3 out;
    if (!fxm_vec4_perspective_divide(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Vec3>(out);
}
inline std::optional<Vec3> Vec4::perspectiveDivide() const {
    return Vec4::perspectiveDivide(*this);
}
inline Vec2 Vectors::vec2(float x, float y) {
    fxm_vec2 out;
    fxm_vec_vec2(&out, x, y);
    return detail::unpack<Vec2>(out);
}
inline Vec3 Vectors::vec3(float x, float y, float z) {
    fxm_vec3 out;
    fxm_vec_vec3(&out, x, y, z);
    return detail::unpack<Vec3>(out);
}
inline Vec4 Vectors::vec4(float x, float y, float z, float w) {
    fxm_vec4 out;
    fxm_vec_vec4(&out, x, y, z, w);
    return detail::unpack<Vec4>(out);
}
inline float Scalar::radians(float degrees_value) {
    return static_cast<float>(fxm_scalar_radians(degrees_value));
}
inline float Scalar::degrees(float radians_value) {
    return static_cast<float>(fxm_scalar_degrees(radians_value));
}
inline float Scalar::turns(float turns_value) {
    return static_cast<float>(fxm_scalar_turns(turns_value));
}
inline float Scalar::wrapAngle(float value) {
    return static_cast<float>(fxm_scalar_wrap_angle(value));
}
inline float Scalar::angleDelta(float from, float to) {
    return static_cast<float>(fxm_scalar_angle_delta(from, to));
}
inline float Scalar::lerpAngle(float from, float to, float t) {
    return static_cast<float>(fxm_scalar_lerp_angle(from, to, t));
}
inline float Scalar::clamp(float value, float low, float high) {
    return static_cast<float>(fxm_scalar_clamp(value, low, high));
}
inline float Scalar::saturate(float value) {
    return static_cast<float>(fxm_scalar_saturate(value));
}
inline float Scalar::lerp(float a, float b, float t) {
    return static_cast<float>(fxm_scalar_lerp(a, b, t));
}
inline float Scalar::unlerp(float a, float b, float value) {
    return static_cast<float>(fxm_scalar_unlerp(a, b, value));
}
inline float Scalar::remap(float value, float in_low, float in_high, float out_low,
                           float out_high) {
    return static_cast<float>(fxm_scalar_remap(value, in_low, in_high, out_low, out_high));
}
inline float Scalar::step(float edge, float value) {
    return static_cast<float>(fxm_scalar_step(edge, value));
}
inline float Scalar::smoothstep(float low, float high, float value) {
    return static_cast<float>(fxm_scalar_smoothstep(low, high, value));
}
inline float Scalar::smootherstep(float low, float high, float value) {
    return static_cast<float>(fxm_scalar_smootherstep(low, high, value));
}
inline float Scalar::moveTowards(float value, float target, float max_delta) {
    return static_cast<float>(fxm_scalar_move_towards(value, target, max_delta));
}
inline float Scalar::damp(float current, float target, float half_life, float dt) {
    return static_cast<float>(fxm_scalar_damp(current, target, half_life, dt));
}
inline bool Scalar::approxEql(float a, float b, float tolerance) {
    return fxm_scalar_approx_eql(a, b, tolerance) != 0;
}
inline bool Scalar::approx(float a, float b) { return fxm_scalar_approx(a, b) != 0; }
inline float Scalar::sign(float value) { return static_cast<float>(fxm_scalar_sign(value)); }
inline Clip Clip::reversed(Clip self) {
    auto c_self = detail::pack<fxm_clip>(self);
    fxm_clip out;
    fxm_clip_reversed(&out, &c_self);
    return detail::unpack<Clip>(out);
}
inline Clip Clip::reversed() const { return Clip::reversed(*this); }
inline DepthRange Clip::depthRange(Clip self) {
    auto c_self = detail::pack<fxm_clip>(self);
    fxm_depth_range out;
    fxm_clip_depth_range(&out, &c_self);
    return detail::unpack<DepthRange>(out);
}
inline DepthRange Clip::depthRange() const { return Clip::depthRange(*this); }
inline Mat4 Projection::perspective(Perspective opts) {
    auto c_opts = detail::pack<fxm_perspective>(opts);
    fxm_mat4 out;
    fxm_projection_perspective(&out, &c_opts);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Projection::infinitePerspective(InfinitePerspective opts) {
    auto c_opts = detail::pack<fxm_infinite_perspective>(opts);
    fxm_mat4 out;
    fxm_projection_infinite_perspective(&out, &c_opts);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Projection::frustum(FrustumOptions opts) {
    auto c_opts = detail::pack<fxm_frustum_options>(opts);
    fxm_mat4 out;
    fxm_projection_frustum(&out, &c_opts);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Projection::orthographic(Orthographic opts) {
    auto c_opts = detail::pack<fxm_orthographic>(opts);
    fxm_mat4 out;
    fxm_projection_orthographic(&out, &c_opts);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Projection::screen(float width, float height, Clip clip) {
    auto c_clip = detail::pack<fxm_clip>(clip);
    fxm_mat4 out;
    fxm_projection_screen(&out, width, height, &c_clip);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Projection::lookAt(Vec3 eye, Vec3 target, Vec3 up, Handedness handedness) {
    auto c_eye = detail::pack<fxm_vec3>(eye);
    auto c_target = detail::pack<fxm_vec3>(target);
    auto c_up = detail::pack<fxm_vec3>(up);
    fxm_mat4 out;
    fxm_projection_look_at(&out, &c_eye, &c_target, &c_up, static_cast<uint32_t>(handedness));
    return detail::unpack<Mat4>(out);
}
inline Mat4 Projection::lookTowards(Vec3 eye, Vec3 direction, Vec3 up, Handedness handedness) {
    auto c_eye = detail::pack<fxm_vec3>(eye);
    auto c_direction = detail::pack<fxm_vec3>(direction);
    auto c_up = detail::pack<fxm_vec3>(up);
    fxm_mat4 out;
    fxm_projection_look_towards(&out, &c_eye, &c_direction, &c_up,
                                static_cast<uint32_t>(handedness));
    return detail::unpack<Mat4>(out);
}
inline std::optional<Vec3> Projection::unproject(Mat4 inverse_view_proj, Vec3 ndc) {
    auto c_inverse_view_proj = detail::pack<fxm_mat4>(inverse_view_proj);
    auto c_ndc = detail::pack<fxm_vec3>(ndc);
    fxm_vec3 out;
    if (!fxm_projection_unproject(&out, &c_inverse_view_proj, &c_ndc))
        return std::nullopt;
    return detail::unpack<Vec3>(out);
}
inline Vec2 Projection::pixelToNdc(Vec2 pixel, float width, float height, Clip clip) {
    auto c_pixel = detail::pack<fxm_vec2>(pixel);
    auto c_clip = detail::pack<fxm_clip>(clip);
    fxm_vec2 out;
    fxm_projection_pixel_to_ndc(&out, &c_pixel, width, height, &c_clip);
    return detail::unpack<Vec2>(out);
}
inline Mat2 Mat2::fromCols(Vec2 c0, Vec2 c1) {
    auto c_c0 = detail::pack<fxm_vec2>(c0);
    auto c_c1 = detail::pack<fxm_vec2>(c1);
    fxm_mat2 out;
    fxm_mat2_from_cols(&out, &c_c0, &c_c1);
    return detail::unpack<Mat2>(out);
}
inline Mat2 Mat2::fromRows(Vec2 r0, Vec2 r1) {
    auto c_r0 = detail::pack<fxm_vec2>(r0);
    auto c_r1 = detail::pack<fxm_vec2>(r1);
    fxm_mat2 out;
    fxm_mat2_from_rows(&out, &c_r0, &c_r1);
    return detail::unpack<Mat2>(out);
}
inline float Mat2::at(Mat2 self, size_t row_index, size_t col) {
    if (row_index >= 2 || col >= 2)
        throw std::out_of_range("matrix index");
    auto c_self = detail::pack<fxm_mat2>(self);
    return static_cast<float>(fxm_mat2_at(&c_self, row_index, col));
}
inline float Mat2::at(size_t row_index, size_t col) const {
    return Mat2::at(*this, row_index, col);
}
inline Vec2 Mat2::row(Mat2 self, size_t i) {
    if (i >= 2)
        throw std::out_of_range("matrix index");
    auto c_self = detail::pack<fxm_mat2>(self);
    fxm_vec2 out;
    fxm_mat2_row(&out, &c_self, i);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Mat2::row(size_t i) const { return Mat2::row(*this, i); }
inline Mat2 Mat2::fromAngle(float radians) {
    fxm_mat2 out;
    fxm_mat2_from_angle(&out, radians);
    return detail::unpack<Mat2>(out);
}
inline Mat2 Mat2::fromScale(Vec2 s) {
    auto c_s = detail::pack<fxm_vec2>(s);
    fxm_mat2 out;
    fxm_mat2_from_scale(&out, &c_s);
    return detail::unpack<Mat2>(out);
}
inline Mat2 Mat2::mul(Mat2 a, Mat2 b) {
    auto c_a = detail::pack<fxm_mat2>(a);
    auto c_b = detail::pack<fxm_mat2>(b);
    fxm_mat2 out;
    fxm_mat2_mul(&out, &c_a, &c_b);
    return detail::unpack<Mat2>(out);
}
inline Mat2 Mat2::mul(Mat2 b) const { return Mat2::mul(*this, b); }
inline Vec2 Mat2::mulVec2(Mat2 self, Vec2 v) {
    auto c_self = detail::pack<fxm_mat2>(self);
    auto c_v = detail::pack<fxm_vec2>(v);
    fxm_vec2 out;
    fxm_mat2_mul_vec2(&out, &c_self, &c_v);
    return detail::unpack<Vec2>(out);
}
inline Vec2 Mat2::mulVec2(Vec2 v) const { return Mat2::mulVec2(*this, v); }
inline Mat2 Mat2::scale(Mat2 self, float s) {
    auto c_self = detail::pack<fxm_mat2>(self);
    fxm_mat2 out;
    fxm_mat2_scale(&out, &c_self, s);
    return detail::unpack<Mat2>(out);
}
inline Mat2 Mat2::scale(float s) const { return Mat2::scale(*this, s); }
inline Mat2 Mat2::transpose(Mat2 self) {
    auto c_self = detail::pack<fxm_mat2>(self);
    fxm_mat2 out;
    fxm_mat2_transpose(&out, &c_self);
    return detail::unpack<Mat2>(out);
}
inline Mat2 Mat2::transpose() const { return Mat2::transpose(*this); }
inline float Mat2::det(Mat2 self) {
    auto c_self = detail::pack<fxm_mat2>(self);
    return static_cast<float>(fxm_mat2_det(&c_self));
}
inline float Mat2::det() const { return Mat2::det(*this); }
inline std::optional<Mat2> Mat2::inverse(Mat2 self) {
    auto c_self = detail::pack<fxm_mat2>(self);
    fxm_mat2 out;
    if (!fxm_mat2_inverse(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Mat2>(out);
}
inline std::optional<Mat2> Mat2::inverse() const { return Mat2::inverse(*this); }
inline bool Mat2::eql(Mat2 a, Mat2 b) {
    auto c_a = detail::pack<fxm_mat2>(a);
    auto c_b = detail::pack<fxm_mat2>(b);
    return fxm_mat2_eql(&c_a, &c_b) != 0;
}
inline bool Mat2::eql(Mat2 b) const { return Mat2::eql(*this, b); }
inline bool Mat2::approxEql(Mat2 a, Mat2 b) {
    auto c_a = detail::pack<fxm_mat2>(a);
    auto c_b = detail::pack<fxm_mat2>(b);
    return fxm_mat2_approx_eql(&c_a, &c_b) != 0;
}
inline bool Mat2::approxEql(Mat2 b) const { return Mat2::approxEql(*this, b); }
inline Mat3 Mat3::fromCols(Vec3 c0, Vec3 c1, Vec3 c2) {
    auto c_c0 = detail::pack<fxm_vec3>(c0);
    auto c_c1 = detail::pack<fxm_vec3>(c1);
    auto c_c2 = detail::pack<fxm_vec3>(c2);
    fxm_mat3 out;
    fxm_mat3_from_cols(&out, &c_c0, &c_c1, &c_c2);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Mat3::fromRows(Vec3 r0, Vec3 r1, Vec3 r2) {
    auto c_r0 = detail::pack<fxm_vec3>(r0);
    auto c_r1 = detail::pack<fxm_vec3>(r1);
    auto c_r2 = detail::pack<fxm_vec3>(r2);
    fxm_mat3 out;
    fxm_mat3_from_rows(&out, &c_r0, &c_r1, &c_r2);
    return detail::unpack<Mat3>(out);
}
inline float Mat3::at(Mat3 self, size_t row_index, size_t col) {
    if (row_index >= 3 || col >= 3)
        throw std::out_of_range("matrix index");
    auto c_self = detail::pack<fxm_mat3>(self);
    return static_cast<float>(fxm_mat3_at(&c_self, row_index, col));
}
inline float Mat3::at(size_t row_index, size_t col) const {
    return Mat3::at(*this, row_index, col);
}
inline Vec3 Mat3::row(Mat3 self, size_t i) {
    if (i >= 3)
        throw std::out_of_range("matrix index");
    auto c_self = detail::pack<fxm_mat3>(self);
    fxm_vec3 out;
    fxm_mat3_row(&out, &c_self, i);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Mat3::row(size_t i) const { return Mat3::row(*this, i); }
inline Mat3 Mat3::fromScale(Vec3 s) {
    auto c_s = detail::pack<fxm_vec3>(s);
    fxm_mat3 out;
    fxm_mat3_from_scale(&out, &c_s);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Mat3::fromQuat(Quat q) {
    auto c_q = detail::pack<fxm_quat>(q);
    fxm_mat3 out;
    fxm_mat3_from_quat(&out, &c_q);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Mat3::fromAxisAngle(Vec3 axis, float radians) {
    auto c_axis = detail::pack<fxm_vec3>(axis);
    fxm_mat3 out;
    fxm_mat3_from_axis_angle(&out, &c_axis, radians);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Mat3::mul(Mat3 a, Mat3 b) {
    auto c_a = detail::pack<fxm_mat3>(a);
    auto c_b = detail::pack<fxm_mat3>(b);
    fxm_mat3 out;
    fxm_mat3_mul(&out, &c_a, &c_b);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Mat3::mul(Mat3 b) const { return Mat3::mul(*this, b); }
inline Vec3 Mat3::mulVec3(Mat3 self, Vec3 v) {
    auto c_self = detail::pack<fxm_mat3>(self);
    auto c_v = detail::pack<fxm_vec3>(v);
    fxm_vec3 out;
    fxm_mat3_mul_vec3(&out, &c_self, &c_v);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Mat3::mulVec3(Vec3 v) const { return Mat3::mulVec3(*this, v); }
inline Mat3 Mat3::scale(Mat3 self, float s) {
    auto c_self = detail::pack<fxm_mat3>(self);
    fxm_mat3 out;
    fxm_mat3_scale(&out, &c_self, s);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Mat3::scale(float s) const { return Mat3::scale(*this, s); }
inline Mat3 Mat3::transpose(Mat3 self) {
    auto c_self = detail::pack<fxm_mat3>(self);
    fxm_mat3 out;
    fxm_mat3_transpose(&out, &c_self);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Mat3::transpose() const { return Mat3::transpose(*this); }
inline float Mat3::det(Mat3 self) {
    auto c_self = detail::pack<fxm_mat3>(self);
    return static_cast<float>(fxm_mat3_det(&c_self));
}
inline float Mat3::det() const { return Mat3::det(*this); }
inline std::optional<Mat3> Mat3::inverse(Mat3 self) {
    auto c_self = detail::pack<fxm_mat3>(self);
    fxm_mat3 out;
    if (!fxm_mat3_inverse(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Mat3>(out);
}
inline std::optional<Mat3> Mat3::inverse() const { return Mat3::inverse(*this); }
inline std::optional<Mat3> Mat3::normalMatrix(Mat3 self) {
    auto c_self = detail::pack<fxm_mat3>(self);
    fxm_mat3 out;
    if (!fxm_mat3_normal_matrix(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Mat3>(out);
}
inline std::optional<Mat3> Mat3::normalMatrix() const { return Mat3::normalMatrix(*this); }
inline Mat4 Mat3::mat4(Mat3 self) {
    auto c_self = detail::pack<fxm_mat3>(self);
    fxm_mat4 out;
    fxm_mat3_mat4(&out, &c_self);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat3::mat4() const { return Mat3::mat4(*this); }
inline bool Mat3::eql(Mat3 a, Mat3 b) {
    auto c_a = detail::pack<fxm_mat3>(a);
    auto c_b = detail::pack<fxm_mat3>(b);
    return fxm_mat3_eql(&c_a, &c_b) != 0;
}
inline bool Mat3::eql(Mat3 b) const { return Mat3::eql(*this, b); }
inline bool Mat3::approxEql(Mat3 a, Mat3 b) {
    auto c_a = detail::pack<fxm_mat3>(a);
    auto c_b = detail::pack<fxm_mat3>(b);
    return fxm_mat3_approx_eql(&c_a, &c_b) != 0;
}
inline bool Mat3::approxEql(Mat3 b) const { return Mat3::approxEql(*this, b); }
inline Mat4 Mat4::fromCols(Vec4 c0, Vec4 c1, Vec4 c2, Vec4 c3) {
    auto c_c0 = detail::pack<fxm_vec4>(c0);
    auto c_c1 = detail::pack<fxm_vec4>(c1);
    auto c_c2 = detail::pack<fxm_vec4>(c2);
    auto c_c3 = detail::pack<fxm_vec4>(c3);
    fxm_mat4 out;
    fxm_mat4_from_cols(&out, &c_c0, &c_c1, &c_c2, &c_c3);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::fromRows(Vec4 r0, Vec4 r1, Vec4 r2, Vec4 r3) {
    auto c_r0 = detail::pack<fxm_vec4>(r0);
    auto c_r1 = detail::pack<fxm_vec4>(r1);
    auto c_r2 = detail::pack<fxm_vec4>(r2);
    auto c_r3 = detail::pack<fxm_vec4>(r3);
    fxm_mat4 out;
    fxm_mat4_from_rows(&out, &c_r0, &c_r1, &c_r2, &c_r3);
    return detail::unpack<Mat4>(out);
}
inline float Mat4::at(Mat4 self, size_t row_index, size_t col) {
    if (row_index >= 4 || col >= 4)
        throw std::out_of_range("matrix index");
    auto c_self = detail::pack<fxm_mat4>(self);
    return static_cast<float>(fxm_mat4_at(&c_self, row_index, col));
}
inline float Mat4::at(size_t row_index, size_t col) const {
    return Mat4::at(*this, row_index, col);
}
inline Vec4 Mat4::row(Mat4 self, size_t i) {
    if (i >= 4)
        throw std::out_of_range("matrix index");
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_vec4 out;
    fxm_mat4_row(&out, &c_self, i);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Mat4::row(size_t i) const { return Mat4::row(*this, i); }
inline Mat4 Mat4::fromTranslation(Vec3 t) {
    auto c_t = detail::pack<fxm_vec3>(t);
    fxm_mat4 out;
    fxm_mat4_from_translation(&out, &c_t);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::fromScale(Vec3 s) {
    auto c_s = detail::pack<fxm_vec3>(s);
    fxm_mat4 out;
    fxm_mat4_from_scale(&out, &c_s);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::fromQuat(Quat q) {
    auto c_q = detail::pack<fxm_quat>(q);
    fxm_mat4 out;
    fxm_mat4_from_quat(&out, &c_q);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::fromAxisAngle(Vec3 axis, float radians) {
    auto c_axis = detail::pack<fxm_vec3>(axis);
    fxm_mat4 out;
    fxm_mat4_from_axis_angle(&out, &c_axis, radians);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::fromTrs(Vec3 position, Quat rotation, Vec3 s) {
    auto c_position = detail::pack<fxm_vec3>(position);
    auto c_rotation = detail::pack<fxm_quat>(rotation);
    auto c_s = detail::pack<fxm_vec3>(s);
    fxm_mat4 out;
    fxm_mat4_from_trs(&out, &c_position, &c_rotation, &c_s);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::mul(Mat4 a, Mat4 b) {
    auto c_a = detail::pack<fxm_mat4>(a);
    auto c_b = detail::pack<fxm_mat4>(b);
    fxm_mat4 out;
    fxm_mat4_mul(&out, &c_a, &c_b);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::mul(Mat4 b) const { return Mat4::mul(*this, b); }
inline Vec4 Mat4::mulVec4(Mat4 self, Vec4 v) {
    auto c_self = detail::pack<fxm_mat4>(self);
    auto c_v = detail::pack<fxm_vec4>(v);
    fxm_vec4 out;
    fxm_mat4_mul_vec4(&out, &c_self, &c_v);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Mat4::mulVec4(Vec4 v) const { return Mat4::mulVec4(*this, v); }
inline Vec3 Mat4::mulPoint(Mat4 self, Vec3 v) {
    auto c_self = detail::pack<fxm_mat4>(self);
    auto c_v = detail::pack<fxm_vec3>(v);
    fxm_vec3 out;
    fxm_mat4_mul_point(&out, &c_self, &c_v);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Mat4::mulPoint(Vec3 v) const { return Mat4::mulPoint(*this, v); }
inline Vec3 Mat4::mulDir(Mat4 self, Vec3 v) {
    auto c_self = detail::pack<fxm_mat4>(self);
    auto c_v = detail::pack<fxm_vec3>(v);
    fxm_vec3 out;
    fxm_mat4_mul_dir(&out, &c_self, &c_v);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Mat4::mulDir(Vec3 v) const { return Mat4::mulDir(*this, v); }
inline std::optional<Vec3> Mat4::project(Mat4 self, Vec3 v) {
    auto c_self = detail::pack<fxm_mat4>(self);
    auto c_v = detail::pack<fxm_vec3>(v);
    fxm_vec3 out;
    if (!fxm_mat4_project(&out, &c_self, &c_v))
        return std::nullopt;
    return detail::unpack<Vec3>(out);
}
inline std::optional<Vec3> Mat4::project(Vec3 v) const { return Mat4::project(*this, v); }
inline Mat4 Mat4::scaleBy(Mat4 self, float s) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_mat4 out;
    fxm_mat4_scale_by(&out, &c_self, s);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::scaleBy(float s) const { return Mat4::scaleBy(*this, s); }
inline Mat4 Mat4::add(Mat4 a, Mat4 b) {
    auto c_a = detail::pack<fxm_mat4>(a);
    auto c_b = detail::pack<fxm_mat4>(b);
    fxm_mat4 out;
    fxm_mat4_add(&out, &c_a, &c_b);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::add(Mat4 b) const { return Mat4::add(*this, b); }
inline Mat4 Mat4::transpose(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_mat4 out;
    fxm_mat4_transpose(&out, &c_self);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::transpose() const { return Mat4::transpose(*this); }
inline Mat3 Mat4::mat3(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_mat3 out;
    fxm_mat4_mat3(&out, &c_self);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Mat4::mat3() const { return Mat4::mat3(*this); }
inline Vec3 Mat4::translation(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_vec3 out;
    fxm_mat4_translation(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Mat4::translation() const { return Mat4::translation(*this); }
inline Vec3 Mat4::scaleOf(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_vec3 out;
    fxm_mat4_scale_of(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Mat4::scaleOf() const { return Mat4::scaleOf(*this); }
inline std::optional<Mat3> Mat4::normalMatrix(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_mat3 out;
    if (!fxm_mat4_normal_matrix(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Mat3>(out);
}
inline std::optional<Mat3> Mat4::normalMatrix() const { return Mat4::normalMatrix(*this); }
inline float Mat4::det(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    return static_cast<float>(fxm_mat4_det(&c_self));
}
inline float Mat4::det() const { return Mat4::det(*this); }
inline std::optional<Mat4> Mat4::inverse(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_mat4 out;
    if (!fxm_mat4_inverse(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Mat4>(out);
}
inline std::optional<Mat4> Mat4::inverse() const { return Mat4::inverse(*this); }
inline std::optional<Mat4> Mat4::inverseAffine(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_mat4 out;
    if (!fxm_mat4_inverse_affine(&out, &c_self))
        return std::nullopt;
    return detail::unpack<Mat4>(out);
}
inline std::optional<Mat4> Mat4::inverseAffine() const { return Mat4::inverseAffine(*this); }
inline Mat4 Mat4::inverseRigid(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_mat4 out;
    fxm_mat4_inverse_rigid(&out, &c_self);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Mat4::inverseRigid() const { return Mat4::inverseRigid(*this); }
inline std::array<float, 16> Mat4::array(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    fxm_float16 out;
    fxm_mat4_array(&out, &c_self);
    return detail::unpack<std::array<float, 16>>(out);
}
inline std::array<float, 16> Mat4::array() const { return Mat4::array(*this); }
inline Mat4 Mat4::fromArray(std::span<const float, 16> a) {
    fxm_mat4 out;
    fxm_mat4_from_array(&out, a.data());
    return detail::unpack<Mat4>(out);
}
inline bool Mat4::eql(Mat4 a, Mat4 b) {
    auto c_a = detail::pack<fxm_mat4>(a);
    auto c_b = detail::pack<fxm_mat4>(b);
    return fxm_mat4_eql(&c_a, &c_b) != 0;
}
inline bool Mat4::eql(Mat4 b) const { return Mat4::eql(*this, b); }
inline bool Mat4::approxEql(Mat4 a, Mat4 b) {
    auto c_a = detail::pack<fxm_mat4>(a);
    auto c_b = detail::pack<fxm_mat4>(b);
    return fxm_mat4_approx_eql(&c_a, &c_b) != 0;
}
inline bool Mat4::approxEql(Mat4 b) const { return Mat4::approxEql(*this, b); }
inline bool Mat4::isFinite(Mat4 self) {
    auto c_self = detail::pack<fxm_mat4>(self);
    return fxm_mat4_is_finite(&c_self) != 0;
}
inline bool Mat4::isFinite() const { return Mat4::isFinite(*this); }
inline float Ease::linear(float t) { return static_cast<float>(fxm_ease_linear(t)); }
inline float Ease::quadIn(float t) { return static_cast<float>(fxm_ease_quad_in(t)); }
inline float Ease::quadOut(float t) { return static_cast<float>(fxm_ease_quad_out(t)); }
inline float Ease::quadInOut(float t) { return static_cast<float>(fxm_ease_quad_in_out(t)); }
inline float Ease::cubicIn(float t) { return static_cast<float>(fxm_ease_cubic_in(t)); }
inline float Ease::cubicOut(float t) { return static_cast<float>(fxm_ease_cubic_out(t)); }
inline float Ease::cubicInOut(float t) { return static_cast<float>(fxm_ease_cubic_in_out(t)); }
inline float Ease::quartIn(float t) { return static_cast<float>(fxm_ease_quart_in(t)); }
inline float Ease::quartOut(float t) { return static_cast<float>(fxm_ease_quart_out(t)); }
inline float Ease::quartInOut(float t) { return static_cast<float>(fxm_ease_quart_in_out(t)); }
inline float Ease::quintIn(float t) { return static_cast<float>(fxm_ease_quint_in(t)); }
inline float Ease::quintOut(float t) { return static_cast<float>(fxm_ease_quint_out(t)); }
inline float Ease::quintInOut(float t) { return static_cast<float>(fxm_ease_quint_in_out(t)); }
inline float Ease::sineIn(float t) { return static_cast<float>(fxm_ease_sine_in(t)); }
inline float Ease::sineOut(float t) { return static_cast<float>(fxm_ease_sine_out(t)); }
inline float Ease::sineInOut(float t) { return static_cast<float>(fxm_ease_sine_in_out(t)); }
inline float Ease::expoIn(float t) { return static_cast<float>(fxm_ease_expo_in(t)); }
inline float Ease::expoOut(float t) { return static_cast<float>(fxm_ease_expo_out(t)); }
inline float Ease::expoInOut(float t) { return static_cast<float>(fxm_ease_expo_in_out(t)); }
inline float Ease::circIn(float t) { return static_cast<float>(fxm_ease_circ_in(t)); }
inline float Ease::circOut(float t) { return static_cast<float>(fxm_ease_circ_out(t)); }
inline float Ease::circInOut(float t) { return static_cast<float>(fxm_ease_circ_in_out(t)); }
inline float Ease::backIn(float t) { return static_cast<float>(fxm_ease_back_in(t)); }
inline float Ease::backOut(float t) { return static_cast<float>(fxm_ease_back_out(t)); }
inline float Ease::backInOut(float t) { return static_cast<float>(fxm_ease_back_in_out(t)); }
inline float Ease::elasticIn(float t) { return static_cast<float>(fxm_ease_elastic_in(t)); }
inline float Ease::elasticOut(float t) { return static_cast<float>(fxm_ease_elastic_out(t)); }
inline float Ease::elasticInOut(float t) { return static_cast<float>(fxm_ease_elastic_in_out(t)); }
inline float Ease::bounceOut(float t) { return static_cast<float>(fxm_ease_bounce_out(t)); }
inline float Ease::bounceIn(float t) { return static_cast<float>(fxm_ease_bounce_in(t)); }
inline float Ease::bounceInOut(float t) { return static_cast<float>(fxm_ease_bounce_in_out(t)); }
inline float Ease::apply(EaseKind self, float t) {
    return static_cast<float>(fxm_ease_apply(static_cast<uint32_t>(self), t));
}
inline bool Ease::overshoots(EaseKind self) {
    return fxm_ease_overshoots(static_cast<uint32_t>(self)) != 0;
}
inline bool Ease::isMonotonic(EaseKind self) {
    return fxm_ease_is_monotonic(static_cast<uint32_t>(self)) != 0;
}
inline Aabb Aabb::init(Vec3 min_corner, Vec3 max_corner) {
    auto c_min_corner = detail::pack<fxm_vec3>(min_corner);
    auto c_max_corner = detail::pack<fxm_vec3>(max_corner);
    fxm_aabb out;
    fxm_aabb_init(&out, &c_min_corner, &c_max_corner);
    return detail::unpack<Aabb>(out);
}
inline Aabb Aabb::fromCenterExtents(Vec3 centre, Vec3 half_size) {
    auto c_centre = detail::pack<fxm_vec3>(centre);
    auto c_half_size = detail::pack<fxm_vec3>(half_size);
    fxm_aabb out;
    fxm_aabb_from_center_extents(&out, &c_centre, &c_half_size);
    return detail::unpack<Aabb>(out);
}
inline Aabb Aabb::fromPoints(std::span<const Vec3> points) {
    fxm_aabb out;
    fxm_aabb_from_points(&out, points.data(), points.size());
    return detail::unpack<Aabb>(out);
}
inline Vec3 Aabb::center(Aabb self) {
    auto c_self = detail::pack<fxm_aabb>(self);
    fxm_vec3 out;
    fxm_aabb_center(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Aabb::center() const { return Aabb::center(*this); }
inline Vec3 Aabb::extents(Aabb self) {
    auto c_self = detail::pack<fxm_aabb>(self);
    fxm_vec3 out;
    fxm_aabb_extents(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Aabb::extents() const { return Aabb::extents(*this); }
inline Vec3 Aabb::size(Aabb self) {
    auto c_self = detail::pack<fxm_aabb>(self);
    fxm_vec3 out;
    fxm_aabb_size(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Aabb::size() const { return Aabb::size(*this); }
inline bool Aabb::isEmpty(Aabb self) {
    auto c_self = detail::pack<fxm_aabb>(self);
    return fxm_aabb_is_empty(&c_self) != 0;
}
inline bool Aabb::isEmpty() const { return Aabb::isEmpty(*this); }
inline float Aabb::volume(Aabb self) {
    auto c_self = detail::pack<fxm_aabb>(self);
    return static_cast<float>(fxm_aabb_volume(&c_self));
}
inline float Aabb::volume() const { return Aabb::volume(*this); }
inline float Aabb::surfaceArea(Aabb self) {
    auto c_self = detail::pack<fxm_aabb>(self);
    return static_cast<float>(fxm_aabb_surface_area(&c_self));
}
inline float Aabb::surfaceArea() const { return Aabb::surfaceArea(*this); }
inline std::array<Vec3, 8> Aabb::corners(Aabb self) {
    auto c_self = detail::pack<fxm_aabb>(self);
    fxm_corners out;
    fxm_aabb_corners(&out, &c_self);
    return detail::unpack<std::array<Vec3, 8>>(out);
}
inline std::array<Vec3, 8> Aabb::corners() const { return Aabb::corners(*this); }
inline bool Aabb::contains(Aabb self, Vec3 p) {
    auto c_self = detail::pack<fxm_aabb>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return fxm_aabb_contains(&c_self, &c_p) != 0;
}
inline bool Aabb::contains(Vec3 p) const { return Aabb::contains(*this, p); }
inline bool Aabb::containsAabb(Aabb self, Aabb other) {
    auto c_self = detail::pack<fxm_aabb>(self);
    auto c_other = detail::pack<fxm_aabb>(other);
    return fxm_aabb_contains_aabb(&c_self, &c_other) != 0;
}
inline bool Aabb::containsAabb(Aabb other) const { return Aabb::containsAabb(*this, other); }
inline bool Aabb::intersects(Aabb a, Aabb b) {
    auto c_a = detail::pack<fxm_aabb>(a);
    auto c_b = detail::pack<fxm_aabb>(b);
    return fxm_aabb_intersects(&c_a, &c_b) != 0;
}
inline bool Aabb::intersects(Aabb b) const { return Aabb::intersects(*this, b); }
inline Aabb Aabb::expand(Aabb self, Vec3 p) {
    auto c_self = detail::pack<fxm_aabb>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    fxm_aabb out;
    fxm_aabb_expand(&out, &c_self, &c_p);
    return detail::unpack<Aabb>(out);
}
inline Aabb Aabb::expand(Vec3 p) const { return Aabb::expand(*this, p); }
inline Aabb Aabb::grow(Aabb self, float amount) {
    auto c_self = detail::pack<fxm_aabb>(self);
    fxm_aabb out;
    fxm_aabb_grow(&out, &c_self, amount);
    return detail::unpack<Aabb>(out);
}
inline Aabb Aabb::grow(float amount) const { return Aabb::grow(*this, amount); }
inline Aabb Aabb::unionWith(Aabb a, Aabb b) {
    auto c_a = detail::pack<fxm_aabb>(a);
    auto c_b = detail::pack<fxm_aabb>(b);
    fxm_aabb out;
    fxm_aabb_union_with(&out, &c_a, &c_b);
    return detail::unpack<Aabb>(out);
}
inline Aabb Aabb::unionWith(Aabb b) const { return Aabb::unionWith(*this, b); }
inline Aabb Aabb::intersection(Aabb a, Aabb b) {
    auto c_a = detail::pack<fxm_aabb>(a);
    auto c_b = detail::pack<fxm_aabb>(b);
    fxm_aabb out;
    fxm_aabb_intersection(&out, &c_a, &c_b);
    return detail::unpack<Aabb>(out);
}
inline Aabb Aabb::intersection(Aabb b) const { return Aabb::intersection(*this, b); }
inline Vec3 Aabb::closestPoint(Aabb self, Vec3 p) {
    auto c_self = detail::pack<fxm_aabb>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    fxm_vec3 out;
    fxm_aabb_closest_point(&out, &c_self, &c_p);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Aabb::closestPoint(Vec3 p) const { return Aabb::closestPoint(*this, p); }
inline float Aabb::distance(Aabb self, Vec3 p) {
    auto c_self = detail::pack<fxm_aabb>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return static_cast<float>(fxm_aabb_distance(&c_self, &c_p));
}
inline float Aabb::distance(Vec3 p) const { return Aabb::distance(*this, p); }
inline float Aabb::distanceSq(Aabb self, Vec3 p) {
    auto c_self = detail::pack<fxm_aabb>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return static_cast<float>(fxm_aabb_distance_sq(&c_self, &c_p));
}
inline float Aabb::distanceSq(Vec3 p) const { return Aabb::distanceSq(*this, p); }
inline Aabb Aabb::transformed(Aabb self, Mat4 m) {
    auto c_self = detail::pack<fxm_aabb>(self);
    auto c_m = detail::pack<fxm_mat4>(m);
    fxm_aabb out;
    fxm_aabb_transformed(&out, &c_self, &c_m);
    return detail::unpack<Aabb>(out);
}
inline Aabb Aabb::transformed(Mat4 m) const { return Aabb::transformed(*this, m); }
inline bool Aabb::eql(Aabb a, Aabb b) {
    auto c_a = detail::pack<fxm_aabb>(a);
    auto c_b = detail::pack<fxm_aabb>(b);
    return fxm_aabb_eql(&c_a, &c_b) != 0;
}
inline bool Aabb::eql(Aabb b) const { return Aabb::eql(*this, b); }
inline bool Aabb::approxEql(Aabb a, Aabb b) {
    auto c_a = detail::pack<fxm_aabb>(a);
    auto c_b = detail::pack<fxm_aabb>(b);
    return fxm_aabb_approx_eql(&c_a, &c_b) != 0;
}
inline bool Aabb::approxEql(Aabb b) const { return Aabb::approxEql(*this, b); }
inline Sphere Sphere::init(Vec3 centre, float r) {
    auto c_centre = detail::pack<fxm_vec3>(centre);
    fxm_sphere out;
    fxm_sphere_init(&out, &c_centre, r);
    return detail::unpack<Sphere>(out);
}
inline Sphere Sphere::fromPoints(std::span<const Vec3> points) {
    fxm_sphere out;
    fxm_sphere_from_points(&out, points.data(), points.size());
    return detail::unpack<Sphere>(out);
}
inline Sphere Sphere::fromAabb(Aabb box) {
    auto c_box = detail::pack<fxm_aabb>(box);
    fxm_sphere out;
    fxm_sphere_from_aabb(&out, &c_box);
    return detail::unpack<Sphere>(out);
}
inline Aabb Sphere::aabb(Sphere self) {
    auto c_self = detail::pack<fxm_sphere>(self);
    fxm_aabb out;
    fxm_sphere_aabb(&out, &c_self);
    return detail::unpack<Aabb>(out);
}
inline Aabb Sphere::aabb() const { return Sphere::aabb(*this); }
inline bool Sphere::isEmpty(Sphere self) {
    auto c_self = detail::pack<fxm_sphere>(self);
    return fxm_sphere_is_empty(&c_self) != 0;
}
inline bool Sphere::isEmpty() const { return Sphere::isEmpty(*this); }
inline bool Sphere::contains(Sphere self, Vec3 p) {
    auto c_self = detail::pack<fxm_sphere>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return fxm_sphere_contains(&c_self, &c_p) != 0;
}
inline bool Sphere::contains(Vec3 p) const { return Sphere::contains(*this, p); }
inline bool Sphere::containsSphere(Sphere self, Sphere other) {
    auto c_self = detail::pack<fxm_sphere>(self);
    auto c_other = detail::pack<fxm_sphere>(other);
    return fxm_sphere_contains_sphere(&c_self, &c_other) != 0;
}
inline bool Sphere::containsSphere(Sphere other) const {
    return Sphere::containsSphere(*this, other);
}
inline bool Sphere::intersects(Sphere a, Sphere b) {
    auto c_a = detail::pack<fxm_sphere>(a);
    auto c_b = detail::pack<fxm_sphere>(b);
    return fxm_sphere_intersects(&c_a, &c_b) != 0;
}
inline bool Sphere::intersects(Sphere b) const { return Sphere::intersects(*this, b); }
inline bool Sphere::intersectsAabb(Sphere self, Aabb box) {
    auto c_self = detail::pack<fxm_sphere>(self);
    auto c_box = detail::pack<fxm_aabb>(box);
    return fxm_sphere_intersects_aabb(&c_self, &c_box) != 0;
}
inline bool Sphere::intersectsAabb(Aabb box) const { return Sphere::intersectsAabb(*this, box); }
inline Vec3 Sphere::closestPoint(Sphere self, Vec3 p) {
    auto c_self = detail::pack<fxm_sphere>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    fxm_vec3 out;
    fxm_sphere_closest_point(&out, &c_self, &c_p);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Sphere::closestPoint(Vec3 p) const { return Sphere::closestPoint(*this, p); }
inline float Sphere::distance(Sphere self, Vec3 p) {
    auto c_self = detail::pack<fxm_sphere>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return static_cast<float>(fxm_sphere_distance(&c_self, &c_p));
}
inline float Sphere::distance(Vec3 p) const { return Sphere::distance(*this, p); }
inline Sphere Sphere::transformed(Sphere self, Mat4 m) {
    auto c_self = detail::pack<fxm_sphere>(self);
    auto c_m = detail::pack<fxm_mat4>(m);
    fxm_sphere out;
    fxm_sphere_transformed(&out, &c_self, &c_m);
    return detail::unpack<Sphere>(out);
}
inline Sphere Sphere::transformed(Mat4 m) const { return Sphere::transformed(*this, m); }
inline bool Sphere::eql(Sphere a, Sphere b) {
    auto c_a = detail::pack<fxm_sphere>(a);
    auto c_b = detail::pack<fxm_sphere>(b);
    return fxm_sphere_eql(&c_a, &c_b) != 0;
}
inline bool Sphere::eql(Sphere b) const { return Sphere::eql(*this, b); }
inline bool Sphere::approxEql(Sphere a, Sphere b) {
    auto c_a = detail::pack<fxm_sphere>(a);
    auto c_b = detail::pack<fxm_sphere>(b);
    return fxm_sphere_approx_eql(&c_a, &c_b) != 0;
}
inline bool Sphere::approxEql(Sphere b) const { return Sphere::approxEql(*this, b); }
inline Plane Plane::init(Vec3 unit_normal, float distance_from_origin) {
    auto c_unit_normal = detail::pack<fxm_vec3>(unit_normal);
    fxm_plane out;
    fxm_plane_init(&out, &c_unit_normal, distance_from_origin);
    return detail::unpack<Plane>(out);
}
inline Plane Plane::fromPointNormal(Vec3 point, Vec3 normal) {
    auto c_point = detail::pack<fxm_vec3>(point);
    auto c_normal = detail::pack<fxm_vec3>(normal);
    fxm_plane out;
    fxm_plane_from_point_normal(&out, &c_point, &c_normal);
    return detail::unpack<Plane>(out);
}
inline Plane Plane::fromPoints(Vec3 a, Vec3 b, Vec3 c) {
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    auto c_c = detail::pack<fxm_vec3>(c);
    fxm_plane out;
    fxm_plane_from_points(&out, &c_a, &c_b, &c_c);
    return detail::unpack<Plane>(out);
}
inline Plane Plane::normalized(Plane self) {
    auto c_self = detail::pack<fxm_plane>(self);
    fxm_plane out;
    fxm_plane_normalized(&out, &c_self);
    return detail::unpack<Plane>(out);
}
inline Plane Plane::normalized() const { return Plane::normalized(*this); }
inline float Plane::distance(Plane self, Vec3 p) {
    auto c_self = detail::pack<fxm_plane>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return static_cast<float>(fxm_plane_distance(&c_self, &c_p));
}
inline float Plane::distance(Vec3 p) const { return Plane::distance(*this, p); }
inline PlaneClass Plane::classify(Plane self, Vec3 p, float tolerance) {
    auto c_self = detail::pack<fxm_plane>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return static_cast<PlaneClass>(fxm_plane_classify(&c_self, &c_p, tolerance));
}
inline PlaneClass Plane::classify(Vec3 p, float tolerance) const {
    return Plane::classify(*this, p, tolerance);
}
inline Vec3 Plane::project(Plane self, Vec3 p) {
    auto c_self = detail::pack<fxm_plane>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    fxm_vec3 out;
    fxm_plane_project(&out, &c_self, &c_p);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Plane::project(Vec3 p) const { return Plane::project(*this, p); }
inline Vec3 Plane::reflectPoint(Plane self, Vec3 p) {
    auto c_self = detail::pack<fxm_plane>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    fxm_vec3 out;
    fxm_plane_reflect_point(&out, &c_self, &c_p);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Plane::reflectPoint(Vec3 p) const { return Plane::reflectPoint(*this, p); }
inline Plane Plane::flipped(Plane self) {
    auto c_self = detail::pack<fxm_plane>(self);
    fxm_plane out;
    fxm_plane_flipped(&out, &c_self);
    return detail::unpack<Plane>(out);
}
inline Plane Plane::flipped() const { return Plane::flipped(*this); }
inline bool Plane::approxEql(Plane a, Plane b) {
    auto c_a = detail::pack<fxm_plane>(a);
    auto c_b = detail::pack<fxm_plane>(b);
    return fxm_plane_approx_eql(&c_a, &c_b) != 0;
}
inline bool Plane::approxEql(Plane b) const { return Plane::approxEql(*this, b); }
inline Ray Ray::init(Vec3 origin, Vec3 direction) {
    auto c_origin = detail::pack<fxm_vec3>(origin);
    auto c_direction = detail::pack<fxm_vec3>(direction);
    fxm_ray out;
    fxm_ray_init(&out, &c_origin, &c_direction);
    return detail::unpack<Ray>(out);
}
inline Ray Ray::between(Vec3 from, Vec3 to) {
    auto c_from = detail::pack<fxm_vec3>(from);
    auto c_to = detail::pack<fxm_vec3>(to);
    fxm_ray out;
    fxm_ray_between(&out, &c_from, &c_to);
    return detail::unpack<Ray>(out);
}
inline Vec3 Ray::at(Ray self, float t) {
    auto c_self = detail::pack<fxm_ray>(self);
    fxm_vec3 out;
    fxm_ray_at(&out, &c_self, t);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Ray::at(float t) const { return Ray::at(*this, t); }
inline Vec3 Ray::closestPoint(Ray self, Vec3 p) {
    auto c_self = detail::pack<fxm_ray>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    fxm_vec3 out;
    fxm_ray_closest_point(&out, &c_self, &c_p);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Ray::closestPoint(Vec3 p) const { return Ray::closestPoint(*this, p); }
inline float Ray::distance(Ray self, Vec3 p) {
    auto c_self = detail::pack<fxm_ray>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return static_cast<float>(fxm_ray_distance(&c_self, &c_p));
}
inline float Ray::distance(Vec3 p) const { return Ray::distance(*this, p); }
inline std::optional<float> Ray::intersectPlane(Ray self, Plane plane) {
    auto c_self = detail::pack<fxm_ray>(self);
    auto c_plane = detail::pack<fxm_plane>(plane);
    float out;
    if (!fxm_ray_intersect_plane(&out, &c_self, &c_plane))
        return std::nullopt;
    return out;
}
inline std::optional<float> Ray::intersectPlane(Plane plane) const {
    return Ray::intersectPlane(*this, plane);
}
inline std::optional<float> Ray::intersectSphere(Ray self, Sphere sphere) {
    auto c_self = detail::pack<fxm_ray>(self);
    auto c_sphere = detail::pack<fxm_sphere>(sphere);
    float out;
    if (!fxm_ray_intersect_sphere(&out, &c_self, &c_sphere))
        return std::nullopt;
    return out;
}
inline std::optional<float> Ray::intersectSphere(Sphere sphere) const {
    return Ray::intersectSphere(*this, sphere);
}
inline std::optional<float> Ray::intersectAabb(Ray self, Aabb box) {
    auto c_self = detail::pack<fxm_ray>(self);
    auto c_box = detail::pack<fxm_aabb>(box);
    float out;
    if (!fxm_ray_intersect_aabb(&out, &c_self, &c_box))
        return std::nullopt;
    return out;
}
inline std::optional<float> Ray::intersectAabb(Aabb box) const {
    return Ray::intersectAabb(*this, box);
}
inline std::optional<TriangleHit> Ray::intersectTriangle(Ray self, Vec3 a, Vec3 b, Vec3 c) {
    auto c_self = detail::pack<fxm_ray>(self);
    auto c_a = detail::pack<fxm_vec3>(a);
    auto c_b = detail::pack<fxm_vec3>(b);
    auto c_c = detail::pack<fxm_vec3>(c);
    fxm_triangle_hit out;
    if (!fxm_ray_intersect_triangle(&out, &c_self, &c_a, &c_b, &c_c))
        return std::nullopt;
    return detail::unpack<TriangleHit>(out);
}
inline std::optional<TriangleHit> Ray::intersectTriangle(Vec3 a, Vec3 b, Vec3 c) const {
    return Ray::intersectTriangle(*this, a, b, c);
}
inline std::optional<Ray> Ray::throughPixel(Mat4 inverse_view_proj, Vec2 pixel, float width,
                                            float height, Clip clip) {
    auto c_inverse_view_proj = detail::pack<fxm_mat4>(inverse_view_proj);
    auto c_pixel = detail::pack<fxm_vec2>(pixel);
    auto c_clip = detail::pack<fxm_clip>(clip);
    fxm_ray out;
    if (!fxm_ray_through_pixel(&out, &c_inverse_view_proj, &c_pixel, width, height, &c_clip))
        return std::nullopt;
    return detail::unpack<Ray>(out);
}
inline bool Ray::approxEql(Ray a, Ray b) {
    auto c_a = detail::pack<fxm_ray>(a);
    auto c_b = detail::pack<fxm_ray>(b);
    return fxm_ray_approx_eql(&c_a, &c_b) != 0;
}
inline bool Ray::approxEql(Ray b) const { return Ray::approxEql(*this, b); }
inline Frustum Frustum::fromViewProjection(Mat4 m, Clip clip) {
    auto c_m = detail::pack<fxm_mat4>(m);
    auto c_clip = detail::pack<fxm_clip>(clip);
    fxm_frustum out;
    fxm_frustum_from_view_projection(&out, &c_m, &c_clip);
    return detail::unpack<Frustum>(out);
}
inline Plane Frustum::plane(Frustum self, Side side) {
    auto c_self = detail::pack<fxm_frustum>(self);
    fxm_plane out;
    fxm_frustum_plane(&out, &c_self, static_cast<uint32_t>(side));
    return detail::unpack<Plane>(out);
}
inline Plane Frustum::plane(Side side) const { return Frustum::plane(*this, side); }
inline bool Frustum::containsPoint(Frustum self, Vec3 p) {
    auto c_self = detail::pack<fxm_frustum>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    return fxm_frustum_contains_point(&c_self, &c_p) != 0;
}
inline bool Frustum::containsPoint(Vec3 p) const { return Frustum::containsPoint(*this, p); }
inline Containment Frustum::testSphere(Frustum self, Sphere sphere) {
    auto c_self = detail::pack<fxm_frustum>(self);
    auto c_sphere = detail::pack<fxm_sphere>(sphere);
    return static_cast<Containment>(fxm_frustum_test_sphere(&c_self, &c_sphere));
}
inline Containment Frustum::testSphere(Sphere sphere) const {
    return Frustum::testSphere(*this, sphere);
}
inline Containment Frustum::testAabb(Frustum self, Aabb box) {
    auto c_self = detail::pack<fxm_frustum>(self);
    auto c_box = detail::pack<fxm_aabb>(box);
    return static_cast<Containment>(fxm_frustum_test_aabb(&c_self, &c_box));
}
inline Containment Frustum::testAabb(Aabb box) const { return Frustum::testAabb(*this, box); }
inline bool Frustum::intersectsAabb(Frustum self, Aabb box) {
    auto c_self = detail::pack<fxm_frustum>(self);
    auto c_box = detail::pack<fxm_aabb>(box);
    return fxm_frustum_intersects_aabb(&c_self, &c_box) != 0;
}
inline bool Frustum::intersectsAabb(Aabb box) const { return Frustum::intersectsAabb(*this, box); }
inline bool Frustum::intersectsSphere(Frustum self, Sphere sphere) {
    auto c_self = detail::pack<fxm_frustum>(self);
    auto c_sphere = detail::pack<fxm_sphere>(sphere);
    return fxm_frustum_intersects_sphere(&c_self, &c_sphere) != 0;
}
inline bool Frustum::intersectsSphere(Sphere sphere) const {
    return Frustum::intersectsSphere(*this, sphere);
}
inline Transform Transform::init(Vec3 translation, Quat rotation, Vec3 s) {
    auto c_translation = detail::pack<fxm_vec3>(translation);
    auto c_rotation = detail::pack<fxm_quat>(rotation);
    auto c_s = detail::pack<fxm_vec3>(s);
    fxm_transform out;
    fxm_transform_init(&out, &c_translation, &c_rotation, &c_s);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::fromTranslation(Vec3 t) {
    auto c_t = detail::pack<fxm_vec3>(t);
    fxm_transform out;
    fxm_transform_from_translation(&out, &c_t);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::fromRotation(Quat r) {
    auto c_r = detail::pack<fxm_quat>(r);
    fxm_transform out;
    fxm_transform_from_rotation(&out, &c_r);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::fromScale(Vec3 s) {
    auto c_s = detail::pack<fxm_vec3>(s);
    fxm_transform out;
    fxm_transform_from_scale(&out, &c_s);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::fromUniformScale(float s) {
    fxm_transform out;
    fxm_transform_from_uniform_scale(&out, s);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::fromMat4(Mat4 m) {
    auto c_m = detail::pack<fxm_mat4>(m);
    fxm_transform out;
    fxm_transform_from_mat4(&out, &c_m);
    return detail::unpack<Transform>(out);
}
inline Mat4 Transform::toMat4(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    fxm_mat4 out;
    fxm_transform_to_mat4(&out, &c_self);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Transform::toMat4() const { return Transform::toMat4(*this); }
inline Mat3 Transform::toMat3(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    fxm_mat3 out;
    fxm_transform_to_mat3(&out, &c_self);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Transform::toMat3() const { return Transform::toMat3(*this); }
inline Vec3 Transform::apply(Transform self, Vec3 p) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    fxm_vec3 out;
    fxm_transform_apply(&out, &c_self, &c_p);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Transform::apply(Vec3 p) const { return Transform::apply(*this, p); }
inline Vec3 Transform::applyDir(Transform self, Vec3 d) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_d = detail::pack<fxm_vec3>(d);
    fxm_vec3 out;
    fxm_transform_apply_dir(&out, &c_self, &c_d);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Transform::applyDir(Vec3 d) const { return Transform::applyDir(*this, d); }
inline Vec3 Transform::applyInverse(Transform self, Vec3 p) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_p = detail::pack<fxm_vec3>(p);
    fxm_vec3 out;
    fxm_transform_apply_inverse(&out, &c_self, &c_p);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Transform::applyInverse(Vec3 p) const { return Transform::applyInverse(*this, p); }
inline Transform Transform::mul(Transform a, Transform b) {
    auto c_a = detail::pack<fxm_transform>(a);
    auto c_b = detail::pack<fxm_transform>(b);
    fxm_transform out;
    fxm_transform_mul(&out, &c_a, &c_b);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::mul(Transform b) const { return Transform::mul(*this, b); }
inline Transform Transform::inverse(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    fxm_transform out;
    fxm_transform_inverse(&out, &c_self);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::inverse() const { return Transform::inverse(*this); }
inline Transform Transform::relativeTo(Transform self, Transform parent) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_parent = detail::pack<fxm_transform>(parent);
    fxm_transform out;
    fxm_transform_relative_to(&out, &c_self, &c_parent);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::relativeTo(Transform parent) const {
    return Transform::relativeTo(*this, parent);
}
inline Transform Transform::translated(Transform self, Vec3 delta) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_delta = detail::pack<fxm_vec3>(delta);
    fxm_transform out;
    fxm_transform_translated(&out, &c_self, &c_delta);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::translated(Vec3 delta) const {
    return Transform::translated(*this, delta);
}
inline Transform Transform::movedLocally(Transform self, Vec3 delta) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_delta = detail::pack<fxm_vec3>(delta);
    fxm_transform out;
    fxm_transform_moved_locally(&out, &c_self, &c_delta);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::movedLocally(Vec3 delta) const {
    return Transform::movedLocally(*this, delta);
}
inline Transform Transform::rotated(Transform self, Quat q) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_q = detail::pack<fxm_quat>(q);
    fxm_transform out;
    fxm_transform_rotated(&out, &c_self, &c_q);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::rotated(Quat q) const { return Transform::rotated(*this, q); }
inline Transform Transform::scaledBy(Transform self, Vec3 s) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_s = detail::pack<fxm_vec3>(s);
    fxm_transform out;
    fxm_transform_scaled_by(&out, &c_self, &c_s);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::scaledBy(Vec3 s) const { return Transform::scaledBy(*this, s); }
inline Vec3 Transform::right(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    fxm_vec3 out;
    fxm_transform_right(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Transform::right() const { return Transform::right(*this); }
inline Vec3 Transform::up(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    fxm_vec3 out;
    fxm_transform_up(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Transform::up() const { return Transform::up(*this); }
inline Vec3 Transform::forward(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    fxm_vec3 out;
    fxm_transform_forward(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Transform::forward() const { return Transform::forward(*this); }
inline Vec3 Transform::back(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    fxm_vec3 out;
    fxm_transform_back(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Transform::back() const { return Transform::back(*this); }
inline Transform Transform::facing(Transform self, Vec3 target, Vec3 up_hint) {
    auto c_self = detail::pack<fxm_transform>(self);
    auto c_target = detail::pack<fxm_vec3>(target);
    auto c_up_hint = detail::pack<fxm_vec3>(up_hint);
    fxm_transform out;
    fxm_transform_facing(&out, &c_self, &c_target, &c_up_hint);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::facing(Vec3 target, Vec3 up_hint) const {
    return Transform::facing(*this, target, up_hint);
}
inline Transform Transform::lerp(Transform a, Transform b, float t) {
    auto c_a = detail::pack<fxm_transform>(a);
    auto c_b = detail::pack<fxm_transform>(b);
    fxm_transform out;
    fxm_transform_lerp(&out, &c_a, &c_b, t);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::lerp(Transform b, float t) const {
    return Transform::lerp(*this, b, t);
}
inline Transform Transform::lerpFast(Transform a, Transform b, float t) {
    auto c_a = detail::pack<fxm_transform>(a);
    auto c_b = detail::pack<fxm_transform>(b);
    fxm_transform out;
    fxm_transform_lerp_fast(&out, &c_a, &c_b, t);
    return detail::unpack<Transform>(out);
}
inline Transform Transform::lerpFast(Transform b, float t) const {
    return Transform::lerpFast(*this, b, t);
}
inline bool Transform::eql(Transform a, Transform b) {
    auto c_a = detail::pack<fxm_transform>(a);
    auto c_b = detail::pack<fxm_transform>(b);
    return fxm_transform_eql(&c_a, &c_b) != 0;
}
inline bool Transform::eql(Transform b) const { return Transform::eql(*this, b); }
inline bool Transform::approxEql(Transform a, Transform b) {
    auto c_a = detail::pack<fxm_transform>(a);
    auto c_b = detail::pack<fxm_transform>(b);
    return fxm_transform_approx_eql(&c_a, &c_b) != 0;
}
inline bool Transform::approxEql(Transform b) const { return Transform::approxEql(*this, b); }
inline bool Transform::isFinite(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    return fxm_transform_is_finite(&c_self) != 0;
}
inline bool Transform::isFinite() const { return Transform::isFinite(*this); }
inline bool Transform::hasUniformScale(Transform self) {
    auto c_self = detail::pack<fxm_transform>(self);
    return fxm_transform_has_uniform_scale(&c_self) != 0;
}
inline bool Transform::hasUniformScale() const { return Transform::hasUniformScale(*this); }
inline Quat Quat::init(float x, float y, float z, float w) {
    fxm_quat out;
    fxm_quat_init(&out, x, y, z, w);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::fromAxisAngle(Vec3 rotation_axis, float radians) {
    auto c_rotation_axis = detail::pack<fxm_vec3>(rotation_axis);
    fxm_quat out;
    fxm_quat_from_axis_angle(&out, &c_rotation_axis, radians);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::fromEuler(float pitch, float yaw, float roll) {
    fxm_quat out;
    fxm_quat_from_euler(&out, pitch, yaw, roll);
    return detail::unpack<Quat>(out);
}
inline Euler Quat::toEuler(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_euler out;
    fxm_quat_to_euler(&out, &c_self);
    return detail::unpack<Euler>(out);
}
inline Euler Quat::toEuler() const { return Quat::toEuler(*this); }
inline Quat Quat::fromTo(Vec3 from, Vec3 to) {
    auto c_from = detail::pack<fxm_vec3>(from);
    auto c_to = detail::pack<fxm_vec3>(to);
    fxm_quat out;
    fxm_quat_from_to(&out, &c_from, &c_to);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::fromMat3(Mat3 m) {
    auto c_m = detail::pack<fxm_mat3>(m);
    fxm_quat out;
    fxm_quat_from_mat3(&out, &c_m);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::fromMat4(Mat4 m) {
    auto c_m = detail::pack<fxm_mat4>(m);
    fxm_quat out;
    fxm_quat_from_mat4(&out, &c_m);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::mul(Quat a, Quat b) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    fxm_quat out;
    fxm_quat_mul(&out, &c_a, &c_b);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::mul(Quat b) const { return Quat::mul(*this, b); }
inline Vec3 Quat::rotate(Quat self, Vec3 v) {
    auto c_self = detail::pack<fxm_quat>(self);
    auto c_v = detail::pack<fxm_vec3>(v);
    fxm_vec3 out;
    fxm_quat_rotate(&out, &c_self, &c_v);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Quat::rotate(Vec3 v) const { return Quat::rotate(*this, v); }
inline Vec3 Quat::unrotate(Quat self, Vec3 v) {
    auto c_self = detail::pack<fxm_quat>(self);
    auto c_v = detail::pack<fxm_vec3>(v);
    fxm_vec3 out;
    fxm_quat_unrotate(&out, &c_self, &c_v);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Quat::unrotate(Vec3 v) const { return Quat::unrotate(*this, v); }
inline Quat Quat::conj(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_quat out;
    fxm_quat_conj(&out, &c_self);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::conj() const { return Quat::conj(*this); }
inline Quat Quat::inverse(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_quat out;
    fxm_quat_inverse(&out, &c_self);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::inverse() const { return Quat::inverse(*this); }
inline Quat Quat::delta(Quat from, Quat to) {
    auto c_from = detail::pack<fxm_quat>(from);
    auto c_to = detail::pack<fxm_quat>(to);
    fxm_quat out;
    fxm_quat_delta(&out, &c_from, &c_to);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::delta(Quat to) const { return Quat::delta(*this, to); }
inline float Quat::dot(Quat a, Quat b) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    return static_cast<float>(fxm_quat_dot(&c_a, &c_b));
}
inline float Quat::dot(Quat b) const { return Quat::dot(*this, b); }
inline float Quat::lenSq(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    return static_cast<float>(fxm_quat_len_sq(&c_self));
}
inline float Quat::lenSq() const { return Quat::lenSq(*this); }
inline float Quat::len(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    return static_cast<float>(fxm_quat_len(&c_self));
}
inline float Quat::len() const { return Quat::len(*this); }
inline Quat Quat::norm(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_quat out;
    fxm_quat_norm(&out, &c_self);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::norm() const { return Quat::norm(*this); }
inline Quat Quat::scale(Quat self, float s) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_quat out;
    fxm_quat_scale(&out, &c_self, s);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::scale(float s) const { return Quat::scale(*this, s); }
inline Quat Quat::add(Quat a, Quat b) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    fxm_quat out;
    fxm_quat_add(&out, &c_a, &c_b);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::add(Quat b) const { return Quat::add(*this, b); }
inline Quat Quat::neg(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_quat out;
    fxm_quat_neg(&out, &c_self);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::neg() const { return Quat::neg(*this); }
inline Quat Quat::slerp(Quat a, Quat b, float t) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    fxm_quat out;
    fxm_quat_slerp(&out, &c_a, &c_b, t);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::slerp(Quat b, float t) const { return Quat::slerp(*this, b, t); }
inline Quat Quat::nlerp(Quat a, Quat b, float t) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    fxm_quat out;
    fxm_quat_nlerp(&out, &c_a, &c_b, t);
    return detail::unpack<Quat>(out);
}
inline Quat Quat::nlerp(Quat b, float t) const { return Quat::nlerp(*this, b, t); }
inline float Quat::angle(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    return static_cast<float>(fxm_quat_angle(&c_self));
}
inline float Quat::angle() const { return Quat::angle(*this); }
inline Vec3 Quat::axis(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_vec3 out;
    fxm_quat_axis(&out, &c_self);
    return detail::unpack<Vec3>(out);
}
inline Vec3 Quat::axis() const { return Quat::axis(*this); }
inline float Quat::angleBetween(Quat a, Quat b) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    return static_cast<float>(fxm_quat_angle_between(&c_a, &c_b));
}
inline float Quat::angleBetween(Quat b) const { return Quat::angleBetween(*this, b); }
inline Mat3 Quat::toMat3(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_mat3 out;
    fxm_quat_to_mat3(&out, &c_self);
    return detail::unpack<Mat3>(out);
}
inline Mat3 Quat::toMat3() const { return Quat::toMat3(*this); }
inline Mat4 Quat::toMat4(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_mat4 out;
    fxm_quat_to_mat4(&out, &c_self);
    return detail::unpack<Mat4>(out);
}
inline Mat4 Quat::toMat4() const { return Quat::toMat4(*this); }
inline bool Quat::eql(Quat a, Quat b) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    return fxm_quat_eql(&c_a, &c_b) != 0;
}
inline bool Quat::eql(Quat b) const { return Quat::eql(*this, b); }
inline bool Quat::approxEql(Quat a, Quat b) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    return fxm_quat_approx_eql(&c_a, &c_b) != 0;
}
inline bool Quat::approxEql(Quat b) const { return Quat::approxEql(*this, b); }
inline bool Quat::sameRotation(Quat a, Quat b) {
    auto c_a = detail::pack<fxm_quat>(a);
    auto c_b = detail::pack<fxm_quat>(b);
    return fxm_quat_same_rotation(&c_a, &c_b) != 0;
}
inline bool Quat::sameRotation(Quat b) const { return Quat::sameRotation(*this, b); }
inline bool Quat::isFinite(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    return fxm_quat_is_finite(&c_self) != 0;
}
inline bool Quat::isFinite() const { return Quat::isFinite(*this); }
inline Vec4 Quat::vec4(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_vec4 out;
    fxm_quat_vec4(&out, &c_self);
    return detail::unpack<Vec4>(out);
}
inline Vec4 Quat::vec4() const { return Quat::vec4(*this); }
inline Quat Quat::fromVec4(Vec4 v) {
    auto c_v = detail::pack<fxm_vec4>(v);
    fxm_quat out;
    fxm_quat_from_vec4(&out, &c_v);
    return detail::unpack<Quat>(out);
}
inline std::array<float, 4> Quat::array(Quat self) {
    auto c_self = detail::pack<fxm_quat>(self);
    fxm_float4 out;
    fxm_quat_array(&out, &c_self);
    return detail::unpack<std::array<float, 4>>(out);
}
inline std::array<float, 4> Quat::array() const { return Quat::array(*this); }
inline Quat Quat::fromArray(std::span<const float, 4> a) {
    fxm_quat out;
    fxm_quat_from_array(&out, a.data());
    return detail::unpack<Quat>(out);
}
inline bool operator==(Vec2 a, Vec2 b) { return a.eql(b); }
inline Vec2 operator+(Vec2 a, Vec2 b) { return a.add(b); }
inline Vec2 operator-(Vec2 v) { return v.neg(); }
inline Vec2 operator*(Vec2 a, float s) { return a.scale(s); }
inline Vec2 operator-(Vec2 a, Vec2 b) { return a.sub(b); }
inline bool operator==(Vec3 a, Vec3 b) { return a.eql(b); }
inline Vec3 operator+(Vec3 a, Vec3 b) { return a.add(b); }
inline Vec3 operator-(Vec3 v) { return v.neg(); }
inline Vec3 operator*(Vec3 a, float s) { return a.scale(s); }
inline Vec3 operator-(Vec3 a, Vec3 b) { return a.sub(b); }
inline bool operator==(Vec4 a, Vec4 b) { return a.eql(b); }
inline Vec4 operator+(Vec4 a, Vec4 b) { return a.add(b); }
inline Vec4 operator-(Vec4 v) { return v.neg(); }
inline Vec4 operator*(Vec4 a, float s) { return a.scale(s); }
inline Vec4 operator-(Vec4 a, Vec4 b) { return a.sub(b); }
inline bool operator==(Quat a, Quat b) { return a.eql(b); }
inline Quat operator+(Quat a, Quat b) { return a.add(b); }
inline Quat operator-(Quat v) { return v.neg(); }
inline Quat operator*(Quat a, float s) { return a.scale(s); }
inline Quat operator*(Quat a, Quat b) { return a.mul(b); }
inline bool operator==(Mat2 a, Mat2 b) { return a.eql(b); }
inline Mat2 operator*(Mat2 a, Mat2 b) { return a.mul(b); }
inline bool operator==(Mat3 a, Mat3 b) { return a.eql(b); }
inline Mat3 operator*(Mat3 a, Mat3 b) { return a.mul(b); }
inline bool operator==(Mat4 a, Mat4 b) { return a.eql(b); }
inline Mat4 operator*(Mat4 a, Mat4 b) { return a.mul(b); }
inline float radians(float v) { return Scalar::radians(v); }
inline float degrees(float v) { return Scalar::degrees(v); }
inline Vec2 operator*(float s, Vec2 v) { return v.scale(s); }
inline Vec2 operator/(Vec2 v, float s) { return v.div(Vec2::splat(s)); }
inline Vec2 operator*(Vec2 a, Vec2 b) { return a.mul(b); }
inline Vec2 operator/(Vec2 a, Vec2 b) { return a.div(b); }
inline Vec2 operator*(Mat2 m, Vec2 v) { return m.mulVec2(v); }
inline std::ostream &operator<<(std::ostream &out, Vec2 v) {
    return out << "(" << v.x << ", " << v.y << ")";
}
inline Vec3 operator*(float s, Vec3 v) { return v.scale(s); }
inline Vec3 operator/(Vec3 v, float s) { return v.div(Vec3::splat(s)); }
inline Vec3 operator*(Vec3 a, Vec3 b) { return a.mul(b); }
inline Vec3 operator/(Vec3 a, Vec3 b) { return a.div(b); }
inline Vec3 operator*(Mat3 m, Vec3 v) { return m.mulVec3(v); }
inline std::ostream &operator<<(std::ostream &out, Vec3 v) {
    return out << "(" << v.x << ", " << v.y << ", " << v.z << ")";
}
inline Vec4 operator*(float s, Vec4 v) { return v.scale(s); }
inline Vec4 operator/(Vec4 v, float s) { return v.div(Vec4::splat(s)); }
inline Vec4 operator*(Vec4 a, Vec4 b) { return a.mul(b); }
inline Vec4 operator/(Vec4 a, Vec4 b) { return a.div(b); }
inline Vec4 operator*(Mat4 m, Vec4 v) { return m.mulVec4(v); }
inline std::ostream &operator<<(std::ostream &out, Vec4 v) {
    return out << "(" << v.x << ", " << v.y << ", " << v.z << ", " << v.w << ")";
}
} // namespace fluxion::math
#endif
