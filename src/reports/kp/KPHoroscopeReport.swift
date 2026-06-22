
import Foundation

public struct KPHoroscopeReportOptions {
    public var vimsottariDasa: Bool = false

    init() {}
}

/// Text-rendered KP natal report built on KP chart enrichment.
public struct KPHoroscopeReport {
    public let chart: KPChart
    public let horoscope: Horoscope
    public let display: DisplayContext
    public var options = KPHoroscopeReportOptions()

    public init(_ horoscope: Horoscope, display: DisplayContext? = nil) {
        var horoscope = horoscope
        let display = display ?? horoscope.ctx.display
        KPCanvas.applyDisplayNames(to: &horoscope, with: display)
        self.chart = KPChart(horoscope)
        self.horoscope = horoscope
        self.display = display
    }

    public init(for moment: Moment, name: String = "", display: DisplayContext = DisplayContext()) {
        var horoscope = KPCalc().generate(for: moment)
        horoscope.name = name
        self.init(horoscope, display: display)
    }

    public init(for moment: Moment, kpNo: Int, name: String = "", display: DisplayContext = DisplayContext()) {
        var horoscope = KPCalc().generate(for: moment, kpNo: kpNo)
        horoscope.name = name
        KPCanvas.applyDisplayNames(to: &horoscope, with: display)
        self.chart = KPChart(horoscope, kpNo: kpNo)
        self.horoscope = horoscope
        self.display = display
    }

    public var title: String {
        let chartName = horoscope.name.isEmpty ? "KP Natal Horoscope" : horoscope.name
        return "\(chartName) - KP Natal Horoscope - Mastrology"
    }

    public func markdownReport() -> TextReport {
        var report = TextReport(title: title, theme: .kp)
        report.addParallel(chartView(), rulingPlanetsTable().reportCaption("Ruling Planets"))
        report.addSection("House Significators")
        report.add(chart.houseSignificatorsTable())
        report.addSection("Planets")
        report.add(bodyTable())

        if options.vimsottariDasa {
            report.addSection("Vimsottari Dasa")
            report.add(VedicDasaView(horoscope: horoscope, display: display).timeline())
        }

        return report
    }

    public func rendered() -> String {
        markdownReport().rendered()
    }

    public func markdown(imageMode: TextReport.ImageMode = .embeddedDataURI) -> String {
        markdownReport().markdown(imageMode: imageMode)
    }

    @discardableResult
    public func writeMarkdown(to fileURL: URL, imageDirectoryName: String = "images") throws -> [URL] {
        try markdownReport().writeMarkdown(to: fileURL, imageDirectoryName: imageDirectoryName)
    }

    public func html(mode: HTMLReportMode = .visual) -> String {
        markdownReport().html(mode: mode)
    }

    @discardableResult
    public func writeHTML(to fileURL: URL, mode: HTMLReportMode = .visual) throws -> URL {
        try markdownReport().writeHTML(to: fileURL, mode: mode)
    }

    public func chartView() -> KPChartSVG {
        let isTamil = display.Bodies.DisplayLanguage == .Tamil
        return KPChartSVG(
            horoscope: horoscope,
            display: display,
            centerText: chart.centreText,
            reportCaption: isTamil ? "கே.பி ராசி கட்டம்" : "KP Rasi chart"
        )
    }

    public func chartSVG() -> String {
        chartView().rendered()
    }

    public func rulingPlanetsTable() -> DataTable {
        let ruling = KPRulingPlanets(in: horoscope)
        var table = DataTable(columns: [
            .init("Factor", width: 22),
            .init("Lords", width: 24),
        ])

        table.addRow(["Lagna Sign Lord", TextReportFormatting.grahaList(ruling.lagnaSignLords, display: display)])
        table.addRow(["Lagna Star Lord", TextReportFormatting.grahaList(ruling.lagnaStarLords, display: display)])
        table.addRow(["Lagna Sub Lord", TextReportFormatting.grahaList(ruling.lagnaSubLords, display: display)])
        table.addRow(["Moon Sign Lord", TextReportFormatting.grahaList(ruling.moonSignLords, display: display)])
        table.addRow(["Moon Star Lord", TextReportFormatting.grahaList(ruling.moonStarLords, display: display)])
        table.addRow(["Moon Sub Lord", TextReportFormatting.grahaList(ruling.moonSubLords, display: display)])
        table.addRow(["Day Lord", TextReportFormatting.grahaList(ruling.dayLords, display: display)])
        return table
    }

    public func houseSignificatorsTable() -> DataTable {
        KPHouseSignificatorsTable(horoscope).dataTable()
    }

    public func bodyTable() -> DataTable {
        let significations = KPPlanetSignifications(in: horoscope)
        return significations.dataTable()
    }
}
