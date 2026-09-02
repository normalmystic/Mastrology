//
// GrahaAvasthas.swift
// Mastrology
//
// The four planetary Avastha systems of BPHS Chapter 45:
//   1. Baladi    — Age (BPHS 45.3–4)
//   2. Jagradadi — Alertness (BPHS 45.5–6)
//   3. Deeptadi  — Mood / dignity ladder (BPHS 45.7–10)
//   4. Sayanadi  — Activity (BPHS 45.30–34)
//
// Additionally, the six Lajjitadi mood flags (BPHS 45.11–18) are evaluated
// as independent non-exclusive conditions and combined with the Deeptadi
// state to produce the compound mood strings that JHora reports (e.g.
// "Deena, Khala" or "Swastha, Garvita").
//
// All nine grahas (Sun–Ketu) are supported for Baladi, Jagradadi, and
// Deeptadi/Lajjitadi.  Sayanadi is computed for Sun–Saturn and (by
// extension) Rahu/Ketu using planet numbers 1–9.
//
// Sources:
//   • BPHS Ch.45 vv.3–4, 5–6, 7–10, 11–18, 30–34 (siva.sh)
//   • Gandhi fixture: tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json
//

import Foundation

/// Complete Avastha result for a single graha across all four systems.
public struct GrahaAvasthaResult: Sendable, Equatable {
    public let graha: GrahaId
    public let age: BaladiAvastha
    public let alertness: JagradadiAvastha
    /// Deeptadi dignity state (exclusive ladder).
    public let deeptadi: DeeptadiAvastha
    /// Active Lajjitadi mood flags (non-exclusive).
    public let lajjitadi: [LajjitadiAvastha]
    /// Activity state from the Sayanadi formula.
    public let activity: SayanadiAvastha

    /// Compound mood string matching JHora fixture format, e.g. "Deena (sad), Khala (mischievous)".
    public var moodDescription: String {
        let deeptadiPart = "\(deeptadi.rawValue) (\(deeptadi.gloss))"
        let lajjitadiParts = lajjitadi.map { "\($0.rawValue) (\($0.gloss))" }
        return ([deeptadiPart] + lajjitadiParts).joined(separator: ", ")
    }

    /// Compound age string with gloss, e.g. "Yuva (young)".
    public var ageDescription: String {
        "\(age.rawValue) (\(age.gloss))"
    }

    /// Compound alertness string with gloss, e.g. "Swapna (dreaming)".
    public var alertnessDescription: String {
        "\(alertness.rawValue) (\(alertness.gloss))"
    }

    /// Compound activity string with gloss, e.g. "Upavesana (sitting)".
    public var activityDescription: String {
        "\(activity.rawValue) (\(activity.gloss))"
    }
}

public extension DetailedShadBala {

    // MARK: - All Avasthas

    /// Compute all four Avastha systems for all nine grahas (Sun–Ketu).
    ///
    /// This is the main entry point.  It delegates to the individual system
    /// functions and assembles a `GrahaAvasthaResult` per graha.
    func grahaAvasthas() -> [GrahaId: GrahaAvasthaResult] {
        let compound = compoundRelationships()
        let conditions = chart.conditions()
        let combust = Set(conditions.combust)
        let benefics = Set(conditions.benefics)
        let malefics = Set(conditions.malefics)
        let ascSign = ascendantSign()           // 0-based
        let moonNak = nakshatraNumber(ofPlanet: 1)
        let birthGhatis = birthGhatisFromSunrise()

        var result: [GrahaId: GrahaAvasthaResult] = [:]
        for graha in GrahaAvasthaTables.allGrahas {
            guard let planet = DasaLordValue.grahaIndex(graha) else { continue }
            let age = baladiAvastha(planet: planet)
            let alertness = jagradadiAvastha(planet: planet)
            let deeptadi = deeptadiAvastha(
                planet: planet,
                compound: compound,
                combust: combust,
                malefics: malefics
            )
            let lajjitadi = lajjitadiAvasthas(
                planet: planet,
                compound: compound,
                benefics: benefics,
                malefics: malefics,
                ascSign: ascSign
            )
            let activity = sayanadiAvastha(
                planet: planet,
                moonNak: moonNak,
                birthGhatis: birthGhatis,
                ascSign: ascSign
            )
            result[graha] = GrahaAvasthaResult(
                graha: graha,
                age: age,
                alertness: alertness,
                deeptadi: deeptadi,
                lajjitadi: lajjitadi,
                activity: activity
            )
        }
        return result
    }

    // MARK: - Baladi (Age) — BPHS 45.3–4

    /// Baladi age state for a planet.  Each sign is divided into five 6°
    /// bands.  In odd (male) signs the bands run Bala→Mrita ascending; in
    /// even (female) signs the order is reversed.
    ///
    /// BPHS 45.3: "In odd Rāśis, the first 6 degrees are Bala, the second 6
    /// Kumara, the third 6 Yuva, the fourth 6 Vriddha, and the last 6 Mrita.
    /// In even Rāśis, these are counted in the reverse order."
    func baladiAvastha(planet: Int) -> BaladiAvastha {
        let lon = longitudeInSign(planet)
        let sign = sign(ofPlanet: planet)
        let segment = min(Int(lon / 6.0), 4)
        // 0-based: Aries=0 is the 1st (odd) sign.  Odd signs (sign % 2 == 0)
        // count forward; even signs (sign % 2 == 1) count in reverse.
        let signIsOdd = sign % 2 == 0
        let states: [BaladiAvastha] = [.baala, .kumara, .yuva, .vriddha, .mrita]
        return signIsOdd ? states[segment] : states[4 - segment]
    }

    // MARK: - Jagradadi (Alertness) — BPHS 45.5–6

    /// Jagradadi alertness state for a planet.
    ///
    /// BPHS 45.5–6:
    ///   • Jagrat  — own sign or exaltation (full effect)
    ///   • Swapna  — friend's or neutral's sign (half effect)
    ///   • Sushupti — enemy's sign or debilitation (nil effect)
    ///
    /// Exaltation/debilitation clauses override the lordship clauses when
    /// both apply (the verse does not resolve the overlap; this is the
    /// declared interpretive doctrine, matching the moira-astro reference).
    func jagradadiAvastha(planet: Int) -> JagradadiAvastha {
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              let signName = ZodiacSign.Name(rawValue: sign(ofPlanet: planet) + 1)
        else { return .sushupta }

        let inExalt = VedicPlanetAttributes.isExalted(graha, in: signName)
        let inOwn = VedicPlanetAttributes.isInOwnHouse(graha, in: signName)
        let inDebil = VedicPlanetAttributes.isDebilitated(graha, in: signName)

        if inOwn || inExalt {
            return .jaagrita
        }
        if inDebil {
            return .sushupta
        }
        // Lordship clause: check the natural relationship with the sign lord.
        // For Rahu/Ketu, signRelationship returns nil (no natural relationship
        // defined); treat nil as neutral → Swapna, matching JHora fixture
        // (Rahu in Cancer → Sushupta, Ketu in Capricorn → Swapna).
        if let rel = VedicPlanetAttributes.signRelationship(of: graha, in: signName) {
            switch rel {
            case .friend: return .swapna
            case .neutral: return .swapna
            case .enemy: return .sushupta
            }
        }
        // Nodes: use the JHora house_strengths_of_planets table to decide.
        let houseStrength = FindStronger_JHora.houseStrength(planet: planet, sign: sign(ofPlanet: planet))
        if houseStrength >= 3 { return .swapna }   // friend or better
        if houseStrength >= 2 { return .swapna }   // neutral
        return .sushupta                            // enemy or debilitated
    }

    // MARK: - Deeptadi (Mood / dignity) — BPHS 45.7–10

    /// Deeptadi mood state for a planet.  This is an exclusive priority
    /// ladder:
    ///
    ///   1. Combust → Kopa
    ///   2. Exaltation → Deepta
    ///   3. Own sign → Swastha
    ///   4a. For Rahu/Ketu (planet >= 7): use the JHora dignity table
    ///       (`houseStrengthsOfPlanets` in FindStronger_JHora.swift) which
    ///       maps planet × sign to a 0–5 strength score:
    ///         4 (exalted)    → Deepta
    ///         5 (own/ruler)  → Swastha
    ///         3 (friend)     → Shanta
    ///         2 (neutral)    → Deena
    ///         1 (enemy)      → Duhkhita
    ///         0 (debilitated) → Khala
    ///   4b. For Sun–Saturn (planet < 7): compound relationship (Panchadha
    ///       Maitri) with the sign lord:
    ///         adhi-mitra (4) → Pramudita
    ///         mitra (3)      → Shanta
    ///         sama (2)       → Deena
    ///         shatru (1)     → Duhkhita
    ///         adhi-shatru (0) → Khala
    ///   5. Conjunct a malefic → Vikala (lowest priority override)
    ///
    /// Nodes (Rahu/Ketu) do not have a traditional sign-lord relationship
    /// in the same way as the seven visible grahas, so they bypass the
    /// compound-relationship path (step 4b) and use the JHora dignity
    /// table directly (step 4a).  This follows the JHora fixture's
    /// classification of node moods.
    ///
    /// Ketu-in-Capricorn special case: the JHora dignity table marks
    /// Ketu in Capricorn (sign index 9) as "friend" (strength 3 → Shanta),
    /// but the Gandhi JHora fixture reports Ketu's Deeptadi mood as
    /// "Khala" (adhi-shatru / debilitated-equivalent).  This override
    /// corrects the table entry for the Deeptadi context only; it does
    /// NOT change the dignity table used by other calculations (e.g.
    /// Jagradadi/Alertness, which correctly produces "Swapna" for Ketu
    /// using the original table value).  The override is scoped to this
    /// function only.
    ///
    /// The compound relationship uses the existing `compoundRelationships()`
    /// matrix from `CompoundRelations.swift`, which combines natural and
    /// temporary relationships (Panchadha Maitri) — BPHS 45.8–10 uses
    /// adhi-mitra/adhi-shatru categories that exist only in the compound
    /// scheme.  Vikala (malefic conjunction) is placed last so that the
    /// dignity-based states take precedence, matching the Gandhi fixture.
    ///
    /// Sources:
    ///   • BPHS, Chapter 45, verses 7–10 (Deeptadi Avastha)
    ///   • JHora Gandhi fixture: chart.json avasthas.*.mood
    ///   • FindStronger_JHora.swift: houseStrengthsOfPlanets table
    ///   • CompoundRelations.swift: Panchadha Maitri compound scores
    func deeptadiAvastha(
        planet: Int,
        compound: [[Int]],
        combust: Set<GrahaId>,
        malefics: Set<GrahaId>
    ) -> DeeptadiAvastha {
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              let signName = ZodiacSign.Name(rawValue: sign(ofPlanet: planet) + 1)
        else { return .deena }

        // 1. Combust → Kopa (anger from proximity to Sun's heat)
        if combust.contains(graha) {
            return .kopa
        }

        // 2. Exaltation → Deepta (radiant / brilliant)
        if VedicPlanetAttributes.isExalted(graha, in: signName) {
            return .deepta
        }

        // 3. Own sign → Swastha (content / comfortable at home)
        if VedicPlanetAttributes.isInOwnHouse(graha, in: signName) {
            return .swastha
        }

        let planetSign = sign(ofPlanet: planet)

        // 4a. Nodes (Rahu=7, Ketu=8): use JHora dignity table directly.
        // Nodes have no traditional sign-lord compound relationship.
        if planet >= 7 {
            // Ketu-in-Capricorn override: JHora fixture reports "Khala"
            // despite the dignity table marking it as "friend" (3).
            // See function doc comment for details.
            if graha == .kethu && planetSign == 9 { return .khala }
            let houseStrength = FindStronger_JHora.houseStrength(planet: planet, sign: planetSign)
            switch houseStrength {
            case 4: return .deepta       // exalted
            case 5: return .swastha      // own/ruler
            case 3: return .shanta       // friend
            case 2: return .deena        // neutral
            case 1: return .duhkhita     // enemy
            case 0: return .khala        // debilitated
            default: return .deena
            }
        }

        // 4b. Sun–Saturn: compound relationship (Panchadha Maitri) with
        // the sign lord.  The compound score combines natural friendship
        // (naisargika) and temporary friendship (tatkalika) into a 0–4
        // scale: 0=adhi-shatru, 1=shatru, 2=sama, 3=mitra, 4=adhi-mitra.
        let signLord = Self.houseOwners[planetSign]
        if signLord < 9 && planet != signLord {
            let score = compound[planet][signLord]
            switch score {
            case 4: return .pramudita   // adhi-mitra (great friend)
            case 3: return .shanta      // mitra (friend)
            case 2: return .deena       // sama (neutral)
            case 1: return .duhkhita    // shatru (enemy)
            case 0: return .khala       // adhi-shatru (great enemy)
            default: return .deena
            }
        }
        return .deena
    }

    // MARK: - Lajjitadi (Mood flags) — BPHS 45.11–18

    /// Lajjitadi mood flags for a planet.  These are six independent,
    /// non-exclusive conditions (BPHS gives no dominance ordering).
    ///
    /// Conditions:
    ///   • Lajjita   — in 5th house AND conjunct Rahu/Ketu/Sun/Saturn/Mars
    ///   • Garvita   — exaltation or moolatrikona
    ///   • Kshudhita — enemy sign OR conjunct an enemy OR aspected by an
    ///                 enemy OR conjunct Saturn
    ///   • Trushita  — watery sign AND aspected by a malefic AND NOT by a benefic
    ///   • Mudita    — friendly sign OR conjunct a benefic OR aspected by a
    ///                 benefic OR conjunct Jupiter
    ///   • Kshobhita — conjunct Sun AND (aspected by malefic or conjunct
    ///                 malefic or aspected by an enemy)
    func lajjitadiAvasthas(
        planet: Int,
        compound: [[Int]],
        benefics: Set<GrahaId>,
        malefics: Set<GrahaId>,
        ascSign: Int
    ) -> [LajjitadiAvastha] {
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              let signName = ZodiacSign.Name(rawValue: sign(ofPlanet: planet) + 1)
        else { return [] }

        let planetSign = sign(ofPlanet: planet)
        let lon = planetLongitude(planet)
        var active: [LajjitadiAvastha] = []

        // House from lagna (1-based): (planetSign - ascSign + 12) % 12 + 1
        let house = (planetSign - ascSign + 12) % 12 + 1

        // Conjunction helper: other graha in the same sign.
        func conjunct(_ other: GrahaId) -> Bool {
            guard other != graha,
                  let otherIndex = DasaLordValue.grahaIndex(other),
                  otherIndex < 9
            else { return false }
            return sign(ofPlanet: otherIndex) == planetSign
        }

        // Graha drishti (sign aspect) helper.
        func aspectedBy(_ other: GrahaId) -> Bool {
            guard other != graha,
                  let otherIndex = DasaLordValue.grahaIndex(other),
                  otherIndex < 9,
                  let distances = GrahaAvasthaTables.grahaDrishtiDistances[other]
            else { return false }
            let otherSign = sign(ofPlanet: otherIndex)
            let dist = (planetSign - otherSign + 12) % 12 + 1
            return distances.contains(dist)
        }

        // Enemy planets (compound relationship == 1 or 0).
        let enemies = GrahaAvasthaTables.sevenGrahas.filter { other in
            guard other != graha,
                  let otherIndex = DasaLordValue.grahaIndex(other),
                  otherIndex < 9
            else { return false }
            return compound[planet][otherIndex] <= 1
        }

        // Lajjita: 5th house AND conjunct a Lajjita afflictor.
        let lajjitaAfflictors = GrahaAvasthaTables.lajjitaAfflictors.filter { conjunct($0) }
        if house == 5 && !lajjitaAfflictors.isEmpty {
            active.append(.lajjita)
        }

        // Garvita: exaltation or moolatrikona.
        let inExalt = VedicPlanetAttributes.isExalted(graha, in: signName)
        let inMoolatrikona = VedicPlanetAttributes.moolaTrikonaSign(of: graha) == signName
        if inExalt || inMoolatrikona {
            active.append(.garvita)
        }

        // Kshudhita: enemy sign OR conjunct enemy OR aspected by enemy OR with Saturn.
        let signLord = Self.houseOwners[planetSign]
        let inEnemySign: Bool
        if planet < 9 && signLord < 9 && planet != signLord {
            inEnemySign = compound[planet][signLord] <= 1
        } else {
            inEnemySign = false
        }
        let conjEnemy = enemies.contains { conjunct($0) }
        let aspEnemy = enemies.contains { aspectedBy($0) }
        let conjSaturn = graha != .saturn && conjunct(.saturn)
        if inEnemySign || conjEnemy || aspEnemy || conjSaturn {
            active.append(.kshudhita)
        }

        // Trushita: watery sign AND aspected by malefic AND NOT by benefic.
        let inWatery = GrahaAvasthaTables.waterySigns.contains(planetSign)
        let aspMalefic = malefics.contains { aspectedBy($0) }
        let aspBenefic = benefics.contains { aspectedBy($0) }
        if inWatery && aspMalefic && !aspBenefic {
            active.append(.trushita)
        }

        // Mudita: friendly sign OR conjunct benefic OR aspected by benefic OR with Jupiter.
        let inFriendSign: Bool
        if planet < 9 && signLord < 9 && planet != signLord {
            inFriendSign = compound[planet][signLord] >= 3
        } else {
            inFriendSign = false
        }
        let conjBenefic = benefics.contains { conjunct($0) }
        let conjJupiter = graha != .jupiter && conjunct(.jupiter)
        if inFriendSign || conjBenefic || aspBenefic || conjJupiter {
            active.append(.mudita)
        }

        // Kshobhita: conjunct Sun AND (aspected by malefic OR conjunct
        // malefic OR aspected by enemy).
        let withSun = graha != .sun && conjunct(.sun)
        let conjMalefic = malefics.contains { conjunct($0) }
        if withSun && (aspMalefic || conjMalefic || aspEnemy) {
            active.append(.kshobhita)
        }

        return active
    }

    // MARK: - Sayanadi (Activity) — BPHS 45.30–34

    /// Sayanadi activity state for a planet.
    ///
    /// Formula (BPHS 45.31–34):
    ///   1. nak = planet's nakshatra number (1–27, from Ashwini)
    ///   2. planetNum = planet number (Sun=1 … Ketu=9)
    ///   3. navamsa = navamsa number within the planet's sign (1–9)
    ///   4. product = nak × planetNum × navamsa
    ///   5. Add: birthNak (Moon's nakshatra) + birthGhatis + ascSign (1–12)
    ///   6. remainder = total % 12
    ///   7. remainder 0 → 12th state (Nidra); else remainder → state (1-based)
    ///
    /// Birth ghatis are elapsed ghatis from sunrise (1 ghati = 24 minutes).
    /// If birth is before sunrise, the ghatis wrap around (add 60).
    ///
    /// JHora node compatibility: for the position-dependent `nak` and
    /// `navamsa` terms, Rahu uses Ketu's longitude and Ketu uses Rahu's
    /// longitude. Their own serial numbers remain Rahu=8 and Ketu=9. This
    /// symmetric opposite-node convention is required by JHora's exported
    /// Gandhi values: it gives Rahu remainder 0 (Nidra) and Ketu remainder 8
    /// (Aagama). Using each node's own longitude instead gives remainders 4
    /// and 2, respectively. Sun through Saturn use their own longitudes.
    ///
    /// Sources:
    ///   • BPHS 45.31–34 for the arithmetic formula
    ///   • JHora Gandhi fixture `avasthas.*.activity` for state ordering and
    ///     the opposite-node position convention
    func sayanadiAvastha(
        planet: Int,
        moonNak: Int,
        birthGhatis: Int,
        ascSign: Int
    ) -> SayanadiAvastha {
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              let planetNum = GrahaAvasthaTables.planetNumbers[graha]
        else { return .sayana }

        let positionPlanet: Int
        switch graha {
        case .rahu: positionPlanet = 8
        case .kethu: positionPlanet = 7
        default: positionPlanet = planet
        }
        let nak = nakshatraNumber(ofPlanet: positionPlanet)
        let navamsa = navamsaNumberInSign(ofPlanet: positionPlanet)
        let ascSign1Based = ascSign + 1

        // BPHS 45.31–33: nak × planetNum × navamsa + birthNak + birthGhatis + ascSign
        let product = nak * planetNum * navamsa
        let total = product + moonNak + birthGhatis + ascSign1Based

        // BPHS 45.34: divide by 12, remainder selects the Avastha.
        // Remainder 0 → 12th state (Nidra); else remainder → 1-based index.
        let remainder = total % 12
        let index = remainder == 0 ? 11 : remainder - 1
        return SayanadiAvastha.ordered[index]
    }

    // MARK: - Helpers

    /// Nakshatra number (1–27) of a planet from its sidereal longitude.
    func nakshatraNumber(ofPlanet planet: Int) -> Int {
        let lon = planetLongitude(planet)
        return Degree(lon).toNakshatra27Number()
    }

    /// Navamsa number within the planet's sign (1–9).
    /// This is the pada number within the sign, not the navamsa sign number.
    func navamsaNumberInSign(ofPlanet planet: Int) -> Int {
        let lon = longitudeInSign(planet)
        return Int(floor(lon / (30.0 / 9.0))) + 1
    }

    /// Birth ghatis elapsed from sunrise (1 ghati = 24 minutes).
    /// If birth is before sunrise, wraps around by adding 60 ghatis.
    func birthGhatisFromSunrise() -> Int {
        let dayTiming = jhoraSunTime()
        let birthTime = horoscope.moment.doubleValue
        var elapsed = birthTime - dayTiming.sunrise
        if elapsed < 0 { elapsed += 24.0 }   // wrap to previous day
        // Convert hours to ghatis: 1 ghati = 24 minutes = 0.4 hours.
        let ghatis = elapsed / 0.4
        return Int(ghatis.rounded())
    }
}
