import Foundation

public struct PeriodLength {
    private(set) public var start: Moment
    private(set) public var end: Moment
    private(set) public var year: Int = 0
    private(set) public var month: Int = 0
    private(set) public var day: Int = 0
    private(set) public var hour: Int = 0
    private(set) public var minute: Int = 0
    private(set) public var second: Int = 0


    public var Mid: Moment {
        get
        {
            let t1 = start.date;
            let t2 = end.date;

            let intervalSeconds = t2.timeIntervalSince(t1);
            let middleTime = t1.addSeconds(Int(intervalSeconds / 2));
            return Moment(middleTime, location: start.place);
        }
    }
        
 /// defining Number of days in month; index 0=> january and 11=> December
 /// february contain either 28 or 29 days, that's why here value is -1
 /// which wil be calculate later.
    private var monthDay: [Int] = [31, -1, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 ]
        
    public init(from d1: Moment, to d2: Moment)
    {
        if (d1 < d2) {
            self.start = d1;
            self.end = d2;
        } else {
            self.start = d2;
            self.end = d1;
        }
            
 /// set for february month
 /// if it's to day is less then from day
        if self.start.isLeapYear
        {
 // leap year february contain 29 days
            self.monthDay[1] = 29;
        }
        else
        {
            self.monthDay[1] = 28;
        }


        var startMonth = self.start.month;
        var startYear = self.start.year;
            
        if (self.start.day > self.end.day)
        {
 //subtract months and add those days
            startMonth -= 1;

            if (startMonth == 0) //i.e, if it had been january before subtracting
            {
                startMonth = 12;
                startYear -= 1;
            }

            let daysInMonth = self.monthDay[startMonth - 1];
            self.day = (self.end.day + daysInMonth) - self.start.day;
        }
        else
        {
            self.day = self.end.day - self.start.day;
        }

        if (startMonth > self.end.month)
        {
            self.month = (self.end.month + 12) - (startMonth);
            self.year = self.end.year - startYear - 1;
        }
        else
        {
            self.month = (self.end.month) - (startMonth);
            self.year = self.end.year - startYear;
        }

    }
      
    init(_ length:PeriodLength)
    {
        self.start = length.start;
        self.end = length.end;

        self.year = length.year;
        self.month = length.month;
        self.day = length.day;
        self.hour = length.hour;
        self.minute = length.minute;
        self.second = length.second;
    }
}