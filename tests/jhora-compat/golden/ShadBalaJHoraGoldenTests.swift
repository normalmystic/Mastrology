// golden tests tests: native DetailedShadBala vs canonical JHora strength.py.

import Foundation
import Testing
@testable import Mastrology

@Suite("JHora ShadBala golden parity")
struct ShadBalaJHoraGoldenTests {
    private struct Fixture: Decodable {
        let date: String
        let time: String
        let place: String
        let calls: [Call]

        struct Call: Decodable {
            let name: String
            let ok: Bool
            let value: JSONValue
        }
    }

    private enum JSONValue: Decodable {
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

        var array: [JSONValue]? {
            guard case let .array(value) = self else { return nil }
            return value
        }

        var object: [String: JSONValue]? {
            guard case let .object(value) = self else { return nil }
            return value
        }
    }

    @Test("House cusp modes match golden")
    func houseCuspModesMatchGolden() throws {
        let fixture = try loadFixture()
        let chart = try chart(from: fixture)
        try expect(chart.bhaavaMadhya(.placidus).asDoubleArray, matchesArrayCall: "bhaava_madhya_kp", in: fixture, tolerance: 0.001)
        try expect(chart.bhaavaMadhya(.sripathi).asDoubleArray, matchesArrayCall: "bhaava_madhya_sripathi", in: fixture, tolerance: 0.001)
    }

    @Test("Aspect relationship tables match golden")
    func aspectRelationshipTablesMatchGolden() throws {
        let fixture = try loadFixture()
        let chart = try chart(from: fixture)
        try expect(chart.planetAspectRelationshipTable().asMatrix, matchesMatrixCall: "planet_aspect_relationship_table", in: fixture, tolerance: 0.011)
        try expect(chart.planetAspectRelationshipTablePVR().asIntMatrix.map { $0.map(Double.init) }, matchesMatrixCall: "planet_aspect_relationship_table_pvr", in: fixture, tolerance: 0.0)
    }

    @Test("ShadBala component rows match golden")
    func shadBalaRowsMatchGolden() throws {
        let fixture = try loadFixture()
        let chart = try chart(from: fixture)
        try expect(chart.shadBala().asMatrix, matchesMatrixCall: "shad_bala", in: fixture, tolerance: 0.5)
    }

    @Test("ShadBala extra calls match golden")
    func extraCallsMatchGolden() throws {
        let fixture = try loadFixture()
        let chart = try chart(from: fixture)
        try expect(chart.bhavaBala().asMatrix, matchesMatrixCall: "bhava_bala", in: fixture, tolerance: 0.5)
        try expect(chart.bhavaDrishtiBala().asDoubleArray, matchesArrayCall: "bhava_drishti_bala", in: fixture, tolerance: 0.5)
        try expect(chart.panchaVargeeyaBala().asObject, matchesObjectCall: "pancha_vargeeya_bala", in: fixture, tolerance: 0.01)
        try expect(chart.dwadhasaVargeeyaBala().asObject.mapValues(Double.init), matchesObjectCall: "dwadhasa_vargeeya_bala", in: fixture, tolerance: 0.0)
        try expect(chart.harshaBala().asObject, matchesObjectCall: "harsha_bala", in: fixture, tolerance: 0.0)
    }

    private func loadFixture() throws -> Fixture {
        let url = Self.fixtureURL()
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(Fixture.self, from: data)
    }

    private func chart(from fixture: Fixture) throws -> VedicChart {
        let (moment, place) = try birth(from: fixture)
        let options = VedicCalculationOptions()
        options.calcBehavior = .jhora
        let context = VedicContext(options: options, place: place)
        return VedicChart(VedicCalc(context: context).generate(for: moment))
    }

    private func call(_ name: String, in fixture: Fixture) throws -> JSONValue {
        guard let call = fixture.calls.first(where: { $0.name == name }) else {
            throw TestError.missingCall(name)
        }
        #expect(call.ok, "golden call \(name) failed in fixture")
        return call.value
    }

    private func expect(_ actual: [Double], matchesArrayCall name: String, in fixture: Fixture, tolerance: Double) throws {
        guard let expected = try call(name, in: fixture).array?.compactMap(\.double) else {
            throw TestError.badShape(name)
        }
        #expect(actual.count == expected.count, "\(name) count mismatch")
        for index in 0..<min(actual.count, expected.count) {
            #expect(abs(actual[index] - expected[index]) <= tolerance, "\(name)[\(index)] expected \(expected[index]), got \(actual[index])")
        }
    }

    private func expect(_ actual: [[Double]], matchesMatrixCall name: String, in fixture: Fixture, tolerance: Double) throws {
        guard let expectedRows = try call(name, in: fixture).array else {
            throw TestError.badShape(name)
        }
        #expect(actual.count == expectedRows.count, "\(name) row count mismatch")
        for row in 0..<min(actual.count, expectedRows.count) {
            guard let expected = expectedRows[row].array?.compactMap(\.double) else {
                throw TestError.badShape("\(name)[\(row)]")
            }
            #expect(actual[row].count == expected.count, "\(name)[\(row)] count mismatch")
            for column in 0..<min(actual[row].count, expected.count) {
                #expect(abs(actual[row][column] - expected[column]) <= tolerance, "\(name)[\(row)][\(column)] expected \(expected[column]), got \(actual[row][column])")
            }
        }
    }

    private func expect(_ actual: [Int: Double], matchesObjectCall name: String, in fixture: Fixture, tolerance: Double) throws {
        guard let expected = try call(name, in: fixture).object else {
            throw TestError.badShape(name)
        }
        for (key, value) in actual {
            guard let expectedValue = expected[String(key)]?.double else {
                throw TestError.badShape("\(name).\(key)")
            }
            #expect(abs(value - expectedValue) <= tolerance, "\(name).\(key) expected \(expectedValue), got \(value)")
        }
    }

    private func birth(from fixture: Fixture) throws -> (Moment, Place) {
        let dateParts = fixture.date.split(separator: "-").compactMap { Int($0) }
        let timeParts = fixture.time.split(separator: ":").compactMap { Int($0) }
        let placeParts = fixture.place.split(separator: ",").map(String.init)
        guard dateParts.count == 3, timeParts.count == 3, placeParts.count >= 4,
              let lat = Double(placeParts[placeParts.count - 3]),
              let lon = Double(placeParts[placeParts.count - 2])
        else {
            throw TestError.badBirth
        }
        let place = Place(placeParts.dropLast(3).joined(separator: ","), longitude: lon, latitude: lat)
        return (
            Moment(dateParts[0], dateParts[1], dateParts[2], timeParts[0], timeParts[1], timeParts[2], place),
            place
        )
    }

    private static func fixtureURL() -> URL {
        if let bundled = Bundle.module.url(
            forResource: "default",
            withExtension: "json",
            subdirectory: "jhora-compat/golden/shadbala"
        ) {
            return bundled
        }
        return goldenDirectory.appendingPathComponent("default.json")
    }

    private static let goldenDirectory: URL = {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("shadbala")
    }()

    private enum TestError: Error {
        case missingCall(String)
        case badShape(String)
        case badBirth
    }
}
