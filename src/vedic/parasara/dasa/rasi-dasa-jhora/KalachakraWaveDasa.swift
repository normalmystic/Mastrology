//
// Kālachakra Daśā. The Moon's nakshatra/pāda selects a savya/apasavya group and
// a 9-sign cycle; the Mahā sequence rotates from the sign reached at birth (with
// the first Mahā scaled by the pāda fraction still to elapse) and continues into
// the next pāda's cycle; antardasa rotates the owning pāda's cycle from each
// parent and splits proportionally to the per-sign year weights.

import Foundation

struct KalachakraWaveDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue
        let moonLong = chart.absoluteLongitude(ofPlanet: 1) ?? 0.0

        let periods = Self.dhasaProgression(moonLongitude: moonLong)

        var rows: [RasiDasaPeriod] = []
        var offset = 0.0
        for period in periods {
            offset = expand(
                stack: [period.sign],
                start: offset,
                years: period.years,
                groupIndex: period.groupIndex,
                paadha: period.paadha,
                level: 1,
                depth: depth,
                into: &rows
            )
        }
        return rows
    }

    private func expand(
        stack: [Int],
        start: Double,
        years: Double,
        groupIndex: Int,
        paadha: Int,
        level: Int,
        depth: Int,
        into rows: inout [RasiDasaPeriod]
    ) -> Double {
        if level >= depth {
            rows.append(RasiDasaPeriod(
                lords: stack.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                startOffset: start,
                durationYears: years
            ))
            return start + years
        }
        let cycle = Self.rotate(Self.cycle(group: groupIndex, paadha: paadha), toStartAt: stack[stack.count - 1])
        let weights = cycle.map { Double(Self.dhasaDuration[$0]) }
        let total = weights.reduce(0, +)
        var cursor = start
        for (index, child) in cycle.enumerated() {
            let childYears = total == 0 ? 0 : years * (weights[index] / total)
            cursor = expand(
                stack: stack + [child],
                start: cursor,
                years: childYears,
                groupIndex: groupIndex,
                paadha: paadha,
                level: level + 1,
                depth: depth,
                into: &rows
            )
        }
        return cursor
    }

 // MARK: - Progression (PVR book / default)

    private struct MahaPeriod {
        let sign: Int
        let groupIndex: Int
        let paadha: Int
        let years: Double
    }

    private static func dhasaProgression(moonLongitude: Double) -> [MahaPeriod] {
        let oneStar = 360.0 / 27.0
        let onePaadha = 360.0 / 108.0
        let longitude = moonLongitude.truncatingRemainder(dividingBy: 360.0)
        let normalized = longitude < 0 ? longitude + 360.0 : longitude

        let nakshatra = Int(normalized / oneStar)
        let paadha = Int(normalized.truncatingRemainder(dividingBy: oneStar) / onePaadha)
        let groupIndex = group(forNakshatra: nakshatra)

        let cycle0 = cycle(group: groupIndex, paadha: paadha)
        let param0 = Double(paramayush[groupIndex][paadha])
        let durations0 = cycle0.map { Double(dhasaDuration[$0]) }

        let nakStart = Double(nakshatra) * oneStar + Double(paadha) * onePaadha
        let nakFraction = (normalized - nakStart) / onePaadha

        var cumulative: [Double] = []
        var running = 0.0
        for value in durations0 { running += value; cumulative.append(running) }

        let completed = nakFraction * param0
        let birthIndex = cumulative.firstIndex { $0 > completed } ?? (cumulative.count - 1)
        let remaining = cumulative[birthIndex] - completed

        var nextGroup = groupIndex
        let nextPaadha = (paadha + 1) % 4
        if paadha == 3 { nextGroup = [0: 1, 1: 0, 2: 3, 3: 2][groupIndex] ?? groupIndex }

        let cycle1 = cycle(group: nextGroup, paadha: nextPaadha)
        let progression = Array(cycle0[birthIndex...]) + Array(cycle1[..<birthIndex])
        var mahaYears = progression.map { Double(dhasaDuration[$0]) }
        if !mahaYears.isEmpty { mahaYears[0] = remaining }

        let splitAt = cycle0.count - birthIndex

        return progression.enumerated().map { index, sign in
            let useNext = index >= splitAt
            return MahaPeriod(
                sign: sign,
                groupIndex: useNext ? nextGroup : groupIndex,
                paadha: useNext ? nextPaadha : paadha,
                years: mahaYears[index]
            )
        }
    }

    private static func group(forNakshatra nak: Int) -> Int {
        if savyaStars1.contains(nak) { return 0 }
        if savyaStars2.contains(nak) { return 1 }
        if apasavyaStars1.contains(nak) { return 2 }
        return 3
    }

    private static func cycle(group: Int, paadha: Int) -> [Int] { kalachakraRasis[group][paadha] }

    private static func rotate(_ cycle: [Int], toStartAt sign: Int) -> [Int] {
        guard let index = cycle.firstIndex(of: sign) else { return cycle }
        return (0..<cycle.count).map { cycle[(index + $0) % cycle.count] }
    }

 // MARK: - Constants

    private static let savyaStars1 = Set([0, 2, 6, 8, 12, 14, 18, 20, 24])
    private static let savyaStars2 = Set([1, 7, 13, 19, 25, 26])
    private static let apasavyaStars1 = Set([3, 9, 15, 21])

    private static let dhasaDuration = [7, 16, 9, 21, 5, 9, 16, 7, 10, 4, 4, 10]
    private static let paramayush = [
        [100, 85, 83, 86], [100, 85, 83, 86], [86, 83, 85, 100], [86, 83, 85, 100],
    ]

 // const.kalachakra_rasis[group][paadha] → 9-sign cycle.
    private static let kalachakraRasis: [[[Int]]] = [
        [[0, 1, 2, 3, 4, 5, 6, 7, 8], [9, 10, 11, 7, 6, 5, 3, 4, 2], [1, 0, 11, 10, 9, 8, 0, 1, 2], [3, 4, 5, 6, 7, 8, 9, 10, 11]],
        [[7, 6, 5, 3, 4, 2, 1, 0, 11], [10, 9, 8, 0, 1, 2, 3, 4, 5], [6, 7, 8, 9, 10, 11, 7, 6, 5], [3, 4, 2, 1, 0, 11, 10, 9, 8]],
        [[8, 9, 10, 11, 0, 1, 2, 4, 3], [5, 6, 7, 11, 10, 9, 8, 7, 6], [5, 4, 3, 2, 1, 0, 8, 9, 10], [11, 0, 1, 2, 4, 3, 5, 6, 7]],
        [[11, 10, 9, 8, 7, 6, 5, 4, 3], [2, 1, 0, 8, 9, 10, 11, 0, 1], [2, 4, 3, 5, 6, 7, 11, 10, 9], [8, 7, 6, 5, 4, 3, 2, 1, 0]],
    ]
}

extension KalachakraWaveDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .kalachakra, entrypoint: .getDhasaBhukthi)] } }
