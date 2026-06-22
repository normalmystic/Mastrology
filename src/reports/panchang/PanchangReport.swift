
import Foundation

/// Text panchang page for a single populated horoscope moment.
public struct PanchangReport {
    public let horoscope: Horoscope
    public let display: DisplayContext

    public init(_ horoscope: Horoscope, display: DisplayContext? = nil) {
        self.horoscope = horoscope
        self.display = display ?? horoscope.ctx.display
    }

    public init(for moment: Moment, name: String = "", display: DisplayContext = DisplayContext()) {
        var horoscope = VedicCalc().generate(for: moment)
        horoscope.name = name
        self.init(horoscope, display: display)
    }

    public var title: String {
        let chartName = horoscope.name.isEmpty ? "Panchang" : horoscope.name
        return "\(chartName) - Panchang - Mastrology"
    }

    public func markdownReport() -> TextReport {
        var report = TextReport(title: title, theme: .panchang)
        report.add(dataSection())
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

    public func dataSection() -> DataSection {
        let chart = VedicChart(horoscope)
        let sunTime = SunTime(moment: horoscope.moment, context: horoscope.ctx)
        let nakshatra = chart.longitude(of: .moon).map(PanchangNakshatra.init(moon:))
        let horaiLord = Horai(moment: horoscope.moment, context: horoscope.ctx).horaiLord
        let kalaLord = Kaalam(moment: horoscope.moment, context: horoscope.ctx).kalaLord
        let expanded = Panchang(moment: horoscope.moment, context: horoscope.ctx)
        let hijri = HijriCalendar.tabularDate(for: horoscope.moment, context: horoscope.ctx)
        let pakshiBird = nakshatra.map {
            PanchaPakshiTimeline(moment: horoscope.moment, context: horoscope.ctx, birthStar: $0.name).mainBird()
        }
        let trikalam = expanded.trikalam()
        let sankranti = expanded.nextSankranti()

        return DataSection(title: "Panchang Data", labelWidth: 12) {
            ("Date", TextReportFormatting.date(horoscope.moment))
            ("Weekday", "\(sunTime.wday)")
            ("Sunrise", TextReportFormatting.dateTime(sunTime.sunriseMoment))
            ("Sunset", TextReportFormatting.dateTime(sunTime.sunsetMoment))
            ("Tithi", chart.tithi()?.displayFullString(with: display) ?? "-")
            ("Nakshatra", nakshatra?.displayFullString(with: display) ?? "-")
            ("Yoga", chart.yoga()?.displayFullString(with: display) ?? "-")
            ("Karana", chart.karana()?.displayFullString(with: display) ?? "-")
            ("Horai", horaiLord.map { TextReportFormatting.grahaName($0, display: display) } ?? "-")
            ("Kala", kalaLord.map { TextReportFormatting.grahaName($0, display: display) } ?? "-")
            Divider()
            ("Hijri", "\(hijri.year)-\(String(format: "%02d", hijri.month))-\(String(format: "%02d", hijri.day))")
            ("Rahu Kalam", trikalam[.rahuKalam].map(windowText) ?? "-")
            ("Yamaganda", trikalam[.yamaGandam].map(windowText) ?? "-")
            ("Gulika", trikalam[.gulikai].map(windowText) ?? "-")
            ("Abhijit", windowText(expanded.abhijitMuhurta()))
            ("Brahma", windowText(expanded.brahmaMuhurta()))
            ("Godhuli", windowText(expanded.godhuliMuhurta()))
            ("Durmuhurta", windowsText(expanded.durmuhurta()))
            ("Amrita Gadiya", expanded.amritaGadiya().map(windowText) ?? "-")
            ("Varjyam", windowsText(expanded.varjyam()))
            ("Next Sankranti", "\(TextReportFormatting.dateTime(sankranti.moment)) (month \(sankranti.solarMonth))")
            ("Pancha Pakshi", pakshiBird.map(birdText) ?? "-")
        }
    }

    private func windowText(_ window: PanchangTimeWindow) -> String {
        "\(window.start.formattedTime())-\(window.end.formattedTime())"
    }

    private func windowsText(_ windows: [PanchangTimeWindow]) -> String {
        guard !windows.isEmpty else { return "-" }
        return windows.map(windowText).joined(separator: ", ")
    }

    private func birdText(_ bird: PanchaPakshiBird) -> String {
        switch bird {
        case .vulture: return "Vulture"
        case .owl: return "Owl"
        case .crow: return "Crow"
        case .cock: return "Cock"
        case .peacock: return "Peacock"
        }
    }
}
