
extension DetailedShadBala {
    static let epochYear = 1900
    static let ujjainLongitude = 76.0
    static let planetMeanPositionsAtEpoch = [257.4568, -1.0, 270.22, 164.0, 220.04, 328.51, 236.74]
    static let planetSpeedAtEpoch = [0.9856, -1.0, 0.524, 4.0923, 0.0831, 1.60215, 0.033439]
    static let planetCorrectionFactors: [(sign: Double, base: Double, rate: Double)] = [
        (1, 0, 0), (1, 0, 0), (1, 0, 0), (1, 6.67, -0.00133),
        (-1, 3.3, 0.0067), (-1, 5, 0.0001), (1, 5, 0.001),
    ]

    func meanLongitude(planet: GrahaId, epochTable: Bool) -> Double {
        guard planet != .moon else { return 0.0 }
        guard let idx = planet.grahaIndex else { return 0.0 }
 // JHora's ShadBala follows the Raman/Jain-style Cheshta Bala path:
 // a traditional Ujjain-epoch mean longitude is averaged with the true
 // longitude. Do not replace this with ephemeris true/apparent longitude.
        let days = localJD - localJulianDay(year: Self.epochYear, month: 1, day: 1)
            + (Self.ujjainLongitude - horoscope.moment.place.longitude.value) / 15.0 / 24.0
        let year = horoscope.moment.year
        let correction = Self.planetCorrectionFactors[idx]
        let longitudeCorrection = correction.sign * (correction.base + correction.rate * Double(year - Self.epochYear))
        if !epochTable {
            return Self.normalized(Self.planetMeanPositionsAtEpoch[idx] + days * Self.planetSpeedAtEpoch[idx] + longitudeCorrection)
        }
        let table = Self.ujjainEpochTable[idx]
        let parts = Self.pyJHoraDayParts(days)
        let whole = parts.whole
        let tenThousands = Self.pyJHoraDigit(whole, divisor: 10_000)
        let thousands = Self.pyJHoraDigit(whole, divisor: 1_000)
        let hundreds = Self.pyJHoraDigit(whole, divisor: 100)
        let tens = Self.pyJHoraDigit(whole, divisor: 10)
        let units = Self.pythonModulo(whole, 10)
        let tensAndUnits = Self.pythonModulo(whole, 100)
        let hasTens = (table[1]?.count ?? 0) > 4
        let tenThousandsValue = table[tenThousands]?.last ?? 0
        let thousandsValue = Self.ujjainTableValue(table, key: thousands, indexFromEnd: 2)
        let hundredsValue = Self.ujjainTableValue(table, key: hundreds, indexFromEnd: 3)
        let combined: Double
        if hasTens {
            combined = Self.ujjainTableValue(table, key: tens, index: 1) + Self.ujjainTableValue(table, key: units, index: 0)
        } else {
            combined = 10 * Self.ujjainTableValue(table, key: tensAndUnits / 10, index: 0)
        }
        let decimalValue = parts.decimal * Self.ujjainTableValue(table, key: 1, index: 0)
        return Self.normalized(
            tenThousandsValue + thousandsValue + hundredsValue + combined + decimalValue
                + Self.planetMeanPositionsAtEpoch[idx] + longitudeCorrection
        )
    }

    static func pyJHoraDayParts(_ days: Double) -> (whole: Int, decimal: Double) {
        let whole = Int(days)
        return (whole, abs(days - Double(whole)))
    }

    static func pyJHoraDigit(_ whole: Int, divisor: Int) -> Int {
        pythonModulo(pythonFloorDiv(whole, divisor), 10)
    }

    static func pythonFloorDiv(_ value: Int, _ divisor: Int) -> Int {
        let quotient = value / divisor
        let remainder = value % divisor
        if remainder != 0, (remainder < 0) != (divisor < 0) {
            return quotient - 1
        }
        return quotient
    }

    static func pythonModulo(_ value: Int, _ divisor: Int) -> Int {
        let remainder = value % divisor
        if remainder != 0, (remainder < 0) != (divisor < 0) {
            return remainder + divisor
        }
        return remainder
    }

    static func ujjainTableValue(_ table: [Int: [Double]], key: Int, index: Int) -> Double {
        guard let values = table[key], values.indices.contains(index) else { return 0 }
        return values[index]
    }

    static func ujjainTableValue(_ table: [Int: [Double]], key: Int, indexFromEnd: Int) -> Double {
        guard let values = table[key] else { return 0 }
        let index = values.count - indexFromEnd
        guard values.indices.contains(index) else { return 0 }
        return values[index]
    }

    static let ujjainEpochTable: [[Int: [Double]]] = [
        [1: [0.9856, 98.5602, 265.6026, 136.0265], 2: [1.9712, 197.1205, 171.2053, 272.0531], 3: [2.9568, 295.6808, 76.8080, 48.0796], 4: [3.9424, 34.2411, 342.4106, 184.1062], 5: [4.9280, 132.8013, 248.0133, 320.1327], 6: [5.9136, 231.3616, 153.6159, 96.1593], 7: [6.8992, 329.9218, 59.2186, 232.1868], 8: [7.8848, 68.4821, 324.8212, 8.2124], 9: [8.8704, 167.0424, 230.4239, 144.2389]],
        [1: [0.9856, 98.5602, 265.6026, 136.0265], 2: [1.9712, 197.1205, 171.2053, 272.0531], 3: [2.9568, 295.6808, 76.8080, 48.0796], 4: [3.9424, 34.2411, 342.4106, 184.1062], 5: [4.9280, 132.8013, 248.0133, 320.1327], 6: [5.9136, 231.3616, 153.6159, 96.1593], 7: [6.8992, 329.9218, 59.2186, 232.1868], 8: [7.8848, 68.4821, 324.8212, 8.2124], 9: [8.8704, 167.0424, 230.4239, 11.1442389]],
        [1: [0.524, 52.40, 164.02, 200.19], 2: [1.048, 104.80, 328.04, 40.39], 3: [1.572, 157.21, 132.06, 240.58], 4: [2.096, 209.61, 296.08, 80.78], 5: [2.620, 262.01, 100.10, 280.97], 6: [3.144, 314.41, 264.12, 121.16], 7: [3.668, 6.81, 68.14, 321.36], 8: [4.192, 59.22, 232.15, 161.55], 9: [4.716, 111.62, 36.17, 1.74]],
        [1: [4.09, 40.92, 49.23, 132.32, 243.18], 2: [8.18, 81.84, 98.46, 264.64, 126.36], 3: [12.28, 122.77, 147.70, 36.95, 9.54], 4: [16.37, 163.69, 196.93, 169.27, 252.72], 5: [20.46, 204.62, 246.16, 301.59, 135.90], 6: [24.55, 245.54, 295.39, 73.91, 19.08], 7: [28.65, 286.46, 344.62, 206.23, 262.26], 8: [32.74, 327.38, 33.85, 338.54, 145.44], 9: [36.83, 8.31, 83.09, 110.86, 28.63]],
        [1: [0.08, 0.83, 8.31, 83.1, 110.96], 2: [0.17, 1.66, 16.62, 166.19, 221.93], 3: [0.25, 2.49, 24.93, 249.29, 332.89], 4: [0.33, 3.32, 33.24, 332.39, 83.85], 5: [0.41, 4.15, 41.55, 55.48, 194.82], 6: [0.50, 4.99, 49.86, 138.58, 305.78], 7: [0.58, 5.82, 58.17, 221.67, 56.74], 8: [0.66, 6.65, 66.48, 304.77, 167.71], 9: [0.75, 7.48, 74.79, 27.87, 278.67]],
        [1: [1.60, 16.02, 160.21, 162.15, 181.46], 2: [3.20, 32.04, 320.43, 324.29, 2.93], 3: [4.81, 48.06, 120.64, 126.44, 184.39], 4: [6.41, 64.09, 280.86, 288.59, 5.86], 5: [8.01, 80.11, 81.07, 90.73, 187.32], 6: [9.61, 96.13, 241.29, 252.88, 8.78], 7: [11.21, 112.15, 41.50, 55.02, 190.25], 8: [12.82, 128.17, 201.72, 217.17, 11.71], 9: [14.42, 144.19, 1.93, 19.32, 193.18]],
        [1: [0.03, 0.33, 3.34, 33.44, 334.39], 2: [0.07, 0.67, 6.69, 66.88, 308.79], 3: [0.10, 1.00, 10.03, 100.32, 283.18], 4: [0.13, 1.34, 13.38, 133.76, 257.57], 5: [0.17, 1.67, 16.72, 167.20, 231.97], 6: [0.20, 2.01, 20.06, 200.64, 206.36], 7: [0.23, 2.34, 23.41, 234.08, 180.75], 8: [0.27, 2.68, 26.75, 267.51, 155.14], 9: [0.30, 3.01, 30.10, 300.95, 129.54]],
    ]
}

