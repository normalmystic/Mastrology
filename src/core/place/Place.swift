import Foundation

public struct Place: Sendable {
    public let name: String
    public let longitude:Longitude
    public let latitude: Latitude
    public let timezone: TimeZone

    let altitude : Double = 0
    let atmosphericPressure : Double = 1013.25; //mbar(hPa)
    let atmosphericTemperature : Double = 20; //deg celsuius

    var utcOffset: Double { Double(timezone.secondsFromGMT()/3600) }

 //init(){}

 // init(_ name: String, longitude: String, latitude: String, timezoneOffset: String = "5.30")
 // {
 // self.name = name;
 // self.longitude = Longitude(longitude);
 // self.latitude = Latitude(latitude);
 // self.timezone = TimeZone(abbreviation: timezone)!;
 // }

    public init(_ name: String, longitude: String, latitude: String, timezoneAbbr: String = "IST")
    {
        self.name = name;
        self.longitude = Longitude(longitude);
        self.latitude = Latitude(latitude);
        self.timezone = TimeZone(abbreviation: timezoneAbbr)!;
    }

    public init(_ name: String, longitude: Double, latitude: Double, timezoneAbbr: String = "IST")
    {
        self.name = name;
        self.longitude = Longitude(longitude);
        self.latitude = Latitude(latitude);
        self.timezone = TimeZone(abbreviation: timezoneAbbr)!;
    }

    public init(_ name: String, longitude: Double, latitude: Double, timezoneOffsetHours: Double)
    {
        self.name = name;
        self.longitude = Longitude(longitude);
        self.latitude = Latitude(latitude);
        self.timezone = TimeZone(secondsFromGMT: Int((timezoneOffsetHours * 3_600.0).rounded()))!;
    }

    public func formattedCoordinates() -> String {
        "\(longitude.formattedDMS()), \(latitude.formattedDMS())"
    }

    public func formattedTimeZone(at moment: Moment) -> String {
        let offset = timezone.secondsFromGMT(for: moment.date)
        let absOffset = abs(offset)
        let h = absOffset / 3600
        let m = (absOffset % 3600) / 60
        let s = absOffset % 60
        let direction = offset >= 0 ? "East of GMT" : "West of GMT"
        return String(format: "%d:%02d:%02d (%@)", h, m, s, direction)
    }
}


public enum DayLightDefinition
{
    case FromTimeZone, Off, On
}