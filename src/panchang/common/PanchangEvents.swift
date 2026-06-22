
public struct PanchangSolarLunarDate: Sendable, Equatable {
    public let solarMonth: Int
    public let lunarMonth: Int
    public let tithi: Int
    public let isShuklaPaksha: Bool

    public init(solarMonth: Int, lunarMonth: Int, tithi: Int, isShuklaPaksha: Bool) {
        self.solarMonth = solarMonth
        self.lunarMonth = lunarMonth
        self.tithi = tithi
        self.isShuklaPaksha = isShuklaPaksha
    }
}

public struct PanchangSankranti: Sendable {
    public let moment: Moment
    public let solarMonth: Int

    public init(moment: Moment, solarMonth: Int) {
        self.moment = moment
        self.solarMonth = solarMonth
    }
}