
import Foundation

/// Diagnostic text tables for the generated KP sub and sub-sub maps.
public struct KPDiagnosticsReport: Sendable {
    public let display: DisplayContext

    public init(display: DisplayContext = DisplayContext()) {
        self.display = display
    }

    public func markdownReport(includeSubSubs: Bool = true) -> TextReport {
        var report = TextReport(title: "KP - Mastrology", theme: .kp)
        report.add(subsTable())
        if includeSubSubs {
            report.add(subSubsTable())
        }
        return report
    }

    public func rendered(includeSubSubs: Bool = true) -> String {
        markdownReport(includeSubSubs: includeSubSubs).rendered()
    }

    public func markdown(includeSubSubs: Bool = true, imageMode: TextReport.ImageMode = .embeddedDataURI) -> String {
        markdownReport(includeSubSubs: includeSubSubs).markdown(imageMode: imageMode)
    }

    @discardableResult
    public func writeMarkdown(to fileURL: URL, imageDirectoryName: String = "images", includeSubSubs: Bool = true) throws -> [URL] {
        try markdownReport(includeSubSubs: includeSubSubs).writeMarkdown(to: fileURL, imageDirectoryName: imageDirectoryName)
    }

    public func html(includeSubSubs: Bool = true, mode: HTMLReportMode = .visual) -> String {
        markdownReport(includeSubSubs: includeSubSubs).html(mode: mode)
    }

    @discardableResult
    public func writeHTML(to fileURL: URL, mode: HTMLReportMode = .visual, includeSubSubs: Bool = true) throws -> URL {
        try markdownReport(includeSubSubs: includeSubSubs).writeHTML(to: fileURL, mode: mode)
    }

    public func subsTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Sub No", width: 7, alignment: .right),
            .init("Sign", width: 6),
            .init("Star", width: 12),
            .init("Sign Lord", width: 9),
            .init("Star Lord", width: 9),
            .init("Sub Lord", width: 9),
            .init("Start", width: 10, alignment: .right),
            .init("End", width: 10, alignment: .right),
        ])

        for sub in KPSubMap().subs {
            table.addRow([
                "\(sub.number)",
                TextReportFormatting.signAbbr(sub.signId, display: display),
                TextReportFormatting.nakshatraAbbr(sub.starId, display: display),
                TextReportFormatting.grahaAbbr(sub.signLord, display: display),
                TextReportFormatting.grahaAbbr(sub.starLord, display: display),
                TextReportFormatting.grahaAbbr(sub.subLord, display: display),
                sub.span.start.formattedDMS(),
                sub.span.end.formattedDMS(),
            ])
        }
        return table
    }

    public func subSubsTable() -> DataTable {
        var table = DataTable(columns: [
            .init("SubSub No", width: 9, alignment: .right),
            .init("Sub No", width: 7, alignment: .right),
            .init("Sign", width: 6),
            .init("Star", width: 12),
            .init("Sign Lord", width: 9),
            .init("Star Lord", width: 9),
            .init("Sub Lord", width: 9),
            .init("SubSub Lord", width: 11),
            .init("Start", width: 10, alignment: .right),
            .init("End", width: 10, alignment: .right),
        ])

        for subSub in KPSubMap().subSubs {
            table.addRow([
                "\(subSub.number)",
                "\(subSub.subNo)",
                TextReportFormatting.signAbbr(subSub.signId, display: display),
                TextReportFormatting.nakshatraAbbr(subSub.starId, display: display),
                TextReportFormatting.grahaAbbr(subSub.signLord, display: display),
                TextReportFormatting.grahaAbbr(subSub.starLord, display: display),
                TextReportFormatting.grahaAbbr(subSub.subLord, display: display),
                TextReportFormatting.grahaAbbr(subSub.subSubLord, display: display),
                subSub.span.start.formattedDMS(),
                subSub.span.end.formattedDMS(),
            ])
        }
        return table
    }
}
