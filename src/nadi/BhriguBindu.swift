//
// The Bhrigu Bindu is the forward midpoint between Rahu and the Moon, a sensitive
// point used in Nadi astrology. It is computed as the midpoint of the forward arc
// from Rahu to the Moon, not the unsigned shortest-arc midpoint.

import Foundation

public struct BhriguBindu: CelestialBody {
    public let code = "bhriguBindu"
    private(set) public var name = "Bhrigu Bindu"
    private(set) public var abbr = "BB"
    public var otherInfo: String = ""

 /// The coordinate for the tropical zodiac.
    public var tropical: ZodiacCoordinate
 /// The coordinate for the sidereal zodiac.
    public var sidereal: ZodiacCoordinate

    public init(moon: any Graha, rahu: any Graha) {
        let result =  moon.dual.sub(rahu).divided(by: 2.0).add(rahu)
        self.tropical = result.tropical
        self.sidereal = result.sidereal
    }
}
