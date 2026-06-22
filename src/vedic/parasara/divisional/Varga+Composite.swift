
/// Helpers for composite vargas such as D-81 and D-144.
extension Varga {
 /// Rebuilds a synthetic longitude inside the intermediate divisional sign.
 ///
 /// `DivisionalChartPosition` tells us which slice the original longitude
 /// occupied and how far through that slice the body was. Composite vargas
 /// scale that intra-slice progress back to a full 30 degree sign, then run
 /// another varga calculation on the synthetic longitude.
    static func extrapolatedLongitude(from position: DivisionalChartPosition) -> Degree {
        let offset = position.bodyLongitudeOffset
        let range = position.cuspHigher.sub(position.cuspLower).value
        let newOffset = (offset / range) * 30.0
        let newBase = Double(position.sign - 1) * 30.0
        return Degree(newOffset + newBase)
    }
}
