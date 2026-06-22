/// Duration helpers expressed as fractions of a Julian day.
public enum JulianDayDuration {
    public static let secondsPerDay = 24.0 * 60.0 * 60.0

    public static let oneSecond = seconds(1)
    public static let oneMinute = minutes(1)

    public static func seconds(_ value: Double) -> Double {
        value / secondsPerDay
    }

    public static func minutes(_ value: Double) -> Double {
        seconds(value * 60.0)
    }
}
