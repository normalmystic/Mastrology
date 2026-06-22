/// Calculation context for Sarvato Bhadra Chakra.
public struct SBCContext: Context {
    public var siderealEphemeris: Ephemeris
    public var tropicalEphemeris: Ephemeris
    public var calcOptions: CalculationOptions { options }

    public var options: CalculationOptions
    public var display = DisplayContext()
    public var place = Places.defaultPlace

    public init() {
        EphemerisDataManager.loadFiles()

        let options = CalculationOptions()
        options.houses.houseCalculationType = .WholeSignFromLagna
        options.houses.cuspPositionForHouseCalc = .CuspAsHouseStart
        options.ayanamsaType = .lahiri
        options.bodies.IncludeGravitationalDeflection_WhileCalculating = false
        options.bodies.IncludeNutation_WhileCalculating = false
        self.options = options

        var ephemerisOptions = options.toEphemerisOptions()
        self.siderealEphemeris = SwissEphemeris(config: ephemerisOptions)

        ephemerisOptions.ayanamshaType = .None
        self.tropicalEphemeris = SwissEphemeris(config: ephemerisOptions)
    }
}
