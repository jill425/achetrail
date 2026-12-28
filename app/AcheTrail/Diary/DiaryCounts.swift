struct DiaryCounts: Equatable, Sendable {
    struct Row: Equatable, Sendable {
        let quality: PainQuality?
        let entries: Int
        let factors: [FactorCount]
    }

    struct FactorCount: Equatable, Sendable {
        let factor: DayBeforeFactor
        let count: Int
    }

    static let fewestEntries = 3

    let rows: [Row]

    init(entries: [DiaryEntry]) {
        let all = DiaryCounts.row(for: nil, in: entries)
        let byQuality = PainQuality.allCases.map { quality in
            DiaryCounts.row(for: quality, in: entries.filter { $0.details.pattern.qualities.contains(quality) })
        }
        rows = ([all] + byQuality).filter { $0.entries >= DiaryCounts.fewestEntries }
    }

    private static func row(for quality: PainQuality?, in entries: [DiaryEntry]) -> Row {
        let counts = DayBeforeFactor.allCases.map { factor in
            FactorCount(factor: factor, count: entries.filter { $0.details.dayBefore.contains(factor) }.count)
        }
        let order = counts.indices.filter { counts[$0].count > 0 }.sorted {
            (counts[$1].count, $0) < (counts[$0].count, $1)
        }
        return Row(quality: quality, entries: entries.count, factors: order.map { counts[$0] })
    }
}
