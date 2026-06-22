// from JHora: tests/test_helper.py::compare_longitudes_within_tolerance
// (_SIGN_OFFSETS, _normalize_0_360, _circular_abs_diff, _parse_longitude_value)
//
// A longitude written either as a plain number of degrees or as a sign string
// like `"6 Li 27'42\""` / `"6 Li 27.42"`. The parser and circular-difference
// logic mirror the JHora helpers exactly so golden expected values can be
// from golden reference tables.

import Foundation

/// A longitude expressed as a number of degrees or a zodiac sign string.
public enum LongitudeLiteral: ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral, ExpressibleByStringLiteral, CustomStringConvertible {
    case degrees(Double)
    case text(String)

    public init(floatLiteral value: Double) { self = .degrees(value) }
    public init(integerLiteral value: Int) { self = .degrees(Double(value)) }
    public init(stringLiteral value: String) { self = .text(value) }

    public var description: String {
        switch self {
        case .degrees(let d): return "\(d)"
        case .text(let s): return s
        }
    }

    enum ParseError: Error, CustomStringConvertible {
        case noSign(String)
        case missingDegrees(String)
        case unknownSign(String, String)

        var description: String {
            switch self {
            case .noSign(let v): return "cannot parse longitude (no sign, not numeric): '\(v)'"
            case .missingDegrees(let v): return "missing degrees before sign in '\(v)'"
            case .unknownSign(let v, let s): return "unknown zodiac sign in '\(v)': '\(s)'"
            }
        }
    }

 // from JHora _SIGN_OFFSETS
    static let signOffsets: [String: Double] = [
        "ar": 0, "ari": 0, "aries": 0,
        "ta": 30, "tau": 30, "taurus": 30,
        "ge": 60, "gem": 60, "gemini": 60,
        "cn": 90, "can": 90, "cancer": 90,
        "le": 120, "leo": 120,
        "vi": 150, "vir": 150, "virgo": 150,
        "li": 180, "lib": 180, "libra": 180,
        "sc": 210, "sco": 210, "scorpio": 210,
        "sg": 240, "sag": 240, "sagittarius": 240,
        "cp": 270, "cap": 270, "capricorn": 270,
        "aq": 300, "aqu": 300, "aquarius": 300,
        "pi": 330, "pis": 330, "pisces": 330,
    ]

 // from JHora _normalize_0_360
    static func normalize0to360(_ value: Double) -> Double {
        let x = value.truncatingRemainder(dividingBy: 360.0)
        return x >= 0 ? x : x + 360.0
    }

 // from JHora _circular_abs_diff
    static func circularDifference(_ a: Double, _ b: Double) -> Double {
        let diff = abs(a - b).truncatingRemainder(dividingBy: 360.0)
        return diff <= 180.0 ? diff : 360.0 - diff
    }

    static func parse(_ literal: LongitudeLiteral) throws -> Double {
        switch literal {
        case .degrees(let d): return normalize0to360(d)
        case .text(let s): return try parseString(s)
        }
    }

 // from JHora _parse_longitude_value
    private static func parseString(_ raw: String) throws -> Double {
        let s = raw.trimmingCharacters(in: .whitespaces)
        if let numeric = Double(s) { return normalize0to360(numeric) }

        guard let signRange = s.range(of: "[A-Za-z]{2,}", options: .regularExpression) else {
            throw ParseError.noSign(raw)
        }

        let degreePart = s[s.startIndex..<signRange.lowerBound].trimmingCharacters(in: .whitespaces)
        let signPart = s[signRange].lowercased()
        let rest = s[signRange.upperBound...].trimmingCharacters(in: .whitespaces)

        guard !degreePart.isEmpty, let degreeInSign = Int(degreePart) else {
            throw ParseError.missingDegrees(raw)
        }
        guard let base = signOffsets[signPart] else {
            throw ParseError.unknownSign(raw, signPart)
        }

        var minutes = 0
        var seconds = 0.0
        if !rest.isEmpty {
            let cleaned = rest
                .replacingOccurrences(of: "\"", with: "")
                .replacingOccurrences(of: "\u{2033}", with: "")
                .trimmingCharacters(in: .whitespaces)
            if let quoteIndex = cleaned.firstIndex(of: "'") {
                let minsPart = cleaned[cleaned.startIndex..<quoteIndex].trimmingCharacters(in: .whitespaces)
                let secPart = cleaned[cleaned.index(after: quoteIndex)...].trimmingCharacters(in: .whitespaces)
                if !minsPart.isEmpty { minutes = Int(minsPart) ?? 0 }
                if !secPart.isEmpty { seconds = Double(secPart) ?? 0 }
            } else if cleaned.contains(".") {
                let parts = cleaned.split(separator: ".").filter { !$0.isEmpty }
                if parts.count >= 1 { minutes = Int(parts[0]) ?? 0 }
                if parts.count >= 2 {
                    let secText = parts[1] + (parts.count > 2 ? "." + parts[2...].joined() : "")
                    seconds = Double(secText) ?? 0
                }
            } else {
                minutes = Int(cleaned) ?? 0
            }
        }

        let withinSign = Double(degreeInSign) + Double(minutes) / 60.0 + seconds / 3600.0
        return normalize0to360(base + withinSign)
    }
}
