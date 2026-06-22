import Foundation

extension Moment {
    public func FromLastWeek() -> MomentRange
    {
        return FromLastDays(7);
    }
    
    public func FromLastMonth() -> MomentRange
    {
        return FromLastMonths(1);
    }
    
    public func FromLastSixMonths() -> MomentRange
    {
        return FromLastMonths(6);
    }
    
    public func FromLastDays(_ days: Int) -> MomentRange
    {
        let start = self.addDays(-1*days);
        return start.To(self)
    }
    
    public func FromLastMonths(_ months: Int) -> MomentRange
    {
        let start = self.addMonths(-1*months);
        return start.To(self)
    }
    
    public func To(_ endDate: Date) -> MomentRange
    {
        let end = Moment(endDate, location: self.place);
        return To(end)
    }
    
    public func To(_ end: Moment) -> MomentRange
    {
        let moments = MomentRange( from: self, to: end)
        return moments
    }

    public func isBetween(start: Moment, end: Moment) -> Bool {
        date >= start.date && date <= end.date
    }

    public func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        formatter.timeZone = place.timezone
        return formatter.string(from: date)
    }

    public func formattedTime() -> String {
        String(format: "%d:%02d:%02d", hour, minute, second)
    }
    
}