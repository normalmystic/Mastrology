
import Foundation

public enum JHoraSolarAndRetrograde {
    enum HeuristicRetrogradeComparison {
        case inclusiveSeparation
        case strictUnwrappedRange
    }

    public static func nextSolarDate(
        jdAtBirth: Double,
        place: Place,
        context: any Context,
        years: Int = 1,
        months: Int = 1,
        sixtyHours: Int = 1,
        sookshma: Int = 1,
        prana: Int = 1,
        dehantar: Int = 1,
        useSidereal: Bool = false
    ) -> Double {
        SolarReturnTransit.nextSolarDate(
            jdAtBirth: jdAtBirth,
            place: place,
            context: context,
            years: years,
            months: months,
            sixtyHours: sixtyHours,
            sookshma: sookshma,
            prana: prana,
            dehantar: dehantar,
            useSidereal: useSidereal
        )
    }

    public static func planetsInRetrograde(
        jd: Double,
        place: Place,
        ephemeris: any Ephemeris
    ) -> [GrahaId] {
        var result: [GrahaId] = []
        let bodies: [GrahaId] = [.mars, .mercury, .jupiter, .venus, .saturn, .rahu]
        for body in bodies {
            let state = EphemerisSearch.bodyState(for: body, at: jd, ephemeris: ephemeris, place: place)
            if state.numericSpeed < 0 {
                result.append(body)
                if body == .rahu { result.append(.kethu) }
            }
        }
        return result
    }

    public static func heuristicRetrogradePlanets(from rows: [RasiChartRow]) -> [GrahaId] {
        guard let sun = rows.first(where: { $0.graha == .sun }) else { return [] }
        return heuristicRetrogradePlanetIndices(sunLongitude: sun.absoluteLongitude) { planet in
            guard let graha = DasaLordValue.graha(fromIndex: planet) else { return nil }
            return rows.first { $0.graha == graha }?.absoluteLongitude
        }.compactMap { DasaLordValue.graha(fromIndex: $0) }
    }

    static func heuristicRetrogradePlanetIndices(
        sunLongitude: Double,
        comparison: HeuristicRetrogradeComparison = .inclusiveSeparation,
        longitudeOfPlanet: (Int) -> Double?
    ) -> [Int] {
        heuristicRetrogradeLimits.keys.sorted().filter { planet in
            guard let longitude = longitudeOfPlanet(planet),
                  let limit = heuristicRetrogradeLimits[planet]
            else { return false }

            switch comparison {
            case .inclusiveSeparation:
                let separation = positiveArc(from: sunLongitude, to: longitude)
                return separation >= limit.lower && separation <= limit.upper
            case .strictUnwrappedRange:
                let lower = positiveArc(from: 0.0, to: sunLongitude + 360.0 + limit.lower)
                var upper = positiveArc(from: 0.0, to: sunLongitude + 360.0 + limit.upper)
                if upper < lower { upper += 360.0 }
                return longitude > lower && longitude < upper
            }
        }
    }

    private static func positiveArc(from start: Double, to end: Double) -> Double {
        FixNumber.withinRange_ExcludeUpper(end - start, lower: 0.0, upper: 360.0)
    }

    private static let heuristicRetrogradeLimits: [Int: (lower: Double, upper: Double)] = [
        2: (164.0, 196.0),
        3: (144.0, 216.0),
        4: (130.0, 230.0),
        5: (163.0, 197.0),
        6: (115.0, 245.0),
    ]
}
