
public struct Horai {
    public let divisions: PanchangDinaDivisions

    public init(moment: Moment, context: any Context) {
        self.init(suntime: SunTime(moment: moment, context: context), sunTimings: context.calcOptions.SunTimings)
    }

    public init(suntime: SunTime, sunTimings: CalculationOptions.SunTimingsCalcOptions = .init()) {
        self.divisions = PanchangDinaDivisions(suntime: suntime, sunTimings: sunTimings)
    }

    public var horaiPeriod: DayPeriod? {
        let slots = getHoraiSlots()
        if divisions.isDayTime() {
            return slots.daySlots.period(for: divisions.when)
        }
        return slots.nightSlots.period(for: divisions.when)
    }

    public var horaiLord: GrahaId? {
        horaiPeriod?.lord
    }

    public func getHoraiSlots() -> WholeDaySlots {
        var slots = divisions.getPeriodsForWholeDay(dayParts: 12, type: divisions.sunTimings.HoraType)

        var startIndex = 1
        for slot in PanchangPeriodLordCycles.horai(startingLord: divisions.findDayRuler()) {
            slots.daySlots[startIndex].lord = slot.lord
            startIndex += 1
        }

        startIndex = 1
        for slot in PanchangPeriodLordCycles.horai(startingLord: divisions.findNightRuler()) {
            slots.nightSlots[startIndex].lord = slot.lord
            startIndex += 1
        }

        return slots
    }

    public func getHoraCuspsUt() -> [JulianDay] {
        divisions.getCuspsUt(dayParts: 12, type: divisions.sunTimings.HoraType)
    }

}
