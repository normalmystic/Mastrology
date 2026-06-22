import Foundation

public struct MomentRange: AsyncSequence {
    public typealias Element = Moment
    public var start: Moment
    public var end: Moment
    public var stepType = MomentRangeStepType.Days;
    public var stepValue = 1;
    
    var iterationRange: DateInterval

    public func makeAsyncIterator() -> AsyncIterator {
        return AsyncIterator(step: stepType, stepValue: stepValue, range: iterationRange, place: start.place)
    }  

    public init(from start: Moment, to end: Moment) {
        self.start = start
        self.end = end
        self.iterationRange = DateInterval(start: start.date, end: end.date)
    }

    public struct AsyncIterator: AsyncIteratorProtocol {
        var current:Date
        var iterationRange: DateInterval
        public var stepType = MomentRangeStepType.Days;
        public var stepValue = 1;
        public var place: Place

        mutating public func next() async -> Element? {
            if current < iterationRange.end {
                guard let next = Calendar.current.date(
                    byAdding: getCalendarUnit(), 
                    value: stepValue, to: current) 
                else { return nil }
                
                current = next
                return Moment(current, location: place)
            }

            return nil
        }

        func getCalendarUnit() -> Calendar.Component {
            switch stepType
            {
                case .Days: return .day
                case .Months: return .month
                case .Hours: return .hour
                case .Minutes: return .minute
            }
        }

        init(step: MomentRangeStepType, stepValue: Int, range: DateInterval, place: Place) {
            self.iterationRange = range
            self.stepType = step
            self.stepValue = stepValue
            self.place = place

            self.current = range.start
        }

    }

    public enum MomentRangeStepType {
     case Minutes,
          Hours,
          Days,
          Months
    }

}

public func dates(during range: DateInterval, every delta: Int, unit: Calendar.Component) throws -> [Date] {
        var dates = [Date]()
        var date = range.start
        while date < range.end {
            dates.append(date)
            guard let next = Calendar.current.date(byAdding: unit, value: delta, to: date) else { break }
            date = next
        }
        return dates
}

