public struct KPContext : Context {
    public var siderealEphemeris: Ephemeris
    public var tropicalEphemeris: Ephemeris
    public var calcOptions: CalculationOptions { options }

    public var options = CalculationOptions()
    
    public var display = DisplayContext();        
    public var place = Places.defaultPlace

    public init() {
        var kpConfig = EphemerisOptions()
        kpConfig.ayanamshaType = .krishnamurti
        EphemerisDataManager.loadFiles()

        let kpSiderealEphemeris = KPSwissEphemeris(config: kpConfig)
        kpSiderealEphemeris.setVariantsToNewResearch()
        self.siderealEphemeris = kpSiderealEphemeris

        options.houses.houseCalculationType = .UsingZodiacCuspalPoints
        options.houses.cuspPositionForHouseCalc = .CuspAsHouseStart

        kpConfig.ayanamshaType = .None
        self.tropicalEphemeris = SwissEphemeris(config: kpConfig)

        options.observerPosition = .topocentric
        options.houses.houseSystemForCusps = .placidus
    }
}