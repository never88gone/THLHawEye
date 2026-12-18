import Foundation

public enum EyeSide: String, CaseIterable, Codable, Identifiable, Sendable {
    case left
    case right

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .left: return EyeChartL10n.tr("eye.left")
        case .right: return EyeChartL10n.tr("eye.right")
        }
    }

    public var occlusionPrompt: String {
        switch self {
        case .left: return EyeChartL10n.tr("eye.occlusion.left")
        case .right: return EyeChartL10n.tr("eye.occlusion.right")
        }
    }

    public var shortOcclusionPrompt: String {
        switch self {
        case .left: return EyeChartL10n.tr("eye.short_occlusion.left")
        case .right: return EyeChartL10n.tr("eye.short_occlusion.right")
        }
    }

    public var badgeSymbol: String {
        switch self {
        case .left: return "L"
        case .right: return "R"
        }
    }
}

public enum OptotypeDirection: String, CaseIterable, Codable, Sendable {
    case up
    case right
    case down
    case left

    public var rotationDegrees: Double {
        switch self {
        case .right: return 0
        case .down: return 90
        case .left: return 180
        case .up: return 270
        }
    }

    public var title: String {
        switch self {
        case .up: return EyeChartL10n.tr("direction.up")
        case .right: return EyeChartL10n.tr("direction.right")
        case .down: return EyeChartL10n.tr("direction.down")
        case .left: return EyeChartL10n.tr("direction.left")
        }
    }

    public var accessibilityTitle: String {
        switch self {
        case .up: return EyeChartL10n.tr("direction.a11y.up")
        case .right: return EyeChartL10n.tr("direction.a11y.right")
        case .down: return EyeChartL10n.tr("direction.a11y.down")
        case .left: return EyeChartL10n.tr("direction.a11y.left")
        }
    }

    public var symbolName: String {
        switch self {
        case .up: return "arrow.up"
        case .right: return "arrow.right"
        case .down: return "arrow.down"
        case .left: return "arrow.left"
        }
    }
}

public enum EyeChartInteractionMode: String, CaseIterable, Identifiable, Sendable {
    case fullWallChart
    case guidedExam

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .fullWallChart: return EyeChartL10n.tr("mode.wall.title")
        case .guidedExam: return EyeChartL10n.tr("mode.guided.title")
        }
    }

    public var subtitle: String {
        switch self {
        case .fullWallChart: return EyeChartL10n.tr("mode.wall.subtitle")
        case .guidedExam: return EyeChartL10n.tr("mode.guided.subtitle")
        }
    }
}

public struct VisualAcuityRow: Identifiable, Hashable, Codable, Sendable {
    public let fivePoint: Double
    public let decimal: Double
    public let snellenDenominator: Int

    public var id: Double { fivePoint }

    public var fivePointLabel: String {
        String(format: "%.1f", fivePoint)
    }

    public var decimalLabel: String {
        if decimal >= 1.0 {
            return String(format: "%.1f", decimal)
        }
        return String(format: "%.2f", decimal).replacingOccurrences(of: #"0$"#, with: "", options: .regularExpression)
    }

    public var snellenLabel: String {
        "20/\(snellenDenominator)"
    }
}

public struct VisionAssessmentSummary: Equatable, Sendable {
    public let levelTitle: String
    public let levelBadgeColorName: String
    public let clinicalHeadline: String
    public let binauralBalanceNote: String
    public let recommendations: [String]

    public init(
        levelTitle: String,
        levelBadgeColorName: String,
        clinicalHeadline: String,
        binauralBalanceNote: String,
        recommendations: [String]
    ) {
        self.levelTitle = levelTitle
        self.levelBadgeColorName = levelBadgeColorName
        self.clinicalHeadline = clinicalHeadline
        self.binauralBalanceNote = binauralBalanceNote
        self.recommendations = recommendations
    }
}

public struct VisionMeasurementRecord: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let measuredAt: Date
    public let tvSizeInches: Double
    public let viewingDistanceMeters: Double
    public let leftEyeFivePoint: Double?
    public let rightEyeFivePoint: Double?
    public let modeKey: String

    private enum CodingKeys: String, CodingKey {
        case id, measuredAt, tvSizeInches, viewingDistanceMeters, leftEyeFivePoint, rightEyeFivePoint
        case modeKey = "modeTitle"
    }

    public var localizedModeTitle: String {
        let translated = EyeChartL10n.tr(modeKey)
        return translated == modeKey ? modeKey : translated
    }

    public init(
        id: UUID = UUID(),
        measuredAt: Date = Date(),
        tvSizeInches: Double,
        viewingDistanceMeters: Double,
        leftEyeFivePoint: Double?,
        rightEyeFivePoint: Double?,
        modeTitle: String
    ) {
        self.id = id
        self.measuredAt = measuredAt
        self.tvSizeInches = tvSizeInches
        self.viewingDistanceMeters = viewingDistanceMeters
        self.leftEyeFivePoint = leftEyeFivePoint
        self.rightEyeFivePoint = rightEyeFivePoint
        self.modeKey = modeTitle
    }
}

public final class EyeChartStore: ObservableObject {
    public static let shared = EyeChartStore()

    private let defaults: UserDefaults
    private let tvSizeKey = "thl_eyechart_tv_size_inches"
    private let distanceKey = "thl_eyechart_viewing_distance_m"
    private let recordsKey = "thl_eyechart_measurement_records_v1"

    @Published public var tvSizeInches: Double {
        didSet { defaults.set(tvSizeInches, forKey: tvSizeKey) }
    }

    @Published public var viewingDistanceMeters: Double {
        didSet { defaults.set(viewingDistanceMeters, forKey: distanceKey) }
    }

    @Published public private(set) var records: [VisionMeasurementRecord] = []

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let savedSize = defaults.double(forKey: tvSizeKey)
        let savedDistance = defaults.double(forKey: distanceKey)
        self.tvSizeInches = savedSize >= 24 ? savedSize : 65.0
        self.viewingDistanceMeters = savedDistance >= 0.8 ? savedDistance : 3.0
        self.records = Self.loadRecords(from: defaults, key: recordsKey)
    }

    public func addRecord(_ record: VisionMeasurementRecord) {
        records.insert(record, at: 0)
        if records.count > 40 {
            records = Array(records.prefix(40))
        }
        persistRecords()
    }

    public func clearRecords() {
        records.removeAll()
        persistRecords()
    }

    private func persistRecords() {
        if let data = try? JSONEncoder().encode(records) {
            defaults.set(data, forKey: recordsKey)
        }
    }

    private static func loadRecords(from defaults: UserDefaults, key: String) -> [VisionMeasurementRecord] {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([VisionMeasurementRecord].self, from: data) else {
            return []
        }
        return decoded
    }
}
