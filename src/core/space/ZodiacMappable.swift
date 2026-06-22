import Foundation

/// Interface for both mapping both zodiacs to coordinates.
public protocol ZodiacMappable: Sendable {
	associatedtype idType: Sendable

    var code: idType {get}

	var name: String {get}
    var abbr: String {get}
	var otherInfo: String {get}

	/// The coordinate for the tropical zodiac.
	var tropical: ZodiacCoordinate { get set }
	/// The coordinate for the sidereal zodiac.
	var sidereal: ZodiacCoordinate{ get set }
}
