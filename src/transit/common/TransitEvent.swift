// Shared transit event/result value types used by transit finders and scrubbers.


/// A snapshot of a body at one instant: its longitude and signed daily speed
/// (negative ⇒ retrograde).
public struct BodyState {
    public let longitude: Degree
    public let numericSpeed: Double

    public init(longitude: Degree, numericSpeed: Double) {
        self.longitude = longitude
        self.numericSpeed = numericSpeed
    }

    public var isDirect: Bool { numericSpeed >= 0 }
}

public struct TransitEvent: Sendable {
    public let name: String
    public let ut: Double
    public let moment: Moment?

    public init(name: String, ut: Double, moment: Moment? = nil) {
        self.name = name
        self.ut = ut
        self.moment = moment
    }
}

public struct TransitEventData: Sendable {
    public var name: String
    public var events: [TransitEvent]

    public init(name: String, events: [TransitEvent] = []) {
        self.name = name
        self.events = events
    }
}

public struct TransitSearchResult: Sendable {
    public let foundUT: Double
    public let foundMoment: Moment?
    public let data: TransitEventData

    public init(foundUT: Double, data: TransitEventData, foundMoment: Moment? = nil) {
        self.foundUT = foundUT
        self.foundMoment = foundMoment
        self.data = data
    }
}

public struct TransitBoundaryResult<Value> {
    public let foundUT: Double
    public let value: Value
    public let targetLongitude: Degree

    public init(foundUT: Double, value: Value, targetLongitude: Degree) {
        self.foundUT = foundUT
        self.value = value
        self.targetLongitude = targetLongitude
    }
}
