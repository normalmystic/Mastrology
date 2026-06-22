public final class JHoraCanvas : AstroCanvas {
    var calc = VedicCalc()
    let display: DisplayContext
    public private(set) var h: Horoscope

    public init(name: String? = nil, for moment: Moment, with ctx: DisplayContext) {
        display = ctx
        var horoscope = calc.generate(for: moment)
        horoscope.name = name ?? "Natal Chart"
        VedicCanvas.applyDisplayNames(to: &horoscope, with: ctx)
        h = horoscope

        calc.ctx.siderealEphemeris.julianDayMode = .civilTime
    }

    public func dumpHoroscope() {
        print(JHoraChartReport.format(h, display: display))
    }
}
