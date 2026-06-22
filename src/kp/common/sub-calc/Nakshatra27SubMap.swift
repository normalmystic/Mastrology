//
// Splits any zodiac span into nine Vimsottari sub-parts, each proportional to its
// sub-lord's dasa length, starting from the span's own lord. This is the engine
// behind KP sub/sub-sub lords and nakshatra-pada sub-divisions.

import Foundation

/// Generates the proportional nine-fold Vimsottari subdivision of a zodiac span.
public struct Nakshatra27SubMap {
    private let subLords = NakshatraSubLordCycle()

    public init() {}

 // from the reference KPSubMap.GenerateStars
    public static func allStars() -> [Nakshatra27] {
        (1...27).map { Nakshatra27($0) }
    }

    public func subParts(of star: Nakshatra27, splitAtSignBoundaries: Bool = true) -> [ZodiacSpan] {
        let region = ZodiacSpan(number: star.Number,
                                start: star.start,
                                length: star.length,
                                lord: Self.lord(of: star))
        return subParts(of: region, splitAtSignBoundaries: splitAtSignBoundaries)
    }

    public static func lord(of star: Nakshatra27) -> GrahaId {
        VimsottariDasaSystem.LordOfNakshatra(star.code)
    }

 /// The nine proportional sub-spans of `region`, ordered from its lord.
 ///
 /// Each sub-span's width is `subLordDasaLength / 120 × region.length`, and its
 /// ``ZodiacSpan/number`` continues from `(region.number - 1) × 9 + 1`.
 /// When `splitAtSignBoundaries` is true, a part crossing a sign boundary is
 /// emitted as two consecutively-numbered parts, matching KP sub/sub-sub rules.
 // from the reference Nakshatra27SubMap.GenerateSubPartsForRegion
    public func subParts(of region: ZodiacSpan, splitAtSignBoundaries: Bool = true) -> [ZodiacSpan] {
        let itemsPerRegion = subLords.count
        var subNumber = ((region.number - 1) * itemsPerRegion) + 1
        var startValue = region.start.value

        var lords = subLords
        lords.startingLord = region.lord

        var parts: [ZodiacSpan] = []
        parts.reserveCapacity(itemsPerRegion)

        for slot in lords.slotsInOrder {
            let width = (slot.dasaLength / subLords.totalDasaLength) * region.length
 // temporary span, without any sign boundary splitting
            let part = ZodiacSpan(number: subNumber, start: startValue, length: width, lord: slot.lord)
            append(part, splitAtSignBoundaries: splitAtSignBoundaries, to: &parts, nextNumber: &subNumber)
            startValue += width
        }
        return parts
    }

    private func append(_ part: ZodiacSpan, splitAtSignBoundaries: Bool,
                        to parts: inout [ZodiacSpan], nextNumber: inout Int) {
        guard splitAtSignBoundaries, part.crossesDifferentSigns() else {
            parts.append(ZodiacSpan(number: nextNumber,
                                    start: part.start.value,
                                    length: part.length,
                                    lord: part.lord))
            nextNumber += 1
            return
        }

        let leading = part.regionTillSignEnd()
        parts.append(ZodiacSpan(number: nextNumber,
                                start: leading.start.value,
                                length: leading.length,
                                lord: leading.lord))
        nextNumber += 1

        let trailing = part.regionAfterSignEnd()
        parts.append(ZodiacSpan(number: nextNumber,
                                start: trailing.start.value,
                                length: trailing.length,
                                lord: trailing.lord))
        nextNumber += 1
    }

    public func numberOfDasaItems() -> Int {
        subLords.count
    }

    public func lengthOfDasa(of lord: GrahaId) -> Double {
        subLords[lord]?.dasaLength ?? 0
    }

    public func totalDasaLength() -> Double {
        subLords.totalDasaLength
    }
}
