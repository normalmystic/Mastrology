import Testing
@testable import Mastrology

@Suite("Vedic special bodies — Reference port invariants")
struct VedicSpecialBodiesTests {
    private let place = Place("Trichy", longitude: "78.41", latitude: "10.49")

    @Test("VedicCalc generates positioned and sign-only auxiliary bodies")
    func generatedBodyCounts() {
        let horoscope = VedicCalc().generate(for: Moment(1979, 3, 9, 12, 55, 0, place))
        let positioned = horoscope.bodies.compactMap { $0 as? VedicSpecialBody }
        let signOnly = horoscope.bodies.compactMap { $0 as? VedicSignBody }

        #expect(positioned.filter { $0.code.category == .specialLagna }.count == 8)
        #expect(positioned.filter { $0.code.category == .chandraLagna }.count == 4)
        #expect(positioned.filter { $0.code.category == .upagraha }.count == 5)
        #expect(positioned.filter { $0.code.category == .kalaVela }.count == 6)
        #expect(positioned.filter { $0.code.category == .sphuta }.count == 15)
        #expect(positioned.filter { $0.code.category == .sahama }.count == 35)
        #expect(signOnly.filter { $0.code.category == .grahaArudha }.count == 14)
        #expect(signOnly.filter { $0.code.category == .varnada }.count == 12)
        #expect((12...14).contains(signOnly.filter { $0.code.category == .bhavaArudha }.count))
    }

    @Test("Indu Lagna uses the ninth-lord ray formula")
    func induLagnaUsesRayFormula() throws {
        let horoscope = VedicCalc().generate(for: Moment(1979, 3, 9, 12, 55, 0, place))

        let shree = try #require(special(.specialLagna(.shree), in: horoscope))
        let indu = try #require(special(.specialLagna(.indu), in: horoscope))
        let expected = try #require(expectedInduLagna(in: horoscope))
        #expect(abs(indu.sidereal.longitude.value - expected.value) < 1e-6)
        #expect(abs(shree.sidereal.longitude.value - indu.sidereal.longitude.value) > 1e-6)
    }

    @Test("Maandi and Gulika use their independent default slot options")
    func maandiAndGulikaUseIndependentDefaults() throws {
        let horoscope = VedicCalc().generate(for: Moment(1979, 3, 9, 12, 55, 0, place))

        let maandi = try #require(special(.kalaVela(.maandi), in: horoscope))
        let gulika = try #require(special(.kalaVela(.gulika), in: horoscope))
        #expect(abs(maandi.sidereal.longitude.value - gulika.sidereal.longitude.value) > 1e-6)
    }

    @Test("Sphuta suite and Bhrigu Bindu are positioned")
    func sphutasAndBhriguBindu() throws {
        let horoscope = VedicCalc().generate(for: Moment(1979, 3, 9, 12, 55, 0, place))
        let moon = try #require(horoscope.graha(.moon)?.sidereal.longitude)
        let lagna = try #require(horoscope.graha(.lagna)?.sidereal.longitude)
        let sun = try #require(horoscope.graha(.sun)?.sidereal.longitude)
        let rahu = try #require(horoscope.graha(.rahu)?.sidereal.longitude)
        let gulika = try #require(special(.kalaVela(.gulika), in: horoscope)?.sidereal.longitude)

        let tri = try #require(special(.sphuta(.tri), in: horoscope))
        let chatur = try #require(special(.sphuta(.chatur), in: horoscope))
        let pancha = try #require(special(.sphuta(.pancha), in: horoscope))
        let yogi = try #require(special(.sphuta(.yogi), in: horoscope))
        let avayogi = try #require(special(.sphuta(.avayogi), in: horoscope))
        let bhriguBindu = try #require(special(.specialLagna(.bhriguBindu), in: horoscope))

        #expect(abs(tri.sidereal.longitude.value - moon.add(lagna).add(gulika).value) < 1e-6)
        #expect(abs(chatur.sidereal.longitude.value - sun.add(tri.sidereal.longitude).value) < 1e-6)
        #expect(abs(pancha.sidereal.longitude.value - rahu.add(chatur.sidereal.longitude).value) < 1e-6)
        #expect(abs(avayogi.sidereal.longitude.value - yogi.sidereal.longitude.add(186.0 + 40.0 / 60.0).value) < 1e-6)
        #expect(abs(bhriguBindu.sidereal.longitude.value - BhriguBindu(moon: try #require(horoscope.graha(.moon)), rahu: try #require(horoscope.graha(.rahu))).sidereal.longitude.value) < 1e-6)
    }

    @Test("Planet attribute helper maps Vedic status signs")
    func planetAttributeMappings() {
        let exaltations: [(GrahaId, ZodiacSign.Name, ZodiacSign.Name)] = [
            (.sun, .aries, .libra),
            (.moon, .taurus, .scorpio),
            (.mars, .capricorn, .cancer),
            (.mercury, .virgo, .pisces),
            (.jupiter, .cancer, .capricorn),
            (.venus, .pisces, .virgo),
            (.saturn, .libra, .aries),
            (.rahu, .gemini, .sagittarius),
            (.kethu, .sagittarius, .gemini),
        ]

        for (graha, exalted, debilitated) in exaltations {
            #expect(VedicPlanetAttributes.isExalted(graha, in: exalted))
            #expect(VedicPlanetAttributes.isDebilitated(graha, in: debilitated))
        }

        #expect(VedicPlanetAttributes.isInOwnHouse(.rahu, in: .aquarius))
        #expect(VedicPlanetAttributes.isInOwnHouse(.kethu, in: .scorpio))
        #expect(VedicPlanetAttributes.moolaTrikonaSign(of: .mercury) == .virgo)
        #expect(VedicPlanetAttributes.moolaTrikonaSign(of: .rahu) == .virgo)
        #expect(VedicPlanetAttributes.moolaTrikonaSign(of: .kethu) == .pisces)
    }

    @Test("Markers use fixed order and node retrograde behavior")
    func markerFormatting() {
        let mercury = graha(.mercury, longitude: 150)
        #expect(VedicPlanetAttributes.markers(for: mercury) == ["e", "own", "mt"])
        #expect(VedicPlanetAttributes.displayAbbr(for: mercury, display: DisplayContext()) == "Me (e, own, mt)")

        let saturn = graha(.saturn, longitude: 30, speed: -0.1)
        #expect(VedicPlanetAttributes.markers(for: saturn) == ["r"])

        let rahu = graha(.rahu, longitude: 60, speed: -0.1)
        let kethu = graha(.kethu, longitude: 240, speed: -0.1)
        #expect(!VedicPlanetAttributes.markers(for: rahu).contains("r"))
        #expect(!VedicPlanetAttributes.markers(for: kethu).contains("r"))
    }

    @Test("Vedic report and chart labels include planet markers")
    func reportAndChartLabelsUseMarkers() {
        let display = DisplayContext()
        let horoscope = syntheticHoroscope(display: display)
        let report = VedicHoroscopeReport(horoscope, display: display)

        #expect(report.rasiChartSVG().contains("Me (e, own, mt)"))
        #expect(report.bhavaChartSVG().contains("Me (e, own, mt)"))
        #expect(report.navamsaChartSVG().contains("Me (e, own, mt)"))
        #expect(report.bodyTable().rendered().contains("Mercury (e, own, mt)"))
        #expect(report.divisionalChartsTable().rendered().contains("Me (e, own, mt)"))
        #expect(VedicBodyTable(report.horoscope, display: display).dataTable().rendered().contains("Mercury (e, own, mt)"))
    }

    private func special(_ code: VedicSpecialBody.Code, in horoscope: Horoscope) -> VedicSpecialBody? {
        horoscope.bodies.compactMap { $0 as? VedicSpecialBody }.first { $0.code == code }
    }

    private func expectedInduLagna(in horoscope: Horoscope) -> Degree? {
        guard let moon = horoscope.graha(.moon)?.sidereal.longitude,
              let lagna = horoscope.graha(.lagna)?.sidereal.longitude
        else { return nil }

        let moonSign = moon.toZodiacSignCode()
        let lagnaSign = lagna.toZodiacSignCode()
        let ninthLordFromMoon = VedicLookup.SimpleLordOfZodiacHouse(add(moonSign, 9))
        let ninthLordFromLagna = VedicLookup.SimpleLordOfZodiacHouse(add(lagnaSign, 9))
        guard let raysFromMoon = induRayCount(for: ninthLordFromMoon),
              let raysFromLagna = induRayCount(for: ninthLordFromLagna)
        else { return nil }

        let raySum = (raysFromMoon + raysFromLagna) % 12
        let signsFromMoon = raySum == 0 ? 12 : raySum
        let induSign = add(moonSign, signsFromMoon)
        let moonOffset = moon.value - moon.toZodiacSignBase()
        return Degree(Double(induSign.rawValue - 1) * 30.0 + moonOffset)
    }

    private func induRayCount(for graha: GrahaId) -> Int? {
        switch graha {
        case .sun: return 30
        case .moon: return 16
        case .mars: return 6
        case .mercury: return 8
        case .jupiter: return 10
        case .venus: return 12
        case .saturn: return 1
        default: return nil
        }
    }

    private func add(_ sign: ZodiacSign.Name, _ houses: Int) -> ZodiacSign.Name {
        ZodiacSign.Name(rawValue: Varga.add(sign.rawValue, houses)) ?? .Unknown
    }

    private func syntheticHoroscope(display: DisplayContext) -> Horoscope {
        var context = VedicContext()
        context.display = display
        var horoscope = Horoscope(
            moment: Moment(2000, 1, 1, 12, 0, 0, place),
            ctx: context,
            name: "Marker Fixture"
        )
        horoscope.add(graha(.lagna, longitude: 0, house: 1))
        horoscope.add(graha(.mercury, longitude: 150, house: 1))
        return horoscope
    }

    private func graha(
        _ id: GrahaId,
        longitude: Double,
        speed: Double = 0,
        house: Int? = nil
    ) -> VedicGraha {
        var graha = VedicGraha(
            id,
            tropical: Position(longitude: longitude, speed: speed),
            sidereal: Position(longitude: longitude, speed: speed)
        )
        let displayed = GrahaNames.displayed(code: id, with: DisplayContext())
        graha.name = displayed.name
        graha.abbr = displayed.abbr
        if let house {
            graha.sidereal.set(house: ZodiacHouse(rawValue: house))
        }
        return graha
    }
}
