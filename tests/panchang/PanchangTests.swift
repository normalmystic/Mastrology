// Validation for Batch 7 (Panchang). Pure elements are checked from
// hand-computed longitudes; day-division elements use a synthetic ephemeris with
// a 6:00 sunrise, 18:00 sunset, and 24-hour sunrise-to-sunrise day.

import Foundation
import Testing
@testable import Mastrology

@Suite("Panchang — tithi")
struct TithiTests {
    @Test("Tithi number tracks the Moon−Sun elongation")
    func number() {
        #expect(Tithi(sun: Degree(0), moon: Degree(0)).number == 1)      // Shukla Pratipada
        #expect(Tithi(sun: Degree(0), moon: Degree(174)).number == 15)   // Paurnami
        #expect(Tithi(sun: Degree(0), moon: Degree(180)).number == 16)   // Krishna Pratipada
        #expect(Tithi(sun: Degree(0), moon: Degree(359)).number == 30)   // Amavasya
 // Wrap: moon behind sun.
        #expect(Tithi(sun: Degree(10), moon: Degree(5)).number == 30)
    }

    @Test("Offset and percentage left")
    func offset() {
        let t = Tithi(sun: Degree(0), moon: Degree(6)) // mid of tithi 1 (spans 0–12°)
        #expect(t.number == 1)
        #expect(abs(t.offset - 6) < 1e-9)
        #expect(abs(t.percentageLeft - 50) < 1e-9)
    }

    @Test("Lord, type and paksha")
    func classification() {
        #expect(Tithi(number: 1).lord() == .sun)
        #expect(Tithi(number: 15).lord() == .saturn)   // Paurnami
        #expect(Tithi(number: 30).lord() == .rahu)     // Amavasya
        #expect(Tithi(number: 16).lord() == .sun)      // Krishna Pratipada cycles back

        #expect(Tithi(number: 15).type() == .purna)
        #expect(Tithi(number: 1).type() == .nanda)
        #expect(Tithi(number: 4).type() == .rikta)

        #expect(Tithi(number: 5).isShuklaPaksha)
        #expect(!Tithi(number: 20).isShuklaPaksha)
    }

    @Test("Full display string includes tithi, lord and percent left")
    func displayFullString() {
        let tithi = Tithi(sun: Degree(0), moon: Degree(6))

        #expect(tithi.displayFullString(with: DisplayContext()) == "Shukla Pratipada (Sun) 50.00% left")
    }
}

@Suite("Panchang — yoga & karana")
struct YogaKaranaTests {
    @Test("Yoga number tracks the Sun+Moon sum")
    func yogaNumber() {
        #expect(PanchangYoga(sun: Degree(0), moon: Degree(0)).number == 1)    // Vishkambha
        #expect(PanchangYoga(sun: Degree(10), moon: Degree(10)).number == 2)  // Preeti (sum 20° → floor(20/13.33)+1)
        #expect(PanchangYoga(sun: Degree(200), moon: Degree(159)).number == 27) // sum 359°
    }

    @Test("Yoga lord cycle")
    func yogaLord() {
        #expect(PanchangYoga(number: 1).lord() == .saturn)
        #expect(PanchangYoga(number: 9).lord() == .jupiter)  // 9 % 9 == 0 → Jupiter
        #expect(PanchangYoga(number: 5).lord() == .sun)
    }

    @Test("Yoga full display string includes yoga, lord and percent left")
    func yogaDisplayFullString() {
        let yoga = PanchangYoga(sun: Degree(0), moon: Degree(Nakshatra27.arcLength / 2.0))

        #expect(yoga.displayFullString(with: DisplayContext()) == "Vishkambha (Saturn) 50.00% left")
    }

    @Test("Karana number and lords")
    func karana() {
        #expect(Karana(sun: Degree(0), moon: Degree(0)).number == 1)   // Kimstughna
        #expect(Karana(sun: Degree(0), moon: Degree(6)).number == 2)   // Bava1
        #expect(Karana(sun: Degree(0), moon: Degree(359)).number == 60) // Naga

        #expect(Karana(number: 1).lord() == .moon)      // Kimstughna
        #expect(Karana(number: 60).lord() == .venus)    // Naga
        #expect(Karana(number: 58).lord() == .mars)     // Sakuna
        #expect(Karana(number: 2).lord() == .sun)       // Bava1 → cycle start
    }

    @Test("Karana full display string includes karana, lord and percent left")
    func karanaDisplayFullString() {
        let karana = Karana(sun: Degree(0), moon: Degree(9))

        #expect(karana.displayFullString(with: DisplayContext()) == "Bava(1) (Sun) 50.00% left")
    }
}

@Suite("Panchang — nakshatra")
struct PanchangNakshatraTests {
    @Test("Nakshatra number tracks the Moon longitude")
    func number() {
        #expect(PanchangNakshatra(moon: Degree(0)).number == 1)
        #expect(PanchangNakshatra(moon: Degree(Nakshatra27.arcLength)).number == 2)
        #expect(PanchangNakshatra(moon: Degree(359)).number == 27)
    }

    @Test("Offset, percentage left and pada")
    func offsetAndPada() {
        let span = Nakshatra27.arcLength
        let nakshatra = PanchangNakshatra(moon: Degree(span + span / 2.0))

        #expect(nakshatra.number == 2)
        #expect(abs(nakshatra.offset - span / 2.0) < 1e-9)
        #expect(abs(nakshatra.percentageLeft - 50.0) < 1e-9)
        #expect(nakshatra.pada == 3)
    }

    @Test("Nakshatra lord follows the Vimsottari star cycle")
    func lord() {
        #expect(PanchangNakshatra(number: 1).lord() == .kethu)
        #expect(PanchangNakshatra(number: 2).lord() == .venus)
        #expect(PanchangNakshatra(number: 9).lord() == .mercury)
        #expect(PanchangNakshatra(number: 27).lord() == .mercury)
    }

    @Test("Full display string includes star, pada, lord and percent left")
    func displayFullString() {
        let span = Nakshatra27.arcLength
        let nakshatra = PanchangNakshatra(moon: Degree(span + span / 2.0))

        #expect(nakshatra.displayFullString(with: DisplayContext()) == "Bharani 3 (Venus) 50.00% left")
    }

    @Test("Nakshatra span brackets the current moment")
    func span() {
        let moment = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)
        let context = VedicContext()
        let jd = context.siderealEphemeris.julianDayUT(moment)
        let moon = Degree(pos: context.siderealEphemeris.position(for: .moon, at: moment))
        let span = PanchangNakshatra.span(at: moment, moon: moon, context: context)

        #expect(span.number == PanchangNakshatra(moon: moon).number)
        #expect(span.startUT <= jd)
        #expect(jd <= span.endUT)
    }
}

@Suite("Panchang — yogi point")
struct YogiPointTests {
    private func horoscope(
        tropicalSun: Double,
        tropicalMoon: Double,
        siderealSun: Double,
        siderealMoon: Double
    ) -> Horoscope {
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: VedicContext()
        )
        h.add(VedicGraha(
            .sun,
            tropical: Position(longitude: tropicalSun),
            sidereal: Position(longitude: siderealSun)
        ))
        h.add(VedicGraha(
            .moon,
            tropical: Position(longitude: tropicalMoon),
            sidereal: Position(longitude: siderealMoon)
        ))
        return h
    }

    @Test("Yogi point is Sun + Moon + Pushya offset")
    func yogiPoint() throws {
        let point = try #require(YogiPoint(.yogiPoint, h: horoscope(
            tropicalSun: 10, tropicalMoon: 20, siderealSun: 10, siderealMoon: 20
        )))

        #expect(abs(point.sidereal.longitude.value - 123.3333) < 1e-9)
        #expect(point.code == .yogiPoint)
    }

    @Test("Avayogi point adds fourteen nakshatra spans")
    func avayogiPoint() throws {
        let point = try #require(YogiPoint(.avayogiPoint, h: horoscope(
            tropicalSun: 10, tropicalMoon: 20, siderealSun: 10, siderealMoon: 20
        )))

        #expect(abs(point.sidereal.longitude.value - 309.99996666666666) < 1e-9)
    }

    @Test("Horoscope initializer preserves tropical and sidereal calculations")
    func dualCoordinates() throws {
        let point = try #require(YogiPoint(.yogiPoint, h: horoscope(
            tropicalSun: 10, tropicalMoon: 20, siderealSun: 1, siderealMoon: 2
        )))

        #expect(abs(point.tropical.longitude.value - 123.3333) < 1e-9)
        #expect(abs(point.sidereal.longitude.value - 96.3333) < 1e-9)
    }

    @Test("Yogi secondary remains unimplemented in the source")
    func yogiSecondary() {
        let h = horoscope(tropicalSun: 10, tropicalMoon: 20, siderealSun: 10, siderealMoon: 20)
        #expect(YogiPoint(.yogiSecondary, h: h) == nil)
        #expect(YogiPoint.longitude(for: .yogiSecondary, sun: Degree(10), moon: Degree(20)) == nil)
    }

    @Test("Vedic canvas applies yogi point display names")
    func displayNames() throws {
        var h = horoscope(tropicalSun: 10, tropicalMoon: 20, siderealSun: 10, siderealMoon: 20)
        let point = try #require(YogiPoint(.yogiPoint, h: h))
        h.add(point)

        VedicCanvas.applyYogiPointNames(to: &h, with: DisplayContext())

        let displayed = try #require(h.bodies.compactMap { $0 as? YogiPoint }.first)
        #expect(displayed.name == "Yogi")
        #expect(displayed.abbr == "Yogi")
    }
}

@Suite("Panchang — day timings")
struct PanchangDayTimingTests {
    @Test("SunTime wraps existing ephemeris day timings")
    func sunTime() {
        let ephemeris = MockPanchangEphemeris()
        let st = SunTime(moment: ephemeris.makeMoment(hour: 12), ephemeris: ephemeris)

        #expect(st.sunrise == 6)
        #expect(st.sunset == 18)
        #expect(st.isDayTime())
        #expect(st.isDayTimeLmt())
        #expect(st.hoursAfterSunrise() == 6)
        #expect(st.hoursAfterSunRiseOrSunSet() == 6)
        #expect(st.wday == .Monday)
    }

    @Test("Equal sunrise day divisions produce evenly spaced cusps")
    func equalDayCusps() {
        let ephemeris = MockPanchangEphemeris()
        let st = SunTime(moment: ephemeris.makeMoment(hour: 12), ephemeris: ephemeris)
        let divisions = PanchangDinaDivisions(suntime: st)
        let cusps = divisions.getCuspsUt(dayParts: 2, type: .SunrisetEqual)

        #expect(cusps.count == 5)
        #expect(abs(cusps[0].value - 0.25) < 1e-9)
        #expect(abs(cusps[1].value - 0.50) < 1e-9)
        #expect(abs(cusps[4].value - 1.25) < 1e-9)
    }

    @Test("Horai lord returns the current period lord")
    func horaiCalculation() {
        let ephemeris = MockPanchangEphemeris()
        let st = SunTime(moment: ephemeris.makeMoment(hour: 12, minute: 30), ephemeris: ephemeris)
        let options = CalculationOptions.SunTimingsCalcOptions(HoraType: .SunrisetEqual, KalaType: .Sunriset)
        let horai = Horai(suntime: st, sunTimings: options)

        #expect(horai.horaiLord == .mercury)
        #expect(horai.getHoraiSlots().daySlots[1].lord == .moon)
        #expect(horai.getHoraiSlots().daySlots[2].lord == .saturn)
    }

    @Test("Horai slots and current lord use the same lord order")
    func horaiSlotsMatchDirectCalculation() {
        let ephemeris = MockPanchangEphemeris()
        let st = SunTime(moment: ephemeris.makeMoment(hour: 12), ephemeris: ephemeris)
        let options = CalculationOptions.SunTimingsCalcOptions(HoraType: .SunrisetEqual, KalaType: .Sunriset)
        let horai = Horai(suntime: st, sunTimings: options)
        let slots = horai.getHoraiSlots()
        let cusps = horai.getHoraCuspsUt()

        for index in 0..<12 {
            let midpoint = (cusps[index].value + cusps[index + 1].value) / 2.0
            let suntime = SunTime(moment: ephemeris.momentFromJulianDay(midpoint, at: ephemeris.place), ephemeris: ephemeris)
            #expect(Horai(suntime: suntime, sunTimings: options).horaiLord == slots.daySlots[index + 1].lord)
        }

        for index in 12..<24 {
            let midpoint = (cusps[index].value + cusps[index + 1].value) / 2.0
            let suntime = SunTime(moment: ephemeris.momentFromJulianDay(midpoint, at: ephemeris.place), ephemeris: ephemeris)
            #expect(Horai(suntime: suntime, sunTimings: options).horaiLord == slots.nightSlots[index - 11].lord)
        }
    }

    @Test("Kaalam lord returns the current period lord")
    func kaalamCalculation() {
        let ephemeris = MockPanchangEphemeris()
        let st = SunTime(moment: ephemeris.makeMoment(hour: 12, minute: 30), ephemeris: ephemeris)
        let kaalam = Kaalam(suntime: st)

        #expect(kaalam.kalaLord == .jupiter)
        #expect(kaalam.getKalaSlots().daySlots[1].lord == .moon)
        #expect(kaalam.getKalaSlots().daySlots[2].lord == .rahu)
    }

    @Test("Kaalam slots and current lord use the same lord order")
    func kaalamSlotsMatchCurrentLord() {
        let ephemeris = MockPanchangEphemeris()
        let st = SunTime(moment: ephemeris.makeMoment(hour: 12), ephemeris: ephemeris)
        let kaalam = Kaalam(suntime: st)
        let slots = kaalam.getKalaSlots()
        let cusps = kaalam.getKalaCuspsUt()

        for index in 0..<8 {
            let midpoint = (cusps[index].value + cusps[index + 1].value) / 2.0
            let suntime = SunTime(moment: ephemeris.momentFromJulianDay(midpoint, at: ephemeris.place), ephemeris: ephemeris)
            #expect(Kaalam(suntime: suntime).kalaLord == slots.daySlots[index + 1].lord)
        }

        for index in 8..<16 {
            let midpoint = (cusps[index].value + cusps[index + 1].value) / 2.0
            let suntime = SunTime(moment: ephemeris.momentFromJulianDay(midpoint, at: ephemeris.place), ephemeris: ephemeris)
            #expect(Kaalam(suntime: suntime).kalaLord == slots.nightSlots[index - 7].lord)
        }
    }

    @Test("Expanded panchang surfaces JHora-style calendar windows")
    func expandedPanchangWindows() {
        let calendar = Panchang(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: VedicContext()
        )
        let sunTime = calendar.sunTime

        let trikalam = calendar.trikalam()
        #expect(trikalam.count == 3)
        expect(trikalam[.rahuKalam], localStart: sunTime.sunrise + sunTime.dayLength * 0.125, localEnd: sunTime.sunrise + sunTime.dayLength * 0.25, calendar: calendar, label: "rahu kalam")
        expect(trikalam[.yamaGandam], localStart: sunTime.sunrise + sunTime.dayLength * 0.375, localEnd: sunTime.sunrise + sunTime.dayLength * 0.5, calendar: calendar, label: "yama gandam")
        expect(trikalam[.gulikai], localStart: sunTime.sunrise + sunTime.dayLength * 0.625, localEnd: sunTime.sunrise + sunTime.dayLength * 0.75, calendar: calendar, label: "gulikai")
        #expect(calendar.durmuhurta().count >= 1)

        let muhurtas = calendar.fifteenMuhurtas()
        #expect(muhurtas.count == 15)
        expect(muhurtas[0], localStart: sunTime.sunrise, localEnd: sunTime.sunrise + sunTime.dayLength / 15.0, calendar: calendar, label: "first muhurta")
        expect(muhurtas[7], localStart: sunTime.sunrise + 7.0 * sunTime.dayLength / 15.0, localEnd: sunTime.sunrise + 8.0 * sunTime.dayLength / 15.0, calendar: calendar, label: "abhijit muhurta slot")
        expect(muhurtas[14], localStart: sunTime.sunrise + 14.0 * sunTime.dayLength / 15.0, localEnd: sunTime.sunset, calendar: calendar, label: "last muhurta")

        let choghadiya = calendar.choghadiya()
        #expect(choghadiya.count == 16)
        expect(choghadiya[0], localStart: sunTime.sunrise, localEnd: sunTime.sunrise + sunTime.dayLength / 8.0, calendar: calendar, label: "first day choghadiya")
        expect(choghadiya[7], localStart: sunTime.sunrise + 7.0 * sunTime.dayLength / 8.0, localEnd: sunTime.sunset, calendar: calendar, label: "last day choghadiya")
        expect(choghadiya[8], localStart: sunTime.sunset, localEnd: sunTime.sunset + sunTime.nightLength / 8.0, calendar: calendar, label: "first night choghadiya")

        let ghati = sunTime.dayLength / 30.0
        let noon = sunTime.sunrise + 0.5 * sunTime.dayLength
        let sandhya = calendar.sandhyaPeriods()
        #expect(sandhya.map(\.kind) == [.pratahSandhya, .madhyahnaSandhya, .sayamSandhya])
        expect(sandhya[0], localStart: sunTime.sunrise - 2.0 * ghati, localEnd: sunTime.sunrise + ghati, calendar: calendar, label: "pratah sandhya")
        expect(sandhya[1], localStart: noon - 1.5 * ghati, localEnd: noon + 1.5 * ghati, calendar: calendar, label: "madhyahna sandhya")
        expect(sandhya[2], localStart: sunTime.sunset - ghati, localEnd: sunTime.sunset + 2.0 * ghati, calendar: calendar, label: "sayam sandhya")

        let abhijit = calendar.abhijitMuhurta()
        let eighthMuhurta = muhurtas[Muhurta.abhijit.rawValue - 1]
        #expect(abhijit.kind == .abhijit)
        #expect(abs(abhijit.start.timeIntervalSince(eighthMuhurta.start)) <= 1.0)
        #expect(abs(abhijit.end.timeIntervalSince(eighthMuhurta.end)) <= 1.0)

        let nightMuhurta = sunTime.nightLength / 15.0
        let brahma = calendar.brahmaMuhurta()
        #expect(brahma.kind == .brahma)
        expect(brahma, localStart: sunTime.sunrise - 2.0 * nightMuhurta, localEnd: sunTime.sunrise - nightMuhurta, calendar: calendar, label: "brahma muhurta")

        let godhuli = calendar.godhuliMuhurta()
        #expect(godhuli.kind == .godhuli)
        expect(godhuli, localStart: sunTime.sunset - 0.25 * sunTime.dayLength / 15.0, localEnd: sunTime.sunset + 0.25 * nightMuhurta, calendar: calendar, label: "godhuli muhurta")
    }

    @Test("Durmuhurta slot refactor matches legacy local-hour formula")
    func durmuhurtaMatchesLegacyFormula() {
        let context = VedicContext()

        for day in 1...7 {
            let calendar = Panchang(
                moment: Moment(2024, 1, day, 12, 0, 0, Places.defaultPlace),
                context: context
            )
            let actual = calendar.durmuhurta()
            let expected = legacyDurmuhurta(calendar)

            #expect(actual.count == expected.count, "Durmuhurta count mismatch on day \(day)")
            for index in 0..<min(actual.count, expected.count) {
                let startDiff = abs(actual[index].start.timeIntervalSince(expected[index].start))
                let endDiff = abs(actual[index].end.timeIntervalSince(expected[index].end))
                #expect(startDiff <= 1.0, "Durmuhurta start drift \(startDiff)s on day \(day), window \(index + 1)")
                #expect(endDiff <= 1.0, "Durmuhurta end drift \(endDiff)s on day \(day), window \(index + 1)")
            }
        }
    }

    @Test("Trikalam slot refactor matches legacy fractional offsets")
    func trikalamMatchesLegacyOffsets() {
        let context = VedicContext()

        for day in 1...7 {
            let calendar = Panchang(
                moment: Moment(2024, 1, day, 12, 0, 0, Places.defaultPlace),
                context: context
            )
            let actual = calendar.trikalam()
            let expected = legacyTrikalam(calendar)

            for kind in [PanchangWindowKind.rahuKalam, .yamaGandam, .gulikai] {
                guard let actualWindow = actual[kind], let expectedWindow = expected[kind] else {
                    Issue.record("Missing trikalam \(kind) on day \(day)")
                    continue
                }
                let startDiff = abs(actualWindow.start.timeIntervalSince(expectedWindow.start))
                let endDiff = abs(actualWindow.end.timeIntervalSince(expectedWindow.end))
                #expect(startDiff <= 1.0, "\(kind) start drift \(startDiff)s on day \(day)")
                #expect(endDiff <= 1.0, "\(kind) end drift \(endDiff)s on day \(day)")
            }
        }
    }

    @Test("Expanded panchang exposes solar-lunar date and bala checks")
    func expandedPanchangDateAndBala() {
        let moment = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)
        let context = VedicContext()
        let calendar = Panchang(
            moment: moment,
            context: context
        )
        let tamilCalendar = TamilCalendar(moment: moment, context: context)
        let nakshatraGadiya = NakshatraGadiya(moment: moment, moon: calendar.moon, context: context)
        let date = calendar.solarLunarDate()
        let tamilDate = tamilCalendar.solarLunarDate()

        #expect(date.map { (1...12).contains($0.solarMonth) } ?? false)
        #expect(date.map { (1...12).contains($0.lunarMonth) } ?? false)
        #expect(date.map { (1...30).contains($0.tithi) } ?? false)
        #expect(date == tamilDate)
        #expect((1...12).contains(calendar.nextSankranti().solarMonth))
        #expect(calendar.nextSankranti().solarMonth == tamilCalendar.nextSankranti().solarMonth)
        #expect(calendar.chandrabalam(from: 1) != nil)
        #expect(calendar.tharabalam(from: .Aswini) != nil)
        #expect(calendar.panchakaRahitha(lagnaSign: 1) != nil)
        let amrita = calendar.amritaGadiya()
        let directAmrita = nakshatraGadiya.amritaGadiya()
        #expect(amrita != nil)
        #expect(directAmrita != nil)
        #expect(abs((amrita?.start.timeIntervalSince(directAmrita?.start ?? moment)) ?? 0) <= 1.0)
        #expect(abs((amrita?.end.timeIntervalSince(directAmrita?.end ?? moment)) ?? 0) <= 1.0)

        let varjyam = calendar.varjyam()
        let directVarjyam = nakshatraGadiya.varjyam()
        #expect(!varjyam.isEmpty)
        #expect(varjyam.count == directVarjyam.count)
        for index in 0..<min(varjyam.count, directVarjyam.count) {
            #expect(abs(varjyam[index].start.timeIntervalSince(directVarjyam[index].start)) <= 1.0)
            #expect(abs(varjyam[index].end.timeIntervalSince(directVarjyam[index].end)) <= 1.0)
        }
    }

    @Test("Hijri, vratha and Pancha Pakshi facades are available")
    func panchangTraditions() {
        let moment = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)
        let context = VedicContext()
        let hijri = HijriCalendar.tabularDate(for: moment, context: context)
        let pakshi = PanchaPakshiTimeline(moment: moment, context: context, birthStar: .Aswini)

        #expect((1...12).contains(hijri.month))
        #expect((1...30).contains(hijri.day))
        #expect(VrathaFestivalFinder.next(from: moment, kind: .ekadashi, searchDays: 40) != nil)
        #expect(PanchaPakshiBird.allCases.contains(pakshi.mainBird()))
        #expect(pakshi.periods().count == 15)
    }

    @Test("Vratha lookup finds matching events at a moment")
    func vrathaAtMoment() throws {
        let moment = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)
        let ekadashi = try #require(VrathaFestivalFinder.next(from: moment, kind: .ekadashi, searchDays: 40))
        let directEkadashi = try #require(VrathaFestivalFinder.event(at: ekadashi.date, kind: .ekadashi))
        let allVrathas = VrathaFestivalFinder.events(at: ekadashi.date)

        #expect(directEkadashi == ekadashi)
        #expect(allVrathas.contains { $0.kind == .ekadashi && $0.label == "Ekadashi" })
        #expect(VrathaFestivalFinder.event(at: moment, kind: .tithi([999])) == nil)
    }

    @Test("Pancha Pakshi maps each birth star to its paksha bird")
    func panchaPakshiBirthStarMapping() throws {
        let context = VedicContext()
        let start = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)
        let shuklaMoment = try #require(firstMoment(from: start, matchingTithi: { $0 <= 15 }))
        let krishnaMoment = try #require(firstMoment(from: start, matchingTithi: { $0 > 15 }))

        #expect(Self.pyJHoraPanchaPakshiStarsBirdsPaksha.count == 27)

        for (index, golden) in Self.pyJHoraPanchaPakshiStarsBirdsPaksha.enumerated() {
            let star = try #require(Nakshatra27.Name(rawValue: index + 1))
            let shukla = try #require(PanchaPakshiBird(rawValue: golden.shukla))
            let krishna = try #require(PanchaPakshiBird(rawValue: golden.krishna))
            #expect(PanchaPakshiTimeline(moment: shuklaMoment, context: context, birthStar: star).mainBird() == shukla)
            #expect(PanchaPakshiTimeline(moment: krishnaMoment, context: context, birthStar: star).mainBird() == krishna)
        }
    }

    private func firstMoment(from start: Moment, matchingTithi predicate: (Int) -> Bool) -> Moment? {
        let calculator = VedicCalc()
        for offset in 0..<30 {
            let probe = start.addDays(offset).getNoonMoment()
            guard let tithi = VedicChart(calculator.generate(for: probe)).tithi(),
                  predicate(tithi.number)
            else { continue }
            return probe
        }
        return nil
    }

 // JHora golden: jhora/panchanga/pancha_paksha.py
 // pancha_pakshi_stars_birds_paksha; 1: Vulture, 2: Owl, 3: Crow, 4: Cock, 5: Peacock.
    private static let pyJHoraPanchaPakshiStarsBirdsPaksha: [(shukla: Int, krishna: Int)] = [
        (1, 5), (1, 5), (1, 5), (1, 5), (1, 5), (2, 4), (2, 4), (2, 4), (2, 4),
        (2, 4), (2, 4), (3, 3), (3, 3), (3, 3), (3, 3), (3, 3), (4, 2), (4, 2),
        (4, 2), (4, 2), (4, 2), (5, 1), (5, 1), (5, 1), (5, 1), (5, 1), (5, 1),
    ]

    private func legacyDurmuhurta(_ calendar: Panchang) -> [PanchangTimeWindow] {
        let weekday = weekdayIndex(calendar.sunTime.wday)
        let offsets = [
            [10.4, 0.0], [6.4, 8.8], [2.4, 4.8], [5.6, 0.0],
            [4.0, 8.8], [2.4, 6.4], [1.6, 0.0],
        ]

        return offsets[weekday].enumerated().compactMap { index, offset in
            guard offset != 0 else { return nil }

            let usesNightStart = weekday == 2 && index == 1
            let base = usesNightStart ? calendar.sunTime.sunset : calendar.sunTime.sunrise
            let duration = usesNightStart ? calendar.sunTime.nightLength : calendar.sunTime.dayLength
            let start = base + duration * offset / 12.0
            let end = start + calendar.sunTime.dayLength * 0.8 / 12.0

            return PanchangTimeWindow(
                kind: .durmuhurta,
                start: Moment.atLocalHour(start, on: calendar.moment),
                end: Moment.atLocalHour(end, on: calendar.moment),
                index: index + 1
            )
        }
    }

    private func legacyTrikalam(_ calendar: Panchang) -> [PanchangWindowKind: PanchangTimeWindow] {
        let weekday = weekdayIndex(calendar.sunTime.wday)
        let offsets: [PanchangWindowKind: [Double]] = [
            .rahuKalam: [0.875, 0.125, 0.75, 0.5, 0.625, 0.375, 0.25],
            .gulikai: [0.75, 0.625, 0.5, 0.375, 0.25, 0.125, 0.0],
            .yamaGandam: [0.5, 0.375, 0.25, 0.125, 0.0, 0.75, 0.625],
        ]

        return Dictionary(uniqueKeysWithValues: offsets.map { kind, values in
            let start = calendar.sunTime.sunrise + calendar.sunTime.dayLength * values[weekday]
            let end = start + 0.125 * calendar.sunTime.dayLength
            return (
                kind,
                PanchangTimeWindow(
                    kind: kind,
                    start: Moment.atLocalHour(start, on: calendar.moment),
                    end: Moment.atLocalHour(end, on: calendar.moment)
                )
            )
        })
    }

    private func weekdayIndex(_ weekday: Weekday) -> Int {
        switch weekday {
        case .Sunday: return 0
        case .Monday: return 1
        case .Tuesday: return 2
        case .Wednesday: return 3
        case .Thursday: return 4
        case .Friday: return 5
        case .Saturday: return 6
        }
    }

    private func expect(
        _ window: PanchangTimeWindow?,
        localStart: Double,
        localEnd: Double,
        calendar: Panchang,
        label: String
    ) {
        guard let window else {
            Issue.record("Missing \(label)")
            return
        }
        let expectedStart = Moment.atLocalHour(localStart, on: calendar.moment)
        let expectedEnd = Moment.atLocalHour(localEnd, on: calendar.moment)
        #expect(abs(window.start.timeIntervalSince(expectedStart)) <= 1.0, "\(label) start mismatch")
        #expect(abs(window.end.timeIntervalSince(expectedEnd)) <= 1.0, "\(label) end mismatch")
    }
}

@Suite("Panchang — muhurta")
struct MuhurtaTests {
    @Test("Muhurta enum and nakshatra lookup")
    func lookup() {
        #expect(Muhurta.allCases.count == 30)
        #expect(Muhurta.rudra.rawValue == 1)
        #expect(Muhurta.maruta.rawValue == 30)
        #expect(MuhurtaLookup.nakLord(of: .abhijit) == .Abhijit)
        #expect(MuhurtaLookup.nakLord(of: .chanda) == .Mrigarirsa)
        #expect(MuhurtaLookup.nakLord(of: .maruta) == .Swati)
    }
}

private struct MockPanchangEphemeris: Ephemeris {
    let place = Place("Test", longitude: 0.0, latitude: 0.0, timezoneAbbr: "UTC")
    var julianDayMode: JulianDayMode = .civilTime

    private var base: Moment {
        Moment(2024, 1, 1, 0, 0, 0, place)
    }

    func makeMoment(hour: Int, minute: Int = 0) -> Moment {
        let seconds = Double(hour) * 3_600.0 + Double(minute) * 60.0
        return base.addSeconds(seconds)
    }

    func position(for planet: EphemerisBodyId, at date: Moment) -> Position {
        Position(longitude: 0)
    }

    func declination(for planet: EphemerisBodyId, at date: Moment) -> Double {
        0
    }

    func houses(at date: Moment) -> [NumberedPosition] {
        []
    }

    func ascendant(at date: Moment) -> Position {
        Position(longitude: 0)
    }

    func ayanamsa(at moment: Moment) -> Double {
        0
    }

    func siderealTime(at moment: Moment) -> Double {
        0
    }

    func julianDayUT(_ at: Moment) -> Double {
        at.timeIntervalSince(base) / 86_400.0
    }

    func julianDayLocal(_ at: Moment) -> Double {
        julianDayUT(at)
    }

    func weekday(forJulianDay jd: Double) -> Weekday {
        jd < 1.0 ? .Monday : .Tuesday
    }

    func momentFromJulianDay(_ jd: Double, at place: Place) -> Moment {
        base.addSeconds(jd * 86_400.0)
    }

    func getDayTimings(at moment: Moment) -> DayTimings {
        var timings = DayTimings()
        timings.SunriseMoment = momentFromJulianDay(0.25, at: place)
        timings.SunsetMoment = momentFromJulianDay(0.75, at: place)
        timings.NextSunriseMoment = momentFromJulianDay(1.25, at: place)
        timings.sunrise_localtime = 6
        timings.sunset_localtime = 18
        timings.next_sunrise_localtime = 6
        timings.next_sunset_localtime = 18
        timings.DayLength = 12
        timings.NightLength = 12
        timings.TotalSolarDayLength = 24
        return timings
    }

    func getLocalMeanTimeOffset(at moment: Moment) -> Double {
        0
    }

    func getLocalSolarEclipseDataData(at moment: Moment) -> LocalSolarEclipseData {
        LocalSolarEclipseData()
    }

    func getGlobalSolarEclipseDataData(at moment: Moment) -> GlobalSolarEclipseData {
        GlobalSolarEclipseData()
    }

    func getLocalLunarEclipseDataData(at moment: Moment) -> LocalLunarEclipseData {
        LocalLunarEclipseData()
    }

    func getGlobalLunarEclipseDataData(at moment: Moment) -> GlobalLunarEclipseData {
        GlobalLunarEclipseData()
    }
}
