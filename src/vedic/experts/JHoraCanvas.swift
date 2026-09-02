public final class JHoraCanvas : AstroCanvas {
    var calc: VedicCalc
    let display: DisplayContext
    public private(set) var h: Horoscope

    public init(name: String? = nil, for moment: Moment, with ctx: DisplayContext) {
        display = ctx
        calc = VedicCalc()
        var horoscope = calc.generate(for: moment)
        horoscope.name = name ?? "Natal Chart"
        VedicCanvas.applyDisplayNames(to: &horoscope, with: ctx)
        h = horoscope

        calc.ctx.siderealEphemeris.julianDayMode = .civilTime
    }

    /// Initialize with a full VedicContext so calculation options (e.g. `.jhora`
    /// behavior, ayanamsa, varga variants) propagate into the generated chart.
    public init(name: String? = nil, for moment: Moment, vedicContext: VedicContext) {
        display = vedicContext.display
        calc = VedicCalc(context: vedicContext)
        var horoscope = calc.generate(for: moment)
        horoscope.name = name ?? "Natal Chart"
        VedicCanvas.applyDisplayNames(to: &horoscope, with: vedicContext.display)
        h = horoscope

        calc.ctx.siderealEphemeris.julianDayMode = .civilTime
    }

    public func dumpHoroscope() {
        print(JHoraChartReport.chartData(h, display: display))
    }

    /// Full natal chart data text matching JHora's chart_data.txt format.
    public func chartDataText() -> String {
        JHoraChartReport.chartData(h, display: display)
    }

    /// Divisional chart table matching JHora's divisionals.txt format.
    public func divisionalsText() -> String {
        JHoraChartReport.divisionals(h, display: display)
    }
}
