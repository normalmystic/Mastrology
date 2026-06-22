
public struct KalachakraDasa: Dasa {
    public enum GroupType: Sendable {
        case savya
        case savyaMirrored
        case apasavya
        case apasavyaMirrored
    }

    public let h: Horoscope
    public var cycle: Int = 0

    private let savyaOrder: [ZodiacSign.Name]
    private let apasavyaOrder: [ZodiacSign.Name]

    public init(_ h: Horoscope, cycle: Int = 0) {
        self.h = h
        self.cycle = cycle
        var savya: [ZodiacSign.Name] = []
        var apasavya: [ZodiacSign.Name] = []
        let aquarius = ZodiacSign.Name.aquarius
        let sagittarius = ZodiacSign.Name.sagittarius
        for i in 1...12 {
            savya.append(JaiminiSignMath.add(aquarius, i))
            apasavya.append(JaiminiSignMath.add(sagittarius, i))
        }
        for i in 0..<12 {
            savya.append(JaiminiSignMath.lordsOtherSign(savya[i]))
            apasavya.append(JaiminiSignMath.lordsOtherSign(apasavya[i]))
        }
        self.savyaOrder = savya
        self.apasavyaOrder = apasavya
    }

    public func Description() -> String { "Kalachakra Dasa" }

    public func DasaLengthInYears() -> Double { 144 }

    public static func nakshatraToGroup(_ star: Nakshatra27.Name) -> GroupType {
        switch star {
        case .Aswini, .Krittika, .Punarvasu, .Aslesha, .Hasta, .Swati, .Moola, .UttaraShada, .PoorvaBhadra:
            return .savya
        case .Bharani, .Pushya, .Chittra, .PoorvaShada, .Revati:
            return .savyaMirrored
        case .Rohini, .Makha, .Vishaka, .Sravana:
            return .apasavya
        default:
            return .apasavyaMirrored
        }
    }

    public func lengthOfDasa(_ sign: ZodiacSign.Name) -> Double {
        switch sign {
        case .aries, .scorpio: return 7
        case .taurus, .libra: return 16
        case .gemini, .virgo: return 9
        case .cancer: return 21
        case .leo: return 5
        case .sagittarius, .pisces: return 10
        case .capricorn, .aquarius: return 4
        default:
            preconditionFailure("KalachakraDasa::DasaLength")
        }
    }

    public func MahaDasa() -> [DasaEntry] {
        guard let moon = h.graha(.moon) else { return [] }
        let group = Self.nakshatraToGroup(Nakshatra27(moon.longi.toNakshatra27Number()).code)
        let pada = moon.longi.toNakshatra27Pada()
        let order = (group == .savya || group == .savyaMirrored) ? savyaOrder : apasavyaOrder
        var offset: Int
        switch group {
        case .savya, .apasavya: offset = 0
        case .savyaMirrored, .apasavyaMirrored: offset = 12
        }
        offset = FixNumber.withinRange_ExcludeUpper((pada - 1) * 9 + offset, lower: 0, upper: 24)

        var entries: [DasaEntry] = []
        var dasaLengthSum = 0.0
        for i in 0..<9 {
            let index = FixNumber.withinRange_ExcludeUpper(offset + i, lower: 0, upper: 24)
            let sign = order[index]
            let length = lengthOfDasa(sign)
            entries.append(DasaEntry(dasa: self, sign: sign, startOffset: dasaLengthSum, length: length, level: 1, description: String(describing: sign)))
            dasaLengthSum += length
        }

        let offsetLength = moon.longi.toNakshatra27PadaPercentage() / 100.0 * dasaLengthSum
        return entries.map { entry in
            var adjusted = entry
            adjusted.startOffset -= offsetLength
            return adjusted
        }
    }

 /// Reference antardasa is TODO — returns empty.
    public func AntarDasa(_ parent: DasaEntry) -> [DasaEntry] { [] }
}

// Routable through `VedicChart.dasa(.kalachakraNew)` alongside the JHora
// `kalachakra` wave. Matches the traditional reference (no JHora golden), so its id is in
// `DasaId.addedNewly`, not `DasaId.native`. `MahaDasa()` takes no cycle argument, so
// `timelineEntries()` is supplied explicitly.
extension KalachakraDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .kalachakraNew, entrypoint: .mahaDasa)]
    }
}
extension KalachakraDasa: DasaTimelineSourceContext {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        MahaDasa().map { $0.withParentDasa(definition.id) }
    }
}
