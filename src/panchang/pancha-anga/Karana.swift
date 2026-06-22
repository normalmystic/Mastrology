//
// The Karana: the 60-fold (half-tithi) division of the Moon−Sun elongation.

import Foundation

/// A Karana (1…60), derived from the Moon−Sun elongation.
public struct Karana {
    public let number: Int
 /// Degrees of this karana remaining. 
    public let offset: Double

    public var name: Name { Name(rawValue: number) ?? .kimstughna }

    public var percentageLeft: Double { (offset / 6.0 * 100).rounded(toPlaces: 2) }

    public init(sun: Degree, moon: Degree) {
        let elongation = moon.sub(sun).value
        let raw = Int(floor(elongation / (360.0 / 60.0))) + 1
        self.number = FixNumber.withinRange(raw, lower: 1, upper: 60)
        let base = Double(self.number - 1) * (360.0 / 60.0)
        self.offset = (360.0 / 60.0) - (elongation - base)
    }

    public init(number: Int) {
        self.number = FixNumber.withinRange(number, lower: 1, upper: 60)
        self.offset = 0
    }

 /// Planetary ruler of the karana. The four fixed karanas (Kimstughna, Sakuna,
 /// Chatushpada, Naga) have dedicated lords; the rest cycle Sun…Saturn.
    public func lord() -> GrahaId {
        switch name {
        case .kimstughna: return .moon
        case .sakuna: return .mars
        case .chatushpada: return .sun
        case .naga: return .venus
        default:
            switch FixNumber.withinRange(number - 1, lower: 1, upper: 7) {
            case 1: return .sun
            case 2: return .moon
            case 3: return .mars
            case 4: return .mercury
            case 5: return .jupiter
            case 6: return .venus
            default: return .saturn
            }
        }
    }

    public func displayFullString(with ctx: DisplayContext) -> String {
        let karanaName = KaranaNames.displayed(name, with: ctx)
        let lordName = GrahaNames.displayed(code: lord(), with: ctx).name
        return String(format: "%@ (%@) %.2f%% left", karanaName, lordName, percentageLeft)
    }

    public enum Name: Int, Sendable {
        case kimstughna = 1
        case bava1, balava1, kaulava1, taitula1, garija1, vanija1, vishti1
        case bava2, balava2, kaulava2, taitula2, garija2, vanija2, vishti2
        case bava3, balava3, kaulava3, taitula3, garija3, vanija3, vishti3
        case bava4, balava4, kaulava4, taitula4, garija4, vanija4, vishti4
        case bava5, balava5, kaulava5, taitula5, garija5, vanija5, vishti5
        case bava6, balava6, kaulava6, taitula6, garija6, vanija6, vishti6
        case bava7, balava7, kaulava7, taitula7, garija7, vanija7, vishti7
        case bava8, balava8, kaulava8, taitula8, garija8, vanija8, vishti8
        case sakuna, chatushpada, naga
    }
}
