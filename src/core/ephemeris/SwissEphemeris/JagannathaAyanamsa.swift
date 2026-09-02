import Foundation
import CSwissEphemeris

/// Jagannatha ayanamsa calculation helpers.
///
/// P.V.R. Narasimha Rao's Jagannatha ayanamsa projects planetary coordinates
/// onto the solar-system invariable plane (Vishnunabhi) and fixes Spica
/// (Chitra) at 180° on that plane.
public struct JagannathaAyanamsa {

    /// Flags for a graha's geometric J2000 position used by the projection:
    /// `SEFLG_J2000` (fixed reference frame so the plane constants stay valid),
    /// `SEFLG_TRUEPOS` (true geometric position, JHora's `TruePositions=1`), and
    /// `SEFLG_XYZ` (Cartesian, required to project off the ecliptic).
    static let grahaProjectionFlags: Int32 = SEFLG_XYZ | SEFLG_J2000 | SEFLG_TRUEPOS

    // MARK: - Plane geometry

    /// Projects a **J2000-ecliptic** Cartesian point (x, y, z) onto the
    /// invariable plane and returns its longitude there, normalised to
    /// [0, 360). Uses Swiss Ephemeris's exact internal SSY plane constants
    /// and rotation order via the C bridge, ensuring consistency with
    /// Swiss's `swi_trop_ra2sid_lon_sosy`.
    public static func projectToInvariablePlane(x: Double, y: Double, z: Double) -> Double {
        swe_mastrology_ssy_project_ecl_j2000(x, y, z)
    }

    // MARK: - Ayanamsa values

    /// Jagannatha plane ayanamsa: Spica's J2000 geometric position projected
    /// onto the invariable plane, anchored so Chitra sits at 180°. This is the
    /// offset removed from each projected graha; it is an internal reference in
    /// the J2000 frame and is **not** the value JHora shows as "Ayanamsa" (that
    /// scalar — used for the Lagna/houses — is `jagannathaDisplayAyanamsa`).
    public static func jagannathaPlaneAyanamsa(julianDayET jdET: Double) -> Double {
        var buffer = [Double](repeating: 0.0, count: 6)
        var serr = [CChar](repeating: 0, count: 256)

        let starPointer = UnsafeMutablePointer<CChar>.allocate(capacity: 256)
        defer { starPointer.deallocate() }
        let name = "Spica"
        starPointer.initialize(from: name, count: name.utf8.count)
        starPointer[name.utf8.count] = 0

        let status = swe_fixstar2(starPointer, jdET, grahaProjectionFlags, &buffer, &serr)
        guard status >= 0 else { return 0.0 }

        var ayanamsa = projectToInvariablePlane(x: buffer[0], y: buffer[1], z: buffer[2]) - 180.0
        if ayanamsa < 0 { ayanamsa += 360.0 }
        return ayanamsa
    }

    /// JHora's **displayed** Jagannatha ayanamsa — the scalar used for the
    /// earth-anchored Lagna and houses (grahas use the per-body projection
    /// above).
    ///
    /// Unlike a star-based ayanamsa, this is measured **on the invariable
    /// plane**, consistently with the graha projection: it is the plane-longitude
    /// gap between the projected sidereal zero (Chitra anchored at 180°, i.e.
    /// the plane ayanamsa) and the projected **equinox of date**. This is why
    /// JHora's Jagannatha value sits ~50″ above True Chitra — the extra offset
    /// is purely the difference between measuring the equinox on the plane
    /// versus on the ecliptic.
    ///
    /// The equinox of date is precessed to J2000 using Swiss Ephemeris's
    /// internal precession model via the C bridge. The J2000 equinox direction
    /// is then projected onto the invariable plane.
    public static func jagannathaDisplayAyanamsa(julianDayET jdET: Double) -> Double {
        let planeAyanamsa = jagannathaPlaneAyanamsa(julianDayET: jdET)
        // The equinox of date is the x-axis of the ecliptic-of-date frame.
        let equinoxJ2000 = precessEclipticOfDateToJ2000((1.0, 0.0, 0.0), julianDayET: jdET)
        let projectedEquinox = projectToInvariablePlane(x: equinoxJ2000.0, y: equinoxJ2000.1, z: equinoxJ2000.2)

        var ayanamsa = (planeAyanamsa - projectedEquinox).truncatingRemainder(dividingBy: 360.0)
        if ayanamsa < 0 { ayanamsa += 360.0 }
        return ayanamsa
    }

    // MARK: - Graha projection

    /// Jagannatha sidereal longitude of a graha: its J2000 geometric position
    /// projected onto the invariable plane, minus the plane ayanamsa. Returns
    /// `nil` if the body cannot be resolved (caller then falls back).
    ///
    /// This is JHora's per-graha Vishnu-nabhi projection. The Lagna and houses
    /// use the scalar displayed ayanamsa. Matches live JHora to < 1″ for every
    /// graha.
    public static func grahaLongitude(swePlanetId: Int32,
                                      julianDayUT jdUT: Double,
                                      julianDayET jdET: Double) -> Double? {
        var buffer = [Double](repeating: 0.0, count: 6)
        var serr = [CChar](repeating: 0, count: 256)

        let status = swe_calc_ut(jdUT, swePlanetId, grahaProjectionFlags, &buffer, &serr)
        guard status >= 0 else { return nil }

        let projected = projectToInvariablePlane(x: buffer[0], y: buffer[1], z: buffer[2])
        let ayanamsa = jagannathaPlaneAyanamsa(julianDayET: jdET)

        var longitude = (projected - ayanamsa).truncatingRemainder(dividingBy: 360.0)
        if longitude < 0 { longitude += 360.0 }
        return longitude
    }

    // MARK: - Precession bridge

    /// Precesses an **ecliptic-of-date** unit vector back to the **J2000
    /// ecliptic** frame using Swiss Ephemeris's internal precession/obliquity
    /// model via the C bridge.
    static func precessEclipticOfDateToJ2000(_ v: (Double, Double, Double),
                                              julianDayET jdET: Double) -> (Double, Double, Double) {
        var input = [v.0, v.1, v.2]
        var output = [Double](repeating: 0.0, count: 3)
        swe_mastrology_precess_ecl_date_to_j2000(jdET, &input, &output)
        return (output[0], output[1], output[2])
    }
}
