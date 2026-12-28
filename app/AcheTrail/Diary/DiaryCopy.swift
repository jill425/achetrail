extension Copy {
    static let patternTitle = "痛的樣子"
    static let next = "下一步"
    static let back = "返回"
    static let save = "儲存"
    static let edit = "編輯"
    static let cancel = "取消"
    static let done = "完成"
    static let notAnswered = "未填"
    static let startedAt = "開始時間"
    static let qualityQuestion = "哪個動畫最像你的痛？"
    static let qualityHint = "可以選多個。都不像就不用選。"
    static let extentQuestion = "範圍"
    static let edgeQuestion = "邊界"
    static let timeCourseQuestion = "時間起伏"
    static let autonomicQuestion = "發作時有沒有這些情況"
    static let otherPlacesQuestion = "頭部以外哪裡也在痛"
    static let scalpQuestion = "梳頭或碰頭皮會痛"
    static let dayBeforeQuestion = "發作前一天的狀況"
    static let saveFailed = "沒有儲存成功。日記沒有改變，請再試一次。"
    static let diaryTitle = "頭痛日記"
    static let diaryEmpty = "還沒有紀錄"
    static let diaryUnreadable = "日記檔案無法讀取。為了保留原本的檔案，現在不能新增紀錄。"
    static let countsTitle = "前一天的狀況出現幾次"
    static let countsNeedMoreEntries = "累積 \(DiaryCounts.fewestEntries) 筆紀錄後，這裡會顯示次數。"
    static let countsLimit = "這裡只計算頭痛的日子。次數多不代表是原因，要和沒有頭痛的日子比較才知道。"
    static let entriesTitle = "每次紀錄"
    static let noFactor = "沒有勾選任何狀況"

    static func name(_ quality: PainQuality) -> String {
        switch quality {
        case .stabbing: "刺痛"
        case .throbbing: "搏動"
        case .pressing: "壓迫"
        case .tightening: "緊箍"
        case .burning: "灼熱"
        case .electric: "電擊"
        }
    }

    static func name(_ extent: PainExtent) -> String {
        switch extent {
        case .spot: "一個點"
        case .patch: "一片"
        case .band: "環繞一圈"
        case .line: "沿一條線放射"
        }
    }

    static func name(_ edge: PainEdge) -> String {
        switch edge {
        case .sharp: "清楚銳利"
        case .diffuse: "模糊散開"
        }
    }

    static func name(_ timeCourse: PainTimeCourse) -> String {
        switch timeCourse {
        case .steady: "持續"
        case .throbbing: "搏動"
        case .flash: "瞬間一閃"
        case .waves: "一波一波"
        }
    }

    static func name(_ sign: AutonomicSign) -> String {
        switch sign {
        case .tears: "流淚"
        case .redEye: "眼睛紅"
        case .swollenEyelid: "眼皮腫"
        case .flushOrSweat: "臉潮紅或出汗"
        case .blockedNose: "鼻塞"
        }
    }

    static func name(_ place: BodyPlace) -> String {
        switch place {
        case .jaw: "下巴"
        case .shoulder: "肩膀"
        case .upperBack: "上背"
        case .arm: "手臂"
        case .elsewhere: "其他地方"
        }
    }

    static func name(_ factor: DayBeforeFactor) -> String {
        switch factor {
        case .highStress: "壓力大"
        case .stressDrop: "壓力剛降下來"
        case .poorSleep: "睡不好"
        case .caffeine: "咖啡因"
        case .alcohol: "酒精"
        case .period: "月經期間"
        case .scheduleChange: "作息改變"
        case .painkiller: "用過止痛藥"
        }
    }

    static func yesOrNo(_ answer: Bool) -> String {
        answer ? "會" : "不會"
    }

    static func summary(of entry: DiaryEntry) -> String {
        let details = entry.details
        let pattern = details.pattern
        let shape = [
            pattern.extent.map { name($0) },
            pattern.edge.map { name($0) },
            pattern.timeCourse.map { name($0) }
        ].compactMap { $0 }
        let lines: [(title: String, items: [String])] = [
            ("性質", PainQuality.allCases.filter(pattern.qualities.contains).map { name($0) }),
            ("樣式", shape),
            ("發作時", AutonomicSign.allCases.filter(details.autonomicSigns.contains).map { name($0) }),
            ("也在痛", BodyPlace.allCases.filter(details.otherPlaces.contains).map { name($0) }),
            ("碰頭皮痛", details.scalpIsTender.map { [yesOrNo($0)] } ?? []),
            ("前一天", DayBeforeFactor.allCases.filter(details.dayBefore.contains).map { name($0) })
        ]
        let filled = lines.filter { !$0.items.isEmpty }.map { $0.title + "：" + $0.items.joined(separator: "、") }
        return ([summary(of: entry.record)] + filled).joined(separator: "\n")
    }

    static func title(of row: DiaryCounts.Row) -> String {
        (row.quality.map { name($0) } ?? "全部") + "（\(row.entries) 次）"
    }

    static func factors(of row: DiaryCounts.Row) -> String {
        if row.factors.isEmpty { return noFactor }
        return row.factors.map { "\(name($0.factor)) \($0.count) 次" }.joined(separator: "、")
    }
}
