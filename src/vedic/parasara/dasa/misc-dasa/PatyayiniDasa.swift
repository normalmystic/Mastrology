
import Foundation

struct PatyayiniDasa: GrahaDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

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
        let weighted = try Self.weights(from: chart)
        let lords = weighted.map(\.lord)
        let weights = Dictionary(uniqueKeysWithValues: weighted.map { ($0.lord, $0.weight) })
        let depth = max(1, min(6, options.depth.rawValue))
        var rows: [GrahaDasaPeriod] = []

        func offset(_ jd: Double) -> Double {
            (jd - jdAtBirth) / yearDays
        }

        func recurse(level: Int, parentIndex: Int, startJD: Double, years: Double, stack: [GrahaId]) {
            if level == depth {
                rows.append(GrahaDasaPeriod(lords: stack, startOffset: offset(startJD), durationYears: years))
                return
            }

            var cursor = startJD
            for step in 0..<lords.count {
                let index = (parentIndex + step) % lords.count
                let child = lords[index]
                let childYears = years * (weights[child] ?? 0.0)
                recurse(level: level + 1, parentIndex: index, startJD: cursor, years: childYears, stack: stack + [child])
                cursor += childYears * yearDays
            }
        }

        var cursor = jdAtBirth
        for (index, lord) in lords.enumerated() {
            let years = weights[lord] ?? 0.0
            if depth == 1 {
                rows.append(GrahaDasaPeriod(lords: [lord], startOffset: offset(cursor), durationYears: years))
            } else {
                recurse(level: 1, parentIndex: index, startJD: cursor, years: years, stack: [lord])
            }
            cursor += years * yearDays
        }

        return rows
    }

    private static func weights(from chart: RasiDasaChart) throws -> [(lord: GrahaId, weight: Double)] {
        let rows = chart.rows.dropLast(2).sorted { left, right in
            left.longitudeInSign < right.longitudeInSign
        }
        guard let first = rows.first else { return [] }

        var arcs: [(GrahaId, Double)] = []
        if let lord = DasaLordValue.graha(fromWireValue: first.id) {
            arcs.append((lord, first.longitudeInSign))
        }
        let ordered = Array(rows)
        for index in ordered.indices.dropFirst() {
            guard let lord = DasaLordValue.graha(fromWireValue: ordered[index].id) else { continue }
            arcs.append((lord, ordered[index].longitudeInSign - ordered[index - 1].longitudeInSign))
        }
        let total = arcs.reduce(0.0) { $0 + $1.1 }
        guard total > 0 else { return [] }
        return arcs.map { ($0.0, $0.1 / total) }
    }
}

extension PatyayiniDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [AnnualDasaDefinition(id: .patyayini, domain: .annual, entrypoint: .getDhasaBhukthi)] } }
