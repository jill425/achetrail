import simd

enum HeadShape {
    static let lowestY: Float = -16.5
    static let highestY: Float = 9.8
    static let searchRadius: Float = 21

    static let rimY: Float = -15.0
    static let lowestDeepY: Float = -13.0

    static func distance(_ point: SIMD3<Float>, at depth: PainDepth) -> Float {
        switch depth {
        case .surface: distance(point)
        case .deep: deepDistance(point)
        }
    }

    static func deepDistance(_ point: SIMD3<Float>) -> Float {
        var d = ellipsoid(point, center: [0, -0.4, 0.3], radii: [5.4, 7.8, 6.6])
        d = join(d, capsule(point, from: [0, -7, -1.7], to: [0, -26, -3.2], radius: 2.7), 2.0)
        return -join(-d, point.y - lowestDeepY, 1.5)
    }

    static func distance(_ point: SIMD3<Float>) -> Float {
        let mirrored = SIMD3<Float>(abs(point.x), point.y, point.z)
        var d = ellipsoid(point, center: [0, 1.0, -0.8], radii: [7.6, 8.8, 9.6])
        d = join(d, ellipsoid(point, center: [0, -4.2, 2.0], radii: [6.0, 8.1, 7.0]), 3.0)
        d = join(d, capsule(point, from: [0, -6, -1.6], to: [0, -26, -3.2], radius: 4.5), 1.8)
        d = join(d, sphere(mirrored, center: [5.4, -3.2, 4.6], radius: 1.3), 3.5)
        d = join(d, sphere(point, center: [0, -10.7, 6.1], radius: 1.7), 2.0)
        d = join(d, ellipsoid(mirrored, center: [2.9, 0.5, 7.7], radii: [2.4, 0.7, 1.2]), 2.0)
        d = carve(d, sphere(mirrored, center: [3.1, -1.4, 10.0], radius: 1.6), 2.0)
        d = join(d, ellipsoid(mirrored, center: [3.1, -1.5, 7.7], radii: [1.4, 0.75, 1.0]), 1.0)
        d = join(d, capsule(point, from: [0, -1.2, 8.5], to: [0, -4.5, 9.9], radius: 0.75), 1.0)
        d = join(d, sphere(point, center: [0, -4.8, 10.0], radius: 1.1), 0.9)
        d = join(d, sphere(mirrored, center: [1.05, -5.2, 9.1], radius: 0.7), 0.7)
        d = join(d, ellipsoid(mirrored, center: [7.5, -1.8, -0.8], radii: [0.9, 2.8, 1.6]), 0.5)
        return -join(-d, point.y - lowestY, 2.5)
    }

    static func surfacePoint(along direction: SIMD3<Float>, at depth: PainDepth = .surface) -> SIMD3<Float> {
        var outside = searchRadius
        var inside: Float = 0
        var reach = searchRadius
        while reach > 0 {
            let d = distance(direction * reach, at: depth)
            if d < 0 {
                inside = reach
                break
            }
            outside = reach
            reach -= max(d * 0.6, 0.04)
        }
        for _ in 0..<14 {
            let middle = (inside + outside) / 2
            if distance(direction * middle, at: depth) < 0 {
                inside = middle
            } else {
                outside = middle
            }
        }
        return direction * ((inside + outside) / 2)
    }

    static func normal(at point: SIMD3<Float>, depth: PainDepth = .surface) -> SIMD3<Float> {
        let e: Float = 0.06
        let slope = SIMD3<Float>(
            distance(point + [e, 0, 0], at: depth) - distance(point - [e, 0, 0], at: depth),
            distance(point + [0, e, 0], at: depth) - distance(point - [0, e, 0], at: depth),
            distance(point + [0, 0, e], at: depth) - distance(point - [0, 0, e], at: depth)
        )
        return simd_normalize(slope)
    }

    private static func sphere(_ point: SIMD3<Float>, center: SIMD3<Float>, radius: Float) -> Float {
        simd_length(point - center) - radius
    }

    private static func ellipsoid(_ point: SIMD3<Float>, center: SIMD3<Float>, radii: SIMD3<Float>) -> Float {
        let offset = point - center
        let scaled = simd_length(offset / radii)
        let slope = simd_length(offset / (radii * radii))
        if slope < 1e-6 { return -simd_reduce_min(radii) }
        return scaled * (scaled - 1) / slope
    }

    private static func capsule(_ point: SIMD3<Float>, from start: SIMD3<Float>, to end: SIMD3<Float>, radius: Float) -> Float {
        let axis = end - start
        let along = simd_clamp(simd_dot(point - start, axis) / simd_dot(axis, axis), 0, 1)
        return simd_length(point - start - axis * along) - radius
    }

    private static func join(_ a: Float, _ b: Float, _ softness: Float) -> Float {
        let overlap = max(softness - abs(a - b), 0) / softness
        return min(a, b) - overlap * overlap * softness / 4
    }

    private static func carve(_ a: Float, _ b: Float, _ softness: Float) -> Float {
        -join(-a, b, softness)
    }
}
