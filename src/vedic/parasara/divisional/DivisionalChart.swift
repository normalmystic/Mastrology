//
// The varga (divisional-chart) maths: a pure longitude → divisional-sign mapping
// for the classical charts D-1…D-150. The chart's divisor and the per-part sign
// arithmetic are the whole algorithm.
//
// Composite vargas extrapolate through an intermediate chart ;
// chart-level callers can also populate arudha/varnada sign bodies from the
// resulting placements.

import Foundation

/// The base varga family requested by a caller. Some families have several
/// calculation traditions, so this enum says "which D-chart" while the variant
/// enums below say "which method for that D-chart".
public enum DivisionalChartKind: String, CaseIterable, Sendable {
    case rasi               // D-1
    case hora               // D-2
    case drekkana           // D-3
    case chaturthamsa       // D-4
    case panchamsa          // D-5
    case shashthamsa        // D-6
    case saptamsa           // D-7
    case ashtamsa           // D-8
    case navamsa            // D-9
    case dasamsa            // D-10
    case rudramsa           // D-11
    case dwadasamsa         // D-12
    case shodasamsa         // D-16
    case vimsamsa           // D-20
    case chaturvimsamsa     // D-24
    case nakshatramsa       // D-27
    case trimsamsa          // D-30
    case khavedamsa         // D-40
    case akshavedamsa       // D-45
    case shashtyamsa        // D-60
    case ashtottaramsa      // D-108
    case nadiamsa           // D-150
    case composite          // D-81 / D-144 composites
}

/// D-2 Hora variants. Each divides a sign into two halves, but assigns those
/// halves to signs using a different lineage rule.
public enum HoraVariant: String, CaseIterable, Sendable {
    case jhoraAuthor        // P.V.R./JHora author-recommended D-2 profile.
    case parivrittiDwaya    // Regular 2-part zodiac progression.
    case kashinath          // Kashinath table-based day/night signs.
    case parasara           // Classical Sun/Moon Hora: Leo or Cancer.
    case jagannath          // Jagannath day-sign rule with 7th-sign flips.
}

/// D-3 Drekkana variants. All split a sign into three decanates, but differ in
/// the sign from which those decanates are counted.
public enum DrekkanaVariant: String, CaseIterable, Sendable {
    case jhoraAuthor        // P.V.R./JHora author-recommended D-3 profile.
    case parasara           // Same, 5th, 9th from source sign.
    case parivrittitraya    // Regular 3-part zodiac progression.
    case jagannath          // Movable/fixed/dual start with trinal hops.
    case somnath            // Odd/even signs count through paired sign groups.
}

/// D-7 Saptamsa variants.
public enum SaptamsaVariant: String, CaseIterable, Sendable {
    case parasara           // Odd: source sign; even: 7th sign, both forward.
    case jhoraAuthor        // P.V.R./JHora author-recommended D-7 profile.
}

/// D-8 Ashtamsa variants.
public enum AshtamsaVariant: String, CaseIterable, Sendable {
    case regular            // Regular 8-part zodiac progression.
    case raman              // Raman's Aries/Leo/Sagittarius start rule.
}

/// D-10 Dasamsa variants.
public enum DasamsaVariant: String, CaseIterable, Sendable {
    case parasara           // Odd: same sign forward; even: 9th sign forward.
    case jhoraAuthor        // P.V.R./JHora author-recommended D-10 profile.
}

/// D-11 Rudramsa variants.
public enum RudramsaVariant: String, CaseIterable, Sendable {
    case rath               // Current/default Rath-style reverse base.
    case raman              // Raman reverse count from the 12th of source sign.
}

/// D-16 Shodasamsa variants.
public enum ShodasamsaVariant: String, CaseIterable, Sendable {
    case regular            // Regular 16-part zodiac progression.
    case jhoraAuthor        // P.V.R./JHora author-recommended D-16 profile.
}

/// D-24 Chaturvimsamsa variants.
public enum ChaturvimsamsaVariant: String, CaseIterable, Sendable {
    case parasara           // Leo/Cancer base rule currently used by Mastrology.
    case jhoraAuthor        // P.V.R./JHora author-recommended D-24 profile.
}

/// D-30 Trimsamsa variants. The Parashara variant is unequal; the others are
/// equal 30-part alternatives.
public enum TrimsamsaVariant: String, CaseIterable, Sendable {
    case parasara           // Classical unequal 5/5/8/7/5 degree spans.
    case parivritti         // Regular 30-part zodiac progression.
    case simple             // Equal parts counted from the source sign.
}

/// D-60 Shashtyamsa variants.
public enum ShashtyamsaVariant: String, CaseIterable, Sendable {
    case parasara           // Count the occupied sixtieth from the source sign.
    case jhoraAuthor        // P.V.R./JHora author-recommended D-60 profile.
}

/// D-108 Ashtottaramsa variants.
public enum AshtottaramsaVariant: String, CaseIterable, Sendable {
    case regular            // Regular 108-part zodiac progression.
    case jhoraAuthor        // P.V.R./JHora author-recommended D-108 profile.
}

/// D-150 Nadiamsa variants.
public enum NadiamsaVariant: String, CaseIterable, Sendable {
    case regular            // Equal 150-part zodiac progression.
    case chandraKalaNadi    // Unequal CKN cusp table.
    case jhoraAuthor        // P.V.R./JHora author-recommended D-150 profile.
}

/// Composite vargas are produced by calculating one varga, extrapolating the
/// body inside that derived sign back to a 0...30 degree sign space, then
/// applying the same varga again.
public enum CompositeVargaVariant: String, CaseIterable, Sendable {
    case navamsaNavamsa         // D-81 = D-9 applied to D-9.
    case dwadasamsaDwadasamsa   // D-144 = D-12 applied to D-12.
}

/// Stores the method-specific choice for vargas that have multiple traditions.
/// Families without alternatives use `.none`, keeping `DivisionalChart` as one
/// uniform value type for both simple and variant-backed charts.
public enum DivisionalChartVariant: Hashable, Sendable {
    case none
    case hora(HoraVariant)
    case drekkana(DrekkanaVariant)
    case saptamsa(SaptamsaVariant)
    case ashtamsa(AshtamsaVariant)
    case dasamsa(DasamsaVariant)
    case rudramsa(RudramsaVariant)
    case shodasamsa(ShodasamsaVariant)
    case chaturvimsamsa(ChaturvimsamsaVariant)
    case trimsamsa(TrimsamsaVariant)
    case shashtyamsa(ShashtyamsaVariant)
    case ashtottaramsa(AshtottaramsaVariant)
    case nadiamsa(NadiamsaVariant)
    case composite(CompositeVargaVariant)
}

/// A classical divisional (varga) chart descriptor.
///
/// The descriptor is intentionally chart-free: it only knows how to turn a
/// longitude into a divisional sign/position. A `VedicChart` supplies actual
/// graha longitudes when a whole horoscope needs to be projected.
public struct DivisionalChart: Hashable, Sendable, CustomStringConvertible {
    public let kind: DivisionalChartKind
    public let variant: DivisionalChartVariant

    public init(kind: DivisionalChartKind) {
        self.kind = kind
        self.variant = kind.defaultVariant
    }

    public init(hora variant: HoraVariant) {
        self.kind = .hora
        self.variant = .hora(variant)
    }

    public init(drekkana variant: DrekkanaVariant) {
        self.kind = .drekkana
        self.variant = .drekkana(variant)
    }

    public init(saptamsa variant: SaptamsaVariant) {
        self.kind = .saptamsa
        self.variant = .saptamsa(variant)
    }

    public init(ashtamsa variant: AshtamsaVariant) {
        self.kind = .ashtamsa
        self.variant = .ashtamsa(variant)
    }

    public init(dasamsa variant: DasamsaVariant) {
        self.kind = .dasamsa
        self.variant = .dasamsa(variant)
    }

    public init(rudramsa variant: RudramsaVariant) {
        self.kind = .rudramsa
        self.variant = .rudramsa(variant)
    }

    public init(shodasamsa variant: ShodasamsaVariant) {
        self.kind = .shodasamsa
        self.variant = .shodasamsa(variant)
    }

    public init(chaturvimsamsa variant: ChaturvimsamsaVariant) {
        self.kind = .chaturvimsamsa
        self.variant = .chaturvimsamsa(variant)
    }

    public init(trimsamsa variant: TrimsamsaVariant) {
        self.kind = .trimsamsa
        self.variant = .trimsamsa(variant)
    }

    public init(shashtyamsa variant: ShashtyamsaVariant) {
        self.kind = .shashtyamsa
        self.variant = .shashtyamsa(variant)
    }

    public init(ashtottaramsa variant: AshtottaramsaVariant) {
        self.kind = .ashtottaramsa
        self.variant = .ashtottaramsa(variant)
    }

    public init(nadiamsa variant: NadiamsaVariant) {
        self.kind = .nadiamsa
        self.variant = .nadiamsa(variant)
    }

    public init(composite variant: CompositeVargaVariant) {
        self.kind = .composite
        self.variant = .composite(variant)
    }

    private init(kind: DivisionalChartKind, variant: DivisionalChartVariant) {
        self.kind = kind
        self.variant = variant
    }

    public var description: String { identifier }

 /// Stable debug/log identifier that includes the variant when the family has
 /// one. User-facing labels live in `DivisionalChartDisplay.swift`.
    public var identifier: String {
        switch kind {
        case .rasi: return "rasi"
        case .hora: return "hora.\(horaVariant.rawValue)"
        case .drekkana: return "drekkana.\(drekkanaVariant.rawValue)"
        case .saptamsa: return "saptamsa.\(saptamsaVariant.rawValue)"
        case .ashtamsa: return "ashtamsa.\(ashtamsaVariant.rawValue)"
        case .dasamsa: return "dasamsa.\(dasamsaVariant.rawValue)"
        case .rudramsa: return "rudramsa.\(rudramsaVariant.rawValue)"
        case .shodasamsa: return "shodasamsa.\(shodasamsaVariant.rawValue)"
        case .chaturvimsamsa: return "chaturvimsamsa.\(chaturvimsamsaVariant.rawValue)"
        case .trimsamsa: return "trimsamsa.\(trimsamsaVariant.rawValue)"
        case .shashtyamsa: return "shashtyamsa.\(shashtyamsaVariant.rawValue)"
        case .ashtottaramsa: return "ashtottaramsa.\(ashtottaramsaVariant.rawValue)"
        case .nadiamsa: return "nadiamsa.\(nadiamsaVariant.rawValue)"
        case .composite: return "composite.\(compositeVariant.rawValue)"
        default: return kind.rawValue
        }
    }

 /// The divisional-chart factor. For most charts this is exactly the number
 /// of equal parts a source sign is split into. Unequal charts like classical
 /// Trimsamsa and CKN still report their nominal D-number because metadata
 /// and display code need that chart identity.
    public var divisions: Int {
        switch kind {
        case .rasi: return 1
        case .hora: return 2
        case .drekkana: return 3
        case .chaturthamsa: return 4
        case .panchamsa: return 5
        case .shashthamsa: return 6
        case .saptamsa: return 7
        case .ashtamsa: return 8
        case .navamsa: return 9
        case .dasamsa: return 10
        case .rudramsa: return 11
        case .dwadasamsa: return 12
        case .shodasamsa: return 16
        case .vimsamsa: return 20
        case .chaturvimsamsa: return 24
        case .nakshatramsa: return 27
        case .trimsamsa: return 30
        case .khavedamsa: return 40
        case .akshavedamsa: return 45
        case .shashtyamsa: return 60
        case .ashtottaramsa: return 108
        case .nadiamsa: return 150
        case .composite:
            switch compositeVariant {
            case .navamsaNavamsa: return 81
            case .dwadasamsaDwadasamsa: return 144
            }
        }
    }

 /// The divisional sign (1 = Aries ... 12 = Pisces) a body at `longitude`
 /// falls into for this chart.
 ///
 /// The method normalizes the raw longitude into source sign + in-sign
 /// offset once, then dispatches only the family-specific rule. This keeps
 /// the large varga table readable while preserving the divisional formulas.
    public func sign(of longitude: Degree) -> Int {
        let sign = longitude.toZodiacSignNumber()
        let offset = longitude.value - longitude.toZodiacSignBase()

        switch kind {
        case .rasi:
            return Varga.regular(sign: sign, offset: offset, divisions: 1)
        case .hora:
            return signHora(sourceSign: sign, offset: offset)
        case .drekkana:
            return signDrekkana(sourceSign: sign, offset: offset)
        case .chaturthamsa:
            return Varga.chaturthamsa(sign: sign, offset: offset, divisions: 4)
        case .panchamsa:
            return Varga.panchamsa(sign: sign, offset: offset)
        case .shashthamsa:
            return Varga.shashthamsa(sign: sign, offset: offset, divisions: 6)
        case .saptamsa:
            return signSaptamsa(sourceSign: sign, offset: offset)
        case .ashtamsa:
            return signAshtamsa(sourceSign: sign, offset: offset)
        case .navamsa:
            return Varga.regular(sign: sign, offset: offset, divisions: 9)
        case .dasamsa:
            return signDasamsa(sourceSign: sign, offset: offset)
        case .rudramsa:
            return signRudramsa(sourceSign: sign, offset: offset)
        case .dwadasamsa:
            return Varga.dwadasamsa(sign: sign, offset: offset, divisions: 12)
        case .shodasamsa:
            return signShodasamsa(sourceSign: sign, offset: offset)
        case .vimsamsa:
            return Varga.regular(sign: sign, offset: offset, divisions: 20)
        case .chaturvimsamsa:
            return signChaturvimsamsa(sourceSign: sign, offset: offset)
        case .nakshatramsa:
            return Varga.regular(sign: sign, offset: offset, divisions: 27)
        case .trimsamsa:
            return signTrimsamsa(sourceSign: sign, offset: offset)
        case .khavedamsa:
            return Varga.khavedamsa(sign: sign, offset: offset)
        case .akshavedamsa:
            return Varga.akshavedamsa(sign: sign, offset: offset, divisions: 45)
        case .shashtyamsa:
            return signShashtyamsa(sourceSign: sign, offset: offset)
        case .ashtottaramsa:
            return signAshtottaramsa(sourceSign: sign, offset: offset)
        case .nadiamsa:
            return signNadiamsa(sourceSign: sign, offset: offset)
        case .composite:
            return signComposite(of: longitude)
        }
    }

 /// Detailed divisional placement metadata for a body at `longitude`.
    public func position(of longitude: Degree) -> DivisionalChartPosition {
        DivisionalChartPosition(longitude: longitude, chart: self)
    }
}

public extension DivisionalChart {
 /// Concise factories for the commonly named vargas. Callers that care about
 /// tradition can also construct explicit variants, e.g.
 /// `DivisionalChart(hora: .jagannath)`.
    static let rasi = DivisionalChart(kind: .rasi)
    static let horaParivrittiDwaya = DivisionalChart(hora: .parivrittiDwaya)
    static let horaKashinath = DivisionalChart(hora: .kashinath)
    static let horaParasara = DivisionalChart(hora: .parasara)
    static let horaJagannath = DivisionalChart(hora: .jagannath)
    static let horaJHora = DivisionalChart(hora: .jhoraAuthor)
    static let drekkanaParasara = DivisionalChart(drekkana: .parasara)
    static let drekkanaParivrittitraya = DivisionalChart(drekkana: .parivrittitraya)
    static let drekkanaJagannath = DivisionalChart(drekkana: .jagannath)
    static let drekkanaSomnath = DivisionalChart(drekkana: .somnath)
    static let drekkanaJHora = DivisionalChart(drekkana: .jhoraAuthor)
    static let chaturthamsa = DivisionalChart(kind: .chaturthamsa)
    static let panchamsa = DivisionalChart(kind: .panchamsa)
    static let shashthamsa = DivisionalChart(kind: .shashthamsa)
    static let saptamsa = DivisionalChart(saptamsa: .parasara)
    static let saptamsaJHora = DivisionalChart(saptamsa: .jhoraAuthor)
    static let ashtamsa = DivisionalChart(ashtamsa: .regular)
    static let ashtamsaRaman = DivisionalChart(ashtamsa: .raman)
    static let navamsa = DivisionalChart(kind: .navamsa)
    static let dasamsa = DivisionalChart(dasamsa: .parasara)
    static let dasamsaJHora = DivisionalChart(dasamsa: .jhoraAuthor)
    static let rudramsa = DivisionalChart(rudramsa: .rath)
    static let rudramsaRaman = DivisionalChart(rudramsa: .raman)
    static let dwadasamsa = DivisionalChart(kind: .dwadasamsa)
    static let shodasamsa = DivisionalChart(shodasamsa: .regular)
    static let shodasamsaJHora = DivisionalChart(shodasamsa: .jhoraAuthor)
    static let vimsamsa = DivisionalChart(kind: .vimsamsa)
    static let chaturvimsamsa = DivisionalChart(chaturvimsamsa: .parasara)
    static let chaturvimsamsaJHora = DivisionalChart(chaturvimsamsa: .jhoraAuthor)
    static let nakshatramsa = DivisionalChart(kind: .nakshatramsa)
    static let trimsamsa = DivisionalChart(trimsamsa: .parasara)
    static let trimsamsaParivritti = DivisionalChart(trimsamsa: .parivritti)
    static let trimsamsaSimple = DivisionalChart(trimsamsa: .simple)
    static let khavedamsa = DivisionalChart(kind: .khavedamsa)
    static let akshavedamsa = DivisionalChart(kind: .akshavedamsa)
    static let shashtyamsa = DivisionalChart(shashtyamsa: .parasara)
    static let shashtyamsaJHora = DivisionalChart(shashtyamsa: .jhoraAuthor)
    static let ashtottaramsa = DivisionalChart(ashtottaramsa: .regular)
    static let ashtottaramsaJHora = DivisionalChart(ashtottaramsa: .jhoraAuthor)
    static let nadiamsa = DivisionalChart(nadiamsa: .regular)
    static let nadiamsaCKN = DivisionalChart(nadiamsa: .chandraKalaNadi)
    static let nadiamsaJHora = DivisionalChart(nadiamsa: .jhoraAuthor)
    static let navamsaNavamsa = DivisionalChart(composite: .navamsaNavamsa)
    static let dwadasamsaDwadasamsa = DivisionalChart(composite: .dwadasamsaDwadasamsa)
}

extension DivisionalChart {
 /// Variant accessors intentionally fall back to the default for their family.
 /// They are used only after `kind` has selected the family, so the fallback
 /// protects helper code from impossible mismatches without making callers
 /// unwrap internal enum payloads.
    var horaVariant: HoraVariant {
        guard case let .hora(variant) = variant else { return .parasara }
        return variant
    }

    var drekkanaVariant: DrekkanaVariant {
        guard case let .drekkana(variant) = variant else { return .parasara }
        return variant
    }

    var saptamsaVariant: SaptamsaVariant {
        guard case let .saptamsa(variant) = variant else { return .parasara }
        return variant
    }

    var ashtamsaVariant: AshtamsaVariant {
        guard case let .ashtamsa(variant) = variant else { return .regular }
        return variant
    }

    var dasamsaVariant: DasamsaVariant {
        guard case let .dasamsa(variant) = variant else { return .parasara }
        return variant
    }

    var rudramsaVariant: RudramsaVariant {
        guard case let .rudramsa(variant) = variant else { return .rath }
        return variant
    }

    var shodasamsaVariant: ShodasamsaVariant {
        guard case let .shodasamsa(variant) = variant else { return .regular }
        return variant
    }

    var chaturvimsamsaVariant: ChaturvimsamsaVariant {
        guard case let .chaturvimsamsa(variant) = variant else { return .parasara }
        return variant
    }

    var trimsamsaVariant: TrimsamsaVariant {
        guard case let .trimsamsa(variant) = variant else { return .parasara }
        return variant
    }

    var shashtyamsaVariant: ShashtyamsaVariant {
        guard case let .shashtyamsa(variant) = variant else { return .parasara }
        return variant
    }

    var ashtottaramsaVariant: AshtottaramsaVariant {
        guard case let .ashtottaramsa(variant) = variant else { return .regular }
        return variant
    }

    var nadiamsaVariant: NadiamsaVariant {
        guard case let .nadiamsa(variant) = variant else { return .regular }
        return variant
    }

    var compositeVariant: CompositeVargaVariant {
        guard case let .composite(variant) = variant else { return .navamsaNavamsa }
        return variant
    }

    private func signHora(sourceSign sign: Int, offset: Double) -> Int {
        switch horaVariant {
        case .jhoraAuthor: return Varga.jhoraEvenSignReversal(sign: sign, offset: offset, divisions: 2)
        case .parivrittiDwaya: return Varga.regular(sign: sign, offset: offset, divisions: 2)
        case .kashinath: return Varga.horaKashinath(sign: sign, offset: offset)
        case .parasara: return Varga.horaParasara(sign: sign, offset: offset)
        case .jagannath: return Varga.horaJagannath(sign: sign, offset: offset)
        }
    }

    private func signDrekkana(sourceSign sign: Int, offset: Double) -> Int {
        switch drekkanaVariant {
        case .jhoraAuthor: return Varga.jhoraEvenSignReversal(sign: sign, offset: offset, divisions: 3)
        case .parasara: return Varga.drekkanaParasara(sign: sign, offset: offset, divisions: 3)
        case .parivrittitraya: return Varga.regular(sign: sign, offset: offset, divisions: 3)
        case .jagannath: return Varga.drekkanaJagannath(sign: sign, offset: offset)
        case .somnath: return Varga.drekkanaSomnath(sign: sign, offset: offset)
        }
    }

    private func signSaptamsa(sourceSign sign: Int, offset: Double) -> Int {
        switch saptamsaVariant {
        case .parasara: return Varga.saptamsa(sign: sign, offset: offset, divisions: 7)
        case .jhoraAuthor: return Varga.jhoraSourceSignReversal(sign: sign, offset: offset, divisions: 7, evenStart: 7)
        }
    }

    private func signAshtamsa(sourceSign sign: Int, offset: Double) -> Int {
        switch ashtamsaVariant {
        case .regular: return Varga.regular(sign: sign, offset: offset, divisions: 8)
        case .raman: return Varga.ashtamsaRaman(sign: sign, offset: offset)
        }
    }

    private func signDasamsa(sourceSign sign: Int, offset: Double) -> Int {
        switch dasamsaVariant {
        case .parasara: return Varga.dasamsa(sign: sign, offset: offset, divisions: 10)
        case .jhoraAuthor: return Varga.dasamsaJHora(sign: sign, offset: offset)
        }
    }

    private func signRudramsa(sourceSign sign: Int, offset: Double) -> Int {
        switch rudramsaVariant {
        case .rath: return Varga.rudramsa(sign: sign, offset: offset)
        case .raman: return Varga.rudramsaRaman(sign: sign, offset: offset)
        }
    }

    private func signShodasamsa(sourceSign sign: Int, offset: Double) -> Int {
        switch shodasamsaVariant {
        case .regular: return Varga.regular(sign: sign, offset: offset, divisions: 16)
        case .jhoraAuthor: return Varga.jhoraEvenSignReversal(sign: sign, offset: offset, divisions: 16)
        }
    }

    private func signChaturvimsamsa(sourceSign sign: Int, offset: Double) -> Int {
        switch chaturvimsamsaVariant {
        case .parasara: return Varga.chaturvimsamsa(sign: sign, offset: offset, divisions: 24)
        case .jhoraAuthor: return Varga.chaturvimsamsaJHora(sign: sign, offset: offset, divisions: 24)
        }
    }

    private func signTrimsamsa(sourceSign sign: Int, offset: Double) -> Int {
        switch trimsamsaVariant {
        case .parasara: return Varga.trimsamsa(sign: sign, offset: offset)
        case .parivritti: return Varga.regular(sign: sign, offset: offset, divisions: 30)
        case .simple: return Varga.dwadasamsa(sign: sign, offset: offset, divisions: 30)
        }
    }

    private func signShashtyamsa(sourceSign sign: Int, offset: Double) -> Int {
        switch shashtyamsaVariant {
        case .parasara: return Varga.shashtyamsa(sign: sign, offset: offset)
        case .jhoraAuthor: return Varga.jhoraEvenSignReversal(sign: sign, offset: offset, divisions: 60)
        }
    }

    private func signAshtottaramsa(sourceSign sign: Int, offset: Double) -> Int {
        switch ashtottaramsaVariant {
        case .regular: return Varga.regular(sign: sign, offset: offset, divisions: 108)
        case .jhoraAuthor:
            let navamsaSign = Varga.regular(sign: sign, offset: offset, divisions: 9)
            let navamsaOffset = (offset * 9.0).truncatingRemainder(dividingBy: 30.0)
            return Varga.dwadasamsa(sign: navamsaSign, offset: navamsaOffset, divisions: 12)
        }
    }

    private func signNadiamsa(sourceSign sign: Int, offset: Double) -> Int {
        switch nadiamsaVariant {
        case .regular: return Varga.nadiamsa(sign: sign, offset: offset)
        case .chandraKalaNadi: return Varga.nadiamsaCKN(sign: sign, offset: offset)
        case .jhoraAuthor: return Varga.jhoraEvenSignReversal(sign: sign, offset: offset, divisions: 150)
        }
    }

    private func signComposite(of longitude: Degree) -> Int {
        switch compositeVariant {
        case .navamsaNavamsa:
 // D-81 locates the body inside D-9, scales its intra-slice offset
 // back to 0...30 degrees, then applies D-9 again.
            let d9Longitude = Varga.extrapolatedLongitude(from: DivisionalChart.navamsa.position(of: longitude))
            return DivisionalChart.navamsa.sign(of: d9Longitude)
        case .dwadasamsaDwadasamsa:
 // D-144 is the same composition pattern, using D-12 as both the
 // intermediate and final varga.
            let d12Longitude = Varga.extrapolatedLongitude(from: DivisionalChart.dwadasamsa.position(of: longitude))
            return DivisionalChart.dwadasamsa.sign(of: d12Longitude)
        }
    }
}

private extension DivisionalChartKind {
 /// Defaults match current report/generation behaviour. User-selected
 /// variants are supplied through `VedicCalculationOptions.Varga`.
    var defaultVariant: DivisionalChartVariant {
        switch self {
        case .hora: return .hora(.parasara)
        case .drekkana: return .drekkana(.parasara)
        case .saptamsa: return .saptamsa(.parasara)
        case .ashtamsa: return .ashtamsa(.regular)
        case .dasamsa: return .dasamsa(.parasara)
        case .rudramsa: return .rudramsa(.rath)
        case .shodasamsa: return .shodasamsa(.regular)
        case .chaturvimsamsa: return .chaturvimsamsa(.parasara)
        case .trimsamsa: return .trimsamsa(.parasara)
        case .shashtyamsa: return .shashtyamsa(.parasara)
        case .ashtottaramsa: return .ashtottaramsa(.regular)
        case .nadiamsa: return .nadiamsa(.regular)
        case .composite: return .composite(.navamsaNavamsa)
        default: return .none
        }
    }
}
