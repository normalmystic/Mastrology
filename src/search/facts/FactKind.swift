public enum FactKind: Sendable, Hashable {
    // Position
    case positionSign
    case positionStar
    case positionHouse
    case positionDecanate
    case positionHalf
    case positionMoolatrikona
    case positionOwn
    case positionSignRelationship(VedicPlanetRelationship)

    // Aspect
    case aspectDristi
    case aspectDegree
    case aspectStar28

    // Dignity
    case dignity(DignityFact.Kind)        // exalted / debilitated / retrograde
    case dignityBenefic
    case dignityMalefic

    // Lordship
    case lordshipIdentity

    // Aggregate
    case aggregate

    // Comparison / Range
    case comparison(FactProperty)
    case range(FactProperty)

    // Changes
    case changesPlanet(PlanetChangeKind)
    case changesPanchang(PanchangChangeKind)
    case changesDayDivision(DayDivisionChangeKind)

    // Panchang
    case panchangTithi
    case panchangKarana
    case panchangYoga
    case panchangHorai
    case panchangKala
    case panchangDay
    case panchangDaytime

    // KP
    case kpSignifies
    case kpRuling

    // SBC Vedha
    case vedhaStar
    case vedhaSign

    // Relation
    case relationSameSign
    case relationSameStar
    case relationSameStar28
    case relationAhead
    case relationBehind
    case relationSpeed

    /// Escape hatch for user-defined `SearchFact` conformances outside the built-in family.
    case custom(String)
}
