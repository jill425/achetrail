import SwiftUI

struct PainLocationScreen: View {
    @State private var record: PainRecord
    @State private var pose: HeadPose
    @State private var pulseTaps: [Double] = []
    @State private var pulseTapCount = 0
    @State private var details = AttackDetails()
    @State private var diary: DiaryStore
    @State private var sheet: Sheet?
    private let regionColors: Bool

    private enum Sheet: String, Identifiable {
        case pattern, diary
        var id: String { rawValue }
    }

    init(launch: LaunchOptions = LaunchOptions()) {
        _record = State(initialValue: launch.record)
        _pose = State(initialValue: HeadPose.facing(azimuth: launch.facing.azimuth, elevation: launch.facing.elevation, zoom: launch.zoom, duration: 0))
        _diary = State(initialValue: DiaryStore(file: launch.diaryFile))
        regionColors = launch.regionColors
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Text(Copy.painLocationTitle).font(.largeTitle.bold())
                Spacer()
                Button { sheet = .diary } label: {
                    Image(systemName: "book").frame(minWidth: 34, minHeight: 34)
                }
                .accessibilityLabel(Copy.diaryTitle)
                .accessibilityIdentifier("open-diary")
                Button(Copy.next) { sheet = .pattern }
                    .buttonStyle(.borderedProminent)
                    .disabled(record.isEmpty)
                    .accessibilityIdentifier("open-pattern")
            }
            Text(Copy.painLocationHint).font(.subheadline).foregroundStyle(.secondary)
            HeadView(record: $record, pose: $pose, regionColors: regionColors)
                .frame(maxWidth: .infinity)
                .frame(height: 380)
                .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 24))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .overlay(alignment: .topTrailing) {
                    if pose.isZoomed {
                        Button(Copy.resetZoom) { pose = pose.atFullSize(duration: 0.3) }
                            .font(.footnote)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 32)
                            .background(.regularMaterial, in: Capsule())
                            .padding(10)
                            .accessibilityIdentifier("zoom-reset")
                    }
                }
                .overlay(alignment: .bottom) {
                    if let focus = record.focus {
                        FocusBar(title: Copy.title(of: focus, in: record), depths: record.focusDepths, point: record.focusedPoint) { depth in
                            record.toggleFocus(depth)
                        } tapPulse: {
                            pulseTaps.append(Date.timeIntervalSinceReferenceDate)
                            pulseTapCount += 1
                            record.setFocusPulse(seconds: PainPulse.seconds(fromTapsAt: pulseTaps))
                        } remove: {
                            record.removeFocus()
                        }
                        .padding(.bottom, 10)
                    }
                }
                .onChange(of: record.focus) { pulseTaps = [] }
                .sensoryFeedback(.impact(weight: .light), trigger: pulseTapCount)
            HStack(spacing: 8) {
                ForEach(HeadViewpoint.allCases, id: \.self) { viewpoint in
                    Button(Copy.name(viewpoint)) {
                        pose = .facing(azimuth: viewpoint.facing.azimuth, elevation: viewpoint.facing.elevation, zoom: pose.zoom, duration: 0.35)
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("view-\(viewpoint.rawValue)")
                }
            }
            .font(.footnote)
            HStack(alignment: .top) {
                Text(Copy.summary(of: record))
                    .font(.headline)
                    .accessibilityIdentifier("selected")
                Spacer()
                Button(Copy.clear) { startAgain() }
                    .disabled(record.isEmpty)
                    .accessibilityIdentifier("clear")
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                ForEach(PainRegion.allCases, id: \.self) { region in
                    Chip(title: Copy.name(region), depths: record.depths(of: region), isFocused: record.focus == .region(region)) {
                        record.tap(region)
                        pose = .facing(azimuth: region.facing.azimuth, elevation: region.facing.elevation, zoom: pose.zoom, duration: 0.35)
                    }
                    .accessibilityIdentifier("chip-\(region.rawValue)")
                }
                Chip(title: Copy.wholeHead, depths: record.wholeHeadDepths, isFocused: record.focus == .wholeHead) {
                    record.tapWholeHead()
                }
                .accessibilityIdentifier("chip-wholeHead")
            }
            Spacer(minLength: 0)
            Text(Copy.notMedicalAdvice).font(.footnote).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .pattern:
                PainPatternScreen(record: record, details: $details) { startedAt in
                    try diary.add(DiaryEntry(startedAt: startedAt, record: record, details: details))
                    startAgain()
                }
            case .diary:
                DiaryScreen(diary: diary)
            }
        }
    }

    private func startAgain() {
        record.clear()
        details = AttackDetails()
    }
}

struct FocusBar: View {
    let title: String
    let depths: Set<PainDepth>
    let point: PainPoint?
    let toggle: (PainDepth) -> Void
    let tapPulse: () -> Void
    let remove: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityIdentifier("focus-title")
            if let point {
                Text(Copy.name(point.intensity))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("focus-intensity")
            }
            ForEach(PainDepth.allCases, id: \.self) { depth in
                let isOn = depths.contains(depth)
                Button { toggle(depth) } label: {
                    Text(Copy.name(depth))
                        .font(.subheadline)
                        .padding(.horizontal, 10)
                        .frame(minHeight: 34)
                }
                .buttonStyle(.plain)
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .background(isOn ? Color(depth.color) : Color(.tertiarySystemFill), in: Capsule())
                .accessibilityIdentifier("depth-\(depth.rawValue)")
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
            if let point {
                let isOn = point.pulseSeconds != nil
                Button(action: tapPulse) {
                    Image(systemName: "metronome")
                        .font(.subheadline)
                        .frame(width: 40, height: 34)
                }
                .buttonStyle(.plain)
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .background(isOn ? Color(PainDepth.surface.color) : Color(.tertiarySystemFill), in: Capsule())
                .accessibilityLabel(Copy.pulse)
                .accessibilityIdentifier("focus-pulse")
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
            Button(action: remove) {
                Image(systemName: "trash")
                    .font(.subheadline)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .accessibilityLabel(Copy.remove)
            .accessibilityIdentifier("focus-remove")
        }
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .padding(.vertical, 6)
        .background(.regularMaterial, in: Capsule())
    }
}

struct Chip: View {
    let title: String
    let depths: Set<PainDepth>
    let isFocused: Bool
    let tap: () -> Void

    var body: some View {
        Button(action: tap) {
            HStack(spacing: 3) {
                Text(title)
                    .font(.subheadline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                ForEach(PainDepth.allCases.filter(depths.contains), id: \.self) { depth in
                    Circle().fill(Color(depth.color)).frame(width: 7, height: 7)
                }
            }
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: 36)
        }
        .buttonStyle(.plain)
        .background(depths.isEmpty ? Color(.secondarySystemFill) : Color(PainDepth.surface.color).opacity(0.18), in: Capsule())
        .overlay {
            if isFocused {
                Capsule().strokeBorder(Color(PainDepth.surface.color), lineWidth: 2)
            }
        }
        .accessibilityAddTraits(depths.isEmpty ? [] : .isSelected)
    }
}
