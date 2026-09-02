import Foundation

public struct Moment: Sendable, Equatable {
    let year:Int
    let month:Int
    let day:Int
    let hour:Int
    let minute:Int
    var second:Double

    let place: Place
    let date: Date
    
    public var calendarType = DateCalendar.Gregorian;
    public var isLeapYear: Bool { date.isLeapYear }
    public var doubleValue: Double {
        Double(hour) + Double(minute) / 60.0 + Double(second) / 3_600.0
    }
    public var dateOnly: Moment {
        Moment(year, month, day, 0, 0, 0, place)
    }

    init(_ date: Date, location: Place)
    {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = location.timezone
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond], from: date)
        self.year = components.year!;
        self.month = components.month!;
        self.day = components.day!;
        self.hour = components.hour!;
        self.minute = components.minute ?? 0;
        self.second = Double(components.second ?? 0) + Double(components.nanosecond ?? 0) / 1_000_000_000.0;
            
        self.place = location;
        self.date = date
    }

    init(_ year: Int, _ month: Int, _ day: Int, _ hms: HMSInfo, _ p:Place)
    {
        let hour = hms.hour;
        let minute = hms.minute;
        let sec = hms.second;

        self.init(year, month, day, hour, minute, sec, p)
    }

    public init(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, _ second: Double, _ p:Place) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = p.timezone
        var components = DateComponents()
        components.calendar = calendar
        components.timeZone = p.timezone
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = 0
        var dt = calendar.date(from: components)!;
        dt = dt.addingTimeInterval(second);

        let normalized = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond], from: dt)
        self.year = normalized.year!;
        self.month = normalized.month!;
        self.day = normalized.day!;
        self.hour = normalized.hour!;
        self.minute = normalized.minute ?? 0;
        let wholeSec = Double(normalized.second ?? 0)
        let nanoSec = Double(normalized.nanosecond ?? 0) / 1_000_000_000.0
        self.second = wholeSec + nanoSec

        self.place = p;
        self.date = dt
    }

    public init(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, _ second: Int, _ p:Place) {
        self.init(year, month, day, hour, minute, Double(second), p)
    }

    public static func atLocalHour(_ hour: Double, on moment: Moment) -> Moment {
        let seconds = hour * 3_600.0
        let midnight = moment.getMidnightMoment()
        return midnight.addSeconds(seconds)
    }

    public static func nowAt(_ p:Place) -> Moment
    {
        let m = Moment(Date(), location: p);
        return m;
    }

    public func WithoutSeconds() -> Moment
    {
        return Moment(year, month, day, hour, minute, 0, place);
    }

    public func getRemaingPeriod(till m: Moment) -> PeriodLength
    {
        return  PeriodLength(from: self, to: m);
    }
        
    public func getNoonMoment() -> Moment
    {
        return Moment(self.year, self.month, self.day, 12, 0, 0, self.place);
    }

    public func getMidnightMoment() -> Moment
    {
        return dateOnly;
    }

    public func addSeconds(_ seconds: Int) -> Moment {
        let newDate = self.date.addingTimeInterval(TimeInterval(seconds))
        return Moment(newDate, location: self.place)
    }

    public func addSeconds(_ seconds: TimeInterval) -> Moment {
        Moment(date.addingTimeInterval(seconds), location: place)
    }

    public func removeSeconds(_ seconds: Int) -> Moment {
        addSeconds(-seconds)
    }

    public func removeSeconds(_ seconds: TimeInterval) -> Moment {
        addSeconds(-seconds)
    }

    public func addDays(_ days: Int) -> Moment {
        let newDate = self.date.addDays(days)
        return Moment(newDate, location: self.place)
    }

    public func addMonths(_ months: Int) -> Moment {
        let newDate = self.date.addMonths(months)
        return Moment(newDate, location: self.place)
    }

    public func timeIntervalSince(_ other: Moment) -> TimeInterval {
        date.timeIntervalSince(other.date)
    }

    public static func == (lhs: Moment, rhs: Moment) -> Bool {
        lhs.date == rhs.date
            && lhs.place.name == rhs.place.name
            && lhs.place.longitude.value == rhs.place.longitude.value
            && lhs.place.latitude.value == rhs.place.latitude.value
            && lhs.place.timezone == rhs.place.timezone
            && lhs.calendarType == rhs.calendarType
    }

    static func < (rhs: Moment, lhs: Moment) -> Bool {
        return rhs.date < lhs.date
    }
}
