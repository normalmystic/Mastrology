
/// Mutable ordered graha list used by Jaimini strength helpers.
public final class OrderedGrahas: @unchecked Sendable {
    public var grahas: [GrahaId]

    public init(grahas: [GrahaId] = []) {
        var seen: Set<GrahaId> = []
        self.grahas = grahas.compactMap { graha in
            guard seen.insert(graha).inserted else { return nil }
            return graha
        }
    }

    public func clone() -> OrderedGrahas {
        OrderedGrahas(grahas: grahas)
    }
}
