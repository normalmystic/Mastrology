// `.jhora` period generation surface for the shared nakshatra-dasa timeline.
//
// The plan calls for `NakshatraDasaTimeline` to expose the N-level, multi-cycle,
// option-driven generator. The heavy recursion/seeding implementation remains in
// `DasaGrahaTimeline` so there is still one source for antardhasa ordering,
// next-lord rotation, child division and multi-cycle expansion.

import Foundation

public extension NakshatraDasaTimeline {
    func dasaPeriods(
        seed: Degree,
        seedStar: Int,
        tithiIndex: Int,
        profile: NakshatraDasaDefinition,
        options: VedicCalculationOptions.DasaCalcOptions,
        elapsedFractionOverride: Double? = nil
    ) throws -> [DasaPeriod<GrahaId>] {
        let tribhagi = options.useTribhagiVariation
        let ring = tribhagi ? lords.scaled(by: profile.tribhagiDurationFactor) : lords
        let cycleCount = tribhagi ? profile.baseCycleCount * profile.tribhagiCycleMultiplier : profile.baseCycleCount

 // JHora applies a module default only when the caller leaves the shared
 // option untouched; explicit caller options always win.
        let antardhasa = options.antardhasaOption == .sameForward
            ? profile.defaultAntardhasaOption
            : options.antardhasaOption

        let start = try DasaGrahaTimeline.start(
            seeding: profile.seeding,
            seed: seed,
            seedStar: seedStar,
            tithiIndex: tithiIndex,
            ring: ring,
            elapsedFractionOverride: elapsedFractionOverride
        )

        return DasaGrahaTimeline.periods(
            ring: ring,
            startLord: start.lord,
            startOffset: start.offset,
            childDivision: profile.childDivision,
            antardhasaOption: antardhasa,
            cycleCount: cycleCount,
            depth: options.depth.rawValue
        )
    }
}
