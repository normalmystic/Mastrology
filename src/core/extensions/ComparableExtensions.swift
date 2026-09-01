//
// ComparableExtensions.swift
// Mastrology
//
// Shared extensions on Comparable for clamping values to closed ranges.
//

public extension Comparable {
    /// Returns `self` clamped to the given closed range.
    ///
    /// Values below the lower bound return the lower bound; values above
    /// the upper bound return the upper bound; values within the range
    /// are returned unchanged.
    ///
    ///     let x: Double = 75.0
    ///     x.clamped(to: 0...60) // 60.0
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
