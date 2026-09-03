//
// VargaFactor.swift
// Mastrology
//
// Typed identity for the varga (divisional-chart) factors used in
// vimsopaka/vaiseshikamsa bala and other varga-strength calculations.
//
// Each case corresponds to a classical D-chart number (D-1 … D-144)
// and carries a default `DivisionalChart` variant for computation.
// This replaces bare `Int` factor keys (1, 2, 3, 7, 9, …) with a
// named, reviewable identity.

import Foundation

/// Typed varga division factor used in varga bala calculations.
///
/// Cases follow the standard D-number convention: `.d1` = Rasi (D-1),
/// `.d9` = Navamsa (D-9), `.d60` = Shashtyamsa (D-60), etc.
/// Each factor maps to a default `DivisionalChart` variant via `defaultChart`.
public enum VargaFactor: Int, Sendable, Equatable, Hashable, CaseIterable {
    case d1 = 1
    case d2 = 2
    case d3 = 3
    case d4 = 4
    case d5 = 5
    case d6 = 6
    case d7 = 7
    case d8 = 8
    case d9 = 9
    case d10 = 10
    case d11 = 11
    case d12 = 12
    case d16 = 16
    case d20 = 20
    case d24 = 24
    case d27 = 27
    case d30 = 30
    case d40 = 40
    case d45 = 45
    case d60 = 60
    case d81 = 81
    case d108 = 108
    case d144 = 144

    /// The nominal division number (D-1, D-2, …). Same as `rawValue`.
    public var division: Int { rawValue }

    /// The default `DivisionalChart` variant for this varga factor.
    public var defaultChart: DivisionalChart {
        switch self {
        case .d1:   return .rasi
        case .d2:   return .horaParasara
        case .d3:   return .drekkanaParasara
        case .d4:   return .chaturthamsa
        case .d5:   return .panchamsa
        case .d6:   return .shashthamsa
        case .d7:   return .saptamsa
        case .d8:   return .ashtamsa
        case .d9:   return .navamsa
        case .d10:  return .dasamsa
        case .d11:  return .rudramsa
        case .d12:  return .dwadasamsa
        case .d16:  return .shodasamsa
        case .d20:  return .vimsamsa
        case .d24:  return .chaturvimsamsa
        case .d27:  return .nakshatramsa
        case .d30:  return .trimsamsa
        case .d40:  return .khavedamsa
        case .d45:  return .akshavedamsa
        case .d60:  return .shashtyamsa
        case .d81:  return .navamsaNavamsa
        case .d108: return .ashtottaramsa
        case .d144: return .dwadasamsaDwadasamsa
        }
    }
}
