import simd

enum PainRegion: String, CaseIterable, Codable, Sendable {
    case foreheadLeft, foreheadRight
    case orbitLeft, orbitRight
    case templeLeft, templeRight
    case vertex
    case occiputLeft, occiputRight
    case neckLeft, neckRight

    static let vertexFloor: Float = 48
    static let browLine: Float = 6
    static let cheekLine: Float = -18
    static let earTop: Float = 12
    static let nuchalLine: Float = -24
    static let noseBridgeEdge: Float = 6
    static let foreheadEdge: Float = 42
    static let earFront: Float = 84
    static let earBack: Float = 108

    static func at(azimuth: Float, elevation: Float) -> PainRegion? {
        if elevation >= vertexFloor { return .vertex }
        let left = azimuth >= 0
        let turn = abs(azimuth)
        if turn < foreheadEdge {
            if elevation >= browLine { return left ? .foreheadLeft : .foreheadRight }
            if elevation >= cheekLine && turn >= noseBridgeEdge { return left ? .orbitLeft : .orbitRight }
            return nil
        }
        if turn < earFront {
            return elevation >= cheekLine ? (left ? .templeLeft : .templeRight) : nil
        }
        if turn < earBack {
            return elevation >= earTop ? (left ? .templeLeft : .templeRight) : nil
        }
        return elevation >= nuchalLine ? (left ? .occiputLeft : .occiputRight) : (left ? .neckLeft : .neckRight)
    }

    static func containing(_ direction: SIMD3<Float>) -> PainRegion? {
        at(azimuth: HeadDirection.azimuth(of: direction), elevation: HeadDirection.elevation(of: direction))
    }

    var facing: (azimuth: Float, elevation: Float) {
        switch self {
        case .foreheadLeft: (18, 24)
        case .foreheadRight: (-18, 24)
        case .orbitLeft: (20, -6)
        case .orbitRight: (-20, -6)
        case .templeLeft: (70, 12)
        case .templeRight: (-70, 12)
        case .vertex: (0, 80)
        case .occiputLeft: (150, 10)
        case .occiputRight: (-150, 10)
        case .neckLeft: (155, -30)
        case .neckRight: (-155, -30)
        }
    }
}

enum HeadDirection {
    static func unit(azimuth: Float, elevation: Float) -> SIMD3<Float> {
        let turn = azimuth * .pi / 180
        let lift = elevation * .pi / 180
        return [sin(turn) * cos(lift), sin(lift), cos(turn) * cos(lift)]
    }

    static func azimuth(of direction: SIMD3<Float>) -> Float {
        atan2(direction.x, direction.z) * 180 / .pi
    }

    static func elevation(of direction: SIMD3<Float>) -> Float {
        asin(simd_normalize(direction).y) * 180 / .pi
    }
}
