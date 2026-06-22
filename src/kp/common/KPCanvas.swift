public final class KPCanvas : AstroCanvas {
    let calc = KPCalc()
    public private(set) var h: Horoscope

    public init(for moment: Moment, with ctx: DisplayContext) {
        var horoscope = calc.generate(for: moment)
        Self.applyDisplayNames(to: &horoscope, with: ctx)
        h = horoscope
    }

    static func applyDisplayNames(to h: inout Horoscope, with ctx: DisplayContext) {
        applyGrahaNames(to: &h, with: ctx)
        applyNakshatraNames(to: &h, with: ctx)
    }

    static func applyGrahaNames(to h: inout Horoscope, with ctx: DisplayContext) {
        h.updateGrahas { (graha: inout KPGraha) in
            let displayed = GrahaNames.displayed(code: graha.code, with: ctx)
            graha.name = displayed.name
            graha.abbr = displayed.abbr
        }
    }

    static func applyNakshatraNames(to h: inout Horoscope, with ctx: DisplayContext) {
        h.updateBodies { body in
            if let tropicalStar = body.tropical.star {
                body.tropical.set(star: Nakshatra27Names.displayed(tropicalStar, with: ctx))
            }

            if let siderealStar = body.sidereal.star {
                body.sidereal.set(star: Nakshatra27Names.displayed(siderealStar, with: ctx))
            }
        }
    }
}
