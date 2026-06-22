
/// Convenience lookups for commonly-used varga groups.
///
/// These arrays mirror the classical varga group definitions and therefore
/// name exact default variants (`horaParasara`, `drekkanaParasara`,
/// `trimsamsa`, etc.). Option-driven chart selection lives in
/// `VedicCalculationOptions.Varga`; these lists are structural references.
public extension DivisionalChart {
    static let shadvargas: [DivisionalChart] = [
        .rasi, .horaParasara, .drekkanaParasara, .navamsa, .dwadasamsa, .trimsamsa,
    ]

    static let saptavargas: [DivisionalChart] = [
        .rasi, .horaParasara, .drekkanaParasara, .saptamsa, .navamsa, .dwadasamsa, .trimsamsa,
    ]

    static let dasavargas: [DivisionalChart] = [
        .rasi, .horaParasara, .drekkanaParasara, .saptamsa, .navamsa, .dasamsa,
        .dwadasamsa, .shodasamsa, .trimsamsa, .shashtyamsa,
    ]

    static let shodasavargas: [DivisionalChart] = [
        .rasi, .horaParasara, .drekkanaParasara, .chaturthamsa, .saptamsa, .navamsa,
        .dasamsa, .dwadasamsa, .shodasamsa, .vimsamsa, .chaturvimsamsa, .nakshatramsa,
        .trimsamsa, .khavedamsa, .akshavedamsa, .shashtyamsa,
    ]
}
