
/// Calendar-realized remaining length for a dasa timeline entry.
public struct DasaRemainingPeriod {
    public let lord: any Graha
    public let period: PeriodLength

    public init(lord: any Graha, period: PeriodLength) {
        self.lord = lord
        self.period = period
    }
}
