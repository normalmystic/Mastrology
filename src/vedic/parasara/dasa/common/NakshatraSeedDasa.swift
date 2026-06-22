// mode. A conforming dasa supplies its lord ring (`dasaLords`, already present
// for `.traditional`) and a `NakshatraDasaDefinition`; the shared default below applies
// JHora's tribhagi scaling, seed-star resolution, seeding and recursion. The
// `.traditional` paths of these structs are untouched.

import Foundation

public protocol NakshatraSeedDasa: GrahaDasaTimelineSource {
    var dasaLords: NakshatraDasaLordCycle { get }
    var definition: NakshatraDasaDefinition { get }
}

public extension NakshatraSeedDasa {
    func grahaPeriods() throws -> [DasaPeriod<GrahaId>] {
        let horoscope = h
        let options = dasaOptions
        let profile = definition
        let defaultSeedStar = VedicCalculationOptions.DasaCalcOptions().seedStar
        let seedStar = options.seedStar == defaultSeedStar ? profile.defaultSeedStar : options.seedStar

        let seed: Degree
        let elapsedFractionOverride: Double?
        if case .element(let source, _, _) = profile.seeding {
            seed = try Self.elementSeed(source: source, in: horoscope)
            if source == .tithi {
                elapsedFractionOverride = JHoraTithiTiming
                    .birthSpan(at: horoscope.moment, context: horoscope.ctx, tithiIndex: options.tithiIndex)
                    .elapsedFraction(at: horoscope.moment.doubleValue)
            } else {
                elapsedFractionOverride = nil
            }
        } else {
            guard (1...27).contains(seedStar) else { throw DasaCalculationError.invalidSeedStar(seedStar) }
            seed = try JHoraSeedResolver.nakshatraSeedLongitude(in: horoscope, options: options)
            elapsedFractionOverride = nil
        }

        return try NakshatraDasaTimeline(lords: dasaLords).dasaPeriods(
            seed: seed,
            seedStar: seedStar,
            tithiIndex: options.tithiIndex,
            profile: profile,
            options: options,
            elapsedFractionOverride: elapsedFractionOverride
        )
    }

    private static func elementSeed(
        source: NakshatraDasaDefinition.ElementSource,
        in horoscope: Horoscope
    ) throws -> Degree {
        guard let moon = horoscope.graha(.moon) else { throw DasaCalculationError.missingBody("Moon") }
        guard let sun = horoscope.graha(.sun) else { throw DasaCalculationError.missingBody("Sun") }
        switch source {
        case .yoga:
            return sun.sidereal.longitude.add(moon.sidereal.longitude)
        case .tithi, .karana:
            return moon.sidereal.longitude.sub(sun.sidereal.longitude)
        }
    }
}
