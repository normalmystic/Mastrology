// Validation for Batch 4 (Ashtakavarga). The bindu tables have canonical row
// totals (per-planet BAV) and the SAV must total 337, which pins the transcribed
// tables precisely without needing a full chart.

import Testing
@testable import Mastrology

@Suite("Ashtakavarga — bindu tables and totals")
struct AshtakavargaTests {

 /// A chart where every body sits in Aries (sign 1) makes each BAV total land
 /// transparently and lets us check classical per-planet totals.
    private func allInAries() throws -> Ashtakavarga {
        var signs: [AshtakavargaBody: Int] = [:]
        for body in AshtakavargaBody.allCases { signs[body] = 1 }
        return try Ashtakavarga(signs: signs)
    }

    @Test("Each planet's BAV sums to its classical total")
    func bavTotals() throws {
        let av = try allInAries()
        let expected = AshtakavargaTables.classicalBavTotals
        for (body, total) in expected {
            #expect(av.bav(of: body).reduce(0, +) == total, "BAV total for \(body)")
        }
    }

    @Test("SAV totals 337 regardless of placement")
    func savTotal() throws {
 // Use a spread-out placement to exercise the modular sign arithmetic.
        var signs: [AshtakavargaBody: Int] = [:]
        for (i, body) in AshtakavargaBody.allCases.enumerated() { signs[body] = (i * 5) % 12 + 1 }
        let av = try Ashtakavarga(signs: signs)
        #expect(av.sav().reduce(0, +) == 337)
    }

    @Test("Rao SAV redistributes the same 337 total from the lagna")
    func savRaoTotal() throws {
        var signs: [AshtakavargaBody: Int] = [:]
        for (i, body) in AshtakavargaBody.allCases.enumerated() { signs[body] = (i * 7) % 12 + 1 }
        let av = try Ashtakavarga(signs: signs)
 // savRao loops all 8 bodies (incl. lagna), so its grand total is SAV+lagnaBAV.
        let savRaoTotal = av.savRao().reduce(0, +)
        let lagnaTotal = av.bav(of: .lagna).reduce(0, +)
        #expect(savRaoTotal == 337 + lagnaTotal)
    }

    @Test("bindus(from:reckonedBy:) follows the table offsets")
    func binduOffsets() throws {
 // Moon in Aries (1); Sun's contribution to the Moon uses Sun-table row[Moon] = [3,6,10,11].
        var signs: [AshtakavargaBody: Int] = [:]
        for body in AshtakavargaBody.allCases { signs[body] = 1 }
        let av = try Ashtakavarga(signs: signs)
 // From Aries, offsets [3,6,10,11] → signs [3,6,10,11].
        #expect(av.bindus(from: .sun, reckonedBy: .moon) == [3, 6, 10, 11])
    }

    @Test("Display row matches the computed 12-sign SAV")
    func displayRowMatchesComputedValues() throws {
        let av = try allInAries()
        let row = av.savDisplayRow()
        let sav = av.sav()
        #expect(row.signs == sav.asArray)
    }

    @Test("Sodhana pipeline returns seven reduced BAV rows and pindas")
    func sodhanaAndPindas() throws {
        var signs: [AshtakavargaBody: Int] = [:]
        for (i, body) in AshtakavargaBody.allCases.enumerated() {
            signs[body] = (i * 5) % 12 + 1
        }
        let av = try Ashtakavarga(signs: signs, occupiedSigns: Set(signs.values))
        let bavRows = av.bavRows()
        let trikona = av.trikonaSodhana()
        let shodhita = av.shodhitaAshtakavarga()
        let pindas = av.pindas()

        #expect(bavRows.count == 7)
        #expect(trikona.count == 7)
        #expect(shodhita.count == 7)
        #expect(shodhita.allSatisfy { $0.count == 12 })
        for planet in 0..<7 {
            #expect(shodhita[planet].reduce(0, +) <= bavRows[planet].reduce(0, +))
        }
        #expect(pindas.rasi.count == 7)
        #expect(pindas.graha.count == 7)
        #expect(pindas.shodhya.count == 7)
        #expect(pindas.shodhya[.sun] == (pindas.rasi[.sun] ?? 0) + (pindas.graha[.sun] ?? 0))
    }

    @Test("VedicChart surfaces Ashtakavarga pindas")
    func chartPindasFacade() throws {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let pindas = try chart.ashtakavargaPindas()

        #expect(pindas.rasi.count == 7)
        #expect(pindas.shodhya[.jupiter].map { $0 > 0 } ?? false)
    }

    @Test("Initializer rejects incomplete sign maps")
    func rejectsMissingSigns() {
        var signs: [AshtakavargaBody: Int] = [:]
        for body in AshtakavargaBody.allCases where body != .lagna { signs[body] = 1 }

        do {
            _ = try Ashtakavarga(signs: signs)
            Issue.record("Expected missing lagna sign to throw")
        } catch Ashtakavarga.ValidationError.missingSigns(let missing) {
            #expect(missing == [.lagna])
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test("Initializer rejects out-of-range signs")
    func rejectsInvalidSigns() {
        var signs: [AshtakavargaBody: Int] = [:]
        for body in AshtakavargaBody.allCases { signs[body] = 1 }
        signs[.moon] = 13

        do {
            _ = try Ashtakavarga(signs: signs)
            Issue.record("Expected invalid Moon sign to throw")
        } catch Ashtakavarga.ValidationError.invalidSign(let body, let sign) {
            #expect(body == .moon)
            #expect(sign == 13)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }
}
