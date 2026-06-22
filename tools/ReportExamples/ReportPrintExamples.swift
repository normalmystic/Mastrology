
import Foundation
import Mastrology

///
/// These return rendered Markdown or write Markdown files with linked SVG assets.
enum ReportPrintExamples {
    /// A named report ready to be emitted in any supported format.
    struct Sample {
        let stem: String
        let report: TextReport
    }

    /// All example reports, each built once and renderable as Markdown or HTML.
    static func samples(display: DisplayContext = DisplayContext()) -> [Sample] {
        // Fictional sample charts for demonstration only — not real people.
        return [
            Sample(
                stem: "sample-kp",
                report: KPHoroscopeReport(
                    for: Moment(1990, 1, 1, 12, 0, 0, Places.Tamil.Trichy),
                    name: "மாதிரி (Sample A)",
                    display: display
                ).markdownReport()
            ),
            Sample(
                stem: "sample-vedic",
                report: VedicHoroscopeReport(
                    for: Moment(1990, 1, 1, 12, 0, 0, Places.Tamil.Trichy),
                    name: "மாதிரி (Sample A)",
                    display: display
                ).markdownReport()
            ),
            Sample(
                stem: "sample-sbc",
                report: SBCNatalReport(
                    for: Moment(1990, 1, 1, 12, 0, 0, Places.Tamil.Trichy),
                    name: "மாதிரி (Sample A)",
                    display: display
                ).markdownReport()
            )
        ]
    }

    /// Writes every example report as Markdown (with linked SVG assets) plus
    /// self-contained HTML in both `visual` and `print` modes.
    @discardableResult
    static func writeAll(
        to folderURL: URL,
        display: DisplayContext = DisplayContext(),
        progress: ((String) -> Void)? = nil
    ) throws -> [URL] {
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)

        var written: [URL] = []
        for sample in samples(display: display) {
            progress?(sample.stem)

            let markdownURL = folderURL.appendingPathComponent("\(sample.stem).md")
            let assets = try sample.report.writeMarkdown(
                to: markdownURL,
                imageDirectoryName: "\(sample.stem)-images"
            )
            written.append(markdownURL)
            written.append(contentsOf: assets)

            let visualURL = folderURL.appendingPathComponent("\(sample.stem).html")
            written.append(try sample.report.writeHTML(to: visualURL, mode: .visual))

            let printURL = folderURL.appendingPathComponent("\(sample.stem).print.html")
            written.append(try sample.report.writeHTML(to: printURL, mode: .print))
        }
        return written
    }
}
