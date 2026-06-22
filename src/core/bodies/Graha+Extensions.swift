extension Graha {
    public func isOuterPlanet() -> Bool {
        return (code == .uranus || code == .neptune || code == .pluto);
    }

}

extension ZodiacCoordinate  {
    public func retrograde() -> Bool {
        if let id = GrahaId(rawValue: code) {
            return (NumericSpeed < 0.0) && id != .rahu && id != .kethu;
        }
        else {
            return false
        }
    }
}