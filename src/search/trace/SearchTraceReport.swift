// Renders the per-result explanation: the expression tree with the concrete chart values
// that satisfied each clause, the peak moment + closeness, and boundary reasons. This is
// the audit trail that answers "why was this range selected, and why ranked here".

import Foundation

public enum SearchTraceReport {

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        f.timeZone = TimeZone(identifier: "UTC")
        return f
    }()

 /// Render a full search run as Markdown.
    public static func markdown(_ results: [SearchResult], query: String) -> String {
        var lines: [String] = []
        lines.append("# Search: `\(query)`")
        lines.append("")
        if results.isEmpty {
            lines.append("_No matches found._")
            return lines.joined(separator: "\n")
        }
        lines.append("**\(results.count)** result\(results.count == 1 ? "" : "s").")
        lines.append("")
        for r in results {
            lines.append(contentsOf: resultMarkdown(r, total: results.count))
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }

 /// Render one result as Markdown lines.
    public static func resultMarkdown(_ r: SearchResult, total: Int) -> [String] {
        var lines: [String] = []
        let range = "\(dateFormatter.string(from: r.start.date)) → \(dateFormatter.string(from: r.end.date))"
        lines.append("## #\(r.rank) of \(total) — \(range)")
        let dur = String(format: "%.2f days", r.durationDays)
        lines.append("- Duration: \(dur)")
        if let c = r.closeness {
            lines.append("- Peak: **\(pct(c.peak.score))** at \(dateFormatter.string(from: c.peak.moment.date)) \(bar(c.peak.score))")
            lines.append("- Average closeness: \(pct(c.average)) · start \(pct(c.atStart)) · end \(pct(c.atEnd))")
        }
        if let s = r.startReason { lines.append("- Start: \(s)") }
        if let e = r.endReason { lines.append("- End: \(e)") }
        if !r.message.isEmpty { lines.append("- \(r.message.trimmingCharacters(in: .whitespaces))") }
        if let trace = r.trace {
            lines.append("")
            lines.append("```")
            lines.append(contentsOf: tree(trace, indent: 0))
            lines.append("```")
        }
        return lines
    }

 /// Render the expression trace tree as indented text lines.
    public static func tree(_ trace: ExpressionTrace, indent: Int) -> [String] {
        let pad = String(repeating: "  ", count: indent)
        let mark = trace.matched ? "✓" : "✗"
        let score = trace.closeness.map { " [\(pct($0.normalized))]" } ?? ""
        switch trace {
        case .fact(let t):
            var line = "\(pad)\(mark) \(t.predicate)\(score): "
            line += t.subject.isEmpty ? "" : "\(t.subject) "
            if !t.expected.isEmpty { line += "expected \(t.expected), " }
            if !t.observed.isEmpty { line += "got \(t.observed)" }
            var out = [line]
            if !t.explanation.isEmpty { out.append("\(pad)    ↳ \(t.explanation)") }
            return out
        case .and(let l, let r, _, _):
            return ["\(pad)\(mark) AND\(score)"] + tree(l, indent: indent + 1) + tree(r, indent: indent + 1)
        case .or(let l, let r, _, _):
            return ["\(pad)\(mark) OR\(score)"] + tree(l, indent: indent + 1) + tree(r, indent: indent + 1)
        case .not(let c, _, _):
            return ["\(pad)\(mark) NOT\(score)"] + tree(c, indent: indent + 1)
        }
    }

 // MARK: - Formatting helpers

    static func pct(_ v: Double) -> String { "\(Int((v * 100).rounded()))%" }

    static func bar(_ v: Double, width: Int = 10) -> String {
        let filled = max(0, min(width, Int((v * Double(width)).rounded())))
        return "[" + String(repeating: "█", count: filled) + String(repeating: "·", count: width - filled) + "]"
    }
}
