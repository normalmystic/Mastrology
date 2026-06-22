//
// The Vimsottari sub-lord ring: the nine grahas in dasa order, each carrying its
// dasa length in years (totalling 120). This drives both the 9-way proportional
// subdivision of a nakshatra (``Nakshatra27SubMap``) and KP sub/sub-sub lords.

import Foundation

/// A single Vimsottari sub-lord: a graha and its dasa length in years.
public struct NakshatraSubLordPeriodInfo: PlanetCycleItem {
    public let lord: GrahaId
    public let dasaLength: Double
}

/// The Vimsottari sub-lord ring (Sun 6, Moon 10, Mars 7, Rahu 18, Jupiter 16,
/// Saturn 19, Mercury 17, Ketu 7, Venus 20 — total 120 years).
public struct NakshatraSubLordCycle {
    private var ring = PlanetCycleList<NakshatraSubLordPeriodInfo>()

 /// Total of all dasa lengths — 120 years for the standard Vimsottari sequence.
    public private(set) var totalDasaLength: Double = 0

 /// The lord at which ``slotsInOrder`` begins.
    public var startingLord: GrahaId {
        get { ring.startingLord }
        set { ring.startingLord = newValue }
    }

    public var count: Int { ring.count }

    public var slotsInOrder: [NakshatraSubLordPeriodInfo] { ring.slotsInOrder }

    public subscript(lord: GrahaId) -> NakshatraSubLordPeriodInfo? { ring[lord] }

 /// The dasa length in years for `lord`, or 0 if not in the ring.
    public func dasaLength(of lord: GrahaId) -> Double {
        ring[lord]?.dasaLength ?? 0
    }

    public init() {
        add(.sun, 6)
        add(.moon, 10)
        add(.mars, 7)
        add(.rahu, 18)
        add(.jupiter, 16)
        add(.saturn, 19)
        add(.mercury, 17)
        add(.kethu, 7)
        add(.venus, 20)
    }

    private mutating func add(_ lord: GrahaId, _ dasaLength: Double) {
        ring.add(NakshatraSubLordPeriodInfo(lord: lord, dasaLength: dasaLength))
        totalDasaLength += dasaLength
    }
}
