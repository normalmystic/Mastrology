/// Implements the KP Ayanamsa calculations from the book "KP Ayanamsa with Modern Precession Theories" by D. Senthilathiban.
/// This research paper can be found at ref-materials/kp/Study of KP Ayanamsa_D.Senthilathiban.pdf
import Foundation
//import CSwissEphemeris // adjust to your SE binding / SwiftAA wrapper

/// KP / Vedic ayanamsa, Aligned with D. Senthilathiban,
/// "Study of KP Ayanamsa with Modern Precession Theories" (2019).
///
/// Two axes of configuration:
/// 1. `Variant` — which precession model + epoch defines the MEAN ayanamsa.
/// 2. `Kind` — `.mean` or `.true`. True = mean + nutation in longitude (Δψ),
/// using IAU2000A (13 luni-solar terms, the book's recommended set).
///
/// Defaults follow the BOOK's recommendation, not the historical KP value:
/// - Variant `.iau2006` (Case E, Capitaine et al.) is the book's reference standard.
/// - Kind `.true` is what the author recommends for cuspal/planetary accuracy.
/// For faithful-to-KSK traditional KP instead, use `.kpRefined` (Case B).
///
/// Every constant below was reproduced from scratch and matched the book:
/// - Newcomb integration constants: last-decimal agreement.
/// - Case E mean @ J2000 = 23°46'46.704".
/// - IAU2000A Δψ @ J2000 = -13.919" (reference ~ -13.93"; gap is the
/// intended 13-term truncation).
public enum KPAyanamsa {

 // MARK: Configuration

    public enum Variant {
        case newcombJ1821   // Case A: Newcomb J1821, 50.23992"/Julian yr
        case kpRefined      // Case B: Newcomb B1821, 50.2388475"/tropical yr (KSK / KP Straight Line)
        case newcombB1900   // Case C: Newcomb B1900, 50.2564"/tropical yr
        case iau2006        // Case E: Capitaine IAU2006 (book's recommended default)
    }

    public enum Kind {
        case mean
        case `true`         // mean + IAU2000A nutation in longitude
    }

 // MARK: Shared constants

 /// JD (UT) of the zero-ayanamsa epoch: 21 Mar 291 AD 04:09 UT.
    static let zeroEpochJD = 1_827_424.67291667
    private static let DEG_PER_ARCSEC = 1.0 / 3600.0
    private static let TROPICAL_YEAR  = 365.242198781
    private static let JULIAN_YEAR    = 365.25
    private static let JULIAN_CENTURY = 36525.0
    private static let J2000_JD       = 2_451_545.0

 // MARK: Mean ayanamsa

 /// Mean ayanamsa in arcseconds for a JD (UT), per the chosen variant.
    static func meanArcsec(jdUT: Double, variant: Variant = .iau2006) -> Double {
        switch variant {
        case .newcombJ1821:
 // P = C + 50.23992*T + 0.00011125*T^2 ; T in Julian yr from J1821
            let t = (jdUT - 2_386_165.25) / JULIAN_YEAR
            return 76594.0942006826 + 50.23992 * t + 0.00011125 * t * t
        case .kpRefined:
            let t = (jdUT - 2_386_166.1798163) / TROPICAL_YEAR
            return 76594.2109545443 + 50.2388475 * t + 0.00011125 * t * t
        case .newcombB1900:
            let t = (jdUT - 2_415_020.31352) / TROPICAL_YEAR
            return 80563.7339987061 + 50.2564 * t + 0.00011125 * t * t
        case .iau2006:
 // P = C + 5028.796195*T + 1.1054348*T^2 ; T in Julian centuries from J2000
            let t = (jdUT - J2000_JD) / JULIAN_CENTURY
            return 85606.70378147 + 5028.796195 * t + 1.1054348 * t * t
        }
    }

 // MARK: Nutation in longitude (IAU2000A, 13 luni-solar terms)

 /// IAU2000A Δψ in arcseconds. T = Julian centuries (TT) from J2000.
 /// Fundamental arguments and amplitudes from the book's Table 2 / Table 17.
    static func nutationLongitudeArcsec(tCenturies T: Double) -> Double {
        let twoPi = 2.0 * Double.pi
        let arcsecToRad = Double.pi / (180.0 * 3600.0)

 // Fundamental luni-solar arguments (arcsec), reduced to [0, 2pi) rad.
        func fa(_ a0: Double, _ a1: Double, _ a2: Double, _ a3: Double, _ a4: Double) -> Double {
            let s = a0 + a1*T + a2*T*T + a3*T*T*T + a4*T*T*T*T
            var r = (s * arcsecToRad).truncatingRemainder(dividingBy: twoPi)
            if r < 0 { r += twoPi }
            return r
        }
        let l  = fa(485868.249036, 1717915923.2178, 31.8792, 0.051635, -0.00024470)
        let lp = fa(1287104.793050, 129596581.0481, -0.5532, 0.000136, -0.00001149)
        let F  = fa(335779.526232, 1739527262.8478, -12.7512, -0.001037, 0.00000417)
        let D  = fa(1072260.703690, 1602961601.2090, -6.3706, 0.006593, -0.00003169)
        let Om = fa(450160.398036, -6962890.5431, 7.4722, 0.007702, -0.00005939)

 // (Ci arcsec, multipliers on l, l', F, D, Omega)
        let terms: [(Double, (Double, Double, Double, Double, Double))] = [
            (-17.2064161, (0, 0, 0, 0, 1)),   // Omega
            ( -1.3170906, (0, 0, 2, -2, 2)),  // 2(F - D + Om)
            ( -0.2276413, (0, 0, 2, 0, 2)),   // 2(F + Om)
            (  0.2074554, (0, 0, 0, 0, 2)),   // 2 Om
            (  0.1475877, (0, 1, 0, 0, 0)),   // l'
            (  0.0711159, (1, 0, 0, 0, 0)),   // l
            ( -0.0516821, (0, 1, 2, -2, 2)),  // l' + 2(F - D + Om)
            ( -0.0387298, (0, 0, 2, 0, 1)),   // 2F + Om
            ( -0.0301461, (1, 0, 2, 0, 2)),   // l + 2(F + Om)
            (  0.0215829, (0, -1, 2, -2, 2)), // -l' + 2(F - D + Om)
            (  0.0156994, (-1, 0, 0, 2, 0)),  // 2D - l
            (  0.0128227, (0, 0, 2, -2, 1)),  // 2(F - D) + Om
            (  0.0123457, (-1, 0, 2, 0, 2)),  // -l + 2(F + Om)
        ]

        var sum = 0.0
        for (ci, m) in terms {
            let phi = m.0*l + m.1*lp + m.2*F + m.3*D + m.4*Om
            sum += ci * Foundation.sin(phi)
        }
 // Secular term on the leading Omega term: -0.0174666 * T * sin(Om)
        sum += -0.0174666 * T * Foundation.sin(Om)
        return sum
    }

 // MARK: Public ayanamsa

 /// Ayanamsa in degrees. `jdUT` for the mean part; nutation uses TT internally.
 /// Pass `deltaTSeconds` if you want exact TT for nutation; default 0 is fine
 /// at KP precision (Δψ changes < 1e-3 arcsec over a minute of ΔT).
    static func degrees(
        jdUT: Double,
        variant: Variant = .iau2006,
        kind: Kind = .true,
        deltaTSeconds: Double = 0
    ) -> Double {
        var arcsec = meanArcsec(jdUT: jdUT, variant: variant)
        if kind == .true {
            let jdTT = jdUT + deltaTSeconds / 86400.0
            let T = (jdTT - J2000_JD) / JULIAN_CENTURY
            arcsec += nutationLongitudeArcsec(tCenturies: T)
        }
        return arcsec * DEG_PER_ARCSEC
    }

 // MARK: Sidereal longitude

 /// Nirayana (sidereal) longitude in [0,360) for a body.
 ///
 /// Input is a single UNIVERSAL TIME instant (`jdUT`). The two clocks SE and
 /// the ayanamsa need are derived here so they cannot disagree:
 /// - `swe_calc` requires TT (= ET), so we form jdTT = jdUT + ΔT, with ΔT
 /// taken from SE's own `swe_deltat`. Feeding UT here would offset the
 /// body by ΔT·(its speed); for the Moon that is ~30 arcsec today, a
 /// real cuspal-level error.
 /// - the ayanamsa's mean term is defined in UT, so it receives jdUT, and
 /// its nutation term gets the matching ΔT to reach TT internally.
 ///
 /// `flags` MUST be tropical (do NOT set SEFLG_SIDEREAL); we subtract the
 /// KP ayanamsa ourselves.
 // static func siderealLongitude(
 // jdUT: Double,
 // body: Int32,
 // flags: Int32,
 // variant: Variant = .iau2006,
 // kind: Kind = .true
 // ) -> Double {
 // // ΔT in days from SE, then seconds for the ayanamsa nutation term.
 // let deltaTDays = swe_deltat(jdUT)
 // let jdTT = jdUT + deltaTDays
 // let deltaTSeconds = deltaTDays * 86400.0

 // var xx = [Double](repeating: 0, count: 6)
 // var serr = [CChar](repeating: 0, count: 256)
 // let rc = swe_calc(jdTT, body, flags, &xx, &serr)
 // precondition(rc >= 0, "swe_calc failed: \(String(cString: serr))")

 // let ayan = degrees(jdUT: jdUT, variant: variant, kind: kind,
 // deltaTSeconds: deltaTSeconds)
 // var sid = xx[0] - ayan
 // sid = sid.truncatingRemainder(dividingBy: 360.0)
 // if sid < 0 { sid += 360.0 }
 // return sid
 // }
}

#if DEBUG
fileprivate enum KPAyanamsaSelfTest {
    static func run() {
 // Zero epoch -> ~0 mean for every variant.
        for v in [KPAyanamsa.Variant.kpRefined, .iau2006, .newcombJ1821, .newcombB1900] {
            let z = KPAyanamsa.meanArcsec(jdUT: KPAyanamsa.zeroEpochJD, variant: v)
            assert(abs(z) < 1e-2, "zero epoch nonzero for \(v): \(z)")
        }
 // KP Refined mean @ J2000 = 23.775165 deg (book Eqn 7).
        assert(abs(KPAyanamsa.degrees(jdUT: 2_451_545.0, variant: .kpRefined, kind: .mean) - 23.775165) < 1e-5)
 // Case E mean @ J2000 = 23.779640 deg (book Eqn 18).
        assert(abs(KPAyanamsa.degrees(jdUT: 2_451_545.0, variant: .iau2006, kind: .mean) - 23.779640) < 1e-5)
 // IAU2000A Δψ @ J2000 ≈ -13.919 arcsec.
        assert(abs(KPAyanamsa.nutationLongitudeArcsec(tCenturies: 0) - (-13.919)) < 5e-3)
 // Case E true @ J2000 = 23.775774 deg.
        assert(abs(KPAyanamsa.degrees(jdUT: 2_451_545.0, variant: .iau2006, kind: .true) - 23.775774) < 1e-5)
        print("KPAyanamsa self-test passed.")
    }
}
#endif