import Foundation

public protocol CelestialBody: ZodiacMappable, Sendable {
    associatedtype idType

    var code: idType {get}
    var otherInfo: String {get}
    var value: Double {get}
    var longi: Degree {get}

}

public extension CelestialBody {
    var value: Double { self.longi.value }
    var longi: Degree { sidereal.position.longitude }
    var latitude: Double { sidereal.position.latitude }

    func add(_ value: Double) -> Position {
        return Position(longitude: self.longi.value + value)
    }

    func add(_ body: any CelestialBody) -> Position {
        return Position(longitude: self.longi.value + body.longi.value)
    }

    func sub(_ value: Double) -> Position {
        return Position(longitude: self.longi.value - value)
    }

    func sub(_ body: any CelestialBody) -> Position {
        return Position(longitude: self.longi.value - body.longi.value)
    }
}