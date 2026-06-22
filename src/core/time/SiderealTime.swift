public struct SiderealTime {
    private var _value: Double = 0

    public var value: Double {
        get { _value }
        set {
            _value = FixNumber.withinRange_ExcludeUpper(newValue, lower: 0.0, upper: 24.0)
        }
    }

    public init(value: Double) {
        self.value = value
    }

    public init(at moment: Moment, ephemeris: Ephemeris) {
        self.value = ephemeris.siderealTime(at: moment)
    }

    public func formattedTime() -> String {
        let hms = HMSInfo(value)
        return String(format: "%d:%02d:%02d", hms.hour, hms.minute, Int(hms.second))
    }

    var DisplayString: String {
        formattedTime()
    }
}
