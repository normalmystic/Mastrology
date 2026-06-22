import Foundation

public struct KPCalc : CalculationStrategy {
    let ctx = KPContext()

    public func generate(for moment: Moment) -> Horoscope {
        var h = Horoscope(moment: moment, ctx: ctx)
        populateBodies(&h)

        let calc = CalculateHousePos()
        let houses = calc.siderealHouses(at: moment, with: ctx)
        h.houses = houses
        populateCusps(&h, using: calc)

        SetOccupiedSigns(h: &h, with: ctx.display)
        SetOccupiedNakshatra27(h: &h)
        SetupOccupiedSubsAndSubSubs(h: &h)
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
            return KPGraha(id, tropical: tropical, sidereal: sidereal)
        }

        let celestialId = id.toEphemerisBody()
        let tropical = tEph.position(for: celestialId, at: date)
        let sidereal = sEph.position(for: celestialId, at: date)

        let body = KPGraha(id, tropical: tropical, sidereal: sidereal)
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
        
        addPlanet(.uranus, &h)
        addPlanet(.neptune, &h)
        addPlanet(.pluto, &h)
        
        addPlanet(.lagna, &h)

        if let fortuna = Fortuna(h: h) {
            h.add(fortuna)
        }
    }

    func populateCusps(_ h: inout Horoscope, using calc: CalculateHousePos) {
        let cusps = calc.cuspPoints(at: h.moment, with: h.ctx)
        for cusp in cusps {
            h.add(KPHouseCusp(cusp))
        }
    }

    func addPlanet(_ id: GrahaId, _ h: inout Horoscope) {
        let p = CalculateGrahaPos(id, at: h.moment, with: h.ctx)
        h.add(p)
    }
}

public extension KPCalc {
    func rulingPlanets(in h: Horoscope) -> KPRulingPlanets {
        KPRulingPlanets(in: h)
    }

    func houseSignificators(in h: Horoscope) -> [KPHouseSignificators] {
        KPHouseSignificators.all(in: h)
    }

    func planetSignifications(in h: Horoscope) -> [KPPlanetSignifications] {
        KPPlanetSignifications.all(in: h)
    }

    func grahasInStar(of lord: GrahaId, in h: Horoscope) -> [GrahaId] {
        KPHouseSignificators.grahasInStar(of: lord, in: h)
    }
}
