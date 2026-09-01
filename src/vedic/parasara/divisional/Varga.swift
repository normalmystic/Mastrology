//
// Shared arithmetic for varga calculations.
//
// The varga rules work almost entirely with sign numbers and "houses from"
// counts. This helper keeps that convention explicit: signs are 1...12
// integers (1 = Aries), and add/addReverse are inclusive counts.

import Foundation

enum Varga {

 /// `sign` advanced `i` houses, counting `sign` itself as the 1st. // Rasi.add
    static func add(_ sign: Int, _ i: Int) -> Int {
        FixNumber.withinRange(sign + i - 1, lower: 1, upper: 12)
    }

 /// `sign` counted `i` houses backward, inclusive. // Rasi.addReverse
    static func addReverse(_ sign: Int, _ i: Int) -> Int {
        FixNumber.withinRange(sign - i + 1, lower: 1, upper: 12)
    }

    static func numHousesBetween(_ a: Int, _ b: Int) -> Int {
        FixNumber.withinRange(b - a + 1, lower: 1, upper: 12)
    }

    static func isOdd(_ sign: Int) -> Bool { sign % 2 == 1 }

 /// Which 1-based part (1...divisions) the in-sign `offset` falls into.
 ///
 /// Most equal vargas split each 30 degree sign into `divisions` slices.
 /// For example, Navamsa uses 9 slices of 3°20′ each. The specialized
 /// unequal charts still use this as a starting estimate where the original
 /// algorithm did so.
    static func part(offset: Double, divisions: Int) -> Int {
        Int(floor(offset / (30.0 / Double(divisions)))) + 1
    }

 /// Sign constants are kept as integers because the divisional formulas are
 /// table/arithmetic based; converting to `ZodiacSign.Name` here would add
 /// noise without changing the model.
    static let aries = 1, taurus = 2, gemini = 3, cancer = 4
    static let leo = 5, virgo = 6, libra = 7, scorpio = 8
    static let sagittarius = 9, capricorn = 10, aquarius = 11, pisces = 12

 /// Regular/parivritti varga progression.
 ///
 /// Count all completed source-sign parts from Aries, then wrap back into
 /// 1...12. This is used directly by charts like D-9 and by variant forms
 /// such as parivritti Hora/Drekkana/Trimsamsa.
    static func regular(sign: Int, offset: Double, divisions: Int) -> Int {
        let p = part(offset: offset, divisions: divisions)
        let numParts = (sign - 1) * divisions + p
        return add(aries, numParts)
    }

    static func chart(for kind: DivisionalChartKind, options: VedicCalculationOptions.VargaCalcOptions) -> DivisionalChart {
        switch kind {
        case .hora: return DivisionalChart(hora: options.hora)
        case .drekkana: return DivisionalChart(drekkana: options.drekkana)
        case .saptamsa: return DivisionalChart(saptamsa: options.saptamsa)
        case .ashtamsa: return DivisionalChart(ashtamsa: options.ashtamsa)
        case .dasamsa: return DivisionalChart(dasamsa: options.dasamsa)
        case .rudramsa: return DivisionalChart(rudramsa: options.rudramsa)
        case .shodasamsa: return DivisionalChart(shodasamsa: options.shodasamsa)
        case .chaturvimsamsa: return DivisionalChart(chaturvimsamsa: options.chaturvimsamsa)
        case .trimsamsa: return DivisionalChart(trimsamsa: options.trimsamsa)
        case .shashtyamsa: return DivisionalChart(shashtyamsa: options.shashtyamsa)
        case .ashtottaramsa: return DivisionalChart(ashtottaramsa: options.ashtottaramsa)
        case .nadiamsa: return DivisionalChart(nadiamsa: options.nadiamsa)
        case .composite: return DivisionalChart(composite: options.composite)
        default: return DivisionalChart(kind: kind)
        }
    }
}
