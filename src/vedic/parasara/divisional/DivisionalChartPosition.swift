//
// A chart-free Swift value for the metadata carried beside each varga sign:
// part number, divisional cusp bounds, and amsa ruler index.

import Foundation

/// Position metadata for a longitude in a divisional chart.
///
/// The sign alone is enough for chart placement, but composite vargas and amsa
/// ruler display need more: which source-sign part was occupied, where that
/// part's cusp range lies, and how far the body is inside that range.
public struct DivisionalChartPosition: Equatable, Sendable {
 /// Divisional sign, 1 = Aries ... 12 = Pisces.
    public let sign: Int

 /// Lower cusp of the divisional slice, in the extrapolation space.
    public let cuspLower: Degree

 /// Upper cusp of the divisional slice, in the extrapolation space.
    public let cuspHigher: Degree

 /// The 1-based part of the source sign occupied by the longitude.
    public let part: Int

 /// `0` means this chart has no amsa-ruler metadata.
    public let rulerIndex: Int

 /// Offset inside the selected divisional slice. For equal-part charts this
 /// is a normalized part remainder; for unequal charts it follows the
 /// slice-specific convention so composite extrapolation remains
 /// behavior-compatible.
    public let bodyLongitudeOffset: Double

    public init(
        sign: Int,
        cuspLower: Degree,
        cuspHigher: Degree,
        part: Int,
        rulerIndex: Int = 0,
        bodyLongitudeOffset: Double
    ) {
        self.sign = sign
        self.cuspLower = cuspLower
        self.cuspHigher = cuspHigher
        self.part = part
        self.rulerIndex = rulerIndex
        self.bodyLongitudeOffset = bodyLongitudeOffset
    }

    init(longitude: Degree, chart: DivisionalChart) {
        let sourceSign = longitude.toZodiacSignNumber()
        let offset = longitude.value - longitude.toZodiacSignBase()
        let sign = chart.sign(of: longitude)

 // Classical Trimsamsa and CKN have unequal spans, so regular
 // `30 / divisions` cusp math would give wrong metadata.
        if chart == .trimsamsa {
            self = Self.trimsamsa(sign: sourceSign, offset: offset, signBase: longitude.toZodiacSignBase())
            return
        }

        if chart == .nadiamsaCKN {
            self = Self.nadiamsaCKN(sign: sourceSign, offset: offset, signBase: longitude.toZodiacSignBase())
            return
        }

 // Equal-part charts share the same metadata model: find the part,
 // derive its synthetic cusp range in the divisional sign, then assign
 // any amsa-ruler index defined by the source lookup tables.
        let part = Varga.part(offset: offset, divisions: chart.divisions)
        self.init(
            sign: sign,
            cuspLower: Self.regularCuspLower(sign: sign, part: part, divisions: chart.divisions),
            cuspHigher: Self.regularCuspHigher(sign: sign, part: part, divisions: chart.divisions),
            part: part,
            rulerIndex: Self.rulerIndex(chart: chart, sourceSign: sourceSign, divisionalSign: sign, part: part),
            bodyLongitudeOffset: Self.unroundedPart(offset: offset, divisions: chart.divisions) - Double(part)
        )
    }

 /// Amsa ruler name for this position, if the source table defines one.
    public func amsaRuler(in chart: DivisionalChart) -> String? {
        chart.amsaRuler(for: self)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.sign == rhs.sign
            && lhs.cuspLower.value == rhs.cuspLower.value
            && lhs.cuspHigher.value == rhs.cuspHigher.value
            && lhs.part == rhs.part
            && lhs.rulerIndex == rhs.rulerIndex
            && lhs.bodyLongitudeOffset == rhs.bodyLongitudeOffset
    }

    private static func regularCuspLower(sign: Int, part: Int, divisions: Int) -> Degree {
        let length = 30.0 / Double(divisions)
        return Degree(Double(part - 1) * length + Double(sign - 1) * 30.0)
    }

    private static func regularCuspHigher(sign: Int, part: Int, divisions: Int) -> Degree {
        regularCuspLower(sign: sign, part: part, divisions: divisions)
            .add(30.0 / Double(divisions))
    }

    private static func unroundedPart(offset: Double, divisions: Int) -> Double {
        (offset / (30.0 / Double(divisions))) + 1.0
    }

 /// Classical Trimsamsa position metadata.
 ///
 /// The `.01` lower-cusp offsets avoid overlapping display ranges after
 /// inclusive upper-bound tests.
    private static func trimsamsa(sign sourceSign: Int, offset: Double, signBase: Double) -> Self {
        let sign: Int
        let cuspLowerOffset: Double
        let cuspHigherOffset: Double
        let rulerIndex: Int
        let part: Int

        if Varga.isOdd(sourceSign) {
            if offset <= 5 {
                sign = 1; cuspLowerOffset = 0.0; cuspHigherOffset = 5.0; rulerIndex = 1; part = 1
            } else if offset <= 10 {
                sign = 11; cuspLowerOffset = 5.01; cuspHigherOffset = 10.0; rulerIndex = 2; part = 2
            } else if offset <= 18 {
                sign = 9; cuspLowerOffset = 10.01; cuspHigherOffset = 18.0; rulerIndex = 3; part = 3
            } else if offset <= 25 {
                sign = 3; cuspLowerOffset = 18.01; cuspHigherOffset = 25.0; rulerIndex = 4; part = 4
            } else {
                sign = 7; cuspLowerOffset = 25.01; cuspHigherOffset = 30.0; rulerIndex = 5; part = 5
            }
        } else {
            if offset <= 5 {
                sign = 2; cuspLowerOffset = 0.0; cuspHigherOffset = 5.0; rulerIndex = 5; part = 1
            } else if offset <= 12 {
                sign = 6; cuspLowerOffset = 5.01; cuspHigherOffset = 12.0; rulerIndex = 4; part = 2
            } else if offset <= 20 {
                sign = 12; cuspLowerOffset = 12.01; cuspHigherOffset = 20.0; rulerIndex = 3; part = 3
            } else if offset <= 25 {
                sign = 10; cuspLowerOffset = 20.01; cuspHigherOffset = 25.0; rulerIndex = 2; part = 4
            } else {
                sign = 8; cuspLowerOffset = 25.01; cuspHigherOffset = 30.0; rulerIndex = 1; part = 5
            }
        }

        return Self(
            sign: sign,
            cuspLower: Degree(signBase + cuspLowerOffset),
            cuspHigher: Degree(signBase + cuspHigherOffset),
            part: part,
            rulerIndex: rulerIndex,
            bodyLongitudeOffset: offset - cuspLowerOffset
        )
    }

    private static func rulerIndex(
        chart: DivisionalChart,
        sourceSign: Int,
        divisionalSign: Int,
        part: Int
    ) -> Int {
 // Ruler index is display metadata, not sign placement. Most vargas have
 // no amsa-ruler table and return 0. Where a table exists, the index
 // follows the same odd/even or source-modulo rules as the sign logic.
        switch chart.kind {
        case .hora where chart.horaVariant == .parasara:
 // Parasara Hora has only two amsa rulers: Sun for Leo, Moon for
 // Cancer.
            return divisionalSign == 5 ? 1 : 2
        case .drekkana where chart.drekkanaVariant == .parasara:
 // Drekkana ruler order repeats every three signs.
            let index = divisionalSign % 3
            return index == 0 ? 3 : index
        case .chaturthamsa:
            return part
        case .saptamsa:
            return Varga.isOdd(sourceSign) ? part : 8 - part
        case .navamsa:
 // Navamsa ruler metadata is a three-name cycle shifted by the
 // source sign's elemental group.
            return FixNumber.withinRange(part + ((sourceSign - 1) % 3), lower: 1, upper: 3)
        case .dasamsa:
            return Varga.isOdd(sourceSign) ? part : 11 - part
        case .dwadasamsa:
            return FixNumber.withinRange(part, lower: 1, upper: 4)
        case .shodasamsa:
            let ruler = Varga.isOdd(sourceSign) ? part : 17 - part
            return FixNumber.withinRange(ruler, lower: 1, upper: 4)
        case .vimsamsa:
            return Varga.isOdd(sourceSign) ? part : 20 + part
        case .chaturvimsamsa:
            let ruler = Varga.isOdd(sourceSign) ? part : 25 - part
            return FixNumber.withinRange(ruler, lower: 1, upper: 12)
        case .nakshatramsa:
            return part
        case .khavedamsa:
            return FixNumber.withinRange(part, lower: 1, upper: 12)
        case .akshavedamsa:
            return FixNumber.withinRange(part + ((sourceSign - 1) % 3), lower: 1, upper: 3)
        case .shashtyamsa:
            return Varga.isOdd(sourceSign) ? part : 61 - part
        case .nadiamsa where chart.nadiamsaVariant == .regular:
 // Nadiamsa ruler order changes by source-sign modality: forward,
 // reverse, or shifted by half the 150-part cycle.
            switch sourceSign % 3 {
            case 1: return part
            case 2: return 151 - part
            default: return FixNumber.withinRange(75 + part, lower: 1, upper: 150)
            }
        case .nadiamsa where chart.nadiamsaVariant == .chandraKalaNadi:
            switch sourceSign % 3 {
            case 1: return part
            case 2: return 151 - part
            default: return FixNumber.withinRange(75 + part, lower: 1, upper: 150)
            }
        default:
            return 0
        }
    }

 /// CKN D-150 metadata uses the unequal cusp table and the same Nadiamsa
 /// ruler-index cycle as regular D-150.
    private static func nadiamsaCKN(sign sourceSign: Int, offset: Double, signBase: Double) -> Self {
        let part = NadiamsaCKNTable.part(offset: offset)
        let sign = Varga.add(sourceSign, part)
        let rulerIndex: Int
 // CKN uses unequal cusps, but the amsa-ruler cycle follows the same
 // modality pattern as regular Nadiamsa.
        switch sourceSign % 3 {
        case 1: rulerIndex = part
        case 2: rulerIndex = 151 - part
        default: rulerIndex = FixNumber.withinRange(75 + part, lower: 1, upper: 150)
        }

        return Self(
            sign: sign,
            cuspLower: Degree(signBase + NadiamsaCKNTable.cusps[part - 1]),
            cuspHigher: Degree(signBase + NadiamsaCKNTable.cusps[part]),
            part: part,
            rulerIndex: rulerIndex,
            bodyLongitudeOffset: unroundedPart(offset: offset, divisions: 150) - 10.0 - Double(part)
        )
    }
}
