// Validation for Batch 1 (shared primitives). The subdivision engine has no
// inline golden value in the corpus, so it is checked for self-consistency:
// the 27 nakshatras divided 9-fold must tile [0°, 360°) contiguously and
// reproduce the Vimsottari proportions.

import Testing
@testable import Mastrology

@Suite("Shared primitives — Vimsottari subdivision")
struct Nakshatra27SubMapTests {

    static let nakshatraLength = 360.0 / 27.0

 /// Builds the nakshatra `number` (1…27).
    private func nakshatra(_ number: Int) -> Nakshatra27 {
        Nakshatra27(number)
    }

    @Test("Sub-lord ring totals 120 years in Vimsottari order")
    func ringTotalsOneHundredTwenty() {
        let cycle = NakshatraSubLordCycle()
        #expect(cycle.count == 9)
        #expect(cycle.totalDasaLength == 120)
        #expect(cycle.dasaLength(of: .venus) == 20)
        #expect(cycle.dasaLength(of: .sun) == 6)
    }

    @Test("slotsInOrder rotates to start at the region lord")
    func slotsRotate() {
        var cycle = NakshatraSubLordCycle()
        cycle.startingLord = .venus
        let order = cycle.slotsInOrder.map(\.lord)
        #expect(order.first == .venus)
        #expect(order.count == 9)
 // Venus is last in insertion order, so rotation wraps fully back to Sun.
        #expect(order == [.venus, .sun, .moon, .mars, .rahu, .jupiter, .saturn, .mercury, .kethu])
    }

    @Test("slotsInOrder starts at first item when starting lord is absent")
    func slotsStartAtFirstWhenLordAbsent() {
        let cycle = NakshatraSubLordCycle()
        let order = cycle.slotsInOrder.map(\.lord)
        #expect(order.first == .sun)
        #expect(order.count == 9)
    }

    @Test("A nakshatra splits into 9 proportional sub-parts")
    func ninePartsPerNakshatra() {
        let map = Nakshatra27SubMap()
        let aswini = nakshatra(1) // lord Ketu
        let parts = map.subParts(of: aswini, splitAtSignBoundaries: false)

        #expect(parts.count == 9)
        #expect(parts.first?.lord == .kethu)             // sub-lords start at the star lord
        #expect(parts.map(\.number) == Array(1...9))     // global sub numbering

 // Each width is proportional to the sub-lord's Vimsottari years.
        let cycle = NakshatraSubLordCycle()
        for part in parts {
            let expected = cycle.dasaLength(of: part.lord) / 120 * Self.nakshatraLength
            #expect(abs(part.length - expected) < 1e-9)
        }
    }

    @Test("All 243 sub-parts tile the zodiac contiguously")
    func subPartsTileZodiac() {
        let map = Nakshatra27SubMap()
        var cursor = 0.0
        var totalLength = 0.0
        var count = 0

        for number in 1...27 {
            for part in map.subParts(of: nakshatra(number), splitAtSignBoundaries: false) {
 // Each sub-part begins exactly where the previous ended (mod 360).
                #expect(abs(part.start.value - cursor.truncatingRemainder(dividingBy: 360)) < 1e-6)
                cursor += part.length
                totalLength += part.length
                count += 1
            }
        }

        #expect(count == 243)
        #expect(abs(totalLength - 360.0) < 1e-6)
    }

    @Test("Sign-boundary splitting emits crossing parts as new pieces")
    func signBoundarySplitCreatesExtraParts() {
        let map = Nakshatra27SubMap()
        let unsplitParts = (1...27).flatMap { map.subParts(of: nakshatra($0), splitAtSignBoundaries: false) }
        let allParts = (1...27).flatMap { map.subParts(of: nakshatra($0)) }

        #expect(allParts.count == 249)
        #expect(allParts.allSatisfy { !$0.crossesDifferentSigns() })

        guard let crossingPart = unsplitParts.first(where: { $0.crossesDifferentSigns() }),
              let splitIndex = allParts.firstIndex(where: {
                  abs($0.start.value - crossingPart.start.value) < 1e-6 && $0.lord == crossingPart.lord
              }) else {
            #expect(Bool(false))
            return
        }

        let leading = allParts[splitIndex]
        let trailing = allParts[splitIndex + 1]
        let signBoundary = crossingPart.regionTillSignEnd().end.value

        #expect(abs(leading.end.value - signBoundary) < 1e-6)
        #expect(abs(trailing.start.value - signBoundary) < 1e-6)
        #expect(abs((leading.length + trailing.length) - crossingPart.length) < 1e-6)
    }
}

@Suite("Shared primitives — ZodiacSpan sign splitting")
struct ZodiacSpanTests {

    @Test("Span within one sign does not cross")
    func withinSign() {
        let span = ZodiacSpan(number: 1, start: 5, length: 10) // 5°→15° Aries
        #expect(!span.crossesDifferentSigns())
        #expect(abs(span.length - 10) < 1e-9)
    }

    @Test("Span over a cusp splits at the sign boundary")
    func crossesSign() {
        let span = ZodiacSpan(number: 1, start: 25, length: 10, lord: .mars) // 25° Aries → 5° Taurus
        #expect(span.crossesDifferentSigns())

        let lead = span.regionTillSignEnd()
        let tail = span.regionAfterSignEnd()
        #expect(abs(lead.start.value - 25) < 1e-6)
        #expect(abs(lead.end.value - 30) < 1e-6)
        #expect(abs(tail.start.value - 30) < 1e-6)
        #expect(abs(tail.end.value - 35.0.truncatingRemainder(dividingBy: 360)) < 1e-6)
        #expect(lead.lord == .mars && tail.lord == .mars) // lord preserved across split
    }

    @Test("Span length is correct across the 360°/0° seam")
    func wrapsAcrossSeam() {
        let span = ZodiacSpan(number: 1, start: 359, length: 2) // 359° → 1°
        #expect(abs(span.length - 2) < 1e-6)
        #expect(abs(span.end.value - 1) < 1e-6)
    }
}
