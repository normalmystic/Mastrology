public struct VedicCalc : CalculationStrategy {
    public var ctx: VedicContext

    public init(context: VedicContext = VedicContext()) {
        self.ctx = context
    }

    public init(options: VedicCalculationOptions) {
        self.init(context: VedicContext(options: options))
    }

    public func generate(for moment: Moment) -> Horoscope {
        var h = Horoscope(moment: moment, ctx: ctx)
        populateBodies(&h)

        let calc = CalculateHousePos()
        let houses = calc.siderealHouses(at: moment, with: ctx)
        h.houses = houses

        SetOccupiedSigns(h: &h, with: ctx.display)
        SetOccupiedNakshatra27(h: &h)
        SetOccupiedHouses(h: &h, with: ctx.display)

        VedicSpecialBodyGenerator.populateAuxiliaryPositioned(into: &h)
        VedicSpecialBodyGenerator.populateSahamas(into: &h)
        
        SetOccupiedSigns(h: &h, with: ctx.display)
        SetOccupiedNakshatra27(h: &h)
        SetOccupiedHouses(h: &h, with: ctx.display)

        VedicSignBodyGenerator.populateSignBased(into: &h)
        SetOccupiedSigns(h: &h, with: ctx.display)
        SetOccupiedNakshatra27(h: &h)
        SetOccupiedHouses(h: &h, with: ctx.display)

        return h
    }

    func CalculateGrahaPos(_ id: GrahaId, at date:Moment, with  ctx: Context) -> any Graha {
        let tEph = ctx.tropicalEphemeris
        let sEph = ctx.siderealEphemeris

 // The lagna (ascendant) is a chart angle, not an ephemeris body: it must be
 // read from the ascendant, not looked up as a planet (`.lagna` has no
 // EphemerisBodyId and would otherwise fall through to Swiss-Eph id 0 = Sun).
        if id == .lagna {
            let tropical = tEph.ascendant(at: date)
            let sidereal = sEph.ascendant(at: date)
            return VedicGraha(id, tropical: tropical, sidereal: sidereal)
        }

        let celestialId = id.toEphemerisBody()
        let tropical = tEph.position(for: celestialId, at: date)
        let sidereal = sEph.position(for: celestialId, at: date)

        let body = VedicGraha(id, tropical: tropical, sidereal: sidereal)
        return body;
    }

    func populateBodies(_ h: inout Horoscope) {
        addPlanet(.sun, &h)
        addPlanet(.moon, &h)
        addPlanet(.mars, &h)
        addPlanet(.mercury, &h)
        addPlanet(.jupiter, &h)
        addPlanet(.venus, &h)
        addPlanet(.saturn, &h)
        addPlanet(.rahu, &h)
        addPlanet(.kethu, &h)
        
        addPlanet(.lagna, &h)
    }

    func addPlanet(_ id: GrahaId, _ h: inout Horoscope) {
        let p = CalculateGrahaPos(id, at: h.moment, with: h.ctx)
        h.add(p)
    }
}
