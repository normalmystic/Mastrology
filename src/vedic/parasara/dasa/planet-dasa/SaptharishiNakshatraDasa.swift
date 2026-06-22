//
// Saptharishi Nakshathra dasa: the 10 maha lords are the seed nakshatra and the
// nine preceding ones (mod 27), each 10 years, beginning at birth. Antardasas
// split a parent equally across the ten consecutive descending nakshatras from
// the parent lord. Lords here are nakshatra indices (0…26), not grahas.

public struct SaptharishiNakshatraDasa: NakshatraLordDasaTimelineSource {
    public let h: Horoscope

    public init(_ h: Horoscope) { self.h = h }

    private static let dhasaCount = 10
    private static let mahaDuration = 10.0

    public func nakshatraPeriods() throws -> [NakshatraLordDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let seed = try JHoraSeedResolver.nakshatraSeedLongitude(in: horoscope, options: options)
        let seedNak = Int(seed.value / Nakshatra27.arcLength)

        let tribhagi = options.useTribhagiVariation
        let cycleCount = tribhagi ? 3 : 1
        let mahaDuration = tribhagi ? Self.mahaDuration / 3.0 : Self.mahaDuration

        var maha: [DasaPeriodTree.Maha<Int>] = []
        var cursor = 0.0
        for _ in 0..<cycleCount {
            for index in 0..<Self.dhasaCount {
                let lord = FixNumber.withinRange_ExcludeUpper(seedNak - index, lower: 0, upper: 27)
                maha.append(.init(token: lord, startOffset: cursor, durationYears: mahaDuration))
                cursor += mahaDuration
            }
        }

        let leaves = DasaPeriodTree.expand(maha: maha, targetDepth: options.depth.rawValue) { parentLord, _, parentDuration in
            let ring = (0..<Self.dhasaCount).map {
                FixNumber.withinRange_ExcludeUpper(parentLord - $0, lower: 0, upper: 27)
            }
            let start = Self.startIndexAndDirection(parentLord: parentLord, ring: ring, option: options.antardhasaOption)
            let childDuration = parentDuration / Double(Self.dhasaCount)
            var children: [(token: Int, durationYears: Double)] = []
            var index = start.index
            for _ in 0..<Self.dhasaCount {
                children.append((ring[index], childDuration))
                index = FixNumber.withinRange_ExcludeUpper(index + start.direction, lower: 0, upper: ring.count)
            }
            return children
        }

        return leaves.map {
            NakshatraLordDasaPeriod(
                lords: $0.tokens.compactMap { index in
                    Nakshatra27.Name(rawValue: index + 1).map(Nakshatra27.init)
                },
                startOffset: $0.startOffset,
                durationYears: $0.durationYears
            )
        }
    }

    private static func startIndexAndDirection(
        parentLord: Int,
        ring: [Int],
        option: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption
    ) -> (index: Int, direction: Int) {
        let zero = ring.firstIndex(of: parentLord) ?? 0
        let count = ring.count
        switch option {
        case .sameForward: return (zero, 1)
        case .sameBackward: return (zero, -1)
        case .nextForward: return (FixNumber.withinRange_ExcludeUpper(zero + 1, lower: 0, upper: count), 1)
        case .nextBackward: return (FixNumber.withinRange_ExcludeUpper(zero + 1, lower: 0, upper: count), -1)
        case .previousForward: return (FixNumber.withinRange_ExcludeUpper(zero - 1, lower: 0, upper: count), 1)
        case .previousBackward: return (FixNumber.withinRange_ExcludeUpper(zero - 1, lower: 0, upper: count), -1)
        }
    }
}

extension SaptharishiNakshatraDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .saptharishiNakshathra, domain: .nakshatra, entrypoint: .getDhasaBhukthi, resultShape: .nakshatraLord)] } }
