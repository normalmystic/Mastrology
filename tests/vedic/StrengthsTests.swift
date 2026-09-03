// Synthetic fixtures for the reference Strengths port: co-lord tie-breakers, predicates, and ShadBalas subset.

import Testing
@testable import Mastrology

@Suite("Strengths — Parashara strength engine")
struct StrengthsTests {
    private static func syntheticHoroscope(
        placements: [GrahaId: ZodiacSign.Name],
        moment: Moment = Moment(2024, 6, 15, 10, 30, 0, Places.defaultPlace)
    ) -> Horoscope {
        var h = Horoscope(moment: moment, ctx: VedicContext())
        for (graha, sign) in placements {
            let longitude = Degree(Double((sign.rawValue - 1) * 30 + 10))
            let body = VedicGraha(graha, tropical: Position(longitude: longitude.value), sidereal: Position(longitude: longitude.value))
            h.add(body)
        }
        return h
    }

    @Test("Conjunction prefers the sign with more grahas")
    func conjunctionRasi() throws {
        let h = Self.syntheticHoroscope(placements: [
            .sun: .aries, .moon: .aries, .mars: .taurus
        ])
        let rule = StrengthByConjunction(h)
        #expect(try rule.stronger(.aries, .taurus))
        #expect(throws: EqualStrength.self) { try rule.stronger(.taurus, .taurus) }
    }

    @Test("Exaltation prefers exalted graha over debilitated")
    func exaltationGraha() throws {
        let h = Self.syntheticHoroscope(placements: [
            .sun: .aries, .saturn: .aries
        ])
        let rule = StrengthByExaltation(h)
        #expect(try rule.stronger(.sun, .saturn))
    }

    @Test("Atma karaka is the graha with highest karaka longitude")
    func atmaKarakaSelection() {
        let h = Self.syntheticHoroscope(placements: [
            .sun: .aries,
            .moon: .taurus,
            .mars: .gemini,
            .mercury: .cancer,
            .jupiter: .leo,
            .venus: .virgo,
            .saturn: .libra,
            .rahu: .scorpio
        ])
        let base = BaseStrength(h, useSimpleLords: true)
        #expect(base.findAtmaKaraka() == .rahu)
    }

    @Test("Co-lord default rules break ties when only one candidate is in own house")
    func coLordAquarius() {
        let h = Self.syntheticHoroscope(placements: [
            .rahu: .aquarius,
            .saturn: .pisces,
            .jupiter: .gemini,
            .mercury: .virgo
        ])
        let fs = FindStronger(h, grahaRules: FindStronger.rulesStrongerCoLord(in: h), simpleLord: true)
        #expect(fs.strongerGraha(.rahu, .saturn, simpleLord: true) == .saturn)
    }

    @Test("PlanetLords resolves Aquarius co-lord through strength rules")
    func planetLordsAquarius() {
        let h = Self.syntheticHoroscope(placements: [
            .rahu: .aquarius,
            .saturn: .pisces,
            .jupiter: .gemini,
            .mercury: .virgo
        ])
        #expect(PlanetLords.lordOfZodiacHouse(.aquarius, in: h) == .saturn)
    }

    @Test("StrengthByLordInOwnHouse counts graha drishti (Reference quirk preserved)")
    func lordInOwnHouseQuirk() throws {
        let h = Self.syntheticHoroscope(placements: [
            .mars: .aries,
            .jupiter: .sagittarius,
            .mercury: .virgo,
            .sun: .leo
        ])
        let rule = StrengthByLordInOwnHouse(h, useSimpleLords: true)
        #expect(try rule.stronger(.leo, .virgo))
    }

    @Test("Narayana dasa length uses odd-footed forward count")
    func narayanaLength() {
        let h = Self.syntheticHoroscope(placements: [
            .mercury: .leo
        ])
        guard let mercury = h.graha(.mercury) else {
            Issue.record("Missing mercury fixture")
            return
        }
        let length = NarayanaDasaLength.length(sign: .gemini, lord: mercury)
        #expect(length == 2)
    }

    @Test("Vimsottari dasa length predicate compares graha periods")
    func vimsottariLengthGraha() throws {
        let h = Self.syntheticHoroscope(placements: [.sun: .aries, .venus: .taurus])
        let rule = StrengthByVimsottariDasaLength(h)
        #expect(try rule.stronger(.venus, .sun))
    }

    @Test("Graha drishti detects Jupiter 5th aspect")
    func grahaDristiJupiter() {
        #expect(GrahaDristi.hasDristi(.jupiter, fromSign: .aries, to: .leo))
        #expect(!GrahaDristi.hasDristi(.jupiter, fromSign: .aries, to: .cancer))
    }

    @Test("Naisargika bala returns classical fixed values")
    func naisargikaBala() {
        let h = Self.syntheticHoroscope(placements: [.sun: .aries])
        let balas = ShadBalas(h)
        #expect(balas.naisargikaBala(.sun) == 60)
        #expect(balas.naisargikaBala(.saturn) == 8.57)
    }

    @Test("Oja-yugma bala awards odd signs to male grahas")
    func ojaYugmaBala() {
        let h = Self.syntheticHoroscope(placements: [.sun: .aries, .moon: .taurus])
        let balas = ShadBalas(h)
        #expect(balas.ojaYugmaHelper(.sun, sign: .aries) == 15)
        #expect(balas.ojaYugmaHelper(.moon, sign: .taurus) == 15)
        #expect(balas.ojaYugmaHelper(.sun, sign: .taurus) == 0)
    }

    @Test("Shad Bala exposes aggregate strength surfaces")
    func shadBalaAggregates() {
        let h = VedicCalc().generate(for: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let balas = ShadBalas(h)

        #expect(balas.harshaBala().perGraha.count == 7)
        #expect(balas.sapthavargajaBala().perGraha.count == 7)
        #expect(balas.panchaVargeeyaBala().perGraha.count == 7)
        #expect(balas.dwadhasaVargeeyaBala().perGraha.count == 7)
        #expect(balas.aspectRelationshipTable().asMatrix.count == 9)
        #expect(balas.aspectRelationshipTable().asMatrix.allSatisfy { $0.count == 9 })

        let totals = balas.totals()
        #expect(totals.entries.count == 7)
        #expect(totals[.sun].map { $0.rupas > 0 } ?? false)
        #expect(totals[.sun].map { $0.requiredRatio > 0 } ?? false)

        let bhava = balas.bhavaBala()
        #expect(bhava.houses.count == 12)
        #expect(bhava[1].map { $0.rupas > 0 } ?? false)
    }

    @Test("Default strength options expose co-lord rule ladder")
    func defaultOptions() {
        let opts = RasiGrahaStrengthOptions()
        #expect(opts.colord.first == .notInOwnHouse)
        #expect(opts.colord.contains(.narayanaDasaLength))
    }

    @Test("JHora mean-longitude day splitting mirrors golden for pre-epoch dates")
    func pyJHoraMeanLongitudeNegativeDayParts() {
        let parts = DetailedShadBala.pyJHoraDayParts(-12_345.67)
        #expect(parts.whole == -12_345)
        #expect(abs(parts.decimal - 0.67) < 1e-9)
        #expect(DetailedShadBala.pyJHoraDigit(parts.whole, divisor: 10_000) == 8)
        #expect(DetailedShadBala.pyJHoraDigit(parts.whole, divisor: 1_000) == 7)
        #expect(DetailedShadBala.pyJHoraDigit(parts.whole, divisor: 100) == 6)
        #expect(DetailedShadBala.pyJHoraDigit(parts.whole, divisor: 10) == 5)
        #expect(DetailedShadBala.pythonModulo(parts.whole, 10) == 5)
        #expect(DetailedShadBala.pythonModulo(parts.whole, 100) == 55)
    }
}
