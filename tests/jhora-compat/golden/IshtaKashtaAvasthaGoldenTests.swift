//
// IshtaKashtaAvasthaGoldenTests.swift
// Mastrology
//
// Golden tests for Ishta/Kashta Phala and Graha Avasthas against the
// JHora Gandhi fixture (tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json).
//
// The Gandhi fixture is a full JHora chart export that includes:
//   • shadbala.<Planet>.ishta_phala / kashta_phala  (JHora geometric-mean variant)
//   • avasthas.<Planet>.age / alertness / mood / activity
//
// These tests verify that Mastrology's JHora-compatible Ishta/Kashta and
// Avastha computations match the fixture within reasonable tolerances.
// Divergences are documented inline.
//

import Foundation
import Testing
@testable import Mastrology

@Suite("Ishta/Kashta Phala and Avasthas golden parity (Gandhi fixture)")
struct IshtaKashtaAvasthaGoldenTests {

    // MARK: - Fixture model

    private struct Fixture: Decodable {
        let birth: Birth
        let shadbala: [String: ShadBalaEntry]
        let avasthas: [String: AvasthaEntry]

        struct Birth: Decodable {
            let date: String
            let time: String
            let place: String
            let timezone: String
        }

        struct ShadBalaEntry: Decodable {
            let ishta_phala: Double
            let kashta_phala: Double
        }

        struct AvasthaEntry: Decodable {
            let age: String
            let alertness: String
            let mood: String
            let activity: String
        }
    }

    // MARK: - Tests

    @Test("JHora Ishta/Kashta Phala matches Gandhi fixture")
    func ishtaKashtaPhalaMatchesGandhi() throws {
        let fixture = try loadFixture()
        let chart = try gandhiChart(from: fixture)
        let results = chart.ishtaKashtaPhalaJHora()

        let planetOrder = ["Sun", "Moon", "Mars", "Mercury", "Jupiter", "Venus", "Saturn"]
        #expect(results.count == planetOrder.count, "Ishta/Kashta count mismatch")

        for (index, name) in planetOrder.enumerated() {
            guard let expected = fixture.shadbala[name] else {
                throw TestError.missingPlanet(name)
            }
            let actual = results[index]
            #expect(abs(actual.ishta - expected.ishta_phala) <= 0.05,
                    "\(name) ishta expected \(expected.ishta_phala), got \(actual.ishta)")
            #expect(abs(actual.kashta - expected.kashta_phala) <= 0.05,
                    "\(name) kashta expected \(expected.kashta_phala), got \(actual.kashta)")
        }
    }

    @Test("Baladi (Age) Avastha matches Gandhi fixture")
    func baladiAvasthaMatchesGandhi() throws {
        let fixture = try loadFixture()
        let chart = try gandhiChart(from: fixture)
        let avasthas = chart.grahaAvasthas()

        for (name, expected) in fixture.avasthas {
            guard let graha = planetNamed(name),
                  let result = avasthas[graha]
            else { throw TestError.missingPlanet(name) }

            // Extract the state name before the parenthetical gloss.
            let expectedState = expected.age.split(separator: " ").first.map(String.init) ?? expected.age
            #expect(result.age.rawValue == expectedState,
                    "\(name) age expected \(expectedState), got \(result.age.rawValue)")
        }
    }

    @Test("Jagradadi (Alertness) Avastha matches Gandhi fixture")
    func jagradadiAvasthaMatchesGandhi() throws {
        let fixture = try loadFixture()
        let chart = try gandhiChart(from: fixture)
        let avasthas = chart.grahaAvasthas()

        for (name, expected) in fixture.avasthas {
            guard let graha = planetNamed(name),
                  let result = avasthas[graha]
            else { throw TestError.missingPlanet(name) }

            let expectedState = expected.alertness.split(separator: " ").first.map(String.init) ?? expected.alertness
            #expect(result.alertness.rawValue == expectedState,
                    "\(name) alertness expected \(expectedState), got \(result.alertness.rawValue)")
        }
    }

    @Test("Deeptadi (Mood) Avastha matches Gandhi fixture")
    func deeptadiAvasthaMatchesGandhi() throws {
        let fixture = try loadFixture()
        let chart = try gandhiChart(from: fixture)
        let avasthas = chart.grahaAvasthas()

        // The fixture mood field is a compound string mixing Deeptadi and
        // Lajjitadi states, e.g. "Deena (sad), Khala (mischievous)" or
        // "Mudita (delighted), Khala (mischievous)".  The Deeptadi state
        // may appear at any position, so we check that it appears somewhere
        // in the mood string.
        let deeptadiStates = Set(DeeptadiAvastha.allCases.map(\.rawValue))

        for (name, expected) in fixture.avasthas {
            guard let graha = planetNamed(name),
                  let result = avasthas[graha]
            else { throw TestError.missingPlanet(name) }

            // Extract all state names (before parenthetical gloss) from the mood string.
            let statesInFixture = expected.mood.split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .map { $0.split(separator: " ").first.map(String.init) ?? $0 }

            // The Deeptadi state must be among the states listed in the fixture.
            let deeptadiInFixture = statesInFixture.filter { deeptadiStates.contains($0) }
            #expect(!deeptadiInFixture.isEmpty,
                    "\(name) no Deeptadi state found in fixture mood: \(expected.mood)")
            #expect(deeptadiInFixture.contains(result.deeptadi.rawValue),
                    "\(name) deeptadi expected one of \(deeptadiInFixture), got \(result.deeptadi.rawValue)")
        }
    }

    @Test("Sayanadi (Activity) Avastha matches Gandhi fixture")
    func sayanadiAvasthaMatchesGandhi() throws {
        let fixture = try loadFixture()
        let chart = try gandhiChart(from: fixture)
        let avasthas = chart.grahaAvasthas()

        for (name, expected) in fixture.avasthas {
            guard let graha = planetNamed(name),
                  let result = avasthas[graha]
            else { throw TestError.missingPlanet(name) }

            let expectedState = expected.activity.split(separator: " ").first.map(String.init) ?? expected.activity
            #expect(result.activity.rawValue == expectedState,
                    "\(name) activity expected \(expectedState), got \(result.activity.rawValue)")
        }
    }

    // MARK: - Fixture loading

    private func loadFixture() throws -> Fixture {
        let url = Self.fixtureURL()
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(Fixture.self, from: data)
    }

    private func gandhiChart(from fixture: Fixture) throws -> VedicChart {
        let (moment, place) = try birth(from: fixture)
        let options = VedicCalculationOptions()
        options.calcBehavior = .jhora
        let context = VedicContext(options: options, place: place)
        return VedicChart(VedicCalc(context: context).generate(for: moment))
    }

    private func birth(from fixture: Fixture) throws -> (Moment, Place) {
        // Date: "October 2, 1869" — parse month name.
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "MMMM d, yyyy"
        guard let date = dateFormatter.date(from: fixture.birth.date) else {
            throw TestError.badBirth
        }
        let calendar = Calendar(identifier: .gregorian)
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = comps.year, let month = comps.month, let day = comps.day else {
            throw TestError.badBirth
        }

        // Time: "7:20:00"
        let timeParts = fixture.birth.time.split(separator: ":").compactMap { Int($0) }
        guard timeParts.count == 3 else { throw TestError.badBirth }

        // Place: "69 E 49' 00\", 21 N 37' 00\""
        // Parse longitude and latitude from DMS strings.
        let (lon, lat) = try parseDMSPlace(fixture.birth.place)

        // Timezone: "4:39:16 (East of GMT)" → 4.6544 hours
        let tzHours = parseTimezone(fixture.birth.timezone)

        let place = Place("Porbandar", longitude: lon, latitude: lat, timezoneOffsetHours: tzHours)
        return (
            Moment(year, month, day, timeParts[0], timeParts[1], timeParts[2], place),
            place
        )
    }

    /// Parse "69 E 49' 00\", 21 N 37' 00\"" → (longitude=69.8167, latitude=21.6167)
    private func parseDMSPlace(_ place: String) throws -> (Double, Double) {
        // Split on comma to separate longitude and latitude parts.
        let parts = place.split(separator: ",")
        guard parts.count >= 2 else { throw TestError.badBirth }
        let lon = try parseDMS(String(parts[0]))
        let lat = try parseDMS(String(parts[1]))
        return (lon, lat)
    }

    /// Parse a single DMS coordinate like "69 E 49' 00\"" or "21 N 37' 00\"".
    /// Format: <degrees> <direction> <minutes>' <seconds>\"
    private func parseDMS(_ s: String) throws -> Double {
        let cleaned = s
            .replacingOccurrences(of: "'", with: " ")
            .replacingOccurrences(of: "\"", with: " ")
            .replacingOccurrences(of: "°", with: " ")
        let tokens = cleaned.split { $0.isWhitespace || $0 == "," }.map(String.init)
        // Expect: ["69", "E", "49", "00"] or similar
        guard tokens.count >= 4,
              let deg = Double(tokens[0]),
              let min = Double(tokens[2]),
              let sec = Double(tokens[3])
        else { throw TestError.badBirth }
        let direction = tokens[1].uppercased()
        var value = deg + min / 60.0 + sec / 3600.0
        if direction == "W" || direction == "S" { value = -value }
        return value
    }

    /// Parse "4:39:16 (East of GMT)" → 4.6544 hours.
    private func parseTimezone(_ tz: String) -> Double {
        let parts = tz.split(separator: " ").first.map(String.init) ?? tz
        let components = parts.split(separator: ":").compactMap { Double($0) }
        guard components.count == 3 else { return 5.5 }
        let hours = components[0] + components[1] / 60.0 + components[2] / 3600.0
        return tz.uppercased().contains("WEST") ? -hours : hours
    }

    private func planetNamed(_ name: String) -> GrahaId? {
        switch name {
        case "Sun": return .sun
        case "Moon": return .moon
        case "Mars": return .mars
        case "Mercury": return .mercury
        case "Jupiter": return .jupiter
        case "Venus": return .venus
        case "Saturn": return .saturn
        case "Rahu": return .rahu
        case "Ketu": return .kethu
        default: return nil
        }
    }

    // MARK: - Resource lookup

    private static func fixtureURL() -> URL {
        if let bundled = Bundle.module.url(
            forResource: "chart",
            withExtension: "json",
            subdirectory: "jhora-compat/golden/gandhi"
        ) {
            return bundled
        }
        // Fall back to the source tree path for development.
        return URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("gandhi/chart.json")
    }

    private enum TestError: Error {
        case missingPlanet(String)
        case badShape(String)
        case badBirth
    }
}
