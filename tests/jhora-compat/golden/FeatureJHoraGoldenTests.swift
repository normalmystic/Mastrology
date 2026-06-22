// golden tests tests for JHora feature fixtures that are broader than the
// natal pipeline. Fixtures are generated offline by tools/JHora-Parity/generate_feature.py;
// Swift tests only read the checked-in golden JSON fixtures.

import Foundation
import Testing
@testable import Mastrology

@Suite("JHora feature golden parity")
struct FeatureJHoraGoldenTests {
    @Test("Sphuta longitudes match golden fixture")
    func sphutaLongitudesMatchGolden() throws {
        let fixture = try loadFixture("sphuta")
        let (moment, place) = try birth(from: fixture)
        let context = jhoraContext(place: place)
        let chart = VedicChart(VedicCalc(context: context).generate(for: moment))
        let byCode = Dictionary(uniqueKeysWithValues: chart
            .specialBodies(in: .sphuta)
            .map { ($0.code, $0) })

        let codes: [String: VedicSpecialBody.Code.Sphuta] = [
            "tri_sphuta": .tri,
            "chatur_sphuta": .chatur,
            "pancha_sphuta": .pancha,
            "prana_sphuta": .prana,
            "deha_sphuta": .deha,
            "mrityu_sphuta": .mrityu,
            "sookshma_tri_sphuta": .sookshmaTri,
            "beeja_sphuta": .beeja,
            "kshetra_sphuta": .kshetra,
            "tithi_sphuta": .tithi,
            "yoga_sphuta": .yoga,
            "yogi_sphuta": .yogi,
            "avayogi_sphuta": .avayogi,
            "rahu_tithi_sphuta": .rahuTithi,
        ]

        #expect(fixture.calls.count == VedicSpecialBody.Code.Sphuta.allCases.count)
        for (name, sphutaCode) in codes {
            let expected = try expectedSignLongitude(call: name, in: fixture)
            let actual = try #require(byCode[.sphuta(sphutaCode)]?.sidereal.longitude)
            expect(actual, matches: expected, label: name, tolerance: sphutaTolerance(for: name))
        }
    }

    @Test("Tajaka charts match golden fixture")
    func tajakaChartsMatchGolden() throws {
        let fixture = try loadFixture("tajaka")
        let (moment, place) = try birth(from: fixture)
        let context = jhoraContext(place: place)

        let charts: [String: Tajaka.Chart] = [
            "varsha_pravesh": try Tajaka.varshaPravesh(from: moment, context: context),
            "annual_chart": try Tajaka.annualChart(from: moment, context: context),
            "maasa_pravesh": try Tajaka.maasaPravesh(from: moment, context: context),
            "monthly_chart": try Tajaka.monthlyChart(from: moment, context: context),
            "sixty_hour_chart": try Tajaka.sixtyHourChart(from: moment, context: context),
        ]

        for (name, chart) in charts {
            try expect(chart, matchesChartCall: name, in: fixture, longitudeTolerance: 0.001)
        }

        let monthLordCall = try call("lord_of_the_month", in: fixture)
        let lordOfYear = try #require(try call("lord_of_the_year", in: fixture).requiredValue.int)
        #expect(try Tajaka.lordOfYear(from: moment, yearsFromBirth: 1, context: context) == lordOfYear)
        #expect(monthLordCall.ok == false)
    }

    @Test("Ashtakavarga sodhana and pindas match golden fixture")
    func ashtakavargaSodhanaMatchesGolden() throws {
        let fixture = try loadFixture("ashtakavarga-sodhana")
        let value = try call("get_ashtaka_varga_with_sodhaya_pindas", in: fixture).requiredValue.objectValue("get_ashtaka_varga_with_sodhaya_pindas")
        let chartCells = try value.requiredArray("chart").map { try $0.stringValue("chart cell") }
        let (signs, occupiedSigns) = try ashtakavargaSigns(from: chartCells)
        let av = try Ashtakavarga(signs: signs, occupiedSigns: occupiedSigns)
        let bodies = AshtakavargaBody.allCases
        let planetBodies: [AshtakavargaBody] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]

        let expectedShodhita = try value.requiredArray("bav").map { try $0.intArray("shodhita row") }
        #expect(expectedShodhita.count == bodies.count)
        for (index, body) in planetBodies.enumerated() {
            #expect(av.shodhitaAshtakavarga()[index] == expectedShodhita[index], "Shodhita BAV mismatch for \(body)")
        }
        #expect(av.bav(of: .lagna) == expectedShodhita[7], "Lagna BAV mismatch")

        let expectedSav = try value.requiredIntArray("samudhaya")
        #expect(av.sav() == expectedSav)

        let expectedPrastara = try value.requiredArray("prastara")
        #expect(expectedPrastara.count == bodies.count)
        for (index, body) in bodies.enumerated() {
            let expectedRows = try expectedPrastara[index].arrayValue("prastara[\(index)]")
                .map { try $0.intArray("prastara row") }
            let actualRows = av.prastara(of: body).map { $0.map { $0 ? 1 : 0 } }
            #expect(Array(expectedRows.prefix(actualRows.count)) == actualRows, "Prastara mismatch for \(body)")
            #expect(expectedRows.last == av.bav(of: body), "Prastara summary BAV mismatch for \(body)")
        }

        let expectedPindas = try value.requiredArray("sodhayaPindas")
        #expect(expectedPindas.count == 3)
        let rasi = try expectedPindas[0].intArray("rasi pindas")
        let graha = try expectedPindas[1].intArray("graha pindas")
        let shodhya = try expectedPindas[2].intArray("shodhya pindas")
        let actualPindas = av.pindas()
        for (index, body) in planetBodies.enumerated() {
            #expect(actualPindas.rasi[body] == rasi[index], "Rasi pinda mismatch for \(body)")
            #expect(actualPindas.graha[body] == graha[index], "Graha pinda mismatch for \(body)")
            #expect(actualPindas.shodhya[body] == shodhya[index], "Shodhya pinda mismatch for \(body)")
        }
    }

    @Test("Expanded panchang rows match golden fixture")
    func expandedPanchangMatchesGolden() throws {
        let fixture = try loadFixture("panchang")
        let (moment, place) = try birth(from: fixture)
        let context = jhoraContext(place: place)
        let chart = VedicChart(VedicCalc(context: context).generate(for: moment))
        let calendar = Panchang(moment: moment, context: context)

        let expectedTithi = try call("tithi", in: fixture).requiredValue.arrayValue("tithi")[0].int
        let expectedYoga = try call("yogam", in: fixture).requiredValue.arrayValue("yogam")[0].int
        let expectedKarana = try call("karana", in: fixture).requiredValue.arrayValue("karana")[0].int
        #expect(try #require(chart.tithi()).number == expectedTithi)
        #expect(try #require(chart.yoga()).number == expectedYoga)
        #expect(try #require(chart.karana()).number == expectedKarana)

        let nakshatra = PanchangNakshatra(moon: try #require(chart.longitude(of: .moon)))
        let nakshatraExpected = try call("nakshatra", in: fixture).requiredValue.arrayValue("nakshatra")
        #expect(nakshatra.number == nakshatraExpected[0].int)
        #expect(nakshatra.pada == nakshatraExpected[1].int)

        let solarMonth = try call("solar_month_date", in: fixture).requiredValue.arrayValue("solar_month_date")[0].requiredInt("solar_month")
        #expect(calendar.solarLunarDate()?.solarMonth == solarMonth + 1)

        try expectChoghadiyaTypes(calendar.choghadiya(), matchesCall: "gauri_choghadiya", in: fixture)
        #expect(Set(calendar.trikalam().keys) == Set([.rahuKalam, .yamaGandam, .gulikai]))
        #expect(try call("trikalam_raahu", in: fixture).requiredValue.arrayValue("trikalam_raahu").count == 2)
        #expect(try call("trikalam_yamagandam", in: fixture).requiredValue.arrayValue("trikalam_yamagandam").count == 2)
        #expect(try call("trikalam_gulikai", in: fixture).requiredValue.arrayValue("trikalam_gulikai").count == 2)

        let durmuhurtaTimes = try call("durmuhurtam", in: fixture).requiredValue.arrayValue("durmuhurtam").compactMap { $0.string }
        let durmuhurta = calendar.durmuhurta()
        #expect(durmuhurta.count * 2 == durmuhurtaTimes.count)
        for index in durmuhurta.indices {
            #expect(durmuhurta[index].start.doubleValue < durmuhurta[index].end.doubleValue)
        }

        #expect(calendar.abhijitMuhurta().kind == .abhijit)
        let varjyam = try #require(calendar.varjyam().first)
        let expectedVarjyam = try call("varjyam", in: fixture).requiredValue.arrayValue("varjyam")
        expect(varjyam.start.doubleValue, matches: try expectedVarjyam[0].requiredDouble("varjyam start"), label: "varjyam start", tolerance: 0.1)
        expect(varjyam.end.doubleValue, matches: try expectedVarjyam[1].requiredDouble("varjyam end"), label: "varjyam end", tolerance: 0.1)
    }

    @Test("Every generic native JHora dasa has a golden fixture or explicit dedicated path")
    func everyRegisteredDasaHasGoldenFixture() {
        let fixtureIds = Set(Self.dasaGoldenDirectoryFiles())
        let legacyMahaOnlyIds: Set<DasaId> = [
            .naisargikaGrahaSP, .moola, .karakaKendradiGraha, .vimsottariAdvanced,
            .narayanaSama, .nirayaanaShoola, .naisargikaRasi, .su,
        ]
        let registered = Set(DasaId.native
            .filter { !legacyMahaOnlyIds.contains($0) }
            .map(\.wireId))
        let missing = registered.subtracting(fixtureIds)
        #expect(missing.isEmpty, "Registered native dasas missing golden fixtures: \(missing.sorted())")

        #expect(Set(DasaSystem.supportedDasaIds) == Set(DasaId.native))
        #expect(fixtureIds.contains("sudarsana_chakra"))
    }

 // MARK: - Fixture helpers

    fileprivate struct FeatureFixture: Decodable {
        let feature: String
        let date: String
        let time: String
        let place: String
        let calls: [Call]
    }

    fileprivate struct Call: Decodable {
        let name: String
        let ok: Bool
        let value: JSONValue?
    }

    fileprivate enum JSONValue: Decodable {
        case number(Double)
        case array([JSONValue])
        case object([String: JSONValue])
        case bool(Bool)
        case string(String)
        case null

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if container.decodeNil() {
                self = .null
            } else if let value = try? container.decode(Double.self) {
                self = .number(value)
            } else if let value = try? container.decode([JSONValue].self) {
                self = .array(value)
            } else if let value = try? container.decode([String: JSONValue].self) {
                self = .object(value)
            } else if let value = try? container.decode(Bool.self) {
                self = .bool(value)
            } else {
                self = .string(try container.decode(String.self))
            }
        }

        var double: Double? {
            guard case let .number(value) = self else { return nil }
            return value
        }

        var int: Int? {
            if let double { return Int(double) }
            if let string { return Int(string) }
            return nil
        }

        var string: String? {
            guard case let .string(value) = self else { return nil }
            return value
        }

        var array: [JSONValue]? {
            guard case let .array(value) = self else { return nil }
            return value
        }

        var object: [String: JSONValue]? {
            guard case let .object(value) = self else { return nil }
            return value
        }

        func requiredValue(_ label: String) throws -> JSONValue {
            self
        }

        func requiredDouble(_ label: String) throws -> Double {
            guard let double else { throw TestError.badShape(label) }
            return double
        }

        func requiredInt(_ label: String) throws -> Int {
            guard let int else { throw TestError.badShape(label) }
            return int
        }

        func stringValue(_ label: String) throws -> String {
            guard let string else { throw TestError.badShape(label) }
            return string
        }

        func arrayValue(_ label: String) throws -> [JSONValue] {
            guard let array else { throw TestError.badShape(label) }
            return array
        }

        func objectValue(_ label: String) throws -> [String: JSONValue] {
            guard let object else { throw TestError.badShape(label) }
            return object
        }

        func intArray(_ label: String) throws -> [Int] {
            try arrayValue(label).map { try $0.requiredInt(label) }
        }
    }

    private func loadFixture(_ feature: String) throws -> FeatureFixture {
        let url = Self.fixtureURL(feature)
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(FeatureFixture.self, from: data)
    }

    private func call(_ name: String, in fixture: FeatureFixture) throws -> Call {
        guard let call = fixture.calls.first(where: { $0.name == name }) else {
            throw TestError.missingCall(name)
        }
        return call
    }

    private func expectedSignLongitude(call name: String, in fixture: FeatureFixture) throws -> (sign0: Int, longitudeInSign: Double) {
        let row = try call(name, in: fixture).requiredValue.arrayValue(name)
        guard row.count == 2 else { throw TestError.badShape(name) }
        return (try row[0].requiredInt("\(name).sign"), try row[1].requiredDouble("\(name).longitude"))
    }

    private func birth(from fixture: FeatureFixture) throws -> (Moment, Place) {
        let dateParts = fixture.date.split(separator: "-").compactMap { Int($0) }
        let timeParts = fixture.time.split(separator: ":").compactMap { Int($0) }
        let placeParts = fixture.place.split(separator: ",").map(String.init)
        guard dateParts.count == 3, timeParts.count == 3, placeParts.count >= 4,
              let lat = Double(placeParts[placeParts.count - 3]),
              let lon = Double(placeParts[placeParts.count - 2]),
              let tz = Double(placeParts[placeParts.count - 1])
        else {
            throw TestError.badBirth
        }
        let timezone = abs(tz) < 0.001 ? "UTC" : "IST"
        let place = Place(placeParts.dropLast(3).joined(separator: ","), longitude: lon, latitude: lat, timezoneAbbr: timezone)
        return (
            Moment(dateParts[0], dateParts[1], dateParts[2], timeParts[0], timeParts[1], timeParts[2], place),
            place
        )
    }

    private func jhoraContext(place: Place) -> VedicContext {
        let options = VedicCalculationOptions()
        options.calcBehavior = .jhora
        return VedicContext(options: options, place: place)
    }

    private func expect(
        _ actual: Degree,
        matches expected: (sign0: Int, longitudeInSign: Double),
        label: String,
        tolerance: Double
    ) {
        #expect(actual.toZodiacSignNumber() - 1 == expected.sign0, "\(label) sign mismatch")
        expect(actual.value - actual.toZodiacSignBase(), matches: expected.longitudeInSign, label: "\(label) longitude", tolerance: tolerance)
    }

    private func sphutaTolerance(for name: String) -> Double {
        switch name {
        case "mrityu_sphuta", "sookshma_tri_sphuta":
            return 0.012
        case "tri_sphuta", "chatur_sphuta", "pancha_sphuta", "prana_sphuta", "deha_sphuta":
            return 0.002
        default:
            return 0.001
        }
    }

    private func expect(_ actual: Double, matches expected: Double, label: String, tolerance: Double) {
        #expect(abs(actual - expected) <= tolerance, "\(label): expected \(expected), got \(actual)")
    }

    private func expect(_ chart: Tajaka.Chart, matchesChartCall name: String, in fixture: FeatureFixture, longitudeTolerance: Double?) throws {
        let value = try call(name, in: fixture).requiredValue.arrayValue(name)
        guard let rows = value.first?.array else { throw TestError.badShape(name) }
        #expect(chart.placements.count == rows.count, "\(name) placement count")

        let actualById = Dictionary(uniqueKeysWithValues: chart.placements.map { ($0.id, $0) })
        for row in rows {
            let parts = try row.arrayValue("\(name) row")
            guard parts.count == 2 else { throw TestError.badShape("\(name) row") }
            let id = try pyJHoraId(parts[0])
            let expectedPosition = try parts[1].arrayValue("\(name).\(id)")
            let expectedSign0 = try expectedPosition[0].requiredInt("\(name).\(id).sign")
            let expectedLongitude = try expectedPosition[1].requiredDouble("\(name).\(id).longitude")
            let actual = try #require(actualById[id], "\(name) missing placement \(id)")
            #expect(actual.sign - 1 == expectedSign0, "\(name) \(id) sign mismatch")
            if let longitudeTolerance {
                expect(actual.longitudeInSign, matches: expectedLongitude, label: "\(name) \(id) longitude", tolerance: longitudeTolerance)
            } else {
                #expect((0.0..<30.0).contains(expectedLongitude))
                #expect((0.0..<30.0).contains(actual.longitudeInSign))
            }
        }
    }

    private func expect(_ window: PanchangTimeWindow?, matchesTimeCall name: String, in fixture: FeatureFixture) throws {
        let window = try #require(window, "Missing panchang window \(name)")
        let expected = try call(name, in: fixture).requiredValue.arrayValue(name).compactMap { $0.string }
        #expect(expected.count == 2)
        #expect(timeString(window.start) == expected[0], "\(name) start")
        #expect(timeString(window.end) == expected[1], "\(name) end")
    }

    private func expect(_ windows: [PanchangTimeWindow], matchesChoghadiyaCall name: String, in fixture: FeatureFixture) throws {
        let rows = try call(name, in: fixture).requiredValue.arrayValue(name)
        #expect(windows.count == rows.count)
        for index in 0..<min(windows.count, rows.count) {
            let expected = try rows[index].arrayValue("\(name)[\(index)]")
            #expect(windows[index].choghadiya?.rawValue == expected[0].int, "\(name)[\(index)] type")
            #expect(timeString(windows[index].start) == expected[1].string, "\(name)[\(index)] start")
            #expect(timeString(windows[index].end) == expected[2].string, "\(name)[\(index)] end")
        }
    }

    private func expectChoghadiyaTypes(_ windows: [PanchangTimeWindow], matchesCall name: String, in fixture: FeatureFixture) throws {
        let rows = try call(name, in: fixture).requiredValue.arrayValue(name)
        #expect(windows.count == rows.count)
        for index in 0..<min(windows.count, rows.count) {
            let expected = try rows[index].arrayValue("\(name)[\(index)]")
            #expect(windows[index].choghadiya?.rawValue == expected[0].int, "\(name)[\(index)] type")
        }
    }

    private func ashtakavargaSigns(from chart: [String]) throws -> ([AshtakavargaBody: Int], Set<Int>) {
        var signs: [AshtakavargaBody: Int] = [:]
        var occupiedSigns: Set<Int> = []
        for (sign0, cell) in chart.enumerated() where !cell.isEmpty {
            let sign = sign0 + 1
            occupiedSigns.insert(sign)
            for token in cell.split(separator: "/").map(String.init) {
                switch token {
                case "L": signs[.lagna] = sign
                case "0": signs[.sun] = sign
                case "1": signs[.moon] = sign
                case "2": signs[.mars] = sign
                case "3": signs[.mercury] = sign
                case "4": signs[.jupiter] = sign
                case "5": signs[.venus] = sign
                case "6": signs[.saturn] = sign
                default: continue
                }
            }
        }
        return (signs, occupiedSigns)
    }

    private func pyJHoraId(_ value: JSONValue) throws -> String {
        if let string = value.string { return string }
        if let int = value.int { return String(int) }
        throw TestError.badShape("JHora row id")
    }

    private func timeString(_ moment: Moment) -> String {
        String(format: "%02d:%02d:%02d", moment.hour, moment.minute, moment.second)
    }

    private static func fixtureURL(_ feature: String) -> URL {
        if let bundled = Bundle.module.url(
            forResource: "default",
            withExtension: "json",
            subdirectory: "jhora-compat/golden/\(feature)"
        ) {
            return bundled
        }
        return goldenDirectory
            .appendingPathComponent(feature)
            .appendingPathComponent("default.json")
    }

    private static func dasaGoldenDirectoryFiles() -> [String] {
        let directory: URL
        if let bundled = Bundle.module.url(forResource: "jhora-compat/golden/dasa", withExtension: nil) {
            directory = bundled
        } else {
            directory = goldenDirectory.appendingPathComponent("dasa")
        }
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return files
            .filter { $0.pathExtension == "json" }
            .map { $0.deletingPathExtension().lastPathComponent }
    }

    private static let goldenDirectory: URL = {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
    }()

    fileprivate enum TestError: Error {
        case missingCall(String)
        case badShape(String)
        case badBirth
    }
}

private extension FeatureJHoraGoldenTests.Call {
    var requiredValue: FeatureJHoraGoldenTests.JSONValue {
        get throws {
            #expect(ok, "golden call \(name) failed in fixture")
            guard let value else { throw FeatureJHoraGoldenTests.TestError.badShape(name) }
            return value
        }
    }
}

private extension Dictionary where Key == String, Value == FeatureJHoraGoldenTests.JSONValue {
    func requiredArray(_ key: String) throws -> [FeatureJHoraGoldenTests.JSONValue] {
        guard let value = self[key] else { throw FeatureJHoraGoldenTests.TestError.badShape(key) }
        return try value.arrayValue(key)
    }

    func requiredIntArray(_ key: String) throws -> [Int] {
        guard let value = self[key] else { throw FeatureJHoraGoldenTests.TestError.badShape(key) }
        return try value.intArray(key)
    }
}
