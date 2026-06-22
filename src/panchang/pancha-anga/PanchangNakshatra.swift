//
// The panchang nakshatra: the Moon's 27-fold stellar division.

import Foundation

/// A panchang nakshatra (1...27), derived from the Moon longitude.
public struct PanchangNakshatra {
    public let number: Int
 /// Degrees of this nakshatra remaining.
    public let offset: Double
    public let pada: Int

    public var name: Nakshatra27.Name { Nakshatra27.Name(rawValue: number) ?? .Unknown }
    public var base: Double { Double(number - 1) * Nakshatra27.arcLength }
    public var percentageLeft: Double { (offset / Nakshatra27.arcLength * 100).rounded(toPlaces: 2) }

    public init(moon: Degree) {
        let raw = Int(floor(moon.value / Nakshatra27.arcLength)) + 1
        self.number = FixNumber.withinRange(raw, lower: 1, upper: 27)
        let base = Double(self.number - 1) * Nakshatra27.arcLength
        let traversed = moon.value - base
        self.offset = Nakshatra27.arcLength - traversed
        let rawPada = Int(floor((traversed + Numeric.epsilon) / (Nakshatra27.arcLength / 4.0))) + 1
        self.pada = FixNumber.withinRange(rawPada, lower: 1, upper: 4)
    }

    public init(number: Int) {
        self.number = FixNumber.withinRange(number, lower: 1, upper: 27)
        self.offset = 0
        self.pada = 1
    }

    public func lord() -> GrahaId {
        VimsottariDasaSystem.lordOfNakshatra(number)
    }

    public func displayFullString(with ctx: DisplayContext) -> String {
        let star = Nakshatra27Names.displayed(name, with: ctx)
        let lordName = GrahaNames.displayed(code: lord(), with: ctx).name
        return String(format: "%@ %d (%@) %.2f%% left", star.name, pada, lordName, percentageLeft)
    }

    public static func span(at moment: Moment, moon: Degree, context: any Context) -> PanchangNakshatraSpan {
        let number = PanchangNakshatra(moon: moon).number
        let startTarget = Degree(Double(number - 1) * Nakshatra27.arcLength)
        let endTarget = Degree(Double(FixNumber.withinRange(number + 1, lower: 1, upper: 27) - 1) * Nakshatra27.arcLength)
        let jd = context.siderealEphemeris.julianDayUT(moment)
        let moonLongitude = EphemerisSearch.moonLongitude(context: context)
        let start = EphemerisSearch.refine(start: jd - 1.0, end: jd, target: startTarget, longitude: moonLongitude)
        let end = EphemerisSearch.refine(start: jd, end: jd + 1.0, target: endTarget, longitude: moonLongitude)
        return PanchangNakshatraSpan(number: number, startUT: start, endUT: end)
    }
}

public struct PanchangNakshatraSpan: Sendable, Equatable {
    public let number: Int
    public let startUT: Double
    public let endUT: Double

    public init(number: Int, startUT: Double, endUT: Double) {
        self.number = number
        self.startUT = startUT
        self.endUT = endUT
    }
}
