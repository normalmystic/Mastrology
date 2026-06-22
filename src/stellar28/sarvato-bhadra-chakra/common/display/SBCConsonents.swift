
/// Display labels for the 9x9 Sarvato Bhadra Chakra grid.
///
/// Cells are addressed with 1-based numbering, 
/// and cells 32/42 preserve their multi-label day entries.
public struct SBCConsonents: Equatable, Sendable {
    public let cells: [[String]]

    public init(cells: [[String]]) {
        precondition(cells.count == 81, "SBCConsonents requires exactly 81 cells")
        self.cells = cells
    }

    public subscript(cell number: Int) -> [String] {
        precondition((1...cells.count).contains(number), "SBC cell number must be in 1...81")
        return cells[number - 1]
    }

    public func text(at cellNumber: Int) -> String? {
        let values = self[cell: cellNumber]
        return values.count == 1 ? values[0] : nil
    }
}
