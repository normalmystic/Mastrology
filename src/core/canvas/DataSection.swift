/// A generic key/value display block: an optionally titled list of label/value
/// pairs whose values are aligned at a fixed label column.
///
/// Labels are stored without a trailing colon; one is appended when rendering.
/// Left padded to `labelWidth`; the value follows immediately. When `labelWidth` is
/// 0 the width is derived from the longest label (with colon) plus one space.
///
/// Build declaratively with a result builder:
///
/// DataSection(labelWidth: 15) {
/// ("Date", moment.formattedDate())
/// Divider()
/// ("Ayanamsa", ayanamsa.formatted())
/// }
public struct DataSection: Sendable {
    public struct Item: Sendable {
        public var label: String
        public var value: String

        public init(_ label: String, _ value: String) {
            self.label = label
            self.value = value
        }
    }

    public enum Element: Sendable {
        case item(Item)
        case divider
    }

    enum Row: Sendable {
        case item(Item)
        case divider
    }

    public var title: String
    public var labelWidth: Int
    private(set) var rows: [Row] = []

    public init(title: String = "", labelWidth: Int = 0) {
        self.title = title
        self.labelWidth = labelWidth
    }

    public init(
        title: String = "",
        labelWidth: Int = 0,
        @DataSectionBuilder content: () -> [Element]
    ) {
        self.title = title
        self.labelWidth = labelWidth
        self.rows = content().map { element in
            switch element {
            case .item(let item): return .item(item)
            case .divider: return .divider
            }
        }
    }

    public var isEmpty: Bool { rows.isEmpty }

    public mutating func add(_ label: String, _ value: String) {
        rows.append(.item(Item(label, value)))
    }

 /// Inserts a blank line between entries.
    public mutating func addDivider() {
        rows.append(.divider)
    }

    public func rendered() -> String {
        let width = resolvedLabelWidth()
        var lines: [String] = []
        if !title.isEmpty { lines.append(title) }
        for row in rows {
            switch row {
            case .item(let item):
                lines.append(pad(displayLabel(item.label), to: width) + item.value)
            case .divider:
                lines.append("")
            }
        }
        return lines.joined(separator: "\n")
    }

    private func resolvedLabelWidth() -> Int {
        guard labelWidth <= 0 else { return labelWidth }
        let widths = rows.compactMap { row -> Int? in
            if case .item(let item) = row { return displayLabel(item.label).count }
            return nil
        }
        return (widths.max() ?? 0) + 1
    }

    private func displayLabel(_ label: String) -> String {
        label.hasSuffix(":") ? label : label + ":"
    }

    private func pad(_ label: String, to width: Int) -> String {
        guard label.count < width else { return label }
        return label + String(repeating: " ", count: width - label.count)
    }
}

/// Inserts a blank line in a `DataSection` result builder.
public struct Divider: Sendable {
    public init() {}
}

@resultBuilder
public enum DataSectionBuilder {
    public static func buildBlock(_ components: DataSection.Element...) -> [DataSection.Element] {
        Array(components)
    }

    public static func buildExpression(_ pair: (String, String)) -> DataSection.Element {
        .item(.init(pair.0, pair.1))
    }

    public static func buildExpression(_ divider: Divider) -> DataSection.Element {
        .divider
    }

    public static func buildOptional(_ component: [DataSection.Element]?) -> [DataSection.Element] {
        component ?? []
    }

    public static func buildEither(first component: [DataSection.Element]) -> [DataSection.Element] {
        component
    }

    public static func buildEither(second component: [DataSection.Element]) -> [DataSection.Element] {
        component
    }

    public static func buildArray(_ components: [[DataSection.Element]]) -> [DataSection.Element] {
        components.flatMap { $0 }
    }
}
