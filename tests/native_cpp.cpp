// SPDX-License-Identifier: BSL-1.0
#include "fluxion_math.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <fstream>
#include <iostream>
#include <iterator>
#include <vector>
using namespace fluxion::math;
static void require(bool ok) {
    if (!ok)
        throw std::runtime_error("math C++ assertion failed");
}
template <class T> static void emit(std::vector<float> &out, T value) {
    if constexpr (std::is_same_v<T, bool> || std::is_enum_v<T> || std::is_floating_point_v<T>)
        out.push_back(static_cast<float>(value));
    else if constexpr (std::is_same_v<T, Clip>) {
        emit(out, value.depth);
        emit(out, value.flip_y);
        emit(out, value.reverse_z);
    } else if constexpr (std::is_same_v<T, TriangleHit>) {
        emit(out, value.t);
        emit(out, value.u);
        emit(out, value.v);
        emit(out, value.front_facing);
    } else {
        auto values = std::bit_cast<std::array<float, sizeof(T) / 4>>(value);
        out.insert(out.end(), values.begin(), values.end());
    }
}
template <class T> static void emit(std::vector<float> &out, std::optional<T> value) {
    emit(out, value.has_value());
    emit(out, value.value_or(T{}));
}
static Vec2 v2(const std::array<float, 32> &input, size_t i) {
    return {input[i % 32], input[(i + 1) % 32]};
}
static Vec3 v3(const std::array<float, 32> &input, size_t i) {
    return {input[i % 32], input[(i + 1) % 32], input[(i + 2) % 32]};
}
static Vec4 v4(const std::array<float, 32> &input, size_t i) {
    return {input[i % 32], input[(i + 1) % 32], input[(i + 2) % 32], input[(i + 3) % 32]};
}
static Quat rotation(const std::array<float, 32> &input, size_t i) {
    return Quat::fromEuler(input[i % 32], input[(i + 1) % 32], input[(i + 2) % 32]);
}
static Mat2 matrix2(const std::array<float, 32> &input, size_t i) {
    auto s = v3(input, i).abs().add(Vec3::splat(0.2f));
    return Mat2::fromAngle(input[i % 32]).mul(Mat2::fromScale(s.xy()));
}
static Mat3 matrix3(const std::array<float, 32> &input, size_t i) {
    auto s = v3(input, i).abs().add(Vec3::splat(0.2f));
    return Mat3::fromQuat(rotation(input, i)).mul(Mat3::fromScale(s));
}
static Mat4 matrix4(const std::array<float, 32> &input, size_t i) {
    auto s = v3(input, i).abs().add(Vec3::splat(0.2f));
    return Mat4::fromTrs(v3(input, i + 4), rotation(input, i), s);
}
static std::vector<float> sample(const std::array<float, 32> &input, uint32_t which) {
    std::vector<float> out;
    out.reserve(1506);
    Clip clip{static_cast<Depth>(which % 2), (which & 2) != 0, (which & 4) != 0};
    Handedness handedness = static_cast<Handedness>((which >> 3) % 2);
    std::array<Vec3, 3> points{v3(input, 0), v3(input, 4), v3(input, 8)};
    emit(out, Vec2::init(input[20], input[21]));
    emit(out, Vec2::splat(input[20]));
    emit(out, Vec2::array(v2(input, 0)));
    emit(out, Vec2::fromArray(std::span<const float, 2>(input.data(), 2)));
    emit(out, Vec2::add(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::sub(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::mul(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::div(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::scale(v2(input, 0), input[21]));
    emit(out, Vec2::neg(v2(input, 0)));
    emit(out, Vec2::mulAdd(v2(input, 0), v2(input, 4), input[22]));
    emit(out, Vec2::dot(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::crossZ(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::perp(v2(input, 0)));
    emit(out, Vec2::lenSq(v2(input, 0)));
    emit(out, Vec2::len(v2(input, 0)));
    emit(out, Vec2::distSq(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::dist(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::norm(v2(input, 0)));
    emit(out, Vec2::tryNorm(v2(input, 0)));
    emit(out, Vec2::clampLen(v2(input, 0), input[21]));
    emit(out, Vec2::min(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::max(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::clamp(v2(input, 0), v2(input, 4), v2(input, 8)));
    emit(out, Vec2::abs(v2(input, 0)));
    emit(out, Vec2::floor(v2(input, 0)));
    emit(out, Vec2::ceil(v2(input, 0)));
    emit(out, Vec2::round(v2(input, 0)));
    emit(out, Vec2::maxComp(v2(input, 0)));
    emit(out, Vec2::minComp(v2(input, 0)));
    emit(out, Vec2::lerp(v2(input, 0), v2(input, 4), input[16]));
    emit(out, Vec2::reflect(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::project(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::reject(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::angleBetween(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::angle(v2(input, 0)));
    emit(out, Vec2::fromAngle(input[20]));
    emit(out, Vec2::rotate(v2(input, 0), input[21]));
    emit(out, Vec2::moveTowards(v2(input, 0), v2(input, 4), input[22]));
    emit(out, Vec2::eql(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::approxEql(v2(input, 0), v2(input, 4)));
    emit(out, Vec2::isFinite(v2(input, 0)));
    emit(out, Vec2::vec3(v2(input, 0), input[21]));
    emit(out, Vec2::vec4(v2(input, 0), input[21], input[22]));
    emit(out, Vec3::init(input[20], input[21], input[22]));
    emit(out, Vec3::splat(input[20]));
    emit(out, Vec3::array(v3(input, 0)));
    emit(out, Vec3::fromArray(std::span<const float, 3>(input.data(), 3)));
    emit(out, Vec3::add(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::sub(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::mul(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::div(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::scale(v3(input, 0), input[21]));
    emit(out, Vec3::neg(v3(input, 0)));
    emit(out, Vec3::mulAdd(v3(input, 0), v3(input, 4), input[22]));
    emit(out, Vec3::dot(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::cross(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::lenSq(v3(input, 0)));
    emit(out, Vec3::len(v3(input, 0)));
    emit(out, Vec3::distSq(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::dist(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::norm(v3(input, 0)));
    emit(out, Vec3::tryNorm(v3(input, 0)));
    emit(out, Vec3::clampLen(v3(input, 0), input[21]));
    emit(out, Vec3::min(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::max(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::clamp(v3(input, 0), v3(input, 4), v3(input, 8)));
    emit(out, Vec3::abs(v3(input, 0)));
    emit(out, Vec3::floor(v3(input, 0)));
    emit(out, Vec3::ceil(v3(input, 0)));
    emit(out, Vec3::round(v3(input, 0)));
    emit(out, Vec3::maxComp(v3(input, 0)));
    emit(out, Vec3::minComp(v3(input, 0)));
    emit(out, Vec3::lerp(v3(input, 0), v3(input, 4), input[16]));
    emit(out, Vec3::reflect(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::project(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::reject(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::angleBetween(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::moveTowards(v3(input, 0), v3(input, 4), input[22]));
    emit(out, Vec3::anyPerp(v3(input, 0)));
    emit(out, Vec3::eql(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::approxEql(v3(input, 0), v3(input, 4)));
    emit(out, Vec3::isFinite(v3(input, 0)));
    emit(out, Vec3::xy(v3(input, 0)));
    emit(out, Vec3::vec4(v3(input, 0), input[21]));
    emit(out, Vec3::point(v3(input, 0)));
    emit(out, Vec3::direction(v3(input, 0)));
    emit(out, Vec4::init(input[20], input[21], input[22], input[23]));
    emit(out, Vec4::splat(input[20]));
    emit(out, Vec4::array(v4(input, 0)));
    emit(out, Vec4::fromArray(std::span<const float, 4>(input.data(), 4)));
    emit(out, Vec4::add(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::sub(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::mul(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::div(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::scale(v4(input, 0), input[21]));
    emit(out, Vec4::neg(v4(input, 0)));
    emit(out, Vec4::mulAdd(v4(input, 0), v4(input, 4), input[22]));
    emit(out, Vec4::dot(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::lenSq(v4(input, 0)));
    emit(out, Vec4::len(v4(input, 0)));
    emit(out, Vec4::distSq(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::dist(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::norm(v4(input, 0)));
    emit(out, Vec4::tryNorm(v4(input, 0)));
    emit(out, Vec4::min(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::max(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::clamp(v4(input, 0), v4(input, 4), v4(input, 8)));
    emit(out, Vec4::abs(v4(input, 0)));
    emit(out, Vec4::floor(v4(input, 0)));
    emit(out, Vec4::ceil(v4(input, 0)));
    emit(out, Vec4::round(v4(input, 0)));
    emit(out, Vec4::maxComp(v4(input, 0)));
    emit(out, Vec4::minComp(v4(input, 0)));
    emit(out, Vec4::lerp(v4(input, 0), v4(input, 4), input[16]));
    emit(out, Vec4::eql(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::approxEql(v4(input, 0), v4(input, 4)));
    emit(out, Vec4::isFinite(v4(input, 0)));
    emit(out, Vec4::xy(v4(input, 0)));
    emit(out, Vec4::xyz(v4(input, 0)));
    emit(out, Vec4::perspectiveDivide(v4(input, 0)));
    emit(out, Vectors::vec2(input[20], input[21]));
    emit(out, Vectors::vec3(input[20], input[21], input[22]));
    emit(out, Vectors::vec4(input[20], input[21], input[22], input[23]));
    emit(out, Scalar::radians(input[20]));
    emit(out, Scalar::degrees(input[20]));
    emit(out, Scalar::turns(input[20]));
    emit(out, Scalar::wrapAngle(input[20]));
    emit(out, Scalar::angleDelta(input[20], input[21]));
    emit(out, Scalar::lerpAngle(input[20], input[21], input[16]));
    emit(out, Scalar::clamp(input[20], input[21], input[22]));
    emit(out, Scalar::saturate(input[20]));
    emit(out, Scalar::lerp(input[20], input[21], input[16]));
    emit(out, Scalar::unlerp(input[20], input[21], input[22]));
    emit(out, Scalar::remap(input[20], input[21], input[22], input[23], input[24]));
    emit(out, Scalar::step(input[20], input[21]));
    emit(out, Scalar::smoothstep(input[20], input[21], input[22]));
    emit(out, Scalar::smootherstep(input[20], input[21], input[22]));
    emit(out, Scalar::moveTowards(input[20], input[21], input[22]));
    emit(out, Scalar::damp(input[20], input[21], std::fabs(input[17]) + 0.2f, 0.016f));
    emit(out, Scalar::approxEql(input[20], input[21], input[22]));
    emit(out, Scalar::approx(input[20], input[21]));
    emit(out, Scalar::sign(input[20]));
    emit(out, Clip::reversed(clip));
    emit(out, Clip::depthRange(clip));
    emit(out, Projection::perspective(Perspective{std::fabs(input[0]) * 0.3f + 0.2f, 1.3f, 0.1f,
                                                  100, clip, handedness}));
    emit(out, Projection::infinitePerspective(InfinitePerspective{std::fabs(input[0]) * 0.3f + 0.2f,
                                                                  1.3f, 0.1f, clip, handedness}));
    emit(out, Projection::frustum(FrustumOptions{-1, 2, -2, 1, 0.1f, 100, clip, handedness}));
    emit(out, Projection::orthographic(Orthographic{-1, 2, -2, 1, 0.1f, 100, clip, handedness}));
    emit(out, Projection::screen(640.0f, 640.0f, clip));
    emit(out, Projection::lookAt(v3(input, 0), v3(input, 4), v3(input, 8), handedness));
    emit(out, Projection::lookTowards(v3(input, 0), v3(input, 4), v3(input, 8), handedness));
    emit(out, Projection::unproject(matrix4(input, 0), v3(input, 4)));
    emit(out, Projection::pixelToNdc(v2(input, 0), 640.0f, 640.0f, clip));
    emit(out, Mat2::fromCols(v2(input, 0), v2(input, 4)));
    emit(out, Mat2::fromRows(v2(input, 0), v2(input, 4)));
    emit(out, Mat2::at(matrix2(input, 0), (which % 2), (which % 2)));
    emit(out, Mat2::row(matrix2(input, 0), (which % 2)));
    emit(out, Mat2::fromAngle(input[20]));
    emit(out, Mat2::fromScale(v2(input, 0)));
    emit(out, Mat2::mul(matrix2(input, 0), matrix2(input, 4)));
    emit(out, Mat2::mulVec2(matrix2(input, 0), v2(input, 4)));
    emit(out, Mat2::scale(matrix2(input, 0), input[21]));
    emit(out, Mat2::transpose(matrix2(input, 0)));
    emit(out, Mat2::det(matrix2(input, 0)));
    emit(out, Mat2::inverse(matrix2(input, 0)));
    emit(out, Mat2::eql(matrix2(input, 0), matrix2(input, 4)));
    emit(out, Mat2::approxEql(matrix2(input, 0), matrix2(input, 4)));
    emit(out, Mat3::fromCols(v3(input, 0), v3(input, 4), v3(input, 8)));
    emit(out, Mat3::fromRows(v3(input, 0), v3(input, 4), v3(input, 8)));
    emit(out, Mat3::at(matrix3(input, 0), (which % 3), (which % 3)));
    emit(out, Mat3::row(matrix3(input, 0), (which % 3)));
    emit(out, Mat3::fromScale(v3(input, 0)));
    emit(out, Mat3::fromQuat(rotation(input, 0)));
    emit(out, Mat3::fromAxisAngle(v3(input, 0), input[21]));
    emit(out, Mat3::mul(matrix3(input, 0), matrix3(input, 4)));
    emit(out, Mat3::mulVec3(matrix3(input, 0), v3(input, 4)));
    emit(out, Mat3::scale(matrix3(input, 0), input[21]));
    emit(out, Mat3::transpose(matrix3(input, 0)));
    emit(out, Mat3::det(matrix3(input, 0)));
    emit(out, Mat3::inverse(matrix3(input, 0)));
    emit(out, Mat3::normalMatrix(matrix3(input, 0)));
    emit(out, Mat3::mat4(matrix3(input, 0)));
    emit(out, Mat3::eql(matrix3(input, 0), matrix3(input, 4)));
    emit(out, Mat3::approxEql(matrix3(input, 0), matrix3(input, 4)));
    emit(out, Mat4::fromCols(v4(input, 0), v4(input, 4), v4(input, 8), v4(input, 12)));
    emit(out, Mat4::fromRows(v4(input, 0), v4(input, 4), v4(input, 8), v4(input, 12)));
    emit(out, Mat4::at(matrix4(input, 0), (which % 4), (which % 4)));
    emit(out, Mat4::row(matrix4(input, 0), (which % 4)));
    emit(out, Mat4::fromTranslation(v3(input, 0)));
    emit(out, Mat4::fromScale(v3(input, 0)));
    emit(out, Mat4::fromQuat(rotation(input, 0)));
    emit(out, Mat4::fromAxisAngle(v3(input, 0), input[21]));
    emit(out, Mat4::fromTrs(v3(input, 0), rotation(input, 4), v3(input, 8)));
    emit(out, Mat4::mul(matrix4(input, 0), matrix4(input, 4)));
    emit(out, Mat4::mulVec4(matrix4(input, 0), v4(input, 4)));
    emit(out, Mat4::mulPoint(matrix4(input, 0), v3(input, 4)));
    emit(out, Mat4::mulDir(matrix4(input, 0), v3(input, 4)));
    emit(out, Mat4::project(matrix4(input, 0), v3(input, 4)));
    emit(out, Mat4::scaleBy(matrix4(input, 0), input[21]));
    emit(out, Mat4::add(matrix4(input, 0), matrix4(input, 4)));
    emit(out, Mat4::transpose(matrix4(input, 0)));
    emit(out, Mat4::mat3(matrix4(input, 0)));
    emit(out, Mat4::translation(matrix4(input, 0)));
    emit(out, Mat4::scaleOf(matrix4(input, 0)));
    emit(out, Mat4::normalMatrix(matrix4(input, 0)));
    emit(out, Mat4::det(matrix4(input, 0)));
    emit(out, Mat4::inverse(matrix4(input, 0)));
    emit(out, Mat4::inverseAffine(matrix4(input, 0)));
    emit(out, Mat4::inverseRigid(matrix4(input, 0)));
    emit(out, Mat4::array(matrix4(input, 0)));
    emit(out, Mat4::fromArray(std::span<const float, 16>(input.data(), 16)));
    emit(out, Mat4::eql(matrix4(input, 0), matrix4(input, 4)));
    emit(out, Mat4::approxEql(matrix4(input, 0), matrix4(input, 4)));
    emit(out, Mat4::isFinite(matrix4(input, 0)));
    emit(out, Ease::linear(input[16]));
    emit(out, Ease::quadIn(input[16]));
    emit(out, Ease::quadOut(input[16]));
    emit(out, Ease::quadInOut(input[16]));
    emit(out, Ease::cubicIn(input[16]));
    emit(out, Ease::cubicOut(input[16]));
    emit(out, Ease::cubicInOut(input[16]));
    emit(out, Ease::quartIn(input[16]));
    emit(out, Ease::quartOut(input[16]));
    emit(out, Ease::quartInOut(input[16]));
    emit(out, Ease::quintIn(input[16]));
    emit(out, Ease::quintOut(input[16]));
    emit(out, Ease::quintInOut(input[16]));
    emit(out, Ease::sineIn(input[16]));
    emit(out, Ease::sineOut(input[16]));
    emit(out, Ease::sineInOut(input[16]));
    emit(out, Ease::expoIn(input[16]));
    emit(out, Ease::expoOut(input[16]));
    emit(out, Ease::expoInOut(input[16]));
    emit(out, Ease::circIn(input[16]));
    emit(out, Ease::circOut(input[16]));
    emit(out, Ease::circInOut(input[16]));
    emit(out, Ease::backIn(input[16]));
    emit(out, Ease::backOut(input[16]));
    emit(out, Ease::backInOut(input[16]));
    emit(out, Ease::elasticIn(input[16]));
    emit(out, Ease::elasticOut(input[16]));
    emit(out, Ease::elasticInOut(input[16]));
    emit(out, Ease::bounceOut(input[16]));
    emit(out, Ease::bounceIn(input[16]));
    emit(out, Ease::bounceInOut(input[16]));
    emit(out, Ease::apply(static_cast<EaseKind>(which % 31), input[16]));
    emit(out, Ease::overshoots(static_cast<EaseKind>(which % 31)));
    emit(out, Ease::isMonotonic(static_cast<EaseKind>(which % 31)));
    emit(out, Aabb::init(v3(input, 0), v3(input, 4)));
    emit(out, Aabb::fromCenterExtents(v3(input, 0), v3(input, 4)));
    emit(out, Aabb::fromPoints(points));
    emit(out, Aabb::center(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                      Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one()))));
    emit(out, Aabb::extents(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one()))));
    emit(out, Aabb::size(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                    Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one()))));
    emit(out, Aabb::isEmpty(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one()))));
    emit(out, Aabb::volume(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                      Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one()))));
    emit(out,
         Aabb::surfaceArea(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                      Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one()))));
    emit(out, Aabb::corners(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one()))));
    emit(out, Aabb::contains(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                        Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                             v3(input, 4)));
    emit(out,
         Aabb::containsAabb(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                            Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out,
         Aabb::intersects(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                     Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                          Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                                     Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out, Aabb::expand(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                      Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                           v3(input, 4)));
    emit(out, Aabb::grow(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                    Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                         input[21]));
    emit(out, Aabb::unionWith(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                         Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                              Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                                         Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out,
         Aabb::intersection(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                            Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out,
         Aabb::closestPoint(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                            v3(input, 4)));
    emit(out, Aabb::distance(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                        Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                             v3(input, 4)));
    emit(out,
         Aabb::distanceSq(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                     Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                          v3(input, 4)));
    emit(out,
         Aabb::transformed(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                      Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                           matrix4(input, 4)));
    emit(out, Aabb::eql(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                   Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                        Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                                   Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out, Aabb::approxEql(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                         Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one())),
                              Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                                         Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out, Sphere::init(v3(input, 0), input[21]));
    emit(out, Sphere::fromPoints(points));
    emit(out,
         Sphere::fromAabb(Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 0))), Vec3::one()),
                                     Vec3::add(Vec3::abs(v3(input, 4)), Vec3::one()))));
    emit(out, Sphere::aabb(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1)));
    emit(out, Sphere::isEmpty(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1)));
    emit(out, Sphere::contains(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1), v3(input, 4)));
    emit(out, Sphere::containsSphere(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1),
                                     Sphere::init(v3(input, 4), std::fabs(input[4]) + 1)));
    emit(out, Sphere::intersects(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1),
                                 Sphere::init(v3(input, 4), std::fabs(input[4]) + 1)));
    emit(out, Sphere::intersectsAabb(
                  Sphere::init(v3(input, 0), std::fabs(input[0]) + 1),
                  Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                             Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out,
         Sphere::closestPoint(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1), v3(input, 4)));
    emit(out, Sphere::distance(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1), v3(input, 4)));
    emit(out, Sphere::transformed(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1),
                                  matrix4(input, 4)));
    emit(out, Sphere::eql(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1),
                          Sphere::init(v3(input, 4), std::fabs(input[4]) + 1)));
    emit(out, Sphere::approxEql(Sphere::init(v3(input, 0), std::fabs(input[0]) + 1),
                                Sphere::init(v3(input, 4), std::fabs(input[4]) + 1)));
    emit(out, Plane::init(v3(input, 0), input[21]));
    emit(out, Plane::fromPointNormal(v3(input, 0), v3(input, 4)));
    emit(out, Plane::fromPoints(v3(input, 0), v3(input, 4), v3(input, 8)));
    emit(out, Plane::normalized(Plane::fromPointNormal(v3(input, 0), v3(input, 4))));
    emit(out, Plane::distance(Plane::fromPointNormal(v3(input, 0), v3(input, 4)), v3(input, 4)));
    emit(out, Plane::classify(Plane::fromPointNormal(v3(input, 0), v3(input, 4)), v3(input, 4),
                              input[22]));
    emit(out, Plane::project(Plane::fromPointNormal(v3(input, 0), v3(input, 4)), v3(input, 4)));
    emit(out,
         Plane::reflectPoint(Plane::fromPointNormal(v3(input, 0), v3(input, 4)), v3(input, 4)));
    emit(out, Plane::flipped(Plane::fromPointNormal(v3(input, 0), v3(input, 4))));
    emit(out, Plane::approxEql(Plane::fromPointNormal(v3(input, 0), v3(input, 4)),
                               Plane::fromPointNormal(v3(input, 4), v3(input, 8))));
    emit(out, Ray::init(v3(input, 0), v3(input, 4)));
    emit(out, Ray::between(v3(input, 0), v3(input, 4)));
    emit(out, Ray::at(Ray::init(v3(input, 0), v3(input, 4)), input[16]));
    emit(out, Ray::closestPoint(Ray::init(v3(input, 0), v3(input, 4)), v3(input, 4)));
    emit(out, Ray::distance(Ray::init(v3(input, 0), v3(input, 4)), v3(input, 4)));
    emit(out, Ray::intersectPlane(Ray::init(v3(input, 0), v3(input, 4)),
                                  Plane::fromPointNormal(v3(input, 4), v3(input, 8))));
    emit(out, Ray::intersectSphere(Ray::init(v3(input, 0), v3(input, 4)),
                                   Sphere::init(v3(input, 4), std::fabs(input[4]) + 1)));
    emit(out,
         Ray::intersectAabb(Ray::init(v3(input, 0), v3(input, 4)),
                            Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                                       Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out, Ray::intersectTriangle(Ray::init(v3(input, 0), v3(input, 4)), v3(input, 4),
                                     v3(input, 8), v3(input, 12)));
    emit(out, Ray::throughPixel(matrix4(input, 0), v2(input, 4), 640.0f, 640.0f, clip));
    emit(out, Ray::approxEql(Ray::init(v3(input, 0), v3(input, 4)),
                             Ray::init(v3(input, 4), v3(input, 8))));
    emit(out, Frustum::fromViewProjection(matrix4(input, 0), clip));
    emit(out, Frustum::plane(Frustum::fromViewProjection(Projection::perspective(Perspective{
                                                             1, 1.3f, 0.1f, 100, clip, handedness}),
                                                         clip),
                             static_cast<Side>(which % 6)));
    emit(out,
         Frustum::containsPoint(
             Frustum::fromViewProjection(
                 Projection::perspective(Perspective{1, 1.3f, 0.1f, 100, clip, handedness}), clip),
             v3(input, 4)));
    emit(out,
         Frustum::testSphere(
             Frustum::fromViewProjection(
                 Projection::perspective(Perspective{1, 1.3f, 0.1f, 100, clip, handedness}), clip),
             Sphere::init(v3(input, 4), std::fabs(input[4]) + 1)));
    emit(out,
         Frustum::testAabb(
             Frustum::fromViewProjection(
                 Projection::perspective(Perspective{1, 1.3f, 0.1f, 100, clip, handedness}), clip),
             Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                        Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out,
         Frustum::intersectsAabb(
             Frustum::fromViewProjection(
                 Projection::perspective(Perspective{1, 1.3f, 0.1f, 100, clip, handedness}), clip),
             Aabb::init(Vec3::sub(Vec3::neg(Vec3::abs(v3(input, 4))), Vec3::one()),
                        Vec3::add(Vec3::abs(v3(input, 8)), Vec3::one()))));
    emit(out,
         Frustum::intersectsSphere(
             Frustum::fromViewProjection(
                 Projection::perspective(Perspective{1, 1.3f, 0.1f, 100, clip, handedness}), clip),
             Sphere::init(v3(input, 4), std::fabs(input[4]) + 1)));
    emit(out, Transform::init(v3(input, 0), rotation(input, 4), v3(input, 8)));
    emit(out, Transform::fromTranslation(v3(input, 0)));
    emit(out, Transform::fromRotation(rotation(input, 0)));
    emit(out, Transform::fromScale(v3(input, 0)));
    emit(out, Transform::fromUniformScale(input[20]));
    emit(out, Transform::fromMat4(matrix4(input, 0)));
    emit(out,
         Transform::toMat4(Transform::init(v3(input, 0), rotation(input, 0),
                                           Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out,
         Transform::toMat3(Transform::init(v3(input, 0), rotation(input, 0),
                                           Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out,
         Transform::apply(Transform::init(v3(input, 0), rotation(input, 0),
                                          Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                          v3(input, 4)));
    emit(out,
         Transform::applyDir(Transform::init(v3(input, 0), rotation(input, 0),
                                             Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                             v3(input, 4)));
    emit(out, Transform::applyInverse(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                  v3(input, 4)));
    emit(out,
         Transform::mul(Transform::init(v3(input, 0), rotation(input, 0),
                                        Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                        Transform::init(v3(input, 4), rotation(input, 4),
                                        Vec3::add(Vec3::abs(v3(input, 8)), Vec3::splat(0.2f)))));
    emit(out, Transform::inverse(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out, Transform::relativeTo(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                  Transform::init(v3(input, 4), rotation(input, 4),
                                  Vec3::add(Vec3::abs(v3(input, 8)), Vec3::splat(0.2f)))));
    emit(out, Transform::translated(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                  v3(input, 4)));
    emit(out, Transform::movedLocally(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                  v3(input, 4)));
    emit(out,
         Transform::rotated(Transform::init(v3(input, 0), rotation(input, 0),
                                            Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                            rotation(input, 4)));
    emit(out,
         Transform::scaledBy(Transform::init(v3(input, 0), rotation(input, 0),
                                             Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                             v3(input, 4)));
    emit(out,
         Transform::right(Transform::init(v3(input, 0), rotation(input, 0),
                                          Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out,
         Transform::up(Transform::init(v3(input, 0), rotation(input, 0),
                                       Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out, Transform::forward(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out,
         Transform::back(Transform::init(v3(input, 0), rotation(input, 0),
                                         Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out,
         Transform::facing(Transform::init(v3(input, 0), rotation(input, 0),
                                           Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                           v3(input, 4), v3(input, 8)));
    emit(out,
         Transform::lerp(Transform::init(v3(input, 0), rotation(input, 0),
                                         Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                         Transform::init(v3(input, 4), rotation(input, 4),
                                         Vec3::add(Vec3::abs(v3(input, 8)), Vec3::splat(0.2f))),
                         input[16]));
    emit(out,
         Transform::lerpFast(Transform::init(v3(input, 0), rotation(input, 0),
                                             Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                             Transform::init(v3(input, 4), rotation(input, 4),
                                             Vec3::add(Vec3::abs(v3(input, 8)), Vec3::splat(0.2f))),
                             input[16]));
    emit(out,
         Transform::eql(Transform::init(v3(input, 0), rotation(input, 0),
                                        Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                        Transform::init(v3(input, 4), rotation(input, 4),
                                        Vec3::add(Vec3::abs(v3(input, 8)), Vec3::splat(0.2f)))));
    emit(out, Transform::approxEql(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f))),
                  Transform::init(v3(input, 4), rotation(input, 4),
                                  Vec3::add(Vec3::abs(v3(input, 8)), Vec3::splat(0.2f)))));
    emit(out, Transform::isFinite(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out, Transform::hasUniformScale(
                  Transform::init(v3(input, 0), rotation(input, 0),
                                  Vec3::add(Vec3::abs(v3(input, 4)), Vec3::splat(0.2f)))));
    emit(out, Quat::init(input[20], input[21], input[22], input[23]));
    emit(out, Quat::fromAxisAngle(v3(input, 0), input[21]));
    emit(out, Quat::fromEuler(input[20], input[21], input[22]));
    emit(out, Quat::toEuler(rotation(input, 0)));
    emit(out, Quat::fromTo(v3(input, 0), v3(input, 4)));
    emit(out, Quat::fromMat3(matrix3(input, 0)));
    emit(out, Quat::fromMat4(matrix4(input, 0)));
    emit(out, Quat::mul(rotation(input, 0), rotation(input, 4)));
    emit(out, Quat::rotate(rotation(input, 0), v3(input, 4)));
    emit(out, Quat::unrotate(rotation(input, 0), v3(input, 4)));
    emit(out, Quat::conj(rotation(input, 0)));
    emit(out, Quat::inverse(rotation(input, 0)));
    emit(out, Quat::delta(rotation(input, 0), rotation(input, 4)));
    emit(out, Quat::dot(rotation(input, 0), rotation(input, 4)));
    emit(out, Quat::lenSq(rotation(input, 0)));
    emit(out, Quat::len(rotation(input, 0)));
    emit(out, Quat::norm(rotation(input, 0)));
    emit(out, Quat::scale(rotation(input, 0), input[21]));
    emit(out, Quat::add(rotation(input, 0), rotation(input, 4)));
    emit(out, Quat::neg(rotation(input, 0)));
    emit(out, Quat::slerp(rotation(input, 0), rotation(input, 4), input[16]));
    emit(out, Quat::nlerp(rotation(input, 0), rotation(input, 4), input[16]));
    emit(out, Quat::angle(rotation(input, 0)));
    emit(out, Quat::axis(rotation(input, 0)));
    emit(out, Quat::angleBetween(rotation(input, 0), rotation(input, 4)));
    emit(out, Quat::toMat3(rotation(input, 0)));
    emit(out, Quat::toMat4(rotation(input, 0)));
    emit(out, Quat::eql(rotation(input, 0), rotation(input, 4)));
    emit(out, Quat::approxEql(rotation(input, 0), rotation(input, 4)));
    emit(out, Quat::sameRotation(rotation(input, 0), rotation(input, 4)));
    emit(out, Quat::isFinite(rotation(input, 0)));
    emit(out, Quat::vec4(rotation(input, 0)));
    emit(out, Quat::fromVec4(v4(input, 0)));
    emit(out, Quat::array(rotation(input, 0)));
    emit(out, Quat::fromArray(std::span<const float, 4>(input.data(), 4)));
    return out;
}
static uint32_t read32(const uint8_t *p) {
    return uint32_t(p[0]) | (uint32_t(p[1]) << 8) | (uint32_t(p[2]) << 16) | (uint32_t(p[3]) << 24);
}
int main() {
    std::ifstream file("tests/fixtures/legacy_math.bin", std::ios::binary);
    require(bool(file));
    std::vector<uint8_t> data((std::istreambuf_iterator<char>(file)), {});
    require(data.size() > 16 && !std::memcmp(data.data(), "FXMT", 4));
    auto cases = read32(data.data() + 4), inputs = read32(data.data() + 8),
         outputs = read32(data.data() + 12);
    require(inputs == 32 && outputs == 1506);
    size_t checks = 0;
    for (uint32_t which = 0; which < cases; which++) {
        const uint8_t *bytes = data.data() + 16 + which * (32 + 1506) * 4;
        std::array<float, 32> input;
        for (size_t i = 0; i < 32; i++)
            input[i] = std::bit_cast<float>(read32(bytes + i * 4));
        auto actual = sample(input, which);
        require(actual.size() == 1506);
        for (size_t i = 0; i < actual.size(); i++) {
            float expected = std::bit_cast<float>(read32(bytes + (32 + i) * 4)), got = actual[i];
            bool ok = std::isnan(expected) ? std::isnan(got)
                      : std::isinf(expected)
                          ? expected == got
                          : std::isfinite(got) && std::fabs(expected - got) <=
                                                      3e-5f * std::max(1.0f, std::fabs(expected));
            if (!ok) {
                std::cerr << "case " << which << ", output " << i << ": " << expected
                          << " != " << got << '\n';
                require(false);
            }
            ++checks;
        }
    }
    require((Vec3::unit_x() + Vec3::unit_y()) == Vec3{1, 1, 0});
    require((Mat4::identity() * Vec4{1, 2, 3, 1}) == Vec4{1, 2, 3, 1});
    auto singular = Mat4::zero().inverse();
    require(!singular);
    auto transform = Transform::init({3, 4, 5}, Quat::fromEuler(0.3f, 0.7f, -0.2f), {2, 3, 4});
    Vec3 point{1, 2, 3};
    require(transform.applyInverse(transform.apply(point)).approxEql(point));
    try {
        Mat4::identity().at(4, 0);
        require(false);
    } catch (const std::out_of_range &) {
    }
    std::cout << "C++ Math: " << checks << " reference values and geometry invariants passed\n";
}
