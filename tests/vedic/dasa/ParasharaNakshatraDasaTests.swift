// Validation for Parashara nakshatra dasas: cycle totals, lord lookup, contiguity.

import Foundation
import Testing
@testable import Mastrology

@Suite("Dasa — Parashara nakshatra dasas")
struct ParasharaNakshatraDasaTests {
    static func moonHoroscope(longitude: Double = 0.0) -> Horoscope {
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: VedicContext()
        )
        let defaultPosition = Position(longitude: 0.0)
        for graha in [GrahaId.sun, .moon, .mars, .rahu, .jupiter, .saturn, .mercury, .kethu, .venus] {
            let position = graha == .moon ? Position(longitude: longitude) : defaultPosition
            h.add(VedicGraha(graha, tropical: position, sidereal: position))
        }
        return h
    }

    @Test("Ashtottari cycle is 108 years with eight lords")
    func ashtottariCycle() {
        let dasa = AshtottariDasa(Self.moonHoroscope())
        #expect(dasa.dasaLords.count == 8)
        #expect(dasa.DasaLengthInYears() == 108)
        #expect(AshtottariDasa.LordOfNakshatra(.Aswini) == .rahu)
        #expect(AshtottariDasa.LordOfNakshatra(.Pushya) == .sun)
    }

    @Test("Yogini cycle is 36 years")
    func yoginiCycle() {
        let dasa = YoginiDasa(Self.moonHoroscope())
        #expect(dasa.DasaLengthInYears() == 36)
 // Reference: ((int)Aswini + 3) % 8 → index 4 → Mars
        #expect(YoginiDasa.LordOfNakshatra(.Aswini) == .mars)
    }

    @Test("Anchored nakshatra dasas preserve Reference FixNumber modulo lookup")
    func anchoredLords() {
        #expect(ShodashottariDasa.LordOfNakshatra(.Pushya) == .saturn)
        #expect(DwadashottariDasa.LordOfNakshatra(.Revati) == .mercury)
        #expect(PanchottariDasa.LordOfNakshatra(.Anuradha) == .jupiter)
        #expect(ChaturashitiSamaDasa.LordOfNakshatra(.Swati) == .saturn)
        #expect(DwisaptatiSamaDasa.LordOfNakshatra(.Moola) == .mercury)
        #expect(ShatTrimshaSamaDasa.LordOfNakshatra(.Sravana) == .mars)
        #expect(ShatabdikaDasa.LordOfNakshatra(.Revati) == .saturn)
    }

    @Test("NakshatraLordLookup dispatches by dasa type")
    func lordLookup() {
        #expect(NakshatraLordLookup.lord(for: .Aswini, basedOn: .ashtottari) == .rahu)
        #expect(NakshatraLordLookup.lord(for: .Aswini, basedOn: .vimsottari) == .kethu)
        #expect(NakshatraLordLookup.lord(for: .Aswini, basedOn: .yogini) == .mars)
    }

    @Test("Ashtottari maha dasa periods are contiguous")
    func ashtottariContiguity() {
        let dasa = AshtottariDasa(Self.moonHoroscope())
        let maha = dasa.MahaDasa()
        var cursor = maha.first?.startOffset ?? 0
        for entry in maha {
            #expect(abs(entry.startOffset - cursor) < 1e-9)
            cursor += entry.length
        }
        #expect(abs(cursor - (maha.first?.startOffset ?? 0) - 108) < 1e-9)
    }
}

@Suite("Dasa — panchang-seeded Parashara variants")
struct PanchangParasharaDasaTests {
    static func panchangHoroscope(
        moon: Double = 0,
        sun: Double = 0,
        behavior: VedicCalculationOptions.CalculationBehavior = .traditional
    ) -> Horoscope {
        let context = VedicContext()
        context.options.calcBehavior = behavior
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: context
        )
        for graha in [GrahaId.sun, .moon, .mars, .rahu, .jupiter, .saturn, .mercury, .kethu, .venus] {
            let lon: Double
            switch graha {
            case .moon: lon = moon
            case .sun: lon = sun
            default: lon = 0
            }
            let position = Position(longitude: lon)
            h.add(VedicGraha(graha, tropical: position, sidereal: position))
        }
        return h
    }

    @Test("Yoga Vimsottari totals 120 years at Sun+Moon sum zero")
    func yogaVimsottariTotal() {
        let dasa = YogaVimsottariDasa(Self.panchangHoroscope())
        let maha = dasa.MahaDasa()
        #expect(maha.first?.graha == .saturn)
        #expect(abs(maha.reduce(0) { $0 + $1.length } - 120) < 1e-9)
    }

    @Test("Tithi Ashtottari totals 108 years")
    func tithiAshtottariTotal() {
        let dasa = TithiAshtottariDasa(Self.panchangHoroscope())
        let maha = dasa.MahaDasa()
        #expect(maha.first?.graha == .sun)
        #expect(abs(maha.reduce(0) { $0 + $1.length } - 108) < 1e-9)
    }

    @Test("Tithi Ashtottari default strips tithi remainder like reference")
    func tithiAshtottariTraditionalBehavior() {
        let horoscope = Self.panchangHoroscope(moon: 5, sun: 0)
        let dasa = TithiAshtottariDasa(horoscope)
        #expect(abs((dasa.MahaDasa().first?.startOffset ?? -1) - 0) < 1e-9)
    }

    @Test("Tithi Ashtottari JHora behavior keeps tithi remainder")
    func tithiAshtottariJHoraBehavior() {
        let horoscope = Self.panchangHoroscope(moon: 5, sun: 0, behavior: .jhora)
        let dasa = TithiAshtottariDasa(horoscope)
        #expect(abs((dasa.MahaDasa().first?.startOffset ?? 0) - (-2.5)) < 1e-9)
    }

    @Test("Karana Chaturashiti-Sama totals 84 years")
    func karanaChaturashitiTotal() {
        let dasa = KaranaChaturashitiSamaDasa(Self.panchangHoroscope())
        let maha = dasa.MahaDasa()
        #expect(maha.first?.graha == .moon)
        #expect(abs(maha.reduce(0) { $0 + $1.length } - 84) < 1e-9)
    }
}

@Suite("Dasa — sign and chakra dasas")
struct SignChakraDasaTests {
    static func lagnaHoroscope(lagnaLongitude: Double, moonLongitude: Double = 0) -> Horoscope {
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: VedicContext()
        )
        for graha in [GrahaId.sun, .moon, .mars, .rahu, .jupiter, .saturn, .mercury, .kethu, .venus, .lagna] {
            let lon: Double
            switch graha {
            case .lagna: lon = lagnaLongitude
            case .moon: lon = moonLongitude
            default: lon = 0
            }
            let position = Position(longitude: lon)
            h.add(VedicGraha(graha, tropical: position, sidereal: position))
        }
        return h
    }

    @Test("Sudarshana maha dasa spans 12 signs over 12 years")
    func sudarshanaMaha() {
        let dasa = SudarshanaChakraDasa(Self.lagnaHoroscope(lagnaLongitude: 0))
        let maha = dasa.MahaDasa()
        #expect(maha.count == 12)
        #expect(abs(maha.reduce(0) { $0 + $1.length } - 12) < 1e-9)
    }

    @Test("Kalachakra maha dasa has nine sign periods")
    func kalachakraMaha() {
        let dasa = KalachakraDasa(Self.lagnaHoroscope(lagnaLongitude: 0, moonLongitude: 0))
        let maha = dasa.MahaDasa()
        #expect(maha.count == 9)
        #expect(dasa.DasaLengthInYears() == 144)
        #expect(dasa.AntarDasa(maha[0]).isEmpty)
    }
}
