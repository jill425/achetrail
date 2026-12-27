import SwiftUI

enum QualityMotion {
    static func seconds(for quality: PainQuality) -> Double {
        switch quality {
        case .stabbing: 1.8
        case .throbbing: 1
        case .pressing: 4
        case .tightening: 4
        case .burning: 2.4
        case .electric: 2
        }
    }

    static func phase(at time: Double, for quality: PainQuality) -> Double {
        let turns = time / seconds(for: quality)
        return turns - turns.rounded(.down)
    }

    static func swell(_ phase: Double) -> Double {
        0.5 - 0.5 * cos(2 * Double.pi * phase)
    }

    static func strike(_ phase: Double, lasting share: Double) -> Double {
        phase < share ? sin(Double.pi * phase / share) : 0
    }
}

struct QualityPreview: View {
    let quality: PainQuality
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let stillPhase = 0.25

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { timeline in
            let phase = reduceMotion
                ? QualityPreview.stillPhase
                : QualityMotion.phase(at: timeline.date.timeIntervalSinceReferenceDate, for: quality)
            Canvas { context, size in
                draw(phase, in: &context, size: size)
            }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ phase: Double, in context: inout GraphicsContext, size: CGSize) {
        let side = min(size.width, size.height)
        context.translateBy(x: (size.width - side) / 2, y: (size.height - side) / 2)
        context.scaleBy(x: side / 100, y: side / 100)
        let head = Path(ellipseIn: CGRect(x: 18, y: 8, width: 64, height: 84))
        context.stroke(head, with: .color(.secondary), lineWidth: 2)
        switch quality {
        case .stabbing: drawStabbing(phase, in: context)
        case .throbbing: drawThrobbing(phase, in: context)
        case .pressing: drawPressing(phase, in: context)
        case .tightening: drawTightening(phase, in: context)
        case .burning: drawBurning(phase, in: context)
        case .electric: drawElectric(phase, in: context)
        }
    }

    private var surfaceColor: Color { Color(PainDepth.surface.color) }
    private var deepColor: Color { Color(PainDepth.deep.color) }

    private func circle(_ x: Double, _ y: Double, radius: Double) -> Path {
        Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
    }

    private func drawStabbing(_ phase: Double, in context: GraphicsContext) {
        let push = QualityMotion.strike(phase, lasting: 0.35)
        let tip = 84 - 32 * push
        var needle = Path()
        needle.move(to: CGPoint(x: tip, y: 38))
        needle.addLine(to: CGPoint(x: tip + 26, y: 35.5))
        needle.addLine(to: CGPoint(x: tip + 26, y: 40.5))
        needle.closeSubpath()
        context.fill(needle, with: .color(deepColor))
        context.fill(circle(tip, 38, radius: 5 * push), with: .color(surfaceColor.opacity(push)))
    }

    private func drawThrobbing(_ phase: Double, in context: GraphicsContext) {
        let swell = QualityMotion.swell(phase)
        context.fill(circle(62, 38, radius: 12 + 9 * swell), with: .color(surfaceColor.opacity(0.35)))
        context.fill(circle(62, 38, radius: 7 + 4 * swell), with: .color(surfaceColor))
    }

    private func drawPressing(_ phase: Double, in context: GraphicsContext) {
        let push = QualityMotion.swell(phase)
        let block = Path(roundedRect: CGRect(x: 30, y: 2 + 18 * push, width: 40, height: 14), cornerRadius: 6)
        let area = Path(ellipseIn: CGRect(x: 30, y: 24, width: 40, height: 14 + 16 * push))
        context.fill(area, with: .color(deepColor.opacity(0.25 + 0.35 * push)))
        context.fill(block, with: .color(deepColor))
    }

    private func drawTightening(_ phase: Double, in context: GraphicsContext) {
        let pull = QualityMotion.swell(phase)
        let halfWidth = 40 - 9 * pull
        let band = Path(roundedRect: CGRect(x: 50 - halfWidth, y: 30, width: halfWidth * 2, height: 12), cornerRadius: 6)
        context.fill(band, with: .color(surfaceColor.opacity(0.45 + 0.45 * pull)))
    }

    private func drawBurning(_ phase: Double, in context: GraphicsContext) {
        var edge = Path()
        let steps = 36
        for step in 0...steps {
            let angle = 2 * Double.pi * Double(step) / Double(steps)
            let ripple = sin(3 * angle + 2 * Double.pi * phase) + sin(5 * angle - 4 * Double.pi * phase)
            let radius = 19 + 2.5 * ripple
            let corner = CGPoint(x: 52 + radius * cos(angle), y: 38 + radius * sin(angle))
            if step == 0 { edge.move(to: corner) } else { edge.addLine(to: corner) }
        }
        edge.closeSubpath()
        context.fill(edge, with: .color(.orange.opacity(0.55)))
        context.fill(circle(52, 38, radius: 10), with: .color(surfaceColor.opacity(0.7)))
    }

    private func drawElectric(_ phase: Double, in context: GraphicsContext) {
        let corners = [(72.0, 22.0), (60, 30), (66, 38), (50, 44), (56, 54), (38, 62), (42, 72)]
        var bolt = Path()
        bolt.move(to: CGPoint(x: corners[0].0, y: corners[0].1))
        for corner in corners.dropFirst() { bolt.addLine(to: CGPoint(x: corner.0, y: corner.1)) }
        context.stroke(bolt, with: .color(.secondary.opacity(0.35)), lineWidth: 1.5)
        let front = phase / 0.4
        guard front < 1.4 else { return }
        let lit = bolt.trimmedPath(from: max(front - 0.4, 0), to: min(front, 1))
        context.stroke(lit, with: .color(surfaceColor), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
    }
}
