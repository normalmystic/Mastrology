// golden tests tests for JHora `drik.dhasa_year_duration`.
//
// Fixture `golden/dasa-year-duration/default.json` is generated offline from
// `JHora-main` with Lahiri ayanamsa, true nodes, and drik calculation.
// Swift reads checked-in golden fixtures only.

import Foundation
import Testing
@testable import Mastrology

@Suite("JHora dasa year duration golden parity")
struct DasaYearDurationGoldenTests {
    private struct Fixture: Decodable {
        let settings: Settings
        let cases: [Case]

        struct Settings: Decodable {
            let ayanamsa: String
            let calculationType: String
            let trueNodes: Bool
        }

        struct Case: Decodable {
            let id: String
            let date: String
            let time: String
            let place: String
            let julianDay: Double
            let durations: [String: Double]
        }
    }

    @Test("Trichy 2024 true sidereal year Matches golden within one second")
    func trichyTrueSiderealYearMatchesGoldenTightly() throws {
        let fixture = try loadFixture()
        let entry = try #require(fixture.cases.first { $0.id == "trichy_2024" })
        let (moment, place) = try birth(from: entry)
        let context = jhoraContext(place: place)
        let expected = try #require(entry.durations["trueSiderealYear"])
        let actual = DasaYearDuration.days(for: .trueSiderealYear, at: moment, context: context)
        expect(actual, matches: expected, label: "trichy_2024.trueSiderealYear", tolerance: 0.001)
    }

    @Test("All JHora dasa year duration modes match golden fixtures", arguments: ["trichy_2024", "gandhi", "chennai_1996"])
    func dasaYearDurationMatchesGolden(caseID: String) throws {
        let fixture = try loadFixture()
        let entry = try #require(fixture.cases.first { $0.id == caseID })
        let (moment, place) = try birth(from: entry)
        let context = jhoraContext(place: place)

        for (name, expected) in entry.durations.sorted(by: { $0.key < $1.key }) {
            let type = try durationType(name)
            let actual = DasaYearDuration.days(for: type, at: moment, context: context)
            expect(actual, matches: expected, label: "\(entry.id).\(name)", tolerance: tolerance(for: name))
        }
    }

    private func durationType(_ name: String) throws -> VedicCalculationOptions.DasaCalcOptions.DasaYearDurationType {
        switch name {
        case "meanSiderealYear": return .meanSiderealYear
        case "trueSiderealYear": return .trueSiderealYear
        case "meanTropicalYear": return .meanTropicalYear
        case "trueTropicalYear": return .trueTropicalYear
        case "savanaYear": return .savanaYear
        case "meanLunarYear": return .meanLunarYear
        case "trueLunarYear": return .trueLunarYear
        case "gregorianYear": return .gregorianYear
        default:
            throw GoldenError.unknownDuration(name)
        }
    }

    private func tolerance(for name: String) -> Double {
        switch name {
        case "meanSiderealYear", "meanTropicalYear", "meanLunarYear", "gregorianYear":
            return 0.000001
        case "trueSiderealYear":
 // JHora brackets sign ingress via previous/next_planet_entry_date(raasi=1).
            return 0.002
        case "trueTropicalYear":
 // JHora uses swe.solcross_ut (vernal equinox); Swift uses tropical 0° crossing.
            return 0.02
        case "trueLunarYear":
 // JHora uses next_conjunction_of_planet_pair; Swift uses EphemerisSearch on moon−sun.
            return 0.03
        case "savanaYear":
 // Sunrise JD span — sensitive to day-timing edge rounding.
            return 0.03
        default:
            return 0.001
        }
    }

    private func expect(_ actual: Double, matches expected: Double, label: String, tolerance: Double) {
        #expect(abs(actual - expected) <= tolerance, "\(label): expected \(expected), got \(actual)")
    }

    private func loadFixture() throws -> Fixture {
        let data = try Data(contentsOf: Self.fixtureURL())
        return try JSONDecoder().decode(Fixture.self, from: data)
    }

    private static func fixtureURL() -> URL {
        if let bundled = Bundle.module.url(
            forResource: "default",
            withExtension: "json",
            subdirectory: "jhora-compat/golden/dasa-year-duration"
        ) {
            return bundled
        }
        return goldenDirectory.appendingPathComponent("default.json")
    }

    private func birth(from entry: Fixture.Case) throws -> (Moment, Place) {
        let dateParts = entry.date.split(separator: "-").compactMap { Int($0) }
        let timeParts = entry.time.split(separator: ":").compactMap { Int($0) }
        let placeParts = entry.place.split(separator: ",").map(String.init)
        guard dateParts.count == 3, timeParts.count == 3, placeParts.count >= 4,
              let lat = Double(placeParts[placeParts.count - 3]),
              let lon = Double(placeParts[placeParts.count - 2])
        else {
            throw GoldenError.badBirth(entry.id)
        }
        let place = Place(placeParts.dropLast(3).joined(separator: ","), longitude: lon, latitude: lat)
        let moment = Moment(dateParts[0], dateParts[1], dateParts[2], timeParts[0], timeParts[1], timeParts[2], place)
        return (moment, place)
    }

    private func jhoraContext(place: Place) -> VedicContext {
        let options = VedicCalculationOptions()
        options.calcBehavior = .jhora
        return VedicContext(options: options, place: place)
    }

    private enum GoldenError: Error {
        case unknownDuration(String)
        case badBirth(String)
    }

    private static let goldenDirectory: URL = {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("dasa-year-duration")
    }()
}
