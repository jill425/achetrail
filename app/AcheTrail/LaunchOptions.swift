import Foundation

struct LaunchOptions {
    var facing: (azimuth: Float, elevation: Float) = HeadViewpoint.front.facing
    var zoom: Float = 1
    var record = PainRecord()
    var regionColors = false
    var diaryFile = DiaryStore.defaultFile

    init(defaults: UserDefaults = .standard) {
        if let name = defaults.string(forKey: "viewpoint"), let known = HeadViewpoint(rawValue: name) {
            facing = known.facing
        }
        if defaults.object(forKey: "azimuth") != nil {
            facing = (defaults.float(forKey: "azimuth"), defaults.float(forKey: "elevation"))
        }
        if defaults.object(forKey: "zoom") != nil {
            zoom = defaults.float(forKey: "zoom")
        }
        record = PainRecord(
            areas: PainSelection(
                surface: LaunchOptions.regions(defaults.string(forKey: "selection")),
                deep: LaunchOptions.regions(defaults.string(forKey: "deepSelection"))
            ),
            points: LaunchOptions.points(defaults.string(forKey: "points")),
            focusedPoint: defaults.object(forKey: "focusedPoint") == nil ? nil : defaults.integer(forKey: "focusedPoint")
        )
        regionColors = defaults.bool(forKey: "regionColors")
        if let name = defaults.string(forKey: "temporaryDiaryName") {
            diaryFile = URL.temporaryDirectory.appending(path: "diary-\(name).json")
        } else if defaults.bool(forKey: "temporaryDiary") {
            diaryFile = URL.temporaryDirectory.appending(path: "diary-\(UUID().uuidString).json")
        }
    }

    private static func regions(_ names: String?) -> Set<PainRegion> {
        Set((names ?? "").split(separator: ",").compactMap { PainRegion(rawValue: String($0)) })
    }

    private static func points(_ list: String?) -> [(azimuth: Float, elevation: Float, depths: Set<PainDepth>, intensity: PainIntensity, pulseSeconds: Double?)] {
        (list ?? "").split(separator: ",").compactMap { item in
            let pieces = item.split(separator: ":")
            guard pieces.count >= 3, let azimuth = Float(pieces[0]), let elevation = Float(pieces[1]) else { return nil }
            var depths: Set<PainDepth> = []
            if pieces[2].contains("s") { depths.insert(.surface) }
            if pieces[2].contains("d") { depths.insert(.deep) }
            let intensity = pieces.count > 3 ? Int(pieces[3]).flatMap(PainIntensity.init) : nil
            let pulseSeconds = pieces.count > 4 ? Double(pieces[4]) : nil
            return (azimuth, elevation, depths, intensity ?? .mild, pulseSeconds)
        }
    }
}
