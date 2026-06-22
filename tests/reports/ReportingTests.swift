import Foundation
import Testing
@testable import Mastrology

@Suite("Reporting facades")
struct ReportingTests {
    private let place = Place("Trichy", longitude: "78.41", latitude: "10.49")
    private let display = DisplayContext()

    @Test("KP diagnostics exposes canonical sub table sizes")
    func kpDiagnosticsTables() {
        let report = KPDiagnosticsReport(display: display)

        #expect(report.subsTable().rows.count == 249)
        #expect(report.subSubsTable().rows.count == 2193)
    }

    @Test("Search report renders query and result table")
    func searchReportRendersQuery() async throws {
        let start = Moment(2024, 1, 1, 0, 0, 0, place)
        let end = Moment(2024, 12, 31, 0, 0, 0, place)

        let report = try await QuerySearchReport(
            query: "jupiter aspects moon and not saturn is retrograde",
            from: start,
            to: end
        )
        let rendered = report.rendered()

        #expect(rendered.contains("# Search"))
        #expect(!rendered.contains("- Mastrology"))
        #expect(rendered.contains("jupiter aspects moon"))
        #expect(!report.results.isEmpty)
        #expect(rendered.contains("| Timings"))
    }

    @Test("Vedic report includes report page sections")
    func vedicReportSections() {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let report = VedicHoroscopeReport(for: moment, name: "Hari", display: display)
        let rendered = report.rendered()

        #expect(rendered.contains("# Hari - Vedic Natal Horoscope"))
        #expect(!rendered.contains("- Mastrology"))
        #expect(rendered.contains("![Rasi chart](data:image/svg+xml;base64,"))
        #expect(rendered.contains("![Navamsa chart](data:image/svg+xml;base64,"))
        #expect(rendered.contains("## Vedic Body Calculations"))
        #expect(rendered.contains("## Auxiliary Vedic Points"))
        #expect(rendered.contains("Dhooma"))
        #expect(rendered.contains("Hora Lagna"))
        #expect(rendered.contains("## Sahamas"))
        #expect(rendered.contains("Punya"))
        #expect(rendered.contains("## Arudhas and Varnadas"))
        #expect(rendered.contains("Bhava Arudha"))
        #expect(rendered.contains("Varnada"))
        #expect(rendered.contains("## Panchang Info"))
        #expect(rendered.contains("## Vimsottari Dasa (year = 365 days)"))
        #expect(rendered.contains("At birth, in Saturn maha dasa balance: 16 years 11 months 12 days"))
        #expect(rendered.contains("## Ashtakavarga"))
        #expect(decodedSVGs(from: rendered).first?.contains("<svg") == true)

        let linked = report.markdown(imageMode: .linkedAssets(pathPrefix: "charts"))
        #expect(linked.contains("![Rasi chart](charts/rasi-chart.svg)"))
        #expect(linked.contains("![Navamsa chart](charts/navamsa-chart.svg)"))
        #expect(!linked.contains("data:image/svg+xml;base64"))
        #expect(report.markdownReport().imageAssets.count == 4)
    }

    @Test("SBC report includes SVG chakra")
    func sbcReportIncludesSVGChakra() {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let rendered = SBCNatalReport(for: moment, name: "Hari", display: display).rendered()

        #expect(rendered.contains("## SBC Chart"))
        #expect(rendered.contains("![Sarvato Bhadra Chakra chart](data:image/svg+xml;base64,"))

        let svgs = decodedSVGs(from: rendered)
        #expect(svgs.contains { $0.contains("<svg width='900' height='900'") })
        #expect(svgs.contains { $0.contains("Krittika") })
        #expect(svgs.contains { $0.contains("style='fill:#fff7cf;stroke:black") })
 // Second ring (consonants) uses a slightly darker yellow than nakshatras.
        #expect(svgs.contains { $0.contains("x='100.00' y='100.00'") && $0.contains("style='fill:#f2e6b0;stroke:black") })
 // Tithi / weekday band uses red fill.
        #expect(svgs.contains { $0.contains("style='fill:#e8a0a0;stroke:black") })
        #expect(svgs.contains { $0.contains("x='150.00' y='13.00'") && $0.contains("Krittika") })
        #expect(svgs.contains { $0.contains("x='150.00' y='893.00'") && $0.contains("Sravana") })
 // Left/right star names are rotated vertically to fit their side bands.
        #expect(svgs.contains { $0.contains("transform='rotate(-90.00,13.00,350.00)'") && $0.contains("Revati") })
        #expect(svgs.contains { $0.contains("transform='rotate(-90.00,887.00,250.00)'") && $0.contains("P.Phalguni") })
    }

    @Test("Markdown report writes linked SVG assets")
    func markdownReportWritesLinkedSVGAssets() throws {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let report = VedicHoroscopeReport(for: moment, name: "Hari", display: display)
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("mastrology-report-\(UUID().uuidString)", isDirectory: true)
        let fileURL = folder.appendingPathComponent("hari.md")

        let assets = try report.writeMarkdown(to: fileURL, imageDirectoryName: "charts")
        let markdown = try String(contentsOf: fileURL, encoding: .utf8)
        let rasiSVG = try String(
            contentsOf: folder.appendingPathComponent("charts").appendingPathComponent("rasi-chart.svg"),
            encoding: .utf8
        )

        #expect(assets.count == 4)
        #expect(markdown.contains("![Rasi chart](charts/rasi-chart.svg)"))
        #expect(markdown.contains("# Hari - Vedic Natal Horoscope"))
        #expect(rasiSVG.contains("<svg"))

        try? FileManager.default.removeItem(at: folder)
    }

    @Test("Visual HTML report is a styled document with semantic structure")
    func visualHTMLReportStructure() {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let html = VedicHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .visual)

        #expect(html.hasPrefix("<!DOCTYPE html>"))
        #expect(html.contains("<body class=\"report report--visual\">"))
 // The "- Mastrology" brand is dropped (kept in the footer); the heading is
 // just the name and the report type moves to the subtitle.
        #expect(html.contains("<title>Hari - Vedic Natal Horoscope</title>"))
        #expect(html.contains("<h1>Hari</h1>"))
        #expect(html.contains("<p class=\"report__subtitle\">Vedic Natal Horoscope · Generated"))
        #expect(html.contains("<h2>Vedic Body Calculations</h2>"))
        #expect(html.contains("<table class=\"data-table\">"))
        #expect(html.contains("<dl class=\"kv\">"))
        #expect(html.contains("<figure class=\"chart\">"))
 // Charts are inlined as live SVG, not embedded data URIs.
        #expect(html.contains("<svg"))
        #expect(!html.contains("data:image/svg+xml;base64"))
        #expect(html.contains("grid-template-columns: 240px minmax(0, 1fr)"))
        #expect(html.contains("width: 100%; min-width: 0;"))
        #expect(html.contains("linear-gradient"))
        #expect(html.hasSuffix("</html>"))
    }

    @Test("Print HTML report is optimised for black/white")
    func printHTMLReportIsBlackAndWhite() {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let html = VedicHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .print)

        #expect(html.contains("<body class=\"report report--print\">"))
        #expect(html.contains("@media print"))
        #expect(html.contains("size: A4"))
        #expect(html.contains("page-break-inside: avoid"))
        #expect(html.contains("grayscale(100%)"))
 // The print theme avoids colour backgrounds/gradients.
        #expect(!html.contains("linear-gradient"))
    }

    @Test("HTML table columns honour DataTable width via colgroup")
    func htmlTableColumnsHonourWidth() {
        var table = DataTable(columns: [
            .init("Name", width: 10),
            .init("Longitude", width: 44, alignment: .right),
        ])
        table.addRow(["Sun", "324-38-55"])
        var report = TextReport(title: "Widths")
        report.add(table)

        let html = report.html(mode: .visual)
        #expect(html.contains("<table class=\"data-table\">"))
        #expect(html.contains("<col style=\"width: 10ch; min-width: 10ch\">"))
        #expect(html.contains("<col style=\"width: 44ch; min-width: 44ch\">"))
        #expect(html.contains("table.data-table { width: max-content; min-width: 100%;"))
    }

    @Test("HTML escapes table and heading content")
    func htmlEscapesContent() {
        var report = TextReport(title: "Title <should> & \"escape\"")
        report.addSection("Section <b>")
        var table = DataTable(columns: [.init("Col & <x>", width: 8)])
        table.addRow(["a < b & c"])
        report.add(table)

        let html = report.html(mode: .visual)
        #expect(html.contains("Title &lt;should&gt; &amp; &quot;escape&quot;"))
        #expect(html.contains("<h2>Section &lt;b&gt;</h2>"))
        #expect(html.contains("<th scope=\"col\">Col &amp; &lt;x&gt;</th>"))
        #expect(html.contains("<td>a &lt; b &amp; c</td>"))
    }

    @Test("Numeric columns are right-aligned in HTML tables")
    func htmlNumericColumnsAreRightAligned() {
        let html = KPDiagnosticsReport(display: display).html(includeSubSubs: false, mode: .visual)
        #expect(html.contains("<th scope=\"col\" class=\"num\">Sub No</th>"))
        #expect(html.contains("<td class=\"num\">"))
    }

    @Test("Tables are wrapped in a responsive scroll container")
    func htmlTablesAreResponsive() {
        let html = KPDiagnosticsReport(display: display).html(includeSubSubs: false, mode: .visual)
        #expect(html.contains("<div class=\"table-wrap\">"))
        #expect(html.contains(".table-wrap { overflow-x: auto"))
    }

    @Test("Visual theme supports dark mode")
    func visualThemeSupportsDarkMode() {
        let html = TextReport(title: "Dark").html(mode: .visual)
        #expect(html.contains("@media (prefers-color-scheme: dark)"))
    }

    @Test("Document language follows content script")
    func documentLanguageFollowsScript() {
        let english = VedicHoroscopeReport(
            for: Moment(1979, 3, 9, 12, 55, 0, place),
            name: "Hari",
            display: display
        ).html(mode: .visual)
        #expect(english.contains("<html lang=\"en\">"))

        let tamil = VedicHoroscopeReport(
            for: Moment(1979, 3, 9, 12, 55, 0, place),
            name: "ஹரிகிருஷ்ணா",
            display: display
        ).html(mode: .visual)
        #expect(tamil.contains("<html lang=\"ta\">"))
    }

    @Test("writeHTML produces a self-contained file in both modes")
    func writeHTMLProducesSelfContainedFiles() throws {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let report = VedicHoroscopeReport(for: moment, name: "Hari", display: display)
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("mastrology-html-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let visualURL = folder.appendingPathComponent("hari.html")
        let printURL = folder.appendingPathComponent("hari.print.html")
        _ = try report.writeHTML(to: visualURL, mode: .visual)
        _ = try report.writeHTML(to: printURL, mode: .print)

        let visual = try String(contentsOf: visualURL, encoding: .utf8)
        let print = try String(contentsOf: printURL, encoding: .utf8)

        #expect(visual.contains("report--visual"))
        #expect(visual.contains("<svg"))
        #expect(print.contains("report--print"))
 // No sidecar asset directory is required for HTML.
        #expect(!FileManager.default.fileExists(atPath: folder.appendingPathComponent("images").path))

        try? FileManager.default.removeItem(at: folder)
    }

    @Test("Visual report has a sticky table of contents linked to sections")
    func visualReportHasTableOfContents() {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let html = VedicHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .visual)

        #expect(html.contains("<nav class=\"report__toc\">"))
        #expect(html.contains("<a href=\"#sec-vimsottari-dasa-year-365-days\">"))
        #expect(html.contains("id=\"sec-vimsottari-dasa-year-365-days\""))
 // Following a contents link expands a collapsed section (visual only).
        #expect(html.contains("el.open = true"))
 // The print theme keeps the original flat layout (no TOC, no script).
        let print = VedicHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .print)
        #expect(!print.contains("report__toc"))
        #expect(!print.contains("<script>"))
    }

    @Test("Visual sections are collapsible without losing heading semantics")
    func visualSectionsAreCollapsible() {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let html = VedicHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .visual)

        #expect(html.contains("<details class=\"report__section\""))
        #expect(html.contains("<summary><h2>Vedic Body Calculations</h2>"))
 // Print keeps plain headings.
        let print = VedicHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .print)
        #expect(!print.contains("report__section"))
        #expect(print.contains("<h2>Vedic Body Calculations</h2>"))
    }

    @Test("Tamil Vedic report includes short bio and dasa narrative text")
    func tamilVedicNarrativeText() {
        var tamilDisplay = DisplayContext()
        tamilDisplay.Bodies.DisplayLanguage = .Tamil
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let rendered = VedicHoroscopeReport(for: moment, name: "Hari", display: tamilDisplay).rendered()

        #expect(rendered.contains("அன்று,"))
        #expect(rendered.contains("சுபஜனனம்."))
        #expect(rendered.contains("சூரிய உதயம்"))
        #expect(rendered.contains("அயனாம்சம்"))
        #expect(rendered.contains("விம்சோத்தரி தசை (வருடம் = 365 நாட்கள்)"))
        #expect(rendered.contains("பிறப்பில்,"))
        #expect(rendered.contains("தசை புக்தி அந்தர சூட்சம"))
        #expect(rendered.contains("மகா தசை"))
        #expect(rendered.contains("புக்தி முடிவுகள்"))
    }

    @Test("Visual dasa renders a segmented timeline; print and Markdown keep the table")
    func dasaTimelineRendersInVisualOnly() {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let report = VedicHoroscopeReport(for: moment, name: "Hari", display: display)

        let visual = report.html(mode: .visual)
        #expect(visual.contains("<div class=\"bhuktis\">"))
        #expect(visual.contains("class=\"bhukti b-"))
        #expect(visual.contains("class=\"bend "))
        #expect(visual.contains("<div class=\"bhukti-legend\">"))

        let print = report.html(mode: .print)
        #expect(!print.contains("bhuktis"))
 // The dasa data is still a table in print and Markdown.
        let markdown = report.rendered()
        #expect(markdown.contains("Bhukti ends:") || markdown.contains("புக்தி முடிவுகள்"))
    }

    @Test("Theme accent drives the visual palette per tradition")
    func themeAccentAppliesToVisual() {
        let moment = Moment(1979, 3, 9, 12, 55, 0, place)
        let vedic = VedicHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .visual)
        #expect(vedic.contains("--accent: #b1740f;"))

        let kp = KPHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .visual)
        #expect(kp.contains("--accent: #4a3fa0;"))

 // Themes do not leak into the print theme.
        let print = VedicHoroscopeReport(for: moment, name: "Hari", display: display).html(mode: .print)
        #expect(!print.contains("--accent:"))
    }

    private func decodedSVGs(from markdown: String) -> [String] {
        let pattern = #"data:image/svg\+xml;base64,([A-Za-z0-9+/=]+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(markdown.startIndex..<markdown.endIndex, in: markdown)

        return regex.matches(in: markdown, range: range).compactMap { match in
            guard let base64Range = Range(match.range(at: 1), in: markdown),
                  let data = Data(base64Encoded: String(markdown[base64Range]))
            else { return nil }
            return String(data: data, encoding: .utf8)
        }
    }
}
