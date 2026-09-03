// Validation for Batch 3 (divisional charts). The varga maths is pure, so it is
// checked against: the rasi identity, the existing navamsa helper, all-vargas
// range invariants, and known classical placements (Parasara drekkana, classical
// trimsamsa). Cross-checking against JHora's specific default conventions is a
// follow-up that needs additional golden corpus values.

import Testing
@testable import Mastrology

@Suite("Divisional charts — varga maths")
struct DivisionalChartTests {
    let display = DisplayContext()

    private func allCharts() -> [DivisionalChart] {
        [.rasi, .horaParivrittiDwaya, .horaKashinath, .horaParasara, .horaJagannath, .horaJHora,
         .drekkanaParasara, .drekkanaParivrittitraya, .drekkanaJagannath, .drekkanaSomnath, .drekkanaJHora,
         .chaturthamsa, .panchamsa, .shashthamsa, .saptamsa, .saptamsaJHora, .ashtamsa, .ashtamsaRaman,
         .navamsa, .dasamsa, .dasamsaJHora, .rudramsa, .rudramsaRaman, .dwadasamsa, .shodasamsa,
         .shodasamsaJHora, .vimsamsa, .chaturvimsamsa, .chaturvimsamsaJHora, .nakshatramsa, .trimsamsa,
         .trimsamsaParivritti, .trimsamsaSimple, .khavedamsa, .akshavedamsa, .shashtyamsa,
         .shashtyamsaJHora, .ashtottaramsa, .ashtottaramsaJHora, .nadiamsa, .nadiamsaCKN,
         .nadiamsaJHora, .navamsaNavamsa, .dwadasamsaDwadasamsa]
    }

    @Test("Characterization: every supported chart keeps current grid placements")
    func divisionalSignCharacterizationGrid() {
        let longitudes = [0.1, 5.5, 17.3, 29.999, 30.0, 41.13, 88.91, 137.62, 199.41, 281.53, 349.71]
        let expected: [(DivisionalChart, [Int])] = [
            (.rasi, [1, 1, 1, 1, 2, 2, 3, 5, 7, 10, 12]),
            (.horaParivrittiDwaya, [1, 1, 2, 2, 3, 3, 6, 10, 2, 7, 12]),
            (.horaKashinath, [8, 8, 1, 1, 2, 2, 3, 4, 2, 10, 12]),
            (.horaParasara, [5, 5, 4, 4, 4, 4, 4, 4, 4, 4, 5]),
            (.horaJagannath, [7, 7, 7, 7, 2, 2, 9, 5, 7, 10, 6]),
            (.horaJHora, [1, 1, 2, 2, 4, 4, 6, 10, 2, 8, 11]),
            (.drekkanaParasara, [1, 1, 5, 9, 2, 6, 11, 9, 11, 2, 4]),
            (.drekkanaParivrittitraya, [1, 1, 2, 3, 4, 5, 9, 2, 8, 5, 11]),
            (.drekkanaJagannath, [1, 1, 5, 9, 10, 2, 3, 5, 11, 2, 8]),
            (.drekkanaSomnath, [1, 1, 2, 3, 12, 11, 6, 8, 11, 11, 8]),
            (.drekkanaJHora, [1, 1, 2, 3, 6, 5, 9, 2, 8, 5, 11]),
            (.chaturthamsa, [1, 1, 7, 10, 2, 5, 12, 11, 1, 1, 6]),
            (.panchamsa, [1, 1, 9, 7, 2, 6, 7, 9, 3, 6, 10]),
            (.shashthamsa, [1, 2, 4, 6, 7, 9, 6, 4, 4, 9, 10]),
            (.saptamsa, [1, 2, 5, 7, 8, 10, 9, 9, 11, 6, 10]),
            (.saptamsaJHora, [1, 2, 5, 7, 8, 6, 9, 9, 11, 2, 2]),
            (.ashtamsa, [1, 2, 5, 8, 9, 11, 12, 1, 6, 4, 10]),
            (.ashtamsaRaman, [1, 2, 5, 8, 5, 7, 4, 9, 6, 4, 2]),
            (.navamsa, [1, 2, 6, 9, 10, 1, 3, 6, 12, 1, 9]),
            (.dasamsa, [1, 2, 6, 10, 10, 1, 12, 10, 1, 9, 2]),
            (.dasamsaJHora, [1, 2, 6, 10, 6, 3, 12, 10, 1, 11, 10]),
            (.rudramsa, [1, 3, 7, 11, 12, 4, 9, 3, 2, 8, 9]),
            (.rudramsaRaman, [12, 10, 6, 2, 1, 9, 4, 10, 11, 5, 4]),
            (.dwadasamsa, [1, 3, 7, 12, 2, 6, 2, 12, 2, 2, 7]),
            (.shodasamsa, [1, 3, 10, 4, 5, 10, 12, 2, 11, 7, 7]),
            (.shodasamsaJHora, [1, 3, 10, 4, 8, 3, 12, 2, 11, 10, 2]),
            (.vimsamsa, [1, 4, 12, 8, 9, 4, 12, 8, 1, 8, 6]),
            (.chaturvimsamsa, [5, 9, 6, 4, 4, 12, 4, 7, 8, 1, 7]),
            (.chaturvimsamsaJHora, [5, 9, 6, 4, 4, 8, 4, 7, 8, 7, 1]),
            (.nakshatramsa, [1, 5, 4, 3, 4, 2, 9, 4, 12, 2, 3]),
            (.trimsamsa, [1, 11, 9, 7, 2, 6, 7, 9, 3, 6, 12]),
            (.trimsamsaParivritti, [1, 6, 6, 6, 7, 6, 5, 6, 8, 6, 2]),
            (.trimsamsaSimple, [1, 6, 6, 6, 2, 1, 7, 10, 2, 9, 7]),
            (.khavedamsa, [1, 8, 12, 4, 7, 9, 3, 12, 2, 10, 9]),
            (.akshavedamsa, [1, 9, 2, 9, 5, 9, 4, 7, 6, 6, 2]),
            (.shashtyamsa, [1, 12, 11, 12, 2, 12, 12, 4, 9, 9, 3]),
            (.shashtyamsaJHora, [1, 12, 11, 12, 12, 2, 10, 12, 3, 1, 9]),
            (.ashtottaramsa, [1, 8, 3, 12, 1, 5, 9, 4, 10, 6, 11]),
            (.ashtottaramsaJHora, [1, 9, 8, 8, 10, 5, 11, 9, 9, 6, 7]),
            (.nadiamsa, [1, 4, 3, 6, 2, 9, 3, 9, 8, 7, 2]),
            (.nadiamsaCKN, [1, 3, 4, 6, 2, 9, 4, 10, 8, 8, 2]),
            (.nadiamsaJHora, [1, 4, 3, 6, 12, 5, 1, 5, 2, 3, 10]),
            (.navamsaNavamsa, [1, 11, 10, 3, 10, 1, 8, 10, 6, 2, 3]),
            (.dwadasamsaDwadasamsa, [1, 3, 11, 4, 2, 8, 4, 12, 5, 4, 11]),
        ]

        for (chart, expectedSigns) in expected {
            let actual = longitudes.map { chart.sign(of: Degree($0)) }
            #expect(actual == expectedSigns, "\(chart) changed its grid placements")
        }
    }

    @Test("D-1 (rasi) is the body's own sign")
    func rasiIdentity() {
        for degrees in stride(from: 0.5, to: 360, by: 7.3) {
            let d = Degree(degrees)
            #expect(DivisionalChart.rasi.sign(of: d) == d.toZodiacSignNumber())
        }
    }

    @Test("Every varga yields a valid sign 1…12 across the zodiac")
    func vargasStayInRange() {
        for chart in allCharts() {
            for degrees in stride(from: 0.1, to: 360, by: 1.1) {
                let sign = chart.sign(of: Degree(degrees))
                #expect((1...12).contains(sign), "\(chart) produced sign \(sign) at \(degrees)°")
            }
        }
    }

    @Test("D-9 matches the existing navamsa helper")
    func navamsaMatchesCore() {
        for degrees in stride(from: 0.3, to: 360, by: 0.7) {
            let d = Degree(degrees)
            let expected = d.toNavamsaSign(with: display).code.rawValue
            #expect(DivisionalChart.navamsa.sign(of: d) == expected)
        }
    }

    @Test("Parasara drekkana: 1st/2nd/3rd decanate → same / 5th / 9th sign")
    func drekkanaParasara() {
 // Aries (sign 1): 0–10° → Aries, 10–20° → Leo (5th), 20–30° → Sagittarius (9th).
        #expect(DivisionalChart.drekkanaParasara.sign(of: Degree(5)) == 1)
        #expect(DivisionalChart.drekkanaParasara.sign(of: Degree(15)) == 5)
        #expect(DivisionalChart.drekkanaParasara.sign(of: Degree(25)) == 9)
    }

    @Test("Parasara hora: odd-sign 1st half → Leo, 2nd half → Cancer")
    func horaParasara() {
 // Aries (odd): 0–15° hora belongs to the Sun (Leo), 15–30° to the Moon (Cancer).
        #expect(DivisionalChart.horaParasara.sign(of: Degree(7)) == 5)   // Leo
        #expect(DivisionalChart.horaParasara.sign(of: Degree(20)) == 4)  // Cancer
 // Taurus (even): first half Moon (Cancer), second half Sun (Leo).
        #expect(DivisionalChart.horaParasara.sign(of: Degree(37)) == 4)
        #expect(DivisionalChart.horaParasara.sign(of: Degree(50)) == 5)
    }

    @Test("JHora D-10 reverses even-sign dasamsa sequence")
    func dasamsaJHoraEvenSignReversal() {
        #expect(DivisionalChart.dasamsa.sign(of: Degree(40.2167)) == 1)
        #expect(DivisionalChart.dasamsaJHora.sign(of: Degree(40.2167)) == 3)
    }

    @Test("Jagannath hora follows Reference day-sign and odd/even hora toggles")
    func horaJagannath() {
        #expect(DivisionalChart.horaJagannath.sign(of: Degree(7)) == 7)    // Aries first half flips to Libra
        #expect(DivisionalChart.horaJagannath.sign(of: Degree(20)) == 7)   // Aries second half flips to Libra
        #expect(DivisionalChart.horaJagannath.sign(of: Degree(127)) == 5)  // Leo first half stays Leo
        #expect(DivisionalChart.horaJagannath.sign(of: Degree(140)) == 5)  // Leo second half stays Leo
    }

    @Test("Classical trimsamsa: odd-sign 5°/5°/8°/7°/5° rulers")
    func trimsamsaClassical() {
 // Aries (odd): Mars 0–5 (Aries), Saturn 5–10 (Aquarius), Jupiter 10–18 (Sag),
 // Mercury 18–25 (Gemini), Venus 25–30 (Libra).
        #expect(DivisionalChart.trimsamsa.sign(of: Degree(3)) == 1)
        #expect(DivisionalChart.trimsamsa.sign(of: Degree(8)) == 11)
        #expect(DivisionalChart.trimsamsa.sign(of: Degree(15)) == 9)
        #expect(DivisionalChart.trimsamsa.sign(of: Degree(22)) == 3)
        #expect(DivisionalChart.trimsamsa.sign(of: Degree(28)) == 7)
    }

    @Test("Divisor table is correct for headline charts")
    func divisorTable() {
        #expect(DivisionalChart.navamsa.divisions == 9)
        #expect(DivisionalChart.shashtyamsa.divisions == 60)
        #expect(DivisionalChart.nadiamsa.divisions == 150)
        #expect(DivisionalChart.navamsaNavamsa.divisions == 81)
        #expect(DivisionalChart.dwadasamsaDwadasamsa.divisions == 144)
        #expect(DivisionalChart.nadiamsaCKN.divisions == 150)
    }

    @Test("Explicit variant construction matches named charts")
    func explicitVariantConstruction() {
        let longitude = Degree(17.3)
        #expect(DivisionalChart(hora: .jagannath).sign(of: longitude) == DivisionalChart.horaJagannath.sign(of: longitude))
        #expect(DivisionalChart(drekkana: .somnath).sign(of: longitude) == DivisionalChart.drekkanaSomnath.sign(of: longitude))
        #expect(DivisionalChart(saptamsa: .jhoraAuthor).sign(of: longitude) == DivisionalChart.saptamsaJHora.sign(of: longitude))
        #expect(DivisionalChart(ashtamsa: .raman).sign(of: longitude) == DivisionalChart.ashtamsaRaman.sign(of: longitude))
        #expect(DivisionalChart(dasamsa: .jhoraAuthor).sign(of: longitude) == DivisionalChart.dasamsaJHora.sign(of: longitude))
        #expect(DivisionalChart(rudramsa: .raman).sign(of: longitude) == DivisionalChart.rudramsaRaman.sign(of: longitude))
        #expect(DivisionalChart(shodasamsa: .jhoraAuthor).sign(of: longitude) == DivisionalChart.shodasamsaJHora.sign(of: longitude))
        #expect(DivisionalChart(chaturvimsamsa: .jhoraAuthor).sign(of: longitude) == DivisionalChart.chaturvimsamsaJHora.sign(of: longitude))
        #expect(DivisionalChart(trimsamsa: .simple).sign(of: longitude) == DivisionalChart.trimsamsaSimple.sign(of: longitude))
        #expect(DivisionalChart(shashtyamsa: .jhoraAuthor).sign(of: longitude) == DivisionalChart.shashtyamsaJHora.sign(of: longitude))
        #expect(DivisionalChart(ashtottaramsa: .jhoraAuthor).sign(of: longitude) == DivisionalChart.ashtottaramsaJHora.sign(of: longitude))
        #expect(DivisionalChart(nadiamsa: .chandraKalaNadi).sign(of: longitude) == DivisionalChart.nadiamsaCKN.sign(of: longitude))
        #expect(DivisionalChart(nadiamsa: .jhoraAuthor).sign(of: longitude) == DivisionalChart.nadiamsaJHora.sign(of: longitude))
        #expect(DivisionalChart(composite: .dwadasamsaDwadasamsa).sign(of: longitude) == DivisionalChart.dwadasamsaDwadasamsa.sign(of: longitude))
    }

    @Test("Vedic varga options map generic kinds to selected variants")
    func vargaOptionsSelectVariants() {
        let options = VedicCalculationOptions.VargaCalcOptions(
            hora: .jagannath,
            drekkana: .somnath,
            saptamsa: .jhoraAuthor,
            ashtamsa: .raman,
            dasamsa: .jhoraAuthor,
            rudramsa: .raman,
            shodasamsa: .jhoraAuthor,
            chaturvimsamsa: .jhoraAuthor,
            trimsamsa: .simple,
            shashtyamsa: .jhoraAuthor,
            ashtottaramsa: .jhoraAuthor,
            nadiamsa: .chandraKalaNadi,
            composite: .dwadasamsaDwadasamsa
        )

        #expect(Varga.chart(for: .hora, options: options) == DivisionalChart(hora: .jagannath))
        #expect(Varga.chart(for: .drekkana, options: options) == DivisionalChart(drekkana: .somnath))
        #expect(Varga.chart(for: .saptamsa, options: options) == DivisionalChart(saptamsa: .jhoraAuthor))
        #expect(Varga.chart(for: .ashtamsa, options: options) == DivisionalChart(ashtamsa: .raman))
        #expect(Varga.chart(for: .dasamsa, options: options) == DivisionalChart(dasamsa: .jhoraAuthor))
        #expect(Varga.chart(for: .rudramsa, options: options) == DivisionalChart(rudramsa: .raman))
        #expect(Varga.chart(for: .shodasamsa, options: options) == DivisionalChart(shodasamsa: .jhoraAuthor))
        #expect(Varga.chart(for: .chaturvimsamsa, options: options) == DivisionalChart(chaturvimsamsa: .jhoraAuthor))
        #expect(Varga.chart(for: .trimsamsa, options: options) == DivisionalChart(trimsamsa: .simple))
        #expect(Varga.chart(for: .shashtyamsa, options: options) == DivisionalChart(shashtyamsa: .jhoraAuthor))
        #expect(Varga.chart(for: .ashtottaramsa, options: options) == DivisionalChart(ashtottaramsa: .jhoraAuthor))
        #expect(Varga.chart(for: .nadiamsa, options: options) == DivisionalChart(nadiamsa: .chandraKalaNadi))
        #expect(Varga.chart(for: .composite, options: options) == DivisionalChart(composite: .dwadasamsaDwadasamsa))
        #expect(Varga.chart(for: .navamsa, options: options) == DivisionalChart.navamsa)
    }

    @Test("JHora author varga profile selects explicit JHora variants")
    func jhoraAuthorVargaProfileSelectsExplicitVariants() {
        let options = VedicCalculationOptions.VargaCalcOptions.jhoraAuthorRecommended

        #expect(Varga.chart(for: .hora, options: options) == .horaJHora)
        #expect(Varga.chart(for: .drekkana, options: options) == .drekkanaJHora)
        #expect(Varga.chart(for: .saptamsa, options: options) == .saptamsaJHora)
        #expect(Varga.chart(for: .dasamsa, options: options) == .dasamsaJHora)
        #expect(Varga.chart(for: .shodasamsa, options: options) == .shodasamsaJHora)
        #expect(Varga.chart(for: .chaturvimsamsa, options: options) == .chaturvimsamsaJHora)
        #expect(Varga.chart(for: .shashtyamsa, options: options) == .shashtyamsaJHora)
        #expect(Varga.chart(for: .ashtottaramsa, options: options) == .ashtottaramsaJHora)
        #expect(Varga.chart(for: .nadiamsa, options: options) == .nadiamsaJHora)
        #expect(options.reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns)
    }

    @Test("JHora parivritti reverses amsa order continuously across sign pairs")
    func jhoraParivrittiEvenReversal() {
        let expected = [
            [1, 2], [4, 3], [5, 6], [8, 7], [9, 10], [12, 11],
            [1, 2], [4, 3], [5, 6], [8, 7], [9, 10], [12, 11],
        ]
        for sign in 1...12 {
            for part in 1...2 {
                let longitude = Double(sign - 1) * 30.0 + (Double(part) - 0.5) * 15.0
                #expect(DivisionalChart.horaJHora.sign(of: Degree(longitude)) == expected[sign - 1][part - 1])
            }
        }
    }

    @Test("JHora D108 is traditional D9 followed by D12")
    func jhoraAshtottaramsaComposition() {
        for longitude in [0.1, 17.3, 41.13, 88.91, 137.62, 199.41, 281.53, 349.71] {
            let source = Degree(longitude)
            let sourceSign = source.toZodiacSignNumber()
            let sourceOffset = source.value - source.toZodiacSignBase()
            let navamsaSign = Varga.regular(sign: sourceSign, offset: sourceOffset, divisions: 9)
            let navamsaOffset = (sourceOffset * 9.0).truncatingRemainder(dividingBy: 30.0)
            let expected = Varga.dwadasamsa(sign: navamsaSign, offset: navamsaOffset, divisions: 12)
            #expect(DivisionalChart.ashtottaramsaJHora.sign(of: source) == expected)
        }
    }

    @Test("VedicChart uses Vedic varga options for generic kind requests")
    func vedicChartUsesVargaOptions() {
        let context = VedicContext()
        context.options.Varga.hora = .jagannath

        var horoscope = Horoscope(moment: Moment(2000, 1, 1, 12, 0, 0, Places.defaultPlace), ctx: context)
        horoscope.add(VedicGraha(.sun, tropical: Position(longitude: 7), sidereal: Position(longitude: 7)))

        let chart = VedicChart(horoscope)
        #expect(chart.divisionalChart(for: .hora) == DivisionalChart.horaJagannath)
        #expect(chart.divisionalSign(kind: .hora, of: .sun) == DivisionalChart.horaJagannath.sign(of: Degree(7)))
    }

    @Test("Detailed position carries Reference part, cusp and amsa-ruler metadata")
    func detailedPositionMetadata() {
        let hora = DivisionalChart.horaParasara.position(of: Degree(7))
        #expect(hora.sign == DivisionalChart.horaParasara.sign(of: Degree(7)))
        #expect(hora.part == 1)
        #expect(hora.rulerIndex == 1)
        #expect(hora.amsaRuler(in: .horaParasara) == "Devaas - Sun")

        let trimsamsa = DivisionalChart.trimsamsa.position(of: Degree(8))
        #expect(trimsamsa.sign == 11)
        #expect(trimsamsa.part == 2)
        #expect(trimsamsa.rulerIndex == 2)
        #expect(trimsamsa.cuspLower.value == 5.01)
        #expect(trimsamsa.cuspHigher.value == 10.0)
        #expect(trimsamsa.bodyLongitudeOffset == 2.99)
        #expect(trimsamsa.amsaRuler(in: .trimsamsa) == "Vayu")

        let ckn = DivisionalChart.nadiamsaCKN.position(of: Degree(0.1))
        #expect(ckn.sign == 1)
        #expect(ckn.part == 1)
        #expect(ckn.cuspLower.value == 0.0)
        #expect(ckn.cuspHigher.value > 0.0)
        #expect(ckn.amsaRuler(in: .nadiamsaCKN) == "Vasudha")
    }

    @Test("Reference varga group lookups are exposed")
    func vargaGroups() {
        #expect(DivisionalChart.shadvargas == [.rasi, .horaParasara, .drekkanaParasara, .navamsa, .dwadasamsa, .trimsamsa])
        #expect(DivisionalChart.saptavargas.count == 7)
        #expect(DivisionalChart.dasavargas.count == 10)
        #expect(DivisionalChart.shodasavargas.count == 16)
        #expect(DivisionalChart.navamsa.displayName == "D-9: Navamsa")
        #expect(DivisionalChart.nadiamsaCKN.displayName == "D-150: Nadiamsa (Chandra Kala Nadi)")
    }

    @Test("Composite vargas match Reference extrapolated intermediate-chart flow")
    func compositeVargas() {
        let longitude = Degree(17.3)
        let d9 = DivisionalChart.navamsa.position(of: longitude)
        let d9Longitude = Varga.extrapolatedLongitude(from: d9)
        #expect(DivisionalChart.navamsaNavamsa.sign(of: longitude) == DivisionalChart.navamsa.sign(of: d9Longitude))

        let d12 = DivisionalChart.dwadasamsa.position(of: longitude)
        let d12Longitude = Varga.extrapolatedLongitude(from: d12)
        #expect(DivisionalChart.dwadasamsaDwadasamsa.sign(of: longitude) == DivisionalChart.dwadasamsa.sign(of: d12Longitude))
    }

    @Test("D-1 divisional sign bodies mirror natal arudha and varnada population")
    func divisionalSignBodiesMirrorNatalForRasi() {
        let horoscope = VedicCalc().generate(for: Moment(1996, 12, 7, 10, 34, 0, Places.defaultPlace))
        let expected = horoscope.bodies
            .compactMap { $0 as? VedicSignBody }
            .map(canonical)
            .sorted()
        let actual = VedicChart(horoscope)
            .divisionalSignBodies(.rasi)
            .map(canonical)
            .sorted()

        #expect(actual == expected)
    }

    @Test("Non-D-1 divisional sign bodies keep stable populations and valid signs")
    func nonRasiDivisionalSignBodyCharacterization() {
        let horoscope = VedicCalc().generate(for: Moment(1996, 12, 7, 10, 34, 0, Places.defaultPlace))
        let bodies = VedicChart(horoscope).divisionalSignBodies(.navamsa)
        let counts = Dictionary(grouping: bodies, by: { $0.code.category }).mapValues(\.count)

        #expect(counts[.bhavaArudha] == 14)
        #expect(counts[.grahaArudha] == 14)
        #expect(counts[.varnada] == 12)
        #expect(bodies.allSatisfy { (1...12).contains($0.sign.rawValue) })
    }

    private func canonical(_ body: VedicSignBody) -> String {
        [
            body.code.rawValue,
            "\(body.sign.rawValue)",
            "\(body.isSecondary)",
            body.relatedGraha?.rawValue ?? "-",
            body.housesBetweenLagna.map(String.init) ?? "-",
        ].joined(separator: "|")
    }
}
