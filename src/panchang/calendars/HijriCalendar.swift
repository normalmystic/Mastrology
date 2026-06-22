import Foundation

public struct HijriDate: Sendable, Equatable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }
}

public enum HijriCalendar {
    public static func tabularDate(for moment: Moment, context: any Context) -> HijriDate {
        date(for: moment, context: context)
    }

    public static func date(for moment: Moment, context: any Context) -> HijriDate {
        let jd = context.siderealEphemeris.julianDayUT(moment)
        let days = Int(floor(jd + 0.5) - floor(1_948_439.5 + 0.5) + 1)
        let year = Int(floor(Double(30 * days + 10_646) / 10_631.0))
        let first = (year - 1) * 354 + Int(floor(Double(3 + 11 * year) / 30.0))
        let month = min(12, Int(ceil(Double(days - first) / 29.5)))
        let day = days - first - Int(ceil(29.5 * Double(month - 1)))
        return HijriDate(year: year, month: max(1, month), day: max(1, min(30, day)))
    }
}
