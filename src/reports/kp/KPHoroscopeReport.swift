
import Foundation

/// Text-rendered KP natal report built on KP chart enrichment.
public struct KPHoroscopeReport {
    public let horoscope: Horoscope
    public let display: DisplayContext

    public init(_ horoscope: Horoscope, display: DisplayContext? = nil) {
        var horoscope = horoscope
        let display = display ?? horoscope.ctx.display
        KPCanvas.applyDisplayNames(to: &horoscope, with: display)
        self.horoscope = horoscope
        self.display = display
    }

    public init(for moment: Moment, name: String = "", display: DisplayContext = DisplayContext()) {
        var horoscope = KPCalc().generate(for: moment)
        horoscope.name = name
        self.init(horoscope, display: display)
    }

    public var title: String {
        let chartName = horoscope.name.isEmpty ? "KP Natal Horoscope" : horoscope.name
        return "\(chartName) - KP Natal Horoscope - Mastrology"
    }

    public func markdownReport() -> TextReport {
        var report = TextReport(title: title, theme: .kp)
        report.add(VedicHoroscopeReport(horoscope, display: display).shortBioSection())
        report.addSection("Chart")
        report.addSVG(chartSVG(), alt: display.Bodies.DisplayLanguage == .Tamil ? "கே.பி ராசி கட்டம்" : "KP Rasi chart")
        report.addSection("Ruling Planets")
        report.add(rulingPlanetsTable())
        report.addSection("House Significators")
        report.add(houseSignificatorsTable())
        report.addSection("KP Body Calculations")
        report.add(bodyTable())
        report.addSection("Vimsottari Dasa")
        report.add(VedicDasaView(horoscope: horoscope, display: display).timeline())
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

    public func chartSVG() -> String {
        ZodiacChartSVG(
            horoscope: horoscope,
            display: display,
            centerText: display.Bodies.DisplayLanguage == .Tamil ? "ராசி" : "Rasi"
        ).rendered()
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
        var table = DataTable(columns: [
            .init("House", width: 6),
            .init("Sign", width: 6),
            .init("Star", width: 6),
            .init("Sub", width: 6),
            .init("SubSub", width: 7),
            .init("Significators", width: 42),
        ])

        for house in KPHouseSignificators.all(in: horoscope) {
            let significators = [
                TextReportFormatting.grahaList(house.grahasInStarOfOccupants, display: display, empty: ""),
                TextReportFormatting.grahaList(house.occupants, display: display, empty: "-"),
                TextReportFormatting.grahaList(house.grahasInStarOfSignLord, display: display, empty: ""),
                TextReportFormatting.grahaList(house.signLords, display: display, empty: "-"),
            ].filter { !$0.isEmpty }.joined(separator: "  ")

            table.addRow([
                house.cuspName,
                TextReportFormatting.grahaAbbr(house.signLord, display: display),
                TextReportFormatting.grahaAbbr(house.starLord, display: display),
                TextReportFormatting.grahaAbbr(house.subLord, display: display),
                TextReportFormatting.grahaAbbr(house.subSubLord, display: display),
                significators,
            ])
        }
        return table
    }

    public func bodyTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Body", width: 12),
            .init("Sign", width: 6),
            .init("Star", width: 6),
            .init("Sub", width: 6),
            .init("SubSub", width: 7),
            .init("Longitude", width: 16, alignment: .right),
            .init("Nakshatra", width: 14),
        ])

        for graha in horoscope.grahas {
            let sign = graha.sidereal.sign ?? graha.longi.toZodiacSign(with: display)
            let star = graha.sidereal.star as? Nakshatra27 ?? graha.longi.toNakshatra27()
            table.addRow([
                graha.name ?? TextReportFormatting.grahaName(graha.code, display: display),
                TextReportFormatting.grahaAbbr(KPLookup.signLord(of: graha), display: display),
                TextReportFormatting.grahaAbbr(KPLookup.starLord(of: graha), display: display),
                TextReportFormatting.grahaAbbr(KPLookup.subLord(of: graha), display: display),
                TextReportFormatting.grahaAbbr(KPLookup.subSubLord(of: graha), display: display),
                graha.sidereal.formattedLongitude(in: sign),
                "\(TextReportFormatting.nakshatraName(star.code, display: display))(\(graha.longi.toNakshatra27Pada()))",
            ])
        }
        return table
    }
}
