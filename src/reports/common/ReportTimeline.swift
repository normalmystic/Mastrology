import Foundation

/// Signature colour accent for a report's visual HTML theme.
///
/// Drives only the visual (screen) theme — the print theme stays high-contrast
/// black/white and Markdown is unaffected.
public enum ReportTheme: String, Sendable {
    case vedic
    case kp
    case sbc
    case panchang
    case search
    case neutral

 /// Strong accent used for headings, links and table-header text.
    var accent: String {
        switch self {
        case .vedic: return "#b1740f"
        case .kp: return "#4a3fa0"
        case .sbc: return "#1f7a5b"
        case .panchang: return "#147878"
        case .search: return "#3a6488"
        case .neutral: return "#3b2f8f"
        }
    }

 /// Lighter accent used for borders and gradient highlights.
    var accent2: String {
        switch self {
        case .vedic: return "#e0a93f"
        case .kp: return "#8a5cf6"
        case .sbc: return "#46b08a"
        case .panchang: return "#37a9a9"
        case .search: return "#5a8aa9"
        case .neutral: return "#8a5cf6"
        }
    }

 /// Soft tint used for table-header and zebra backgrounds.
    var soft: String {
        switch self {
        case .vedic: return "#fbf1dd"
        case .kp: return "#efecff"
        case .sbc: return "#e4f5ee"
        case .panchang: return "#dff3f3"
        case .search: return "#e7eff5"
        case .neutral: return "#f1ecff"
        }
    }

 /// Hairline used under table headers.
    var line: String {
        switch self {
        case .vedic: return "#efe0c0"
        case .kp: return "#ddd6f5"
        case .sbc: return "#c8e8db"
        case .panchang: return "#bfe5e5"
        case .search: return "#cfdde8"
        case .neutral: return "#ddd6f5"
        }
    }

 /// Header banner gradient.
    var gradient: String {
        switch self {
        case .vedic: return "linear-gradient(120deg, #7c4f0e 0%, #b1740f 55%, #e0a93f 100%)"
        case .kp: return "linear-gradient(120deg, #3b2f8f 0%, #6d4bd1 55%, #8a5cf6 100%)"
        case .sbc: return "linear-gradient(120deg, #155b43 0%, #1f7a5b 55%, #46b08a 100%)"
        case .panchang: return "linear-gradient(120deg, #0d5757 0%, #147878 55%, #37a9a9 100%)"
        case .search: return "linear-gradient(120deg, #2b4c66 0%, #3a6488 55%, #5a8aa9 100%)"
        case .neutral: return "linear-gradient(120deg, #3b2f8f 0%, #6d4bd1 55%, #8a5cf6 100%)"
        }
    }
}

/// Presentation model for a period timeline (e.g. Vimsottari maha/antar dasa).
///
/// The model carries both a `table` (used verbatim by Markdown and the print
/// HTML theme so those outputs are unchanged) and structured `periods` that the
/// visual HTML theme renders as proportional, colour-coded segment bars.
public struct ReportTimeline: Sendable {
 /// One antardasa slice inside a maha-dasa bar.
    public struct Segment: Sendable {
        public let label: String
 /// Two-letter graha key (`su`, `mo`, `ma`, `me`, `ju`, `ve`, `sa`, `ra`, `ke`).
        public let colorKey: String
 /// End date, pre-formatted (e.g. `17/02/80`, or `15/11` when the year is unchanged).
        public let endLabel: String
        public let widthPercent: Double
        public let isCurrent: Bool

        public init(label: String, colorKey: String, endLabel: String, widthPercent: Double, isCurrent: Bool) {
            self.label = label
            self.colorKey = colorKey
            self.endLabel = endLabel
            self.widthPercent = widthPercent
            self.isCurrent = isCurrent
        }
    }

 /// One maha-dasa row.
    public struct Period: Sendable {
        public let title: String
        public let rangeLabel: String
        public let durationLabel: String
        public let isCurrent: Bool
        public let segments: [Segment]

        public init(title: String, rangeLabel: String, durationLabel: String, isCurrent: Bool, segments: [Segment]) {
            self.title = title
            self.rangeLabel = rangeLabel
            self.durationLabel = durationLabel
            self.isCurrent = isCurrent
            self.segments = segments
        }
    }

    public struct LegendItem: Sendable {
        public let colorKey: String
        public let name: String

        public init(colorKey: String, name: String) {
            self.colorKey = colorKey
            self.name = name
        }
    }

    public let periods: [Period]
    public let legend: [LegendItem]
    public var reportCaption: String?
 /// Tabular fallback rendered by Markdown and the print HTML theme.
    public let table: DataTable

    public init(periods: [Period], legend: [LegendItem], table: DataTable, reportCaption: String? = nil) {
        self.periods = periods
        self.legend = legend
        self.reportCaption = reportCaption
        self.table = table
    }
}
