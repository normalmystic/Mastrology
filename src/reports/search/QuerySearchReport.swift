// Renders [SearchResult] from the query search engine: a ranked summary table with
// closeness columns/bars and peak time, plus an optional per-result explanation trace.
// Markdown/HTML visual+print parity via the shared TextReport pipeline.

import Foundation

public struct QuerySearchReport {
 /// The completed search this report renders (plan + results, from one scan).
    public let explanation: SearchExplanation
    public let showTrace: Bool

    public var queryText: String { explanation.plan.originalQuery }
    public var originalQuery: String { explanation.plan.originalQuery }
    public var results: [SearchResult] { explanation.results }
    public var expandedQuery: String? { explanation.plan.expandedQuery }
    public var postFilterDescriptors: [QueryPostFilterDescriptor] { explanation.plan.postFilterDescriptors }
    public var expansionNotes: [String] { explanation.plan.expansionNotes }
    public var placeName: String? { explanation.start.place.name }

 /// Wrap an already-completed search.
    public init(_ explanation: SearchExplanation, showTrace: Bool = false) {
        self.explanation = explanation
        self.showTrace = showTrace
    }

 /// Build a report by running `query` over a date range. This is the primary
 /// entry point: give it a query and it performs the single scan internally.
    public init(
        query: String,
        from start: Moment,
        to end: Moment,
        options: SearchOptions = SearchOptions(step: .days(1), sort: .byPeakCloseness),
        natal: Moment? = nil,
        showTrace: Bool = false
    ) async throws {
        let system = SearchSystem(options: options, natal: natal)
        self.explanation = try await system.run(query, from: start, to: end)
        self.showTrace = showTrace
    }

    public func markdownReport() -> TextReport {
        var report = TextReport(title: "Search - Mastrology", theme: .search)
        if let p = placeName { report.addTitle(p) }
        report.add("Query:")
        report.addPreformatted(originalQuery)
        if let expandedQuery,
           expandedQuery.trimmingCharacters(in: .whitespacesAndNewlines) != originalQuery.trimmingCharacters(in: .whitespacesAndNewlines) {
            report.add("Expanded query:")
            report.addPreformatted(expandedQuery)
        }
        if !expansionNotes.isEmpty {
            report.add("Expansion notes:\n" + expansionNotes.map { "- \($0)" }.joined(separator: "\n"))
        }
        if !postFilterDescriptors.isEmpty {
            report.add("Post-filter descriptors (not automatically applied):\n" + postFilterDescriptors.map { "- \($0.description)" }.joined(separator: "\n"))
        }

        if results.isEmpty {
            report.add("No matches found.")
            return report
        }

        report.add(summaryTable())

        if showTrace {
            for r in results {
                report.addSection("#\(r.rank) — \(timing(r))")
                if let s = r.startReason { report.add("Start: \(s)") }
                if let e = r.endReason { report.add("End: \(e)") }
                if let trace = r.trace {
                    report.addPreformatted(SearchTraceReport.tree(trace, indent: 0).joined(separator: "\n"))
                }
            }
        }
        return report
    }

    public func summaryTable() -> DataTable {
        var table = DataTable(columns: [
            .init("#", width: 4),
            .init("Timings", width: 34),
            .init("Days", width: 7),
            .init("Peak", width: 7),
            .init("Closeness", width: 14),
            .init("Match", width: 48),
        ])
        for r in results {
            let peak = r.closeness?.peak.score ?? (r.trace?.matched == true ? 1 : 0)
            table.addRow([
                "\(r.rank)",
                timing(r),
                String(format: "%.1f", r.durationDays),
                SearchTraceReport.pct(peak),
                SearchTraceReport.bar(peak),
                r.message.trimmingCharacters(in: .whitespaces),
            ])
        }
        return table
    }

    private func timing(_ r: SearchResult) -> String {
        "\(TextReportFormatting.dateTime(r.start)) → \(TextReportFormatting.dateTime(r.end))"
    }

 // MARK: - Output

    public func rendered() -> String { markdownReport().rendered() }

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
}
