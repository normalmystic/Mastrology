// Closeness as a function of time across a result range: the peak (tightest) moment and
// score, the average over the range, and the values at the start and end.

public struct ResultCloseness: Sendable {
    public struct Peak: Sendable {
        public var moment: Moment
        public var score: Double
        public init(moment: Moment, score: Double) {
            self.moment = moment
            self.score = score
        }
    }

    public var peak: Peak
    public var average: Double
    public var atStart: Double
    public var atEnd: Double

    public init(peak: Peak, average: Double, atStart: Double, atEnd: Double) {
        self.peak = peak
        self.average = average
        self.atStart = atStart
        self.atEnd = atEnd
    }
}
