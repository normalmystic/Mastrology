import Foundation
import CSwissEphemeris

/// Swiss Ephemeris adapter for KP charts that uses `KPAyanamsa` for sidereal
/// offsets instead of Swiss Ephemeris's built-in Krishnamurti sidereal mode.
public final class KPSwissEphemeris: SwissEphemeris, @unchecked Sendable {
    public var variant: KPAyanamsa.Variant = .iau2006
    public var kind: KPAyanamsa.Kind = .true
    
    public func setVariantsToOriginalKPAdvisedVerbally() {
        variant = .kpRefined
        kind = .mean
    }

 /// This research paper can be found at ref-materials/kp/Study of KP Ayanamsa_D.Senthilathiban.pdf
    public func setVariantsToNewResearch() {
        variant = .iau2006
        kind = .true
    }

    public override func ayanamsa(at moment: Moment) -> Double {
        if ctx.ayanamshaType == .None { return 0.0 }

        let days = julianDay(moment)
        return Self.kpAyanamsa(jdUT: days.ut, jdET: days.et, variant: variant, kind: kind)
    }

    public override func position(for planet: EphemerisBodyId, at date: Moment) -> Position {
        let pointer = DoublePtr.allocate(capacity: 6)
        let error = Int8Ptr.allocate(capacity: 256)

        defer {
            pointer.deinitialize(count: 6)
            pointer.deallocate()
            error.deallocate()
        }

        pointer.initialize(repeating: 0, count: 6)

        initialiseFor(date)
        var SwephFlag = getCommonSwephFlags(.None, ctx.observerPosition)
        SwephFlag |= getPlanetSpecificSwephFlags()

        let swePlanetId = GetFlagsForBody(planet)

        let retval = swe_calc_ut(julianDayUT(date), swePlanetId, SwephFlag, pointer, error)

        if retval < 0 {
            _ = String(cString: error)
            return Position()
        }

        var longitude = pointer[0]
        if ctx.ayanamshaType != .None {
            let days = julianDay(date)
            longitude -= Self.kpAyanamsa(jdUT: days.ut, jdET: days.et, variant: variant, kind: kind)
        }

        if planet == EphemerisBodyId.kethu {
            longitude += 180.0
        }

        var pos = Position()
        pos.longitude = Degree(longitude)
        pos.latitude = pointer[1]
        pos.distance = pointer[2]
        pos.speedLongitude = pointer[3]
        pos.speedLatitude = pointer[4]
        pos.speedDistance = pointer[5]
        return pos
    }

    private static func kpAyanamsa(jdUT: Double, jdET: Double,
        variant: KPAyanamsa.Variant, kind: KPAyanamsa.Kind) -> Double {
            KPAyanamsa.degrees(
                jdUT: jdUT, variant: variant, kind: kind,
                deltaTSeconds: (jdET - jdUT) * 86_400.0
            )
    }
}
