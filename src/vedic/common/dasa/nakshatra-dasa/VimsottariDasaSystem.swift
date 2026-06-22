// Used by VimsottariDasa_Advanced, VimsottariDasa_Advanced
// + YogaVimsottariDasa / TithiDasa / KaranaDasa (which reuse the
// Vimsottari lord cycle, varying only the seed)
//
// Concrete wiring of the Vimsottari 120-year cycle onto the timeline engine,
// plus the four seed flavours (nakshatra, tithi, yoga, karana). The seed body's
// longitude is supplied by the caller (from the chart); everything here is pure.

import Foundation

public enum VimsottariDasaSystem {

 // Angular spans of each panchang element.
    private static let tithiSpan = 360.0 / 30.0   // 12°
    private static let yogaSpan = 360.0 / 27.0
    private static let karanaSpan = 360.0 / 60.0   // 6°

 /// The standard Vimsottari lord ring totalling 120 years. 
    public static func lordCycle() -> NakshatraDasaLordCycle {
        var cycle = NakshatraDasaLordCycle()
        cycle.add(.sun, length: 6)
        cycle.add(.moon, length: 10)
        cycle.add(.mars, length: 7)
        cycle.add(.rahu, length: 18)
        cycle.add(.jupiter, length: 16)
        cycle.add(.saturn, length: 19)
        cycle.add(.mercury, length: 17)
        cycle.add(.kethu, length: 7)
        cycle.add(.venus, length: 20)
        return cycle
    }

    public static func lengthOfDasa(_ graha: GrahaId) -> Double {
        lordCycle().length(of: graha)
    }

    public static func LordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        LordOfNakshatra(star.code)
    }

    public static func LordOfNakshatra(_ n: Nakshatra27.Name) -> GrahaId {
        let lords: [GrahaId] = [
            .mercury,
            .kethu, .venus, .sun,
            .moon, .mars, .rahu,
            .jupiter, .saturn
        ]

        let nakVal = n.rawValue % 9
        return lords[nakVal]
    }

    public static func timeline() -> NakshatraDasaTimeline {
        NakshatraDasaTimeline(lords: lordCycle())
    }

 // MARK: - Seed lord functions

 /// The Vimsottari lord of a 1…27 star. 
    public static func lordOfNakshatra(_ number: Int) -> GrahaId {
        LordOfNakshatra(Nakshatra27.Name(rawValue: number) ?? .Unknown)
    }

    public static func lordOfTithi(at longitude: Degree) -> GrahaId {
        let number = FixNumber.withinRange(Int(floor(longitude.value / tithiSpan)) + 1, lower: 1, upper: 30)
        return Tithi(number: number).lord()
    }

    public static func lordOfYoga(at longitude: Degree) -> GrahaId {
        let number = FixNumber.withinRange(Int(floor(longitude.value / yogaSpan)) + 1, lower: 1, upper: 27)
        return PanchangYoga(number: number).lord()
    }

    public static func lordOfKarana(at longitude: Degree) -> GrahaId {
        let number = FixNumber.withinRange(Int(floor(longitude.value / karanaSpan)) + 1, lower: 1, upper: 60)
        return Karana(number: number).lord()
    }

 // MARK: - Convenience maha dasa builders

 /// Standard Vimsottari maha dasa seeded from the Moon.
    public static func mahaDasa(moon: Degree, dasa: any Dasa, cycle: Int = 0) -> [DasaEntry] {
        timeline().mahaDasaFromNakshatra(seed: moon, dasa: dasa, nakshatraOffset: 1, cycle: cycle, lordOfNakshatra: lordOfNakshatra)
    }

 /// Vimsottari maha dasa seeded from an arbitrary body/offset (Utpanna = 5,
 /// Kshema = 4, Aadhaana = 8, …). 
    public static func mahaDasa(seed: Degree, dasa: any Dasa, nakshatraOffset: Int, cycle: Int = 0) -> [DasaEntry] {
        timeline().mahaDasaFromNakshatra(seed: seed, dasa: dasa, nakshatraOffset: nakshatraOffset, cycle: cycle, lordOfNakshatra: lordOfNakshatra)
    }

 /// Tithi-seeded Vimsottari. `elongation` is the Moon−Sun elongation. 
    public static func tithiDasa(elongation: Degree, dasa: any Dasa, offset: Int = 1, cycle: Int = 0) -> [DasaEntry] {
        timeline().mahaDasaFromElement(longitude: elongation, dasa: dasa, span: tithiSpan, offset: offset, cycle: cycle, lordOfElement: lordOfTithi(at:))
    }

 /// Yoga-seeded Vimsottari. `sum` is the Sun+Moon longitude sum. 
    public static func yogaDasa(sum: Degree, dasa: any Dasa, offset: Int = 1, cycle: Int = 0) -> [DasaEntry] {
        timeline().mahaDasaFromElement(longitude: sum, dasa: dasa, span: yogaSpan, offset: offset, cycle: cycle, lordOfElement: lordOfYoga(at:))
    }

 /// Karana-seeded Vimsottari. `elongation` is the Moon−Sun elongation. 
    public static func karanaDasa(elongation: Degree, dasa: any Dasa, offset: Int = 1, cycle: Int = 0) -> [DasaEntry] {
        timeline().mahaDasaFromElement(longitude: elongation, dasa: dasa, span: karanaSpan, offset: offset, cycle: cycle, lordOfElement: lordOfKarana(at:))
    }
}
