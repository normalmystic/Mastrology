public final class VedicCanvas : AstroCanvas {
    let calc = VedicCalc()
    public private(set) var h: Horoscope

    public init(for moment: Moment, with ctx: DisplayContext) {
        var horoscope = calc.generate(for: moment)
        Self.applyDisplayNames(to: &horoscope, with: ctx)
        h = horoscope
    }

    static func applyDisplayNames(to h: inout Horoscope, with ctx: DisplayContext) {
        applyGrahaNames(to: &h, with: ctx)
        applyNakshatraNames(to: &h, with: ctx)
        applyYogiPointNames(to: &h, with: ctx)
        applyVedicSpecialBodyNames(to: &h, with: ctx)
    }

    static func applyGrahaNames(to h: inout Horoscope, with ctx: DisplayContext) {
        h.updateGrahas { (graha: inout VedicGraha) in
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

    static func applyYogiPointNames(to h: inout Horoscope, with ctx: DisplayContext) {
        h.updateBodies { body in
            guard var yogi = body as? YogiPoint else { return }
            let displayed = YogiPointNames.displayed(code: yogi.code, with: ctx)
            yogi.name = displayed.name
            yogi.abbr = displayed.abbr
            body = yogi
        }
    }

    static func applyVedicSpecialBodyNames(to h: inout Horoscope, with ctx: DisplayContext) {
        h.updateBodies { body in
            if var special = body as? VedicSpecialBody {
                special.applyDisplay(with: ctx)
                body = special
                return
            }

            if var signBody = body as? VedicSignBody {
                signBody.applyDisplay(with: ctx)
                body = signBody
            }
        }
    }
}
