// from JHora: tests/book_chart_data.py
//
// The reference charts the JHora corpus asserts against (BV Raman textbook
// examples + a few public figures). Stored as plain birth data; wired to the
// engine's `Moment`/`Place` when each computation batch consumes them.

import Foundation
@testable import Mastrology

/// A reference birth chart: date, time, place and divisional chart.
public struct ReferenceChart: Sendable {
    public let label: String
    public let year, month, day: Int
    public let hour, minute, second: Int
 /// Geographic latitude in degrees (north positive).
    public let latitude: Double
 /// Geographic longitude in degrees (east positive).
    public let longitude: Double
 /// Timezone offset from UTC in hours.
    public let timezone: Double
 /// Divisional chart used by the reference row.
    public let divisionalChart: DivisionalChart
}

public enum ReferenceCharts {
    public static let chart1 = ReferenceChart(
        label: "chart_1", year: 2000, month: 4, day: 9, hour: 17, minute: 55, second: 0,
        latitude: 42 + 30.0/60, longitude: -71 - 12.0/60, timezone: -4.0, divisionalChart: .rasi)

    public static let chart2 = ReferenceChart(
        label: "chart_2", year: 2000, month: 4, day: 9, hour: 17, minute: 55, second: 0,
        latitude: 42 + 30.0/60, longitude: -71 - 12.0/60, timezone: -4.0, divisionalChart: .shodasamsa)

 /// A.B. Vajpayee
    public static let chart3 = ReferenceChart(
        label: "chart_3", year: 1926, month: 12, day: 25, hour: 5, minute: 12, second: 0,
        latitude: 26 + 14.0/60, longitude: 78 + 10.0/60, timezone: 5.5, divisionalChart: .rasi)

    public static let chart4 = ReferenceChart(
        label: "chart_4", year: 1968, month: 3, day: 19, hour: 18, minute: 30, second: 0,
        latitude: 17 + 7.0/60, longitude: 82 + 19.0/60, timezone: 5.5, divisionalChart: .rasi)

    public static let chart5 = ReferenceChart(
        label: "chart_5", year: 2000, month: 4, day: 19, hour: 19, minute: 21, second: 0,
        latitude: 42 + 40.0/60, longitude: -71 - 8.0/60, timezone: -4.0, divisionalChart: .navamsa)

 /// P.V. Narasimha Rao
    public static let chart6 = ReferenceChart(
        label: "chart_6", year: 1921, month: 6, day: 21, hour: 12, minute: 49, second: 0,
        latitude: 18 + 26.0/60, longitude: 79 + 9.0/60, timezone: 5 + 17.0/60, divisionalChart: .rasi)

 /// Ronald Reagan
    public static let chart7 = ReferenceChart(
        label: "chart_7", year: 1911, month: 2, day: 6, hour: 2, minute: 4, second: 0,
        latitude: 41 + 38.0/60, longitude: -89 - 47.0/60, timezone: -6.0, divisionalChart: .rasi)

    public static let chart8 = ReferenceChart(
        label: "chart_8", year: 1946, month: 12, day: 2, hour: 6, minute: 45, second: 0,
        latitude: 38 + 6.0/60, longitude: 15 + 39.0/60, timezone: 1.0, divisionalChart: .rasi)

 /// Chatrapati Shivaji
    public static let chart9 = ReferenceChart(
        label: "chart_9", year: 1630, month: 2, day: 19, hour: 18, minute: 26, second: 0,
        latitude: 18 + 32.0/60, longitude: 73 + 53.0/60, timezone: 5.5, divisionalChart: .rasi)

 /// Akbar
    public static let chart10 = ReferenceChart(
        label: "chart_10", year: 1542, month: 12, day: 4, hour: 3, minute: 39, second: 0,
        latitude: 25 + 19.0/60, longitude: 69 + 47.0/60, timezone: 5.0, divisionalChart: .rasi)

    public static let chart11 = ReferenceChart(
        label: "chart_11", year: 1921, month: 6, day: 28, hour: 13, minute: 8, second: 0,
        latitude: 18 + 26.0/60, longitude: 79 + 9.0/60, timezone: 5.0, divisionalChart: .rasi)

    public static let chart12 = ReferenceChart(
        label: "chart_12", year: 1958, month: 8, day: 16, hour: 7, minute: 5, second: 0,
        latitude: 43 + 36.0/60, longitude: -83 - 53.0/60, timezone: -4.0, divisionalChart: .dasamsa)

    public static let chart14 = ReferenceChart(
        label: "chart_14", year: 1944, month: 8, day: 20, hour: 7, minute: 11, second: 0,
        latitude: 18 + 58.0/60, longitude: 72 + 49.0/60, timezone: 5.5, divisionalChart: .drekkanaParasara)

 /// Bill Cosby
    public static let example27 = ReferenceChart(
        label: "example_27", year: 1937, month: 7, day: 12, hour: 0, minute: 30, second: 0,
        latitude: 39 + 57.0/60, longitude: -75 - 10.0/60, timezone: -5.0, divisionalChart: .drekkanaParasara)
}
