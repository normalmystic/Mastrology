
/// Base for chart-coupled Parashara graha dasas.
open class PlanetDasa: Dasa {
    public let h: Horoscope
    public var cycle: Int = 0

    public init(_ horoscope: Horoscope) {
        self.h = horoscope
    }

    public func MahaDasa(cycle: Int = 0) -> [DasaEntry] {
        self.cycle = cycle
        return mahaDasa()
    }

    open func mahaDasa() -> [DasaEntry] { [] }
    open func antarDasa(_ parent: DasaEntry) -> [DasaEntry] { [] }
    open func dasaLengthInYears() -> Double { 120 }
    open func entryDescription(_ entry: DasaEntry, start: Moment, end: Moment) -> String { "" }
    open func descriptionText() -> String { "" }

    public func getRemainingPeriod(
        _ moment: Moment,
        _ entry: DasaEntry,
        yearHelper: AstroYearHelper
    ) -> DasaRemainingPeriod? {
 // Reference throws NotImplementedException here; Swift returns nil for the
 // unavailable calendar realization instead of trapping library callers.
        nil
    }

    func grahaSign(_ id: GrahaId) -> ZodiacSign.Name? {
        h.graha(id).map { VedicPlanetAttributes.sign(of: $0) }
    }

    func shortName(_ id: GrahaId) -> String {
        NakshatraDasaTimeline.defaultShortName(id)
    }

    func displayName(_ id: GrahaId) -> String {
        h.graha(id)?.name ?? String(describing: id)
    }

    func numHousesBetween(_ from: ZodiacSign.Name, _ to: ZodiacSign.Name) -> Int {
        Varga.numHousesBetween(from.rawValue, to.rawValue)
    }

    func makeEntry(
        graha: GrahaId,
        start: Double,
        length: Double,
        level: Int,
        description: String
    ) -> DasaEntry {
        DasaEntry(dasa: self, graha: graha, startOffset: start, length: length, level: level, description: description)
    }
}
