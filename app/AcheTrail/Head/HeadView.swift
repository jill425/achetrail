import RealityKit
import SwiftUI

struct HeadView: View {
    @Binding var record: PainRecord
    @Binding var pose: HeadPose
    var regionColors = false
    @State private var poseAtDragStart: HeadPose?
    @State private var poseAtPinchStart: HeadPose?
    @State private var dragIsSpent = false
    @State private var touch = HeadTouch.none
    @State private var fingerPlace = CGPoint.zero
    @GestureState private var fingerIsOnTheHead = false
    @State private var holding: Task<Void, Never>?
    @State private var recordBeforeTheHold: PainRecord?
    @State private var holdSteps = 0
    @State private var modelFailed = false
    @Environment(\.colorScheme) private var colorScheme

    private var isHeld: Bool {
        if case .held = touch { return true }
        return false
    }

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
            DragGesture(minimumDistance: 0, coordinateSpace: .local).targetedToAnyEntity()
                .onChanged { finger in
                    let isANewTouch = finger.translation == .zero
                    if isANewTouch && finger.startLocation != fingerPlace { endTheTouch() }
                    switch touch {
                    case .none:
                        guard isANewTouch else { return }
                        fingerPlace = finger.startLocation
                        guard let hit = finger.hitTest(point: finger.startLocation, in: .local, query: .nearest, mask: .all).first,
                              let head = finger.entity.parent else {
                            touch = .spent
                            return
                        }
                        let direction = simd_normalize(head.convert(position: hit.position, from: nil))
                        let place = (HeadDirection.azimuth(of: direction), HeadDirection.elevation(of: direction))
                        touch = .down(azimuth: place.0, elevation: place.1)
                        waitForAHold(azimuth: place.0, elevation: place.1)
                    case .down:
                        let moved = hypot(finger.translation.width, finger.translation.height)
                        if moved > HeadTouch.stillPoints { giveUpTheTouch() }
                    case .held, .spent:
                        return
                    }
                }
                .updating($fingerIsOnTheHead) { _, isOnTheHead, _ in isOnTheHead = true }
                .onEnded { _ in
                    if case .down(let azimuth, let elevation) = touch {
                        record.tapHead(azimuth: azimuth, elevation: elevation, reachDegrees: PainRecord.reachDegrees / pose.zoom)
                    }
                    endTheTouch()
                }
        )
        .simultaneousGesture(
            DragGesture(minimumDistance: HeadTouch.stillPoints)
                .onChanged { drag in
                    if case .held = touch { dragIsSpent = true }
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
                    giveUpTheTouch()
                    pose = start.zoomed(by: Float(pinch.magnification))
                }
                .onEnded { _ in
                    poseAtPinchStart = nil
                    endTheTouch()
                }
        )
        .overlay {
            if modelFailed {
                Text(Copy.modelFailed).multilineTextAlignment(.center).padding()
            }
        }
        .overlay {
            if isHeld, let point = record.focusedPoint {
                HoldGlow(intensity: point.intensity, seconds: point.pulseSeconds ?? PainPulse.restingSeconds)
                    .position(fingerPlace)
                    .allowsHitTesting(false)
                    .transition(.scale(scale: 0.08).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.3), value: isHeld)
        .onChange(of: fingerIsOnTheHead) {
            guard !fingerIsOnTheHead else { return }
            endTheTouch()
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: holdSteps)
        .accessibilityIdentifier("head")
    }

    private func waitForAHold(azimuth: Float, elevation: Float) {
        holding?.cancel()
        holding = Task { @MainActor in
            var waited = 0.0
            for intensity in PainIntensity.allCases {
                try? await Task.sleep(for: .seconds(intensity.secondsToHold - waited))
                waited = intensity.secondsToHold
                if Task.isCancelled { return }
                if intensity == .mild {
                    let before = record
                    guard record.holdHead(azimuth: azimuth, elevation: elevation, reachDegrees: PainRecord.reachDegrees / pose.zoom) else {
                        touch = .spent
                        return
                    }
                    recordBeforeTheHold = before
                    touch = .held
                } else {
                    record.setFocusIntensity(intensity)
                }
                holdSteps += 1
            }
        }
    }

    private func endTheTouch() {
        holding?.cancel()
        touch = .none
    }

    private func giveUpTheTouch() {
        holding?.cancel()
        if case .held = touch, let before = recordBeforeTheHold {
            record = before
        }
        if case .none = touch { return }
        touch = .spent
    }
}

enum HeadTouch {
    case none
    case down(azimuth: Float, elevation: Float)
    case held
    case spent

    static let stillPoints: CGFloat = 8
}

struct HoldGlow: View {
    let intensity: PainIntensity
    let seconds: Double

    static let swell = 0.14

    static func side(for intensity: PainIntensity) -> CGFloat {
        90 + 30 * CGFloat(intensity.rawValue)
    }

    static func scale(at time: Double, seconds: Double) -> Double {
        1 + swell * (0.5 - 0.5 * cos(2 * Double.pi * time / seconds))
    }

    var body: some View {
        let fullSide = HoldGlow.side(for: .severe)
        let color = Color(PainDepth.surface.color)
        TimelineView(.animation) { timeline in
            Circle()
                .fill(RadialGradient(
                    stops: [
                        .init(color: color.opacity(0.6), location: 0),
                        .init(color: color.opacity(0.7), location: 0.7),
                        .init(color: color.opacity(0), location: 1)
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: fullSide / 2
                ))
                .frame(width: fullSide, height: fullSide)
                .scaleEffect(HoldGlow.side(for: intensity) / fullSide)
                .animation(.spring(duration: 0.3), value: intensity)
                .scaleEffect(HoldGlow.scale(at: timeline.date.timeIntervalSinceReferenceDate, seconds: seconds))
        }
        .accessibilityIdentifier("hold-glow")
    }
}
