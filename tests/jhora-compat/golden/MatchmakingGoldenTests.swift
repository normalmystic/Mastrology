// GOLDEN classifications from JHora: horoscope/match/compatibility.py::Ashtakoota
//
// JHora's Ashtakoota is a *different* matchmaking framework from the reference
// Kuta system (different score scales and rules), so total scores are not
// comparable. However the underlying per-nakshatra attribute partitions — gana,
// nadi, yoni animal, rajju limb and the vedha partner pairs — are shared
// classical concepts. Agreement here proves the nakshatra-attribute
// tables are astrologically correct, not merely Aligned with the reference source.
//
// Nakshatra numbering is 1-based (Aswini = 1 … Revati = 27), matching
// Nakshatra27.Name.rawValue.

import Testing
@testable import Mastrology

@Suite("Matchmaking — JHora nakshatra-attribute golden classifications")
struct MatchmakingGoldenTests {

    private let stars = Nakshatra27.Name.allCases.filter { $0 != .Unknown }

    private func number(_ n: Nakshatra27.Name) -> Int { n.rawValue }

    @Test("Gana partition Matches golden _find_gana")
    func gana() {
 // JHora deva/manushya/rakshasa groups (1-indexed).
        let deva: Set = [1, 5, 7, 8, 13, 15, 17, 22, 27]
        let nara: Set = [2, 4, 6, 11, 12, 20, 21, 25, 26]
        for n in stars {
            let expected: Kuta.Gana.Category =
                deva.contains(number(n)) ? .deva : nara.contains(number(n)) ? .nara : .rakshasa
            #expect(Kuta.Gana.type(n) == expected, "gana for \(n)")
        }
    }

    @Test("Nadi partition Matches golden naadi_porutham bvk")
    func nadi() {
 // JHora bvk = [0,1,2,2,1,0,...]; 0 = vata, 1 = pitta, 2 = sleshma.
        let vata: Set = [1, 6, 7, 12, 13, 18, 19, 24, 25]
        let pitta: Set = [2, 5, 8, 11, 14, 17, 20, 23, 26]
        for n in stars {
            let expected: Kuta.Nadi.Category =
                vata.contains(number(n)) ? .vata : pitta.contains(number(n)) ? .pitta : .sleshma
            #expect(Kuta.Nadi.type(n) == expected, "nadi for \(n)")
        }
    }

    @Test("Yoni animal Matches golden yoni_mappings")
    func yoni() {
 // JHora yoni_mappings (1-indexed nak → animal). Deer == hare here.
        let animal: [Int: Kuta.NakshatraYoni.Animal] = [
            1: .horse, 2: .elephant, 3: .sheep, 4: .serpent, 5: .serpent, 6: .dog,
            7: .cat, 8: .sheep, 9: .cat, 10: .rat, 11: .rat, 12: .cow, 13: .buffalo,
            14: .tiger, 15: .buffalo, 16: .tiger, 17: .hare, 18: .hare, 19: .dog,
            20: .monkey, 21: .mongoose, 22: .monkey, 23: .lion, 24: .horse,
            25: .lion, 26: .cow, 27: .elephant,
        ]
        for n in stars {
            #expect(Kuta.NakshatraYoni.type(n) == animal[number(n)], "yoni for \(n)")
        }
    }

    @Test("Rajju limb partition Matches golden rajju groups")
    func rajju() {
 // JHora head/neck/stomach/waist/foot rajju lists (1-indexed).
        let head: Set = [5, 14, 23]
        let neck: Set = [4, 6, 13, 15, 22, 24]
        let stomach: Set = [3, 7, 12, 16, 21, 25]
        let waist: Set = [2, 8, 11, 17, 20, 26]
        for n in stars {
            let k = number(n)
            let expected: Kuta.Rajju.Category =
                head.contains(k) ? .siro
                : neck.contains(k) ? .kantha
                : stomach.contains(k) ? .kukshi
                : waist.contains(k) ? .kati
                : .pada
            #expect(Kuta.Rajju.type(n) == expected, "rajju for \(n)")
        }
    }

    @Test("Vedha partner pairs match golden's classical vedha_pair list")
    func vedha() {
 // JHora's intended classical pairs (its commented `vedha_pair`); the
 // active sum-rule code `bn+gn in [19,28,37]` has collision false-positives
 // (e.g. Krittika+P.Bhadra=28), so we validate the true partner table.
        let pairs: [(Int, Int)] = [
            (1, 18), (2, 17), (3, 16), (4, 15), (5, 23), (6, 22), (7, 21),
            (8, 20), (9, 19), (10, 27), (11, 26), (12, 25), (13, 24),
        ]
        let byNumber = Dictionary(uniqueKeysWithValues: stars.map { (number($0), $0) })
        for (a, b) in pairs {
 // Vedha partners share a category (score 0 = afflicted).
            #expect(Kuta.Vedha.type(byNumber[a]!) == Kuta.Vedha.type(byNumber[b]!),
                    "vedha pair \(a)-\(b) should share a category")
            #expect(Kuta.Vedha.score(male: byNumber[a]!, female: byNumber[b]!) == 0)
        }
 // Chittra (14) is its own vedha.
        #expect(Kuta.Vedha.type(byNumber[14]!) == .chi)
    }
}
