//
// One abstract period in a dasa timeline. This carries *both* a graha and a
// zodiac sign so a single type can serve planet-based (Vimsottari) and
// rasi-based (Jaimini) systems.
//
// Offsets and lengths are in dasa-years where, by the convention,
// 1 year = 360 days = 360° of elapsed seed motion.
//
// Calendar realization happens only when an `AstroYearHelper` converts these
// offsets from a chart seed moment.
import Foundation

public struct NakshatraDasaTimeEntry: DasaTimelineEntry, Equatable, @unchecked Sendable {
    public let id: UUID
    public let parentDasa: DasaId
    public let parentEntryId: UUID?
    public let dasa: any Dasa
    public var graha: GrahaId
    public var sign: ZodiacSign.Name
    public var description: String
    public var level: Int
 /// Start of the period, measured in years from the seed instant. 
    public var startOffset: Double
 /// Length of the period in years. 
    public var length: Double

 /// End of the period in years from the seed instant. 
    public var endOffset: Double { startOffset + length }
    public var durationYears: Double { length }
    public var sourceStart: String? { nil }
    public var lords: [DasaLordValue] {
        if graha != .unknown { return [.graha(graha)] }
        if sign != .Unknown { return [.rasi(sign)] }
        return []
    }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId = .vimsottari,
        parentEntryId: UUID? = nil,
        dasa: any Dasa,
        graha: GrahaId,
        startOffset: Double,
        length: Double,
        level: Int,
        description: String = ""
    ) {
        self.id = id
        self.parentDasa = parentDasa
        self.parentEntryId = parentEntryId
        self.dasa = dasa
        self.graha = graha
        self.sign = .Unknown
        self.startOffset = startOffset
        self.length = length
        self.level = level
        self.description = description
    }

    public init(
        id: UUID = UUID(),
        parentDasa: DasaId = .vimsottari,
        parentEntryId: UUID? = nil,
        dasa: any Dasa,
        sign: ZodiacSign.Name,
        startOffset: Double,
        length: Double,
        level: Int,
        description: String = ""
    ) {
        self.id = id
        self.parentDasa = parentDasa
        self.parentEntryId = parentEntryId
        self.dasa = dasa
        self.graha = .unknown
        self.sign = sign
        self.startOffset = startOffset
        self.length = length
        self.level = level
        self.description = description
    }

 /// Converts this entry's end offset into a concrete calendar remaining period.
    public func remainingPeriod(from moment: Moment, yearHelper: AstroYearHelper) -> DasaRemainingPeriod? {
        guard let lord = dasa.graha(graha) else { return nil }

        let end = yearHelper.AddYears(endOffset)
        let remaining = moment.getRemaingPeriod(till: end)
        return DasaRemainingPeriod(lord: lord, period: remaining)
    }

    public static func == (lhs: NakshatraDasaTimeEntry, rhs: NakshatraDasaTimeEntry) -> Bool {
        lhs.graha == rhs.graha
            && lhs.sign == rhs.sign
            && lhs.description == rhs.description
            && lhs.level == rhs.level
            && lhs.startOffset == rhs.startOffset
            && lhs.length == rhs.length
    }

    public func withParentDasa(_ dasaId: DasaId) -> NakshatraDasaTimeEntry {
        if graha != .unknown {
            return NakshatraDasaTimeEntry(
                id: id,
                parentDasa: dasaId,
                parentEntryId: parentEntryId,
                dasa: dasa,
                graha: graha,
                startOffset: startOffset,
                length: length,
                level: level,
                description: description
            )
        }
        return NakshatraDasaTimeEntry(
            id: id,
            parentDasa: dasaId,
            parentEntryId: parentEntryId,
            dasa: dasa,
            sign: sign,
            startOffset: startOffset,
            length: length,
            level: level,
            description: description
        )
    }
}

public typealias DasaEntry = NakshatraDasaTimeEntry


/// A single dasa lord and the length (in years) of its maha dasa.
public struct DasaLord: PlanetCycleItem {
    public let lord: GrahaId
    public let length: Double

    public init(lord: GrahaId, length: Double) {
        self.lord = lord
        self.length = length
    }
}