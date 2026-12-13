import RealityKit
import UIKit

struct HeadPalette {
    let wire: UIColor
    let shell: UIColor
    let shellOpacity: Float
    let deep: UIColor

    static let light = HeadPalette(
        wire: UIColor(red: 0.30, green: 0.36, blue: 0.46, alpha: 1),
        shell: UIColor(red: 1, green: 1, blue: 1, alpha: 1),
        shellOpacity: 0.2,
        deep: UIColor(red: 0.80, green: 0.83, blue: 0.88, alpha: 1)
    )

    static let dark = HeadPalette(
        wire: UIColor(red: 0.66, green: 0.73, blue: 0.84, alpha: 1),
        shell: UIColor(red: 0.55, green: 0.62, blue: 0.75, alpha: 1),
        shellOpacity: 0.1,
        deep: UIColor(red: 0.30, green: 0.35, blue: 0.43, alpha: 1)
    )
}

extension PainDepth {
    var color: UIColor {
        switch self {
        case .surface: UIColor(red: 0.96, green: 0.36, blue: 0.28, alpha: 1)
        case .deep: UIColor(red: 0.74, green: 0.13, blue: 0.20, alpha: 1)
        }
    }
}

extension PainIntensity {
    var markScale: Float {
        switch self {
        case .mild: 1
        case .moderate: 1.3
        case .severe: 1.6
        }
    }
}

struct PulseComponent: Component {
    var restScale: Float
    var seconds: Double

    static let swell: Float = 0.22

    func scale(at time: Double) -> Float {
        let wave = Float(0.5 - 0.5 * cos(2 * Double.pi * time / seconds))
        return restScale * (1 + PulseComponent.swell * wave)
    }
}

final class PulseSystem: System {
    private static let pulsing = EntityQuery(where: .has(PulseComponent.self))
    private var time: Double = 0

    init(scene: Scene) {}

    func update(context: SceneUpdateContext) {
        time += context.deltaTime
        for entity in context.entities(matching: PulseSystem.pulsing, updatingSystemWhen: .rendering) {
            guard let pulse = entity.components[PulseComponent.self] else { continue }
            entity.scale = SIMD3<Float>(repeating: pulse.scale(at: time))
        }
    }
}

@MainActor
enum HeadEntity {
    static let pivotName = "pivot"
    static let restName = "rest"
    static let wireName = "wire"
    static let marksName = "marks"
    static let metersPerUnit: Float = 0.01

    static func name(of spot: PainSpot) -> String {
        "\(spot.depth.rawValue)-\(spot.region.rawValue)"
    }

    static func spot(named name: String) -> PainSpot? {
        let pieces = name.split(separator: "-")
        guard pieces.count == 2,
              let depth = PainDepth(rawValue: String(pieces[0])),
              let region = PainRegion(rawValue: String(pieces[1])) else { return nil }
        return PainSpot(region: region, depth: depth)
    }

    static func make(from mesh: HeadMesh) async throws -> Entity {
        PulseComponent.registerComponent()
        PulseSystem.registerSystem()
        let pivot = Entity()
        pivot.name = pivotName
        let head = Entity()
        head.position.y = -(HeadShape.highestY + HeadShape.lowestY) / 2 * metersPerUnit
        pivot.addChild(head)
        for depth in PainDepth.allCases {
            guard let layer = mesh.layers[depth] else { continue }
            for (region, part) in layer.regions {
                head.addChild(try await model(named: name(of: PainSpot(region: region, depth: depth)), from: part))
            }
            head.addChild(try await model(named: "\(depth.rawValue)-\(restName)", from: layer.rest))
        }
        let wire = ModelEntity(
            mesh: try resource(named: wireName, positions: mesh.wire.positions, normals: mesh.wire.normals, triangles: mesh.wire.triangles),
            materials: [wireMaterial(HeadPalette.light.wire)]
        )
        wire.name = wireName
        head.addChild(wire)
        let marks = Entity()
        marks.name = marksName
        head.addChild(marks)
        shownMarks = nil
        return pivot
    }

    static func show(_ record: PainRecord, zoom: Float, regionColors: Bool, palette: HeadPalette, on pivot: Entity) {
        if let wire = pivot.findEntity(named: wireName) as? ModelEntity {
            wire.model?.materials = [wireMaterial(palette.wire)]
        }
        for depth in PainDepth.allCases {
            for region in PainRegion.allCases {
                guard let part = pivot.findEntity(named: name(of: PainSpot(region: region, depth: depth))) as? ModelEntity else { continue }
                let isSelected = record.areas.contains(region, at: depth)
                part.model?.materials = [material(for: region, at: depth, isSelected: isSelected, regionColors: regionColors, palette: palette)]
            }
            if let rest = pivot.findEntity(named: "\(depth.rawValue)-\(restName)") as? ModelEntity {
                rest.model?.materials = [depth == .surface ? shell(palette.shell, opacity: palette.shellOpacity) : solid(palette.deep)]
            }
        }
        showMarks(record, zoom: zoom, on: pivot)
    }

    private struct ShownMarks: Equatable {
        let points: [PainPoint]
        let focus: PainFocus?
        let zoom: Float
    }

    private static var shownMarks: ShownMarks?
    private static let dotRadius: Float = 0.0052
    private static let entryRadius: Float = 0.0024
    private static let dotMesh = MeshResource.generateSphere(radius: dotRadius)
    private static let entryMesh = MeshResource.generateSphere(radius: entryRadius)
    private static let focusMesh = MeshResource.generateSphere(radius: 0.003)
    private static let glowCoreMesh = MeshResource.generateSphere(radius: 0.011)
    private static let glowMesh = MeshResource.generateSphere(radius: 0.02)

    private static func showMarks(_ record: PainRecord, zoom: Float, on pivot: Entity) {
        let wanted = ShownMarks(points: record.points, focus: record.focus, zoom: zoom)
        guard wanted != shownMarks, let marks = pivot.findEntity(named: marksName) else { return }
        shownMarks = wanted
        for child in Array(marks.children) { child.removeFromParent() }
        for point in record.points {
            let skin = HeadShape.surfacePoint(along: point.direction) * metersPerUnit
            let inside = HeadShape.surfacePoint(along: point.direction, at: .deep) * metersPerUnit
            let isOnSurface = point.depths.contains(.surface)
            let pin = isOnSurface
                ? mark(dotMesh, glow(PainDepth.surface.color, opacity: 1), at: skin)
                : mark(entryMesh, glow(PainDepth.deep.color, opacity: 1), at: skin)
            if record.focus == .point(point.id) {
                let reach = (isOnSurface ? dotRadius : entryRadius) + 0.001
                pin.addChild(mark(focusMesh, glow(.white, opacity: 1), at: point.direction * reach))
            }
            marks.addChild(pin)
            let pulseSeconds = point.pulseSeconds ?? PainPulse.restingSeconds
            show(pin, atRestScale: (isOnSurface ? point.intensity.markScale : 1) / zoom, pulseSeconds: isOnSurface ? pulseSeconds : nil)
            if point.depths.contains(.deep) {
                for blob in [mark(glowCoreMesh, glow(PainDepth.deep.color, opacity: 1), at: inside), mark(glowMesh, glow(PainDepth.deep.color, opacity: 0.35), at: inside)] {
                    marks.addChild(blob)
                    show(blob, atRestScale: point.intensity.markScale, pulseSeconds: pulseSeconds)
                }
                let reach = simd_length(skin - inside)
                let line = mark(MeshResource.generateCylinder(height: reach, radius: 0.0007), glow(PainDepth.deep.color, opacity: 1), at: (skin + inside) / 2)
                line.orientation = simd_quatf(from: [0, 1, 0], to: simd_normalize(skin - inside))
                marks.addChild(line)
            }
        }
    }

    private static func show(_ mark: Entity, atRestScale restScale: Float, pulseSeconds: Double?) {
        mark.scale = SIMD3<Float>(repeating: restScale)
        if let pulseSeconds {
            mark.components.set(PulseComponent(restScale: restScale, seconds: pulseSeconds))
        }
    }

    private static func mark(_ mesh: MeshResource, _ material: UnlitMaterial, at position: SIMD3<Float>) -> ModelEntity {
        let entity = ModelEntity(mesh: mesh, materials: [material])
        entity.position = position
        return entity
    }

    private static func glow(_ color: UIColor, opacity: Float) -> UnlitMaterial {
        var material = UnlitMaterial(color: color)
        if opacity < 1 {
            material.blending = .transparent(opacity: .init(floatLiteral: opacity))
        }
        return material
    }

    static func turn(_ pivot: Entity, yaw: Float, pitch: Float, zoom: Float, duration: Double) {
        let rotation = simd_quatf(angle: pitch, axis: [1, 0, 0]) * simd_quatf(angle: yaw, axis: [0, 1, 0])
        let transform = Transform(scale: SIMD3<Float>(repeating: zoom), rotation: rotation)
        if duration > 0 {
            pivot.move(to: transform, relativeTo: pivot.parent, duration: duration, timingFunction: .easeInOut)
        } else {
            pivot.stopAllAnimations()
            pivot.transform = transform
        }
    }

    private static let selectedShellOpacity: Float = 0.5

    private static func wireMaterial(_ color: UIColor) -> UnlitMaterial {
        var material = UnlitMaterial(color: color)
        material.faceCulling = .none
        return material
    }

    private static func material(for region: PainRegion, at depth: PainDepth, isSelected: Bool, regionColors: Bool, palette: HeadPalette) -> any Material {
        if regionColors {
            return depth == .surface ? shell(mapColor(for: region), opacity: selectedShellOpacity) : solid(mapColor(for: region))
        }
        switch (depth, isSelected) {
        case (.surface, true): return shell(PainDepth.surface.color, opacity: selectedShellOpacity)
        case (.surface, false): return shell(palette.shell, opacity: palette.shellOpacity)
        case (.deep, true): return solid(PainDepth.deep.color)
        case (.deep, false): return solid(palette.deep)
        }
    }

    private static func mapColor(for region: PainRegion) -> UIColor {
        let index = PainRegion.allCases.firstIndex(of: region) ?? 0
        return UIColor(hue: CGFloat(index) / CGFloat(PainRegion.allCases.count), saturation: 0.75, brightness: 0.9, alpha: 1)
    }

    private static func solid(_ color: UIColor) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: color)
        material.roughness = .init(floatLiteral: 0.95)
        material.metallic = .init(floatLiteral: 0)
        return material
    }

    private static func shell(_ color: UIColor, opacity: Float) -> UnlitMaterial {
        var material = UnlitMaterial(color: color)
        material.blending = .transparent(opacity: .init(floatLiteral: opacity))
        return material
    }

    private static func resource(named name: String, positions: [SIMD3<Float>], normals: [SIMD3<Float>], triangles: [UInt32]) throws -> MeshResource {
        var descriptor = MeshDescriptor(name: name)
        descriptor.positions = MeshBuffers.Positions(positions.map { $0 * metersPerUnit })
        descriptor.normals = MeshBuffers.Normals(normals)
        descriptor.primitives = .triangles(triangles)
        return try MeshResource.generate(from: [descriptor])
    }

    private static func model(named name: String, from part: MeshPart) async throws -> ModelEntity {
        let mesh = try resource(named: name, positions: part.positions, normals: part.normals, triangles: part.triangles)
        let entity = ModelEntity(mesh: mesh, materials: [solid(HeadPalette.light.deep)])
        entity.name = name
        if name.hasPrefix(PainDepth.surface.rawValue) {
            entity.components.set(CollisionComponent(shapes: [try await ShapeResource.generateStaticMesh(from: mesh)]))
            entity.components.set(InputTargetComponent())
        }
        return entity
    }
}
