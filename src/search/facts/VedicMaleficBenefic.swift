// Natural benefic / malefic classification, Aligned with the reference PlanetInfo.isMalefic rules:
// - Sun, Mars, Saturn, Rahu, Ketu → always malefic
// - Moon → malefic in krishna (dark) paksha, benefic in shukla (bright) paksha
// - Mercury → malefic if sign-aspected by any malefic, else benefic
// - Jupiter, Venus → benefic

public enum VedicMaleficBenefic {
    public static func isMalefic(_ id: GrahaId, _ ctx: SearchContext, source: ChartSource = .transit) -> Bool {
        switch id {
        case .sun, .mars, .saturn, .rahu, .kethu:
            return true
        case .moon:
 // Krishna paksha (waning) → malefic.
            if let tithi = ctx.tithi() { return !tithi.isShuklaPaksha }
            return false
        case .mercury:
            return mercuryIsAspectedByMalefic(ctx, source: source)
        case .jupiter, .venus:
            return false
        default:
            return false
        }
    }

    public static func isBenefic(_ id: GrahaId, _ ctx: SearchContext, source: ChartSource = .transit) -> Bool {
 // Only the nine grahas participate; nodes are never benefic.
        switch id {
        case .jupiter, .venus:
            return true
        case .moon:
            if let tithi = ctx.tithi() { return tithi.isShuklaPaksha }
            return true
        case .mercury:
            return !mercuryIsAspectedByMalefic(ctx, source: source)
        default:
            return false
        }
    }

    private static func mercuryIsAspectedByMalefic(_ ctx: SearchContext, source: ChartSource) -> Bool {
        guard let mercSign = ctx.signName(of: .mercury, in: source) else { return false }
        let naturalMalefics: [GrahaId] = [.sun, .mars, .saturn, .rahu, .kethu]
        for m in naturalMalefics {
            guard let fromSign = ctx.signName(of: m, in: source) else { continue }
            if GrahaDristi.hasDristi(m, fromSign: fromSign, to: mercSign) { return true }
        }
        return false
    }
}
