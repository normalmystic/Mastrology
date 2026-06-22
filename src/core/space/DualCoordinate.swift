import Foundation

/// Tropical + sidereal coordinate pair for parallel zodiac arithmetic.
public struct DualCoordinate: Sendable {
    public let tropical: ZodiacCoordinate
    public let sidereal: ZodiacCoordinate

    public init(tropical: ZodiacCoordinate, sidereal: ZodiacCoordinate) {
        self.tropical = tropical
        self.sidereal = sidereal
    }

    public init(_ body: any ZodiacMappable) {
        self.tropical = body.tropical
        self.sidereal = body.sidereal
    }

    public func add(_ other: DualCoordinate) -> DualCoordinate {
        DualCoordinate(
            tropical: tropical.add(other.tropical),
            sidereal: sidereal.add(other.sidereal)
        )
    }

    public func sub(_ other: DualCoordinate) -> DualCoordinate {
        DualCoordinate(
            tropical: tropical.sub(other.tropical),
            sidereal: sidereal.sub(other.sidereal)
        )
    }

    public func add(_ other: any CelestialBody) -> DualCoordinate {
        DualCoordinate(
            tropical: tropical.add(other.tropical),
            sidereal: sidereal.add(other.sidereal)
        )
    }

    public func sub(_ other: any CelestialBody) -> DualCoordinate {
        DualCoordinate(
            tropical: tropical.sub(other.tropical),
            sidereal: sidereal.sub(other.sidereal)
        )
    }

    public func divided(by value: Double) -> DualCoordinate {
        DualCoordinate(
            tropical: ZodiacCoordinate(code: tropical.code, deg: tropical.longitude.divided(by: value)),
            sidereal: ZodiacCoordinate(code: sidereal.code, deg: sidereal.longitude.divided(by: value))
        )
    }

    public var positions: (tropical: Position, sidereal: Position) {
        (tropical.position, sidereal.position)
    }
}

public extension ZodiacMappable {
    var dual: DualCoordinate { DualCoordinate(self) }
}
