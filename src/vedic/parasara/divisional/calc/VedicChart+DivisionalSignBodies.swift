//
// Divisional charts can append sign-only bodies (bhava arudhas, graha arudhas,
// varnadas) after computing graha varga placements.
//
// The calculators below work from `[GrahaId: Int]` varga placements instead of
// mutating a copied horoscope. This keeps the Swift implementation lightweight
// while preserving chart-level behavior.

public extension VedicChart {
    func divisionalSignBodies(
        _ chart: DivisionalChart,
        includeBhavaArudhas: Bool = true,
        includeGrahaArudhas: Bool = true,
        includeVarnadas: Bool = true
    ) -> [VedicSignBody] {
        let placements = divisionalChart(chart).asSignNumbers
 // Varnadas need Hora Lagna projected into the same divisional chart as
 // the grahas. If Hora Lagna is absent, varnadas are skipped.
        let horaLagnaSign = horoscope.bodies
            .compactMap { $0 as? VedicSpecialBody }
            .first { $0.code == .specialLagna(.hora) }
            .map { chart.sign(of: $0.sidereal.longitude) }
            .flatMap(ZodiacSign.Name.init(rawValue:))

        var result: [VedicSignBody] = []
        if includeBhavaArudhas {
            result += DivisionalBhavaArudhaCalculator.bodies(placements: placements, horoscope: horoscope)
        }
        if includeGrahaArudhas {
            result += DivisionalGrahaArudhaCalculator.bodies(placements: placements)
        }
        if includeVarnadas {
            result += DivisionalVarnadaCalculator.bodies(placements: placements, horaLagnaSign: horaLagnaSign)
        }
        return result
    }
}
