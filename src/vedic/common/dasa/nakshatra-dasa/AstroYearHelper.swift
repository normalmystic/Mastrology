//
// Minimal fixed-year helper for dasa offsets. The richer Reference helper also supports
// solar/pravesha searches; those remain chart-pipeline-coupled.

import Foundation

public struct AstroYearHelper: Sendable {
    public let base: Moment
    public let yearLength: Double
    public let compression: Double
    public let offsetDays: Double

    public init(base: Moment, yearLength: Double = 360.0, compression: Double = 0.0, offsetDays: Double = 0.0) {
        self.base = base
        self.yearLength = yearLength
        self.compression = compression
        self.offsetDays = offsetDays
    }

    public init(
        base: Moment,
        context: any Context,
        type: VedicCalculationOptions.DasaCalcOptions.DasaYearDurationType = .jhoraDefault,
        savanaMethod: VedicCalculationOptions.DasaCalcOptions.SavanaYearMethod = .jhoraProspective
    ) {
        self.init(
            base: base,
            yearLength: DasaYearDuration.days(
                for: type,
                at: base,
                context: context,
                savanaMethod: savanaMethod
            )
        )
    }

 /// Converts a dasa-year offset into a concrete moment from `base`.
    public func AddYears(_ years: Double) -> Moment {
        let effectiveYears = compression > 0.0 ? years * compression : years
        let days = effectiveYears * yearLength + offsetDays
        let seconds = days * 86_400.0
        return base.addSeconds(seconds)
    }
}
