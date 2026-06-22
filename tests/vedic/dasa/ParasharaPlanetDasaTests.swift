import Testing
@testable import Mastrology

fileprivate enum ParasharaPlanetDasaFixtures {
    static let place = Place("Trichy", longitude: "78.41", latitude: "10.49")

    static func chartHoroscope() -> Horoscope {
        VedicCalc().generate(for: Moment(1979, 3, 9, 12, 55, 0, place))
    }

    static func syntheticHoroscope(moonLongitude: Double = 120) -> Horoscope {
        var h = Horoscope(
            moment: Moment(1979, 3, 9, 12, 55, 0, place),
            ctx: VedicContext()
        )
        let bodies: [(GrahaId, Double)] = [
            (.sun, 353), (.moon, moonLongitude), (.mars, 10), (.mercury, 330),
            (.jupiter, 100), (.venus, 10), (.saturn, 300), (.rahu, 150), (.kethu, 330),
        ]
        for (graha, longitude) in bodies {
            let position = Position(longitude: longitude)
            h.add(VedicGraha(graha, tropical: position, sidereal: position))
        }
        let lagna = Position(longitude: 45)
        h.add(VedicGraha(.lagna, tropical: lagna, sidereal: lagna))
        return h
    }
}

@Suite("Parashara — planet-based graha dasas")
struct ParasharaPlanetDasaTests {
    @Test("Naisargika Graha (SR) maha dasa uses the classical eight-lord order")
    func naisargikaMahaDasa() {
        let dasa = NaisargikaGrahaDasa(ParasharaPlanetDasaFixtures.chartHoroscope())
        let maha = dasa.mahaDasa()

        #expect(dasa.dasaLengthInYears() == 120)
        #expect(dasa.descriptionText() == "Naisargika Graha Dasa (SR)")
        #expect(maha.count == 8)
        #expect(maha.map(\.graha) == [.moon, .mars, .mercury, .venus, .jupiter, .sun, .saturn, .lagna])
        #expect(abs(maha.map(\.length).reduce(0, +) - 120) < 1e-9)
    }

    @Test("Naisargika Graha (SP) repeats nine lords three times at four years each")
    func naisargikaSPMahaDasa() {
        let dasa = NaisargikaGrahaDasaSP(ParasharaPlanetDasaFixtures.chartHoroscope())
        let maha = dasa.mahaDasa()

        #expect(dasa.dasaLengthInYears() == 108)
        #expect(dasa.descriptionText() == "Naisargika Graha Dasa (SP)")
        #expect(maha.count == 27)
        #expect(maha.allSatisfy { abs($0.length - 4) < 1e-9 })
        #expect(abs(maha.map(\.length).reduce(0, +) - 108) < 1e-9)
    }

    @Test("Moola dasa emits primary and shadow periods for each ordered graha")
    func moolaMahaDasa() {
        let dasa = MoolaDasa(ParasharaPlanetDasaFixtures.chartHoroscope())
        let maha = dasa.mahaDasa()
        let primaryCount = dasa.grahaStrengths.grahas.count

        #expect(primaryCount > 0)
        #expect(maha.count == primaryCount * 2)
        #expect(dasa.descriptionText().hasPrefix("Moola Dasa seeded from"))
    }

    @Test("Karaka Kendradi dasa seeds from Atma Karaka and doubles the sequence")
    func karakaKendradiMahaDasa() {
        let horoscope = ParasharaPlanetDasaFixtures.syntheticHoroscope()
        let dasa = KarakaKendradiGrahaDasa(horoscope)
        let maha = dasa.mahaDasa()

        #expect(dasa.seedBody == .rahu)
        #expect(maha.count == dasa.grahaStrengths.grahas.count * 2)
        #expect(dasa.descriptionText().contains("Karaka Kendradi Graha Dasa seeded from"))
    }

    @Test("Karaka Kendradi antardasa subdivides a maha dasa into nine equal parts")
    func karakaKendradiAntarDasa() {
        let dasa = KarakaKendradiGrahaDasa(ParasharaPlanetDasaFixtures.chartHoroscope())
        guard let parent = dasa.mahaDasa().first else {
            Issue.record("Missing first maha dasa")
            return
        }
        let antar = dasa.antarDasa(parent)
        #expect(antar.count == dasa.grahaStrengths.grahas.count)
        #expect(antar.allSatisfy { abs($0.length - parent.length / 9.0) < 1e-9 })
    }

    @Test("Moola antardasa uses Vimsottari proportions")
    func moolaAntarDasa() {
        let dasa = MoolaDasa(ParasharaPlanetDasaFixtures.chartHoroscope())
        guard let parent = dasa.mahaDasa().first else {
            Issue.record("Missing first maha dasa")
            return
        }
        let antar = dasa.antarDasa(parent)
        let expectedFirstLength = VimsottariDasaSystem.lengthOfDasa(antar.first?.graha ?? .sun)
            / 120.0 * parent.length
        #expect(abs((antar.first?.length ?? 0) - expectedFirstLength) < 1e-9)
        #expect(abs(antar.map(\.length).reduce(0, +) - parent.length) < 1e-6)
    }
}

@Suite("Parashara — Vimsottari advanced")
struct VimsottariDasaAdvancedTests {
    @Test("Advanced Vimsottari reuses the 120-year lord cycle")
    func advancedCycle() {
        let dasa = VimsottariDasaAdvanced(ParasharaPlanetDasaFixtures.chartHoroscope())
        #expect(dasa.DasaLengthInYears() == 120)
        #expect(dasa.numberOfDasaItems() == 9)
        #expect(dasa.lordOfNakshatra(Nakshatra27(.Aswini)) == .kethu)
    }

    @Test("Advanced Vimsottari maha dasa produces nine contiguous lords")
    func advancedMahaDasa() {
        let dasa = VimsottariDasaAdvanced(ParasharaPlanetDasaFixtures.chartHoroscope())
        let maha = dasa.MahaDasa()
        #expect(maha.count == 9)

        var cursor = maha.first?.startOffset ?? 0
        for entry in maha {
            #expect(abs(entry.startOffset - cursor) < 1e-6)
            cursor += entry.length
        }
    }

    @Test("Seed body enum rewires nakshatra offsets for taras and kalavelas")
    func seedBodyEnum() {
        var dasa = VimsottariDasaAdvanced(ParasharaPlanetDasaFixtures.chartHoroscope())
        dasa.seedBodyEnum = .utpanna
        #expect(dasa.seedBody == .utpanna)

        dasa.seedBodyEnum = .gulika
        #expect(dasa.seedBody == .gulika)
    }
}
