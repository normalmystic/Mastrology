
import Foundation

/// JHora's tithi timing used by `.jhora` tithi-seeded dasas.
///
/// JHora defaults to `use_planet_speed_for_panchangam_end_timings = True`, so
/// the golden fixtures use `tithi_using_planet_speed`: the tithi phase is taken
/// at the birth instant (not at sunrise) and the tithi end is projected forward
/// using the Moon/Sun longitude speeds, scaled by the length of the solar day.
///
/// Everything is expressed through the `Ephemeris` class (`position` for the
/// sidereal longitudes/speeds, `SunTime` for the solar-day length), so the
/// instants, ayanamsa and civil-time convention stay identical to the rest of
/// the native pipeline rather than re-deriving them with raw Swiss Ephemeris.
enum JHoraTithiTiming {
    private static let oneTithi = 360.0 / 30.0

    struct Span: Sendable {
        let tithi: Int
        let startHour: Double
        let endHour: Double

 /// Fraction of the current tithi already elapsed at `birthHour`
 /// (`1 - utils.get_fraction(...)` in JHora).
        func elapsedFraction(at birthHour: Double) -> Double {
            1.0 - fractionLeft(at: birthHour)
        }

 /// JHora `utils.get_fraction`: fraction of the tithi remaining after
 /// `birthHour`.
        private func fractionLeft(at birthHour: Double) -> Double {
            var duration = endHour - startHour
            if startHour < 0 {
                duration = Double(Int(abs(startHour)) / 24 + 1) * 24.0 + endHour - abs(startHour)
            }
            return min((endHour - birthHour) / duration, 1.0)
        }
    }

    static func birthSpan(
        at moment: Moment,
        context: any Context,
        tithiIndex: Int
    ) -> Span {
        let ephemeris = context.siderealEphemeris
        let birthHour = moment.doubleValue

        let moon = ephemeris.position(for: .moon, at: moment)
        let sun = ephemeris.position(for: .sun, at: moment)

        let tithiPhase = FixNumber.withinRange_ExcludeUpper(
            Double(tithiIndex) * (moon.longitude.value - sun.longitude.value),
            lower: 0.0,
            upper: 360.0
        )
        let tit = ceil(tithiPhase / oneTithi)
        let degreesLeft = tit * oneTithi - tithiPhase

        let oneDayHours = SunTime(moment: moment, ephemeris: ephemeris).lengthOfDay()
        let relativeSpeed = moon.speedLongitude - sun.speedLongitude
        let endTime = birthHour + degreesLeft / relativeSpeed * oneDayHours

        let fracLeft = degreesLeft / oneTithi
        let startTime = endTime - (endTime - birthHour) / fracLeft

        return Span(tithi: Int(tit), startHour: startTime, endHour: endTime)
    }

}
