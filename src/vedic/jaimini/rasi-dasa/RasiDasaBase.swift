
public class RasiDasaBase: RasiDasa {
    public let h: Horoscope
    public var cycle: Int = 0

    public var seedRasi: ZodiacSign.Name = .Unknown
    public var seedHouse: Int = 1
    public var coLordAqu: GrahaId = .saturn
    public var coLordSco: GrahaId = .mars
    public var seventhStrengths: [OrderedZodiacHouses] = Array(repeating: OrderedZodiacHouses(), count: 6)
    public var saturnExceptions = OrderedZodiacHouses()
    public var ketuExceptions = OrderedZodiacHouses()

    private let rasiRules: RasiStrengthList

    public init(_ horoscope: Horoscope, rasiRules: RasiStrengthList = []) {
        self.h = horoscope
        self.rasiRules = rasiRules
        recalculate()
    }

    public init(_ horoscope: Horoscope) {
        self.h = horoscope
        self.rasiRules = []
        recalculate()
    }

    public func recalculate() {
        calculateCoLords()
        calculateExceptions()
        calculateSeed()
        if !rasiRules.isEmpty {
            calculateSeventhStrengths()
        }
    }

    public func seedSign() -> ZodiacSign.Name {
        JaiminiSignMath.add(seedRasi, seedHouse)
    }

    public func calculateSeed() {
        seedRasi = sign(of: .lagna) ?? .Unknown
        seedHouse = 1
    }

    public func calculateCoLords() {
        let finder = FindStronger(h, grahaRules: FindStronger.rulesStrongerCoLord(in: h))
        coLordAqu = finder.strongerGraha(.saturn, .rahu, simpleLord: true)
        coLordSco = finder.strongerGraha(.mars, .kethu, simpleLord: true)
    }

    public func calculateExceptions() {
        ketuExceptions = OrderedZodiacHouses()
        saturnExceptions = OrderedZodiacHouses()

        guard let ketuSign = sign(of: .kethu), let saturnSign = sign(of: .saturn) else { return }

        if ketuSign != saturnSign {
            ketuExceptions.houses = [ketuSign]
            saturnExceptions.houses = [saturnSign]
        } else {
            let finder = FindStronger(h, grahaRules: [.longitude])
            let stronger = finder.strongerGraha(.saturn, .kethu, simpleLord: false)
            if stronger == .kethu {
                ketuExceptions.houses = [ketuSign]
            } else {
                saturnExceptions.houses = [saturnSign]
            }
        }
    }

    public func findStrongerRasi(_ strengths: [OrderedZodiacHouses], _ first: ZodiacSign.Name, _ second: ZodiacSign.Name) -> ZodiacSign.Name {
        for group in strengths {
            for sign in group.houses {
                if sign == first { return first }
                if sign == second { return second }
            }
        }
        return first
    }

    public func ketuExceptionApplies(_ sign: ZodiacSign.Name) -> Bool {
        ketuExceptions.houses.contains(sign)
    }

    public func saturnExceptionApplies(_ sign: ZodiacSign.Name) -> Bool {
        saturnExceptions.houses.contains(sign)
    }

    public func calculateSeventhStrengths() {
        let finder = FindStronger(h, rasiRules: rasiRules)
        for index in 0..<6 {
            let first = JaiminiSignMath.add(.aries, index + 1)
            let second = JaiminiSignMath.add(first, 7)
            var ordered = OrderedZodiacHouses()
            if finder.cmpRasi(first, second) {
                ordered.houses = [first, second]
            } else {
                ordered.houses = [second, first]
            }
            seventhStrengths[index] = ordered
        }
    }

    public func copyOptions(from other: RasiDasaBase) {
        coLordAqu = other.coLordAqu
        coLordSco = other.coLordSco
        seedRasi = other.seedRasi
        seedHouse = other.seedHouse
        for index in 0..<6 {
            seventhStrengths[index] = other.seventhStrengths[index].clone()
        }
        ketuExceptions = other.ketuExceptions.clone()
        saturnExceptions = other.saturnExceptions.clone()
    }

    public func lord(of sign: ZodiacSign.Name) -> GrahaId {
        switch sign {
        case .aquarius: return coLordAqu
        case .scorpio: return coLordSco
        default: return VedicLookup.SimpleLordOfZodiacHouse(sign)
        }
    }

    public func planetLord(of sign: ZodiacSign.Name) -> GrahaId {
        PlanetLords.lordOfZodiacHouse(sign, in: h)
    }

    public func signDescription(_ sign: ZodiacSign.Name) -> String {
        String(describing: sign)
    }

    public func sign(of graha: GrahaId) -> ZodiacSign.Name? {
        guard let body = h.graha(graha) else { return nil }
        return body.sidereal.sign?.code ?? body.sidereal.longitude.toZodiacSignCode()
    }

    public func makeEntry(
        sign: ZodiacSign.Name,
        start: Double,
        length: Double,
        level: Int,
        description: String,
        dasa: any Dasa
    ) -> DasaEntry {
        DasaEntry(dasa: dasa, sign: sign, startOffset: start, length: length, level: level, description: description)
    }

    public func applyCycleOffset(_ entries: inout [DasaEntry], cycleLengthInYears: Double) {
        let offset = Double(cycle) * cycleLengthInYears
        for index in entries.indices {
            entries[index].startOffset += offset
        }
    }

 // MARK: - Unimplemented in Reference base

    public func MahaDasa(cycle: Int = 0) -> [DasaEntry] {
        self.cycle = cycle
        return mahaDasa()
    }

    open func mahaDasa() -> [DasaEntry] { [] }
    open func antarDasa(_ parent: DasaEntry) -> [DasaEntry] { [] }
    open func dasaLengthInYears() -> Double { 144 }
    open func entryDescription(_ entry: DasaEntry, start: Moment, end: Moment) -> String { "" }
    open func descriptionText() -> String { "" }
}
