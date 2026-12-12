import simd

struct MeshPart: Sendable {
    var positions: [SIMD3<Float>] = []
    var normals: [SIMD3<Float>] = []
    var triangles: [UInt32] = []
    private var slots: [Int: UInt32] = [:]

    mutating func slot(for vertex: Int, position: SIMD3<Float>, normal: SIMD3<Float>) -> UInt32 {
        if let known = slots[vertex] { return known }
        let new = UInt32(positions.count)
        positions.append(position)
        normals.append(normal)
        slots[vertex] = new
        return new
    }
}

struct LayerMesh: Sendable {
    var regions: [PainRegion: MeshPart] = [:]
    var rest = MeshPart()

    var parts: [MeshPart] { Array(regions.values) + [rest] }

    static func generate(at depth: PainDepth, stepDegrees: Float) -> LayerMesh {
        let columns = Int((360 / stepDegrees).rounded())
        let rows = Int((180 / stepDegrees).rounded())
        var positions: [SIMD3<Float>] = []
        var normals: [SIMD3<Float>] = []
        positions.reserveCapacity((columns + 1) * (rows + 1))
        normals.reserveCapacity((columns + 1) * (rows + 1))
        for row in 0...rows {
            for column in 0...columns {
                let direction = HeadDirection.unit(
                    azimuth: -180 + Float(column) * stepDegrees,
                    elevation: -90 + Float(row) * stepDegrees
                )
                let point = HeadShape.surfacePoint(along: direction, at: depth)
                positions.append(point)
                normals.append(HeadShape.normal(at: point, depth: depth))
            }
        }

        let order = PainRegion.allCases
        var parts = [MeshPart](repeating: MeshPart(), count: order.count + 1)
        for row in 0..<rows {
            for column in 0..<columns {
                let region = PainRegion.at(
                    azimuth: -180 + (Float(column) + 0.5) * stepDegrees,
                    elevation: -90 + (Float(row) + 0.5) * stepDegrees
                )
                let part = region.flatMap(order.firstIndex(of:)) ?? order.count
                let lowerLeft = row * (columns + 1) + column
                let lowerRight = lowerLeft + 1
                let upperLeft = lowerLeft + columns + 1
                let upperRight = upperLeft + 1
                let isBelowTheRim = depth == .surface && (positions[lowerLeft].y < HeadShape.rimY || positions[lowerRight].y < HeadShape.rimY)
                var corners: [Int] = []
                if row > 0 && !isBelowTheRim { corners += [lowerLeft, lowerRight, upperRight] }
                if row < rows - 1 && !isBelowTheRim { corners += [lowerLeft, upperRight, upperLeft] }
                for vertex in corners {
                    let slot = parts[part].slot(for: vertex, position: positions[vertex], normal: normals[vertex])
                    parts[part].triangles.append(slot)
                }
            }
        }

        var mesh = LayerMesh()
        for (index, region) in order.enumerated() {
            mesh.regions[region] = parts[index]
        }
        mesh.rest = parts[order.count]
        return mesh
    }
}

struct HeadMesh: Sendable {
    var layers: [PainDepth: LayerMesh] = [:]
    var wire = WireMesh()

    static func generate(stepDegrees: Float = 1.5) -> HeadMesh {
        var mesh = HeadMesh()
        mesh.layers[.surface] = LayerMesh.generate(at: .surface, stepDegrees: stepDegrees)
        mesh.layers[.deep] = LayerMesh.generate(at: .deep, stepDegrees: stepDegrees * 2)
        mesh.wire = WireMesh.generate()
        return mesh
    }
}
