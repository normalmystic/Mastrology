import Foundation

/// Models the momentary state of a current lunar phase.
public struct Lunation {
	
	/// Represents common phases of the moon.
	public enum Phase: Int, Codable {
		/// Less than one percent full.
		case new
		/// 1 to 50 percent towards full.
		case waxingCrescent
		/// 50 to 98 percent towards full.
		case waxingGibbous
		/// 98 to 100 percent full.
		case full
		/// 98 to 50 percent towards new.
		case waningGibbous
		/// 50 to 1 percent towards new.
		case waningCrescent
		
		/// Creates a lunar phase.
		/// - Parameter lunation: The `Lunation` for the phase.
		init(lunation: Lunation) {
			switch lunation.percentage {
			case 0.01...0.50:
				self = lunation.isWaxing ? .waxingCrescent : .waningCrescent
			case 0.50...0.98:
				self = lunation.isWaxing ? .waxingGibbous : .waningGibbous
			case 0.98...1.00:
				self = .full
			default:
				self = .new
			}
		}
	}
	
	/// https://en.wikipedia.org/wiki/Lunar_phase
	/// An estimation on the number days in a lunar cycle.
	public static let daysInLunation: Double = 29.530588
	/// The exact date for the lunation time.
	public let date: Date
	/// The percentage full.
	public var percentage: Double
	/// Lunation is moving towards full
	public var isWaxing: Bool
	/// The current `Phase`.
	public var phase: Phase { Phase(lunation: self) }
	
	public init() {
		self.date = Date()
		self.percentage = 0
		self.isWaxing = false
	}
}

// MARK: - Codable Conformance

extension Lunation: Codable {
    
    public enum CodingKeys: CodingKey {
        case date
        case percentage
        case isWaxing
        case phase
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        date = try container.decode(Date.self, forKey: .date)
        percentage = try container.decode(Double.self, forKey: .percentage)
        isWaxing = try container.decode(Bool.self, forKey: .isWaxing)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(date, forKey: .date)
        try container.encode(percentage, forKey: .percentage)
        try container.encode(isWaxing, forKey: .isWaxing)
        try container.encode(phase, forKey: .phase)
    }
}
