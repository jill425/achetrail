import simd

struct WireMesh: Sendable {
    var positions: [SIMD3<Float>] = []
    var normals: [SIMD3<Float>] = []
    var triangles: [UInt32] = []
    var lines: [[SIMD3<Float>]] = []

    static let crownElevation: Float = 70

    static func generate(spacingDegrees: Float = 10, sampleDegrees: Float = 2.5, radius: Float = 0.045) -> WireMesh {
        var mesh = WireMesh()
        let meridians = Int((360 / spacingDegrees).rounded())
        for index in 0..<meridians {
            let azimuth = -180 + Float(index) * spacingDegrees
            let top: Float = index % 3 == 0 ? 90 : crownElevation
            let samples = Int(((top + 90) / sampleDegrees).rounded())
            mesh.add(clipped: (0...samples).map { sample in
                surfacePoint(azimuth: azimuth, elevation: -90 + Float(sample) * sampleDegrees)
            }, radius: radius)
        }
        let around = Int((360 / sampleDegrees).rounded())
        var elevation: Float = -80
        while elevation <= 80 {
            mesh.add(clipped: (0...around).map { sample in
                surfacePoint(azimuth: -180 + Float(sample) * sampleDegrees, elevation: elevation)
            }, radius: radius)
            elevation += spacingDegrees
        }
        mesh.add(line: (0...around).map { sample in
            rimPoint(azimuth: -180 + Float(sample) * sampleDegrees)
        }, radius: radius)
        return mesh
    }

    private static func surfacePoint(azimuth: Float, elevation: Float) -> SIMD3<Float> {
        HeadShape.surfacePoint(along: HeadDirection.unit(azimuth: azimuth, elevation: elevation))
    }

    private static func rimPoint(azimuth: Float) -> SIMD3<Float> {
        var below: Float = -90
        var above: Float = -40
        for _ in 0..<16 {
            let middle = (below + above) / 2
            if surfacePoint(azimuth: azimuth, elevation: middle).y < HeadShape.rimY {
                below = middle
            } else {
                above = middle
            }
        }
        return surfacePoint(azimuth: azimuth, elevation: above)
    }

    private mutating func add(clipped line: [SIMD3<Float>], radius: Float) {
        var run: [SIMD3<Float>] = []
        for (index, point) in line.enumerated() {
            let isAbove = point.y >= HeadShape.rimY
            if index > 0 {
                let before = line[index - 1]
                if (before.y >= HeadShape.rimY) != isAbove {
                    run.append(before + (point - before) * ((HeadShape.rimY - before.y) / (point.y - before.y)))
                }
            }
            if isAbove {
                run.append(point)
            } else if run.count > 1 {
                add(line: run, radius: radius)
                run = []
            } else {
                run = []
            }
        }
        if run.count > 1 { add(line: run, radius: radius) }
    }

    private mutating func add(line: [SIMD3<Float>], radius: Float) {
        lines.append(line)
        let first = UInt32(positions.count)
        for (index, point) in line.enumerated() {
            let before = line[max(index - 1, 0)]
            let after = line[min(index + 1, line.count - 1)]
            let along = simd_normalize(after - before)
            let outward = HeadShape.normal(at: point)
            let side = simd_normalize(simd_cross(along, outward))
            let up = simd_cross(side, along)
            for corner in 0..<3 {
                let angle = Float.pi / 2 + Float(corner) * 2 * Float.pi / 3
                let offset = up * cos(angle) + side * sin(angle)
                positions.append(point + offset * radius)
                normals.append(offset)
            }
        }
        for index in 0..<(line.count - 1) {
            let ring = first + UInt32(index) * 3
            for corner in 0..<UInt32(3) {
                let next = (corner + 1) % 3
                triangles += [ring + corner, ring + 3 + corner, ring + next]
                triangles += [ring + next, ring + 3 + corner, ring + 3 + next]
            }
        }
    }
}
