//
// A generic, ordered ring of planetary periods (dasa lengths, sub-lord spans,
// hora rulers, …). The defining behaviour is `slotsInOrder`, which rotates the
// ring so iteration begins at `startingLord` and wraps once around.

import Foundation

/// An element of a ``PlanetCycleList`` — anything keyed by a ruling graha.
public protocol PlanetCycleItem {
    var lord: GrahaId { get }
}

/// An ordered, rotatable ring of planetary periods.
///
/// The list preserves insertion order. Setting ``startingLord`` and reading
/// ``slotsInOrder`` yields the items beginning at that lord and wrapping back to
/// the element just before it — the canonical "start the cycle from here" idiom
/// used by Vimsottari sub-lords, hora rulers and the day-timing cycles.
public struct PlanetCycleList<Item: PlanetCycleItem> {
    private var items: [Item] = []

 /// The lord at which ``slotsInOrder`` begins its rotation.
    public var startingLord: GrahaId = .unknown

    public init() {}

    public var count: Int { items.count }

 /// The first item ruled by `lord`, or `nil` if none. // from the reference this[Planet.Name]
    public subscript(lord: GrahaId) -> Item? {
        items.first { $0.lord == lord }
    }

    public mutating func add(_ newItems: Item...) {
        items.append(contentsOf: newItems)
    }

    public mutating func add(contentsOf newItems: [Item]) {
        items.append(contentsOf: newItems)
    }

 /// The ring rotated to begin at ``startingLord``, wrapping once around.
 ///
 /// If ``startingLord`` is not present the rotation starts at index 0, mirroring
 /// the reference wrap (which would otherwise read one past the end).
 // from the reference PlanetCycleListForPeriod.SlotsInOrder
    public var slotsInOrder: [Item] {
        guard !items.isEmpty else { return [] }

        var startIndex = items.firstIndex { $0.lord == startingLord } ?? 0

        var ordered: [Item] = []
        ordered.reserveCapacity(items.count)
        var lordsGiven = 0
        while lordsGiven < items.count {
            ordered.append(items[startIndex])
            startIndex = FixNumber.withinRange_ExcludeUpper(startIndex + 1, lower: 0, upper: items.count)
            lordsGiven += 1
        }
        return ordered
    }
}
