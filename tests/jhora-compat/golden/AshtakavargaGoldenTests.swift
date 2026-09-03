// GOLDEN values from JHora: tests/pvr_tests.py::_ashtaka_varga_tests
// (book charts 6, 7, 12 from PVR Rao's "Vedic Astrology – An Integrated Approach")
//
// Independent cross-validation of the Ashtakavarga: JHora computes the
// same BAV/SAV from an unrelated implementation, so agreement here proves the
// bindu tables and reckoning — not just alignment with the reference source.
//
// JHora chart format: index = house (0 = Aries … 11 = Pisces); value lists the
// planets there (0=Sun 1=Moon 2=Mars 3=Mercury 4=Jupiter 5=Venus 6=Saturn,
// 7=Rahu 8=Ketu, L=Lagna). Nodes do not take part in ashtakavarga.

import Testing
@testable import Mastrology

@Suite("Ashtakavarga — JHora book golden values")
struct AshtakavargaGoldenTests {

 /// Builds the sign map (1 = Aries) from a JHora chart string array.
    private func signs(_ chart: [String]) -> [AshtakavargaBody: Int] {
        let bodyByCode: [String: AshtakavargaBody] = [
            "0": .sun, "1": .moon, "2": .mars, "3": .mercury,
            "4": .jupiter, "5": .venus, "6": .saturn, "L": .lagna,
        ]
        var result: [AshtakavargaBody: Int] = [:]
        for (house, occupants) in chart.enumerated() where !occupants.isEmpty {
            for code in occupants.split(separator: "/") {
                if let body = bodyByCode[String(code)] {
                    result[body] = house + 1
                }
            }
        }
        return result
    }

    private func bav(_ chart: [String], _ body: AshtakavargaBody) throws -> [Int] {
        try Ashtakavarga(signs: signs(chart)).bav(of: body).asArray
    }

    private func sav(_ chart: [String]) throws -> [Int] {
        try Ashtakavarga(signs: signs(chart)).sav().asArray
    }

 // chart_6 = ['8/5','','2/0/3','','6/4','L','7','','','','','1']
    private let chart6 = ["8/5", "", "2/0/3", "", "6/4", "L", "7", "", "", "", "", "1"]
 // chart_7 = ['6/1/7','','','','','','8/4','L','3/2','0','5','']
    private let chart7 = ["6/1/7", "", "", "", "", "", "8/4", "L", "3/2", "0", "5", ""]
 // chart_12 = ['8','5','','','','L','7','2/4','0/3','1','','6']
    private let chart12 = ["8", "5", "", "", "", "L", "7", "2/4", "0/3", "1", "", "6"]

    @Test("Chart 6 — BAV of all eight bodies (Exercise 19)")
    func chart6BAV() throws {
        let expected: [AshtakavargaBody: [Int]] = [
            .sun:     [5, 3, 5, 3, 4, 4, 2, 3, 5, 4, 5, 5],
            .moon:    [3, 2, 5, 3, 6, 3, 4, 5, 5, 5, 3, 5],
            .mars:    [4, 3, 4, 3, 4, 3, 2, 5, 1, 3, 3, 4],
            .mercury: [7, 4, 7, 4, 4, 3, 4, 4, 4, 3, 6, 4],
            .jupiter: [4, 3, 5, 6, 3, 7, 4, 3, 5, 6, 5, 5],
            .venus:   [8, 7, 4, 3, 3, 2, 4, 6, 4, 4, 4, 3],
            .saturn:  [3, 3, 4, 3, 2, 3, 2, 3, 4, 5, 3, 4],
            .lagna:   [5, 5, 6, 3, 6, 3, 1, 7, 3, 4, 3, 3],
        ]
        for (body, row) in expected {
            #expect(try bav(chart6, body) == row, "BAV mismatch for \(body)")
        }
    }

    @Test("Chart 6 — SAV (Exercise 20)")
    func chart6SAV() throws {
        #expect(try sav(chart6) == [34, 25, 34, 25, 26, 25, 22, 29, 28, 30, 29, 30])
    }

    @Test("Chart 7 — BAV of the seven planets (Exercise 22)")
    func chart7BAV() throws {
        let expected: [AshtakavargaBody: [Int]] = [
            .sun:     [4, 2, 3, 4, 6, 5, 5, 3, 2, 6, 6, 2],
            .moon:    [6, 3, 5, 3, 5, 5, 6, 3, 3, 4, 4, 2],
            .mars:    [3, 2, 3, 4, 2, 5, 4, 3, 3, 4, 3, 3],
            .mercury: [4, 6, 4, 3, 4, 7, 4, 5, 6, 3, 5, 3],
            .jupiter: [4, 4, 3, 5, 6, 5, 6, 4, 6, 4, 3, 6],
            .venus:   [3, 5, 5, 4, 6, 2, 3, 6, 5, 2, 7, 4],
            .saturn:  [3, 2, 2, 3, 5, 6, 3, 4, 1, 3, 6, 1],
        ]
        for (body, row) in expected {
            #expect(try bav(chart7, body) == row, "BAV mismatch for \(body)")
        }
    }

    @Test("Chart 7 — SAV (Exercise 22)")
    func chart7SAV() throws {
        #expect(try sav(chart7) == [27, 24, 25, 26, 34, 35, 31, 28, 26, 26, 34, 21])
    }

    @Test("Chart 12 — SAV (Exercise 21)")
    func chart12SAV() throws {
        #expect(try sav(chart12) == [24, 25, 31, 28, 27, 39, 33, 29, 26, 22, 28, 25])
    }
}
