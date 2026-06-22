public protocol Context {
    var siderealEphemeris: Ephemeris {get}
    var tropicalEphemeris: Ephemeris {get}

    var calcOptions: CalculationOptions {get}
    var display: DisplayContext { get }
    var place: Place {get}
}