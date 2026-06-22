
import Foundation

/// Text-rendered Sarvato Bhadra Chakra natal report.
public struct SBCNatalReport {
    public let canvas: SBCCanvas
    public var horoscope: Horoscope { canvas.h }
    public var display: DisplayContext { canvas.display }

    public init(_ horoscope: Horoscope, display: DisplayContext? = nil) {
        self.canvas = SBCCanvas(horoscope, with: display)
    }

    public init(for moment: Moment, name: String = "", display: DisplayContext = DisplayContext()) {
        var horoscope = SBCStrategy().generate(for: moment)
        horoscope.name = name
        self.init(horoscope, display: display)
    }

    public var title: String {
        let chartName = horoscope.name.isEmpty ? "SBC Natal Horoscope" : horoscope.name
        return "\(chartName) - SBC Natal Horoscope - Mastrology"
    }

    public func markdownReport() -> TextReport {
        var report = TextReport(title: title, theme: .sbc)
        report.add(VedicHoroscopeReport(horoscope, display: display).shortBioSection())
        report.addSection("SBC Chart")
        report.add(chart())
        report.addSection("Star Vedhas Info")
        report.add(starVedhaTable())
        report.addSection("Sign Vedhas Info")
        report.add(signVedhaTable())
        report.addSection("Bodies Data")
        report.add(bodyTable())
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

    public func chart() -> SBCChartSVG {
        SBCChartSVG(canvas: canvas)
    }

    public func chartSVG() -> String {
        chart().rendered()
    }

    public func starVedhaTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Planet", width: 10),
            .init("VedhaType", width: 10),
            .init("Vedha on Star", width: 16),
            .init("Planets in Vedha Stars", width: 34),
        ])

        for vedha in canvas.starVedhas {
            table.addRow([
                TextReportFormatting.grahaName(vedha.graha, display: display),
                vedha.vedha.sbcDisplayName,
                starName(vedha.targetStar),
                bodyNames(canvas.bodies(in: vedha.targetStar)),
            ])
        }
        return table
    }

    public func signVedhaTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Planet", width: 10),
            .init("VedhaType", width: 10),
            .init("Vedha on Signs", width: 14),
            .init("Planets in Vedha Signs", width: 34),
        ])

        for vedha in canvas.signVedhas {
            table.addRow([
                TextReportFormatting.grahaName(vedha.graha, display: display),
                vedha.vedha.sbcDisplayName,
                TextReportFormatting.signName(vedha.targetSign, display: display),
                bodyNames(canvas.bodies(in: vedha.targetSign)),
            ])
        }
        return table
    }

    public func bodyTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Name", width: 12),
            .init("Longitude", width: 16, alignment: .right),
            .init("Nakshatra", width: 14),
            .init("Star Lord", width: 10),
            .init("Sign", width: 8),
            .init("Speed", width: 10, alignment: .right),
            .init("Navamsa", width: 9),
        ])

        for graha in horoscope.grahas {
            let sign = graha.sidereal.sign ?? graha.longi.toZodiacSign(with: display)
            let star = graha.sidereal.star as? Nakshatra28 ?? Nakshatra28(longitude: graha.longi)
            table.addRow([
                graha.name ?? TextReportFormatting.grahaName(graha.code, display: display),
                graha.sidereal.formattedLongitude(in: sign),
                starName(star.code),
                TextReportFormatting.grahaAbbr(star.lordCode, display: display),
                sign.abbr ?? "-",
                String(format: "%.5f", graha.sidereal.NumericSpeed),
                graha.longi.toNavamsaSign(with: display).abbr ?? "-",
            ])
        }
        return table
    }

    private func starName(_ star: Nakshatra28.Name) -> String {
        let named = Nakshatra28Names.displayed(Nakshatra28(star), with: display) as? Nakshatra28
        return named?.name ?? "\(star)"
    }

    private func bodyNames(_ bodies: [any CelestialBody]) -> String {
        let names = bodies.compactMap { body -> String? in
            guard let graha = body as? any Graha else { return nil }
            return graha.name ?? TextReportFormatting.grahaName(graha.code, display: display)
        }
        return names.isEmpty ? "-" : names.joined(separator: " ")
    }
}
