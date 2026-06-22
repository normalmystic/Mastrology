
import Foundation

struct MuddaDasa: GrahaDasaTimelineSource {
    let h: Horoscope
    let definition: any DasaDefinition

    init(_ horoscope: Horoscope, definition: (any DasaDefinition)? = nil) {
        self.h = horoscope
        self.definition = definition ?? Self.definitions[0]
    }

    func grahaPeriods() throws -> [GrahaDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let ephemeris = horoscope.ctx.siderealEphemeris
        let jdAtBirth = ephemeris.julianDayUT(horoscope.moment)
        let yearDays = DasaYearDuration.days(
            for: options.yearDuration,
            at: horoscope.moment,
            context: horoscope.ctx,
            savanaMethod: options.savanaYearMethod
        )
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        guard let moon = chart.absoluteLongitude(ofPlanet: 1) else { return [] }

        let oneStar = 360.0 / 27.0
        let nak = Int(moon / oneStar)
        let remainder = moon - Double(nak) * oneStar
        let natalLord = Self.vimsottariLords[nak % Self.vimsottariLords.count]
        let lord = Self.varshaLords[(natalLord + options.years) % Self.varshaLords.count]
        let period = Self.varshaDays[lord] ?? 0.0
        let elapsedDays = (remainder / oneStar) * period
        let startJD = jdAtBirth + Double(options.years) * yearDays - elapsedDays

        let topSegments = Self.topSegments(startLord: lord, startJD: startJD, yearDays: yearDays)
        let depth = max(1, min(6, options.depth.rawValue))
        var rows: [GrahaDasaPeriod] = []

        func offset(_ jd: Double) -> Double {
            (jd - jdAtBirth) / yearDays
        }

        func rounded(_ value: Double, digits: Int) -> Double {
            let scale = pow(10.0, Double(digits))
            return (value * scale).rounded() / scale
        }

        func children(parentLord: Int, startJD: Double, durationDays: Double) -> [(lord: Int, startJD: Double, durationDays: Double)] {
            var result: [(lord: Int, startJD: Double, durationDays: Double)] = []
            var childLord = parentLord
            var cursor = startJD
            for _ in 0..<Self.varshaLords.count {
                let days = durationDays * ((Self.varshaDays[childLord] ?? 0.0) / 360.0)
                result.append((childLord, cursor, days))
                cursor += days
                childLord = Self.nextLord(after: childLord)
            }
            return result
        }

        func recurse(level: Int, parentLord: Int, startJD: Double, durationDays: Double, stack: [GrahaId]) {
            if level == depth {
                rows.append(GrahaDasaPeriod(
                    lords: stack,
                    startOffset: offset(startJD),
                    durationYears: rounded(durationDays, digits: depth + 1)
                ))
                return
            }

            for child in children(parentLord: parentLord, startJD: startJD, durationDays: durationDays) {
                recurse(
                    level: level + 1,
                    parentLord: child.lord,
                    startJD: child.startJD,
                    durationDays: child.durationDays,
                    stack: stack + [DasaLordValue.graha(fromIndex: child.lord) ?? .unknown]
                )
            }
        }

        for segment in topSegments {
            if depth == 1 {
                rows.append(GrahaDasaPeriod(
                    lords: [DasaLordValue.graha(fromIndex: segment.lord) ?? .unknown],
                    startOffset: offset(segment.startJD),
                    durationYears: rounded(segment.durationDays, digits: 2)
                ))
            } else if depth == 2 {
                for child in children(parentLord: segment.lord, startJD: segment.startJD, durationDays: segment.durationDays) {
                    rows.append(GrahaDasaPeriod(
                        lords: [
                            DasaLordValue.graha(fromIndex: segment.lord) ?? .unknown,
                            DasaLordValue.graha(fromIndex: child.lord) ?? .unknown,
                        ],
                        startOffset: offset(child.startJD),
                        durationYears: rounded(child.durationDays, digits: 2)
                    ))
                }
            } else {
                recurse(
                    level: 1,
                    parentLord: segment.lord,
                    startJD: segment.startJD,
                    durationDays: segment.durationDays,
                    stack: [DasaLordValue.graha(fromIndex: segment.lord) ?? .unknown]
                )
            }
        }

        return rows
    }

    private static func topSegments(startLord: Int, startJD: Double, yearDays: Double) -> [(lord: Int, startJD: Double, durationDays: Double)] {
        var result: [(Int, Double, Double)] = []
        var lord = startLord
        var cursor = startJD
        for _ in 0..<varshaLords.count {
            let days = (varshaDays[lord] ?? 0.0) * yearDays / 360.0
            result.append((lord, cursor, days))
            cursor += days
            lord = nextLord(after: lord)
        }
        return result
    }

    private static func nextLord(after lord: Int) -> Int {
        let index = varshaLords.firstIndex(of: lord) ?? 0
        return varshaLords[(index + 1) % varshaLords.count]
    }

    private static let vimsottariLords = [8, 5, 0, 1, 2, 7, 4, 6, 3]
    private static let varshaLords = [0, 1, 2, 7, 4, 6, 3, 8, 5]
    private static let varshaDays: [Int: Double] = [0: 18, 1: 30, 2: 21, 7: 54, 4: 48, 6: 57, 3: 51, 8: 21, 5: 60]
}

extension MuddaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [AnnualDasaDefinition(id: .mudda, domain: .annual, entrypoint: .muddaDhasaBhukthi), AnnualDasaDefinition(id: .varshaVimsottari, domain: .annual, entrypoint: .varshaVimsottariDhasaBhukthi)] } }
