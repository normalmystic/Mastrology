import Foundation

/// A report fragment that can be placed in a `TextReport`, including parallel rows.
public protocol ReportRenderable: Sendable {
    /// Optional caption rendered above the item (e.g. in a parallel column).
    var reportCaption: String? { get }

    /// Registers any assets the item needs and returns a reference for layout.
    func register(in report: inout TextReport) -> ReportRenderableRef
}

public extension ReportRenderable {
    var reportCaption: String? { nil }

    func resolvedImageCaption(fallback: String = "") -> String {
        guard let reportCaption, !reportCaption.isEmpty else { return fallback }
        return reportCaption
    }
}

/// Registered payload for one item in a parallel report row.
public struct ReportRenderableRef: Sendable {
    public enum Kind: Sendable {
        case table(DataTable)
        case keyValues(DataSection)
        case image(Int)
        case paragraph(String)
        case preformatted(language: String, text: String)
        case timeline(ReportTimeline)
    }

    public let caption: String?
    public let kind: Kind
}

extension DataTable: ReportRenderable {
    public func register(in report: inout TextReport) -> ReportRenderableRef {
        ReportRenderableRef(caption: reportCaption, kind: .table(self))
    }
}

extension DataSection: ReportRenderable {
    public var reportCaption: String? { title.isEmpty ? nil : title }

    public func register(in report: inout TextReport) -> ReportRenderableRef {
        ReportRenderableRef(caption: reportCaption, kind: .keyValues(self))
    }
}

extension ReportTimeline: ReportRenderable {
    public func register(in report: inout TextReport) -> ReportRenderableRef {
        ReportRenderableRef(caption: reportCaption, kind: .timeline(self))
    }
}

extension ReportRenderableRef {
    func markdown(
        imageAssets: [TextReport.ImageAsset],
        imageMode: TextReport.ImageMode,
        imageMarkdown: (TextReport.ImageAsset) -> String
    ) -> String {
        var parts: [String] = []
        if let caption, !caption.isEmpty {
            parts.append("### \(TextReport.escapeMarkdown(caption))")
        }
        parts.append(bodyMarkdown(imageAssets: imageAssets, imageMode: imageMode, imageMarkdown: imageMarkdown))
        return parts.joined(separator: "\n\n")
    }

    private func bodyMarkdown(
        imageAssets: [TextReport.ImageAsset],
        imageMode: TextReport.ImageMode,
        imageMarkdown: (TextReport.ImageAsset) -> String
    ) -> String {
        switch kind {
        case .table(let table):
            return table.markdownRendered()
        case .keyValues(let section):
            return section.markdownRendered()
        case .image(let index):
            guard imageAssets.indices.contains(index) else { return "" }
            return imageMarkdown(imageAssets[index])
        case .paragraph(let text):
            return text
        case .preformatted(let language, let text):
            return "```\(language)\n\(text)\n```"
        case .timeline(let timeline):
            return timeline.table.markdownRendered()
        }
    }

    func html(imageAssets: [TextReport.ImageAsset], mode: HTMLReportMode) -> String {
        let heading = caption.map { "<h3 class=\"report-parallel__heading\">\(HTMLDocument.escape($0))</h3>\n" } ?? ""
        return heading + bodyHTML(imageAssets: imageAssets, mode: mode)
    }

    private func bodyHTML(imageAssets: [TextReport.ImageAsset], mode: HTMLReportMode) -> String {
        switch kind {
        case .table(let table):
            return table.htmlRendered()
        case .keyValues(let section):
            return section.htmlRendered()
        case .image(let index):
            guard imageAssets.indices.contains(index) else { return "" }
            return HTMLDocument.figure(imageAssets[index])
        case .paragraph(let text):
            return "<p>\(HTMLDocument.escape(text))</p>"
        case .preformatted(let language, let text):
            _ = language
            return "<pre class=\"report__pre\"><code>\(HTMLDocument.escape(text))</code></pre>"
        case .timeline(let timeline):
            return mode == .visual ? HTMLDocument.timeline(timeline) : timeline.table.htmlRendered()
        }
    }
}
