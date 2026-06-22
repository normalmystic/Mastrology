public struct DayTimings
{
    public var SunriseMoment : Moment!
    public var SunsetMoment: Moment!
    public var NextSunriseMoment: Moment!

    public var next_sunrise_localtime: Double = 0
    public var next_sunset_localtime: Double = 0
    public var sunrise_localtime: Double = 0
    public var sunset_localtime: Double = 0
        
    public var DayLength: Double = 0
    public var NightLength: Double = 0
    public var TotalSolarDayLength: Double = 0
}