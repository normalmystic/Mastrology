import Foundation

/// Typed graha-to-graha relationship matrix.
/// Replaces the primitive `[[Int]]` return type of `compoundRelationships()`
/// with a self-documenting struct keyed by `GrahaId`.
public struct RelationshipMatrix: Sendable, Equatable {
    public let values: [GrahaId: [GrahaId: Int]]
    private let grahaOrder: [GrahaId]

    public init(values: [GrahaId: [GrahaId: Int]], grahaOrder: [GrahaId]) {
        self.values = values
        self.grahaOrder = grahaOrder
    }

    public subscript(_ aspecting: GrahaId, _ aspected: GrahaId) -> Int {
        values[aspecting]?[aspected] ?? 0
    }

    /// Golden-parity projection: 9×9 matrix of Int values in graha order.
    public var asMatrix: [[Int]] {
        grahaOrder.map { aspecting in
            grahaOrder.map { aspected in
                self[aspecting, aspected]
            }
        }
    }
}
