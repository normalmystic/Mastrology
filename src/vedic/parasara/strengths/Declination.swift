
extension DetailedShadBala {
    func declinations() -> [Double] {
        if calculationBehavior != .jhora {
            let ephemeris = horoscope.ctx.tropicalEphemeris
            return GrahaId.classicalSeven.map { graha in
                ephemeris.declination(for: graha.toEphemerisBody(), at: horoscope.moment)
            }
        }

        let ayanamsa = horoscope.ctx.siderealEphemeris.ayanamsa(at: horoscope.moment)
        let declinationDegrees = [0.0, 362.0 / 60.0, 703.0 / 60.0, 1002.0 / 60.0, 1238.0 / 60.0, 1388.0 / 60.0, 1440.0 / 60.0]
        let bhujaDegrees = GrahaId.classicalSeven.map { Double($0.grahaIndex ?? 0) * 15.0 }
        return GrahaId.classicalSeven.map { graha in
            var longitude = planetLongitude(graha) + ayanamsa
            var sign = 1.0
            if longitude >= 0.0, longitude < 180.0 {
                sign = -1.0
                if [GrahaId.sun, .mars, .jupiter, .venus].contains(graha) { sign = 1.0 }
            } else {
                sign = -1.0
                if [GrahaId.moon, .saturn].contains(graha) { sign = 1.0 }
            }
            if graha == .mercury { sign = 1.0 }

            longitude = Self.normalized(longitude)
            let bhuja: Double
            if longitude > 90.0, longitude < 180.0 {
                bhuja = 180.0 - longitude
            } else if longitude > 180.0, longitude < 270.0 {
                bhuja = longitude - 180.0
            } else if longitude > 270.0, longitude < 360.0 {
                bhuja = 360.0 - longitude
            } else {
                bhuja = longitude
            }

            return sign * Self.inverseLagrange(x: declinationDegrees, y: bhujaDegrees, targetY: Self.round2(bhuja))
        }
    }

    private static func inverseLagrange(x: [Double], y: [Double], targetY: Double) -> Double {
        var total = 0.0
        for i in x.indices {
            var numerator = 1.0
            var denominator = 1.0
            for j in x.indices where j != i {
                numerator *= targetY - y[j]
                denominator *= y[i] - y[j]
            }
            total += numerator * x[i] / denominator
        }
        return total
    }
}
