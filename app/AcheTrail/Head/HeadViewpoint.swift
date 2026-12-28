enum HeadViewpoint: String, CaseIterable, Sendable {
    case front, left, back, right, top

    var facing: (azimuth: Float, elevation: Float) {
        switch self {
        case .front: (0, 0)
        case .left: (90, 0)
        case .back: (180, 0)
        case .right: (-90, 0)
        case .top: (0, 80)
        }
    }
}

struct HeadPose: Equatable, Sendable {
    var yaw: Float = 0
    var pitch: Float = 0
    var zoom: Float = 1
    var turnDuration: Double = 0

    static let pitchRange: ClosedRange<Float> = -0.7...1.45
    static let zoomRange: ClosedRange<Float> = 1...2.6

    var isZoomed: Bool { zoom > 1.02 }

    static func facing(azimuth: Float, elevation: Float, zoom: Float = 1, duration: Double) -> HeadPose {
        HeadPose(yaw: -azimuth * .pi / 180, pitch: elevation * .pi / 180, zoom: zoom, turnDuration: duration)
    }

    static func showing(_ record: PainRecord) -> HeadPose {
        let strongest = record.points.max { $0.intensity.rawValue < $1.intensity.rawValue }
        let region = PainRegion.allCases.first { !record.depths(of: $0).isEmpty }
        let facing: (azimuth: Float, elevation: Float)
        if let strongest {
            facing = (strongest.azimuth, strongest.elevation)
        } else if let region, record.wholeHeadDepths.isEmpty {
            facing = region.facing
        } else {
            facing = HeadViewpoint.front.facing
        }
        var pose = HeadPose.facing(azimuth: facing.azimuth, elevation: facing.elevation, duration: 0)
        pose.pitch = min(max(pose.pitch, pitchRange.lowerBound), pitchRange.upperBound)
        return pose
    }

    func dragged(by translation: (width: Float, height: Float), radiansPerPoint: Float = 0.0105) -> HeadPose {
        let range = HeadPose.pitchRange
        let turn = radiansPerPoint / zoom
        return HeadPose(
            yaw: yaw + translation.width * turn,
            pitch: min(max(pitch + translation.height * turn, range.lowerBound), range.upperBound),
            zoom: zoom,
            turnDuration: 0
        )
    }

    func zoomed(by factor: Float) -> HeadPose {
        let range = HeadPose.zoomRange
        return HeadPose(yaw: yaw, pitch: pitch, zoom: min(max(zoom * factor, range.lowerBound), range.upperBound), turnDuration: 0)
    }

    func atFullSize(duration: Double) -> HeadPose {
        HeadPose(yaw: yaw, pitch: pitch, zoom: 1, turnDuration: duration)
    }
}
