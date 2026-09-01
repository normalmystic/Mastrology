//
// Wrapper/facade note:
// This file intentionally does not implement transit search algorithms. It is a
// stateful wrapper around the concrete transit scrubbers in `src/transit/`,
// providing one page/controller-style API for configuring a movement, advancing
// to the next result, and keeping a history of displayed moves.

import Foundation

/// One row returned by the transit wrapper.
///
/// The lower-level scrubbers return different result shapes: location hits,
/// station hits, panchang boundaries, and eclipse event groups. This wrapper
/// normalizes those into a simple display-ready result while preserving the
/// exact found UT and local `Moment`.
public struct TransitMoveInfo {
    public let body: GrahaId
    public let foundUT: Double
    public let foundMoment: Moment
    public let displayString: String

    public init(body: GrahaId, foundUT: Double, foundMoment: Moment, displayString: String) {
        self.body = body
        self.foundUT = foundUT
        self.foundMoment = foundMoment
        self.displayString = displayString
    }
}

/// Stateful wrapper facade for all transit scrubbers.
///
/// `TransitCoordinator` is the Swift equivalent of the legacy transit move coordinator
/// model, expanded to cover every concrete scrubber currently wired under
/// `src/transit/`. A caller configures one movement with a `set...` method, then
/// repeatedly calls `moveNext()` to append display-ready `TransitMoveInfo`
/// records to `moves`.
///
/// Wrapped components:
/// - `PlanetLocationScrubber` for planet/lagna touching a sign cusp or longitude.
/// - `PlanetMotionScrubber` for direct/retrograde station changes.
/// - `MutualAspectScrubber` for exact two-body angular separations.
/// - `SolarTimelineScrubber` for solar day/month/year boundaries.
/// - `LunarTimelineScrubber` for lunar day/month/tithi boundaries.
/// - `PanchangTransitTracker` for tithi, karana, yoga, and nakshatra boundaries.
/// - `EclipseFinder` for local/global solar and lunar eclipse events.
///
/// This type owns wrapper state only: the active scrubber, the next search seed,
/// and the accumulated display history. Search accuracy remains the
/// responsibility of the concrete scrubbers.
public struct TransitCoordinator {
 /// The currently configured wrapper mode.
    public enum MoverType: Sendable {
 /// Wraps `PlanetLocationScrubber` at the selected sign's 0° cusp.
        case planetTouchesSign
 /// Wraps `PlanetLocationScrubber` at an explicit zodiac longitude.
        case planetTouchesLongitude
 /// Wraps `PlanetMotionScrubber` for the next station.
        case planetChangesDirection
/// Wraps `MutualAspectScrubber` for exact two-body angular separation.
        case mutualAspect
 /// Wraps `SolarTimelineScrubber`.
        case solarTimeline
 /// Wraps `SolarReturnTransit`.
        case solarReturn
 /// Wraps `LunarTimelineScrubber`.
        case lunarTimeline
 /// Wraps `PanchangTransitTracker`.
        case panchangTransit
 /// Wraps `EclipseFinder`.
        case eclipse
    }

    private let context: any Context
    private var view: MoverType?
    private var transitingBody: GrahaId?
    private var touchingSign: ZodiacSign.Name?
    private var touchingLongitudeText: String?
    private var locationScrubber: PlanetLocationScrubber?
    private var motionScrubber: PlanetMotionScrubber?
    private var mutualAspectScrubber: MutualAspectScrubber?
    private var solarScrubber: SolarTimelineScrubber?
    private var solarReturnBirth: Moment?
    private var solarReturnYears: Int?
    private var solarReturnUseSidereal: Bool = false
    private var lunarScrubber: LunarTimelineScrubber?
    private var panchangTracker: PanchangTransitTracker?
    private var eclipseFinder: EclipseFinder?
    private var nextSeedUT: Double?
    private var nextSeedMoment: Moment?

 /// Display-ready history returned by successful `moveNext()` calls.
    public private(set) var moves: [TransitMoveInfo] = []

 /// Whether a wrapped scrubber has been configured and can be advanced.
    public var isMoverInitialised: Bool { view != nil }
 /// American-English alias for callers that do not use the reference spelling.
    public var isMoverInitialized: Bool { isMoverInitialised }

    public init(context: any Context) {
        self.context = context
    }

 /// Configures the wrapper to find when `body` next touches the start cusp
 /// of `sign`.
 ///
 /// This wraps `PlanetLocationScrubber` with the target longitude set to the
 /// sign's zodiac start: Aries = 0°, Taurus = 30°, etc.
    @discardableResult
    public mutating func setTouchesSign(_ body: GrahaId,
                                        _ sign: ZodiacSign.Name,
                                        from start: Moment) -> Bool {
        guard body != .unknown, sign != .Unknown else { return false }

        let signStart = Degree(Double(sign.rawValue - 1) * 30.0)
        configureLocation(body,
                          target: signStart,
                          from: start,
                          view: .planetTouchesSign,
                          sign: sign,
                          longitudeText: nil)
        return true
    }

 /// Configures the wrapper to find when `body` next touches `longitude`.
 ///
 /// This is the typed overload for `PlanetLocationScrubber`. `displayText`
 /// only affects the generated `TransitMoveInfo.displayString`; the actual
 /// search uses the normalized `Degree` value.
    @discardableResult
    public mutating func setTouchesLongitude(_ body: GrahaId,
                                             _ longitude: Degree,
                                             from start: Moment,
                                             displayText: String? = nil) -> Bool {
        guard body != .unknown else { return false }

        configureLocation(body,
                          target: longitude,
                          from: start,
                          view: .planetTouchesLongitude,
                          sign: nil,
                          longitudeText: displayText ?? longitude.formattedDMS())
        return true
    }

 /// Configures the wrapper to find when `body` next touches a longitude
 /// parsed from text.
 ///
 /// Accepted forms are decimal degrees (`"123.45"`) or DMS-like text split by
 /// `.`, `:`, `-`, or whitespace (`"123.27.00"`, `"123:27:00"`). The original
 /// text is preserved for display.
    @discardableResult
    public mutating func setTouchesLongitude(_ body: GrahaId,
                                             _ longitudeText: String,
                                             from start: Moment) -> Bool {
        guard let longitude = Self.parseLongitude(longitudeText) else { return false }
        return setTouchesLongitude(body, longitude, from: start, displayText: longitudeText)
    }

 /// Configures the wrapper to find the next direct/retrograde station for
 /// `body`.
 ///
 /// This wraps `PlanetMotionScrubber`. Sun, Moon, nodes, Lagna, and unknown
 /// bodies are rejected because this port does not model direction changes
 /// for them.
    @discardableResult
    public mutating func setChangesDirection(_ body: GrahaId, from start: Moment) -> Bool {
        guard Self.canChangeDirection(body) else { return false }

        clearConfiguredScrubbers()
        view = .planetChangesDirection
        transitingBody = body
        motionScrubber = PlanetMotionScrubber(searchBody: body, context: context)
        nextSeedUT = context.siderealEphemeris.julianDayUT(start)
        return true
    }

 /// Configures the wrapper to find the next exact angular separation between
 /// two transiting bodies.
    @discardableResult
    public mutating func setMutualAspect(_ bodyA: GrahaId,
                                         _ bodyB: GrahaId,
                                         targetSeparation: Degree,
                                         from start: Moment) -> Bool {
        guard bodyA != .unknown, bodyB != .unknown, bodyA != bodyB else { return false }

        clearConfiguredScrubbers()
        view = .mutualAspect
        mutualAspectScrubber = MutualAspectScrubber(bodyA: bodyA,
                                                    bodyB: bodyB,
                                                    targetSeparation: targetSeparation,
                                                    context: context)
        nextSeedUT = context.siderealEphemeris.julianDayUT(start)
        return true
    }

 /// Configures the wrapper around `SolarTimelineScrubber`.
 ///
 /// `moveNext()` delegates to the scrubber's own `next()` method, so solar
 /// day/month/year advancement follows the concrete scrubber's cursor rules.
    @discardableResult
    public mutating func setSolarTimeline(_ type: SolarTimelineScrubber.Name,
                                          from start: Moment) -> Bool {
        clearConfiguredScrubbers()
        view = .solarTimeline
        solarScrubber = SolarTimelineScrubber(searchStartUT: context.siderealEphemeris.julianDayUT(start),
                                              solarMoverType: type,
                                              context: context)
        return true
    }

 /// Configures the wrapper to emit JHora-style solar-return anchors.
 ///
 /// `startingYears` follows JHora's 1-based convention: `1` returns the
 /// birth instant itself, `2` returns the first annual solar return, and each
 /// `moveNext()` advances one more year.
    @discardableResult
    public mutating func setSolarReturn(from birth: Moment,
                                        startingYears: Int = 1,
                                        useSidereal: Bool = false) -> Bool {
        guard startingYears >= 1 else { return false }
        clearConfiguredScrubbers()
        view = .solarReturn
        solarReturnBirth = birth
        solarReturnYears = startingYears
        solarReturnUseSidereal = useSidereal
        return true
    }

 /// Configures the wrapper around `LunarTimelineScrubber`.
 ///
 /// `lunarDay` returns the next tithi boundary; `lunarMonth` searches for the
 /// configured month-start tithi; `lunarTithi` searches for `tithiToFind`.
 /// `lunarYear` currently mirrors the lower-level scrubber and returns no
 /// result.
    @discardableResult
    public mutating func setLunarTimeline(_ type: LunarTimelineScrubber.Name,
                                          from start: Moment,
                                          tithiToFind: Tithi.Name = .amavasya,
                                          monthStartType: LunarTimelineScrubber.MonthStartType = .amavasya,
                                          maxBoundarySearches: Int = 40) -> Bool {
        clearConfiguredScrubbers()
        view = .lunarTimeline
        lunarScrubber = LunarTimelineScrubber(searchStartUT: context.siderealEphemeris.julianDayUT(start),
                                              lunarMoverType: type,
                                              tithiToFind: tithiToFind,
                                              monthStartType: monthStartType,
                                              maxBoundarySearches: maxBoundarySearches,
                                              context: context)
        return true
    }

 /// Configures the wrapper around `PanchangTransitTracker`.
 ///
 /// The movement selects one of the panchang boundary trackers: tithi,
 /// karana, yoga, or nakshatra. Repeated `moveNext()` calls advance the seed
 /// by ten seconds after a found boundary, matching the old Reference timeline
 /// wrapper's default cursor step.
    @discardableResult
    public mutating func setPanchangTransit(_ movement: PanchangTransitTracker.Movement,
                                            from start: Moment) -> Bool {
        clearConfiguredScrubbers()
        view = .panchangTransit
        panchangTracker = PanchangTransitTracker(movement: movement, context: context)
        nextSeedUT = context.siderealEphemeris.julianDayUT(start)
        return true
    }

 /// Configures the wrapper around `EclipseFinder`.
 ///
 /// The returned `TransitMoveInfo` uses the finder result's main found time
 /// and section name. Detailed eclipse contact events remain available from
 /// `EclipseFinder` itself; this wrapper intentionally exposes only the
 /// normalized move-row shape.
    @discardableResult
    public mutating func setEclipse(_ type: TransitEclipseType, from start: Moment) -> Bool {
        clearConfiguredScrubbers()
        view = .eclipse
        eclipseFinder = EclipseFinder(eclipseType: type, context: context)
        nextSeedMoment = start
        return true
    }

 /// Advances the active wrapped scrubber and appends a normalized move row.
 ///
 /// Returns `nil` when no scrubber is configured or when the underlying
 /// scrubber has no next result for its configured mode, such as lunar-year
 /// timelines or a panchang tracker with no boundary in the searched window.
    public mutating func moveNext() -> TransitMoveInfo? {
        guard let view else { return nil }

        let ephemeris = context.siderealEphemeris
        let body: GrahaId
        let foundUT: Double
        let foundMoment: Moment
        let displayString: String

        switch view {
        case .planetTouchesSign:
            guard var scrubber = locationScrubber,
                  let sign = touchingSign,
                  let configuredBody = transitingBody,
                  let seed = nextSeedUT
            else { return nil }
            let result = scrubber.moveNext(from: seed)
            locationScrubber = scrubber
            body = configuredBody
            foundUT = result.foundUT
            foundMoment = ephemeris.momentFromJulianDay(foundUT, at: context.place)
            nextSeedUT = foundUT + JulianDayDuration.seconds(10)
            let bodyName = Self.bodyName(body, display: context.display)
            let signName = ZodiacSign(sign, with: context.display).name ?? "---"
            displayString = "\(bodyName) touches \(signName)"

        case .planetTouchesLongitude:
            guard var scrubber = locationScrubber,
                  let configuredBody = transitingBody,
                  let seed = nextSeedUT
            else { return nil }
            let result = scrubber.moveNext(from: seed)
            locationScrubber = scrubber
            body = configuredBody
            foundUT = result.foundUT
            foundMoment = ephemeris.momentFromJulianDay(foundUT, at: context.place)
            nextSeedUT = foundUT + JulianDayDuration.seconds(10)
            let bodyName = Self.bodyName(body, display: context.display)
            displayString = "\(bodyName) touches \(touchingLongitudeText ?? result.foundLongitude.formattedDMS())"

        case .planetChangesDirection:
            guard var scrubber = motionScrubber,
                  let configuredBody = transitingBody,
                  let seed = nextSeedUT
            else { return nil }
            let result = scrubber.moveNext(from: seed)
            motionScrubber = scrubber
            body = configuredBody
            foundUT = result.foundUT
            foundMoment = ephemeris.momentFromJulianDay(foundUT, at: context.place)
            nextSeedUT = foundUT + JulianDayDuration.seconds(10)
            let bodyName = Self.bodyName(body, display: context.display)
            displayString = result.becomesDirect
                ? "\(bodyName) becomes direct"
                : "\(bodyName) becomes retrograde"

        case .mutualAspect:
            guard var scrubber = mutualAspectScrubber,
                  let seed = nextSeedUT
            else { return nil }
            let result = scrubber.moveNext(from: seed)
            mutualAspectScrubber = scrubber
            body = result.bodyA
            foundUT = result.foundUT
            foundMoment = ephemeris.momentFromJulianDay(foundUT, at: context.place)
            nextSeedUT = foundUT + JulianDayDuration.seconds(10)
            let aName = Self.bodyName(result.bodyA, display: context.display)
            let bName = Self.bodyName(result.bodyB, display: context.display)
            displayString = "\(aName)-\(bName) exact \(result.targetSeparation.formattedDMS()) separation"

        case .solarTimeline:
            guard var scrubber = solarScrubber else { return nil }
            body = .sun
            foundUT = scrubber.next()
            solarScrubber = scrubber
            foundMoment = ephemeris.momentFromJulianDay(foundUT, at: context.place)
            displayString = "\(Self.solarName(scrubber.solarMoverType)) boundary"

        case .solarReturn:
            guard let birth = solarReturnBirth,
                  let years = solarReturnYears
            else { return nil }
            body = .sun
            foundMoment = SolarReturnTransit.nextSolarDate(
                birth: birth,
                context: context,
                years: years,
                useSidereal: solarReturnUseSidereal
            )
            foundUT = ephemeris.julianDayUT(foundMoment)
            solarReturnYears = years + 1
            displayString = "Solar return year \(years)"

        case .lunarTimeline:
            guard var scrubber = lunarScrubber,
                  let result = scrubber.next()
            else { return nil }
            body = .moon
            lunarScrubber = scrubber
            foundUT = result.foundUT
            foundMoment = ephemeris.momentFromJulianDay(foundUT, at: context.place)
            displayString = "\(Self.lunarName(scrubber.lunarMoverType)): \(Self.tithiName(result.value, display: context.display))"

        case .panchangTransit:
            guard var tracker = panchangTracker,
                  let seed = nextSeedUT,
                  let result = tracker.moveNext(from: seed)
            else { return nil }
            body = .unknown
            panchangTracker = tracker
            foundUT = result.foundUT
            foundMoment = ephemeris.momentFromJulianDay(foundUT, at: context.place)
            nextSeedUT = foundUT + JulianDayDuration.seconds(10)
            displayString = Self.boundaryName(result, display: context.display)

        case .eclipse:
            guard var finder = eclipseFinder,
                  let seed = nextSeedMoment
            else { return nil }
            body = .unknown
            let result = finder.moveNext(from: seed)
            eclipseFinder = finder
            foundUT = result.foundUT
            foundMoment = result.foundMoment ?? ephemeris.momentFromJulianDay(foundUT, at: context.place)
            nextSeedMoment = ephemeris.momentFromJulianDay(foundUT + JulianDayDuration.seconds(10),
                                                           at: context.place)
            displayString = result.data.name
        }

        let info = TransitMoveInfo(body: body,
                                   foundUT: foundUT,
                                   foundMoment: foundMoment,
                                   displayString: displayString)
        moves.append(info)
        return info
    }

 /// Clears the active wrapped scrubber and search seed.
 ///
 /// Existing `moves` history is intentionally retained, matching the legacy
 /// page model where reset clears the mover but not the collected rows.
    public mutating func resetMover() {
        view = nil
        transitingBody = nil
        touchingSign = nil
        touchingLongitudeText = nil
        locationScrubber = nil
        motionScrubber = nil
        mutualAspectScrubber = nil
        solarScrubber = nil
        solarReturnBirth = nil
        solarReturnYears = nil
        solarReturnUseSidereal = false
        lunarScrubber = nil
        panchangTracker = nil
        eclipseFinder = nil
        nextSeedUT = nil
        nextSeedMoment = nil
    }

    private mutating func configureLocation(_ body: GrahaId,
                                            target: Degree,
                                            from start: Moment,
                                            view: MoverType,
                                            sign: ZodiacSign.Name?,
                                            longitudeText: String?) {
        clearConfiguredScrubbers()
        self.view = view
        transitingBody = body
        touchingSign = sign
        touchingLongitudeText = longitudeText
        locationScrubber = PlanetLocationScrubber(searchBody: body,
                                                  transitPoint: target,
                                                  context: context)
        nextSeedUT = context.siderealEphemeris.julianDayUT(start)
    }

    private mutating func clearConfiguredScrubbers() {
        view = nil
        transitingBody = nil
        touchingSign = nil
        touchingLongitudeText = nil
        locationScrubber = nil
        motionScrubber = nil
        mutualAspectScrubber = nil
        solarScrubber = nil
        solarReturnBirth = nil
        solarReturnYears = nil
        solarReturnUseSidereal = false
        lunarScrubber = nil
        panchangTracker = nil
        eclipseFinder = nil
        nextSeedUT = nil
        nextSeedMoment = nil
    }

    private static func canChangeDirection(_ body: GrahaId) -> Bool {
        switch body {
        case .mercury, .venus, .mars, .jupiter, .saturn, .uranus, .neptune, .pluto:
            return true
        case .sun, .moon, .rahu, .kethu, .lagna, .unknown:
            return false
        }
    }

    private static func bodyName(_ body: GrahaId, display: DisplayContext) -> String {
        GrahaNames.displayed(code: body, with: display).name
    }

    private static func solarName(_ type: SolarTimelineScrubber.Name) -> String {
        switch type {
        case .solarDay: return "Solar day"
        case .solarMonth: return "Solar month"
        case .solarYear: return "Solar year"
        }
    }

    private static func lunarName(_ type: LunarTimelineScrubber.Name) -> String {
        switch type {
        case .lunarDay: return "Lunar day"
        case .lunarMonth: return "Lunar month"
        case .lunarYear: return "Lunar year"
        case .lunarTithi: return "Lunar tithi"
        }
    }

    private static func tithiName(_ tithi: Tithi, display: DisplayContext) -> String {
        TithiNames.displayed(tithi.name, with: display)
    }

    private static func boundaryName(_ boundary: PanchangTransitTracker.Boundary,
                                     display: DisplayContext) -> String {
        switch boundary {
        case .tithi(let result):
            return "Tithi: \(TithiNames.displayed(result.value.name, with: display))"
        case .karana(let result):
            return "Karana: \(KaranaNames.displayed(result.value.name, with: display))"
        case .yoga(let result):
            return "Yoga: \(PanchangYogaNames.displayed(result.value.name, with: display))"
        case .nakshatra(let result):
            let name = Nakshatra27Names.displayed(result.value.code, with: display).name
            return "Nakshatra: \(name)"
        }
    }

    private static func parseLongitude(_ text: String) -> Degree? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let separators = CharacterSet(charactersIn: ".:- ").union(.whitespacesAndNewlines)
        let parts = trimmed
            .components(separatedBy: separators)
            .filter { !$0.isEmpty }

        if parts.count == 1, let decimal = Double(parts[0]) {
            return Degree(decimal)
        }

        guard parts.count <= 3,
              let degrees = Double(parts[0])
        else { return nil }

        let minutes = parts.count > 1 ? Double(parts[1]) : 0
        let seconds = parts.count > 2 ? Double(parts[2]) : 0
        guard let minutes, let seconds,
              minutes >= 0, minutes < 60,
              seconds >= 0, seconds < 60
        else { return nil }

        return Degree(degrees + minutes / 60.0 + seconds / 3_600.0)
    }
}
