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

        //let kpSiderealEphemeris = KPSwissEphemeris(config: kpConfig)
        //kpSiderealEphemeris.setVariantsToOriginalKPAdvisedVerbally()
        //kpSiderealEphemeris.setVariantsToNewResearch()

        let kpSiderealEphemeris = SwissEphemeris(config: kpConfig)
        self.siderealEphemeris = kpSiderealEphemeris

        options.houses.houseCalculationType = .UsingZodiacCuspalPoints
        options.houses.cuspPositionForHouseCalc = .CuspAsHouseStart
        options.houses.houseSystemForCusps = .placidus

        kpConfig.ayanamshaType = .None
        self.tropicalEphemeris = SwissEphemeris(config: kpConfig)

        options.observerPosition = .topocentric
        options.bodies.planetPositionType = .apparent
        options.bodies.lunarNodesPositionType = .mean
    }
}