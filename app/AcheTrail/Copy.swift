enum Copy {
    static let painLocationTitle = "哪裡痛？"
    static let painLocationHint = "轉動頭部，點一下最痛的位置。雙指可以放大。左右以你自己的身體為準。"
    static let preparingModel = "正在準備模型…"
    static let modelFailed = "模型無法顯示。請用下方的按鈕選擇位置。"
    static let nothingSelected = "還沒選擇位置"
    static let clear = "清除"
    static let wholeHead = "整個頭"
    static let remove = "移除"
    static let resetZoom = "還原大小"
    static let pulse = "節奏"
    static let notMedicalAdvice = "本 App 僅供記錄，不提供醫療建議。"

    static func title(of focus: PainFocus, in record: PainRecord) -> String {
        switch focus {
        case .point:
            return (record.focusedPoint?.region.map(name) ?? "") + "的痛點"
        case .region(let region):
            return name(region) + "整區"
        case .wholeHead:
            return wholeHead
        }
    }

    static func name(_ intensity: PainIntensity) -> String {
        switch intensity {
        case .mild: "輕"
        case .moderate: "中"
        case .severe: "重"
        }
    }

    static func name(_ depth: PainDepth) -> String {
        switch depth {
        case .surface: "表層"
        case .deep: "深層"
        }
    }

    static func selected(_ record: PainRecord, at depth: PainDepth) -> String? {
        var places: [String] = []
        if record.areas.coversWholeHead(at: depth) {
            places.append(wholeHead)
        } else {
            places += record.areas.regions(at: depth).map(name)
        }
        let points = record.points(at: depth)
        for region in PainRegion.allCases {
            let count = points.filter { $0.region == region }.count
            if count == 1 { places.append(name(region) + "（點）") }
            if count > 1 { places.append(name(region) + "（\(count) 點）") }
        }
        if places.isEmpty { return nil }
        return name(depth) + "：" + places.joined(separator: "、")
    }

    static func summary(of record: PainRecord) -> String {
        let lines = PainDepth.allCases.compactMap { selected(record, at: $0) }
        return lines.isEmpty ? nothingSelected : lines.joined(separator: "\n")
    }

    static func name(_ region: PainRegion) -> String {
        switch region {
        case .foreheadLeft: "左前額"
        case .foreheadRight: "右前額"
        case .orbitLeft: "左眼眶"
        case .orbitRight: "右眼眶"
        case .templeLeft: "左太陽穴"
        case .templeRight: "右太陽穴"
        case .vertex: "頭頂"
        case .occiputLeft: "左後腦"
        case .occiputRight: "右後腦"
        case .neckLeft: "左後頸"
        case .neckRight: "右後頸"
        }
    }

    static func name(_ view: HeadViewpoint) -> String {
        switch view {
        case .front: "正面"
        case .left: "左側"
        case .back: "背面"
        case .right: "右側"
        case .top: "頭頂"
        }
    }
}
