// Validation for Batch 2 (KP). The KP sub/sub-sub tables have canonical sizes
// (249 and 2193) and must tile the zodiac; DegAspect orbs are checked against
// the reference lookup table.

import Testing
@testable import Mastrology
import CSwissEphemeris

@Suite("KP — ayanamsa book validation")
struct KPAyanamsaBookTests {

    @Test("Mean formula constants match Senthilathiban equations")
    func meanFormulaConstants() {
 // Source: `ref-materials/kp/Study of KP Ayanamsa_D.Senthilathiban.pdf`
 // Page 23, Eqn. [4]: Case A, JD 2386165.25, C = 76594.0942006826 seconds.
        #expect(abs(KPAyanamsa.meanArcsec(jdUT: 2_386_165.25, variant: .newcombJ1821) - 76_594.0942006826) < 1e-7)

 // Page 24, Eqn. [7]: Case B, JD 2386166.1798163, C = 76594.2109545443 seconds.
        #expect(abs(KPAyanamsa.meanArcsec(jdUT: 2_386_166.1798163, variant: .kpRefined) - 76_594.2109545443) < 1e-7)

 // Page 25, Eqn. [10]: Case C, JD 2415020.31352, C = 80563.7339987061 seconds.
        #expect(abs(KPAyanamsa.meanArcsec(jdUT: 2_415_020.31352, variant: .newcombB1900) - 80_563.7339987061) < 1e-7)

 // Page 26, Eqn. [18]: Case E, JD 2451545.0, C = 85606.70378147 seconds.
        #expect(abs(KPAyanamsa.meanArcsec(jdUT: 2_451_545.0, variant: .iau2006) - 85_606.70378147) < 1e-7)
    }

    @Test("Table 1 rounded 15 April values match implemented variants")
    func tableOneRoundedValues() {
 // Source: `ref-materials/kp/Study of KP Ayanamsa_D.Senthilathiban.pdf`,
 // Table 1, "Ayanamsa (As on 15th April)".
 // Page 31 rows:
 // 2000: Case B = 23:46:45, Case E = 23:47:01
 // 2024: Case B = 24:06:52, Case E = 24:07:08
        let cases: [(year: Int32, variant: KPAyanamsa.Variant, expected: String)] = [
            (2000, .kpRefined, "23:46:45"),
            (2000, .iau2006, "23:47:01"),
            (2024, .kpRefined, "24:06:52"),
            (2024, .iau2006, "24:07:08"),
        ]

        for testCase in cases {
            let jdUT = swe_julday(testCase.year, 4, 15, 0.0, SE_GREG_CAL)
            let actual = roundedDMS(KPAyanamsa.degrees(jdUT: jdUT, variant: testCase.variant, kind: .mean))
            #expect(actual == testCase.expected)
        }
    }

    @Test("KP Swiss Ephemeris ayanamsa uses book IAU2006 formula")
    func kpSwissEphemerisAyanamsaUsesBookFormula() {
 // Source: `ref-materials/kp/Study of KP Ayanamsa_D.Senthilathiban.pdf`,
 // Page 26, Eqn. [18]: Case E at J2000 (01 Jan 2000 12:00 UT),
 // C = 85606.70378147 seconds.
        var options = EphemerisOptions()
        options.ayanamshaType = .krishnamurti
        let eph = KPSwissEphemeris(config: options)
        eph.variant = .iau2006
        eph.kind = .mean

        let greenwich = Place("Greenwich", longitude: 0.0, latitude: 0.0, timezoneAbbr: "GMT")
        let j2000 = Moment(2000, 1, 1, 12, 0, 0, greenwich)
        let expected = 85_606.70378147 / 3_600.0

        #expect(abs(eph.ayanamsa(at: j2000) - expected) < 1e-10)
    }

    private func roundedDMS(_ degrees: Double) -> String {
        let totalSeconds = Int((degrees * 3_600.0).rounded())
        let degree = totalSeconds / 3_600
        let minute = (totalSeconds % 3_600) / 60
        let second = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", degree, minute, second)
    }
}

@Suite("KP — sub and sub-sub map")
struct KPSubMapTests {
    let map = KPSubMap()

    @Test("There are exactly 249 subs and 2193 sub-subs")
    func canonicalCounts() {
        #expect(map.subs.count == 249)
        #expect(map.subSubs.count == 2193)
    }

    @Test("Generated counts match KP sign-split requirements")
    func generatedCountsMatchSplitRequirements() {
        let subdivider = Nakshatra27SubMap()
        let stars = Nakshatra27SubMap.allStars()

        let rawSubs = stars.flatMap {
            subdivider.subParts(of: $0, splitAtSignBoundaries: false)
        }
        let splitSubs = stars.flatMap {
            subdivider.subParts(of: $0)
        }
        let splitSubSubs = rawSubs.flatMap {
            subdivider.subParts(of: $0)
        }

        #expect(rawSubs.count == 243)
        #expect(splitSubs.count == 249)
        #expect(splitSubSubs.count == 2193)
        #expect(map.subs.count == splitSubs.count)
        #expect(map.subSubs.count == splitSubSubs.count)
    }

    @Test("Subs are numbered 1…249 and sub-subs 1…2193")
    func numbering() {
        #expect(map.subs.map(\.number) == Array(1...249))
        #expect(map.subSubs.map(\.number) == Array(1...2193))
    }

    @Test("Subs tile the zodiac contiguously")
    func subsTileZodiac() {
        var total = 0.0
        var cursor = 0.0
        for sub in map.subs {
            #expect(abs(sub.span.start.value - cursor.truncatingRemainder(dividingBy: 360)) < 1e-6)
            cursor += sub.span.length
            total += sub.span.length
        }
        #expect(abs(total - 360.0) < 1e-6)
    }

    @Test("No sub straddles a sign boundary")
    func subsRespectSigns() {
        for sub in map.subs {
            #expect(!sub.span.crossesDifferentSigns())
 // Sub's recorded sign matches the sign of its start.
            let expected = ZodiacSign.Name(rawValue: sub.span.start.toZodiacSignNumber())
            #expect(sub.signId == expected)
        }
    }

    @Test("No sub-sub straddles a sign boundary")
    func subSubsRespectSigns() {
        for subSub in map.subSubs {
            #expect(!subSub.span.crossesDifferentSigns())
 // Sub-sub's recorded sign matches the sign of its start.
            let expected = ZodiacSign.Name(rawValue: subSub.span.start.toZodiacSignNumber())
            #expect(subSub.signId == expected)
        }
    }

    @Test("Lookup returns the sub containing a longitude")
    func lookup() {
 // 0° Aries falls in the first sub (Aswini, Ketu star-lord, sub-lord Ketu).
        let sub = map.sub(for: Degree(0.0))
        #expect(sub?.number == 1)
        #expect(sub?.starId == .Aswini)
        #expect(sub?.starLord == .kethu)

 // A longitude mid-Leo resolves to a Leo sub (sign lord Sun).
        let leo = map.sub(for: Degree(125.0))
        #expect(leo?.signId == .leo)
        #expect(leo?.signLord == .sun)
    }

    @Test("KPSub initializer derives metadata from star")
    func subInitDerivesMetadata() {
        let display = DisplayContext()
        let star = Nakshatra27(.Chittra)
        let sign = ZodiacSign(.virgo, with: display)
        let sub = KPSub(star, in: sign)

        #expect(sub.number == star.Number)
        #expect(sub.starId == .Chittra)
        #expect(sub.starLord == .mars)
        #expect(sub.signId == .virgo)
        #expect(sub.signLord == .unknown)
        #expect(sub.subLord == .mars)
    }

    @Test("KPSubSub initializer derives metadata from parent sub, star, and sign")
    func subSubInitDerivesMetadata() {
        let display = DisplayContext()
        let star = Nakshatra27(.Chittra)
        let sign = ZodiacSign(.virgo, with: display)
        let sub = KPSub(star, in: sign)
        let subSub = KPSubSub(sub, star: star, in: sign)

        #expect(subSub.number == sub.number)
        #expect(subSub.subNo == sub.number)
        #expect(subSub.subLord == sub.subLord)
        #expect(subSub.starId == .Chittra)
        #expect(subSub.starLord == .mars)
        #expect(subSub.signId == .virgo)
        #expect(subSub.signLord == .unknown)
    }
}

@Suite("KP — occupied sub and sub-sub setup")
struct KPSubOccupationTests {
    @Test("Setup annotates KP bodies from sidereal longitude")
    func setupAnnotatesBodies() {
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: KPContext()
        )
        h.add(KPGraha(.moon, tropical: Position(longitude: 10.0), sidereal: Position(longitude: 125.0)))

        SetupOccupiedSubsAndSubSubs(h: &h)

        let moon = h.bodies.first as? KPGraha
        let expected = KPSubMap().sub(for: Degree(125.0))
        #expect(moon?.occupiedSub?.number == expected?.number)
        #expect(moon?.occupiedSubSub != nil)
    }

    @Test("KP calculation includes annotated house cusps")
    func kpCalcAnnotatesCusps() {
        let h = KPCalc().generate(for: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let cusps = h.bodies.compactMap { $0 as? KPHouseCusp }

        #expect(cusps.count == 12)
        #expect(cusps.allSatisfy { $0.occupiedSub != nil })
        #expect(cusps.allSatisfy { $0.occupiedSubSub != nil })
    }
}

@Suite("KP — ruling planets and significators")
struct KPRulingAndSignificatorTests {
    @Test("KPCalc computes ruling planets from enriched chart")
    func rulingPlanets() {
        let calc = KPCalc()
        let h = calc.generate(for: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let ruling = calc.rulingPlanets(in: h)

        #expect(ruling.dayLords == [.moon])
        #expect(ruling.lagnaSignLords.count == 1)
        #expect(ruling.lagnaStarLords.count == 1)
        #expect(ruling.lagnaSubLords.count == 1)
        #expect(ruling.moonSignLords.count == 1)
        #expect(ruling.moonStarLords.count == 1)
        #expect(ruling.moonSubLords.count == 1)
        #expect(!ruling.all.contains(.unknown))
    }

    @Test("KPCalc computes house significators from cusps and occupants")
    func houseSignificators() {
        let calc = KPCalc()
        let h = calc.generate(for: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let significators = calc.houseSignificators(in: h)

        #expect(significators.count == 12)
        #expect(significators.map(\.houseNo) == Array(1...12))
        #expect(significators.allSatisfy { $0.signLord != .unknown })
        #expect(significators.allSatisfy { $0.starLord != .unknown })
        #expect(significators.allSatisfy { $0.subLord != .unknown })
        #expect(significators.allSatisfy { $0.subSubLord != .unknown })
    }

    @Test("KPCalc computes planet significations from cusps and occupants")
    func planetSignifications() {
        let calc = KPCalc()
        let h = calc.generate(for: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let significations = calc.planetSignifications(in: h)

        #expect(significations.count == 12)
        #expect(!significations.map(\.graha).contains(.lagna))
        #expect(significations.allSatisfy { $0.signLord != .unknown })
        #expect(significations.allSatisfy { $0.starLord != .unknown })
        #expect(significations.allSatisfy { $0.subLord != .unknown })
        #expect(significations.allSatisfy { $0.subSubLord != .unknown })
        #expect(significations.flatMap(\.all).allSatisfy { (1...12).contains($0) })
    }
}

@Suite("KP — degree aspects")
struct DegAspectTests {
    @Test("Orb table matches the reference lookup")
    func orbTable() {
        #expect(DegreeAspect.orb(for: .conjunction, luminaryInvolved: false) == 8)
        #expect(DegreeAspect.orb(for: .square, luminaryInvolved: true) == 10)
        #expect(DegreeAspect.orb(for: .square, luminaryInvolved: false) == 8)
        #expect(DegreeAspect.orb(for: .semiQuintile, luminaryInvolved: false) == 1)
        #expect(DegreeAspect.orb(for: .exact, luminaryInvolved: true) == 0)
    }

    @Test("Aspect detection respects the permitted orb")
    func detection() {
 // Trine (120°) within 8° orb for non-luminaries.
        #expect(DegreeAspect.directed(from: Degree(125.0), to: Degree(0.0), kind: .trine, luminaryInvolved: false) != nil)
        #expect(DegreeAspect.directed(from: Degree(135.0), to: Degree(0.0), kind: .trine, luminaryInvolved: false) == nil)
 // Exact conjunction requires 0° orb.
        #expect(DegreeAspect.directed(from: Degree(10.0), to: Degree(10.0), kind: .exact, luminaryInvolved: false)?.kind == .exact)
        #expect(DegreeAspect.directed(from: Degree(11.0), to: Degree(10.0), kind: .exact, luminaryInvolved: false) == nil)
    }

    @Test("Aspect classification groups")
    func groups() {
        #expect(DegreeAspect.Kind.trine.isMajor)
        #expect(!DegreeAspect.Kind.quincunx.isMajor)
        #expect(DegreeAspect.major.count == 7)
        #expect(DegreeAspect.all.count == 13)
    }
}
