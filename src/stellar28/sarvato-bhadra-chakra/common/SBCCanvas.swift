/// Canvas facade for Sarvato Bhadra Chakra views.
///
/// SBC currently reuses a populated natal horoscope from another calculation
/// strategy, then applies SBC-specific enrichment: the 28-star system and the
/// 9x9 chakra display labels.
public final class SBCCanvas: AstroCanvas {
    public let strategy: SBCStrategy
    public let display: DisplayContext
    public private(set) var h: Horoscope
    public private(set) var consonents: SBCConsonents
    public private(set) var starVedhas: [SBCStarVedha]
    public private(set) var signVedhas: [SBCSignVedha]

    public init(_ horoscope: Horoscope, with display: DisplayContext? = nil, strategy: SBCStrategy = SBCStrategy()) {
        let display = display ?? horoscope.ctx.display
        var horoscope = horoscope
        Self.applyDisplayNames(to: &horoscope, with: display)

        self.strategy = strategy
        self.display = display
        self.h = horoscope
        self.consonents = SBCDisplayNameProvider(display).consonents()
        self.starVedhas = Self.calculateStarVedhas(in: horoscope, using: strategy)
        self.signVedhas = Self.calculateSignVedhas(in: horoscope, using: strategy)
    }

    public convenience init(for moment: Moment, with display: DisplayContext) {
        let strategy = SBCStrategy()
        self.init(strategy.generate(for: moment), with: display, strategy: strategy)
    }

    static func applyDisplayNames(to h: inout Horoscope, with ctx: DisplayContext) {
        applyGrahaNames(to: &h, with: ctx)
        applyNakshatra28Names(to: &h, with: ctx)
    }

    static func applyGrahaNames(to h: inout Horoscope, with ctx: DisplayContext) {
        h.updateGrahas { (graha: inout SBCGraha) in
            let displayed = GrahaNames.displayed(code: graha.code, with: ctx)
            graha.name = displayed.name
            graha.abbr = displayed.abbr
        }
    }

    static func applyNakshatra28Names(to h: inout Horoscope, with ctx: DisplayContext) {
        SetupOccupiedStar28(h: &h, with: ctx)
    }

    public static func calculateStarVedhas(in h: Horoscope, using strategy: SBCStrategy = SBCStrategy()) -> [SBCStarVedha] {
        h.grahas.compactMap { graha in
            guard let sourceStar = (graha.sidereal.star as? Nakshatra28)?.code else { return nil }
            let motion = motion(of: graha)
            guard let targetStar = strategy.afflictedStar(from: sourceStar, motion: motion, graha: graha.code) else {
                return nil
            }
            let vedha = strategy.starVedhaType(from: sourceStar, motion: motion, graha: graha.code, on: targetStar)
            return SBCStarVedha(
                graha: graha.code,
                sourceStar: sourceStar,
                targetStar: targetStar,
                vedha: vedha
            )
        }
    }

    public static func calculateSignVedhas(in h: Horoscope, using strategy: SBCStrategy = SBCStrategy()) -> [SBCSignVedha] {
        h.grahas.flatMap { graha -> [SBCSignVedha] in
            guard let sourceStar = (graha.sidereal.star as? Nakshatra28)?.code else { return [] }
            let motion = motion(of: graha)
            let vedha = strategy.direction(of: graha.code, motion: motion)
            return strategy.afflictedSigns(from: sourceStar, motion: motion, graha: graha.code).map { sign in
                SBCSignVedha(
                    graha: graha.code,
                    sourceStar: sourceStar,
                    targetSign: sign,
                    vedha: vedha
                )
            }
        }
    }

    public static func motion(of graha: any Graha) -> GrahaMotion {
        graha.sidereal.NumericSpeed < 0 ? .retrograde : .normal
    }

    public func starVedhas(on star: Nakshatra28.Name) -> [SBCStarVedha] {
        starVedhas.filter { $0.targetStar == star }
    }

    public func signVedhas(on sign: ZodiacSign.Name) -> [SBCSignVedha] {
        signVedhas.filter { $0.targetSign == sign }
    }

    public func bodies(in star: Nakshatra28.Name) -> [any CelestialBody] {
        h.bodies.filter { body in
            (body.sidereal.star as? Nakshatra28)?.code == star
        }
    }

    public func bodies(in sign: ZodiacSign.Name) -> [any CelestialBody] {
        h.bodies.filter { body in
            body.sidereal.sign?.code == sign
        }
    }
}
