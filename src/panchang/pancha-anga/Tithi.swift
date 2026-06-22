//
// The lunar day (tithi): the 30-fold division of the Moon−Sun elongation.
// Pure function of the two longitudes; the day-timing fields (sunrise-relative)
// are not part of this value.

import Foundation

/// A lunar day (1…30), derived from the Moon−Sun elongation.
public struct Tithi {
 /// 1 = Shukla Pratipada … 15 = Paurnami … 30 = Amavasya.
    public let number: Int
 /// Degrees of this tithi remaining (0…12). 
    public let offset: Double

    public var name: Name { Name(rawValue: number) ?? .amavasya }

 /// Percent of the tithi remaining, rounded to 2 dp. 
    public var percentageLeft: Double { (offset / 12.0 * 100).rounded(toPlaces: 2) }

 /// Bright (waxing) fortnight: Shukla Pratipada … Paurnami. 
    public var isShuklaPaksha: Bool { number >= 1 && number <= 15 }

    public init(sun: Degree, moon: Degree) {
        let elongation = moon.sub(sun).value
        let raw = Int(floor(elongation / (360.0 / 30.0))) + 1
        self.number = FixNumber.withinRange(raw, lower: 1, upper: 30)
        let base = Double(self.number - 1) * (360.0 / 30.0)
        self.offset = (360.0 / 30.0) - (elongation - base)
    }

    public init(number: Int) {
        self.number = FixNumber.withinRange(number, lower: 1, upper: 30)
        self.offset = 0
    }

 /// Planetary ruler of the tithi. 
    public func lord() -> GrahaId {
        if number == 30 { return .rahu }
        if number == 15 { return .saturn }
        var t = number
        if t >= 16 { t -= 15 }
        switch t {
        case 1, 9: return .sun
        case 2, 10: return .moon
        case 3, 11: return .mars
        case 4, 12: return .mercury
        case 5, 13: return .jupiter
        case 6, 14: return .venus
        case 7: return .saturn
        case 8: return .rahu
        default: return .sun
        }
    }

    public func type() -> TithiType {
        if number == 30 || number == 15 { return .purna }
        var t = number
        if t >= 16 { t -= 15 }
        switch t {
        case 1, 6, 11: return .nanda
        case 2, 7, 12: return .bhadra
        case 3, 8, 13: return .jaya
        case 4, 9, 14: return .rikta
        case 5, 10: return .purna
        default: return .nanda
        }
    }

    public func displayFullString(with ctx: DisplayContext) -> String {
        let tithiName = TithiNames.displayed(name, with: ctx)
        let lordName = GrahaNames.displayed(code: lord(), with: ctx).name
        return String(format: "%@ (%@) %.2f%% left", tithiName, lordName, percentageLeft)
    }

    public enum TithiType: Sendable { case nanda, bhadra, jaya, rikta, purna }

    public enum Name: Int, Sendable {
        case shuklaPratipada = 1, shuklaDvitiya, shuklaTritiya, shuklaChaturthi, shuklaPanchami,
             shuklaShashti, shuklaSaptami, shuklaAshtami, shuklaNavami, shuklaDasami,
             shuklaEkadasi, shuklaDwadasi, shuklaTrayodasi, shuklaChaturdasi, paurnami,
             krishnaPratipada, krishnaDvitiya, krishnaTritiya, krishnaChaturthi, krishnaPanchami,
             krishnaShashti, krishnaSaptami, krishnaAshtami, krishnaNavami, krishnaDasami,
             krishnaEkadasi, krishnaDwadasi, krishnaTrayodasi, krishnaChaturdasi, amavasya,
             unknown
    }
}
