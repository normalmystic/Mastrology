// `.jhora` rendering for Vimsottari, including the rasi-bhukthi variation.
//
// The regular path reuses the shared graha-ring timeline helper with Vimsottari's
// `nak − seedStar + 3` adhipati seeding. The rasi-bhukthi variation is a 2-level
// timeline whose maha lord is the graha and whose antara is a rasi index cycling
// from the maha lord's sign, so it cannot use the plain graha-ring children.

import Foundation

extension VimsottariDasa: MixedDasaTimelineSource {
    public func mixedPeriods() throws -> [DasaPeriod<DasaLordValue>] {
        let horoscope = h
        let options = dasaOptions
        guard (1...27).contains(options.seedStar) else { throw DasaCalculationError.invalidSeedStar(options.seedStar) }
        guard horoscope.graha(.moon) != nil else { throw DasaCalculationError.missingBody("Moon") }

        let rasiBhukthi = definition.id == .rasiBhukthiVimsottari || options.useRasiBhukthiVariation
        if rasiBhukthi, options.depth != .antara {
            throw DasaCalculationError.unsupportedOption("JHora supports rasi-bhukthi Vimsottari only at antara depth.")
        }

        let seed = try JHoraSeedResolver.nakshatraSeedLongitude(in: horoscope, options: options)
        let profile = NakshatraDasaDefinition(
            id: .vimsottari,
            entrypoint: .getVimsottariDhasaBhukthi,
            seeding: .vimsottariAdhipati,
            childDivision: .proportional
        )

        if !rasiBhukthi {
            return try NakshatraDasaTimeline(lords: dasaLords).dasaPeriods(
                seed: seed,
                seedStar: options.seedStar,
                tithiIndex: options.tithiIndex,
                profile: profile,
                options: options
            ).map { period in
                DasaPeriod(
                    lords: period.lords.map(DasaLordValue.graha),
                    startOffset: period.startOffset,
                    durationYears: period.durationYears
                )
            }
        }

        let tribhagi = options.useTribhagiVariation
        let ring = tribhagi ? dasaLords.scaled(by: profile.tribhagiDurationFactor) : dasaLords
        let cycleCount = tribhagi ? profile.baseCycleCount * profile.tribhagiCycleMultiplier : profile.baseCycleCount
        let start = try DasaGrahaTimeline.start(
            seeding: profile.seeding,
            seed: seed,
            seedStar: options.seedStar,
            tithiIndex: options.tithiIndex,
            ring: ring
        )

        return try rasiBhukthiPaths(ring: ring, start: start, cycleCount: cycleCount, horoscope: horoscope)
    }

    private func rasiBhukthiPaths(
        ring: NakshatraDasaLordCycle,
        start: (lord: GrahaId, offset: Double),
        cycleCount: Int,
        horoscope: Horoscope
    ) throws -> [DasaPeriod<DasaLordValue>] {
        let rows = try RasiDasaChart.rows(from: horoscope)
        let orderedLords = ring.ordered.map(\.lord)
        let humanSpan = ring.totalLength

        var result: [DasaPeriod<DasaLordValue>] = []
        for cycle in 0..<cycleCount {
            let cycleOffset = Double(cycle) * humanSpan
            var cursor = start.offset + cycleOffset
            var lord = start.lord
            for _ in orderedLords {
                let mahaDuration = ring.length(of: lord)
                if let lordRasi = rows.first(where: { $0.id == DasaLordValue.grahaWireValue(lord) })?.sign {
                    let duration = mahaDuration / 12.0
                    var childCursor = cursor
                    let zeroBasedRasi = lordRasi - 1
                    for house in 0..<12 {
                        let rasi = (zeroBasedRasi + house) % 12
                        result.append(DasaPeriod(
                            lords: [
                                .graha(lord),
                                .rasi(ZodiacSign.Name(rawValue: rasi + 1) ?? .Unknown),
                            ],
                            startOffset: childCursor,
                            durationYears: duration
                        ))
                        childCursor += duration
                    }
                }
                cursor += mahaDuration
                lord = DasaGrahaTimeline.nextLord(after: lord, in: orderedLords, direction: 1)
            }
        }
        return result
    }
}
