//
// The Nitya Yoga: the 27-fold division of the Sun+Moon longitude sum.

import Foundation

/// A Nitya Yoga (1…27), derived from the Sun+Moon longitude sum.
public struct PanchangYoga {
    public let number: Int
 /// Degrees of this yoga remaining. 
    public let offset: Double

    public var name: Name { Name(rawValue: number) ?? .vishkambha }

    public var percentageLeft: Double { (offset / (360.0 / 27.0) * 100).rounded(toPlaces: 2) }

    public init(sun: Degree, moon: Degree) {
        let sum = sun.add(moon).value
        let raw = Int(floor(sum / (360.0 / 27.0))) + 1
        self.number = FixNumber.withinRange(raw, lower: 1, upper: 27)
        let base = Double(self.number - 1) * (360.0 / 27.0)
        self.offset = (360.0 / 27.0) - (sum - base)
    }

    public init(number: Int) {
        self.number = FixNumber.withinRange(number, lower: 1, upper: 27)
        self.offset = 0
    }

 /// Planetary ruler of the yoga. 
    public func lord() -> GrahaId {
        switch number % 9 {
        case 1: return .saturn
        case 2: return .mercury
        case 3: return .kethu
        case 4: return .venus
        case 5: return .sun
        case 6: return .moon
        case 7: return .mars
        case 8: return .rahu
        default: return .jupiter
        }
    }

    public func displayFullString(with ctx: DisplayContext) -> String {
        let yogaName = PanchangYogaNames.displayed(name, with: ctx)
        let lordName = GrahaNames.displayed(code: lord(), with: ctx).name
        return String(format: "%@ (%@) %.2f%% left", yogaName, lordName, percentageLeft)
    }

    public enum Name: Int, Sendable {
        case vishkambha = 1, preeti, aayushmaan, saubhaagya, sobhana, atiganda, sukarman, dhriti,
             shoola, ganda, vriddhi, dhruva, vyaaghaata, harshana, vajra, siddhi, vyatipaata,
             variyan, parigha, shiva, siddha, saadhya, subha, sukla, brahma, indra, vaidhriti
    }
}
