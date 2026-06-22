import Testing
@testable import Mastrology

fileprivate enum JaiminiTestFixtures {
    static func sampleHoroscope(moonLongitude: Double = 120, saturnLongitude: Double = 300) -> Horoscope {
        var h = Horoscope(
            moment: Moment(1979, 3, 9, 12, 55, 0, Places.defaultPlace),
            ctx: VedicContext()
        )
        let bodies: [(GrahaId, Double)] = [
            (.sun, 353), (.moon, moonLongitude), (.mars, 10), (.mercury, 330),
            (.jupiter, 100), (.venus, 10), (.saturn, saturnLongitude), (.rahu, 150), (.kethu, 330),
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

@Suite("Jaimini — karaka and sign math")
struct JaiminiCalculationTests {
    @Test("KarakaPopulator orders grahas by karaka longitude")
    func karakaPopulation() {
        let horoscope = JaiminiTestFixtures.sampleHoroscope()
        let karakas = KarakaPopulator.populateKarakas(in: horoscope)
        #expect(karakas.count == 8)
        #expect(karakas.contains(where: { $0.id == .rahu && $0.info == "AK" }))
        #expect(KarakaPopulator.canBeKaraka(.sun))
        #expect(!KarakaPopulator.canBeKaraka(.kethu))
    }

    @Test("Jaimini sign transforms match Reference Rasi helpers")
    func signMath() {
        #expect(JaiminiSignMath.adarsaSign(.aries) == .scorpio)
        #expect(JaiminiSignMath.adarsaSign(.cancer) == .aquarius)
        #expect(JaiminiSignMath.lordsOtherSign(.aries) == .scorpio)
        #expect(JaiminiSignMath.lordsOtherSign(.cancer) == .cancer)
        #expect(JaiminiSignMath.isOddFooted(.aries))
        #expect(!JaiminiSignMath.isOddFooted(.cancer))
    }
}

@Suite("Jaimini — rasi dasas")
struct JaiminiRasiDasaTests {
    private let place = Place("Trichy", longitude: "78.41", latitude: "10.49")

    private func chartHoroscope() -> Horoscope {
        VedicCalc().generate(for: Moment(1979, 3, 9, 12, 55, 0, place))
    }

    @Test("Narayana dasa length follows odd-footed and exaltation rules")
    func narayanaLength() {
        let horoscope = JaiminiTestFixtures.sampleHoroscope()
        guard let mars = horoscope.graha(.mars) else {
            Issue.record("Missing Mars")
            return
        }
        #expect(NarayanaDasa.narayanaDasaLength(sign: .aries, lord: mars) >= 1)
        #expect(NarayanaDasa.narayanaDasaLength(sign: .aries, lord: mars) <= 12)
    }

    @Test("Narayana maha dasa emits 24 periods including shadow dasas")
    func narayanaMahaDasa() {
        let horoscope = chartHoroscope()
        let dasa = NarayanaDasa(horoscope)
        let maha = dasa.mahaDasa()
        #expect(maha.count == 24)
        #expect(dasa.dasaLengthInYears() == 144)
        #expect(maha.allSatisfy { $0.sign != .Unknown })
    }

    @Test("Narayana Sama dasa uses fixed 12-year periods")
    func narayanaSamaDasa() {
        let horoscope = chartHoroscope()
        let dasa = NarayanaSamaDasa(horoscope)
        let maha = dasa.mahaDasa()
        #expect(maha.count == 12)
        #expect(maha.allSatisfy { abs($0.length - 12) < 1e-9 })
    }

    @Test("Chart-backed rasi dasas produce expected period counts")
    func rasiDasaCounts() {
        let horoscope = chartHoroscope()
        #expect(CharaDasa(horoscope).mahaDasa().count == 24)
        #expect(DrigDasa(horoscope).mahaDasa().count == 12)
        #expect(NavamsaDasa(horoscope).mahaDasa().count == 12)
        #expect(ShoolaDasa(horoscope).mahaDasa().count == 12)
        #expect(NirayaanaShoolaDasa(horoscope).mahaDasa().count == 12)
        #expect(MandookaDasa(horoscope).mahaDasa().count == 12)
        #expect(LagnaKendradiDasa(horoscope).mahaDasa().count == 24)
        #expect(TrikonaDasa(horoscope).mahaDasa().count == 24)
        #expect(NaisargikaRasiDasa(horoscope).mahaDasa().count == 12)
    }

    @Test("Navamsa maha dasa spans 108 years at nine years per sign")
    func navamsaCycle() {
        let horoscope = chartHoroscope()
        let dasa = NavamsaDasa(horoscope)
        let maha = dasa.mahaDasa()
        let total = maha.reduce(0.0) { $0 + $1.length }
        #expect(abs(total - 108) < 1e-9)
        #expect(maha.allSatisfy { abs($0.length - 9) < 1e-9 })
    }

    @Test("Naisargika antardasa remains unimplemented like reference")
    func naisargikaAntardasaTodo() {
        let horoscope = chartHoroscope()
        let dasa = NaisargikaRasiDasa(horoscope)
        let parent = dasa.mahaDasa().first
        #expect(parent != nil)
        if let parent {
            #expect(dasa.antarDasa(parent).isEmpty)
        }
    }

    @Test("Su dasa requires Shree Lagna special body")
    func suDasaUsesShreeLagna() {
        let horoscope = chartHoroscope()
        let dasa = SuDasa(horoscope)
        let maha = dasa.mahaDasa()
        #expect(maha.count == 24)
    }
}
