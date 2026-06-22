import Foundation

public struct NumberedPosition : CustomStringConvertible, CustomDebugStringConvertible, Sendable {
    public let number: Int
    public let position: Position
    public var abbr : String?

    init(_ no: Int, pos: Position) {
        self.number = no
        self.position = pos
    }

    init(_ no: Int, longitude: Double) {
        self.number = no
        self.position = Position(longitude: longitude)
    }

    public var description: String {
        return "no:\(number)" + position.description
    }

    public var debugDescription : String { description }
}

public struct Position : CustomStringConvertible, CustomDebugStringConvertible, Sendable {
    public var longitude: Degree
    public var latitude: Double =  -1
    public var distance: Double =  -1
    /**
     Latitudinal speed. Not present for Ascendant.
     - Note: negative speed implies retrograde motion.
     */
    public var speedLongitude: Double =  0
    public var speedLatitude: Double =  -1
    public var speedDistance: Double =  -1

    internal init(longitude: Double, latitude: Double = -1, 
        distance: Double = -1, longitudeSpeed: Double = 0,
        latitudeSpeed: Double = -1, distanceSpeed: Double = -1) {
        self.longitude = Degree(longitude)
        self.latitude = latitude
        self.distance = distance
        self.speedLongitude = longitudeSpeed
        self.speedLatitude = latitudeSpeed
        self.speedDistance = distanceSpeed         
    }

    internal init(longitude: Double, speed: Double = 0) {
        self.longitude = Degree(longitude)
        self.speedLongitude = speed
    }

    internal init(deg: Degree, speed: Double = 0) {
        self.longitude = deg
        self.speedLongitude = speed
    }

    internal init() {
        self.longitude = Degree(0)
    }

    public var description: String {
        if latitude != -1 {
		    return "longi: \(longitude), " +
		            "lati: \(latitude)"
        }
        else {
            return "longi: \(longitude)"
        }

	}

    public var debugDescription : String { description }
}