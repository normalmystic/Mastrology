public enum VrathaKind: Sendable, Equatable {
    case tithi([Int])
    case nakshatra([Int])
    case amavasya
    case pournami
    case ekadashi
    case sashti
    case pradosham
    case sankataharaChaturthi
    case vinayakaChaturthi
    case shivarathri
}

public struct VrathaEvent: Sendable, Equatable {
    public let date: Moment
    public let kind: VrathaKind
    public let label: String

    public init(date: Moment, kind: VrathaKind, label: String) {
        self.date = date
        self.kind = kind
        self.label = label
    }
}

public enum VrathaFestivalFinder {
    public static func event(at moment: Moment, kind: VrathaKind, calc: VedicCalc? = nil) -> VrathaEvent? {
        let calculator = calc ?? VedicCalc()
        let chart = VedicChart(calculator.generate(for: moment))
        guard matches(kind, chart: chart) else { return nil }
        return VrathaEvent(date: moment, kind: kind, label: label(for: kind))
    }

    public static func events(at moment: Moment, calc: VedicCalc? = nil) -> [VrathaEvent] {
        let calculator = calc ?? VedicCalc()
        let chart = VedicChart(calculator.generate(for: moment))
        guard let tithi = chart.tithi() else { return [] }
        return standardEvents(at: moment, tithiNumber: tithi.number)
    }

    private static func standardEvents(at moment: Moment, tithiNumber: Int) -> [VrathaEvent] {
        func event(_ kind: VrathaKind) -> VrathaEvent {
            VrathaEvent(date: moment, kind: kind, label: label(for: kind))
        }
        switch tithiNumber {
        case 30: return [event(.amavasya)]
        case 15: return [event(.pournami)]
        case 11, 26: return [event(.ekadashi)]
        case 6, 21: return [event(.sashti)]
        case 13, 28: return [event(.pradosham)]
        case 19: return [event(.sankataharaChaturthi)]
        case 4: return [event(.vinayakaChaturthi)]
        case 29: return [event(.shivarathri)]
        default: return []
        }
    }

    public static func events(
        from start: Moment,
        days: Int,
        kind: VrathaKind,
        calc: VedicCalc? = nil
    ) -> [VrathaEvent] {
        let calculator = calc ?? VedicCalc()
        return (0..<max(0, days)).compactMap { offset -> VrathaEvent? in
            let probe = start.addDays(offset).getNoonMoment()
            let chart = VedicChart(calculator.generate(for: probe))
            guard matches(kind, chart: chart) else { return nil }
            return VrathaEvent(date: probe, kind: kind, label: label(for: kind))
        }
    }

    public static func next(from start: Moment, kind: VrathaKind, searchDays: Int = 365) -> VrathaEvent? {
        events(from: start, days: searchDays, kind: kind).first
    }

    private static func matches(_ kind: VrathaKind, chart: VedicChart) -> Bool {
        switch kind {
        case .tithi(let numbers):
            return chart.tithi().map { numbers.contains($0.number) } ?? false
        case .nakshatra(let numbers):
            return chart.longitude(of: .moon).map { numbers.contains(PanchangNakshatra(moon: $0).number) } ?? false
        case .amavasya:
            return chart.tithi()?.number == 30
        case .pournami:
            return chart.tithi()?.number == 15
        case .ekadashi:
            return chart.tithi().map { [11, 26].contains($0.number) } ?? false
        case .sashti:
            return chart.tithi().map { [6, 21].contains($0.number) } ?? false
        case .pradosham:
            return chart.tithi().map { [13, 28].contains($0.number) } ?? false
        case .sankataharaChaturthi:
            return chart.tithi()?.number == 19
        case .vinayakaChaturthi:
            return chart.tithi()?.number == 4
        case .shivarathri:
            return chart.tithi()?.number == 29
        }
    }

    private static func label(for kind: VrathaKind) -> String {
        switch kind {
        case .tithi: return "Tithi"
        case .nakshatra: return "Nakshatra"
        case .amavasya: return "Amavasya"
        case .pournami: return "Pournami"
        case .ekadashi: return "Ekadashi"
        case .sashti: return "Sashti"
        case .pradosham: return "Pradosham"
        case .sankataharaChaturthi: return "Sankatahara Chaturthi"
        case .vinayakaChaturthi: return "Vinayaka Chaturthi"
        case .shivarathri: return "Shivarathri"
        }
    }
}
