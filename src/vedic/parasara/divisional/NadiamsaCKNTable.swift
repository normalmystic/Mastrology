
/// Unequal cusp table for Chandra Kala Nadi D-150.
///
/// The table is built by taking all subdivisions of a 30 degree sign for a set
/// of base divisors, sorting them, and removing duplicates. The result is 150
/// unequal slices. This is why CKN cannot use the ordinary `30 / 150`
/// equal-part math used by regular Nadiamsa.
enum NadiamsaCKNTable {
    static let cusps: [Double] = {
        let bases = [1, 2, 3, 4, 7, 9, 10, 12, 16, 20, 24, 27, 30, 40, 45, 60]
        var values = [30.0]
        for base in bases {
 // Add every internal cut made by this divisor inside one 30 degree
 // sign. Combining all divisors creates the irregular CKN grid.
            for index in 0..<base {
                values.append(Double(index) / Double(base) * 30.0)
            }
        }
        values.sort()

        var unique: [Double] = []
        for value in values {
 // Many divisors share boundaries, e.g. 15 degrees appears in
 // several grids. Keep only distinct cusp values.
            if unique.last != value {
                unique.append(value)
            }
        }
        return unique
    }()

 /// Finds the 1-based CKN slice containing `offset`.
 ///
 /// The starting index uses the regular D-150 part as a lower-bound estimate,
 /// then walks forward through the unequal cusp list until the source offset
 /// fits inside the next CKN span.
    static func part(offset: Double) -> Int {
 // Regular D-150 gives a close lower-bound estimate. Starting a few
 // places earlier avoids scanning from the beginning for every lookup.
        var index = max(Varga.part(offset: offset, divisions: 150) - 10, 0)
        while index < 149 {
            let low = cusps[index]
            let high = cusps[index + 1]
 // The first cusp span whose width can contain the remaining offset
 // is the occupied CKN part.
            if offset - low <= high - low {
                break
            }
            index += 1
        }
        return index + 1
    }
}
