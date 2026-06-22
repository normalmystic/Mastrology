
/// Enriches horoscope bodies with the 28-star system
public struct SetupOccupiedStar28: Sendable {
    public init() {}

    @discardableResult
    public init(h: inout Horoscope, with display: DisplayContext? = nil) {
        self.init()
        self(&h, with: display)
    }

    @discardableResult
    public func callAsFunction(_ h: inout Horoscope, with display: DisplayContext? = nil) -> Bool {
        let display = display ?? h.ctx.display

        for i in h.bodies.indices {
            let tropicalStar = star28(for: h.bodies[i].tropical, in: h, with: display)
            let siderealStar = star28(for: h.bodies[i].sidereal, in: h, with: display)

            h.bodies[i].tropical.set(star: tropicalStar)
            h.bodies[i].sidereal.set(star: siderealStar)

            if var sbcBody = h.bodies[i] as? SBCGraha {
                sbcBody.star28 = siderealStar
                h.bodies[i] = sbcBody
            } else if var sbcBody = h.bodies[i] as? SBCBody {
                sbcBody.star28 = siderealStar
                h.bodies[i] = sbcBody
            }
        }

        return true
    }

    public func star28(for coordinate: ZodiacCoordinate, in h: Horoscope, with display: DisplayContext? = nil) -> Nakshatra28 {
        var star = Nakshatra28(longitude: coordinate.longitude)
        if let lord = h.graha(star.lordCode) {
            star.lord = lord
        }

        let display = display ?? h.ctx.display
        return Nakshatra28Names.displayed(star, with: display) as? Nakshatra28 ?? star
    }
}
