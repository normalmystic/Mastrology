
/// One day/night subdivision with an optional planetary ruler.
public struct DayPeriod {
    public var lord: GrahaId
    private(set) public var length: PeriodLength
    private(set) public var start: Moment
    private(set) public var end: Moment

    public var mid: Moment { length.Mid }

    public init(start: Moment, end: Moment, lord: GrahaId = .sun) {
        self.start = start
        self.end = end
        self.lord = lord
        self.length = PeriodLength(from: start, to: end)
    }

    public init(length: PeriodLength, lord: GrahaId = .sun) {
        self.start = length.start
        self.end = length.end
        self.length = length
        self.lord = lord
    }

    public func contains(_ moment: Moment) -> Bool {
        moment.isBetween(start: start, end: end)
    }

    public mutating func adjustEndPeriod(_ end: Moment) {
        self.end = end
        self.length = PeriodLength(from: start, to: end)
    }
}

public struct DayPeriodCollection {
    private(set) public var periods: [DayPeriod] = []
    public var first: DayPeriod? { periods.first }
    public var last: DayPeriod? { periods.last }

    public init() {}

    public func period(for moment: Moment) -> DayPeriod? {
        periods.first { $0.contains(moment) }
    }

    public mutating func add(_ period: DayPeriod) {
        periods.append(period)
    }

    public subscript(_ index: Int) -> DayPeriod {
        get { periods[index - 1] }
        set { periods[index - 1] = newValue }
    }

    public subscript(lord: GrahaId) -> DayPeriod? {
        periods.first { $0.lord == lord }
    }
}
