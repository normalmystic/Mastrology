
public protocol Dasa {
    var h: Horoscope { get }
}

public extension Dasa {
    func graha(_ id: GrahaId) -> (any Graha)? {
        h.graha(id)
    }
}
