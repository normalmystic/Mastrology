
import Foundation

public enum JHoraSeedResolver {
    public enum SeedError: Error, CustomStringConvertible, Sendable {
        case missingBody(String)

        public var description: String {
            switch self {
            case .missingBody(let body): return "Missing seed body \(body)."
            }
        }
    }

    public static func chartElementLongitude(
        in horoscope: Horoscope,
        startingBody: VedicCalculationOptions.DasaCalcOptions.DasaStartingBody,
        divisionalChart: DivisionalChart = .rasi
    ) throws -> Degree {
        switch startingBody {
        case .planet(let graha):
            return try divisionalLongitude(of: graha, in: horoscope, chart: divisionalChart)
        case .lagna:
            return try divisionalLongitude(of: .lagna, in: horoscope, chart: divisionalChart)
        case .maandi:
            return try divisionalLongitude(of: specialLongitude(.kalaVela(.maandi), in: horoscope), chart: divisionalChart)
        case .gulika:
            return try divisionalLongitude(of: specialLongitude(.kalaVela(.gulika), in: horoscope), chart: divisionalChart)
        case .trisphuta:
            return try divisionalLongitude(of: triSphuta(in: horoscope), chart: divisionalChart)
        case .bhriguBindu:
            return try divisionalLongitude(of: bhriguBindu(in: horoscope), chart: divisionalChart)
        case .indu:
            return try divisionalLongitude(of: specialLongitude(.specialLagna(.indu), in: horoscope), chart: divisionalChart)
        case .pranapada:
            return try divisionalLongitude(of: specialLongitude(.specialLagna(.pranapada), in: horoscope), chart: divisionalChart)
        }
    }

    public static func nakshatraSeedLongitude(
        in horoscope: Horoscope,
        options: VedicCalculationOptions.DasaCalcOptions
    ) throws -> Degree {
        let base = try chartElementLongitude(
            in: horoscope,
            startingBody: options.dhasaStartingBody,
            divisionalChart: options.divisionalChart
        )
        let offset = Double(options.starPositionFromMoon.rawValue - 1) * Nakshatra27.arcLength
        return base.add(offset)
    }

    private static func divisionalLongitude(
        of graha: GrahaId,
        in horoscope: Horoscope,
        chart: DivisionalChart
    ) throws -> Degree {
        try divisionalLongitude(
            of: grahaLongitude(graha, in: horoscope),
            chart: chart
        )
    }

    private static func divisionalLongitude(
        of longitude: Degree,
        chart: DivisionalChart
    ) throws -> Degree {
        let sign = chart.sign(of: longitude)
        return Degree(Double(sign - 1) * 30.0 + longitude.value - longitude.toZodiacSignBase())
    }

    private static func grahaLongitude(_ graha: GrahaId, in horoscope: Horoscope) throws -> Degree {
        guard let longitude = horoscope.graha(graha)  else {
            throw SeedError.missingBody(graha.rawValue)
        }
        return longitude.sidereal.longitude
    }

    private static func specialLongitude(_ code: VedicSpecialBody.Code, in horoscope: Horoscope) throws -> Degree {
        guard let body = VedicChart(horoscope).specialBodies(in: [code]).first else {
            throw SeedError.missingBody(code.rawValue)
        }
        return body.sidereal.longitude
    }

    private static func triSphuta(in horoscope: Horoscope) throws -> Degree {
        let lagna = try grahaLongitude(.lagna, in: horoscope)
        let moon = try grahaLongitude(.moon, in: horoscope)
        let gulika = try specialLongitude(.kalaVela(.gulika), in: horoscope)
        return lagna.add(moon).add(gulika)
    }

    private static func bhriguBindu(in horoscope: Horoscope) throws -> Degree {
        guard let moon = horoscope.graha(.moon) else { throw SeedError.missingBody("moon") }
        guard let rahu = horoscope.graha(.rahu) else { throw SeedError.missingBody("rahu") }
        return BhriguBindu(moon: moon, rahu: rahu).sidereal.longitude
    }
}
