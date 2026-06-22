// Shared helpers for building fact traces/messages and probing the ephemeris at offsets
// (used by the 'changes' boundary facts).

import Foundation

public extension SearchContext {
 /// Display name of a graha.
    func name(of id: GrahaId) -> String {
        GrahaNames.displayed(code: id, with: display).name
    }

 /// Display name of a sign.
    func signLabel(_ name: ZodiacSign.Name) -> String {
        ZodiacSign(name, with: display).name ?? "\(name)"
    }

 /// A rich subject description for traces, e.g. "Moon 12°34' Aries (★ Bharani, house 5)".
    func describe(_ id: GrahaId, in source: ChartSource = .transit) -> String {
        let nm = name(of: id)
        guard let lon = longitude(of: id, in: source) else { return nm }
        var parts: [String] = []
        if let s = effectiveSignName(of: id, in: source) { parts.append(signLabel(s)) }
        if let star = star27(of: id, in: source), let starName = star.name { parts.append("★ \(starName)") }
        if let h = houseNumber(of: id, in: source) { parts.append("house \(h)") }
        let suffix = parts.isEmpty ? "" : " (\(parts.joined(separator: ", ")))"
        let prefix = source == .natal ? "natal " : ""
        return "\(prefix)\(nm) \(lon.formattedDMS())\(suffix)"
    }

 /// Sidereal longitude of a body at a moment offset by `seconds` from this context's
 /// moment, computed directly from the ephemeris (for boundary detection).
    func siderealLongitude(of id: GrahaId, offsetSeconds: Double) -> Degree? {
        let probe = moment.addSeconds(offsetSeconds)
        if id == .lagna {
            return calcContext.siderealEphemeris.ascendant(at: probe).longitude
        }
        return calcContext.siderealEphemeris.position(for: id.toEphemerisBody(), at: probe).longitude
    }
}
