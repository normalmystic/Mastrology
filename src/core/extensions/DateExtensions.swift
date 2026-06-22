import Foundation

extension Date {
    public func at(_ place: Place) -> Moment
    {
        return Moment(self, location: place);
    }

    var year: Int { Calendar.current.component(.year, from: self) }
    var month: Int { Calendar.current.component(.month, from: self) }
    var day: Int { Calendar.current.component(.day, from: self) }
    var hour: Int { Calendar.current.component(.hour, from: self) }
    var minute: Int { Calendar.current.component(.minute, from: self) }
    var second: Int { Calendar.current.component(.second, from: self) }

    var isLeapYear: Bool { Calendar.current.range(of: .day, in: .year, for: self)!.count == 366 }

 // find the leap year
    var nextLeapYear: Int {
        var year = self.year
        while DateComponents(calendar: .current, year: year).date?.isLeapYear == false {
            year += 1
        }
        return year
    }

    func toUniversalTime(at p: Place) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        formatter.timeZone = p.timezone
        let originalDateString = formatter.string(from: self)
        let convertedDate = formatter.date(from: originalDateString)
        formatter.timeZone = TimeZone(identifier: "UTC")
        let convertedString = formatter.string(from: convertedDate!)

        let dateFormatter = ISO8601DateFormatter()
        return dateFormatter.date(from: convertedString)!
    }

 /// Create a date from specified parameters
 ///
 /// - Parameters:
 /// - year: The desired year
 /// - month: The desired month
 /// - day: The desired day
 /// - Returns: A `Date` object
    static func from(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ seconds: Int = 0, _ milliSec: Int = 0) -> Date? {
        let calendar = Calendar(identifier: .gregorian)
        var dateComponents = DateComponents()
        dateComponents.year = year
        dateComponents.month = month
        dateComponents.day = day
        dateComponents.hour = hour
        dateComponents.minute = minute
        dateComponents.second = seconds

        return calendar.date(from: dateComponents) ?? nil
    }

    static func from(_ date: Date, hour: Int = 0, _ minute: Int = 0, _ seconds: Int = 0, _ milliSec: Int = 0) -> Date? {
        var dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour], from: date)
 //dateComponents.year = year
 //dateComponents.month = month
 //dateComponents.day = day
        dateComponents.hour = hour
        dateComponents.minute = minute
        dateComponents.second = 0

        return Calendar.current.date(from: dateComponents) ?? nil
    }

    func addSeconds(_ seconds: Int) -> Date{
        let timeInterval = DateComponents(second: seconds)
        let futureDate = Calendar.current.date(byAdding: timeInterval, to: self)!
        return futureDate
    }

    func addMinutes(_ minutes: Int) -> Date{
        let timeInterval = DateComponents(minute: minutes)
        let futureDate = Calendar.current.date(byAdding: timeInterval, to: self)!
        return futureDate
    }

    func addDays(_ days: Int) -> Date{
        let timeInterval = DateComponents(day: days)
        let futureDate = Calendar.current.date(byAdding: timeInterval, to: self)!
        return futureDate
    }

    func addMonths(_ months: Int) -> Date{
        let timeInterval = DateComponents(month: months)
        let futureDate = Calendar.current.date(byAdding: timeInterval, to: self)!
        return futureDate
    }
}

extension TimeZone {
    public func toDouble() -> Double {
        let seconds = self.secondsFromGMT()

        let hours = seconds/3600
        let minutes = abs(seconds/60) % 60

        return Double(hours + minutes/100)
    }
}
