
public struct Kaalam {
    public let divisions: PanchangDinaDivisions

    public init(moment: Moment, context: any Context) {
        self.init(suntime: SunTime(moment: moment, context: context), sunTimings: context.calcOptions.SunTimings)
    }

    public init(suntime: SunTime, sunTimings: CalculationOptions.SunTimingsCalcOptions = .init()) {
        self.divisions = PanchangDinaDivisions(suntime: suntime, sunTimings: sunTimings)
    }

    public init(divisions: PanchangDinaDivisions) {
        self.divisions = divisions
    }

    public var kalaPeriod: DayPeriod? {
        let slots = getKalaSlots()
        if divisions.isDayTime() {
            return slots.daySlots.period(for: divisions.when)
        }
        return slots.nightSlots.period(for: divisions.when)
    }

    public var kalaLord: GrahaId? {
        kalaPeriod?.lord
    }

    public func getKalaSlots() -> WholeDaySlots {
        var slots = divisions.getPeriodsForWholeDay(dayParts: 8, type: divisions.sunTimings.KalaType)

        var startIndex = 1
        for slot in PanchangPeriodLordCycles.kaala(startingLord: divisions.findDayRuler()) {
            slots.daySlots[startIndex].lord = slot.lord
            startIndex += 1
        }

        startIndex = 1
        for slot in PanchangPeriodLordCycles.kaala(startingLord: divisions.findNightRuler()) {
            slots.nightSlots[startIndex].lord = slot.lord
            startIndex += 1
        }

        return slots
    }

    public func getKalaCuspsUt() -> [JulianDay] {
        divisions.getCuspsUt(dayParts: 8, type: divisions.sunTimings.KalaType)
    }

    public func trikalam() -> [PanchangWindowKind: PanchangTimeWindow] {
        [
            .rahuKalam: trikalam(.rahuKalam),
            .yamaGandam: trikalam(.yamaGandam),
            .gulikai: trikalam(.gulikai),
        ]
    }

    public func trikalam(_ kind: PanchangWindowKind) -> PanchangTimeWindow {
        let slot = Self.slot(for: kind, weekday: divisions.suntime.wday)
        let period = divisions.getPeriodsForWholeDay(dayParts: Self.partsPerHalfDay, type: .SunrisetLocalHour).daySlots[slot]
        return PanchangTimeWindow(kind: kind, start: period.start, end: period.end)
    }

 // 1-based eighth-day slots. These are equivalent to the previous
 // fractional offsets: slot = offset * 8 + 1.
    private static let trikalamSlots: [PanchangWindowKind: TrikalamSlots] = [
        .rahuKalam: TrikalamSlots(sunday: 8, monday: 2, tuesday: 7, wednesday: 5, thursday: 6, friday: 4, saturday: 3),
        .gulikai: TrikalamSlots(sunday: 7, monday: 6, tuesday: 5, wednesday: 4, thursday: 3, friday: 2, saturday: 1),
        .yamaGandam: TrikalamSlots(sunday: 5, monday: 4, tuesday: 3, wednesday: 2, thursday: 1, friday: 7, saturday: 6),
    ]

    private static func slot(for kind: PanchangWindowKind, weekday: Weekday) -> Int {
        guard let slots = trikalamSlots[kind] else {
            preconditionFailure("Unsupported trikalam window kind: \(kind)")
        }
        return slots.slot(for: weekday)
    }

    private struct TrikalamSlots: Sendable {
        let sunday: Int
        let monday: Int
        let tuesday: Int
        let wednesday: Int
        let thursday: Int
        let friday: Int
        let saturday: Int

        func slot(for weekday: Weekday) -> Int {
            switch weekday {
            case .Sunday: sunday
            case .Monday: monday
            case .Tuesday: tuesday
            case .Wednesday: wednesday
            case .Thursday: thursday
            case .Friday: friday
            case .Saturday: saturday
            }
        }
    }

    private static let partsPerHalfDay = 8
}
