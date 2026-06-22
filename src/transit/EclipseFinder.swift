
public enum TransitEclipseType: Sendable {
    case localLunarEclipse
    case globalLunarEclipse
    case localSolarEclipse
    case globalSolarEclipse
}

public typealias TransitEclipseEvent = TransitEvent
public typealias TransitEclipseData = TransitEventData
public typealias TransitEclipseResult = TransitSearchResult

public struct EclipseFinder: TransitMoving {
    public typealias Seed = Moment
    public typealias Result = TransitEclipseResult

    public var eclipseType: TransitEclipseType
    public private(set) var lastResult: TransitEclipseResult?
    public let ephemeris: any Ephemeris

    public var resultFound: Bool { lastResult != nil }

    public init(eclipseType: TransitEclipseType = .globalSolarEclipse,
                context: any Context) {
        self.init(eclipseType: eclipseType, ephemeris: context.siderealEphemeris)
    }

    public init(eclipseType: TransitEclipseType = .globalSolarEclipse,
                ephemeris: any Ephemeris) {
        self.eclipseType = eclipseType
        self.ephemeris = ephemeris
    }

 /// from the reference EclipseFinder.MoveNextFrom
    public mutating func moveNext(from seed: Moment) -> TransitEclipseResult {
        let result = Self.findEclipse(from: seed, type: eclipseType, ephemeris: ephemeris)
        lastResult = result
        return result
    }

    private static func findEclipse(from seed: Moment,
                                    type: TransitEclipseType,
                                    ephemeris: any Ephemeris) -> TransitEclipseResult {
        switch type {
        case .localSolarEclipse:
            let data = ephemeris.getLocalSolarEclipseDataData(at: seed)
            let events = [
                event(data.Solar_Eclipse_Maximum, "Solar Eclipse Maximum", ephemeris),
                event(data.Eclipse_1st_Contact, "Eclipse 1st Contact", ephemeris),
                event(data.Eclipse_2nd_Contact, "Eclipse 2nd Contact", ephemeris),
                event(data.Eclipse_3rd_Contact, "Eclipse 3rd Contact", ephemeris),
                event(data.Eclipse_4th_Contact, "Eclipse 4th Contact", ephemeris),
            ].compactMap { $0 }
            return result(found: data.Solar_Eclipse_Maximum,
                          name: "Local Solar Eclipse",
                          events: events,
                          ephemeris: ephemeris)

        case .globalSolarEclipse:
            let data = ephemeris.getGlobalSolarEclipseDataData(at: seed)
            let events = [
                event(data.Solar_Eclipse_Maximum, "Solar Eclipse Maximum", ephemeris),
                event(data.Eclipse_Begins, "Eclipse Begins", ephemeris),
                event(data.Eclipse_Ends, "Eclipse Ends", ephemeris),
                event(data.Eclipse_Totality_Begins, "Eclipse Totality Begins", ephemeris),
                event(data.Eclipse_Totality_Ends, "Eclipse Totality Ends", ephemeris),
                event(data.Eclipse_Centerline_Begins, "Eclipse Centerline Begins", ephemeris),
                event(data.Eclipse_Centerline_Ends, "Eclipse Centerline Begins", ephemeris),
            ].compactMap { $0 }
            return result(found: data.Eclipse_Totality_Ends,
                          name: "Global Solar Eclipse",
                          events: events,
                          ephemeris: ephemeris)

        case .globalLunarEclipse:
            let data = ephemeris.getGlobalLunarEclipseDataData(at: seed)
            let events = [
                event(data.Lunar_Eclipse_Maximum, "Lunar Eclipse Maximum", ephemeris),
                event(data.Partial_Phase_Begins, "Partial Phase Begins", ephemeris),
                event(data.Partial_Phase_Ends, "Partial Phase Ends", ephemeris),
                event(data.Eclipse_Totality_Begins, "Eclipse Totality Begins", ephemeris),
                event(data.Eclipse_Totality_Ends, "Eclipse Totality Ends", ephemeris),
                event(data.Penumbral_Phase_Begins, "Penumbral Phase Begins", ephemeris),
                event(data.Penumbral_Phase_Ends, "Penumbral Phase Begins", ephemeris),
            ].compactMap { $0 }
            return result(found: data.Eclipse_Totality_Ends,
                          name: "Global Lunar Eclipse",
                          events: events,
                          ephemeris: ephemeris)

        case .localLunarEclipse:
            let data = ephemeris.getLocalLunarEclipseDataData(at: seed)
            let events = [
                event(data.Lunar_Eclipse_Maximum, "Lunar Eclipse Maximum", ephemeris),
                event(data.Partial_Phase_Begins, "Partial Phase Begins", ephemeris),
                event(data.Partial_Phase_Ends, "Partial Phase Ends", ephemeris),
                event(data.Eclipse_Totality_Begins, "Eclipse Totality Begins", ephemeris),
                event(data.Eclipse_Totality_Ends, "Eclipse Totality Ends", ephemeris),
                event(data.Penumbral_Phase_Begins, "Penumbral Phase Begins", ephemeris),
                event(data.Penumbral_Phase_Ends, "Penumbral Phase Begins", ephemeris),
            ].compactMap { $0 }
            return result(found: data.Lunar_Eclipse_Maximum,
                          name: "Local Lunar Eclipse",
                          events: events,
                          ephemeris: ephemeris)
        }
    }

    private static func event(_ moment: Moment?,
                              _ name: String,
                              _ ephemeris: any Ephemeris) -> TransitEclipseEvent? {
        guard let moment else { return nil }
        return TransitEclipseEvent(name: name,
                                   ut: ephemeris.julianDayUT(moment),
                                   moment: moment)
    }

    private static func result(found: Moment?,
                               name: String,
                               events: [TransitEclipseEvent],
                               ephemeris: any Ephemeris) -> TransitEclipseResult {
        TransitEclipseResult(foundUT: found.map { ephemeris.julianDayUT($0) } ?? 0,
                             data: TransitEclipseData(name: name, events: events),
                             foundMoment: found)
    }
}
