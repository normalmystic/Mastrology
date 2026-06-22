public struct NakshatraGadiya {
    public let moment: Moment
    public let context: any Context
    public let moon: Degree

    public init(moment: Moment, moon: Degree, context: any Context) {
        self.moment = moment
        self.context = context
        self.moon = moon
    }

    public func amritaGadiya() -> PanchangTimeWindow? {
        guard let span = currentNakshatraSpan() else { return nil }
        let factor = Self.factors[span.number - 1].amrita / 24.0
        let duration = duration(for: span)
        let start = span.startUT + factor * (span.endUT - span.startUT)
        return window(.amritaGadiya, startUT: start, endUT: start + duration)
    }

    public func varjyam() -> [PanchangTimeWindow] {
        guard let span = currentNakshatraSpan() else { return [] }
        let duration = duration(for: span)
        return Self.factors[span.number - 1].varjyam.enumerated().map { index, factor in
            let start = span.startUT + factor / 24.0 * (span.endUT - span.startUT)
            return window(.varjyam, startUT: start, endUT: start + duration, index: index + 1)
        }
    }

    private func duration(for span: PanchangNakshatraSpan) -> Double {
        (span.endUT - span.startUT) * 1.6 / 24.0
    }

    private func currentNakshatraSpan() -> PanchangNakshatraSpan? {
        PanchangNakshatra.span(at: moment, moon: moon, context: context)
    }

    private func window(_ kind: PanchangWindowKind, startUT: Double, endUT: Double, index: Int? = nil) -> PanchangTimeWindow {
        PanchangTimeWindow(
            kind: kind,
            start: context.siderealEphemeris.momentFromJulianDay(startUT, at: moment.place),
            end: context.siderealEphemeris.momentFromJulianDay(endUT, at: moment.place),
            index: index
        )
    }

    private static let factors: [(amrita: Double, varjyam: [Double])] = [
        (16.8, [20]), (19.2, [9.6]), (21.6, [12]), (20.8, [16]), (15.2, [5.6]),
        (14, [8.4]), (21.6, [12]), (17.6, [8]), (22.4, [12.8]), (21.6, [12]),
        (17.6, [8]), (16.8, [7.2]), (18, [8.4]), (17.6, [8]), (15.2, [5.6]),
        (15.2, [5.6]), (13.6, [4]), (15.2, [5.6]), (17.6, [8, 22.4]), (19.2, [9.6]),
        (17.6, [8]), (13.6, [4]), (13.6, [4]), (16.8, [7.2]), (16, [6.4]),
        (19.2, [9.6]), (21.6, [12]),
    ]
}
