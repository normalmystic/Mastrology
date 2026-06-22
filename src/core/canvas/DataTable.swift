/// A generic, text-renderable table: a set of fixed-width columns and string rows.
///
/// Headers are always rendered left-aligned; body cells follow each column's
/// alignment. Columns are separated by `columnSpacing` spaces and trailing
/// whitespace is trimmed from every line.
public struct DataTable: Sendable {
    public enum Alignment: Sendable {
        case left
        case right
    }

    public struct Column: Sendable {
        public var title: String
        public var width: Int
        public var alignment: Alignment

        public init(_ title: String, width: Int, alignment: Alignment = .left) {
            self.title = title
            self.width = width
            self.alignment = alignment
        }
    }

    public let columns: [Column]
    public var columnSpacing: Int
    public var reportCaption: String?
    public private(set) var rows: [[String]] = []

    public init(columns: [Column], columnSpacing: Int = 1, reportCaption: String? = nil) {
        self.columns = columns
        self.columnSpacing = columnSpacing
        self.reportCaption = reportCaption
    }

    public func reportCaption(_ caption: String) -> DataTable {
        var table = self
        table.reportCaption = caption
        return table
    }

    public mutating func addRow(_ row: some DataTableRow) {
        rows.append(row.cells)
    }

    public mutating func addRow(_ cells: [String]) {
        rows.append(cells)
    }

    public func headerLine() -> String {
        line(for: columns.map(\.title), forceLeft: true)
    }

    public func rowLines() -> [String] {
        rows.map { line(for: $0, forceLeft: false) }
    }

    public func rendered() -> String {
        ([headerLine()] + rowLines()).joined(separator: "\n")
    }

    private func line(for cells: [String], forceLeft: Bool) -> String {
        let separator = String(repeating: " ", count: columnSpacing)
        let parts = columns.enumerated().map { index, column -> String in
            let value = index < cells.count ? cells[index] : ""
            let alignment: Alignment = forceLeft ? .left : column.alignment
            return pad(value, to: column.width, alignment: alignment)
        }
        return trimTrailing(parts.joined(separator: separator))
    }

    private func pad(_ value: String, to width: Int, alignment: Alignment) -> String {
        let count = value.count
        guard count < width else { return value }
        let filler = String(repeating: " ", count: width - count)
        switch alignment {
        case .left: return value + filler
        case .right: return filler + value
        }
    }

    private func trimTrailing(_ line: String) -> String {
        var end = line.endIndex
        while end > line.startIndex {
            let previous = line.index(before: end)
            guard line[previous] == " " else { break }
            end = previous
        }
        return String(line[..<end])
    }
}

/// A row that supplies cell values for a `DataTable`.
public protocol DataTableRow: Sendable {
    var cells: [String] { get }
}
