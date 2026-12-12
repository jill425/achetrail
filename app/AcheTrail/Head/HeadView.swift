import RealityKit
import SwiftUI

struct HeadView: View {
    @Binding var record: PainRecord
    @Binding var pose: HeadPose
    var regionColors = false
    @State private var poseAtDragStart: HeadPose?
    @State private var poseAtPinchStart: HeadPose?
    @State private var dragIsSpent = false
    @State private var modelFailed = false
    @Environment(\.colorScheme) private var colorScheme

    private var palette: HeadPalette {
        colorScheme == .dark ? .dark : .light
    }

    var body: some View {
        RealityView { content in
            content.camera = .virtual
            let camera = PerspectiveCamera()
            camera.camera.fieldOfViewInDegrees = 28
            camera.position = [0, 0, 0.72]
            content.add(camera)
            let keyLight = DirectionalLight()
            keyLight.light.intensity = 2200
            keyLight.look(at: .zero, from: [-0.6, 0.9, 1.2], relativeTo: nil)
            content.add(keyLight)
            let mesh = await Task.detached { HeadMesh.generate() }.value
            guard let pivot = try? await HeadEntity.make(from: mesh) else {
                modelFailed = true
                return
            }
            HeadEntity.turn(pivot, yaw: pose.yaw, pitch: pose.pitch, zoom: pose.zoom, duration: 0)
            HeadEntity.show(record, zoom: pose.zoom, regionColors: regionColors, palette: palette, on: pivot)
            content.add(pivot)
        } update: { content in
            guard let pivot = content.entities.first(where: { $0.name == HeadEntity.pivotName }) else { return }
            HeadEntity.turn(pivot, yaw: pose.yaw, pitch: pose.pitch, zoom: pose.zoom, duration: pose.turnDuration)
            HeadEntity.show(record, zoom: pose.zoom, regionColors: regionColors, palette: palette, on: pivot)
        } placeholder: {
            ProgressView(Copy.preparingModel).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .gesture(
            SpatialTapGesture(coordinateSpace: .local).targetedToAnyEntity().onEnded { tap in
                guard let hit = tap.hitTest(point: tap.location, in: .local, query: .nearest, mask: .all).first,
                      let head = tap.entity.parent else { return }
                let direction = simd_normalize(head.convert(position: hit.position, from: nil))
                record.tapHead(
                    azimuth: HeadDirection.azimuth(of: direction),
                    elevation: HeadDirection.elevation(of: direction),
                    reachDegrees: PainRecord.reachDegrees / pose.zoom
                )
            }
        )
        .simultaneousGesture(
            DragGesture(minimumDistance: 8)
                .onChanged { drag in
                    guard poseAtPinchStart == nil, !dragIsSpent else { return }
                    let start = poseAtDragStart ?? pose
                    poseAtDragStart = start
                    pose = start.dragged(by: (Float(drag.translation.width), Float(drag.translation.height)))
                }
                .onEnded { _ in
                    poseAtDragStart = nil
                    dragIsSpent = false
                }
        )
        .simultaneousGesture(
            MagnifyGesture()
                .onChanged { pinch in
                    let start = poseAtPinchStart ?? poseAtDragStart ?? pose
                    poseAtPinchStart = start
                    dragIsSpent = poseAtDragStart != nil
                    pose = start.zoomed(by: Float(pinch.magnification))
                }
                .onEnded { _ in poseAtPinchStart = nil }
        )
        .overlay {
            if modelFailed {
                Text(Copy.modelFailed).multilineTextAlignment(.center).padding()
            }
        }
        .accessibilityIdentifier("head")
    }
}
