//
// movement is represented as a small protocol and ephemeris access is
// supplied by closures on the concrete facades.

public protocol TransitMoving {
    associatedtype Seed = Double
    associatedtype Result

    mutating func moveNext(from seed: Seed) -> Result
}
