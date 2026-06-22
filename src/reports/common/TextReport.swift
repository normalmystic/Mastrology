import Foundation

/// Lightweight structured report container used by print report pages.
///
/// The report keeps semantic blocks (headings, key/value sections, tables and
/// charts) rather than pre-rendered text, so the same report can be emitted as
/// Markdown (`markdown`) or as a styled, standalone HTML document (`html`). The
/// Reference reporting layer wrote HTML with SVG charts; Mastrology mirrors that while
/// also supporting Markdown.
public struct TextReport: Sendable {
    public enum ImageMode: Sendable, Equatable {
        case embeddedDataURI
        case linkedAssets(pathPrefix: String = "images")
    }

    public struct ImageAsset: Sendable, Equatable {
        public let fileName: String
        public let caption: String
        public let svg: String

        public var dataURI: String {
            "data:image/svg+xml;base64,\(Data(svg.utf8).base64EncodedString())"
        }
    }

    enum Block: Sendable {
        case heading(level: Int, text: String)
        case paragraph(String)
        case preformatted(language: String, text: String)
        case table(DataTable)
        case keyValues(DataSection)
        case image(Int)
        case parallel(leading: ReportRenderableRef, trailing: ReportRenderableRef)
        case timeline(ReportTimeline)
    }

    public var title: String
 /// Signature accent applied to the visual HTML theme. Print and Markdown
 /// output are unaffected.
    public var theme: ReportTheme
    public private(set) var imageAssets: [ImageAsset]
    private(set) var blocks: [Block]

    public init(title: String = "", theme: ReportTheme = .neutral) {
        self.title = title
        self.theme = theme
        self.imageAssets = []
        self.blocks = []
    }

    public mutating func addTitle(_ value: String) {
        guard !value.isEmpty else { return }
        blocks.append(.heading(level: 3, text: value))
    }

    public mutating func addSection(_ heading: String) {
        guard !heading.isEmpty else { return }
        blocks.append(.heading(level: 2, text: heading))
    }

    public mutating func add(_ value: String) {
        guard !value.isEmpty else { return }
        if value.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("<svg") {
            addSVG(value, caption: "Chart")
            return
        }
        blocks.append(.paragraph(value))
    }

 /// Adds a preformatted/code block. Markdown emits a fenced code block;
 /// HTML emits `<pre><code>`. Whitespace and line breaks are preserved, so
 /// this is the correct way to embed trees, traces, or code listings.
    public mutating func addPreformatted(_ value: String, language: String = "text") {
        guard !value.isEmpty else { return }
        blocks.append(.preformatted(language: language, text: value))
    }

    public mutating func add(_ renderable: some ReportRenderable) {
        appendRegistered(renderable.register(in: &self))
    }

    public mutating func add(_ table: DataTable) {
        blocks.append(.table(table))
    }

    public mutating func add(_ section: DataSection) {
        guard !section.isEmpty else { return }
        blocks.append(.keyValues(section))
    }

 /// Adds a period timeline (e.g. Vimsottari maha/antar dasa). Markdown and the
 /// print HTML theme render the carried `table`; the visual HTML theme draws
 /// proportional, colour-coded segment bars.
    public mutating func add(_ timeline: ReportTimeline) {
        blocks.append(.timeline(timeline))
    }

    public mutating func addSVG(_ svg: String, caption: String = "Chart") {
        guard !svg.isEmpty else { return }
        let index = registerSVGAsset(svg: svg, caption: caption)
        blocks.append(.image(index))
    }

    /// Renders two `ReportRenderable` items side by side in HTML; Markdown stacks them.
    public mutating func addParallel<L: ReportRenderable, T: ReportRenderable>(
        _ leading: L,
        _ trailing: T
    ) {
        let leadingRef = leading.register(in: &self)
        let trailingRef = trailing.register(in: &self)
        blocks.append(.parallel(leading: leadingRef, trailing: trailingRef))
    }

    mutating func registerSVGAsset(svg: String, caption: String) -> Int {
        let asset = ImageAsset(fileName: uniqueSVGFileName(for: caption), caption: caption, svg: svg)
        imageAssets.append(asset)
        return imageAssets.count - 1
    }

    private mutating func appendRegistered(_ ref: ReportRenderableRef) {
        if let caption = ref.caption, !caption.isEmpty {
            blocks.append(.heading(level: 3, text: caption))
        }
        switch ref.kind {
        case .table(let table):
            blocks.append(.table(table))
        case .keyValues(let section):
            blocks.append(.keyValues(section))
        case .image(let index):
            blocks.append(.image(index))
        case .paragraph(let text):
            blocks.append(.paragraph(text))
        case .preformatted(let language, let text):
            blocks.append(.preformatted(language: language, text: text))
        case .timeline(let timeline):
            blocks.append(.timeline(timeline))
        }
    }

    public func rendered() -> String {
        markdown()
    }

    public func markdown(imageMode: ImageMode = .embeddedDataURI) -> String {
        var output: [String] = []
        if !title.isEmpty { output.append("# \(Self.escapeMarkdown(Self.brandless(title)))") }
        output.append(contentsOf: blocks.map { markdown(for: $0, imageMode: imageMode) })
        return output.joined(separator: "\n\n")
    }

 /// Removes the trailing "- Mastrology" brand from a report title. The brand
 /// is surfaced elsewhere (the HTML footer); headings stay clean.
    static func brandless(_ title: String) -> String {
        let suffix = " - Mastrology"
        return title.hasSuffix(suffix) ? String(title.dropLast(suffix.count)) : title
    }

 /// Writes Markdown plus SVG assets to disk and returns the written asset URLs.
 ///
 /// The Markdown file references sibling SVG files under `imageDirectoryName`,
 /// which is the most broadly supported Markdown image mode.
    @discardableResult
    public func writeMarkdown(to fileURL: URL, imageDirectoryName: String = "images") throws -> [URL] {
        let folderURL = fileURL.deletingLastPathComponent()
        let imageFolderURL = folderURL.appendingPathComponent(imageDirectoryName, isDirectory: true)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: imageFolderURL, withIntermediateDirectories: true)

        var writtenAssets: [URL] = []
        for asset in imageAssets {
            let assetURL = imageFolderURL.appendingPathComponent(asset.fileName)
            try asset.svg.write(to: assetURL, atomically: true, encoding: .utf8)
            writtenAssets.append(assetURL)
        }

        let markdown = markdown(imageMode: .linkedAssets(pathPrefix: imageDirectoryName))
        try markdown.write(to: fileURL, atomically: true, encoding: .utf8)
        return writtenAssets
    }

    static func escapeMarkdown(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "[", with: "\\[")
            .replacingOccurrences(of: "]", with: "\\]")
    }

    private func markdown(for block: Block, imageMode: ImageMode) -> String {
        switch block {
        case .heading(let level, let text):
            return "\(String(repeating: "#", count: level)) \(Self.escapeMarkdown(text))"
        case .paragraph(let text):
            return text
        case .preformatted(let language, let text):
            return "```\(language)\n\(text)\n```"
        case .table(let table):
            return table.markdownRendered()
        case .keyValues(let section):
            return section.markdownRendered()
        case .image(let index):
            guard imageAssets.indices.contains(index) else { return "" }
            return imageMarkdown(imageAssets[index], imageMode: imageMode)
        case .parallel(let leading, let trailing):
            return [
                leading.markdown(imageAssets: imageAssets, imageMode: imageMode, imageMarkdown: { imageMarkdown($0, imageMode: imageMode) }),
                trailing.markdown(imageAssets: imageAssets, imageMode: imageMode, imageMarkdown: { imageMarkdown($0, imageMode: imageMode) }),
            ].filter { !$0.isEmpty }.joined(separator: "\n\n")
        case .timeline(let timeline):
            return timeline.table.markdownRendered()
        }
    }

    private func imageMarkdown(_ asset: ImageAsset, imageMode: ImageMode) -> String {
        let target: String
        switch imageMode {
        case .embeddedDataURI:
            target = asset.dataURI
        case .linkedAssets(let pathPrefix):
            let prefix = pathPrefix.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            target = prefix.isEmpty ? asset.fileName : "\(prefix)/\(asset.fileName)"
        }

        return "![\(Self.escapeMarkdown(asset.caption))](\(target))"
    }

    private func uniqueSVGFileName(for caption: String) -> String {
        let base = Self.slug(caption).isEmpty ? "chart" : Self.slug(caption)
        let existing = Set(imageAssets.map(\.fileName))
        var candidate = "\(base).svg"
        var suffix = 2
        while existing.contains(candidate) {
            candidate = "\(base)-\(suffix).svg"
            suffix += 1
        }
        return candidate
    }

    private static func slug(_ value: String) -> String {
        let allowed = CharacterSet.alphanumerics
        var result = ""
        var previousWasDash = false

        for scalar in value.lowercased().unicodeScalars {
            if allowed.contains(scalar) {
                result.unicodeScalars.append(scalar)
                previousWasDash = false
            } else if !previousWasDash {
                result.append("-")
                previousWasDash = true
            }
        }

        return result.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}

extension DataTable {
    func markdownRendered() -> String {
        let header = columns.map { Self.escapeCell($0.title) }
        let separator = columns.map { column in
            switch column.alignment {
            case .left: return "---"
            case .right: return "---:"
            }
        }
        let body = rows.map { row in
            columns.indices.map { index in
                let value = index < row.count ? row[index] : ""
                return Self.escapeCell(value)
            }
        }

        return ([markdownRow(header), markdownRow(separator)] + body.map(markdownRow))
            .joined(separator: "\n")
    }

    private func markdownRow(_ cells: [String]) -> String {
        "| " + cells.joined(separator: " | ") + " |"
    }

    private static func escapeCell(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\n", with: "<br>")
            .replacingOccurrences(of: "|", with: "\\|")
    }
}

extension DataSection {
    func markdownRendered() -> String {
        var lines: [String] = []
        if !title.isEmpty {
            lines.append("### \(TextReport.escapeMarkdown(title))")
        }

        for row in rows {
            switch row {
            case .item(let item):
                lines.append("- **\(TextReport.escapeMarkdown(item.label))**: \(item.value)")
            case .divider:
                lines.append("")
            }
        }

        return lines.joined(separator: "\n")
    }
}
