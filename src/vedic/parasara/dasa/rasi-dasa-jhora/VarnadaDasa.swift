
import Foundation

struct VarnadaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let hora = try Self.horaLagna(in: horoscope, chart: options.divisionalChart)
        let varnada = try Self.varnadaLagna(
            in: horoscope,
            chart: chart,
            horaLagna: hora
        )
        let seed = chart.strongerRasi(chart.ascendantHouse, hora.sign)
        let topOrder = RasiDasaSupport.evenSigns.contains(seed)
            ? (0..<12).map { (seed + 12 - $0) % 12 }
            : (0..<12).map { (seed + $0) % 12 }

        return Self.periods(topOrder: topOrder, varnadaLagna: varnada.sign, depth: options.depth.rawValue)
    }

    private static func horaLagna(in horoscope: Horoscope, chart: DivisionalChart) throws -> (sign: Int, longitudeInSign: Double) {
        var sunriseOptions = EphemerisOptions()
        sunriseOptions.SunrisePositionType = .TrueDiscCenter
        let sunriseEphemeris = SwissEphemeris(config: sunriseOptions)
        let sunTime = SunTime(moment: horoscope.moment, ephemeris: sunriseEphemeris)
        let sunriseMoment = Self.localMoment(on: horoscope.moment, hour: sunTime.sunrise)
        let sunriseSun = horoscope.ctx.siderealEphemeris.position(for: .sun, at: sunriseMoment)
        let timeDiffMinutes = (horoscope.moment.doubleValue - sunTime.sunrise) * 60.0
        let specialLongitude = Degree(sunriseSun.longitude.value + timeDiffMinutes * 0.5)
 // JHora's drik.hora_lagna uses swe.BIT_HINDU_RISING; keep the Varnada
 // anchor local so shared Swift special-lagna semantics remain unchanged.
        let sign = (chart.sign(of: specialLongitude) + 10) % 12
        return (sign, chart.position(of: specialLongitude).bodyLongitudeOffset)
    }

    private static func localMoment(on moment: Moment, hour: Double) -> Moment {
        let normalized = ((hour.truncatingRemainder(dividingBy: 24.0)) + 24.0).truncatingRemainder(dividingBy: 24.0)
        let wholeHours = Int(normalized)
        let minuteValue = (normalized - Double(wholeHours)) * 60.0
        let wholeMinutes = Int(minuteValue)
        let seconds = Int(round((minuteValue - Double(wholeMinutes)) * 60.0))
        return Moment(moment.year, moment.month, moment.day, wholeHours, wholeMinutes, seconds, moment.place)
    }

    private static func varnadaLagna(
        in horoscope: Horoscope,
        chart: RasiDasaChart,
        horaLagna: (sign: Int, longitudeInSign: Double)
    ) throws -> (sign: Int, longitudeInSign: Double) {
        let lagna = chart.ascendantHouse
        let lagnaIsOdd = RasiDasaSupport.oddSigns.contains(lagna)
        let count1 = lagnaIsOdd
            ? RasiDasaSupport.countRasis(0, lagna, direction: 1)
            : RasiDasaSupport.countRasis(11, lagna, direction: -1)

        let horaIsOdd = RasiDasaSupport.oddSigns.contains(horaLagna.sign)
        let count2 = horaIsOdd
            ? RasiDasaSupport.countRasis(0, horaLagna.sign, direction: 1)
            : RasiDasaSupport.countRasis(11, horaLagna.sign, direction: -1)

        let count = horaIsOdd == lagnaIsOdd
            ? (count1 + count2) % 12
            : (max(count1, count2) - min(count1, count2)) % 12
        let varnada = lagnaIsOdd
            ? RasiDasaSupport.countRasis(1, count, direction: 1) - 1
            : RasiDasaSupport.countRasis(12, count, direction: -1) - 1
        return (varnada, chart.ascendantLongitude.map { $0 - Double(lagna) * 30.0 } ?? 0.0)
    }

    private static func periods(topOrder: [Int], varnadaLagna: Int, depth: Int) -> [RasiDasaPeriod] {
        let normalizedDepth = max(1, min(6, depth))
        var rows: [RasiDasaPeriod] = []
        var offset = 0.0

        func expand(stack: [Int], start: Double, years: Double, level: Int) -> Double {
            if level >= normalizedDepth {
                rows.append(RasiDasaPeriod(
                    lords: stack.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                    startOffset: start,
                    durationYears: years
                ))
                return start + years
            }
            let parent = stack.last ?? 0
            var cursor = start
            for child in (0..<12).map({ (parent + $0) % 12 }) {
                cursor = expand(stack: stack + [child], start: cursor, years: years / 12.0, level: level + 1)
            }
            return cursor
        }

        for sign in topOrder {
            let years = Double((sign - varnadaLagna + 12) % 12)
            offset = expand(stack: [sign], start: offset, years: years, level: 1)
        }
        return rows
    }
}

extension VarnadaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .varnada, entrypoint: .getDhasaAntardhasa)] } }
