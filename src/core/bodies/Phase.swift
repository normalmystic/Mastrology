import Foundation

public struct GrahaPhase {
    public let angle: Double
    public let illunation: Double
    public let elongation: Double
    public let diameter: Double
    public let magnitude: Double

    internal init(angle: Double, illunation: Double, elongation: Double, 
                  diameter: Double, magnitude: Double) {
        self.angle = angle
        self.illunation = illunation
        self.elongation = elongation
        self.diameter = diameter
        self.magnitude = magnitude
    }
}