
import Foundation

/// Text-rendered Vedic natal report built on the current canvas primitives.
public struct VedicHoroscopeReport {
    public let horoscope: Horoscope
    public let display: DisplayContext
    private let chart: VedicChart
    private let bhavaChart: BhavaChart
    private let dasa: VedicDasaView

    public init(_ horoscope: Horoscope, display: DisplayContext? = nil) {
        var horoscope = horoscope
        let display = display ?? horoscope.ctx.display
        VedicCanvas.applyDisplayNames(to: &horoscope, with: display)
        self.horoscope = horoscope
        self.display = display
        self.chart = VedicChart(horoscope)
        self.bhavaChart = BhavaChart(horoscope)
        self.dasa = VedicDasaView(horoscope: horoscope, display: display, chart: chart)
    }

    public init(for moment: Moment, name: String = "", display: DisplayContext = DisplayContext()) {
        var horoscope = VedicCalc().generate(for: moment)
        horoscope.name = name
        self.init(horoscope, display: display)
    }

    public func markdownReport() -> TextReport {
        var report = TextReport(title: title, theme: .vedic)
        for paragraph in shortBioNarrative() {
            report.add(paragraph)
        }
        report.add(shortBioSection())

        report.addSection("Charts")
        report.addSVG(rasiChartSVG(), caption: chartLabel(english: "Rasi chart", tamil: "ராசி கட்டம்"))
        report.addSVG(navamsaChartSVG(), caption: chartLabel(english: "Navamsa chart", tamil: "நவாம்சம் கட்டம்"))
        report.addSection("Vedic Body Calculations")
        report.add(bodyTable())
        report.addSection("Chart Conditions")
        report.add(chartConditionsSection())
        report.addSection("Auxiliary Vedic Points")
        report.add(auxiliaryPointsTable())
        report.addSection("Sahamas")
        report.add(sahamaTable())
        report.addSection("Arudhas and Varnadas")
        report.add(signBodyTable())
        report.addSection("Panchang Info")
        report.add(panchangSection())
        report.addSection("Bhava Table")
        report.addSVG(bhavaChartSVG(), caption: chartLabel(english: "Bhava chart", tamil: "பாவம் கட்டம்"))
        report.add(bhavaTable())
        dasa.append(to: &report)
        report.addSection("Divisional Charts")
        report.add(divisionalChartsTable())
        report.addSection("Ashtakavarga")
        report.add(ashtakavargaTable())
        report.add(ashtakavargaPindasTable())
        report.addSVG(savChartSVG(), caption: "SAV chart")
        return report
    }

    public func rendered() -> String {
        markdownReport().rendered()
    }

    public func markdown(imageMode: TextReport.ImageMode = .embeddedDataURI) -> String {
        markdownReport().markdown(imageMode: imageMode)
    }

    @discardableResult
    public func writeMarkdown(to fileURL: URL, imageDirectoryName: String = "images") throws -> [URL] {
        try markdownReport().writeMarkdown(to: fileURL, imageDirectoryName: imageDirectoryName)
    }

    public func html(mode: HTMLReportMode = .visual) -> String {
        markdownReport().html(mode: mode)
    }

    @discardableResult
    public func writeHTML(to fileURL: URL, mode: HTMLReportMode = .visual) throws -> URL {
        try markdownReport().writeHTML(to: fileURL, mode: mode)
    }

    public var title: String {
        let chartName = horoscope.name.isEmpty ? "Vedic Natal Horoscope" : horoscope.name
        return "\(chartName) - Vedic Natal Horoscope - Mastrology"
    }

 /// Tamil/English birth narrative from `Vedic birth narrative layout`.
    public func shortBioNarrative() -> [String] {
        let timing = VedicTiming(horoscope)
        let sunTime = SunTime(moment: horoscope.moment, context: horoscope.ctx)
        let nakshatra = chart.longitude(of: .moon).map(PanchangNakshatra.init(moon:))
        let tithi = chart.tithi()
        let yoga = chart.yoga()
        let karana = chart.karana()
        let place = horoscope.moment.place
        let ayanamsaType = AyanamsaNames().getName(
            type: horoscope.ctx.calcOptions.ayanamsaType,
            ctx: display
        )

        if display.Bodies.DisplayLanguage == .Tamil {
            let daytime = sunTime.isDayTime() ? "பகல்" : "இரவு"
            let line1 = [
                TextReportFormatting.date(horoscope.moment),
                "அன்று,",
                WeekdayNames.displayed(sunTime.wday, with: display) + ",",
                tithi.map { TithiNames.displayed($0.name, with: display) } ?? "-",
                ",",
                nakshatra.map { TextReportFormatting.nakshatraName($0.name, display: display) } ?? "-",
                "நட்சத்திரம் (பாதம் \(nakshatra?.pada ?? 0)),",
            ].joined(separator: " ")

            let line2 = [
                yoga.map { PanchangYogaNames.displayed($0.name, with: display) } ?? "-",
                "யோகம்,",
                karana.map { KaranaNames.displayed($0.name, with: display) } ?? "-",
                "கரணம்,",
                daytime,
                horoscope.moment.formattedTime(),
                TextReportFormatting.timezoneAbbreviation(for: horoscope.moment),
                "மணிக்கு சுபஜனனம்.",
            ].joined(separator: " ")

            let line3 = [
                "இடம் \(place.name) (\(place.formattedCoordinates())),",
                "சூரிய உதயம் \(sunTime.sunriseMoment.formattedTime()),",
                "அஸ்தமனம் \(sunTime.sunsetMoment.formattedTime()).",
            ].joined(separator: " ")

            let line4 = [
                "\(ayanamsaType) அயனாம்சம் (\(timing.ayanamsa.formatted())),",
                "சைடீரியல் நேரம் \(timing.siderealTime.formattedTime()).",
            ].joined(separator: " ")

            return [line1, line2, line3, line4]
        }

        let daytime = sunTime.isDayTime() ? "daytime" : "nighttime"
        let line1 = [
            "On \(TextReportFormatting.date(horoscope.moment)),",
            WeekdayNames.displayed(sunTime.wday, with: display) + ",",
            tithi.map { TithiNames.displayed($0.name, with: display) } ?? "-",
            ",",
            nakshatra.map { TextReportFormatting.nakshatraName($0.name, display: display) } ?? "-",
            "nakshatra (pada \(nakshatra?.pada ?? 0)),",
        ].joined(separator: " ")

        let line2 = [
            yoga.map { PanchangYogaNames.displayed($0.name, with: display) } ?? "-",
            "yoga,",
            karana.map { KaranaNames.displayed($0.name, with: display) } ?? "-",
            "karana,",
            "born at \(daytime)",
            horoscope.moment.formattedTime(),
            TextReportFormatting.timezoneAbbreviation(for: horoscope.moment) + ".",
        ].joined(separator: " ")

        let line3 = [
            "Place \(place.name) (\(place.formattedCoordinates())),",
            "sunrise \(sunTime.sunriseMoment.formattedTime()),",
            "sunset \(sunTime.sunsetMoment.formattedTime()).",
        ].joined(separator: " ")

        let line4 = [
            "\(ayanamsaType) ayanamsa (\(timing.ayanamsa.formatted())),",
            "sidereal time \(timing.siderealTime.formattedTime()).",
        ].joined(separator: " ")

        return [line1, line2, line3, line4]
    }

    public func shortBioSection() -> DataSection {
        let timing = VedicTiming(horoscope)
        let sunTime = SunTime(moment: horoscope.moment, context: horoscope.ctx)
        let nakshatra = chart.longitude(of: .moon).map(PanchangNakshatra.init(moon:))

        return DataSection(labelWidth: 13) {
            ("Name", horoscope.name)
            ("Date", TextReportFormatting.date(horoscope.moment))
            ("Time", horoscope.moment.formattedTime())
            ("Weekday", "\(sunTime.wday)")
            ("Place", horoscope.moment.place.name)
            ("Coordinates", horoscope.moment.place.formattedCoordinates())
            ("Sunrise", TextReportFormatting.dateTime(sunTime.sunriseMoment))
            ("Sunset", TextReportFormatting.dateTime(sunTime.sunsetMoment))
            Divider()
            ("Tithi", chart.tithi()?.displayFullString(with: display) ?? "-")
            ("Nakshatra", nakshatra?.displayFullString(with: display) ?? "-")
            ("Yoga", chart.yoga()?.displayFullString(with: display) ?? "-")
            ("Karana", chart.karana()?.displayFullString(with: display) ?? "-")
            Divider()
            ("Ayanamsa", timing.ayanamsa.formatted())
            ("Sidereal Time", timing.siderealTime.formattedTime())
        }
    }

    public func panchangSection() -> DataSection {
        PanchangReport(horoscope, display: display).dataSection()
    }

    public func bodyTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Body", width: 12),
            .init("Longitude", width: 16, alignment: .right),
            .init("Nakshatra", width: 14),
            .init("Pada", width: 4, alignment: .right),
            .init("Sign", width: 10),
            .init("Navamsa", width: 10),
            .init("Sign Lord", width: 10),
            .init("Star Lord", width: 10),
        ])

        for id in VedicChart.standardBodies {
            guard let graha = horoscope.graha(id) else { continue }
            table.addRow(bodyRow(for: graha))
        }
        return table
    }

    public func chartConditionsSection() -> DataSection {
        let conditions = chart.conditions()
        return DataSection(labelWidth: 18) {
            ("Benefics", grahaList(conditions.benefics))
            ("Malefics", grahaList(conditions.malefics))
            ("Retrograde", grahaList(conditions.retrograde))
            ("Stationary", grahaList(conditions.stationary))
            ("Combust", grahaList(conditions.combust))
            ("Graha Yuddha", yuddhaList(conditions.grahaYuddhaPairs))
            ("Marakas", grahaList(chart.marakas()))
        }
    }

    public func auxiliaryPointsTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Group", width: 16),
            .init("Body", width: 22),
            .init("Longitude", width: 16, alignment: .right),
            .init("Sign", width: 10),
            .init("Nakshatra", width: 14),
            .init("Pada", width: 4, alignment: .right),
        ])

        for body in chart.auxiliarySpecialBodies() {
            table.addRow(specialBodyRow(for: body, includeGroup: true))
        }
        return table
    }

    public func sahamaTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Sahama", width: 18),
            .init("Longitude", width: 16, alignment: .right),
            .init("Sign", width: 10),
            .init("Nakshatra", width: 14),
            .init("Pada", width: 4, alignment: .right),
        ])

        for body in chart.sahamaBodies() {
            table.addRow(specialBodyRow(for: body, includeGroup: false))
        }
        return table
    }

    public func signBodyTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Group", width: 14),
            .init("Body", width: 18),
            .init("Sign", width: 10),
            .init("Details", width: 28),
        ])

        for body in horoscope.bodies.compactMap({ $0 as? VedicSignBody }) {
            table.addRow([
                signBodyGroup(body.code.category),
                body.name + (body.isSecondary ? " (se)" : ""),
                TextReportFormatting.signAbbr(body.sign, display: display),
                signBodyDetails(body),
            ])
        }
        return table
    }

    public func rasiChartSVG() -> String {
        ZodiacChartSVG(
            horoscope: horoscope,
            display: display,
            centerText: chartLabel(english: "Rasi", tamil: "ராசி")
        ).rendered()
    }

    public func navamsaChartSVG() -> String {
        ZodiacChartSVG.divisional(
            chart.divisionalChart(kind: .navamsa).asSignNumbers,
            horoscope: horoscope,
            display: display,
            centerText: chartLabel(english: "Navamsa", tamil: "நவாம்சம்")
        ).rendered()
    }

    public func bhavaTable() -> DataTable {
        var table = DataTable(columns: [
            .init("House", width: 5, alignment: .right),
            .init("Sign", width: 10),
            .init("Occupants", width: 22),
            .init("Sign Lord", width: 10),
        ])

        for houseNo in 1...12 {
            let sign = chart.bhavaSign(forHouse: houseNo)
                .flatMap(ZodiacSign.Name.init(rawValue:))
            let occupants = horoscope.grahas
                .filter { $0.sidereal.house?.houseNo == houseNo }
                .map { VedicPlanetAttributes.displayAbbr(for: $0, display: display) }
            table.addRow([
                "\(houseNo)",
                sign.map { TextReportFormatting.signAbbr($0, display: display) } ?? "-",
                occupants.isEmpty ? "-" : occupants.joined(separator: " "),
                sign.map { TextReportFormatting.grahaAbbr(VedicLookup.SimpleLordOfZodiacHouse($0), display: display) } ?? "-",
            ])
        }
        return table
    }

    public func bhavaChartSVG() -> String {
        var items: [Int: [String]] = [:]
        for id in VedicChart.standardBodies {
            guard let sign = bhavaChart.sign(of: id) else { continue }
            let label = horoscope.graha(id).map {
                VedicPlanetAttributes.displayAbbr(for: $0, display: display)
            } ?? TextReportFormatting.grahaAbbr(id, display: display)
            items[sign.rawValue, default: []].append(label)
        }
        return ZodiacChartSVG(
            signItems: items,
            centerText: chartLabel(english: "Bhava", tamil: "பாவம்"),
            displayStyle: display.HoroscopeChartDisplayStyle
        ).rendered()
    }

    public func divisionalChartsTable(_ charts: [DivisionalChart] = [.rasi, .navamsa]) -> DataTable {
        var table = DataTable(columns: [.init("Body", width: 10)] + charts.map {
            DataTable.Column($0.reportName, width: 10)
        })
        for id in VedicChart.standardBodies {
            let body = horoscope.graha(id).map {
                VedicPlanetAttributes.displayAbbr(for: $0, display: display)
            } ?? TextReportFormatting.grahaAbbr(id, display: display)
            var cells = [body]
            for divisionalChart in charts {
                if let sign = chart.divisionalSign(divisionalChart, of: id),
                   let code = ZodiacSign.Name(rawValue: sign) {
                    cells.append(TextReportFormatting.signAbbr(code, display: display))
                } else {
                    cells.append("-")
                }
            }
            table.addRow(cells)
        }
        return table
    }

    public func ashtakavargaTable() -> DataTable {
        var table = DataTable(columns: [.init("Body", width: 8)] + (1...12).map {
            DataTable.Column(TextReportFormatting.signAbbr(ZodiacSign.Name(rawValue: $0) ?? .Unknown, display: display), width: 4, alignment: .right)
        })
        guard let ashtakavarga = try? chart.ashtakavarga() else {
            return table
        }

        for body in AshtakavargaBody.allCases {
            let values = ashtakavarga.bavDisplayRow(of: body).signs.map(String.init)
            table.addRow([body.reportName] + values)
        }
        table.addRow(["SAV"] + ashtakavarga.savDisplayRow().signs.map(String.init))
        return table
    }

    public func ashtakavargaPindasTable() -> DataTable {
        var table = DataTable(columns: [
            .init("Body", width: 8),
            .init("Rasi", width: 6, alignment: .right),
            .init("Graha", width: 6, alignment: .right),
            .init("Shodhya", width: 7, alignment: .right),
        ])
        guard let pindas = try? chart.ashtakavargaPindas() else {
            return table
        }
        for body in AshtakavargaBody.allCases {
            table.addRow([
                body.reportName,
                "\(pindas.rasi[body] ?? 0)",
                "\(pindas.graha[body] ?? 0)",
                "\(pindas.shodhya[body] ?? 0)",
            ])
        }
        return table
    }

    public func savChartSVG() -> String {
        guard let ashtakavarga = try? chart.ashtakavarga() else {
            return ""
        }
        return ZodiacChartSVG.ashtakavarga(
            values: ashtakavarga.savDisplayRow().signs,
            centerText: "SAV",
            displayStyle: display.HoroscopeChartDisplayStyle
        ).rendered()
    }

    private func bodyRow(for graha: any Graha) -> [String] {
        let sidereal = graha.sidereal
        let sign = sidereal.sign ?? sidereal.longitude.toZodiacSign(with: display)
        let star = sidereal.star as? Nakshatra27 ?? sidereal.longitude.toNakshatra27() as Nakshatra27
        let signLord = VedicLookup.SimpleLordOfZodiacHouse(sign.code)
        let starLord = Nakshatra27SubMap.lord(of: star)
        let navamsaSign = chart.divisionalSign(kind: .navamsa, of: graha.code)
            .flatMap(ZodiacSign.Name.init(rawValue:))

        return [
            VedicPlanetAttributes.displayName(for: graha, display: display),
            sidereal.formattedLongitude(in: sign),
            TextReportFormatting.nakshatraName(star.code, display: display),
            "\(sidereal.longitude.toNakshatra27Pada())",
            sign.abbr ?? "-",
            navamsaSign.map { TextReportFormatting.signAbbr($0, display: display) } ?? "-",
            TextReportFormatting.grahaAbbr(signLord, display: display),
            TextReportFormatting.grahaAbbr(starLord, display: display),
        ]
    }

    private func specialBodyRow(for body: VedicSpecialBody, includeGroup: Bool) -> [String] {
        let sidereal = body.sidereal
        let sign = sidereal.sign ?? sidereal.longitude.toZodiacSign(with: display)
        let star = sidereal.star as? Nakshatra27 ?? sidereal.longitude.toNakshatra27() as Nakshatra27
        var row: [String] = []
        if includeGroup {
            row.append(specialBodyGroup(body.code.category))
        }
        row.append(contentsOf: [
            body.name,
            sidereal.formattedLongitude(in: sign),
            sign.abbr ?? "-",
            TextReportFormatting.nakshatraName(star.code, display: display),
            "\(sidereal.longitude.toNakshatra27Pada())",
        ])
        return row
    }

    private func specialBodyGroup(_ category: VedicSpecialBody.Category) -> String {
        switch category {
        case .upagraha: return "Upagraha"
        case .kalaVela: return "Kala Vela"
        case .specialLagna: return "Special Lagna"
        case .chandraLagna: return "Chandra Lagna"
        case .sahama: return "Sahama"
        case .sphuta: return "Sphuta"
        }
    }

    private func signBodyGroup(_ category: VedicSignBody.Category) -> String {
        switch category {
        case .bhavaArudha: return "Bhava Arudha"
        case .grahaArudha: return "Graha Arudha"
        case .varnada: return "Varnada"
        }
    }

    private func signBodyDetails(_ body: VedicSignBody) -> String {
        var details: [String] = []
        if let relatedGraha = body.relatedGraha {
            details.append("Graha \(TextReportFormatting.grahaAbbr(relatedGraha, display: display))")
        }
        if let housesBetweenLagna = body.housesBetweenLagna {
            details.append("From Lagna \(housesBetweenLagna)")
        }
        if body.isSecondary {
            details.append("Secondary")
        }
        return details.isEmpty ? "-" : details.joined(separator: ", ")
    }

    private func grahaList(_ grahas: [GrahaId]) -> String {
        guard !grahas.isEmpty else { return "-" }
        return grahas
            .map { TextReportFormatting.grahaAbbr($0, display: display) }
            .joined(separator: " ")
    }

    private func yuddhaList(_ pairs: [(GrahaId, GrahaId)]) -> String {
        guard !pairs.isEmpty else { return "-" }
        return pairs
            .map { "\(TextReportFormatting.grahaAbbr($0.0, display: display))-\(TextReportFormatting.grahaAbbr($0.1, display: display))" }
            .joined(separator: ", ")
    }

    private func chartLabel(english: String, tamil: String) -> String {
        display.Bodies.DisplayLanguage == .Tamil ? tamil : english
    }
}

private extension DivisionalChart {
    var reportName: String {
        switch self {
        case .rasi: return "D-1"
        case .navamsa: return "D-9"
        default: return "D-\(divisions)"
        }
    }
}

private extension AshtakavargaBody {
    var reportName: String {
        switch self {
        case .sun: return "Sun"
        case .moon: return "Moon"
        case .mars: return "Mars"
        case .mercury: return "Mercury"
        case .jupiter: return "Jupiter"
        case .venus: return "Venus"
        case .saturn: return "Saturn"
        case .lagna: return "Lagna"
        }
    }
}
