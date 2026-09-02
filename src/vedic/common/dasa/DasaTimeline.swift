import Foundation

public enum DasaLordValue: Sendable, Equatable {
    case graha(GrahaId)
    case rasi(ZodiacSign.Name)
    case nakshatra(Nakshatra27)
    case tuple([DasaLordValue])
    case label(String)

    public var wireValue: String {
        switch self {
        case .graha(let graha):
            return DasaLordValue.grahaWireValue(graha)
        case .rasi(let sign):
            return "\(sign.rawValue - 1)"
        case .nakshatra(let nakshatra):
            return "\(nakshatra.Number - 1)"
        case .tuple(let values):
            return "(\(values.map(\.wireValue).joined(separator: ", ")))"
        case .label(let value):
            return value
        }
    }

    public static func fromWireValue(_ value: String, shape: DasaResultShape) -> DasaLordValue {
        switch shape {
        case .grahaLord:
            if let graha = graha(fromWireValue: value) { return .graha(graha) }
        case .rasiLord:
            if let index = Int(value),
               let sign = ZodiacSign.Name(rawValue: index + 1) {
                return .rasi(sign)
            }
        case .nakshatraLord:
            if let number = Int(value),
               let name = Nakshatra27.Name(rawValue: number + 1) {
                return .nakshatra(Nakshatra27(name))
            }
        case .tupleLord:
            let parts = value
                .trimmingCharacters(in: CharacterSet(charactersIn: "()"))
                .split(separator: ",")
                .map { String($0).trimmingCharacters(in: .whitespaces) }
            return .tuple(parts.map { .label($0) })
        }
        return .label(value)
    }

    public static func grahaWireValue(_ graha: GrahaId) -> String {
        switch graha {
        case .sun: return "0"
        case .moon: return "1"
        case .mars: return "2"
        case .mercury: return "3"
        case .jupiter: return "4"
        case .venus: return "5"
        case .saturn: return "6"
        case .rahu: return "7"
        case .kethu: return "8"
        case .lagna: return "L"
        default: return graha.rawValue
        }
    }

    public static func graha(fromWireValue value: String) -> GrahaId? {
        switch value {
        case "0": return .sun
        case "1": return .moon
        case "2": return .mars
        case "3": return .mercury
        case "4": return .jupiter
        case "5": return .venus
        case "6": return .saturn
        case "7": return .rahu
        case "8": return .kethu
        case "L": return .lagna
        default: return nil
        }
    }

    public static func grahaIndex(_ graha: GrahaId) -> Int? {
        switch graha {
        case .sun: return 0
        case .moon: return 1
        case .mars: return 2
        case .mercury: return 3
        case .jupiter: return 4
        case .venus: return 5
        case .saturn: return 6
        case .rahu: return 7
        case .kethu: return 8
        default: return nil
        }
    }

    public static func graha(fromIndex index: Int) -> GrahaId? {
        switch index {
        case 0: return .sun
        case 1: return .moon
        case 2: return .mars
        case 3: return .mercury
        case 4: return .jupiter
        case 5: return .venus
        case 6: return .saturn
        case 7: return .rahu
        case 8: return .kethu
        default: return nil
        }
    }

    public static func == (lhs: DasaLordValue, rhs: DasaLordValue) -> Bool {
        switch (lhs, rhs) {
        case (.graha(let lhsGraha), .graha(let rhsGraha)):
            lhsGraha == rhsGraha
        case (.rasi(let lhsSign), .rasi(let rhsSign)):
            lhsSign == rhsSign
        case (.nakshatra(let lhsStar), .nakshatra(let rhsStar)):
            lhsStar.code == rhsStar.code
        case (.tuple(let lhsValues), .tuple(let rhsValues)):
            lhsValues == rhsValues
        case (.label(let lhsValue), .label(let rhsValue)):
            lhsValue == rhsValue
        default:
            false
        }
    }
}

public enum DasaResultShape: String, Sendable {
    case grahaLord
    case rasiLord
    case nakshatraLord
    case tupleLord
}

public struct DasaPeriod<Lord: Equatable & Sendable>: Equatable, Sendable {
    public let lords: [Lord]
    public let startOffset: Double
    public let durationYears: Double

    public var level: Int { lords.count }

    public init(lords: [Lord], startOffset: Double, durationYears: Double) {
        self.lords = lords
        self.startOffset = startOffset
        self.durationYears = durationYears
    }
}

public typealias GrahaDasaPeriod = DasaPeriod<GrahaId>
public typealias RasiDasaPeriod = DasaPeriod<ZodiacSign.Name>
public typealias NakshatraLordDasaPeriod = DasaPeriod<Nakshatra27>
public typealias NamedDasaPeriod = DasaPeriod<String>
public typealias TupleDasaPeriod = DasaPeriod<[DasaLordValue]>
public typealias MixedDasaPeriod = DasaPeriod<DasaLordValue>

public struct DasaMetadata: Sendable, Equatable {
    public let id: DasaId
    public let domain: DasaDomain
    public let resultShape: DasaResultShape
    public let calculationPath: String

    public init(
        id: DasaId,
        domain: DasaDomain,
        resultShape: DasaResultShape,
        calculationPath: String
    ) {
        self.id = id
        self.domain = domain
        self.resultShape = resultShape
        self.calculationPath = calculationPath
    }
}

public enum DasaDomain: String, CaseIterable, Sendable {
    case graha
    case rasi
    case annual
    case nakshatra
    case karaka
    case special
}

public struct DasaTimeline: Sendable {
    public let id: DasaId
    public let metadata: DasaMetadata
    public let entries: [any DasaTimelineEntry]

    public init(id: DasaId, metadata: DasaMetadata, entries: [any DasaTimelineEntry]) {
        self.id = id
        self.metadata = metadata
        self.entries = entries
    }

    public func runningEntry(atOffsetYears offsetYears: Double) -> (any DasaTimelineEntry)? {
        entries.first { entry in
            let end = entry.startOffset + entry.durationYears
            return offsetYears >= entry.startOffset && offsetYears < end
        }
    }

    public func runningEntry(
        atJulianDay jd: Double,
        birthJulianDay: Double,
        yearDurationDays: Double
    ) -> (any DasaTimelineEntry)? {
        guard yearDurationDays > 0 else { return nil }
        return runningEntry(atOffsetYears: (jd - birthJulianDay) / yearDurationDays)
    }

    public func runningEntry(
        at moment: Moment,
        birth: Moment,
        context: any Context,
        yearDuration type: VedicCalculationOptions.DasaCalcOptions.DasaYearDurationType = .jhoraDefault,
        savanaMethod: VedicCalculationOptions.DasaCalcOptions.SavanaYearMethod = .jhoraProspective
    ) -> (any DasaTimelineEntry)? {
        let yearDurationDays = DasaYearDuration.days(
            for: type,
            at: birth,
            context: context,
            savanaMethod: savanaMethod
        )
        return runningEntry(
            atJulianDay: context.siderealEphemeris.julianDayUT(moment),
            birthJulianDay: context.siderealEphemeris.julianDayUT(birth),
            yearDurationDays: yearDurationDays
        )
    }
}

public protocol DasaTimelineEntry: Sendable {
    var id: UUID { get }
    var parentDasa: DasaId { get }
    var parentEntryId: UUID? { get }
    var lords: [DasaLordValue] { get }
    var startOffset: Double { get }
    var durationYears: Double { get }
    var level: Int { get }
    var sourceStart: String? { get }
}

public struct GrahaDasaTimeEntry: DasaTimelineEntry, Equatable, Sendable {
    public let id: UUID
    public let parentDasa: DasaId
    public let parentEntryId: UUID?
    public let grahas: [GrahaId]
    public let startOffset: Double
    public let durationYears: Double
    public let level: Int
    public let sourceStart: String?

    public var lords: [DasaLordValue] { grahas.map(DasaLordValue.graha) }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId,
        parentEntryId: UUID? = nil,
        grahas: [GrahaId],
        startOffset: Double,
        durationYears: Double,
        level: Int,
        sourceStart: String? = nil
    ) {
        self.id = id
        self.parentDasa = parentDasa
        self.parentEntryId = parentEntryId
        self.grahas = grahas
        self.startOffset = startOffset
        self.durationYears = durationYears
        self.level = level
        self.sourceStart = sourceStart
    }
}

public struct RasiDasaTimeEntry: DasaTimelineEntry, Equatable, Sendable {
    public let id: UUID
    public let parentDasa: DasaId
    public let parentEntryId: UUID?
    public let signs: [ZodiacSign.Name]
    public let startOffset: Double
    public let durationYears: Double
    public let level: Int
    public let sourceStart: String?

    public var sign: ZodiacSign.Name { signs.first ?? .Unknown }
    public var lords: [DasaLordValue] { signs.map(DasaLordValue.rasi) }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId,
        parentEntryId: UUID? = nil,
        sign: ZodiacSign.Name,
        startOffset: Double,
        durationYears: Double,
        level: Int,
        sourceStart: String? = nil
    ) {
        self.init(
            id: id,
            parentDasa: parentDasa,
            parentEntryId: parentEntryId,
            signs: [sign],
            startOffset: startOffset,
            durationYears: durationYears,
            level: level,
            sourceStart: sourceStart
        )
    }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId,
        parentEntryId: UUID? = nil,
        signs: [ZodiacSign.Name],
        startOffset: Double,
        durationYears: Double,
        level: Int,
        sourceStart: String? = nil
    ) {
        self.id = id
        self.parentDasa = parentDasa
        self.parentEntryId = parentEntryId
        self.signs = signs
        self.startOffset = startOffset
        self.durationYears = durationYears
        self.level = level
        self.sourceStart = sourceStart
    }
}

public struct NakshatraLordDasaTimeEntry: DasaTimelineEntry, Sendable {
    public let id: UUID
    public let parentDasa: DasaId
    public let parentEntryId: UUID?
    public let nakshatras: [Nakshatra27]
    public let startOffset: Double
    public let durationYears: Double
    public let level: Int
    public let sourceStart: String?

    public var lords: [DasaLordValue] { nakshatras.map(DasaLordValue.nakshatra) }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId,
        parentEntryId: UUID? = nil,
        nakshatras: [Nakshatra27],
        startOffset: Double,
        durationYears: Double,
        level: Int,
        sourceStart: String? = nil
    ) {
        self.id = id
        self.parentDasa = parentDasa
        self.parentEntryId = parentEntryId
        self.nakshatras = nakshatras
        self.startOffset = startOffset
        self.durationYears = durationYears
        self.level = level
        self.sourceStart = sourceStart
    }
}

public struct KarakaDasaTimeEntry: DasaTimelineEntry, Equatable, Sendable {
    public let id: UUID
    public let parentDasa: DasaId
    public let parentEntryId: UUID?
    public let karakas: [String]
    public let graha: GrahaId?
    public let sign: ZodiacSign.Name?
    public let startOffset: Double
    public let durationYears: Double
    public let level: Int
    public let sourceStart: String?

    public var karaka: String { karakas.first ?? "" }
    public var lords: [DasaLordValue] {
        var values: [DasaLordValue] = karakas.map(DasaLordValue.label)
        if let graha { values.append(.graha(graha)) }
        if let sign { values.append(.rasi(sign)) }
        return values
    }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId,
        parentEntryId: UUID? = nil,
        karaka: String,
        graha: GrahaId? = nil,
        sign: ZodiacSign.Name? = nil,
        startOffset: Double,
        durationYears: Double,
        level: Int,
        sourceStart: String? = nil
    ) {
        self.init(
            id: id,
            parentDasa: parentDasa,
            parentEntryId: parentEntryId,
            karakas: [karaka],
            graha: graha,
            sign: sign,
            startOffset: startOffset,
            durationYears: durationYears,
            level: level,
            sourceStart: sourceStart
        )
    }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId,
        parentEntryId: UUID? = nil,
        karakas: [String],
        graha: GrahaId? = nil,
        sign: ZodiacSign.Name? = nil,
        startOffset: Double,
        durationYears: Double,
        level: Int,
        sourceStart: String? = nil
    ) {
        self.id = id
        self.parentDasa = parentDasa
        self.parentEntryId = parentEntryId
        self.karakas = karakas
        self.graha = graha
        self.sign = sign
        self.startOffset = startOffset
        self.durationYears = durationYears
        self.level = level
        self.sourceStart = sourceStart
    }
}

public struct TupleDasaTimeEntry: DasaTimelineEntry, Equatable, Sendable {
    public let id: UUID
    public let parentDasa: DasaId
    public let parentEntryId: UUID?
    public let tuples: [[DasaLordValue]]
    public let startOffset: Double
    public let durationYears: Double
    public let level: Int
    public let sourceStart: String?

    public var lords: [DasaLordValue] { tuples.map(DasaLordValue.tuple) }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId,
        parentEntryId: UUID? = nil,
        tuples: [[DasaLordValue]],
        startOffset: Double,
        durationYears: Double,
        level: Int,
        sourceStart: String? = nil
    ) {
        self.id = id
        self.parentDasa = parentDasa
        self.parentEntryId = parentEntryId
        self.tuples = tuples
        self.startOffset = startOffset
        self.durationYears = durationYears
        self.level = level
        self.sourceStart = sourceStart
    }
}

public struct MixedDasaTimeEntry: DasaTimelineEntry, Equatable, Sendable {
    public let id: UUID
    public let parentDasa: DasaId
    public let parentEntryId: UUID?
    public let lords: [DasaLordValue]
    public let startOffset: Double
    public let durationYears: Double
    public let level: Int
    public let sourceStart: String?

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId,
        parentEntryId: UUID? = nil,
        lords: [DasaLordValue],
        startOffset: Double,
        durationYears: Double,
        level: Int,
        sourceStart: String? = nil
    ) {
        self.id = id
        self.parentDasa = parentDasa
        self.parentEntryId = parentEntryId
        self.lords = lords
        self.startOffset = startOffset
        self.durationYears = durationYears
        self.level = level
        self.sourceStart = sourceStart
    }
}
