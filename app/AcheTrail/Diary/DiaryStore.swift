import Foundation
import Observation

@MainActor
@Observable
final class DiaryStore {
    private(set) var entries: [DiaryEntry] = []
    private(set) var isReadable = true
    private let file: URL

    enum Failure: Error {
        case unreadableFile
    }

    nonisolated static let defaultFile = URL.applicationSupportDirectory.appending(path: "diary.json")

    init(file: URL = DiaryStore.defaultFile) {
        self.file = file
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            entries = try JSONDecoder().decode([DiaryEntry].self, from: Data(contentsOf: file))
        } catch {
            isReadable = false
        }
    }

    func add(_ entry: DiaryEntry) throws {
        try save(DiaryStore.newestFirst(entries + [entry]))
    }

    func update(_ entry: DiaryEntry) throws {
        try save(DiaryStore.newestFirst(entries.map { $0.id == entry.id ? entry : $0 }))
    }

    func delete(_ id: DiaryEntry.ID) throws {
        try save(entries.filter { $0.id != id })
    }

    private static func newestFirst(_ entries: [DiaryEntry]) -> [DiaryEntry] {
        entries.sorted { $0.startedAt > $1.startedAt }
    }

    private func save(_ changed: [DiaryEntry]) throws {
        guard isReadable else { throw Failure.unreadableFile }
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(changed).write(to: file, options: [.atomic, .completeFileProtection])
        entries = changed
    }
}
