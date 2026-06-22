
import Foundation

struct PanchasvaraDasa: NamedDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func namedPeriods() throws -> [NamedDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let startLongitude = try JHoraSeedResolver.nakshatraSeedLongitude(in: horoscope, options: options).value
        let nakValue = startLongitude / (360.0 / 28.0)
        let nakIndex = Int(nakValue)
        let startSvara = Self.svaraId(nakIndex)
        let order = (0..<5).map { (startSvara + $0) % 5 }
        let balance = 1.0 - (nakValue - Double(nakIndex))

        var rows: [NamedDasaPeriod] = []
        var offset = 0.0
        let depth = max(1, min(6, options.depth.rawValue))

        func expand(level: Int, years: Double, stack: [String]) {
            if level == depth {
                rows.append(NamedDasaPeriod(
                    lords: stack,
                    startOffset: offset,
                    durationYears: (years * pow(10.0, Double(depth))).rounded() / pow(10.0, Double(depth))
                ))
                offset += years
                return
            }

            for svara in order {
                let duration = years * (12.0 / 60.0)
                let nextStack = stack + [Self.names[svara]]
                expand(level: level + 1, years: duration, stack: nextStack)
            }
        }

        var first = true
        for _ in 0..<2 {
            for (index, svara) in order.enumerated() {
                let years = first && index == 0 ? 12.0 * balance : 12.0
                expand(level: 1, years: years, stack: [Self.names[svara]])
            }
            first = false
        }
        return rows
    }

    private static func svaraId(_ index: Int) -> Int {
        if [0, 2, 4, 7, 9, 11, 13, 15].contains(index) { return 0 }
        if [1, 3, 5, 8, 10, 12, 14, 16].contains(index) { return 1 }
        if (17...23).contains(index) { return 2 }
        if (24...27).contains(index) { return 3 }
        return 4
    }

    private static let names = ["aakaasha", "agni", "prithvi", "vaayu", "jala"]
}

extension PanchasvaraDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [SpecialDasaDefinition(id: .panchasvara, domain: .special, entrypoint: .getDhasaBhukthi, multiCycleCount: 2, resultShape: .rasiLord)] } }
