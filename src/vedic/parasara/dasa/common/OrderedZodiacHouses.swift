
public struct OrderedZodiacHouses: Equatable, Sendable {
    public var houses: [ZodiacSign.Name]

    public init(houses: [ZodiacSign.Name] = []) {
        self.houses = houses
    }

    public func clone() -> OrderedZodiacHouses {
        OrderedZodiacHouses(houses: houses)
    }
}
