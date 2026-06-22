public struct KPChart {
    public let horoscope: Horoscope
    public let calc: KPCalc
    public let display: DisplayContext
    public var kpNo: Int? = nil

    public init(_ moment: Moment, display: DisplayContext? = nil) {
        let calc = KPCalc()
        self.calc = calc
        self.display = display ?? calc.ctx.display
        self.horoscope = calc.generate(for: moment)
    }

    public init(_ moment: Moment, kpNo: Int, display: DisplayContext? = nil) {
        let calc = KPCalc()
        self.calc = calc
        self.display = display ?? calc.ctx.display
        self.horoscope = calc.generate(for: moment, kpNo: kpNo)
        self.kpNo = kpNo
    }

    public init(_ horoscope: Horoscope) {
        let calc = KPCalc()
        self.calc = calc
        self.display = horoscope.ctx.display
        self.horoscope = horoscope
    }
    public init(_ horoscope: Horoscope, kpNo: Int) {
        let calc = KPCalc()
        self.calc = calc
        self.display = horoscope.ctx.display
        self.horoscope = horoscope
        self.kpNo = kpNo
    }

    public var ayanamsa: Ayanamsa {
        Ayanamsa(value: horoscope.ctx.siderealEphemeris.ayanamsa(at: horoscope.moment), type: horoscope.ctx.calcOptions.ayanamsaType)
    }

    public func houseSignificatorsTable() -> DataTable {
        KPHouseSignificatorsTable(horoscope).dataTable()
    }

    public func planetSignificationsTable() -> DataTable {
        KPPlanetSignificationsTable(horoscope).dataTable()
    }

    public var centreText: String {
        var str = """
        \(horoscope.moment.place.name) 
        (\(horoscope.moment.place.formattedCoordinates()))
        \(horoscope.moment.formattedDate())
        \(horoscope.moment.formattedTime())
        Aya: \(ayanamsa.formatted())
        """

        if let kpNo = kpNo {
            str += "\nKP No: \(kpNo)\n"
        }

        return str
    }

    public var cusps: [KPHouseCusp] {
        horoscope.bodies
            .compactMap { $0 as? KPHouseCusp }
            .sorted { $0.code < $1.code }
    }
}