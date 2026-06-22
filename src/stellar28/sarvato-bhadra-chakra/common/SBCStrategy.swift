//
/// Sarvato Bhadra Chakra analysis entry point.
///
public struct SBCStrategy: CalculationStrategy, AnalysisStrategy {

    public typealias Star = Nakshatra28.Name
    public typealias Sign = ZodiacSign.Name

    public let ctx: SBCContext

    public init(ctx: SBCContext = SBCContext()) {
        self.ctx = ctx
    }

    public func generate(for moment: Moment) -> Horoscope {
        var h = Horoscope(moment: moment, ctx: ctx)
        populateBodies(&h)

        let calc = CalculateHousePos()
        h.houses = calc.siderealHouses(at: moment, with: ctx)

        SetOccupiedSigns(h: &h, with: ctx.display)
        SetupOccupiedStar28(h: &h, with: ctx.display)
        SetOccupiedHouses(h: &h, with: ctx.display)

        return h
    }

 // MARK: - Horoscope enrichment

    func calculateGrahaPos(_ id: GrahaId, at date: Moment, with ctx: any Context) -> SBCGraha {
        let tropicalEphemeris = ctx.tropicalEphemeris
        let siderealEphemeris = ctx.siderealEphemeris

        if id == .lagna {
            return SBCGraha(
                id,
                tropical: tropicalEphemeris.ascendant(at: date),
                sidereal: siderealEphemeris.ascendant(at: date)
            )
        }

        let celestialId = id.toEphemerisBody()
        return SBCGraha(
            id,
            tropical: tropicalEphemeris.position(for: celestialId, at: date),
            sidereal: siderealEphemeris.position(for: celestialId, at: date)
        )
    }

    func populateBodies(_ h: inout Horoscope) {
        addPlanet(.sun, &h)
        addPlanet(.moon, &h)
        addPlanet(.mars, &h)
        addPlanet(.mercury, &h)
        addPlanet(.jupiter, &h)
        addPlanet(.venus, &h)
        addPlanet(.saturn, &h)
        addPlanet(.rahu, &h)
        addPlanet(.kethu, &h)
        addPlanet(.lagna, &h)
    }

    func addPlanet(_ id: GrahaId, _ h: inout Horoscope) {
        h.add(calculateGrahaPos(id, at: h.moment, with: h.ctx))
    }

 // MARK: - Vedha direction

 /// The single vedha a graha casts, from its motion and node status.
 ///
 /// nodes (Rahu/Kethu) and retrograde bodies
 /// cast a right vedha, normally-moving bodies a front vedha, everything else
 /// a left vedha.
    public func direction(motion: GrahaMotion, isNode: Bool) -> VedhaType {
        if isNode || motion == .retrograde { return .right }
        if motion == .normal { return .front }
        return .left
    }

 /// Convenience overload that derives node status from the graha id.
    public func direction(of graha: GrahaId, motion: GrahaMotion) -> VedhaType {
        direction(motion: motion, isNode: graha == .rahu || graha == .kethu)
    }

 // MARK: - Star vedhas

 /// The star afflicted by `star` when the casting graha has the given motion.
 /// Returns `nil` when no star vedha applies in that direction.
    public func afflictedStar(from star: Star, motion: GrahaMotion, isNode: Bool) -> Star? {
        Self.starVedhaTable[star]?[direction(motion: motion, isNode: isNode)]
    }

    public func afflictedStar(from star: Star, motion: GrahaMotion, graha: GrahaId) -> Star? {
        Self.starVedhaTable[star]?[direction(of: graha, motion: motion)]
    }

 /// Whether `target` is afflicted by a graha sitting on `star` with the given motion.
    public func afflicts(star: Star, motion: GrahaMotion, isNode: Bool, target: Star) -> Bool {
        afflictedStar(from: star, motion: motion, isNode: isNode) == target
    }

    public func afflicts(star: Star, motion: GrahaMotion, graha: GrahaId, target: Star) -> Bool {
        afflictedStar(from: star, motion: motion, graha: graha) == target
    }

 /// The kind of vedha `star` casts on `target`, or `.none` if there is none.
    public func starVedhaType(from star: Star, motion: GrahaMotion, isNode: Bool, on target: Star) -> VedhaType {
        let dir = direction(motion: motion, isNode: isNode)
        guard Self.starVedhaTable[star]?[dir] == target else { return .none }
        return dir
    }

    public func starVedhaType(from star: Star, motion: GrahaMotion, graha: GrahaId, on target: Star) -> VedhaType {
        let dir = direction(of: graha, motion: motion)
        guard Self.starVedhaTable[star]?[dir] == target else { return .none }
        return dir
    }

 // MARK: - Sign vedhas

 /// The signs afflicted by a graha on `star` with the given motion. Empty when
 /// no sign vedha applies (the chakra leaves some stars with no sign vedha).
    public func afflictedSigns(from star: Star, motion: GrahaMotion, isNode: Bool) -> [Sign] {
        guard let entry = Self.signVedhaTable[star],
              entry.direction == direction(motion: motion, isNode: isNode)
        else { return [] }
        return entry.signs
    }

    public func afflictedSigns(from star: Star, motion: GrahaMotion, graha: GrahaId) -> [Sign] {
        guard let entry = Self.signVedhaTable[star],
              entry.direction == direction(of: graha, motion: motion)
        else { return [] }
        return entry.signs
    }

    public func afflicts(star: Star, motion: GrahaMotion, isNode: Bool, sign: Sign) -> Bool {
        afflictedSigns(from: star, motion: motion, isNode: isNode).contains(sign)
    }

    public func afflicts(star: Star, motion: GrahaMotion, graha: GrahaId, sign: Sign) -> Bool {
        afflictedSigns(from: star, motion: motion, graha: graha).contains(sign)
    }

 // MARK: - Star dristi

 /// The SBC star-dristi (aspect) number a graha throws onto `target`, or 0 if
 /// no aspect. Aligned with `GrahaStarDristiNumber`: the 7th (15 stars away)
 /// aspect is universal; the rest are planet-specific. Uranus≈Saturn,
 /// Neptune≈Jupiter, Pluto≈Mars.
    public func starDristiNumber(of planet: GrahaId, from star: Star, to target: Star) -> Int {
        let num = Nakshatra28.starsCount(from: star, to: target)
        if num == 15 { return num }

        switch planet {
        case .sun where num == 5: return num
        case .jupiter where num == 10 || num == 19,
             .neptune where num == 10 || num == 19:
            return num
        case .venus where num == 9 || num == 12,
             .mercury where num == 9 || num == 12:
            return num
        case .rahu where num == 9,
             .kethu where num == 9:
            return num
        case .mars where num == 8 || num == 10,
             .pluto where num == 8 || num == 10:
            return num
        case .saturn where num == 3 || num == 5 || num == 21,
             .uranus where num == 3 || num == 5 || num == 21:
            return num
        default: return 0
        }
    }

 // MARK: - Tables

 /// Per-star afflicted star, keyed by vedha direction. 
 /// (Front / Right / Left arms).
    private static let starVedhaTable: [Star: [VedhaType: Star]] = [
        .Aswini:         [.front: .PoorvaPhalguni, .right: .Jyestha,        .left: .Rohini],
        .Bharani:        [.front: .Makha,          .right: .Anuradha,       .left: .Krittika],
        .Krittika:       [.front: .Sravana,        .right: .Bharani,        .left: .Vishaka],
        .Rohini:         [.front: .Abhijit,        .right: .Aswini,         .left: .Swati],
        .Mrigarirsa:     [.front: .UttaraShada,    .right: .Revati,         .left: .Chittra],
        .Aridra:         [.front: .PoorvaShada,    .right: .UttaraBhadra,   .left: .Hasta],
        .Punarvasu:      [.front: .Moola,          .right: .PoorvaBhadra,   .left: .UttaraPhalguni],
        .Pushya:         [.front: .Jyestha,        .right: .Satabisha,      .left: .PoorvaPhalguni],
        .Aslesha:        [.front: .Anuradha,       .right: .Dhanishta,      .left: .Makha],
        .Makha:          [.front: .Bharani,        .right: .Aslesha,        .left: .Sravana],
        .PoorvaPhalguni: [.front: .Aswini,         .right: .Pushya,         .left: .Abhijit],
        .UttaraPhalguni: [.front: .Revati,         .right: .Punarvasu,      .left: .UttaraShada],
        .Hasta:          [.front: .UttaraBhadra,   .right: .Aridra,         .left: .PoorvaShada],
        .Chittra:        [.front: .PoorvaBhadra,   .right: .Mrigarirsa,     .left: .Moola],
        .Swati:          [.front: .Satabisha,      .right: .Rohini,         .left: .Jyestha],
        .Vishaka:        [.front: .Dhanishta,      .right: .Krittika,       .left: .Anuradha],
        .Anuradha:       [.front: .Aslesha,        .right: .Vishaka,        .left: .Bharani],
        .Jyestha:        [.front: .Pushya,         .right: .Swati,          .left: .Aswini],
        .Moola:          [.front: .Punarvasu,      .right: .Chittra,        .left: .Revati],
        .PoorvaShada:    [.front: .Aridra,         .right: .Hasta,          .left: .UttaraBhadra],
        .UttaraShada:    [.front: .Mrigarirsa,     .right: .UttaraPhalguni, .left: .PoorvaBhadra],
        .Abhijit:        [.front: .Rohini,         .right: .PoorvaPhalguni, .left: .Satabisha],
        .Sravana:        [.front: .Krittika,       .right: .Makha,          .left: .Dhanishta],
        .Dhanishta:      [.front: .Vishaka,        .right: .Sravana,        .left: .Aslesha],
        .Satabisha:      [.front: .Swati,          .right: .Abhijit,        .left: .Pushya],
        .PoorvaBhadra:   [.front: .Chittra,        .right: .UttaraShada,    .left: .Punarvasu],
        .UttaraBhadra:   [.front: .Hasta,          .right: .PoorvaShada,    .left: .Aridra],
        .Revati:         [.front: .UttaraPhalguni, .right: .Moola,          .left: .Mrigarirsa],
    ]

 /// Per-star afflicted signs (always a pair) with the direction that triggers
 /// them. Stars absent from this table cast no sign vedha (Aridra, Hasta,
 /// PoorvaShada, UttaraBhadra .
    private static let signVedhaTable: [Star: SignVedhaEntry] = [
        .Aswini:         .init(direction: .right, signs: [.pisces, .sagittarius]),
        .Bharani:        .init(direction: .right, signs: [.aries, .scorpio]),
        .Krittika:       .init(direction: .left,  signs: [.taurus, .libra]),
        .Rohini:         .init(direction: .left,  signs: [.gemini, .virgo]),
        .Mrigarirsa:     .init(direction: .left,  signs: [.cancer, .leo]),
        .Punarvasu:      .init(direction: .right, signs: [.aries, .taurus]),
        .Pushya:         .init(direction: .right, signs: [.pisces, .gemini]),
        .Aslesha:        .init(direction: .right, signs: [.cancer, .aquarius]),
        .Makha:          .init(direction: .left,  signs: [.leo, .capricorn]),
        .PoorvaPhalguni: .init(direction: .left,  signs: [.virgo, .sagittarius]),
        .UttaraPhalguni: .init(direction: .left,  signs: [.libra, .scorpio]),
        .Chittra:        .init(direction: .right, signs: [.cancer, .leo]),
        .Swati:          .init(direction: .right, signs: [.virgo, .gemini]),
        .Vishaka:        .init(direction: .right, signs: [.libra, .taurus]),
        .Anuradha:       .init(direction: .left,  signs: [.aries, .scorpio]),
        .Jyestha:        .init(direction: .left,  signs: [.pisces, .sagittarius]),
        .Moola:          .init(direction: .left,  signs: [.capricorn, .aquarius]),
        .UttaraShada:    .init(direction: .right, signs: [.scorpio, .libra]),
        .Abhijit:        .init(direction: .right, signs: [.virgo, .sagittarius]),
        .Sravana:        .init(direction: .right, signs: [.capricorn, .leo]),
        .Dhanishta:      .init(direction: .left,  signs: [.aquarius, .cancer]),
        .Satabisha:      .init(direction: .left,  signs: [.pisces, .gemini]),
        .PoorvaBhadra:   .init(direction: .left,  signs: [.aries, .taurus]),
        .Revati:         .init(direction: .right, signs: [.capricorn, .aquarius]),
    ]

    public struct SignVedhaEntry: Sendable {
        public let direction: VedhaType
        public let signs: [ZodiacSign.Name]
    }
}
