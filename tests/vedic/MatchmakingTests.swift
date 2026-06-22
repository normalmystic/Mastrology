// Validation for Batch 9 (Kuta matchmaking). Pure nakshatra/sign classifications,
// checked for: known textbook classifications, score ranges within each kuta's
// max, and the documented score symmetries.

import Testing
@testable import Mastrology

@Suite("Matchmaking — kuta classifications & scores")
struct KutaTests {

    @Test("Gana classifies the canonical deva/nara/rakshasa stars")
    func ganaTypes() {
        #expect(Kuta.Gana.type(.Aswini) == .deva)
        #expect(Kuta.Gana.type(.Bharani) == .nara)
        #expect(Kuta.Gana.type(.Krittika) == .rakshasa)
 // Same gana → full 5.
        #expect(Kuta.Gana.score(male: .Aswini, female: .Pushya) == 5)
    }

    @Test("Nadi: same nadi penalised, different rewarded")
    func nadi() {
        #expect(Kuta.Nadi.type(.Aswini) == .vata)
        #expect(Kuta.Nadi.type(.Bharani) == .pitta)
        #expect(Kuta.Nadi.score(male: .Aswini, female: .Bharani) == 2) // different
        #expect(Kuta.Nadi.score(male: .Aswini, female: .Aridra) == 1)  // both vata
    }

    @Test("Rajju / Vedha / Gotra are 0 within the same group, 1 across")
    func binaryKutas() {
        #expect(Kuta.Rajju.score(male: .Rohini, female: .Hasta) == 0) // both kantha
        #expect(Kuta.Rajju.score(male: .Rohini, female: .Bharani) == 1)
        #expect(Kuta.Vedha.score(male: .Aswini, female: .Jyestha) == 0) // vedha pair
        #expect(Kuta.Vedha.score(male: .Aswini, female: .Rohini) == 1)
        #expect(Kuta.Gotra.score(male: .Aswini, female: .Pushya) == 0) // both marichi
    }

    @Test("Yoni animal and sex classifications")
    func yoni() {
        #expect(Kuta.NakshatraYoni.type(.Aswini) == .horse)
        #expect(Kuta.NakshatraYoni.type(.Bharani) == .elephant)
        #expect(Kuta.NakshatraYoni.type(.UttaraShada) == .mongoose)
        #expect(Kuta.NakshatraYoni.sex(.Aswini) == .male)
        #expect(Kuta.NakshatraYoni.sex(.Krittika) == .female)
        #expect(Kuta.NakshatraYoni.score(male: .Rohini, female: .Hasta) == 1)
        #expect(Kuta.NakshatraYoni.score(male: .Aswini, female: .Aswini) == 4)
    }

    @Test("Rasi yoni by sign and Vihanga dominator")
    func rasiYoniAndVihanga() {
        #expect(Kuta.RasiYoni.type(.capricorn) == .pakshi)
        #expect(Kuta.RasiYoni.type(.cancer) == .reptile)
        #expect(Kuta.RasiYoni.type(.aries) == .pasu)
        #expect(Kuta.RasiYoni.type(.gemini) == .nara)
        #expect(Kuta.Vihanga.dominator(male: .Aswini, female: .Aswini) == .equal)
    }

    @Test("All kuta scores stay within their declared maxima for every pair")
    func scoresWithinMax() {
        let stars = (1...27).map { Nakshatra27.Name(rawValue: $0)! }
        for m in stars {
            for f in stars {
                #expect((0...Kuta.Varna.maxScore).contains(Kuta.Varna.score(male: m, female: f)))
                #expect((0...Kuta.Gana.maxScore).contains(Kuta.Gana.score(male: m, female: f)))
                #expect((0...Kuta.Nadi.maxScore).contains(Kuta.Nadi.score(male: m, female: f)))
                #expect((0...Kuta.Rajju.maxScore).contains(Kuta.Rajju.score(male: m, female: f)))
                #expect((0...Kuta.Vedha.maxScore).contains(Kuta.Vedha.score(male: m, female: f)))
                #expect((0...Kuta.BhutaNakshatra.maxScore).contains(Kuta.BhutaNakshatra.score(male: m, female: f)))
                #expect((0...Kuta.Gotra.maxScore).contains(Kuta.Gotra.score(male: m, female: f)))
                #expect((0...4).contains(Kuta.NakshatraYoni.score(male: m, female: f)))
            }
        }
    }

    @Test("Ashtakoota north aggregate Matches golden golden sample")
    func ashtakootaNorthGolden() {
        let score = Ashtakoota.score(
            maleStar: .Rohini,
            malePada: 2,
            femaleStar: .Hasta,
            femalePada: 1,
            method: .north
        )

        #expect(score.score(for: .varna) == 1)
        #expect(score.score(for: .vasiya) == 0.5)
        #expect(score.score(for: .gana) == 6)
        #expect(score.score(for: .tara) == 0)
        #expect(score.score(for: .yoni) == 1)
        #expect(score.score(for: .maitri) == 5)
        #expect(score.score(for: .rasi) == 0)
        #expect(score.score(for: .nadi) == 8)
        #expect(score.total == 21.5)
        #expect(score.mandatory[.mahendra] == true)
        #expect(score.mandatory[.vedha] == true)
        #expect(score.mandatory[.rajju] == false)
        #expect(score.mandatory[.sthreeDheerga] == true)
    }

    @Test("Ashtakoota south aggregate Matches golden golden sample")
    func ashtakootaSouthGolden() {
        let score = Ashtakoota.score(
            maleStar: .Rohini,
            malePada: 2,
            femaleStar: .Hasta,
            femalePada: 1,
            method: .south
        )

        #expect(score.components.first { $0.component == .varna }?.matched == true)
        #expect(score.components.first { $0.component == .vasiya }?.matched == false)
        #expect(score.components.first { $0.component == .gana }?.matched == true)
        #expect(score.components.first { $0.component == .tara }?.matched == false)
        #expect(score.components.first { $0.component == .yoni }?.matched == true)
        #expect(score.components.first { $0.component == .maitri }?.matched == true)
        #expect(score.components.first { $0.component == .rasi }?.matched == true)
        #expect(score.components.first { $0.component == .nadi }?.matched == true)
        #expect(score.total == 7)
        #expect(score.mandatory[.minimumTamilPorutham] == false)
    }

    @Test("Ashtakoota score helpers expose components and mandatory status")
    func ashtakootaScoreHelpers() {
        let score = Ashtakoota.score(
            maleStar: .Rohini,
            malePada: 2,
            femaleStar: .Hasta,
            femalePada: 1,
            method: .south
        )

        #expect(score.scoreComponent(for: .varna)?.score == 1)
        #expect(score.matched(for: .vasiya) == false)
        #expect(score.matched(for: .rajju) == false)
        #expect(score.allMandatoryPassed == false)
    }

    @Test("Ashtakoota Rajju tables cover valid nakshatra partitions")
    func ashtakootaRajjuTableInvariants() {
        let allStars = Set(1...27)
        let limbStars = AshtakootaRajjuTables.limbGroups.flatMap { Array($0) }
        let nonHeadStars = AshtakootaRajjuTables.nonHeadGroups.reduce(into: Set<Int>()) { result, group in
            result.formUnion(group)
        }
        let orientedStars = (AshtakootaRajjuTables.aarogaGroups + AshtakootaRajjuTables.avarogaGroups)
            .flatMap { Array($0) }

        #expect(Set(limbStars) == allStars)
        #expect(limbStars.count == allStars.count)
        #expect(limbStars.allSatisfy { (1...27).contains($0) })
        #expect(Set(orientedStars) == nonHeadStars)
        #expect(orientedStars.count == nonHeadStars.count)

        for (limb, aaroga) in zip(AshtakootaRajjuTables.nonHeadGroups, AshtakootaRajjuTables.aarogaGroups) {
            #expect(aaroga.isSubset(of: limb))
            #expect(aaroga.count == 3)
            #expect(limb.subtracting(aaroga).count == 3)
        }
    }

    @Test("South Rajju uses corrected neck aaroga stars")
    func ashtakootaSouthRajjuNeckAarogaCorrection() {
        let sameNeckSameOrientation = Ashtakoota.score(
            maleStar: .Rohini, // star 4, corrected into neck aaroga
            malePada: 1,
            femaleStar: .Sravana, // star 22, neck aaroga in JHora
            femalePada: 1,
            method: .south
        )
        let sameNeckMixedOrientation = Ashtakoota.score(
            maleStar: .Hasta, // star 13, corrected into neck aaroga
            malePada: 1,
            femaleStar: .Swati, // star 15, neck avaroga
            femalePada: 1,
            method: .south
        )

        #expect(sameNeckSameOrientation.matched(for: .rajju) == false)
        #expect(sameNeckMixedOrientation.matched(for: .rajju) == true)
    }

    @Test("South Rajju correction changes only the intended neck pairs")
    func ashtakootaSouthRajjuCorrectionDeltaIsBounded() {
        let expectedChangedPairs: Set<String> = [
            "4-6", "6-4", "4-15", "15-4", "4-24", "24-4",
            "13-6", "6-13", "13-15", "15-13", "13-24", "24-13",
            "4-22", "22-4", "13-22", "22-13",
        ]
        var changedPairs: Set<String> = []

        for boy in 1...27 {
            for girl in 1...27 {
                let current = Ashtakoota.score(
                    maleStar: Nakshatra27.Name(rawValue: boy)!,
                    malePada: 1,
                    femaleStar: Nakshatra27.Name(rawValue: girl)!,
                    femalePada: 1,
                    method: .south
                ).matched(for: .rajju) ?? false
                if current != oldJHoraTypoSouthRajju(boy: boy, girl: girl) {
                    changedPairs.insert("\(boy)-\(girl)")
                }
            }
        }

        #expect(changedPairs == expectedChangedPairs)
    }

    private func oldJHoraTypoSouthRajju(boy: Int, girl: Int) -> Bool {
        let oldAaroga: Set<Int> = [413, 22, 3, 12, 21, 2, 11, 20, 1, 10, 19]
        if oldAaroga.contains(boy) != oldAaroga.contains(girl) {
            return true
        }
        return !AshtakootaRajjuTables.sameLimb(boy, girl)
    }

    @Test("Shared yoni table preserves Kuta and Ashtakoota scores")
    func sharedYoniTableConsistency() {
        let stars = (1...27).map { Nakshatra27.Name(rawValue: $0)! }
        for male in stars {
            for female in stars {
                let shared = MatchmakingYoniTables.score(male: male, female: female)
                #expect(Kuta.NakshatraYoni.score(male: male, female: female) == shared)
                #expect(Ashtakoota.score(
                    maleStar: male,
                    malePada: 1,
                    femaleStar: female,
                    femalePada: 1
                ).score(for: .yoni) == Double(shared))
            }
        }
    }

    @Test("Ashtakoota partner search scans stars and padas without CSV")
    func ashtakootaPartnerSearch() {
        let partners = Ashtakoota.matchingPartners(forMaleStar: .Rohini, malePada: 2, minimumScore: 18)

        #expect(!partners.isEmpty)
        #expect(partners.first?.star == .Aswini)
        #expect(partners.first?.pada == 1)
        #expect(partners.first?.score.total == 23.5)
    }

    @Test("Ashtakoota partner search applies mandatory filters")
    func ashtakootaPartnerSearchMandatoryFilters() {
        let unfiltered = Ashtakoota.matchingPartners(
            forMaleStar: .Rohini,
            malePada: 2,
            minimumScore: 0,
            method: .south
        )
        let rajjuFiltered = Ashtakoota.matchingPartners(
            forMaleStar: .Rohini,
            malePada: 2,
            minimumScore: 0,
            method: .south,
            requireRajju: true
        )
        let strictFiltered = Ashtakoota.matchingPartners(
            forMaleStar: .Rohini,
            malePada: 2,
            minimumScore: 0,
            method: .south,
            requireMahendra: true,
            requireRajju: true,
            requireSthreeDheerga: true
        )

        #expect(!rajjuFiltered.isEmpty)
        #expect(rajjuFiltered.count < unfiltered.count)
        #expect(rajjuFiltered.allSatisfy { $0.score.mandatory[.rajju] == true })
        #expect(strictFiltered.allSatisfy { match in
            match.score.mandatory[.mahendra] == true
                && match.score.mandatory[.rajju] == true
                && match.score.mandatory[.sthreeDheerga] == true
        })
    }
}
