import Foundation

/// Vimsottari dasa tables, narrative text, and visual timeline for Vedic reports.
public struct VedicDasaView {
    let horoscope: Horoscope
    let display: DisplayContext
    let chart: VedicChart

    public init(horoscope: Horoscope, display: DisplayContext, chart: VedicChart) {
        self.horoscope = horoscope
        self.display = display
        self.chart = chart
    }

    public init(horoscope: Horoscope, display: DisplayContext) {
        self.init(horoscope: horoscope, display: display, chart: VedicChart(horoscope))
    }

    public func append(to report: inout TextReport, yearLength: Double? = nil) {
        if calculationBehavior == .jhora {
            appendJHora(to: &report)
            return
        }

        let resolved = resolvedYearLength(yearLength)
        report.addSection(sectionTitle(yearLength: resolved))
        for paragraph in narrative(yearLength: yearLength) {
            report.add(paragraph)
        }
        report.add(timeline(yearLength: yearLength))
    }

    public func condensedTable(yearLength: Double? = nil) -> DataTable {
        var table = DataTable(columns: [
            .init("", width: 10),
            .init("", width: 19),
            .init("", width: 10),
            .init("", width: 19),
            .init("", width: 10),
            .init("", width: 19),
        ])

        guard let entries = chart.vimsottariMahaDasa() else { return table }
        let helper = yearHelper(for: yearLength)
        let dasa = vimsottariDasa

        for entry in entries {
            let lordName = TextReportFormatting.grahaName(entry.graha, display: display)
            let endDate = dasaDateTime(helper.AddYears(entry.endOffset))
            let header = if display.Bodies.DisplayLanguage == .Tamil {
                "\(lordName) மகா தசை \(endDate) வரை. அதன் புக்தி முடிவுகள் :"
            } else {
                "\(lordName) maha dasa till \(endDate). Bhukti ends:"
            }
            table.addRow([header, "", "", "", "", ""])

            let bhuktis = dasa.AntarDasa(entry)
            for chunkStart in stride(from: 0, to: bhuktis.count, by: 3) {
                let slice = bhuktis[chunkStart..<min(chunkStart + 3, bhuktis.count)]
                var cells: [String] = []
                for bhukti in slice {
                    cells.append(TextReportFormatting.grahaAbbr(bhukti.graha, display: display))
                    cells.append(dasaDateTime(helper.AddYears(bhukti.endOffset)))
                }
                while cells.count < 6 {
                    cells.append("")
                }
                table.addRow(cells)
            }
        }
        return table
    }

    public func sectionTitle(yearLength: Double? = nil) -> String {
        let resolved = resolvedYearLength(yearLength)
        if display.Bodies.DisplayLanguage == .Tamil {
            return String(format: "விம்சோத்தரி தசை (வருடம் = %.0f நாட்கள்)", resolved)
        }
        return String(format: "Vimsottari Dasa (year = %.0f days)", resolved)
    }

 /// Birth/current dasa narrative from `Vedic dasa report layout`.
    public func narrative(yearLength: Double? = nil) -> [String] {
        let birth = horoscope.moment
        let now = Moment.nowAt(horoscope.moment.place).WithoutSeconds()
        var lines: [String] = []

        if let birthRemaining = remainingMahaDasaText(at: birth, yearLength: yearLength, isBirth: true) {
            lines.append(birthRemaining)
        }
        if let birthChain = dasaChainText(at: birth, yearLength: yearLength) {
            let wrapper = if display.Bodies.DisplayLanguage == .Tamil {
                " (தசை புக்தி அந்தர சூட்சம = \(birthChain) )"
            } else {
                " (Dasa bhukti antar sukshma = \(birthChain))"
            }
            lines.append(wrapper)
        }
        if let currentRemaining = remainingMahaDasaText(at: now, yearLength: yearLength, isBirth: false) {
            lines.append(currentRemaining)
        }
        if let currentChain = dasaChainText(at: now, yearLength: yearLength) {
            let wrapper = if display.Bodies.DisplayLanguage == .Tamil {
                " (தசை புக்தி அந்தர சூட்சம = \(currentChain) )"
            } else {
                " (Dasa bhukti antar sukshma = \(currentChain))"
            }
            lines.append(wrapper)
        }
        return lines
    }

    public func timeline(yearLength: Double? = nil) -> ReportTimeline {
        let table = condensedTable(yearLength: yearLength)
        guard let entries = chart.vimsottariMahaDasa() else {
            return ReportTimeline(periods: [], legend: [], table: table)
        }
        let helper = yearHelper(for: yearLength)
        let dasa = vimsottariDasa
        let now = Date()

        var periods: [ReportTimeline.Period] = []
        for entry in entries {
            let mahaStart = helper.AddYears(entry.startOffset)
            let mahaEnd = helper.AddYears(entry.endOffset)
            let mahaDuration = entry.endOffset - entry.startOffset
            guard mahaDuration > 0 else { continue }

            var segments: [ReportTimeline.Segment] = []
            var previousOffset = entry.startOffset
            var previousDate = mahaStart.date
            var previousYear: Int? = nil

            for bhukti in dasa.AntarDasa(entry) {
                let endMoment = helper.AddYears(bhukti.endOffset)
                segments.append(ReportTimeline.Segment(
                    label: TextReportFormatting.grahaAbbr(bhukti.graha, display: display),
                    colorKey: Self.colorKey(for: bhukti.graha),
                    endLabel: Self.shortDate(endMoment, previousYear: previousYear),
                    widthPercent: (bhukti.endOffset - previousOffset) / mahaDuration * 100.0,
                    isCurrent: now >= previousDate && now < endMoment.date
                ))
                previousOffset = bhukti.endOffset
                previousDate = endMoment.date
                previousYear = endMoment.year
            }

            periods.append(ReportTimeline.Period(
                title: TextReportFormatting.grahaName(entry.graha, display: display),
                rangeLabel: "\(mahaStart.year)\u{2013}\(mahaEnd.year)",
                durationLabel: String(format: "%.1f yrs", mahaDuration),
                isCurrent: now >= mahaStart.date && now < mahaEnd.date,
                segments: segments
            ))
        }

        let legend = Self.legendGrahas.map { graha in
            ReportTimeline.LegendItem(
                colorKey: Self.colorKey(for: graha),
                name: TextReportFormatting.grahaName(graha, display: display)
            )
        }
        return ReportTimeline(periods: periods, legend: legend, table: table)
    }

    private static let legendGrahas: [GrahaId] = [
        .sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu,
    ]

    private static func colorKey(for graha: GrahaId) -> String {
        switch graha {
        case .sun: return "su"
        case .moon: return "mo"
        case .mars: return "ma"
        case .mercury: return "me"
        case .jupiter: return "ju"
        case .venus: return "ve"
        case .saturn: return "sa"
        case .rahu: return "ra"
        case .kethu: return "ke"
        default: return "x"
        }
    }

    private static func shortDate(_ moment: Moment, previousYear: Int?) -> String {
        let day = String(format: "%02d", moment.day)
        let month = String(format: "%02d", moment.month)
        if previousYear == moment.year {
            return "\(day)/\(month)"
        }
        let year = String(format: "%02d", ((moment.year % 100) + 100) % 100)
        return "\(day)/\(month)/\(year)"
    }

    private func dasaDateTime(_ moment: Moment) -> String {
        "\(TextReportFormatting.date(moment)) - \(moment.formattedTime())"
    }

    private func resolvedYearLength(_ yearLength: Double?) -> Double {
        yearLength ?? AstroConstants.meanSiderealYear
    }

    private func yearHelper(for yearLength: Double?) -> AstroYearHelper {
        AstroYearHelper(base: horoscope.moment, yearLength: resolvedYearLength(yearLength))
    }

    private var vimsottariDasa: VimsottariDasa { VimsottariDasa(horoscope) }

    private var calculationBehavior: VedicCalculationOptions.CalculationBehavior {
        (horoscope.ctx.calcOptions as? VedicCalculationOptions)?.calcBehavior ?? .traditional
    }

    private var dasaOptions: VedicCalculationOptions.DasaCalcOptions {
        (horoscope.ctx.calcOptions as? VedicCalculationOptions)?.Dasa
            ?? VedicCalculationOptions.DasaCalcOptions()
    }

    private func appendJHora(to report: inout TextReport) {
        let dasa = dasaOptions.selectedDasa
        report.addSection("Dasa (\(dasa.wireId))")

        do {
            let timeline = try DasaSystem().timeline(for: horoscope, id: dasa)
            report.add("Calculation: \(timeline.metadata.calculationPath)")
            report.add("Options: \(jHoraOptionsSummary())")
            report.add(jHoraTable(for: timeline))
        } catch {
            report.add("Dasa execution failed: \(error)")
        }
    }

    private func jHoraTable(for timeline: DasaTimeline) -> DataTable {
        var table = DataTable(columns: [
            .init("Level", width: 8),
            .init("Lords", width: 24),
            .init("Start", width: 16),
            .init("Years", width: 10, alignment: .right),
        ])
        for entry in timeline.entries {
            table.addRow([
                "\(entry.level)",
                entry.lords.map(\.wireValue).joined(separator: " / "),
                entry.sourceStart ?? String(format: "%.6f", entry.startOffset),
                String(format: "%.6f", entry.durationYears),
            ])
        }
        return table
    }

    private func jHoraOptionsSummary() -> String {
        let parts = [
            "depth=\(dasaOptions.depth.rawValue)",
            "yearDuration=\(dasaOptions.yearDuration.rawValue)",
            "savanaYearMethod=\(dasaOptions.savanaYearMethod.rawValue)",
            "divisionalChart=\(dasaOptions.divisionalChart.identifier)",
        ]

        return parts.joined(separator: "; ")
    }

    private func remainingMahaDasaText(at moment: Moment, yearLength: Double?, isBirth: Bool) -> String? {
        guard let maha = mahaDasaEntry(containing: moment, yearLength: yearLength) else { return nil }
        let helper = yearHelper(for: yearLength)
        let end = helper.AddYears(maha.endOffset)

        var result = ""
        guard let oldremaining = maha.remainingPeriod(from: moment, yearHelper: helper) else { return nil }
        result += "oldremaining: \(oldremaining)"

        let balance = Panchang.panchangaDateDiff(
            from: moment.dateOnly,
            to: end.dateOnly,
            ephemeris: horoscope.ctx.siderealEphemeris
        )

        let lordName = TextReportFormatting.grahaName(maha.graha, display: display)
        if display.Bodies.DisplayLanguage == .Tamil {
            let prefix = isBirth ? "பிறப்பில்," : "தற்பொழுது,"
            result += String(
                format: "%@ %@ மகா தசையில் இருப்பு : %d வருடம் %d மாதம் %d நாள்",
                prefix,
                lordName,
                balance.year,
                balance.month,
                balance.day
            )
        }
        let prefix = isBirth ? "At birth," : "Currently,"
        result += String(
            format: "%@ in %@ maha dasa balance: %d years %d months %d days",
            prefix,
            lordName,
            balance.year,
            balance.month,
            balance.day
        )
        return result
    }

    private func dasaChainText(at moment: Moment, yearLength: Double?, maxLevel: Int = 4) -> String? {
        guard let entry = dasaEntry(at: moment, maxLevel: maxLevel, yearLength: yearLength) else { return nil }
        let chain = entry.description.trimmingCharacters(in: .whitespaces)
        return chain.isEmpty ? nil : chain
    }

    private func mahaDasaEntry(containing moment: Moment, yearLength: Double?) -> DasaEntry? {
        dasaEntry(at: moment, maxLevel: 1, yearLength: yearLength)
    }

    private func dasaEntry(at moment: Moment, maxLevel: Int, yearLength: Double?) -> DasaEntry? {
        guard let entries = chart.vimsottariMahaDasa() else { return nil }
        let helper = yearHelper(for: yearLength)

        for entry in entries {
            if let match = dasaEntry(
                at: moment,
                within: entry,
                maxLevel: maxLevel,
                helper: helper
            ) {
                return match
            }
        }
        return nil
    }

    private func dasaEntry(
        at moment: Moment,
        within parent: DasaEntry,
        maxLevel: Int,
        helper: AstroYearHelper
    ) -> DasaEntry? {
        let start = helper.AddYears(parent.startOffset)
        let end = helper.AddYears(parent.endOffset)
        guard moment.isBetween(start: start, end: end) else { return nil }

        if parent.level >= maxLevel {
            return parent
        }

        for sub in vimsottariDasa.AntarDasa(parent) {
            if let match = dasaEntry(
                at: moment,
                within: sub,
                maxLevel: maxLevel,
                helper: helper
            ) {
                return match
            }
        }
        return parent
    }
}
