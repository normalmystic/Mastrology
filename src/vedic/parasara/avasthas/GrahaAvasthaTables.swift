//
// GrahaAvasthaTables.swift
// Mastrology
//
// Shared constants and lookup tables for the four planetary Avastha systems
// of BPHS Chapter 45:
//   1. Baladi      — Age (5 states, BPHS 45.3–4)
//   2. Jagradadi   — Alertness (3 states, BPHS 45.5–6)
//   3. Deeptadi    — Mood / dignity (9 states, BPHS 45.7–10)
//   4. Sayanadi    — Activity (12 states, BPHS 45.30–34)
//
// All four systems apply to Sun–Saturn and are extended to Rahu and Ketu as
// reported by JHora. Sayanadi numbers the nodes Rahu=8 and Ketu=9; its JHora
// compatibility path uses the opposite node's longitude for the node-specific
// nakshatra and navamsa terms, as documented in `sayanadiAvastha`.
//
// Numbering conventions (all 1-based unless noted):
//   • Planet numbers (Sayanadi): Sun=1, Moon=2, Mars=3, Mercury=4,
//     Jupiter=5, Venus=6, Saturn=7, Rahu=8, Ketu=9.
//   • Nakshatra numbers: Ashwini=1 … Revati=27 (Nakshatra27.Name.rawValue).
//   • Navamsa number within a sign: 1…9 (pada within the sign).
//   • Ascendant sign number: 1=Aries … 12=Pisces (ZodiacSign toZodiacSignNumber).
//   • Birth ghatis: elapsed ghatis from sunrise (1 ghati = 24 minutes).
//
// Sources:
//   • BPHS Ch.45 vv.3–4  (Baladi)
//   • BPHS Ch.45 vv.5–6  (Jagradadi)
//   • BPHS Ch.45 vv.7–10 (Deeptadi)
//   • BPHS Ch.45 vv.30–34 (Sayanadi)
//   • siva.sh Sanskrit + English translation for each verse
//   • Gandhi fixture: tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json
//

import Foundation

// MARK: - Baladi (Age) — BPHS 45.3–4

/// Baladi (age) Avastha states.  BPHS 45.3 divides each sign into five 6°
/// bands.  In odd (male) signs the bands run Bala→Mrita ascending; in even
/// (female) signs the order is reversed (Mrita→Bala).
public enum BaladiAvastha: String, Sendable, CaseIterable {
    case baala       = "Baala"      // infant — 1/4 effect
    case kumara      = "Kumara"     // adolescent — 1/2 effect
    case yuva        = "Yuva"       // young — full effect
    case vriddha     = "Vriddha"    // old — negligible effect
    case mrita       = "Mrita"      // dead — nil effect

    /// English gloss matching the Gandhi fixture's parenthetical.
    public var gloss: String {
        switch self {
        case .baala:   return "infant"
        case .kumara:  return "adolescent"
        case .yuva:    return "young"
        case .vriddha: return "old"
        case .mrita:   return "dead"
        }
    }

    /// Effect fraction per BPHS 45.4 (Vriddha has no classical number).
    public var effectFraction: Double? {
        switch self {
        case .baala:   return 0.25
        case .kumara:  return 0.5
        case .yuva:    return 1.0
        case .vriddha: return nil   // "negligible" — no classical number
        case .mrita:   return 0.0
        }
    }
}

// MARK: - Jagradadi (Alertness) — BPHS 45.5–6

/// Jagradadi (alertness) Avastha states.  BPHS 45.5–6:
///   • Jagrat  — own sign or exaltation (full effect)
///   • Swapna  — friend's or neutral's sign (half effect)
///   • Sushupti — enemy's sign or debilitation (nil effect)
///
/// Exaltation/debilitation clauses override the lordship clauses when both
/// apply (the verse does not resolve the overlap; this is the declared
/// interpretive doctrine).
public enum JagradadiAvastha: String, Sendable, CaseIterable {
    case jaagrita  = "Jaagrita"   // awake
    case swapna    = "Swapna"     // dreaming
    case sushupta  = "Sushupta"   // asleep

    public var gloss: String {
        switch self {
        case .jaagrita: return "awake"
        case .swapna:   return "dreaming"
        case .sushupta: return "asleep"
        }
    }

    public var effectFraction: Double {
        switch self {
        case .jaagrita: return 1.0
        case .swapna:   return 0.5
        case .sushupta: return 0.0
        }
    }
}

// MARK: - Deeptadi (Mood / dignity) — BPHS 45.7–10

/// Deeptadi (mood) Avastha states.  BPHS 45.7–10 gives a nine-state ladder
/// based on dignity, compound relationship, malefic conjunction, and
/// combustion.  The states are evaluated as a priority ladder:
///
///   1. Combust (eclipsed by Sun) → Kopa
///   2. Exaltation sign           → Deepta
///   3. Own sign                  → Swastha
///   4. Conjunct a malefic        → Vikala
///   5. Great friend's sign       → Pramudita
///   6. Friend's sign             → Shanta
///   7. Neutral sign              → Deena
///   8. Enemy's sign              → Duhkhita
///   9. Great enemy's sign        → Khala
///
/// JHora's fixture output may show compound mood strings (e.g. "Deena, Khala")
/// because JHora also appends Lajjitadi flags (BPHS 45.11–18) to the mood
/// field.  The Deeptadi ladder itself is exclusive — exactly one state
/// applies per planet.
public enum DeeptadiAvastha: String, Sendable, CaseIterable {
    case deepta      = "Deepta"       // exaltation — splendorous
    case swastha     = "Swastha"      // own sign — comfortable
    case pramudita   = "Pramudita"    // great friend's sign — delighted
    case shanta      = "Saanta"       // friend's sign — peaceful
    case deena       = "Deena"        // neutral sign — sad
    case duhkhita    = "Duhkhita"     // enemy's sign — distressed
    case khala       = "Khala"        // great enemy's sign — mischievous
    case vikala      = "Vikala"       // conjunct malefic — crippled
    case kopa        = "Kopa"         // combust — angry

    public var gloss: String {
        switch self {
        case .deepta:    return "splendorous"
        case .swastha:   return "comfortable"
        case .pramudita: return "delighted"
        case .shanta:    return "peaceful"
        case .deena:     return "sad"
        case .duhkhita:  return "distressed"
        case .khala:     return "mischievous"
        case .vikala:    return "crippled"
        case .kopa:      return "angry"
        }
    }
}

// MARK: - Lajjitadi (Mood flags) — BPHS 45.11–18

/// Lajjitadi (mood) Avastha flags.  BPHS 45.11–18 defines six independent,
/// non-exclusive conditions.  Unlike the Deeptadi ladder, multiple Lajjitadi
/// flags can apply to a single planet simultaneously.
///
/// JHora appends these to the mood field alongside the Deeptadi state,
/// producing compound strings like "Deena, Khala" or "Swastha, Garvita".
public enum LajjitadiAvastha: String, Sendable, CaseIterable {
    case lajjita    = "Lajjita"     // 5th house + node/Sun/Saturn/Mars
    case garvita    = "Garvita"     // exaltation or moolatrikona
    case kshudhita  = "Kshudhita"   // enemy sign / conjunct enemy / aspected by enemy / with Saturn
    case trushita   = "Trushita"    // watery sign + malefic aspect − no benefic aspect
    case mudita     = "Mudita"      // friendly sign / with benefic / aspected by benefic / with Jupiter
    case kshobhita  = "Kshobhita"   // with Sun + malefic aspect or enemy aspect

    public var gloss: String {
        switch self {
        case .lajjita:   return "ashamed"
        case .garvita:   return "proud"
        case .kshudhita: return "hungry"
        case .trushita:  return "thirsty"
        case .mudita:    return "delighted"
        case .kshobhita: return "agitated"
        }
    }
}

// MARK: - Sayanadi (Activity) — BPHS 45.30–34

/// Sayanadi (activity) Avastha states.  BPHS 45.30–34 defines twelve states
/// indexed by a modular formula:
///
///   index = (nakshatra × planetNumber × navamsa
///           + birthNakshatra + birthGhatis + ascendantSign) mod 12
///
/// A remainder of 0 maps to the 12th state (Nidra).  The states in canonical
/// order (index 0 → 11) are listed below.
///
/// Naming note: JHora distinguishes two similar-looking entries. Its exported
/// Gandhi calculation maps formula remainder 6 to "Agama" (departing) and
/// remainder 8 to "Aagama" (returning). The explicit case suffixes prevent
/// these two entries from being confused in code, while their raw values retain
/// JHora's displayed spelling.
///
/// Sources:
///   • BPHS, Chapter 45, verses 30–34 (Sayanadi Avastha)
///   • JHora Gandhi fixture, `avasthas.*.activity`, for state ordering
public enum SayanadiAvastha: String, Sendable, CaseIterable {
    case sayana       = "Sayana"        // 0 — lying down / sleeping
    case upavesana    = "Upavesana"     // 1 — sitting
    case netrapani    = "Netrapani"     // 2 — touching eyes
    case prakasha     = "Prakasha"      // 3 — shining
    case gamana           = "Gamana"     // 4 — going
    case agamaDeparting   = "Agama"      // 5 — departing (outgoing)
    case sabha            = "Sabha"      // 6 — assembly
    case aagamaReturning  = "Aagama"     // 7 — returning (incoming)
    case bhojana      = "Bhojana"       // 8 — eating
    case nrityaLipsa  = "Nritya Lipsa"  // 9 — desiring dance
    case kautuka      = "Kautuka"       // 10 — eager / curious
    case nidra        = "Nidra"         // 11 — sleeping

    public var gloss: String {
        switch self {
        case .sayana:      return "sleeping"
        case .upavesana:   return "sitting"
        case .netrapani:   return "touching eyes"
        case .prakasha:    return "shining"
        case .gamana:      return "going"
        case .aagamaReturning: return "returning"
        case .sabha:            return "assembly"
        case .agamaDeparting:   return "departing"
        case .bhojana:     return "eating"
        case .nrityaLipsa: return "desiring dance"
        case .kautuka:     return "eager"
        case .nidra:       return "sleeping"
        }
    }

    /// All twelve states in canonical formula order (index 0 → 11).
    /// This array maps the Sayanadi formula's remainder (0…11) to the
    /// corresponding activity state.
    public static let ordered: [SayanadiAvastha] = [
        .sayana, .upavesana, .netrapani, .prakasha, .gamana, .agamaDeparting,
        .sabha, .aagamaReturning, .bhojana, .nrityaLipsa, .kautuka, .nidra,
    ]
}

// MARK: - Shared lookup tables

/// Static lookup tables shared across the Avastha systems.
public enum GrahaAvasthaTables {

    /// Planet sequence numbers for the Sayanadi formula (1-based).
    /// Sun=1, Moon=2, Mars=3, Mercury=4, Jupiter=5, Venus=6, Saturn=7,
    /// Rahu=8, Ketu=9 — matching BPHS and the JHora fixture.
    public static let planetNumbers: [GrahaId: Int] = [
        .sun: 1, .moon: 2, .mars: 3, .mercury: 4,
        .jupiter: 5, .venus: 6, .saturn: 7,
        .rahu: 8, .kethu: 9,
    ]

    /// Grahas in the standard Sun–Ketu order (indices 0…8).
    public static let allGrahas: [GrahaId] = [
        .sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu,
    ]

    /// Seven classical grahas (Sun–Saturn), indices 0…6.
    public static let sevenGrahas: [GrahaId] = [
        .sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn,
    ]

    /// Watery signs (Cancer, Scorpio, Pisces) — 0-based sign indices.
    /// Used by the Trushita (Lajjitadi) condition.
    public static let waterySigns: Set<Int> = [3, 7, 11]

    /// Classical combustion orbs (degrees of Sun elongation), direct motion.
    /// BPHS 45 says only "eclipsed by the Sun"; the orb table is the standard
    /// classical set.  Retrograde orbs differ and are handled by
    /// `VedicChartConditions.combustGrahas`.
    public static let combustionOrbs: [GrahaId: Double] = [
        .moon: 12.0, .mars: 17.0, .mercury: 14.0,
        .jupiter: 11.0, .venus: 10.0, .saturn: 15.0,
    ]

    /// Graha drishti (full sign aspects) — house distances that each graha
    /// aspects.  Used by the Lajjitadi aspect conditions.
    public static let grahaDrishtiDistances: [GrahaId: Set<Int>] = [
        .sun:     [7],
        .moon:    [7],
        .mars:    [4, 7, 8],
        .mercury: [7],
        .jupiter: [5, 7, 9],
        .venus:   [7],
        .saturn:  [3, 7, 10],
    ]

    /// Lajjita afflictors: planets and nodes that trigger Lajjita when
    /// conjunct in the 5th house (BPHS 45.11).
    public static let lajjitaAfflictors: Set<GrahaId> = [
        .rahu, .kethu, .sun, .saturn, .mars,
    ]
}
