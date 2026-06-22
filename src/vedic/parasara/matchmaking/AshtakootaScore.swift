import Foundation

/// JHora-style aggregate compatibility score.
///
/// This API produces north-Indian 36-point Ashtakoota scores or south-Indian
/// porutham factors on their native score scales.
public enum AshtakootaMethod: Sendable, Equatable {
    case north
    case south
}

public enum AshtakootaComponent: String, CaseIterable, Sendable, Equatable {
    case varna
    case vasiya
    case gana
    case tara
    case yoni
    case maitri
    case rasi
    case nadi
    case mahendra
    case vedha
    case rajju
    case sthreeDheerga
    case minimumTamilPorutham
}

public struct AshtakootaComponentScore: Sendable, Equatable {
    public let component: AshtakootaComponent
    public let score: Double
    public let maximum: Double
    public let matched: Bool?

    public init(component: AshtakootaComponent, score: Double, maximum: Double, matched: Bool? = nil) {
        self.component = component
        self.score = score
        self.maximum = maximum
        self.matched = matched
    }
}

public struct AshtakootaScore: Sendable, Equatable {
    public let method: AshtakootaMethod
    public let components: [AshtakootaComponentScore]
    public let total: Double
    public let maximum: Double
    public let mandatory: [AshtakootaComponent: Bool]

    public init(
        method: AshtakootaMethod,
        components: [AshtakootaComponentScore],
        total: Double,
        maximum: Double,
        mandatory: [AshtakootaComponent: Bool]
    ) {
        self.method = method
        self.components = components
        self.total = total
        self.maximum = maximum
        self.mandatory = mandatory
    }

    public func score(for component: AshtakootaComponent) -> Double? {
        scoreComponent(for: component)?.score
    }

    public func scoreComponent(for component: AshtakootaComponent) -> AshtakootaComponentScore? {
        components.first { $0.component == component }
    }

    public func matched(for component: AshtakootaComponent) -> Bool? {
        scoreComponent(for: component)?.matched ?? mandatory[component]
    }

    public var allMandatoryPassed: Bool {
        mandatory.values.allSatisfy { $0 }
    }
}

public struct AshtakootaPartnerMatch: Sendable, Equatable {
    public let star: Nakshatra27.Name
    public let pada: Int
    public let score: AshtakootaScore

    public init(star: Nakshatra27.Name, pada: Int, score: AshtakootaScore) {
        self.star = star
        self.pada = pada
        self.score = score
    }
}

public enum Ashtakoota {
    public static func score(
        maleStar: Nakshatra27.Name,
        malePada: Int,
        femaleStar: Nakshatra27.Name,
        femalePada: Int,
        method: AshtakootaMethod = .north
    ) -> AshtakootaScore {
        let context = Context(
            boyStar: maleStar.rawValue,
            boyPada: clampPada(malePada),
            girlStar: femaleStar.rawValue,
            girlPada: clampPada(femalePada),
            method: method
        )
        switch method {
        case .north: return northScore(context)
        case .south: return southScore(context)
        }
    }

    public static func matchingPartners(
        forMaleStar maleStar: Nakshatra27.Name,
        malePada: Int,
        minimumScore: Double = 18.0,
        method: AshtakootaMethod = .north,
        requireMahendra: Bool = false,
        requireVedha: Bool = false,
        requireRajju: Bool = false,
        requireSthreeDheerga: Bool = false
    ) -> [AshtakootaPartnerMatch] {
        Nakshatra27.Name.allCases.filter { $0 != .Unknown }.flatMap { star in
            (1...4).compactMap { pada -> AshtakootaPartnerMatch? in
                let result = score(maleStar: maleStar, malePada: malePada, femaleStar: star, femalePada: pada, method: method)
                guard result.total >= minimumScore else { return nil }
                if requireMahendra, result.mandatory[.mahendra] != true { return nil }
                if requireVedha, result.mandatory[.vedha] != true { return nil }
                if requireRajju, result.mandatory[.rajju] != true { return nil }
                if requireSthreeDheerga, result.mandatory[.sthreeDheerga] != true { return nil }
                return AshtakootaPartnerMatch(star: star, pada: pada, score: result)
            }
        }
    }

    private struct Context {
        let boyStar: Int
        let boyPada: Int
        let girlStar: Int
        let girlPada: Int
        let method: AshtakootaMethod

        var boyRasi: Int { Self.rasi(star: boyStar, pada: boyPada) }
        var girlRasi: Int { Self.rasi(star: girlStar, pada: girlPada) }
        var countFromGirl: Int { countStars(girlStar, boyStar) }
        var countFromBoy: Int { countStars(boyStar, girlStar) }

        private static func rasi(star: Int, pada: Int) -> Int {
            let nakshatraDuration = 360.0 / 27.0
            let padaDuration = nakshatraDuration / 4.0
            let longitude = Double(star - 1) * nakshatraDuration + Double(pada - 1) * padaDuration + 0.5 * padaDuration
            return Int(longitude / 30.0) + 1
        }
    }

    private static func northScore(_ c: Context) -> AshtakootaScore {
        let components = [
            AshtakootaComponentScore(component: .varna, score: varna(c), maximum: 1),
            AshtakootaComponentScore(component: .vasiya, score: vasiya(c), maximum: 2),
            AshtakootaComponentScore(component: .gana, score: gana(c), maximum: 6),
            AshtakootaComponentScore(component: .tara, score: tara(c), maximum: 3),
            AshtakootaComponentScore(component: .yoni, score: yoni(c), maximum: 4),
            AshtakootaComponentScore(component: .maitri, score: maitri(c), maximum: 5),
            AshtakootaComponentScore(component: .rasi, score: rasi(c), maximum: 7),
            AshtakootaComponentScore(component: .nadi, score: nadi(c), maximum: 8),
        ]
        let total = components.reduce(0.0) { $0 + $1.score }
        return AshtakootaScore(
            method: .north,
            components: components,
            total: total,
            maximum: 36,
            mandatory: mandatoryChecks(c, south: false)
        )
    }

    private static func southScore(_ c: Context) -> AshtakootaScore {
        let checks: [(AshtakootaComponent, Bool)] = [
            (.varna, varnaSouth(c)),
            (.vasiya, vasiyaSouth(c)),
            (.gana, ganaSouth(c)),
            (.tara, dinaSouth(c)),
            (.yoni, yoniSouth(c)),
            (.maitri, maitriSouth(c)),
            (.rasi, rasiSouth(c)),
            (.nadi, nadiSouth(c)),
            (.mahendra, mahendra(c)),
            (.vedha, vedha(c)),
            (.rajju, rajju(c, south: true)),
            (.sthreeDheerga, sthreeDheerga(c, south: true)),
        ]
        let scoring: Set<AshtakootaComponent> = [.tara, .gana, .mahendra, .sthreeDheerga, .yoni, .rasi, .maitri, .vasiya, .rajju, .vedha]
        let total = Double(checks.filter { scoring.contains($0.0) && $0.1 }.count)
        let components = checks.map { component, matched in
            AshtakootaComponentScore(component: component, score: matched ? 1 : 0, maximum: 1, matched: matched)
        }
        var mandatory = mandatoryChecks(c, south: true)
        mandatory[.minimumTamilPorutham] = mandatory[.rajju] == true
            && mandatory[.tara] == true
            && mandatory[.gana] == true
            && mandatory[.rasi] == true
            && mandatory[.yoni] == true
        return AshtakootaScore(method: .south, components: components, total: total, maximum: 10, mandatory: mandatory)
    }

    private static func mandatoryChecks(_ c: Context, south: Bool) -> [AshtakootaComponent: Bool] {
        [
            .mahendra: mahendra(c),
            .vedha: vedha(c),
            .rajju: rajju(c, south: south),
            .sthreeDheerga: sthreeDheerga(c, south: south),
        ]
    }

    private static func varna(_ c: Context) -> Double {
        let boy = vasiyaRasiList[c.boyRasi - 1]
        let girl = vasiyaRasiList[c.girlRasi - 1]
        return Double(varnaArray[girl][boy])
    }

    private static func varnaSouth(_ c: Context) -> Bool { varna(c) == 1 }

    private static func vasiya(_ c: Context) -> Double {
        vasiyaArray[vasiyaClass(rasi: c.girlRasi, pada: c.girlPada)][vasiyaClass(rasi: c.boyRasi, pada: c.boyPada)]
    }

    private static func vasiyaSouth(_ c: Context) -> Bool {
        vasiyaSouthList[c.girlRasi - 1].contains(c.boyRasi - 1)
    }

    private static func vasiyaClass(rasi: Int, pada: Int) -> Int {
        if [1, 2].contains(rasi) || (rasi == 9 && [3, 4].contains(pada)) || (rasi == 10 && [1, 2].contains(pada)) {
            return 0
        }
        if [3, 6, 7, 11].contains(rasi) || (rasi == 9 && [1, 2].contains(pada)) { return 1 }
        if [4, 12].contains(rasi) || (rasi == 10 && [3, 4].contains(pada)) { return 2 }
        if rasi == 5 { return 3 }
        return 4
    }

    private static func gana(_ c: Context) -> Double {
        Double(ganaArray[ganaClass(c.girlStar)][ganaClass(c.boyStar)])
    }

    private static func ganaSouth(_ c: Context) -> Bool {
        let boy = c.boyStar
        let girl = c.girlStar
        return (ganaSouthDeva.contains(boy) && ganaSouthDeva.contains(girl))
            || (ganaSouthManushya.contains(boy) && ganaSouthManushya.contains(girl))
            || (ganaSouthDeva.contains(boy) && ganaSouthManushya.contains(girl))
            || (ganaSouthManushya.contains(boy) && ganaSouthDeva.contains(girl))
            || (ganaSouthRakshasa.contains(boy) && ganaSouthRakshasa.contains(girl) && girl > 14)
    }

    private static func ganaClass(_ star: Int) -> Int {
        if [1, 5, 7, 8, 13, 15, 17, 22, 27].contains(star) { return 0 }
        if [2, 4, 6, 11, 12, 20, 21, 25, 26].contains(star) { return 1 }
        return 2
    }

    private static func tara(_ c: Context) -> Double {
        [c.countFromGirl, c.countFromBoy].reduce(0.0) { score, count in
            [3, 5, 7].contains(count % 9) ? score + 1.5 : score
        }
    }

    private static func dinaSouth(_ c: Context) -> Bool {
        let count = c.countFromBoy
        if [2, 4, 6, 8, 9, 11, 13, 15, 17, 18, 20, 21, 24, 25, 26].contains(count) { return true }
        if [12: [2, 3, 4], 14: [1, 2], 16: [1, 2, 4]].contains(where: { c.girlStar == $0.key && $0.value.contains(c.girlPada) }) {
            return true
        }
        if c.girlStar == c.boyStar {
            if [1, 3, 5, 10, 13, 15, 20, 23].contains(c.girlStar)
                && (c.girlRasi < c.boyRasi || c.girlPada < c.boyPada) { return true }
            if c.girlRasi != c.boyRasi && c.boyRasi < c.girlRasi { return true }
        }
        if c.girlRasi == c.boyRasi && c.boyStar < c.girlStar { return true }
        return [(4, 25), (7, 1), (8, 2), (10, 4), (12, 6), (13, 7), (14, 8), (17, 11), (21, 15), (25, 19), (26, 20), (27, 21)]
            .contains { $0 == (c.boyStar, c.girlStar) }
    }

    private static func yoni(_ c: Context) -> Double {
        Double(MatchmakingYoniTables.score(maleStar: c.boyStar, femaleStar: c.girlStar))
    }

    private static func yoniSouth(_ c: Context) -> Bool {
        !MatchmakingYoniTables.isSouthEnemy(maleStar: c.boyStar, femaleStar: c.girlStar)
    }

    private static func maitri(_ c: Context) -> Double {
        let girlLord = rasiAdhipathiMappings[c.girlRasi - 1]
        let boyLord = rasiAdhipathiMappings[c.boyRasi - 1]
        return rasiAdhipathiArray[girlLord][boyLord]
    }

    private static func maitriSouth(_ c: Context) -> Bool {
        let girlLord = rasiAdhipathiMappings[c.girlRasi - 1]
        let boyLord = rasiAdhipathiMappings[c.boyRasi - 1]
        return rasiAdhipathiArraySouth[girlLord][boyLord] == 1
    }

    private static func rasi(_ c: Context) -> Double {
        Double(rasiArray[c.girlRasi - 1][c.boyRasi - 1])
    }

    private static func rasiSouth(_ c: Context) -> Bool {
        countRasis(c.girlRasi, c.boyRasi) > 6
    }

    private static func nadi(_ c: Context) -> Double {
        Double(nadiArray[nadiMapping[c.boyStar - 1]][nadiMapping[c.girlStar - 1]])
    }

    private static func nadiSouth(_ c: Context) -> Bool { nadi(c) == 8 }

    private static func mahendra(_ c: Context) -> Bool {
        [4, 7, 10, 13, 16, 19, 22, 25].contains(c.countFromGirl)
    }

    private static func vedha(_ c: Context) -> Bool {
        ![19, 28, 37].contains(c.boyStar + c.girlStar)
    }

    private static func rajju(_ c: Context, south: Bool) -> Bool {
        if south {
            let boyAaroga = AshtakootaRajjuTables.isAaroga(c.boyStar)
            let girlAaroga = AshtakootaRajjuTables.isAaroga(c.girlStar)
            if (boyAaroga && !girlAaroga) || (girlAaroga && !boyAaroga) { return true }
        }
        return !AshtakootaRajjuTables.sameLimb(c.boyStar, c.girlStar)
    }

    private static func sthreeDheerga(_ c: Context, south: Bool) -> Bool {
        c.countFromGirl > (south ? 7 : 13)
    }

    private static func countStars(_ from: Int, _ to: Int) -> Int {
        ((to - from + 27) % 27) + 1
    }

    private static func countRasis(_ from: Int, _ to: Int) -> Int {
        ((to - from + 12) % 12) + 1
    }

    private static func clampPada(_ pada: Int) -> Int {
        max(1, min(4, pada))
    }

    private static let vasiyaRasiList = [1, 3, 2, 0, 1, 3, 2, 0, 1, 3, 2, 0]
    private static let varnaArray = [[1, 0, 0, 0], [1, 1, 0, 0], [1, 1, 1, 0], [1, 1, 1, 1]]
    private static let vasiyaArray = [
        [2.0, 0.5, 1.0, 0.0, 2.0],
        [0.5, 2.0, 0.0, 0.0, 0.0],
        [1.0, 0.0, 2.0, 2.0, 2.0],
        [0.0, 0.0, 2.0, 2.0, 0.0],
        [1.0, 0.0, 1.0, 0.0, 2.0],
    ]
    private static let vasiyaSouthList = [[4, 7], [3, 6], [5], [7, 8], [6], [2, 11], [5, 9], [3], [11], [0, 10], [0], [9]]
    private static let ganaArray = [[6, 6, 0], [5, 6, 0], [1, 0, 6]]
    private static let ganaSouthDeva: Set<Int> = [1, 5, 7, 8, 13, 15, 17, 22, 27]
    private static let ganaSouthManushya: Set<Int> = [2, 4, 6, 8, 11, 12, 20, 21, 25, 26]
    private static let ganaSouthRakshasa: Set<Int> = [3, 9, 10, 14, 16, 18, 19, 23, 24]
    private static let rasiAdhipathiMappings = [2, 5, 3, 1, 0, 3, 5, 2, 4, 6, 6, 4]
    private static let rasiAdhipathiArray = [
        [5.0, 5.0, 5.0, 4.0, 5.0, 0.0, 0.0],
        [5.0, 5.0, 4.0, 1.0, 4.0, 0.5, 0.5],
        [5.0, 4.0, 5.0, 0.5, 5.0, 3.0, 0.5],
        [4.0, 1.0, 0.5, 5.0, 0.5, 5.0, 4.0],
        [5.0, 4.0, 5.0, 0.5, 5.0, 0.5, 3.0],
        [0.0, 0.5, 3.0, 5.0, 0.5, 5.0, 5.0],
        [0.0, 0.5, 0.5, 4.0, 3.0, 5.0, 5.0],
    ]
    private static let rasiAdhipathiArraySouth = [[0, 0, 0, 0, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0], [0, 0, 0, 1, 0, 1, 0], [0, 1, 1, 0, 1, 1, 1], [1, 1, 0, 1, 0, 1, 1], [0, 0, 1, 1, 1, 0, 1], [0, 0, 0, 1, 1, 1, 0]]
    private static let rasiArray = [
        [7, 0, 7, 7, 0, 0, 7, 0, 0, 7, 7, 0],
        [0, 7, 0, 7, 7, 0, 0, 7, 0, 0, 7, 7],
        [7, 0, 7, 0, 7, 7, 0, 0, 7, 0, 0, 7],
        [7, 7, 0, 7, 0, 7, 7, 0, 0, 7, 0, 0],
        [0, 7, 7, 0, 7, 0, 7, 7, 0, 0, 7, 0],
        [0, 0, 7, 7, 0, 7, 0, 7, 7, 0, 0, 7],
        [7, 0, 0, 7, 7, 0, 7, 0, 7, 7, 0, 0],
        [0, 7, 0, 0, 7, 7, 0, 7, 0, 7, 7, 0],
        [0, 0, 7, 0, 0, 7, 7, 0, 7, 0, 7, 7],
        [7, 0, 0, 7, 0, 0, 7, 7, 0, 7, 0, 7],
        [7, 7, 0, 7, 7, 0, 0, 7, 7, 0, 7, 0],
        [0, 7, 7, 0, 0, 7, 0, 0, 7, 7, 0, 7],
    ]
    private static let nadiMapping = [0, 1, 2, 2, 1, 0, 0, 1, 2, 2, 1, 0, 0, 1, 2, 2, 1, 0, 0, 1, 2, 2, 1, 0, 0, 1, 2]
    private static let nadiArray = [[0, 8, 8], [8, 0, 8], [8, 8, 0]]
}
