import SwiftUI

struct DiaryEntryScreen: View {
    let diary: DiaryStore
    @State private var entry: DiaryEntry
    @State private var record: PainRecord
    @State private var details: AttackDetails
    @State private var pose: HeadPose
    @State private var isEditing = false
    @State private var showsPattern = false
    @Environment(\.dismiss) private var dismiss

    init(diary: DiaryStore, entry: DiaryEntry) {
        self.diary = diary
        _entry = State(initialValue: entry)
        _record = State(initialValue: entry.record)
        _details = State(initialValue: entry.details)
        _pose = State(initialValue: HeadPose.showing(entry.record))
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                HeadStage(record: $record, pose: $pose, isReadOnly: !isEditing)
                if isEditing {
                    RegionPicker(record: $record, pose: $pose) { record.clear() }
                    Spacer(minLength: 0)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.startedAt, format: .dateTime.year().month().day().hour().minute())
                                .font(.headline)
                            Text(Copy.summary(of: entry))
                                .accessibilityIdentifier("entry-summary")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                Text(Copy.notMedicalAdvice).font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("entry-screen")
            .navigationTitle(Text(entry.startedAt, format: .dateTime.month().day().hour().minute()))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if isEditing {
                        Button(Copy.cancel) { showSavedEntry() }
                            .accessibilityIdentifier("entry-cancel")
                    } else {
                        Button(Copy.back) { dismiss() }
                            .accessibilityIdentifier("entry-back")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    if isEditing {
                        Button(Copy.next) { showsPattern = true }
                            .disabled(record.isEmpty)
                            .accessibilityIdentifier("entry-next")
                    } else {
                        Button(Copy.edit) { isEditing = true }
                            .accessibilityIdentifier("entry-edit")
                    }
                }
            }
            .sheet(isPresented: $showsPattern) {
                PainPatternScreen(record: record, details: $details, startedAt: entry.startedAt) { startedAt in
                    let changed = DiaryEntry(id: entry.id, startedAt: startedAt, record: record, details: details)
                    try diary.update(changed)
                    entry = changed
                    showSavedEntry()
                }
            }
        }
    }

    private func showSavedEntry() {
        record = entry.record
        details = entry.details
        isEditing = false
    }
}
