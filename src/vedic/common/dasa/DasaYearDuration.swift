
import Foundation

public enum DasaYearDuration {
    public static let meanSiderealYear = AstroConstants.meanSiderealYear
    public static let meanTropicalYear = 365.242190
    public static let meanLunarYear = 354.36707
    public static let meanSynodicMonth = 29.530588853
    public static let averageGregorianYear = 365.2425

    public static func days(
        for type: VedicCalculationOptions.DasaCalcOptions.DasaYearDurationType,
        at moment: Moment,
        context: any Context,
        savanaMethod: VedicCalculationOptions.DasaCalcOptions.SavanaYearMethod = .jhoraProspective
    ) -> Double {
        switch type {
        case .meanSiderealYear:
            return meanSiderealYear
        case .trueSiderealYear:
            return solarIngressYear(
                near: moment,
                ephemeris: context.siderealEphemeris,
                target: Degree(0.0)
            ) ?? meanSiderealYear
        case .meanTropicalYear:
            return meanTropicalYear
        case .trueTropicalYear:
            return solarIngressYear(
                near: moment,
                ephemeris: context.tropicalEphemeris,
                target: Degree(0.0)
            ) ?? meanTropicalYear
        case .savanaYear:
            return savanaYear(near: moment, ephemeris: context.siderealEphemeris, method: savanaMethod)
        case .meanLunarYear:
            return meanLunarYear
        case .trueLunarYear:
            return trueTithiYear(near: moment, ephemeris: context.siderealEphemeris) ?? meanLunarYear
        case .gregorianYear:
            return averageGregorianYear
        }
    }

    public static func savanaYear(
        near moment: Moment,
        ephemeris: any Ephemeris,
        method: VedicCalculationOptions.DasaCalcOptions.SavanaYearMethod
    ) -> Double {
        let start: Moment
        let end: Moment
        switch method {
        case .jhoraProspective:
            start = moment
            end = moment.addDays(360)
        case .midpoint:
            start = moment.addDays(-180)
            end = moment.addDays(180)
        case .retrospective360To0:
            start = moment.addDays(-360)
            end = moment
        }

        let startSunrise = ephemeris.julianDayUT(ephemeris.getDayTimings(at: start).SunriseMoment)
        let endSunrise = ephemeris.julianDayUT(ephemeris.getDayTimings(at: end).SunriseMoment)
        return endSunrise - startSunrise
    }

    private static func solarIngressYear(
        near moment: Moment,
        ephemeris: any Ephemeris,
        target: Degree
    ) -> Double? {
        let place = moment.place
        let jd = ephemeris.julianDayUT(moment)
        let stateAt = EphemerisSearch.bodyState(ephemeris: ephemeris, place: place)
        let sunLongitude: EphemerisSearch.LongitudeAt = { ut in stateAt(.sun, ut).longitude }
        let previous = EphemerisSearch.crossing(near: jd - 370.0, target: target, longitude: sunLongitude)
        let next = EphemerisSearch.crossing(near: jd, target: target, longitude: sunLongitude)
        guard previous < next else { return nil }
        return next - previous
    }

    private static func trueTithiYear(near moment: Moment, ephemeris: any Ephemeris) -> Double? {
        let place = moment.place
        let jd = ephemeris.julianDayUT(moment)
        let stateAt = EphemerisSearch.bodyState(ephemeris: ephemeris, place: place)
        let tithiLongitude: EphemerisSearch.LongitudeAt = { ut in
            let sun = stateAt(.sun, ut).longitude
            let moon = stateAt(.moon, ut).longitude
            return moon.sub(sun)
        }
        let target = tithiLongitude(jd)
        let seed = jd + 12.0 * meanSynodicMonth - 2.0
        let end = EphemerisSearch.crossing(near: seed, target: target, longitude: tithiLongitude)
        return end - jd
    }
}
