import Foundation

/// Rendering theme for HTML reports.
///
/// - `visual`: a rich, modern, colour screen layout (themed banner, sticky
/// contents rail, cover panel, collapsible sections, dasa timeline).
/// - `print`: a high-contrast black/white layout optimised for paper, with
/// page-break control and grayscale charts.
public enum HTMLReportMode: Sendable, Equatable {
    case visual
    case print

    var bodyClass: String {
        switch self {
        case .visual: return "report report--visual"
        case .print: return "report report--print"
        }
    }
}

public extension TextReport {
 /// Renders the report as a complete, self-contained HTML document with
 /// embedded CSS and inline SVG charts.
    func html(mode: HTMLReportMode = .visual) -> String {
        HTMLDocument.page(report: self, mode: mode)
    }

 /// Writes a single self-contained `.html` file (charts inlined as SVG).
    @discardableResult
    func writeHTML(to fileURL: URL, mode: HTMLReportMode = .visual) throws -> URL {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try html(mode: mode).write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
}

// MARK: - Body assembly

extension TextReport {
 /// Flat body used by the print theme — blocks rendered in order, with
 /// consecutive charts grouped. Output is unchanged from the original layout.
    func flatHTMLBody(mode: HTMLReportMode) -> String {
        renderBlocks(blocks[blocks.startIndex..<blocks.endIndex], mode: mode)
    }

 /// Visual body: any content before the first section heading renders inline,
 /// then each `##` section becomes a collapsible `<details>` panel (#10).
    func visualHTMLBody() -> String {
        let sectionStarts = blocks.indices.filter { index in
            if case .heading(let level, _) = blocks[index] { return level <= 2 }
            return false
        }

        var parts: [String] = []
        let firstStart = sectionStarts.first ?? blocks.endIndex
        let preamble = renderBlocks(blocks[blocks.startIndex..<firstStart], mode: .visual)
        if !preamble.isEmpty { parts.append(preamble) }

        for (order, start) in sectionStarts.enumerated() {
            guard case .heading(_, let heading) = blocks[start] else { continue }
            let end = order + 1 < sectionStarts.count ? sectionStarts[order + 1] : blocks.endIndex
            let bodyHTML = renderBlocks(blocks[(start + 1)..<end], mode: .visual)
            let id = HTMLDocument.slug("sec-" + heading)
            let open = order < 2 ? " open" : ""
            let countSpan = sectionCount(in: blocks[(start + 1)..<end])
                .map { "<span class=\"sec-count\">\($0)</span>" } ?? ""

            parts.append("""
            <details class="report__section" id="\(id)"\(open)>
            <summary><h2>\(HTMLDocument.escape(heading))</h2>\(countSpan)</summary>
            <div class="sec-body">
            \(bodyHTML)
            </div>
            </details>
            """)
        }
        return parts.joined(separator: "\n")
    }

 /// Sticky table of contents derived from section headings (#2).
    func htmlTOC() -> String? {
        let headings: [String] = blocks.compactMap { block in
            if case .heading(let level, let text) = block, level <= 2 { return text }
            return nil
        }
        guard !headings.isEmpty else { return nil }

        let items = headings.enumerated().map { index, text -> String in
            let id = HTMLDocument.slug("sec-" + text)
            return "<li><a href=\"#\(id)\"><span class=\"n\">\(String(format: "%02d", index + 1))</span>\(HTMLDocument.escape(text))</a></li>"
        }.joined(separator: "\n")

        return "<nav class=\"report__toc\">\n<h2>Contents</h2>\n<ol>\n\(items)\n</ol>\n</nav>"
    }

    private func renderBlocks(_ slice: ArraySlice<Block>, mode: HTMLReportMode) -> String {
        var parts: [String] = []
        var index = slice.startIndex

        while index < slice.endIndex {
            if case .parallel(let leading, let trailing) = blocks[index] {
                parts.append(HTMLDocument.parallelRow(
                    leading: leading,
                    trailing: trailing,
                    imageAssets: imageAssets,
                    mode: mode
                ))
                index += 1
                continue
            }

            if case .image = blocks[index] {
                var figures: [String] = []
                while index < slice.endIndex, case .image(let assetIndex) = blocks[index] {
                    if imageAssets.indices.contains(assetIndex) {
                        figures.append(HTMLDocument.figure(imageAssets[assetIndex]))
                    }
                    index += 1
                }
                if !figures.isEmpty {
                    parts.append("<div class=\"charts\">\n\(figures.joined(separator: "\n"))\n</div>")
                }
                continue
            }

            parts.append(html(for: blocks[index], mode: mode))
            index += 1
        }
        return parts.joined(separator: "\n")
    }

    private func sectionCount(in slice: ArraySlice<Block>) -> String? {
        for block in slice {
            switch block {
            case .table(let table):
                return "\(table.rows.count) rows"
            case .parallel(_, let trailing):
                return sectionCount(for: trailing)
            case .timeline(let timeline):
                return "\(timeline.table.rows.count) periods"
            case .keyValues(let section):
                let count = section.rows.reduce(0) { partial, row in
                    if case .item = row { return partial + 1 }
                    return partial
                }
                return "\(count) items"
            default:
                continue
            }
        }
        return nil
    }

    private func sectionCount(for ref: ReportRenderableRef) -> String? {
        switch ref.kind {
        case .table(let table):
            return "\(table.rows.count) rows"
        case .timeline(let timeline):
            return "\(timeline.table.rows.count) periods"
        case .keyValues(let section):
            let count = section.rows.reduce(0) { partial, row in
                if case .item = row { return partial + 1 }
                return partial
            }
            return "\(count) items"
        default:
            return nil
        }
    }

    private func html(for block: Block, mode: HTMLReportMode) -> String {
        switch block {
        case .heading(let level, let text):
            let tag = level <= 2 ? "h2" : "h3"
            return "<\(tag)>\(HTMLDocument.escape(text))</\(tag)>"
        case .paragraph(let text):
            return "<p>\(HTMLDocument.escape(text))</p>"
        case .preformatted(_, let text):
            return "<pre class=\"report__pre\"><code>\(HTMLDocument.escape(text))</code></pre>"
        case .table(let table):
            return table.htmlRendered()
        case .keyValues(let section):
            return section.htmlRendered()
        case .image:
            return ""
        case .parallel:
            return ""
        case .timeline(let timeline):
            return mode == .visual ? HTMLDocument.timeline(timeline) : timeline.table.htmlRendered()
        }
    }
}

enum HTMLDocument {
    static func page(report: TextReport, mode: HTMLReportMode) -> String {
        let docTitle = displayTitle(report.title)
        let (name, kind) = splitTitle(docTitle)
        let safeDocTitle = escape(docTitle)
        let safeHeading = escape(name)
        let subtitle = escape([kind, generatedSubtitle()].filter { !$0.isEmpty }.joined(separator: " · "))
        let style = css(for: mode, theme: report.theme)

        switch mode {
        case .print:
            let body = report.flatHTMLBody(mode: .print)
            let lang = primaryLang(for: report.title + " " + body)
            return """
            <!DOCTYPE html>
            <html lang="\(lang)">
            <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>\(safeDocTitle)</title>
            <style>
            \(style)
            </style>
            </head>
            <body class="\(mode.bodyClass)">
            <main class="report__sheet">
            <header class="report__header">
            <h1>\(safeHeading)</h1>
            <p class="report__subtitle">\(subtitle)</p>
            </header>
            <div class="report__content">
            \(body)
            </div>
            <footer class="report__footer">Generated by Mastrology</footer>
            </main>
            </body>
            </html>
            """

        case .visual:
            let content = report.visualHTMLBody()
            let lang = primaryLang(for: report.title + " " + content)
            let toc = report.htmlTOC()

            let sheet = """
            <main class="report__sheet">
            <header class="report__header">
            <h1>\(safeHeading)</h1>
            <p class="report__subtitle">\(subtitle)</p>
            </header>
            <div class="report__content">
            \(content)
            </div>
            <footer class="report__footer">Generated by Mastrology</footer>
            </main>
            """

            let shell: String
            if let toc {
                shell = "<div class=\"report__layout\">\n\(toc)\n\(sheet)\n</div>"
            } else {
                shell = "<div class=\"report__solo\">\n\(sheet)\n</div>"
            }

            return """
            <!DOCTYPE html>
            <html lang="\(lang)">
            <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>\(safeDocTitle)</title>
            <style>
            \(style)
            </style>
            </head>
            <body class="\(mode.bodyClass)">
            \(shell)
            \(tocScript)
            </body>
            </html>
            """
        }
    }

 /// Opens the target `<details>` section when a contents link is followed, so
 /// a collapsed section expands instead of just scrolling to its summary.
    private static let tocScript = """
    <script>
    (function () {
      function openTarget() {
        var id = decodeURIComponent((location.hash || "").slice(1));
        if (!id) return;
        var el = document.getElementById(id);
        if (el && el.tagName.toLowerCase() === "details") { el.open = true; }
      }
      document.addEventListener("click", function (event) {
        var link = event.target.closest('a[href^="#"]');
        if (!link) return;
        var id = decodeURIComponent(link.getAttribute("href").slice(1));
        var el = document.getElementById(id);
        if (el && el.tagName.toLowerCase() === "details") { el.open = true; }
      });
      window.addEventListener("hashchange", openTarget);
      openTarget();
    })();
    </script>
    """

 /// Picks a document language from the content's dominant script so screen
 /// readers and browsers shape text correctly. Tamil content reports `ta`,
 /// otherwise `en`.
    static func primaryLang(for content: String) -> String {
        let tamilRange: ClosedRange<UInt32> = 0x0B80...0x0BFF
        for scalar in content.unicodeScalars where tamilRange.contains(scalar.value) {
            return "ta"
        }
        return "en"
    }

    static func parallelRow(
        leading: ReportRenderableRef,
        trailing: ReportRenderableRef,
        imageAssets: [TextReport.ImageAsset],
        mode: HTMLReportMode
    ) -> String {
        """
        <div class="report-parallel">
        <div class="report-parallel__leading">
        \(leading.html(imageAssets: imageAssets, mode: mode))
        </div>
        <div class="report-parallel__trailing">
        \(trailing.html(imageAssets: imageAssets, mode: mode))
        </div>
        </div>
        """
    }

    static func figure(_ asset: TextReport.ImageAsset) -> String {
        """
        <figure class="chart">
        \(asset.svg)
        <figcaption>\(escape(asset.caption))</figcaption>
        </figure>
        """
    }

    /// Visual rendering for a dasa timeline (#7): proportional, colour-coded
 /// antardasa segments with alternating boundary end-dates, plus a legend.
    static func timeline(_ timeline: ReportTimeline) -> String {
        guard !timeline.periods.isEmpty else { return timeline.table.htmlRendered() }

        let cards = timeline.periods.map { period -> String in
            let segments = period.segments.enumerated().map { index, segment -> String in
                let side = index.isMultiple(of: 2) ? "bot" : "top"
                let last = index == period.segments.count - 1 ? " last" : ""
                let current = segment.isCurrent ? " cur" : ""
                let width = String(format: "%.2f", segment.widthPercent)
                return "<span class=\"bhukti b-\(segment.colorKey)\(current)\" style=\"width:\(width)%\">\(escape(segment.label))<span class=\"bend \(side)\(last)\">\(escape(segment.endLabel))</span></span>"
            }.joined(separator: "\n")

            let cardCurrent = period.isCurrent ? " cur" : ""
            let pill = period.isCurrent ? "<span class=\"pill-current\">current</span>" : ""

            return """
            <div class="tl-card\(cardCurrent)">
            <div class="t">\(escape(period.title))\(pill)<span class="meta">\(escape(period.rangeLabel)) · \(escape(period.durationLabel))</span></div>
            <div class="dasa"><div class="bhuktis">
            \(segments)
            </div></div>
            </div>
            """
        }.joined(separator: "\n")

        let legend = timeline.legend
            .map { "<span><i class=\"b-\($0.colorKey)\"></i>\(escape($0.name))</span>" }
            .joined()

        return """
        <div class="timeline">
        \(cards)
        </div>
        <div class="bhukti-legend">\(legend)</div>
        """
    }

    static func slug(_ value: String) -> String {
        var result = ""
        var previousWasDash = false
        for scalar in value.lowercased().unicodeScalars {
            if CharacterSet.alphanumerics.contains(scalar) {
                result.unicodeScalars.append(scalar)
                previousWasDash = false
            } else if !previousWasDash {
                result.append("-")
                previousWasDash = true
            }
        }
        return result.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }

    static func escape(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&#39;")
    }

    static func escapeCell(_ value: String) -> String {
        escape(value).replacingOccurrences(of: "\n", with: "<br>")
    }

 /// Drops the "- Mastrology" brand from the document/heading text (the brand
 /// still appears in the footer). Markdown output is unaffected.
    private static func displayTitle(_ raw: String) -> String {
        TextReport.brandless(raw.isEmpty ? "Mastrology Report" : raw)
    }

 /// Splits a brand-stripped title (`Name - Type`) into a heading (the name)
 /// and a kind (e.g. `Vedic Natal Horoscope`) that moves to the subtitle.
    private static func splitTitle(_ value: String) -> (name: String, kind: String) {
        let parts = value.components(separatedBy: " - ")
        guard parts.count > 1 else { return (value, "") }
        let name = parts[0].trimmingCharacters(in: .whitespaces)
        let kind = parts.dropFirst().joined(separator: " - ").trimmingCharacters(in: .whitespaces)
        return (name, kind)
    }

    private static func generatedSubtitle() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return "Generated \(formatter.string(from: Date()))"
    }

    static func css(for mode: HTMLReportMode, theme: ReportTheme) -> String {
        switch mode {
        case .visual:
            return baseCSS + "\n" + themeVariables(theme) + "\n" + visualCSS
        case .print:
            return baseCSS + "\n" + printCSS
        }
    }

    private static func themeVariables(_ theme: ReportTheme) -> String {
        """
        body.report--visual {
          --accent: \(theme.accent);
          --accent-2: \(theme.accent2);
          --accent-soft: \(theme.soft);
          --accent-line: \(theme.line);
          --header-grad: \(theme.gradient);
        }
        """
    }

    private static let baseCSS = """
    *, *::before, *::after { box-sizing: border-box; }
    html { -webkit-text-size-adjust: 100%; }
    body {
      margin: 0;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      line-height: 1.5;
    }
    .report__sheet { margin: 0 auto; }
    .report__header h1 { margin: 0; font-size: 1.7rem; line-height: 1.25; }
    .report__subtitle { margin: 0.35rem 0 0; font-size: 0.85rem; }
    .report__content > :first-child { margin-top: 0; }
    h2 { font-size: 1.2rem; margin: 1.8rem 0 0.6rem; }
    h3 { font-size: 1rem; margin: 1.2rem 0 0.5rem; }
    p { margin: 0.5rem 0; }
    pre.report__pre {
      margin: 0.6rem 0 1.2rem;
      padding: 0.8rem 1rem;
      overflow-x: auto;
      -webkit-overflow-scrolling: touch;
      background: #f5f6fa;
      border: 1px solid #e7e9f2;
      border-radius: 8px;
      font-size: 0.82rem;
      line-height: 1.45;
    }
    pre.report__pre code {
      font-family: ui-monospace, SFMono-Regular, "SF Mono", Menlo, Consolas, "Liberation Mono", monospace;
      white-space: pre;
      tab-size: 2;
    }
    .table-wrap { overflow-x: auto; -webkit-overflow-scrolling: touch; margin: 0.6rem 0 1.2rem; }
    table { width: 100%; border-collapse: collapse; font-size: 0.86rem; }
    table.data-table { width: max-content; min-width: 100%; table-layout: auto; }
    th, td { text-align: left; padding: 0.4rem 0.6rem; vertical-align: top; }
    th { white-space: nowrap; }
    th.num, td.num { text-align: right; font-variant-numeric: tabular-nums; white-space: nowrap; }
    dl.kv { display: grid; grid-template-columns: max-content 1fr; gap: 0.25rem 1.1rem; margin: 0.6rem 0 1.1rem; font-size: 0.9rem; }
    dl.kv dt { font-weight: 600; }
    dl.kv dd { margin: 0; }
    dl.kv .kv__sep { grid-column: 1 / -1; height: 0.4rem; }
    .charts { display: flex; flex-wrap: wrap; gap: 1rem; margin: 0.8rem 0 1.4rem; align-items: flex-start; }
    figure.chart { margin: 0; text-align: center; }
    figure.chart svg { display: block; height: auto; max-width: 100%; }
    figure.chart figcaption { margin-top: 0.4rem; font-size: 0.8rem; }
    .report-parallel {
      display: grid; grid-template-columns: 1fr 1fr; gap: 1rem;
      align-items: start; margin: 0.8rem 0 1.4rem;
    }
    .report-parallel__leading,
    .report-parallel__trailing { min-width: 0; }
    .report-parallel__heading { margin: 0 0 0.5rem; font-size: 0.95rem; }
    .report-parallel__trailing .table-wrap,
    .report-parallel__trailing dl.kv { margin: 0; }
    @media (max-width: 768px) {
      .report-parallel { grid-template-columns: 1fr; }
    }
    """

    private static let visualCSS = """
    body.report--visual {
      background: linear-gradient(135deg, #eef1f8 0%, #e6e9f4 100%);
      color: #1f2330;
      padding: 2rem 1rem;
    }
    .report--visual .report__layout {
      max-width: 1180px; margin: 0 auto;
      display: grid; grid-template-columns: 240px minmax(0, 1fr); gap: 1.4rem; align-items: start;
    }
    .report--visual .report__solo { max-width: 1040px; margin: 0 auto; }
    .report--visual .report__toc {
      position: sticky; top: 1.5rem; align-self: start;
      background: #fff; border: 1px solid #e7e9f2; border-radius: 14px;
      padding: 1rem 0.9rem; box-shadow: 0 10px 30px rgba(31,35,48,0.08);
      max-height: calc(100vh - 3rem); overflow: auto;
    }
    .report--visual .report__toc h2 {
      font-size: 0.7rem; text-transform: uppercase; letter-spacing: 0.08em;
      color: #6b6f80; margin: 0 0 0.6rem; padding: 0; border: none;
    }
    .report--visual .report__toc ol { list-style: none; margin: 0; padding: 0; }
    .report--visual .report__toc a {
      display: flex; gap: 0.55rem; align-items: baseline; text-decoration: none;
      padding: 0.4rem 0.55rem; border-radius: 9px; color: #1f2330; font-size: 0.86rem;
    }
    .report--visual .report__toc a:hover { background: var(--accent-soft); color: var(--accent); }
    .report--visual .report__toc a .n { color: var(--accent); font-weight: 700; font-variant-numeric: tabular-nums; min-width: 1.4em; }
    .report--visual .report__sheet {
      background: #ffffff; border-radius: 18px;
      width: 100%; min-width: 0;
      box-shadow: 0 24px 60px rgba(31, 35, 48, 0.14); overflow: hidden;
    }
    .report--visual .report__header { background: var(--header-grad); color: #fff; padding: 2rem 2.4rem; }
    .report--visual .report__subtitle { color: rgba(255, 255, 255, 0.82); }
    .report--visual .report__content { padding: 1.4rem 2.4rem 0.6rem; }
    .report--visual h2 { color: var(--accent); padding-left: 0.7rem; border-left: 4px solid var(--accent-2); }
    .report--visual h3 { color: var(--accent); }
    .report--visual table { border: 1px solid #e7e9f2; border-radius: 10px; overflow: hidden; }
    .report--visual thead th { background: var(--accent-soft); color: var(--accent); font-weight: 600; border-bottom: 1px solid var(--accent-line); }
    .report--visual tbody tr:nth-child(even) { background: #faf9ff; }
    .report--visual tbody tr:hover { background: var(--accent-soft); }
    .report--visual td { border-bottom: 1px solid #f0f1f7; }
    .report--visual dl.kv dt { color: #6b6f80; }
    .report--visual dl.kv dd { color: #1f2330; }
    .report--visual figure.chart {
      background: #fff; border: 1px solid #e7e9f2; border-radius: 12px;
      padding: 0.8rem; box-shadow: 0 6px 18px rgba(31, 35, 48, 0.06);
    }
    .report--visual figure.chart figcaption { color: #6b6f80; }
    .report--visual .report__footer { padding: 1rem 2.4rem 1.6rem; color: #9097a8; font-size: 0.8rem; }

    /* Collapsible sections (#10) */
    .report--visual details.report__section { border: 1px solid #eceef5; border-radius: 12px; margin: 0.9rem 0; background: #fff; }
    .report--visual details.report__section > summary { cursor: pointer; list-style: none; display: flex; align-items: center; gap: 0.6rem; padding: 0.1rem 0.95rem; }
    .report--visual details.report__section > summary::-webkit-details-marker { display: none; }
    .report--visual details.report__section > summary::before { content: "\\25B8"; color: var(--accent); font-size: 0.9rem; transition: transform 0.15s ease; }
    .report--visual details.report__section[open] > summary::before { transform: rotate(90deg); }
    .report--visual details.report__section > summary h2 { border: none; padding: 0; margin: 0.7rem 0; }
    .report--visual details.report__section .sec-count { margin-left: auto; font-size: 0.74rem; color: #9097a8; font-weight: 500; }
    .report--visual details.report__section .sec-body { padding: 0 0.95rem 0.6rem; }
    .report--visual details.report__section .sec-body > :first-child { margin-top: 0.2rem; }

    /* Dasa timeline (#7) */
    .report--visual .timeline { display: flex; flex-direction: column; gap: 0.5rem; }
    .report--visual .tl-card { border: 1px solid #eceef5; border-radius: 12px; padding: 0.7rem 0.9rem; opacity: 0.55; transition: opacity 0.15s ease; }
    .report--visual .tl-card.cur { box-shadow: inset 0 0 0 2px var(--accent-2); opacity: 1; }
    .report--visual .tl-card:hover { opacity: 1; }
    .report--visual .tl-card .t { font-weight: 700; display: flex; align-items: center; gap: 0.5rem; }
    .report--visual .tl-card .t .meta { font-size: 0.76rem; color: #6b6f80; font-weight: 500; margin-left: 0.2rem; }
    .report--visual .pill-current { font-size: 0.68rem; font-weight: 600; padding: 0.05rem 0.5rem; border-radius: 999px; background: var(--accent-soft); color: var(--accent); }
    .report--visual .dasa { position: relative; padding: 18px 0 19px; }
    .report--visual .bhuktis { display: flex; width: 100%; height: 26px; margin-top: 0.4rem; border-radius: 7px; border: 1px solid #e7e9f2; }
    .report--visual .bhukti { position: relative; display: grid; place-items: center; font-size: 0.62rem; font-weight: 700; color: #2b2b2b; border-right: 1px solid rgba(255,255,255,0.75); white-space: nowrap; }
    .report--visual .bhukti:first-child { border-radius: 6px 0 0 6px; }
    .report--visual .bhukti:last-child { border-right: none; border-radius: 0 6px 6px 0; }
    .report--visual .bhukti.cur { box-shadow: inset 0 0 0 2px var(--accent); z-index: 1; }
    .report--visual .b-su{background:#ecb389}.report--visual .b-mo{background:#dee3ef}
    .report--visual .b-ma{background:#e8a3a3}.report--visual .b-me{background:#b6dcad}
    .report--visual .b-ju{background:#ecd189}.report--visual .b-ve{background:#ecc1da}
    .report--visual .b-sa{background:#b7bccb}.report--visual .b-ra{background:#ccbbe6}.report--visual .b-ke{background:#d7c2a9}
    .report--visual .bend { position: absolute; right: 0; transform: translateX(50%); font-size: 0.58rem; font-weight: 600; color: #6b6f80; white-space: nowrap; font-variant-numeric: tabular-nums; }
    .report--visual .bend::before { content: ""; position: absolute; left: 50%; width: 1px; background: #d9dce8; }
    .report--visual .bend.top { bottom: calc(100% + 4px); }
    .report--visual .bend.top::before { top: 100%; height: 5px; }
    .report--visual .bend.bot { top: calc(100% + 4px); }
    .report--visual .bend.bot::before { bottom: 100%; height: 5px; }
    .report--visual .bend.last { transform: none; }
    .report--visual .bend.last::before { left: auto; right: 0; }
    .report--visual .bhukti-legend { display: flex; flex-wrap: wrap; gap: 0.4rem 0.8rem; margin: 0.8rem 0 0.2rem; font-size: 0.72rem; color: #6b6f80; }
    .report--visual .bhukti-legend span { display: inline-flex; align-items: center; gap: 0.3rem; }
    .report--visual .bhukti-legend i { width: 11px; height: 11px; border-radius: 3px; display: inline-block; }

    @media (max-width: 900px) {
      .report--visual .report__layout { grid-template-columns: 1fr; }
      .report--visual .report__toc { position: static; max-height: none; }
    }
    @media (max-width: 640px) {
      .report--visual .report__header,
      .report--visual .report__content,
      .report--visual .report__footer { padding-left: 1.2rem; padding-right: 1.2rem; }
    }
    @media (prefers-color-scheme: dark) {
      body.report--visual { background: linear-gradient(135deg, #14151c 0%, #1b1d29 100%); color: #e7e8ef; }
      .report--visual .report__toc { background: #1f2230; border-color: #2a2d3d; box-shadow: 0 10px 30px rgba(0,0,0,0.5); }
      .report--visual .report__toc h2 { color: #9aa0b4; }
      .report--visual .report__toc a { color: #e7e8ef; }
      .report--visual .report__sheet { background: #1f2230; box-shadow: 0 24px 60px rgba(0, 0, 0, 0.55); }
      body.report--visual pre.report__pre { background: #15171f; border-color: #2a2d3d; color: #d7dae6; }
      .report--visual table { border-color: #2e3142; }
      .report--visual thead th { background: #2a2d3d; color: var(--accent-2); border-bottom-color: #3a3d4d; }
      .report--visual tbody tr:nth-child(even) { background: #23263488; }
      .report--visual tbody tr:hover { background: rgba(255, 255, 255, 0.08); color: #f4f5fb; }
      .report--visual td { border-bottom-color: #2a2d3d; }
      .report--visual dl.kv dt { color: #9aa0b4; }
      .report--visual dl.kv dd { color: #e7e8ef; }
      .report--visual figure.chart { background: #f4f5fb; border-color: #2e3142; }
      .report--visual figure.chart figcaption { color: #9aa0b4; }
      .report--visual .report__footer { color: #7b8197; }
      .report--visual details.report__section { background: #1f2230; border-color: #2a2d3d; }
      .report--visual .tl-card { background: #1f2230; border-color: #2a2d3d; }
      .report--visual .bhuktis { border-color: #2e3142; }
      .report--visual .bend { color: #9aa0b4; }
      .report--visual .bend::before { background: #3a3d4d; }
      .report--visual .bhukti-legend { color: #9aa0b4; }
    }
    """

    private static let printCSS = """
    body.report--print {
      background: #fff;
      color: #000;
      padding: 0;
    }
    .report--print .report__sheet { max-width: min(100%, 210mm); margin: 0 auto; padding: 0 6mm; }
    .report--print .table-wrap { overflow-x: visible; }
    .report--print table { table-layout: fixed; width: 100%; font-size: 0.72rem; }
    .report--print table.data-table { table-layout: fixed; }
    .report--print th { white-space: normal; word-break: break-word; }
    .report--print th, .report--print td { padding: 0.25rem 0.35rem; }
    .report--print td { white-space: normal; overflow-wrap: anywhere; }
    .report--print th.num, .report--print td.num { white-space: normal; }
    .report--print .report__header {
      padding: 0 0 0.6rem;
      border-bottom: 3px double #000;
      margin-bottom: 1rem;
    }
    .report--print .report__header h1 { font-size: 1.5rem; }
    .report--print .report__subtitle { color: #000; font-style: italic; }
    .report--print h2 {
      text-transform: uppercase;
      letter-spacing: 0.05em;
      font-size: 1.05rem;
      border-bottom: 1.5px solid #000;
      padding-bottom: 0.2rem;
    }
    .report--print h3 { font-size: 0.98rem; }
    .report--print table { border: 1px solid #000; }
    .report--print th, .report--print td { border: 1px solid #000; }
    .report--print thead th {
      font-weight: 700;
      border-bottom: 2px solid #000;
    }
    .report--print dl.kv dt::after { content: ""; }
    .report--print dl.kv dd { border-bottom: 1px dotted #999; }
    .report--print figure.chart { border: 1px solid #000; padding: 0.35rem; }
    .report--print figure.chart svg { filter: grayscale(100%); max-width: 100%; height: auto; }
    .report--print .report-parallel {
      grid-template-columns: minmax(0, 1.05fr) minmax(0, 0.95fr);
      gap: 0.5rem;
      align-items: start;
    }
    .report--print pre.report__pre { background: #fff; border: 1px solid #000; }
    .report--print .report__footer {
      margin-top: 1.2rem;
      padding-top: 0.4rem;
      border-top: 1px solid #000;
      font-size: 0.78rem;
    }
    @page { size: A4; margin: 16mm; }
    @media print {
      body.report--print { padding: 0; }
      .report--print .report__sheet { max-width: none; width: 100%; padding: 0; }
      .report--print .table-wrap { overflow: visible; }
      h2, h3 { page-break-after: avoid; }
      table, figure.chart, dl.kv, .report-parallel { page-break-inside: avoid; }
      thead { display: table-header-group; }
    }
    """
}

extension DataTable {
    func htmlRendered() -> String {
        let colgroup = columns.map { column in
            let width = max(column.width, 1)
            return "<col style=\"width: \(width)ch; min-width: \(width)ch\">"
        }.joined()

        let head = columns.map { column in
            "<th scope=\"col\"\(column.alignment == .right ? " class=\"num\"" : "")>\(HTMLDocument.escape(column.title))</th>"
        }.joined()

        let body = rows.map { row -> String in
            let cells = columns.enumerated().map { index, column -> String in
                let value = index < row.count ? row[index] : ""
                let attribute = column.alignment == .right ? " class=\"num\"" : ""
                return "<td\(attribute)>\(HTMLDocument.escapeCell(value))</td>"
            }.joined()
            return "<tr>\(cells)</tr>"
        }.joined(separator: "\n")

        return """
        <div class="table-wrap">
        <table class="data-table">
        <colgroup>\(colgroup)</colgroup>
        <thead><tr>\(head)</tr></thead>
        <tbody>
        \(body)
        </tbody>
        </table>
        </div>
        """
    }
}

extension DataSection {
    func htmlRendered() -> String {
        var html = ""
        if !title.isEmpty {
            html += "<h3>\(HTMLDocument.escape(title))</h3>\n"
        }

        let items = rows.map { row -> String in
            switch row {
            case .item(let item):
                return "<dt>\(HTMLDocument.escape(item.label))</dt><dd>\(HTMLDocument.escapeCell(item.value))</dd>"
            case .divider:
                return "<div class=\"kv__sep\"></div>"
            }
        }.joined(separator: "\n")

        html += "<dl class=\"kv\">\n\(items)\n</dl>"
        return html
    }
}
