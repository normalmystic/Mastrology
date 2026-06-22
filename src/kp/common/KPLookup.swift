import Foundation

public enum KPLookup {
    public static func signLord(of id: GrahaId, in h: Horoscope) -> GrahaId {
        guard let body = h.graha(id) else { return .unknown }
        return signLord(of: body)
    }

    public static func starLord(of id: GrahaId, in h: Horoscope) -> GrahaId {
        guard let body = h.graha(id) else { return .unknown }
        return starLord(of: body)
    }

    public static func subLord(of id: GrahaId, in h: Horoscope) -> GrahaId {
        guard let body = h.graha(id) else { return .unknown }
        return subLord(of: body)
    }

    public static func dayLord(for h: Horoscope) -> GrahaId {
        VedicLookup.weekdayRuler(weekdayForKPDay(at: h.moment, in: h))
    }

    public static func weekdayForKPDay(at moment: Moment, in h: Horoscope) -> Weekday {
        guard let ephemeris = h.ctx.siderealEphemeris as? SwissEphemeris
                ?? h.ctx.tropicalEphemeris as? SwissEphemeris else {
            return civilWeekday(at: moment)
        }

        let timings = ephemeris.getDayTimings(at: moment)
        var noonMoment = moment.getNoonMoment()
        if moment.doubleValue < timings.sunrise_localtime {
            noonMoment = noonMoment.addDays(-1)
        }

        return ephemeris.GetWeekDay(JulianDay: ephemeris.julianDayUT(noonMoment))
    }

    public static func civilWeekday(at moment: Moment) -> Weekday {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = moment.place.timezone
        switch calendar.component(.weekday, from: moment.date) {
        case 1: return .Sunday
        case 2: return .Monday
        case 3: return .Tuesday
        case 4: return .Wednesday
        case 5: return .Thursday
        case 6: return .Friday
        case 7: return .Saturday
        default: return .Sunday
        }
    }

    public static func cusp(_ houseNo: Int, in h: Horoscope) -> KPHouseCusp? {
        h.bodies.compactMap { $0 as? KPHouseCusp }.first { $0.code == houseNo }
    }

    public static func occupantGrahaIds(of houseNo: Int, in h: Horoscope) -> [GrahaId] {
        h.grahas.compactMap { graha in
            guard isKPPlanet(graha.code) else { return nil }
            return graha.sidereal.house?.houseNo == houseNo ? graha.code : nil
        }
    }

    public static func grahasInStar(of lord: GrahaId, in h: Horoscope) -> [GrahaId] {
        h.grahas.compactMap { graha in
            guard isKPPlanet(graha.code) else { return nil }
            return starLord(of: graha) == lord ? graha.code : nil
        }
    }

    public static func grahasInSub(of lord: GrahaId, in h: Horoscope) -> [GrahaId] {
        h.grahas.compactMap { graha in
            guard isKPPlanet(graha.code) else { return nil }
            return subLord(of: graha) == lord ? graha.code : nil
        }
    }

    public static func grahasInSubSub(of lord: GrahaId, in h: Horoscope) -> [GrahaId] {
        h.grahas.compactMap { graha in
            guard isKPPlanet(graha.code) else { return nil }
            return subSubLord(of: graha) == lord ? graha.code : nil
        }
    }

    public static func signLord(of body: any CelestialBody) -> GrahaId {
        let sign = body.sidereal.sign?.code ?? body.longi.toZodiacSignCode()
        return VedicLookup.SimpleLordOfZodiacHouse(sign)
    }

    public static func starLord(of body: any CelestialBody) -> GrahaId {
        if let star = body.sidereal.star as? Nakshatra27 {
            return Nakshatra27SubMap.lord(of: star)
        }

        let star = Nakshatra27(body.longi.toNakshatra27Number())
        return Nakshatra27SubMap.lord(of: star)
    }

    public static func subLord(of body: any CelestialBody) -> GrahaId {
        (body as? any KPSubOccupying)?.occupiedSub?.subLord ?? .unknown
    }

    public static func subSubLord(of body: any CelestialBody) -> GrahaId {
        (body as? any KPSubOccupying)?.occupiedSubSub?.subSubLord ?? .unknown
    }

    public static func isKPPlanet(_ id: GrahaId) -> Bool {
        id != .lagna && id != .unknown
    }
}
