
import Foundation

struct AshtakavargaDasa: GrahaDasaTimelineSource, RasiDasaTimelineSource {
    enum Mode {
        case savSign
        case bavPlanet
        case pindaPlanet
    }

    let h: Horoscope
    let definition: any DasaDefinition
    private let mode: Mode

    init(_ horoscope: Horoscope, mode: Mode = .savSign, definition: (any DasaDefinition)? = nil) {
        self.h = horoscope
        self.mode = mode
        self.definition = definition ?? Self.definition(for: mode)
    }

    private static func definition(for mode: Mode) -> any DasaDefinition {
        switch mode {
        case .savSign:
            return Self.definition(for: .ashtakaVargaSign)
        case .bavPlanet:
            return Self.definition(for: .ashtakaVargaPlanet)
        case .pindaPlanet:
            return Self.definition(for: .ashtakaVargaPinda)
        }
    }

    func timelineEntries() throws -> [any DasaTimelineEntry] {
        switch mode {
        case .savSign:
            return try rasiTimelineEntries()
        case .bavPlanet, .pindaPlanet:
            return try grahaTimelineEntries()
        }
    }

    func grahaPeriods() throws -> [GrahaDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        return try carrierPeriods(in: horoscope, options: options) { index in
            DasaLordValue.graha(fromIndex: index)
        }
    }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        return try carrierPeriods(in: horoscope, options: options) { index in
            ZodiacSign.Name(rawValue: index + 1)
        }
    }

    private func carrierPeriods<Lord: Equatable & Sendable>(
        in horoscope: Horoscope,
        options: VedicCalculationOptions.DasaCalcOptions,
        lord: (Int) -> Lord?
    ) throws -> [DasaPeriod<Lord>] {
        try Self.validate(mode: mode, options: options)
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let carriers = mode == .savSign ? Array(0..<12) : Array(0..<7)
        let weights = try Self.weights(from: chart, mode: mode)
        let order = Self.order(chart: chart, carriers: carriers, weights: weights, options: options)
        return Self.periods(
            order: order,
            weights: weights,
            depth: options.depth.rawValue,
            roundDuration: options.roundDuration,
            roundingMode: options.ashtakavargaRoundingMode,
            lord: lord
        )
    }

 /// Mirrors JHora `validate_av_dasha_options` and the `const.ASHTAKAVARGA_DHASA_*`
 /// policy matrix: each method admits only specific start and sequence rules, and a
 /// user-defined start requires an in-range carrier id (planet 0...6 / sign 0...11).
 /// Invalid combinations are rejected rather than silently coerced into a default.
    private static func validate(mode: Mode, options: VedicCalculationOptions.DasaCalcOptions) throws {
        let isPlanetMethod = mode != .savSign

        let allowedStartRules: Set<VedicCalculationOptions.DasaCalcOptions.AshtakavargaStartRule> = isPlanetMethod
            ? [.maxStrength, .userDefinedPlanet]
            : [.maxStrength, .lagnaSign, .janmaRasi, .userDefinedSign]
        guard allowedStartRules.contains(options.ashtakavargaStartRule) else {
            throw DasaCalculationError.unsupportedOption(
                "Ashtakavarga \(methodName(mode)) does not allow start rule \(options.ashtakavargaStartRule.rawValue)."
            )
        }

        let allowedSequenceRules: Set<VedicCalculationOptions.DasaCalcOptions.AshtakavargaSequenceRule> = isPlanetMethod
            ? [.strengthOrder, .fixedSunSaturn]
            : [.strengthOrder, .zodiacalOrder]
        guard allowedSequenceRules.contains(options.ashtakavargaSequenceRule) else {
            throw DasaCalculationError.unsupportedOption(
                "Ashtakavarga \(methodName(mode)) does not allow sequence rule \(options.ashtakavargaSequenceRule.rawValue)."
            )
        }

        switch options.ashtakavargaStartRule {
        case .userDefinedPlanet:
            guard let first = options.ashtakavargaUserDefinedFirst, (0...6).contains(first) else {
                throw DasaCalculationError.unsupportedOption(
                    "Ashtakavarga USER_DEFINED_PLANET requires ashtakavargaUserDefinedFirst in 0...6."
                )
            }
        case .userDefinedSign:
            guard let first = options.ashtakavargaUserDefinedFirst, (0...11).contains(first) else {
                throw DasaCalculationError.unsupportedOption(
                    "Ashtakavarga USER_DEFINED_SIGN requires ashtakavargaUserDefinedFirst in 0...11."
                )
            }
        default:
            break
        }
    }

    private static func methodName(_ mode: Mode) -> String {
        switch mode {
        case .savSign: return "SAV_SIGN"
        case .bavPlanet: return "BAV_PLANET"
        case .pindaPlanet: return "PINDA_PLANET"
        }
    }

    private static func weights(from chart: RasiDasaChart, mode: Mode) throws -> [Int: Double] {
        let signMap: [AshtakavargaBody: Int] = [
            .sun: (chart.house(ofPlanet: 0) ?? 0) + 1,
            .moon: (chart.house(ofPlanet: 1) ?? 0) + 1,
            .mars: (chart.house(ofPlanet: 2) ?? 0) + 1,
            .mercury: (chart.house(ofPlanet: 3) ?? 0) + 1,
            .jupiter: (chart.house(ofPlanet: 4) ?? 0) + 1,
            .venus: (chart.house(ofPlanet: 5) ?? 0) + 1,
            .saturn: (chart.house(ofPlanet: 6) ?? 0) + 1,
            .lagna: chart.ascendantHouse + 1,
        ]
        let occupiedSigns = Set(chart.rows.map(\.signNumber))
        let av = try Ashtakavarga(signs: signMap, occupiedSigns: occupiedSigns)
        switch mode {
        case .savSign:
            let sav = av.sav()
            return Dictionary(uniqueKeysWithValues: sav.asArray.enumerated().map { ($0.offset, Double($0.element)) })
        case .bavPlanet:
            let bodies: [AshtakavargaBody] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]
            return Dictionary(uniqueKeysWithValues: bodies.enumerated().map { index, body in
                (index, Double(av.bav(of: body).reduce(0, +)))
            })
        case .pindaPlanet:
            let bodies: [AshtakavargaBody] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]
            let pindas = av.pindas()
            return Dictionary(uniqueKeysWithValues: bodies.enumerated().map { index, body in
                (index, Double(pindas.shodhya[body] ?? 0))
            })
        }
    }

    private static func order(
        chart: RasiDasaChart,
        carriers: [Int],
        weights: [Int: Double],
        options: VedicCalculationOptions.DasaCalcOptions
    ) -> [Int] {
        let baseOrder: [Int]
        switch options.ashtakavargaSequenceRule {
        case .zodiacalOrder, .fixedSunSaturn:
 // JHora `_base_order` uses sorted(carriers) for ZODIACAL_ORDER and the
 // literal [0...6] for FIXED_SUN_SATURN. `carriers` is already the natural
 // ascending sequence in both modes (0...11 signs / 0...6 grahas), so it is
 // identical to each.
            baseOrder = carriers
        case .strengthOrder:
            baseOrder = carriers.sorted {
                let lhs = (weights[$0] ?? 0.0, -$0)
                let rhs = (weights[$1] ?? 0.0, -$1)
                return lhs.0 == rhs.0 ? lhs.1 > rhs.1 : lhs.0 > rhs.0
            }
        }

        let start: Int
        switch options.ashtakavargaStartRule {
        case .lagnaSign:
            start = chart.ascendantHouse
        case .janmaRasi:
            start = chart.house(ofPlanet: RasiDasaSupport.moonId) ?? baseOrder[0]
        case .userDefinedSign, .userDefinedPlanet:
            start = options.ashtakavargaUserDefinedFirst ?? baseOrder[0]
        case .maxStrength:
            start = carriers.max {
                let lhs = (weights[$0] ?? 0.0, -$0)
                let rhs = (weights[$1] ?? 0.0, -$1)
                return lhs.0 == rhs.0 ? lhs.1 < rhs.1 : lhs.0 < rhs.0
            } ?? baseOrder[0]
        }

        guard let index = baseOrder.firstIndex(of: start) else { return baseOrder }
        return (0..<baseOrder.count).map { baseOrder[(index + $0) % baseOrder.count] }
    }

    private static func periods<Lord: Equatable & Sendable>(
        order: [Int],
        weights: [Int: Double],
        depth: Int,
        roundDuration: Bool,
        roundingMode: VedicCalculationOptions.DasaCalcOptions.AshtakavargaRoundingMode,
        lord: (Int) -> Lord?
    ) -> [DasaPeriod<Lord>] {
        let normalizedDepth = max(1, min(6, depth))
        var rows: [DasaPeriod<Lord>] = []
        var offset = 0.0

 // Mirrors JHora `_round_for_output`: only the "decimals" mode rounds (to
 // `dhasa_level_index` places); every other mode returns the value unchanged.
 // Continuity is preserved because the cursor still advances by the unrounded
 // duration below.
        func rounded(_ value: Double) -> Double {
            guard roundDuration, roundingMode == .decimals else { return value }
            let scale = pow(10.0, Double(normalizedDepth))
            return (value * scale).rounded() / scale
        }

        func split(_ years: Double) -> [Double] {
            let total = order.reduce(0.0) { $0 + max(weights[$1] ?? 0.0, 0.0) }
            let raw = total > 0
                ? order.map { max(weights[$0] ?? 0.0, 0.0) * years / total }
                : Array(repeating: years / Double(order.count), count: order.count)
            let drift = years - raw.reduce(0.0, +)
            guard let last = raw.last else { return raw }
            return Array(raw.dropLast()) + [last + drift]
        }

        func expand(stack: [Int], start: Double, years: Double, level: Int) -> Double {
            let durations = split(years)
            var cursor = start
            for (sign, duration) in zip(order, durations) where duration > 0 {
                let nextStack = stack + [sign]
                if level >= normalizedDepth {
                    rows.append(DasaPeriod(
                        lords: nextStack.compactMap(lord),
                        startOffset: cursor,
                        durationYears: rounded(duration)
                    ))
                    cursor += duration
                } else {
                    cursor = expand(stack: nextStack, start: cursor, years: duration, level: level + 1)
                }
            }
            return cursor
        }

        offset = expand(stack: [], start: offset, years: 120.0, level: 1)
        _ = offset
        return rows
    }
}

extension AshtakavargaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .ashtakaVargaPlanet, entrypoint: .getAshtakaVargaDhasaBhukthi), GrahaDasaDefinition(id: .ashtakaVargaPinda, entrypoint: .getAshtakaVargaDhasaBhukthi), RasiDasaDefinition(id: .ashtakaVargaSign, entrypoint: .getAshtakaVargaDhasaBhukthi)] } }
