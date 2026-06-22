public struct Horoscope: Sendable {
    public var name: String
    public var moment: Moment
    public var ctx: Context

    public var bodies : [any CelestialBody] = []
    public var houses : [ZodiacHouse] = []

    public var grahas: [any Graha] {
        bodies.compactMap { $0 as? any Graha }
    }
    
    public func graha(_ id: GrahaId) -> (any Graha)? {
        grahas.first { $0.code == id }
    }

    public init(moment: Moment, ctx: Context, name: String = "") {
        self.name = name
        self.moment = moment
        self.ctx = ctx
        self.bodies = []
        self.houses = []
    }
    
    mutating public func add(_ body: any CelestialBody) {
        self.bodies.append(body)
    }

    public mutating func updateBodies(_ update: (inout any CelestialBody) -> Void) {
        bodies = bodies.map { body in
            var updatedBody = body
            update(&updatedBody)
            return updatedBody
        }
    }

    public mutating func updateGrahas<G: Graha>(_ update: (inout G) -> Void) {
        bodies = bodies.map { body in
            guard var graha = body as? G else { return body }
            update(&graha)
            return graha
        }
    }

    public var description: String {
        var str = ""

        for b in bodies {
            str += "\(b.code) - \(b.tropical.longitude)"
        }

        return str
    }
}