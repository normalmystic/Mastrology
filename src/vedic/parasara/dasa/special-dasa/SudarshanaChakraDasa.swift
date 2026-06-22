
public struct SudarshanaChakraDasa: Dasa {
    public let h: Horoscope
    public var cycle: Int = 0

    public init(_ h: Horoscope, cycle: Int = 0) {
        self.h = h
        self.cycle = cycle
    }

    public func Description() -> String { "Sudarshana Chakra Dasa" }

    public func DasaLengthInYears() -> Double { 12 }

    public func MahaDasa() -> [DasaEntry] {
        guard let lagna = h.graha(.lagna) else { return [] }
        let lagnaSign = VedicPlanetAttributes.sign(of: lagna)
        var entries: [DasaEntry] = []
        var start = Double(cycle) * DasaLengthInYears()
        for i in 1...12 {
            let sign = JaiminiSignMath.add(lagnaSign, i)
            entries.append(DasaEntry(dasa: self, sign: sign, startOffset: start, length: 1, level: 1, description: String(describing: sign)))
            start += 1
        }
        return entries
    }

    public func AntarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        guard parent.sign != .Unknown else { return [] }
        var entries: [DasaEntry] = []
        var start = parent.startOffset
        let length = parent.length / 12.0
        for i in 1...12 {
            let sign = JaiminiSignMath.add(parent.sign, i)
            entries.append(DasaEntry(
                dasa: self,
                sign: sign,
                startOffset: start,
                length: length,
                level: parent.level + 1,
                description: parent.description + " \(sign.rawValue)"
            ))
            start += length
        }
        return entries
    }
}

// Routable through `VedicChart.dasa(.sudarshanaChakraNew)` — the traditional
// 12-year equal wheel, distinct from the JHora tuple-lord `sudarsana_chakra`.
// Matches the traditional reference (no JHora golden), so its id is in `DasaId.addedNewly`,
// not `DasaId.native`. `MahaDasa()` takes no cycle argument, so `timelineEntries()`
// is supplied explicitly.
extension SudarshanaChakraDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .sudarshanaChakraNew, entrypoint: .mahaDasa)]
    }
}
extension SudarshanaChakraDasa: DasaTimelineSourceContext {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        MahaDasa().map { $0.withParentDasa(definition.id) }
    }
}
