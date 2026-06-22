/// The direction in which a graha casts its vedha across the chakra.
public enum VedhaType: Int, CaseIterable, Sendable {
    case none = 0
    case front
    case left
    case right
}

/// A graha's motion, which determines the direction of its vedha. Mirrors the
/// Reference branch on `isRetrograde()` / `Speed == eNormal`.
public enum GrahaMotion: Sendable {
    case normal      // moving at typical speed -> front vedha
    case fastOrSlow  // accelerated/decelerated but direct -> left vedha
    case retrograde  // retrograde -> right vedha
}

public struct SBCStarVedha: Equatable, Sendable {
    public let graha: GrahaId
    public let sourceStar: Nakshatra28.Name
    public let targetStar: Nakshatra28.Name
    public let vedha: VedhaType
}

public struct SBCSignVedha: Equatable, Sendable {
    public let graha: GrahaId
    public let sourceStar: Nakshatra28.Name
    public let targetSign: ZodiacSign.Name
    public let vedha: VedhaType
}
