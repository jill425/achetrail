import SwiftUI

struct PainLocationScreen: View {
    @State private var record: PainRecord
    @State private var pose: HeadPose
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
            HeadStage(record: $record, pose: $pose, regionColors: regionColors)
            RegionPicker(record: $record, pose: $pose, clear: startAgain)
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
