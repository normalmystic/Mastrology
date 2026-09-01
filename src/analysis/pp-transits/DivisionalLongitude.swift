import Foundation

/// A JHora/P.V.R.-style projected longitude inside a divisional chart.
///
/// The existing core `Varga.extrapolatedLongitude(from:)` is intentionally left
/// untouched. This value is the PP-transit technique's calibrated projection:
/// keep the divisional sign, then scale the source longitude within its sign
/// by the varga factor into a full 0...30 degree sign space.
public struct DivisionalLongitude: Sendable, CustomStringConvertible {
    public let chart: DivisionalChart
    public let sign: Int
    public let degreesInSign: Double
    public let ecliptic: Degree

    public init(chart: DivisionalChart, sign: Int, degreesInSign: Double) {
        self.chart = chart
        self.sign = Self.normalizedSign(sign)
        self.degreesInSign = Self.normalizedDegreesInSign(degreesInSign)
        self.ecliptic = Degree(Double(self.sign - 1) * 30.0 + self.degreesInSign)
    }

    public init(
        source longitude: Degree,
        chart: DivisionalChart,
        reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: Bool = false
    ) {
        let projected = Varga.extrapolatedLongitude_PVR(
            of: longitude,
            in: chart,
            reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
        )
        self.init(
            chart: chart,
            sign: projected.toZodiacSignNumber(),
            degreesInSign: projected.value - projected.toZodiacSignBase()
        )
    }

    public init(position: DivisionalChartPosition, chart: DivisionalChart) {
        self.init(
            chart: chart,
            sign: position.sign,
            degreesInSign: position.bodyLongitudeOffset * 30.0
        )
    }

    public var description: String { formattedPVR() }

    public func formattedPVR() -> String {
        let roundedMinutes = Int((degreesInSign * 60.0).rounded())
        let degree = roundedMinutes / 60
        let minute = roundedMinutes % 60
        return String(format: "%d%@%02d", degree, Self.signAbbreviation(sign), minute)
    }

    public static func signAbbreviation(_ sign: Int) -> String {
        switch normalizedSign(sign) {
        case 1: return "Ar"
        case 2: return "Ta"
        case 3: return "Ge"
        case 4: return "Cn"
        case 5: return "Le"
        case 6: return "Vi"
        case 7: return "Li"
        case 8: return "Sc"
        case 9: return "Sg"
        case 10: return "Cp"
        case 11: return "Aq"
        case 12: return "Pi"
        default: return "--"
        }
    }

    public static func normalizedSign(_ sign: Int) -> Int {
        var value = sign % 12
        if value <= 0 { value += 12 }
        return value
    }

    public static func normalizedDegreesInSign(_ degrees: Double) -> Double {
        var value = degrees.truncatingRemainder(dividingBy: 30.0)
        if value < 0 { value += 30.0 }
        return value
    }
}

struct DivisionalLongitudeMethod: Sendable {
    enum Direction: Sendable {
        case forward
        case reverseEvenSigns
    }

    let direction: Direction
    let signOverride: (@Sendable (_ longitude: Degree, _ chart: DivisionalChart) -> Int)?

    static func method(
        for chart: DivisionalChart,
        longitude: Degree,
        reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: Bool
    ) -> Self {
        if chart.kind == .hora {
            if chart.horaVariant == .jhoraAuthor {
                return Self(direction: .reverseEvenSigns, signOverride: nil)
            }
            return Self(direction: .reverseEvenSigns, signOverride: umaShambuHoraSign)
        }
        if reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns,
           usesReverseReckoningOfSigns(longitude: longitude, chart: chart) {
            return Self(direction: .reverseEvenSigns, signOverride: nil)
        }
        return Self(direction: .forward, signOverride: nil)
    }

    private static func umaShambuHoraSign(longitude: Degree, chart: DivisionalChart) -> Int {
        let sourceSign = longitude.toZodiacSignNumber()
        let offset = longitude.value - longitude.toZodiacSignBase()
        let part = Varga.part(offset: offset, divisions: chart.divisions)
        let effectivePart = Varga.isOdd(sourceSign) ? part : chart.divisions - part + 1
        return Varga.add(1, (sourceSign - 1) * chart.divisions + effectivePart)
    }

    private static func usesReverseReckoningOfSigns(longitude: Degree, chart: DivisionalChart) -> Bool {
        let sourceSign = longitude.toZodiacSignNumber()
        switch chart.kind {
        case .drekkana:
            return chart.drekkanaVariant == .jhoraAuthor && !Varga.isOdd(sourceSign)
        case .saptamsa:
            return chart.saptamsaVariant == .jhoraAuthor && !Varga.isOdd(sourceSign)
        case .dasamsa:
            return chart.dasamsaVariant == .jhoraAuthor && !Varga.isOdd(sourceSign)
        case .shodasamsa:
            return chart.shodasamsaVariant == .jhoraAuthor && !Varga.isOdd(sourceSign)
        case .chaturvimsamsa:
            return (chart.chaturvimsamsaVariant == .jhoraAuthor || !Varga.isOdd(sourceSign))
                && !Varga.isOdd(sourceSign)
        case .shashtyamsa:
            return chart.shashtyamsaVariant == .jhoraAuthor && !Varga.isOdd(sourceSign)
        case .ashtottaramsa:
            return chart.ashtottaramsaVariant == .jhoraAuthor && !Varga.isOdd(sourceSign)
        case .nadiamsa:
            return chart.nadiamsaVariant == .jhoraAuthor && !Varga.isOdd(sourceSign)
        default:
            return false
        }
    }
}

extension Varga {
    static func extrapolatedLongitude_PVR(
        of longitude: Degree,
        in chart: DivisionalChart,
        reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: Bool = false
    ) -> Degree {
        let method = DivisionalLongitudeMethod.method(
            for: chart,
            longitude: longitude,
            reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
        )
        let sign = method.signOverride?(longitude, chart) ?? chart.sign(of: longitude)
        let sourceSign = longitude.toZodiacSignNumber()
        let offsetInSourceSign = longitude.value - longitude.toZodiacSignBase()
        let scaled = (offsetInSourceSign * Double(chart.divisions)).truncatingRemainder(dividingBy: 30.0)
        let degreesInSign: Double

        switch method.direction {
        case .forward:
            degreesInSign = scaled
        case .reverseEvenSigns:
            if Varga.isOdd(sourceSign) {
                degreesInSign = scaled
            } else if scaled == 0 {
                degreesInSign = 0
            } else {
                degreesInSign = 30.0 - scaled
            }
        }

        return Degree(Double(sign - 1) * 30.0 + DivisionalLongitude.normalizedDegreesInSign(degreesInSign))
    }

    static func extrapolatedLongitude_PVR(from position: DivisionalChartPosition, in chart: DivisionalChart) -> Degree {
        DivisionalLongitude(position: position, chart: chart).ecliptic
    }
}
