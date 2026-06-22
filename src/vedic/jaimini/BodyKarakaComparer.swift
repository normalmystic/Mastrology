
/// Sorts grahas by karaka longitude (highest offset first) for Jaimini karaka assignment.
enum BodyKarakaComparer {
    static func offset(for graha: any Graha) -> Double {
        let offset = graha.sidereal.longitude.value - graha.sidereal.longitude.toZodiacSignBase()
        if graha.code == .rahu {
            return 30.0 - offset
        }
        return offset
    }

    static func sort(_ grahas: [any Graha]) -> [any Graha] {
        grahas.sorted { offset(for: $0) > offset(for: $1) }
    }
}
