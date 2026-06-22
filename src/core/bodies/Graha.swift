import Foundation

public protocol Graha : CelestialBody, Sendable {
    var code: GrahaId {get}
}

public enum GrahaId: String, CaseIterable, Sendable {
    case sun, moon, 
         mercury, venus, mars, 
         jupiter, saturn, 
         uranus, neptune, pluto, 
         rahu, kethu,
         lagna,
         unknown
    }