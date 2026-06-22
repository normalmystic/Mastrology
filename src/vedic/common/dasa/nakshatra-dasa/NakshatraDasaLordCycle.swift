//
// The ordered ring of dasa lords with their period lengths (e.g. Vimsottari's
// Sun 6, Moon 10, … Venus 20 = 120 years). Built on the 
// ``PlanetCycleList`` so the "start the cycle from this lord" rotation is shared
// with the sub-lord and day-timing cycles.

import Foundation

public struct NakshatraDasaLordCycle {
    private var ring = PlanetCycleList<DasaLord>()

 /// Sum of all maha dasa lengths — the full cycle length (120 for Vimsottari).
    public private(set) var totalLength: Double = 0

    public init() {}

    public var count: Int { ring.count }

 /// Appends a lord and accumulates the total. 
    public mutating func add(_ lord: GrahaId, length: Double) {
        ring.add(DasaLord(lord: lord, length: length))
        totalLength += length
    }

 /// The maha dasa length of `lord`, or 0 if it is not in the cycle.
    public func length(of lord: GrahaId) -> Double {
        ring[lord]?.length ?? 0
    }

 /// The lords in cycle order beginning at `lord`, wrapping once around.
    public func slots(startingFrom lord: GrahaId) -> [DasaLord] {
        var rotated = ring
        rotated.startingLord = lord
        return rotated.slotsInOrder
    }

 /// The lords in their natural insertion order (the order `add` was called).
    public var ordered: [DasaLord] { ring.slotsInOrder }

 /// A copy with every maha length multiplied by `factor`, used by JHora's
 /// tribhagi variation. Durations are rounded to 1e-6 to match JHora's own
 /// `round(x, 6)` so timelines stay bit-identical.
    public func scaled(by factor: Double) -> NakshatraDasaLordCycle {
        var copy = NakshatraDasaLordCycle()
        for slot in ordered {
            let scaled = (slot.length * factor * 1_000_000.0).rounded() / 1_000_000.0
            copy.add(slot.lord, length: scaled)
        }
        return copy
    }
}

enum NakshatraDasaLordLookup {
 /// Nakshatra lord from an anchor star and lord ring. // from the reference anchored dasa tables
    static func lord(of star: Nakshatra27.Name,
                     anchoredAt anchor: Nakshatra27.Name,
                     in lords: [GrahaId],
                     reverse: Bool = false) -> GrahaId {
        let diff = reverse
            ? FixNumber.withinRange(anchor.rawValue - star.rawValue,
                                    lower: Nakshatra27.Name.Aswini.rawValue,
                                    upper: Nakshatra27.Name.Revati.rawValue)
            : FixNumber.withinRange(star.rawValue - anchor.rawValue,
                                    lower: Nakshatra27.Name.Aswini.rawValue,
                                    upper: Nakshatra27.Name.Revati.rawValue)
        return lords[diff % lords.count]
    }
}
