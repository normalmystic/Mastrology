// Used by the seed-derivation variants TithiDasa/YogaDasa/KaranaDasa
//
// The nakshatra-dasa timeline engine. The shared sub-period subdivision lives in
// ``antarDasa(of:)`` and the seed derivations are small pure functions.
//
// The seed body's longitude is passed in, so the engine is pure and testable without a chart.

import Foundation

public struct NakshatraDasaTimeline {

    public let lords: NakshatraDasaLordCycle

 /// Short label for a lord, used when building period descriptions. Defaults to
 /// a built-in two-letter code so the engine needs no display context.
    public let shortName: (GrahaId) -> String

    public init(lords: NakshatraDasaLordCycle, shortName: @escaping (GrahaId) -> String = NakshatraDasaTimeline.defaultShortName) {
        self.lords = lords
        self.shortName = shortName
    }

 /// The full cycle length in years. // from the reference DasaLengthInYears
    public var dasaLengthInYears: Double { lords.totalLength }

 // MARK: - Sub-period subdivision

 /// Subdivides a parent period proportionally among all lords, starting at the
 /// parent's lord. 
    public func antarDasa(of parent: DasaEntry) -> [DasaEntry] {
        var entries: [DasaEntry] = []
        var startOffset = parent.startOffset

        for slot in lords.slots(startingFrom: parent.graha) {
            let length = (lords.length(of: slot.lord) / dasaLengthInYears) * parent.length
 // Aligned with the reference: `Description + " " + shortName` (leading space when empty).
            let description = parent.description + " " + shortName(slot.lord)
            entries.append(DasaEntry(dasa: parent.dasa,
                                     graha: slot.lord,
                                     startOffset: startOffset,
                                     length: length,
                                     level: parent.level + 1,
                                     description: description))
            startOffset += length
        }

        return entries
    }

 // MARK: - Maha dasa seeds

 /// Maha dasa seeded from a nakshatra position (the classic Vimsottari case).
 ///
 /// - Parameters:
 /// - seed: the seed body's longitude (e.g. the Moon).
 /// - nakshatraOffset: 1 for the seed's own star, 5 for Utpanna, etc.
 /// - cycle: which 120-year cycle (0 = current).
 /// - lordOfNakshatra: maps a 1…27 star number to its dasa lord.
    public func mahaDasaFromNakshatra(seed: Degree,
                                      dasa: any Dasa,
                                      nakshatraOffset: Int,
                                      cycle: Int,
                                      lordOfNakshatra: (Int) -> GrahaId) -> [DasaEntry] {
        let star = Self.addNakshatra(seed.toNakshatra27Number(), nakshatraOffset)
        let lord = lordOfNakshatra(star)

        let percentTraversed = seed.percentageOfNakshatra27()
        let start = Double(cycle) * dasaLengthInYears - (percentTraversed / 100.0 * lords.length(of: lord))

        let seedEntry = DasaEntry(dasa: dasa, graha: lord, startOffset: start, length: dasaLengthInYears, level: 0, description: "")
        return antarDasa(of: seedEntry)
    }

 /// Maha dasa seeded from a panchang element whose span is `span` degrees
 /// (tithi 12°, yoga 360/27°, karana 6°). Mirrors the shared shape of
 /// `TithiDasa` / `YogaDasa` / `KaranaDasa`.
 ///
 /// - Parameters:
 /// - longitude: the element's defining longitude (elongation or sum).
 /// - span: the angular width of one element.
 /// - offset: seed offset (1 = current element).
 /// - cycle: which cycle (0 = current).
 /// - lordOfElement: maps the (cycle-shifted) longitude to its dasa lord.
    public func mahaDasaFromElement(longitude: Degree,
                                    dasa: any Dasa,
                                    span: Double,
                                    offset: Int,
                                    cycle: Int,
                                    lordOfElement: (Degree) -> GrahaId) -> [DasaEntry] {
        let shifted = longitude.add(Double(cycle * (offset - 1)) * span)
        let lord = lordOfElement(shifted)

        let traversed = shifted.value.truncatingRemainder(dividingBy: span)
        let percentTraversed = traversed / span
        let start = Double(cycle) * dasaLengthInYears - (percentTraversed * lords.length(of: lord))

        let seedEntry = DasaEntry(dasa: dasa, graha: lord, startOffset: start, length: dasaLengthInYears, level: 0, description: "")
        return antarDasa(of: seedEntry)
    }

 // MARK: - Helpers

 /// Adds `offset` to a 1…27 star number on the ring.
    static func addNakshatra(_ number: Int, _ offset: Int) -> Int {
        FixNumber.withinRange(number + offset - 1, lower: 1, upper: 27)
    }

    public static func defaultShortName(_ lord: GrahaId) -> String {
        switch lord {
        case .sun: return "Su"
        case .moon: return "Mo"
        case .mars: return "Ma"
        case .mercury: return "Me"
        case .jupiter: return "Ju"
        case .venus: return "Ve"
        case .saturn: return "Sa"
        case .rahu: return "Ra"
        case .kethu: return "Ke"
        case .uranus: return "Ur"
        case .neptune: return "Ne"
        case .pluto: return "Pl"
        case .lagna: return "La"
        case .unknown: return "?"
        }
    }
}
