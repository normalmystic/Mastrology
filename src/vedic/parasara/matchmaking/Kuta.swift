//
// matching. Each is a pure classification of a nakshatra (or sign) plus a
// pairwise score. This is the individual-factor API; `Ashtakoota` is the
// separate JHora-style aggregate score and uses a different scoring scale.

import Foundation

public enum Kuta {

    private typealias Star = Nakshatra27.Name

 // MARK: - Varna (KutaVarna, max 2)
    public enum Varna {
        public enum Category { case brahmana, kshatriya, vaishya, sudra, anuloma, pratiloma }

        public static let maxScore = 2

        public static func type(_ n: Nakshatra27.Name) -> Category {
            switch n.rawValue % 6 {
            case 1: return .brahmana
            case 2: return .kshatriya
            case 3: return .vaishya
            case 4: return .sudra
            case 5: return .anuloma
            default: return .pratiloma   // 0 and 6
            }
        }

        public static func score(male m: Nakshatra27.Name, female f: Nakshatra27.Name) -> Int {
            let em = type(m), ef = type(f)
            if em == ef { return 2 }
            if em == .brahmana, [.kshatriya, .vaishya, .sudra].contains(ef) { return 1 }
            if em == .kshatriya, [.vaishya, .sudra].contains(ef) { return 1 }
            if em == .vaishya, ef == .sudra { return 1 }
            if em == .anuloma, ef != .pratiloma { return 1 }
            if ef == .anuloma, em != .anuloma { return 1 } // faithful to Reference (note: asymmetric)
            return 0
        }
    }

 // MARK: - Gana (KutaGana, max 5)
    public enum Gana {
        public enum Category { case deva, nara, rakshasa }

        public static let maxScore = 5

        public static func type(_ n: Nakshatra27.Name) -> Category {
            switch n {
            case .Aswini, .Mrigarirsa, .Punarvasu, .Pushya, .Hasta, .Swati, .Anuradha, .Sravana, .Revati:
                return .deva
            case .Bharani, .Rohini, .Aridra, .PoorvaPhalguni, .UttaraPhalguni, .PoorvaShada,
                 .UttaraShada, .PoorvaBhadra, .UttaraBhadra:
                return .nara
            default:
                return .rakshasa
            }
        }

        public static func score(male m: Nakshatra27.Name, female f: Nakshatra27.Name) -> Int {
            let em = type(m), ef = type(f)
            if em == ef { return 5 }
            if em == .deva, ef == .nara { return 4 }
            if em == .rakshasa, ef == .nara { return 3 }
            if em == .nara, ef == .deva { return 2 }
            return 1
        }
    }

 // MARK: - Nadi (KutaNadi, max 2)
    public enum Nadi {
        public enum Category { case vata, pitta, sleshma }

        public static let maxScore = 2

        public static func type(_ n: Nakshatra27.Name) -> Category {
            switch n {
            case .Aswini, .Aridra, .Punarvasu, .UttaraPhalguni, .Hasta, .Jyestha, .Moola, .Satabisha, .PoorvaBhadra:
                return .vata
            case .Bharani, .Mrigarirsa, .Pushya, .PoorvaPhalguni, .Chittra, .Anuradha, .PoorvaShada,
                 .Dhanishta, .UttaraBhadra:
                return .pitta
            default:
                return .sleshma
            }
        }

        public static func score(male m: Nakshatra27.Name, female n: Nakshatra27.Name) -> Int {
            let ea = type(m), eb = type(n)
            if ea != eb { return 2 }
            if ea == .vata || ea == .sleshma { return 1 }
            return 0
        }
    }

 // MARK: - Rajju (KutaRajju, max 1)
    public enum Rajju {
        public enum Category { case kantha, kati, pada, siro, kukshi }

        public static let maxScore = 1

        public static func type(_ n: Nakshatra27.Name) -> Category {
            switch n {
            case .Rohini, .Aridra, .Hasta, .Swati, .Sravana, .Satabisha: return .kantha
            case .Bharani, .Pushya, .PoorvaPhalguni, .Anuradha, .PoorvaShada, .UttaraBhadra: return .kati
            case .Aswini, .Aslesha, .Makha, .Jyestha, .Moola, .Revati: return .pada
            case .Mrigarirsa, .Dhanishta, .Chittra: return .siro
            default: return .kukshi
            }
        }

        public static func score(male m: Nakshatra27.Name, female n: Nakshatra27.Name) -> Int {
            type(m) != type(n) ? 1 : 0
        }
    }

 // MARK: - Vedha (KutaVedha, max 1)
    public enum Vedha {
        public enum Category {
            case aswJye, bhaAnu, kriVis, rohSwa, ariSra, punUsh, pusPsh
            case aslMoo, makRev, pphUbh, uphPbh, hasSat, mriDha, chi
        }

        public static let maxScore = 1

        public static func type(_ n: Nakshatra27.Name) -> Category {
            switch n {
            case .Aswini, .Jyestha: return .aswJye
            case .Bharani, .Anuradha: return .bhaAnu
            case .Krittika, .Vishaka: return .kriVis
            case .Rohini, .Swati: return .rohSwa
            case .Aridra, .Sravana: return .ariSra
            case .Punarvasu, .UttaraShada: return .punUsh
            case .Pushya, .PoorvaShada: return .pusPsh
            case .Aslesha, .Moola: return .aslMoo
            case .Makha, .Revati: return .makRev
            case .PoorvaPhalguni, .UttaraBhadra: return .pphUbh
            case .UttaraPhalguni, .PoorvaBhadra: return .uphPbh
            case .Hasta, .Satabisha: return .hasSat
            case .Mrigarirsa, .Dhanishta: return .mriDha
            default: return .chi
            }
        }

        public static func score(male m: Nakshatra27.Name, female n: Nakshatra27.Name) -> Int {
            type(m) == type(n) ? 0 : 1
        }
    }

 // MARK: - Bhuta nakshatra (KutaBhutaNakshatra, max 1)
    public enum BhutaNakshatra {
        public enum Element { case earth, water, fire, air, ether }

        public static let maxScore = 1

        public static func type(_ n: Nakshatra27.Name) -> Element {
            switch n {
            case .Aswini, .Bharani, .Krittika, .Rohini, .Mrigarirsa: return .earth
            case .Aridra, .Punarvasu, .Pushya, .Aslesha, .Makha, .PoorvaPhalguni: return .water
            case .UttaraPhalguni, .Hasta, .Chittra, .Swati, .Vishaka: return .fire
            case .Anuradha, .Jyestha, .Moola, .PoorvaShada, .UttaraShada, .Sravana: return .air
            default: return .ether
            }
        }

        public static func score(male m: Nakshatra27.Name, female n: Nakshatra27.Name) -> Int {
            let a = type(m), b = type(n)
            if a == b { return 1 }
            if (a == .fire && b == .air) || (a == .air && b == .fire) { return 1 }
            if a == .earth || b == .earth { return 1 }
            return 0
        }
    }

 // MARK: - Gotra (KutaGotra, max 1)
    public enum Gotra {
        public enum Category { case marichi, vasishtha, angirasa, atri, pulastya, pulaha, kretu }

        public static let maxScore = 1

        public static func type(_ n: Nakshatra27.Name) -> Category {
            switch n {
            case .Aswini, .Pushya, .Swati: return .marichi
            case .Bharani, .Aslesha, .Vishaka, .Sravana: return .vasishtha
            case .Krittika, .Makha, .Anuradha, .Dhanishta: return .angirasa
            case .Rohini, .PoorvaPhalguni, .Jyestha, .Satabisha: return .atri
            case .Mrigarirsa, .UttaraPhalguni, .Moola, .PoorvaBhadra: return .pulastya
            case .Aridra, .Hasta, .PoorvaShada, .UttaraBhadra: return .pulaha
            default: return .kretu
            }
        }

        public static func score(male m: Nakshatra27.Name, female n: Nakshatra27.Name) -> Int {
            type(m) == type(n) ? 0 : 1
        }
    }

 // MARK: - Nakshatra Yoni (KutaNakshatraYoni — animal + sex)
    public enum NakshatraYoni {
        public enum Animal {
            case horse, elephant, sheep, serpent, dog, cat, rat, cow
            case buffalo, tiger, hare, monkey, lion, mongoose
        }
        public enum Sex { case male, female }

        public static func sex(_ n: Nakshatra27.Name) -> Sex {
            switch n {
            case .Aswini, .Bharani, .Pushya, .Rohini, .Moola, .Aslesha, .Makha, .UttaraPhalguni,
                 .Swati, .Vishaka, .Jyestha, .PoorvaShada, .PoorvaBhadra, .UttaraShada:
                return .male
            default:
                return .female
            }
        }

        public static func type(_ n: Nakshatra27.Name) -> Animal {
            switch n {
            case .Aswini, .Satabisha: return .horse
            case .Bharani, .Revati: return .elephant
            case .Pushya, .Krittika: return .sheep
            case .Rohini, .Mrigarirsa: return .serpent
            case .Moola, .Aridra: return .dog
            case .Aslesha, .Punarvasu: return .cat
            case .Makha, .PoorvaPhalguni: return .rat
            case .UttaraPhalguni, .UttaraBhadra: return .cow
            case .Swati, .Hasta: return .buffalo
            case .Vishaka, .Chittra: return .tiger
            case .Jyestha, .Anuradha: return .hare
            case .PoorvaShada, .Sravana: return .monkey
            case .PoorvaBhadra, .Dhanishta: return .lion
            default: return .mongoose // UttaraShada
            }
        }

        public static func score(male m: Nakshatra27.Name, female n: Nakshatra27.Name) -> Int {
            MatchmakingYoniTables.score(male: m, female: n)
        }
    }

 // MARK: - Rasi Yoni (KutaRasiYoni — sign-based class)
    public enum RasiYoni {
        public enum Category { case pakshi, reptile, pasu, nara }

        public static func type(_ z: ZodiacSign.Name) -> Category {
            switch z {
            case .capricorn, .pisces: return .pakshi
            case .cancer, .scorpio: return .reptile
            case .aries, .taurus, .leo: return .pasu
            default: return .nara
            }
        }
    }

 // MARK: - Vihanga (KutaVihanga — bird dominator)
    public enum Vihanga {
        public enum Bird { case bharandhaka, pingala, crow, cock, peacock }
        public enum Dominator { case equal, male, female }

        public static func type(_ n: Nakshatra27.Name) -> Bird {
            switch n {
            case .Aswini, .Bharani, .Krittika, .Rohini, .Mrigarirsa: return .bharandhaka
            case .Aridra, .Punarvasu, .Pushya, .Aslesha, .Makha, .PoorvaPhalguni: return .pingala
            case .UttaraPhalguni, .Hasta, .Chittra, .Swati, .Vishaka, .Anuradha: return .crow
            case .Jyestha, .Moola, .PoorvaShada, .UttaraShada, .Sravana: return .cock
            default: return .peacock
            }
        }

        public static func dominator(male m: Nakshatra27.Name, female n: Nakshatra27.Name) -> Dominator {
            let em = type(m), en = type(n)
            if em == en { return .equal }
            let order: [Bird] = [.peacock, .cock, .crow, .pingala]
            for bird in order {
                if em == bird { return .male }
                if en == bird { return .female }
            }
            return .equal
        }
    }
}
