
public enum PanchangWindowKind: String, Sendable, Equatable {
    case rahuKalam
    case yamaGandam
    case gulikai
    case durmuhurta
    case abhijit
    case brahma
    case godhuli
    case pratahSandhya
    case madhyahnaSandhya
    case sayamSandhya
    case muhurta
    case choghadiya
    case amritaGadiya
    case varjyam
}

public enum ChoghadiyaType: Int, Sendable, Equatable {
    case udveg = 0
    case chara
    case laabha
    case amrit
    case kaala
    case shubha
    case rog

    public var isAuspicious: Bool {
        switch self {
        case .chara, .laabha, .amrit, .shubha: return true
        case .udveg, .kaala, .rog: return false
        }
    }
}

public struct PanchangTimeWindow: Sendable {
    public let kind: PanchangWindowKind
    public let start: Moment
    public let end: Moment
    public let index: Int?
    public let choghadiya: ChoghadiyaType?

    public init(
        kind: PanchangWindowKind,
        start: Moment,
        end: Moment,
        index: Int? = nil,
        choghadiya: ChoghadiyaType? = nil
    ) {
        self.kind = kind
        self.start = start
        self.end = end
        self.index = index
        self.choghadiya = choghadiya
    }
}