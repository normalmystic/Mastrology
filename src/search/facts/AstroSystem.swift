// The astrology system a search runs in. Each system decides which ephemeris/ayanamsa and
// house scheme the per-step chart is built with, and which fact families are meaningful.
//
// `vedic` and `kp` are full chart systems (distinct ayanamsa + house scheme). Other fact
// families (panchang, SBC vedha) are system-neutral overlays computed from longitudes and
// work in whichever system is active. New systems are added here and given a chart-build
// path in `SearchChartBuilder` plus a `SearchFactProvider`.

public enum AstroSystem: String, Sendable, Equatable, CaseIterable {
 /// Parashara / Vedic: Lahiri ayanamsa, whole-sign houses (default).
    case vedic
 /// Krishnamurti Paddhati: KP ayanamsa, Placidus cuspal houses, sub / sub-sub lords.
    case kp

 /// When two requirements disagree, KP (the richer chart) wins so a mixed query still
 /// resolves KP-specific facts.
    static func dominant(_ a: AstroSystem?, _ b: AstroSystem?) -> AstroSystem? {
        switch (a, b) {
        case (nil, nil): return nil
        case (.kp, _), (_, .kp): return .kp
        default: return a ?? b
        }
    }
}
