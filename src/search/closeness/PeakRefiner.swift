// Refines a closeness peak found on a discrete scan grid. Scan sampling lands the peak on
// the nearest step; parabolic interpolation over the peak sample and its two neighbours
// estimates the true sub-step instant, which is then re-evaluated for an exact reading.

import Foundation

public enum PeakRefiner {

 /// One sampled reading: a time and its closeness score.
    public struct Reading: Sendable {
        public let date: Date
        public let score: Double
        public init(date: Date, score: Double) {
            self.date = date
            self.score = score
        }
    }

 /// The vertex offset (in units of one sample spacing) of the parabola through three
 /// equally-spaced points `(−1, y0), (0, y1), (+1, y2)`. Clamped to `[-1, 1]`.
    public static func parabolicVertexOffset(_ y0: Double, _ y1: Double, _ y2: Double) -> Double {
        let denom = y0 - 2 * y1 + y2
        guard denom != 0 else { return 0 }
        let delta = 0.5 * (y0 - y2) / denom
        if delta.isNaN || delta.isInfinite { return 0 }
        return min(1, max(-1, delta))
    }

 /// Given the sample readings of one matched run, return the refined peak time + score.
 /// `reevaluate` reads closeness at an arbitrary instant (used to confirm the refined point).
    public static func refine(
        readings: [Reading],
        reevaluate: (Date) -> Double
    ) -> Reading {
        guard let peakIndex = readings.indices.max(by: { readings[$0].score < readings[$1].score }) else {
            return Reading(date: Date(), score: 0)
        }
        let peak = readings[peakIndex]
 // Need an interior peak with both neighbours to interpolate.
        guard peakIndex > 0, peakIndex < readings.count - 1 else { return peak }
        let lo = readings[peakIndex - 1]
        let hi = readings[peakIndex + 1]

        let offset = parabolicVertexOffset(lo.score, peak.score, hi.score)
        guard offset != 0 else { return peak }

 // Convert the offset (in spacings) to a real instant; spacing may differ on each side.
        let spacing = offset < 0
            ? peak.date.timeIntervalSince(lo.date)
            : hi.date.timeIntervalSince(peak.date)
        let refinedDate = peak.date.addingTimeInterval(offset * spacing)
        let refinedScore = reevaluate(refinedDate)

        return refinedScore >= peak.score ? Reading(date: refinedDate, score: refinedScore) : peak
    }
}
