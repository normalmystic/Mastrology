import Foundation

extension Int {
    public func January(year: Int) -> Date {
        return Date.from(year, 1, self)!
    }

    public func February(year: Int) -> Date {
        return Date.from(year, 2, self)!
    }

    public func March(year: Int) -> Date {
        return Date.from(year, 3, self)!
    }

    public func April(year: Int) -> Date {
        return Date.from(year, 4, self)!
    }

    public func May(year: Int) -> Date {
        return Date.from(year, 5, self)!
    }

    public func June(year: Int) -> Date {
        return Date.from(year, 6, self)!
    }

    public func July(year: Int) -> Date {
        return Date.from(year, 7, self)!
    }

    public func August(year: Int) -> Date {
        return Date.from(year, 8, self)!
    }

    public func September(year: Int) -> Date {
        return Date.from(year, 9, self)!
    }

    public func October(year: Int) -> Date {
        return Date.from(year, 10, self)!
    }

    public func November(year: Int) -> Date {
        return Date.from(year, 11, self)!
    }

    public func December(year: Int) -> Date {
        return Date.from(year, 12, self)!
    }

    public func Time(hours: Int, minutes: Int = 0, seconds: Int = 0) -> Date
    {
        let ds =  Date.from(self, hours, minutes, seconds)!;
        return ds;
    }
        
    public func Time(_ hoursWithMinutes: Double) -> Date {
        let hours = Int(hoursWithMinutes);
        let minutes = Int((hoursWithMinutes - Double(hours))*100); //use only 2 digits after decimal
        
        let ds =  Date.from(self, hours, minutes)!;
        return ds;
    }
}