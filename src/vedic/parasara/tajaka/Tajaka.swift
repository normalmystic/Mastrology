import Foundation

/// Non-yoga Tajaka helpers: pravesh charts, Muntha and sign aspects.
public enum Tajaka {
    public enum ChartKind: Sendable, Equatable {
        case annual(years: Int)
        case monthly(years: Int, months: Int)
        case sixtyHour(years: Int, months: Int, count: Int)
    }

    public enum AspectKind: Sendable, Equatable {
        case benefic
        case malefic
        case neutral
        case none
    }

    public enum IthasalaType: Int, Sendable, Equatable {
        case none = 0
        case varthamana = 1
        case poorna = 2
        case bhavishya = 3
    }

    public struct Placement: Sendable, Equatable {
        public let graha: GrahaId
 /// 1 = Aries ... 12 = Pisces.
        public let sign: ZodiacSign.Name
        public let longitudeInSign: Double

        /// Wire-format graha identity ("L" for Lagna, "0"…"8" for Sun–Ketu).
        public var id: String { DasaLordValue.grahaWireValue(graha) }

        /// 1-based sign number for arithmetic use.
        public var signNumber: Int { sign.rawValue }

        public init(graha: GrahaId, sign: ZodiacSign.Name, longitudeInSign: Double) {
            self.graha = graha
            self.sign = sign
            self.longitudeInSign = longitudeInSign
        }
    }

    public struct Chart: Sendable {
        public let kind: ChartKind
        public let moment: Moment
        public let divisionalChart: DivisionalChart
        public let placements: [Placement]

        public init(kind: ChartKind, moment: Moment, divisionalChart: DivisionalChart, placements: [Placement]) {
            self.kind = kind
            self.moment = moment
            self.divisionalChart = divisionalChart
            self.placements = placements
        }

        public func sign(of graha: GrahaId) -> Int? {
            placements.first { $0.graha == graha }?.signNumber
        }

        /// Wire-format lookup — retained for compatibility with string-keyed callers.
        public func sign(ofWireId id: String) -> Int? {
            guard let graha = DasaLordValue.graha(fromWireValue: id) else { return nil }
            return sign(of: graha)
        }
    }

    public static func annualChart(
        from birth: Moment,
        years: Int = 1,
        divisionalChart: DivisionalChart = .rasi,
        context: any Context
    ) throws -> Chart {
        try praveshChart(
            from: birth,
            kind: .annual(years: years),
            years: years,
            months: 1,
            sixtyHours: 1,
            divisionalChart: divisionalChart,
            context: context
        )
    }

    public static func varshaPravesh(
        from birth: Moment,
        years: Int = 1,
        divisionalChart: DivisionalChart = .rasi,
        context: any Context
    ) throws -> Chart {
        try annualChart(
            from: birth,
            years: years,
            divisionalChart: divisionalChart,
            context: context
        )
    }

    public static func monthlyChart(
        from birth: Moment,
        years: Int = 1,
        months: Int = 1,
        divisionalChart: DivisionalChart = .rasi,
        context: any Context
    ) throws -> Chart {
        try praveshChart(
            from: birth,
            kind: .monthly(years: years, months: months),
            years: years,
            months: min(max(months, 1), 12),
            sixtyHours: 1,
            divisionalChart: divisionalChart,
            context: context
        )
    }

    public static func maasaPravesh(
        from birth: Moment,
        years: Int = 1,
        months: Int = 1,
        divisionalChart: DivisionalChart = .rasi,
        context: any Context
    ) throws -> Chart {
        try monthlyChart(
            from: birth,
            years: years,
            months: months,
            divisionalChart: divisionalChart,
            context: context
        )
    }

    public static func sixtyHourChart(
        from birth: Moment,
        years: Int = 1,
        months: Int = 1,
        count: Int = 1,
        divisionalChart: DivisionalChart = .rasi,
        context: any Context
    ) throws -> Chart {
        try praveshChart(
            from: birth,
            kind: .sixtyHour(years: years, months: months, count: count),
            years: years,
            months: min(max(months, 1), 12),
            sixtyHours: max(count, 1),
            divisionalChart: divisionalChart,
            context: context
        )
    }

 /// Muntha sign for `yearsFromBirth`, public 1-based sign form.
    public static func munthaSign(ascendantSign: Int, yearsFromBirth: Int) -> Int {
        ((ascendantSign - 1 + yearsFromBirth) % 12 + 12) % 12 + 1
    }

    public static func aspectKind(from sourceSign: Int, to targetSign: Int) -> AspectKind {
        let source = normalizeSign(sourceSign)
        let target = normalizeSign(targetSign)
        if beneficAspectSigns(from: source).contains(target) { return .benefic }
        if maleficAspectSigns(from: source).contains(target) { return .malefic }
        if neutralAspectSigns(from: source).contains(target) { return .neutral }
        return .none
    }

    public static func beneficAspectSigns(from sign: Int) -> [Int] {
        let base = normalizeSign(sign)
        return [5, 9, 3, 11].map { Varga.add(base, $0) }
    }

    public static func maleficAspectSigns(from sign: Int) -> [Int] {
        let base = normalizeSign(sign)
        return [4, 10, 1, 7].map { Varga.add(base, $0) }
    }

    public static func neutralAspectSigns(from sign: Int) -> [Int] {
        let base = normalizeSign(sign)
        return [2, 12].map { Varga.add(base, $0) }
    }

    public static func deeptamsaRange(planet: Int, longitudeInSign: Double) -> ClosedRange<Double>? {
        guard let orb = deeptamsaOrbs[planet] else { return nil }
        return (longitudeInSign - orb)...(longitudeInSign + orb)
    }

    public static func withinDeeptamsa(
        placements: [Placement],
        planet1: Int,
        planet2: Int
    ) -> (matches: Bool, type: IthasalaType) {
        guard ![7, 8].contains(planet1), ![7, 8].contains(planet2),
              let first = placement(for: planet1, in: placements),
              let second = placement(for: planet2, in: placements),
              let firstRange = deeptamsaRange(planet: planet1, longitudeInSign: first.longitudeInSign),
              let secondRange = deeptamsaRange(planet: planet2, longitudeInSign: second.longitudeInSign)
        else { return (false, .none) }

        let firstInSecond = secondRange.contains(first.longitudeInSign)
        let secondInFirst = firstRange.contains(second.longitudeInSign)
        let firstNearSecond = !firstInSecond && isNearBoundary(first.longitudeInSign, range: secondRange)
        let secondNearFirst = !secondInFirst && isNearBoundary(second.longitudeInSign, range: firstRange)

        if abs(first.longitudeInSign - second.longitudeInSign) <= 1.0 {
            return (true, .poorna)
        }
        if firstInSecond && secondInFirst {
            return (true, .varthamana)
        }
        if (firstInSecond && secondNearFirst) || (secondInFirst && firstNearSecond) {
            return (true, .bhavishya)
        }
        return (false, .none)
    }

    public static func lordCandidates(
        chart: Chart,
        natalLagnaSign: Int,
        yearsFromBirth: Int,
        nightTimeBirth: Bool
    ) -> [Int] {
        guard let ascendant = chart.sign(of: .lagna) else { return [] }
        var candidates: [Int] = []
        if nightTimeBirth, let moonSign = chart.sign(of: .moon) {
            candidates.append(houseOwner(of: moonSign))
        } else if let sunSign = chart.sign(of: .sun) {
            candidates.append(houseOwner(of: sunSign))
        }
        candidates.append(houseOwner(of: natalLagnaSign))
        candidates.append(houseOwner(of: munthaSign(ascendantSign: ascendant, yearsFromBirth: yearsFromBirth)))
        candidates.append(houseOwner(of: ascendant))
        candidates.append(nightTimeBirth ? triRasiNightLords[ascendant - 1] : triRasiDayLords[ascendant - 1])
        return unique(candidates.filter { (0...6).contains($0) })
    }

    public static func lordOfChart(
        candidates: [Int],
        chart: Chart,
        panchaVargeeyaBala: [Int: Double]? = nil
    ) -> Int? {
        guard let ascendant = chart.sign(of: .lagna), !candidates.isEmpty else { return nil }
        let benefic = candidates.filter { candidate in
            guard let graha = DasaLordValue.graha(fromIndex: candidate),
                  let sign = chart.sign(of: graha) else { return false }
            return aspectKind(from: sign, to: ascendant) == .benefic
        }
        if benefic.count == 1 { return benefic[0] }

        let malefic = candidates.filter { candidate in
            guard let graha = DasaLordValue.graha(fromIndex: candidate),
                  let sign = chart.sign(of: graha) else { return false }
            return aspectKind(from: sign, to: ascendant) == .malefic
        }
        if benefic.isEmpty, malefic.count == 1 { return malefic[0] }

        if let panchaVargeeyaBala {
            let scored = candidates.compactMap { candidate -> (planet: Int, score: Double)? in
                guard let score = panchaVargeeyaBala[candidate] else { return nil }
                return (candidate, score)
            }
            if let strongest = scored.max(by: { $0.score < $1.score }), strongest.score > panchaVargeeyaThreshold {
                return strongest.planet
            }
        }

        return candidates[0]
    }

    public static func lordOfYear(
        from birth: Moment,
        yearsFromBirth: Int,
        context: any Context
    ) throws -> Int? {
        if calculationBehavior(context) == .jhora {
            return try jhoraLordOfYear(from: birth, yearsFromBirth: yearsFromBirth, context: context)
        }
        let natal = try annualChart(from: birth, years: 1, context: context)
        guard let natalLagna = natal.sign(of: .lagna) else { return nil }
        let annual = try annualChart(from: birth, years: yearsFromBirth, context: context)
        let night = isNight(moment: annual.moment, context: context)
        let candidates = lordCandidates(
            chart: annual,
            natalLagnaSign: natalLagna,
            yearsFromBirth: yearsFromBirth,
            nightTimeBirth: night
        )
        let pancha = panchaVargeeyaBala(at: annual.moment, context: context)
        return lordOfChart(candidates: candidates, chart: annual, panchaVargeeyaBala: pancha)
    }

    public static func lordOfMonth(
        from birth: Moment,
        yearsFromBirth: Int,
        monthsFromBirth: Int,
        context: any Context
    ) throws -> Int? {
        if calculationBehavior(context) == .jhora {
            return try jhoraLordOfMonth(
                from: birth,
                yearsFromBirth: yearsFromBirth,
                monthsFromBirth: monthsFromBirth,
                context: context
            )
        }
        let natal = try annualChart(from: birth, years: 1, context: context)
        guard let natalLagna = natal.sign(of: .lagna) else { return nil }
        let monthly = try monthlyChart(from: birth, years: yearsFromBirth, months: monthsFromBirth, context: context)
        let night = isNight(moment: monthly.moment, context: context)
        var candidates = lordCandidates(
            chart: monthly,
            natalLagnaSign: natalLagna,
            yearsFromBirth: yearsFromBirth,
            nightTimeBirth: night
        )
        if let yearLord = try lordOfYear(from: birth, yearsFromBirth: yearsFromBirth, context: context) {
            candidates.append(yearLord)
        }
        let pancha = panchaVargeeyaBala(at: monthly.moment, context: context)
        return lordOfChart(candidates: unique(candidates), chart: monthly, panchaVargeeyaBala: pancha)
    }

    private static func jhoraLordOfYear(
        from birth: Moment,
        yearsFromBirth: Int,
        context: any Context
    ) throws -> Int? {
        let natalRows = try RasiDasaChart.rows(from: horoscope(at: birth, context: context))
        let natal = Chart(
            kind: .annual(years: 1),
            moment: birth,
            divisionalChart: .rasi,
            placements: natalRows.map { Placement(graha: $0.graha, sign: $0.sign, longitudeInSign: $0.longitudeInSign) }
        )
        guard let natalLagna = natal.sign(of: .lagna) else { return nil }

        let annualMoment = jhoraSiderealOffsetMoment(from: birth, years: Double(yearsFromBirth))
        let annualRows = try RasiDasaChart.rows(from: horoscope(at: annualMoment, context: context))
        let annual = Chart(
            kind: .annual(years: yearsFromBirth),
            moment: annualMoment,
            divisionalChart: .rasi,
            placements: annualRows.map { Placement(graha: $0.graha, sign: $0.sign, longitudeInSign: $0.longitudeInSign) }
        )
        let night = isNight(moment: annualMoment, context: context)
        let candidates = lordCandidates(
            chart: annual,
            natalLagnaSign: natalLagna,
            yearsFromBirth: yearsFromBirth,
            nightTimeBirth: night
        )
        let pancha = panchaVargeeyaBala(at: annualMoment, context: context)
        return lordOfChart(candidates: candidates, chart: annual, panchaVargeeyaBala: pancha)
    }

    private static func jhoraLordOfMonth(
        from birth: Moment,
        yearsFromBirth: Int,
        monthsFromBirth: Int,
        context: any Context
    ) throws -> Int? {
        let natalRows = try RasiDasaChart.rows(from: horoscope(at: birth, context: context))
        let natal = Chart(
            kind: .annual(years: 1),
            moment: birth,
            divisionalChart: .rasi,
            placements: natalRows.map { Placement(graha: $0.graha, sign: $0.sign, longitudeInSign: $0.longitudeInSign) }
        )
        guard let natalLagna = natal.sign(of: .lagna) else { return nil }

        let monthOffset = Double(yearsFromBirth) + Double(monthsFromBirth) / 12.0
        let monthlyMoment = jhoraSiderealOffsetMoment(from: birth, years: monthOffset)
        let monthlyRows = try RasiDasaChart.rows(from: horoscope(at: monthlyMoment, context: context))
        let monthly = Chart(
            kind: .monthly(years: yearsFromBirth, months: monthsFromBirth),
            moment: monthlyMoment,
            divisionalChart: .rasi,
            placements: monthlyRows.map { Placement(graha: $0.graha, sign: $0.sign, longitudeInSign: $0.longitudeInSign) }
        )
        let night = isNight(moment: monthlyMoment, context: context)
        var candidates = lordCandidates(
            chart: monthly,
            natalLagnaSign: natalLagna,
            yearsFromBirth: yearsFromBirth,
            nightTimeBirth: night
        )
        if let yearLord = try jhoraLordOfYear(from: birth, yearsFromBirth: yearsFromBirth, context: context) {
            candidates.append(yearLord)
        }
        let pancha = panchaVargeeyaBala(at: monthlyMoment, context: context)
        return lordOfChart(candidates: unique(candidates), chart: monthly, panchaVargeeyaBala: pancha)
    }

    private static func praveshChart(
        from birth: Moment,
        kind: ChartKind,
        years: Int,
        months: Int,
        sixtyHours: Int,
        divisionalChart: DivisionalChart,
        context: any Context
    ) throws -> Chart {
        let moment: Moment
        if calculationBehavior(context) == .jhora, years == 1, months == 1, sixtyHours == 1 {
            moment = birth
        } else {
            moment = SolarReturnTransit.nextSolarDate(
                birth: birth,
                context: context,
                years: years,
                months: months,
                sixtyHours: sixtyHours
            )
        }
        let horoscope = horoscope(at: moment, context: context)
        let rows = try RasiDasaChart.rows(from: horoscope, chart: divisionalChart)
        return Chart(
            kind: kind,
            moment: moment,
            divisionalChart: divisionalChart,
            placements: rows.map { Placement(graha: $0.graha, sign: $0.sign, longitudeInSign: $0.longitudeInSign) }
        )
    }

    private static func horoscope(at moment: Moment, context: any Context) -> Horoscope {
        var horoscope = Horoscope(moment: moment, ctx: context)
        VedicCalc().populateBodies(&horoscope)
        return horoscope
    }

    private static func normalizeSign(_ sign: Int) -> Int {
        FixNumber.withinRange(sign, lower: 1, upper: 12)
    }

    private static func placement(for planet: Int, in placements: [Placement]) -> Placement? {
        guard let graha = DasaLordValue.graha(fromIndex: planet) else { return nil }
        return placements.first { $0.graha == graha }
    }

    private static func panchaVargeeyaBala(at moment: Moment, context: any Context) -> [Int: Double] {
        let horoscope = horoscope(at: moment, context: context)
        let result = ShadBalas(horoscope).panchaVargeeyaBala()
        let pairs = result.perGraha.compactMap { graha, comps -> (Int, Double)? in
            guard let index = graha.grahaIndex, (0...6).contains(index) else { return nil }
            return (index, comps.total)
        }
        return Dictionary(uniqueKeysWithValues: pairs)
    }

    private static func houseOwner(of sign: Int) -> Int {
        standardHouseOwner(normalizeSign(sign) - 1)
    }

    private static func isNight(moment: Moment, context: any Context) -> Bool {
        let timings = context.siderealEphemeris.getDayTimings(at: moment)
        return moment.doubleValue > timings.sunset_localtime || moment.doubleValue < timings.sunrise_localtime
    }

    private static func jhoraSiderealOffsetMoment(from birth: Moment, years: Double) -> Moment {
        birth.addSeconds(years * AstroConstants.meanSiderealYear * 86_400.0)
    }

    private static func calculationBehavior(_ context: any Context) -> VedicCalculationOptions.CalculationBehavior {
        (context.calcOptions as? VedicCalculationOptions)?.calcBehavior ?? .traditional
    }

    private static func unique(_ values: [Int]) -> [Int] {
        var seen: Set<Int> = []
        return values.filter { seen.insert($0).inserted }
    }

    private static func isNearBoundary(_ value: Double, range: ClosedRange<Double>) -> Bool {
        abs(value - range.lowerBound) <= 1.0 || abs(value - range.upperBound) <= 1.0
    }

    private static func standardHouseOwner(_ signIndex: Int) -> Int {
        VedicLookup.lord(ofSignIndex: signIndex).grahaIndex ?? 0
    }
    private static let triRasiDayLords = [0, 5, 6, 5, 4, 1, 3, 2, 6, 2, 4, 1]
    private static let triRasiNightLords = [4, 1, 3, 2, 0, 5, 6, 5, 6, 2, 4, 1]
    private static let panchaVargeeyaThreshold = 10.0

    private static let deeptamsaOrbs: [Int: Double] = [
        0: 15,
        1: 12,
        2: 8,
        3: 7,
        4: 9,
        5: 7,
        6: 9,
    ]
}

public extension VedicChart {
    func tajakaAnnualChart(years: Int = 1, divisionalChart: DivisionalChart = .rasi) throws -> Tajaka.Chart {
        try Tajaka.annualChart(
            from: horoscope.moment,
            years: years,
            divisionalChart: divisionalChart,
            context: horoscope.ctx
        )
    }

    func tajakaVarshaPravesh(years: Int = 1, divisionalChart: DivisionalChart = .rasi) throws -> Tajaka.Chart {
        try Tajaka.varshaPravesh(
            from: horoscope.moment,
            years: years,
            divisionalChart: divisionalChart,
            context: horoscope.ctx
        )
    }

    func tajakaMonthlyChart(years: Int = 1, months: Int = 1, divisionalChart: DivisionalChart = .rasi) throws -> Tajaka.Chart {
        try Tajaka.monthlyChart(
            from: horoscope.moment,
            years: years,
            months: months,
            divisionalChart: divisionalChart,
            context: horoscope.ctx
        )
    }

    func tajakaMaasaPravesh(years: Int = 1, months: Int = 1, divisionalChart: DivisionalChart = .rasi) throws -> Tajaka.Chart {
        try Tajaka.maasaPravesh(
            from: horoscope.moment,
            years: years,
            months: months,
            divisionalChart: divisionalChart,
            context: horoscope.ctx
        )
    }

    func tajakaSixtyHourChart(
        years: Int = 1,
        months: Int = 1,
        count: Int = 1,
        divisionalChart: DivisionalChart = .rasi
    ) throws -> Tajaka.Chart {
        try Tajaka.sixtyHourChart(
            from: horoscope.moment,
            years: years,
            months: months,
            count: count,
            divisionalChart: divisionalChart,
            context: horoscope.ctx
        )
    }

    func tajakaMunthaSign(yearsFromBirth: Int) -> Int? {
        sign(of: .lagna).map { Tajaka.munthaSign(ascendantSign: $0, yearsFromBirth: yearsFromBirth) }
    }

    func tajakaLordOfYear(yearsFromBirth: Int) throws -> Int? {
        try Tajaka.lordOfYear(from: horoscope.moment, yearsFromBirth: yearsFromBirth, context: horoscope.ctx)
    }

    func tajakaLordOfMonth(yearsFromBirth: Int, monthsFromBirth: Int) throws -> Int? {
        try Tajaka.lordOfMonth(
            from: horoscope.moment,
            yearsFromBirth: yearsFromBirth,
            monthsFromBirth: monthsFromBirth,
            context: horoscope.ctx
        )
    }
}
