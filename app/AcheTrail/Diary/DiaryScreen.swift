import SwiftUI

struct DiaryScreen: View {
    let diary: DiaryStore
    @Environment(\.dismiss) private var dismiss
    @State private var deleteFailed = false

    var body: some View {
        let counts = DiaryCounts(entries: diary.entries)
        NavigationStack {
            List {
                if !diary.isReadable {
                    Text(Copy.diaryUnreadable)
                } else if diary.entries.isEmpty {
                    Text(Copy.diaryEmpty).foregroundStyle(.secondary)
                } else {
                    Section {
                        if counts.rows.isEmpty {
                            Text(Copy.countsNeedMoreEntries).foregroundStyle(.secondary)
                        }
                        ForEach(counts.rows, id: \.quality) { row in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(Copy.title(of: row)).font(.headline)
                                Text(Copy.factors(of: row)).font(.subheadline)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityIdentifier("counts-\(row.quality?.rawValue ?? "all")")
                        }
                    } header: {
                        Text(Copy.countsTitle)
                    } footer: {
                        Text(Copy.countsLimit)
                    }
                    Section(Copy.entriesTitle) {
                        ForEach(diary.entries) { entry in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.startedAt, format: .dateTime.year().month().day().hour().minute())
                                    .font(.headline)
                                Text(Copy.summary(of: entry)).font(.subheadline)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityIdentifier("entry")
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle(Copy.diaryTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(Copy.done) { dismiss() }
                        .accessibilityIdentifier("diary-done")
                }
            }
            .alert(Copy.saveFailed, isPresented: $deleteFailed) {}
        }
    }

    private func delete(at offsets: IndexSet) {
        do {
            for id in offsets.map({ diary.entries[$0].id }) { try diary.delete(id) }
        } catch {
            deleteFailed = true
        }
    }
}
