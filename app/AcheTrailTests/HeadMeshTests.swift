import Testing
import simd
@testable import AcheTrail

struct HeadMeshTests {
    static let mesh = HeadMesh.generate(stepDegrees: 3)
    static let layers = PainDepth.allCases.compactMap { depth in mesh.layers[depth].map { (depth, $0) } }

    @Test func everyRegionHasTrianglesAtEveryDepth() {
        #expect(HeadMeshTests.layers.count == PainDepth.allCases.count)
        for (_, layer) in HeadMeshTests.layers {
            for region in PainRegion.allCases {
                #expect((layer.regions[region]?.triangles.count ?? 0) > 0)
            }
            #expect(layer.rest.triangles.count > 0)
        }
    }

    @Test func everyTriangleOfARegionLiesInThatRegionAtEveryDepth() {
        for (_, layer) in HeadMeshTests.layers {
            for (region, part) in layer.regions {
                for start in stride(from: 0, to: part.triangles.count, by: 3) {
                    let corners = (0..<3).map { part.positions[Int(part.triangles[start + $0])] }
                    let center = (corners[0] + corners[1] + corners[2]) / 3
                    #expect(PainRegion.containing(center) == region)
                }
            }
        }
    }

    @Test func everyTriangleFacesOutward() {
        for (_, layer) in HeadMeshTests.layers {
            for part in layer.parts {
                for start in stride(from: 0, to: part.triangles.count, by: 3) {
                    let corners = (0..<3).map { part.positions[Int(part.triangles[start + $0])] }
                    let facing = simd_cross(corners[1] - corners[0], corners[2] - corners[0])
                    let center = (corners[0] + corners[1] + corners[2]) / 3
                    #expect(simd_dot(facing, center) > 0)
                }
            }
        }
    }

    @Test func everyNormalPointsAwayFromItsLayer() {
        for (depth, layer) in HeadMeshTests.layers {
            for part in layer.parts {
                for (position, normal) in zip(part.positions, part.normals) {
                    #expect(HeadShape.distance(position + normal * 0.3, at: depth) > 0)
                }
            }
        }
    }

    @Test func theDeepLayerLiesAtLeastOneCentimeterUnderTheSurface() {
        for part in HeadMeshTests.mesh.layers[.deep]?.parts ?? [] {
            for position in part.positions {
                #expect(HeadShape.distance(position) < -1)
            }
        }
    }

    @Test func theSurfaceLayerIsOpenBelowTheRim() {
        for part in HeadMeshTests.mesh.layers[.surface]?.parts ?? [] {
            for start in stride(from: 0, to: part.triangles.count, by: 3) {
                let corners = (0..<3).map { part.positions[Int(part.triangles[start + $0])] }
                #expect(corners.map(\.y).max() ?? 0 >= HeadShape.rimY)
            }
        }
    }

    @Test func everyWireLineLiesOnTheSurfaceAndStopsAtTheRim() {
        #expect(HeadMeshTests.mesh.wire.lines.count > 40)
        for line in HeadMeshTests.mesh.wire.lines {
            for point in line {
                #expect(abs(HeadShape.distance(point)) < 0.15)
                #expect(point.y > HeadShape.rimY - 0.05)
            }
        }
    }

    @Test func everyWireVertexStaysNearTheSurface() {
        let wire = HeadMeshTests.mesh.wire
        #expect(wire.triangles.count > 0)
        #expect(wire.triangles.allSatisfy { Int($0) < wire.positions.count })
        for position in wire.positions {
            #expect(abs(HeadShape.distance(position)) < 0.25)
        }
    }

    @Test func theSurfaceIsMirrorSymmetric() {
        let left = HeadShape.surfacePoint(along: HeadDirection.unit(azimuth: 70, elevation: 10))
        let right = HeadShape.surfacePoint(along: HeadDirection.unit(azimuth: -70, elevation: 10))
        #expect(abs(left.x + right.x) < 0.01)
        #expect(abs(left.y - right.y) < 0.01)
    }

    @Test func theFullMeshWithBothLayersAndTheWireIsReadyInUnderTwoSeconds() {
        let clock = ContinuousClock()
        let elapsed = clock.measure { _ = HeadMesh.generate() }
        #expect(elapsed < .seconds(2))
    }
}

struct HeadPoseTests {
    @Test func aDragToTheLeftShowsThePatientsLeftSide() {
        let pose = HeadPose().dragged(by: (width: -150, height: 0))
        let leftSide = simd_quatf(angle: pose.yaw, axis: [0, 1, 0]).act([1, 0, 0])
        #expect(leftSide.z > 0.9)
    }

    @Test func theLeftViewpointTurnsThePatientsLeftSideToTheCamera() {
        let pose = HeadPose.facing(azimuth: HeadViewpoint.left.facing.azimuth, elevation: 0, duration: 0)
        let leftSide = simd_quatf(angle: pose.yaw, axis: [0, 1, 0]).act([1, 0, 0])
        #expect(leftSide.z > 0.99)
    }

    @Test func aDragDownTiltsTheTopOfTheHeadToTheCamera() {
        let pose = HeadPose().dragged(by: (width: 0, height: 100))
        let top = simd_quatf(angle: pose.pitch, axis: [1, 0, 0]).act([0, 1, 0])
        #expect(top.z > 0.5)
    }

    @Test func theTiltStaysInsideItsLimits() {
        #expect(HeadPose().dragged(by: (width: 0, height: 5000)).pitch == HeadPose.pitchRange.upperBound)
        #expect(HeadPose().dragged(by: (width: 0, height: -5000)).pitch == HeadPose.pitchRange.lowerBound)
    }

    @Test func aPinchOutMakesTheHeadLargerUpToTheLimit() {
        #expect(HeadPose().zoomed(by: 1.5).zoom == 1.5)
        #expect(HeadPose().zoomed(by: 9).zoom == HeadPose.zoomRange.upperBound)
        #expect(HeadPose().zoomed(by: 0.3).zoom == 1)
    }

    @Test func aDragKeepsTheZoomAndTurnsLessWhenTheHeadIsLarger() {
        let large = HeadPose().zoomed(by: 2).dragged(by: (width: 100, height: 0))
        let normal = HeadPose().dragged(by: (width: 100, height: 0))
        #expect(large.zoom == 2)
        #expect(abs(large.yaw - normal.yaw / 2) < 0.0001)
    }

    @Test func fullSizeKeepsTheDirection() {
        let pose = HeadPose.facing(azimuth: 90, elevation: 10, zoom: 2, duration: 0).atFullSize(duration: 0)
        #expect(pose.zoom == 1)
        #expect(pose.yaw == HeadPose.facing(azimuth: 90, elevation: 10, duration: 0).yaw)
    }
}
