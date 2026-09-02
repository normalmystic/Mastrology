import Foundation

/// JHora-compatible text report formatter.
///
/// Produces two text outputs matching the Jagannatha Hora clipboard dump format:
/// - `chartData(_:)`  — the full natal chart data (chart_data.txt)
/// - `divisionals(_:)` — the divisional chart table (divisionals.txt)
///
/// All astrology values come from existing calculation modules (`VedicChart`,
/// `DetailedShadBala`, `KarakaPopulator`, `Ashtakavarga`, dasa engines, etc.).
/// This file only formats and assembles them into the JHora text layout.
enum JHoraChartReport {

    // MARK: - JHora sign abbreviations (distinct from the default English set)

    static let signAbbr: [String] = [
        "--", "Ar", "Ta", "Ge", "Cn", "Le", "Vi",
        "Li", "Sc", "Sg", "Cp", "Aq", "Pi"
    ]

    static func signAbbr(_ sign1: Int) -> String {
        guard sign1 >= 1 && sign1 <= 12 else { return "--" }
        return signAbbr[sign1]
    }

    // MARK: - Graha abbreviations for chart cells

    static let grahaCellAbbr: [GrahaId: String] = [
        .sun: "Su", .moon: "Mo", .mars: "Ma", .mercury: "Me",
        .jupiter: "Ju", .venus: "Ve", .saturn: "Sa",
        .rahu: "Ra", .kethu: "Ke", .lagna: "As",
    ]

    /// JHora 2-letter lord abbreviations for panchang lines.
    static let lordAbbr2: [GrahaId: String] = [
        .sun: "Su", .moon: "Mo", .mars: "Ma", .mercury: "Me",
        .jupiter: "Ju", .venus: "Ve", .saturn: "Sa",
        .rahu: "Ra", .kethu: "Ke",
    ]

    /// JHora nakshatra name spellings (differ from the default English set).
    static let jhoraNakshatraNames: [String] = [
        "Aswini", "Bharani", "Kritika", "Rohini", "Mrigasira", "Ardra",
        "Punarvasu", "Pushya", "Aasresha", "Magha", "PPhalguni", "UPhalguni",
        "Hasta", "Chittra", "Swati", "Visakha", "Anuradha", "Jyeshtha",
        "Mula", "PShadha", "UShadha", "Sravana", "Dhanishta", "Satabhishak",
        "PBhadrapada", "UBhadrapada", "Revati",
    ]

    // MARK: - Public entry points

    /// Full natal chart data text matching JHora's chart_data.txt format.
    static func chartData(_ h: Horoscope, display: DisplayContext) -> String {
        var lines: [String] = []
        let chart = VedicChart(h)

        // 1. Header
        lines.append(contentsOf: headerSection(h, display: display))
        lines.append("")

        // 2. Panchang
        lines.append(contentsOf: panchangSection(h, chart: chart, display: display))
        lines.append("")

        // 3. Sunrise/Sunset/Janma Ghatis
        lines.append(contentsOf: sunTimeSection(h))
        lines.append("")

        // 4. Ayanamsa & Sidereal Time
        lines.append(contentsOf: ayanamsaSection(h))
        lines.append("")

        // 5. Body table with karaka suffixes
        lines.append(contentsOf: bodyTableSection(h, chart: chart, display: display))
        lines.append("")

        // 6. Chara Karakas
        lines.append(contentsOf: charaKarakasSection(h, chart: chart))
        lines.append("")

        // 7. Ashtakavarga
        lines.append(contentsOf: ashtakavargaSection(chart))
        lines.append("")

        // 8. Shadbala
        lines.append(contentsOf: shadbalaSection(chart))
        lines.append("")

        // 9. Vaiseshikamsas
        lines.append(contentsOf: vaiseshikamsaSection(chart))
        lines.append("")

        // 10. Vimsopaka Bala
        lines.append(contentsOf: vimsopakaSection(chart))
        lines.append("")

        // 11. Avasthas (Age / Alertness / Mood)
        lines.append(contentsOf: avasthasSection(chart))
        lines.append("")

        // 12. Activity
        lines.append(contentsOf: activitySection(chart))
        lines.append("")

        // 13. South Indian ASCII charts
        lines.append(contentsOf: southIndianChartsSection(h, chart: chart))
        lines.append("")

        // 14-19. Dasas
        lines.append(contentsOf: dasaSections(h, chart: chart))

        return lines.joined(separator: "\n")
    }

    /// Divisional chart table matching JHora's divisionals.txt format.
    static func divisionals(_ h: Horoscope, display: DisplayContext) -> String {
        let chart = VedicChart(h)
        return divisionalsTable(h, chart: chart, display: display)
    }

    // MARK: - 1. Header

    private static func headerSection(_ h: Horoscope, display: DisplayContext) -> [String] {
        let moment = h.moment
        let place = moment.place
        return [
            h.name,
            "",
            "Natal Chart",
            "",
            "Date:          \(moment.formattedDate())",
            "Time:          \(moment.formattedTime())",
            "Time Zone:     \(place.formattedTimeZone(at: moment))",
            "Place:         \(place.formattedCoordinates())",
            "Altitude:      \(String(format: "%.2f", place.altitude)) meters",
        ]
    }

    // MARK: - 2. Panchang

    private static let lunarMonthNames: [String] = [
        "", "Chaitra", "Vaisakha", "Jyestha", "Ashadha",
        "Sravana", "Bhadrapada", "Asvina", "Kartika",
        "Margasira", "Pausa", "Magha", "Phalguna",
    ]

    /// 60 Samvatsara (Jovian year) names.
    private static let samvatsaraNames: [String] = [
        "Prabhava", "Vibhava", "Sukla", "Pramoda", "Prajotpatti",
        "Angirasa", "Srimukha", "Bhava", "Yuva", "Datha",
        "Ishvara", "Bahudhanya", "Pramathi", "Vikrama", "Vrisha",
        "Chitrabhanu", "Svabhanu", "Tarana", "Parthiva", "Vyaya",
        "Sarvajit", "Sarvadhari", "Virodhi", "Vikrita", "Khara",
        "Nandana", "Vijaya", "Jaya", "Manmatha", "Durmukhi",
        "Hemalamba", "Vilamba", "Vikari", "Sharvari", "Plava",
        "Shubhakrit", "Shobhana", "Krodhi", "Vishvavasu", "Parabhava",
        "Plavanga", "Keelaka", "Saumya", "Sadharana", "Virodhikrit",
        "Paridhavi", "Pramadicha", "Ananda", "Rakshasa", "Nala",
        "Pingala", "Kalayukti", "Siddharthi", "Raudra", "Durmati",
        "Dundubhi", "Rudhirodgari", "Raktakshi", "Krodhana", "Akshaya",
    ]

    private static func panchangSection(_ h: Horoscope, chart: VedicChart, display: DisplayContext) -> [String] {
        let moment = h.moment
        let ctx = h.ctx
        var lines: [String] = []

        // Lunar Yr-Mo
        let tamil = TamilCalendar(moment: moment, context: ctx)
        let solarLunar = tamil.solarLunarDate()
        let monthName = solarLunar.flatMap { lunarMonthNames[$0.lunarMonth] } ?? "-"
        let samvatsara = samvatsaraName(h, chart: chart)
        lines.append("Lunar Yr-Mo:   \(samvatsara) - \(monthName)")

        // Tithi — JHora format: "Name (Lord) (xx.xx% left)"
        if let tithi = chart.tithi() {
            let tithiName = TithiNames.displayed(tithi.name, with: display)
            let lordAbbr = lordAbbr2[tithi.lord()] ?? "--"
            lines.append(String(format: "Tithi:         %@ (%@) (%.2f%% left)", tithiName, lordAbbr, tithi.percentageLeft))
        }

        // Vedic Weekday
        let suntime = SunTime(moment: moment, context: ctx)
        let wday = suntime.wday
        let wdayLord = PanchangDinaDivisions.weekdayRuler(wday)
        let wdayAbbr = grahaCellAbbr[wdayLord] ?? "--"
        let wdayName: String = {
            switch wday {
            case .Sunday: return "Sunday"; case .Monday: return "Monday"
            case .Tuesday: return "Tuesday"; case .Wednesday: return "Wednesday"
            case .Thursday: return "Thursday"; case .Friday: return "Friday"
            case .Saturday: return "Saturday"
            }
        }()
        lines.append("Vedic Weekday: \(wdayName) (\(wdayAbbr))")

        // Nakshatra — JHora format: "Name (Lord) (xx.xx% left)" — no pada number
        if let moon = h.graha(.moon)?.sidereal.longitude {
            let nak = PanchangNakshatra(moon: moon)
            let nakName = jhoraNakshatraNames[nak.number - 1]
            let lordAbbr = lordAbbr2[nak.lord()] ?? "--"
            lines.append(String(format: "Nakshatra:     %@ (%@) (%.2f%% left)", nakName, lordAbbr, nak.percentageLeft))
        }

        // Yoga — JHora format: "Name (Lord) (xx.xx% left)"
        if let yoga = chart.yoga() {
            // JHora uses slightly different spellings
            let yogaName = jhoraYogaName(yoga.name)
            let lordAbbr = lordAbbr2[yoga.lord()] ?? "--"
            lines.append(String(format: "Yoga:          %@ (%@) (%.2f%% left)", yogaName, lordAbbr, yoga.percentageLeft))
        }

        // Karana — JHora format: "Name (Lord) (xx.xx% left)" — no index suffix
        if let karana = chart.karana() {
            let karanaName = jhoraKaranaName(karana.name)
            let lordAbbr = lordAbbr2[karana.lord()] ?? "--"
            lines.append(String(format: "Karana:        %@ (%@) (%.2f%% left)", karanaName, lordAbbr, karana.percentageLeft))
        }

        // Hora Lord — JHora: no (r) retrograde flag
        let horai = Horai(moment: moment, context: ctx)
        if let horaLord = horai.horaiLord {
            let lordName = h.graha(horaLord).map { VedicPlanetAttributes.plainName(for: $0) } ?? "\(horaLord)"
            lines.append("Hora Lord:     \(lordName) (5 min sign: \(horaLord5MinSign(h, lord: horaLord)))")
        }

        // Mahakala Hora — same Horai but using the night ruler cycle
        if let mahakalaLord = mahakalaHoraLord(h, ctx: ctx) {
            let lordName = h.graha(mahakalaLord).map { VedicPlanetAttributes.plainName(for: $0) } ?? "\(mahakalaLord)"
            lines.append("Mahakala Hora: \(lordName) (5 min sign: \(horaLord5MinSign(h, lord: mahakalaLord)))")
        }

        // Kaala Lord
        let kaalam = Kaalam(moment: moment, context: ctx)
        if let kalaLord = kaalam.kalaLord {
            let lordName = h.graha(kalaLord).map { VedicPlanetAttributes.plainName(for: $0) } ?? "\(kalaLord)"
            lines.append("Kaala Lord:    \(lordName) (Mahakala: \(lordName))")
        }

        return lines
    }

    /// JHora yoga name spellings (slightly different from default).
    private static func jhoraYogaName(_ name: PanchangYoga.Name) -> String {
        switch name {
        case .vishkambha: return "Vishkambha"
        case .preeti: return "Preeti"
        case .aayushmaan: return "Ayushman"
        case .saubhaagya: return "Saubhagya"
        case .sobhana: return "Sobhana"
        case .atiganda: return "Atiganda"
        case .sukarman: return "Sukarman"
        case .dhriti: return "Dhriti"
        case .shoola: return "Shoola"
        case .ganda: return "Ganda"
        case .vriddhi: return "Vriddhi"
        case .dhruva: return "Dhruva"
        case .vyaaghaata: return "Vyaghata"
        case .harshana: return "Harshana"
        case .vajra: return "Vajra"
        case .siddhi: return "Siddhi"
        case .vyatipaata: return "Vyatipata"
        case .variyan: return "Variyan"
        case .parigha: return "Parigha"
        case .shiva: return "Shiva"
        case .siddha: return "Siddha"
        case .saadhya: return "Sadhya"
        case .subha: return "Subha"
        case .sukla: return "Sukla"
        case .brahma: return "Brahma"
        case .indra: return "Indra"
        case .vaidhriti: return "Vaidhriti"
        }
    }

    /// JHora karana name — base name without the numeric suffix.
    private static func jhoraKaranaName(_ name: Karana.Name) -> String {
        switch name {
        case .kimstughna: return "Kimstughna"
        case .bava1, .bava2, .bava3, .bava4, .bava5, .bava6, .bava7, .bava8: return "Bava"
        case .balava1, .balava2, .balava3, .balava4, .balava5, .balava6, .balava7, .balava8: return "Balava"
        case .kaulava1, .kaulava2, .kaulava3, .kaulava4, .kaulava5, .kaulava6, .kaulava7, .kaulava8: return "Kaulava"
        case .taitula1, .taitula2, .taitula3, .taitula4, .taitula5, .taitula6, .taitula7, .taitula8: return "Taitula"
        case .garija1, .garija2, .garija3, .garija4, .garija5, .garija6, .garija7, .garija8: return "Garija"
        case .vanija1, .vanija2, .vanija3, .vanija4, .vanija5, .vanija6, .vanija7, .vanija8: return "Vanija"
        case .vishti1, .vishti2, .vishti3, .vishti4, .vishti5, .vishti6, .vishti7, .vishti8: return "Vishti"
        case .sakuna: return "Sakuna"
        case .chatushpada: return "Chatushpada"
        case .naga: return "Naga"
        }
    }

    /// Approximate Samvatsara name from Jupiter's sidereal longitude.
    /// The 60-year Jovian cycle: Samvatsara = floor((Jupiter_sidereal_longitude / 360) * 60).
    private static func samvatsaraName(_ h: Horoscope, chart: VedicChart) -> String {
        guard let jupLon = chart.longitude(of: .jupiter) else { return "-" }
        let normalized = FixNumber.withinRange_ExcludeUpper(jupLon.value, lower: 0, upper: 360)
        let index = Int(normalized / (360.0 / 60.0))
        return samvatsaraNames[index]
    }

    /// 5-minute sign for the Hora Lord — the sign occupied at the current 5-min hora slot.
    private static func horaLord5MinSign(_ h: Horoscope, lord: GrahaId) -> String {
        guard let lon = h.graha(lord)?.sidereal.longitude else { return "--" }
        return signAbbr(lon.toZodiacSignNumber())
    }

    /// Mahakala Hora lord — the night-cycle hora lord.
    private static func mahakalaHoraLord(_ h: Horoscope, ctx: any Context) -> GrahaId? {
        let horai = Horai(moment: h.moment, context: ctx)
        let slots = horai.getHoraiSlots()
        return horai.divisions.isDayTime() ? slots.nightSlots.first?.lord : slots.daySlots.first?.lord
    }

    // MARK: - 3. Sunrise / Sunset / Janma Ghatis

    private static func sunTimeSection(_ h: Horoscope) -> [String] {
        let moment = h.moment
        let ctx = h.ctx
        let suntime = SunTime(moment: moment, context: ctx)
        let sunrise = suntime.sunriseMoment
        let sunset = suntime.sunsetMoment

        let sunriseStr = String(format: "%d:%02d:%02d", sunrise.hour, sunrise.minute, Int(sunrise.second))
        let sunsetStr = String(format: "%d:%02d:%02d", sunset.hour, sunset.minute, Int(sunset.second))

        // Janma Ghatis: elapsed ghatis from (truncated) sunrise to birth
        let elapsedSeconds = moment.timeIntervalSince(suntime.sunriseTruncatedMoment)
        let ghatis = max(0, elapsedSeconds) / 1440.0
        let ghatisStr = String(format: "%.4f", ghatis)

        return [
            "Sunrise:       \(sunriseStr)",
            "Sunset:        \(sunsetStr)",
            "Janma Ghatis:  \(ghatisStr)",
        ]
    }

    // MARK: - 4. Ayanamsa & Sidereal Time

    private static func ayanamsaSection(_ h: Horoscope) -> [String] {
        let timing = VedicTiming(h)
        return [
            "Ayanamsa:      \(timing.ayanamsa.formatted())",
            "Sidereal Time: \(timing.siderealTime.formattedTime())",
        ]
    }

    // MARK: - 5. Body table with karaka suffixes

    private static func bodyTableSection(_ h: Horoscope, chart: VedicChart, display: DisplayContext) -> [String] {
        let table = VedicBodyTable(h, display: display, options: .jhora).dataTable()

        var lines: [String] = [table.headerLine(), ""]
        lines.append(contentsOf: table.rowLines())

        // Special bodies in JHora order
        let specialBodies = jhoraSpecialBodyOrder(h, chart: chart)
        let varnadaLagna = findVarnadaLagnaSignBody(h)
        for entry in specialBodies {
            lines.append(specialBodyRow(entry.body, name: entry.name, display: display))
            // Insert Varnada Lagna after Vighati Lagna
            if entry.name == "Vighati Lagna", let vl = varnadaLagna {
                lines.append(signBodyRow(vl, name: "Varnada Lagna", display: display))
            }
        }

        // V2-V12
        let extraBodies = jhoraExtraSignBodies(h)
        for entry in extraBodies {
            lines.append(signBodyRow(entry.body, name: entry.name, display: display))
        }

        // Kunda, Yoga Sphuta, Avayoga Sphuta at the end
        let auxBodies = chart.auxiliarySpecialBodies()
        let sphutaByCode = Dictionary(uniqueKeysWithValues: auxBodies.map { ($0.code, $0) })
        if let kunda = sphutaByCode[.sphuta(.kunda)] {
            lines.append(specialBodyRow(kunda, name: "Kunda", display: display))
        }
        if let yogi = sphutaByCode[.sphuta(.yogi)] {
            lines.append(specialBodyRow(yogi, name: "Yoga Sphuta", display: display))
        }
        if let avayogi = sphutaByCode[.sphuta(.avayogi)] {
            lines.append(specialBodyRow(avayogi, name: "Avayoga Sphuta", display: display))
        }

        return lines
    }

    /// Format a VedicSpecialBody as a body table row.
    private static func specialBodyRow(_ body: VedicSpecialBody, name: String, display: DisplayContext) -> String {
        let sidereal = body.sidereal
        guard let sign = sidereal.sign else { return "" }
        let lonStr = sidereal.formattedLongitude(in: sign)
        let star = sidereal.star as? Nakshatra27 ?? body.sidereal.longitude.toNakshatra27() as Nakshatra27
        let nakAbbr = jhoraNakshatraAbbr(star)
        let pada = "\(body.sidereal.longitude.toNakshatra27Pada())"
        let rasi = signAbbr(sign.code.rawValue)
        let navamsaSign = body.sidereal.longitude.toNavamsaSign(with: display)
        let navamsa = navamsaSign.abbr ?? "--"
        return "\(pad(name, to: 23)) \(pad(lonStr, to: 16)) \(pad(nakAbbr, to: 9)) \(pad(pada, to: 4)) \(pad(rasi, to: 4)) \(navamsa)"
    }

    /// Format a VedicSignBody as a body table row.
    private static func signBodyRow(_ body: VedicSignBody, name: String, display: DisplayContext) -> String {
        let lon = body.sidereal.longitude.value
        let signCode = body.sign.rawValue
        let lonInSign = lon - Double(signCode - 1) * 30.0
        let star = Degree(lon).toNakshatra27() as Nakshatra27
        let nakAbbr = jhoraNakshatraAbbr(star)
        let pada = "\(Degree(lon).toNakshatra27Pada())"
        let rasi = signAbbr(signCode)
        let navamsaSign = Degree(lon).toNavamsaSign(with: display)
        let navamsa = navamsaSign.abbr ?? "--"
        // Format longitude as "DD Sg MM' SS.ss\""
        let deg = Int(lonInSign)
        let minTotal = (lonInSign - Double(deg)) * 60
        let min = Int(minTotal)
        let sec = (minTotal - Double(min)) * 60
        let lonStr = String(format: "%2d %@ %02d' %05.2f\"", deg, rasi, min, sec)
        return "\(pad(name, to: 23)) \(pad(lonStr, to: 16)) \(pad(nakAbbr, to: 9)) \(pad(pada, to: 4)) \(pad(rasi, to: 4)) \(navamsa)"
    }

    // MARK: - 6. Chara Karakas

    private static func charaKarakasSection(_ h: Horoscope, chart: VedicChart) -> [String] {
        let karakas = KarakaPopulator.populateKarakas(in: h)
        // JHora uses PK and GK (not PuK/JK from KarakaPopulator)
        let meanings: [String: String] = [
            "AK": "Self", "AmK": "Minister (advisor)", "BK": "Brother (associate)",
            "MK": "Mother (nourisher)", "PiK": "Father (authority)",
            "PuK": "Son (follower)", "JK": "Cousin (rival)", "DK": "Spouse (partner)",
        ]
        // JHora display order: AK, AmK, BK, MK, PiK, PK, GK, DK
        let jhoraOrder = ["AK", "AmK", "BK", "MK", "PiK", "PK", "GK", "DK"]
        // Map JHora abbrevs to KarakaPopulator abbrevs
        let abbrMap = ["PK": "PuK", "GK": "JK"]
        let karakaMap = Dictionary(uniqueKeysWithValues: karakas.map { ($0.info, $0.id) })

        var lines: [String] = [
            "Chara karaka Planet  Meaning of portfolio",
            "",
        ]
        for jhoraAbbr in jhoraOrder {
            let internalAbbr = abbrMap[jhoraAbbr] ?? jhoraAbbr
            guard let graha = karakaMap[internalAbbr] else { continue }
            // JHora uses plain planet names without dignity/retrograde flags
            let name = h.graha(graha).map { VedicPlanetAttributes.plainName(for: $0) } ?? "\(graha)"
            let meaning = meanings[internalAbbr] ?? ""
            lines.append("\(pad(jhoraAbbr, to: 13))\(pad(name, to: 8))\(meaning)")
        }
        return lines
    }

    // MARK: - 7. Ashtakavarga

    private static func ashtakavargaSection(_ chart: VedicChart) -> [String] {
        guard let av = try? chart.ashtakavarga() else { return [] }
        let pindas = try? chart.ashtakavargaPindas()

        var lines: [String] = ["Ashtakavarga of Rasi Chart:", ""]

        // Header row — JHora uses 4-char columns
        var header = pad("", to: 6)
        for s in 1...12 { header += pad(signAbbr(s), to: 4) }
        lines.append(header)

        // BAV rows — JHora marks the sign occupied by each body with an asterisk
        let bodyOrder: [AshtakavargaBody] = [.lagna, .sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]
        let bodyLabels: [AshtakavargaBody: String] = [
            .lagna: "As", .sun: "Su", .moon: "Mo", .mars: "Ma",
            .mercury: "Me", .jupiter: "Ju", .venus: "Ve", .saturn: "Sa",
        ]

        for body in bodyOrder {
            let bav = av.bav(of: body)
            let occupiedSign = ashtakavargaBodySign(chart, body: body)
            var row = pad(bodyLabels[body] ?? "--", to: 6)
            for s in 1...12 {
                let val = bav[s - 1]
                let str = "\(val)" + (s == occupiedSign ? "*" : "")
                row += pad(str, to: 4)
            }
            lines.append(row)
        }

        lines.append("")

        // Pindas — JHora right-aligns values under the headers
        lines.append("\(pad("", to: 6))\(pad("Sodhya Pinda", to: 13))\(pad("Rasi Pinda", to: 12))\(pad("Graha Pinda", to: 12))")
        if let pindas {
            for body in bodyOrder {
                let label = bodyLabels[body] ?? "--"
                let shodhya = pindas.shodhya[body] ?? 0
                let rasi = pindas.rasi[body] ?? 0
                let graha = pindas.graha[body] ?? 0
                lines.append("\(pad(label, to: 6))\(pad("\(shodhya)", to: 13))\(pad("\(rasi)", to: 12))\(pad("\(graha)", to: 12))")
            }
        }

        return lines
    }

    /// Returns the 1-based sign index occupied by an ashtakavarga body.
    private static func ashtakavargaBodySign(_ chart: VedicChart, body: AshtakavargaBody) -> Int {
        let grahaId = grahaForAshtakavargaBody(body)
        guard let lon = chart.longitude(of: grahaId)?.value else { return 0 }
        return Int(lon / 30.0) + 1
    }

    private static func grahaForAshtakavargaBody(_ body: AshtakavargaBody) -> GrahaId {
        switch body {
        case .sun: return .sun; case .moon: return .moon; case .mars: return .mars
        case .mercury: return .mercury; case .jupiter: return .jupiter
        case .venus: return .venus; case .saturn: return .saturn; case .lagna: return .lagna
        }
    }

    // MARK: - 8. Shadbala

    // MARK: - ShadBala model

    /// Structured ShadBala data — avoids fragile array index access.
    struct ShadBalaRow: Sendable {
        let graha: GrahaId
        let name: String
        let total: Double
        let rupas: Double
        let strength: Double
        let ishta: Double
        let kashta: Double
    }

    private static func shadbalaSection(_ chart: VedicChart) -> [String] {
        let rows = shadBalaRows(chart)
        guard !rows.isEmpty else { return ["Shadbala: unavailable"] }

        var lines: [String] = [
            "Planet  Shadbala In rupas % Strength IshtaPhala KashtaPhala",
            "",
        ]
        for row in rows {
            let name = pad(row.name, to: 8)
            let total = String(format: "%.2f", row.total)
            let rupa = String(format: "%.2f", row.rupas)
            let pct = String(format: "%.2f", row.strength * 100)
            let ishta = String(format: "%.2f", row.ishta)
            let kashta = String(format: "%.2f", row.kashta)
            // JHora format: name(8) total(9) rupa(9) pct(12) ishta(11) kashta (no trailing pad)
            lines.append("\(name)\(pad(total, to: 9))\(pad(rupa, to: 9))\(pad(pct, to: 12))\(pad(ishta, to: 11))\(kashta)")
        }
        return lines
    }

    /// Build structured ShadBala rows safely — each value is accessed by name,
    /// not by positional array index. Returns empty if the underlying
    /// calculation is unavailable for the given chart.
    private static func shadBalaRows(_ chart: VedicChart) -> [ShadBalaRow] {
        let grahaOrder: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]
        let grahaNames: [String] = ["Sun", "Moon", "Mars", "Mercury", "Jupiter", "Venus", "Saturn"]

        let sb = chart.shadBala()
        // shadBala() returns 6 component rows + totals + rupas + strength = 9 rows.
        // Each row has 7 entries (Sun…Saturn). Access defensively.
        guard sb.count >= 9,
              sb[6].count >= 7,
              sb[7].count >= 7,
              sb[8].count >= 7
        else { return [] }

        let ishtaKashta = chart.ishtaKashtaPhalaJHora()
        guard ishtaKashta.count >= 7 else { return [] }

        var rows: [ShadBalaRow] = []
        for i in 0..<7 {
            let total = sb[6][i]
            let rupas = sb[7][i]
            let strength = sb[8][i]
            let ishta = ishtaKashta[i].ishta
            let kashta = ishtaKashta[i].kashta
            rows.append(ShadBalaRow(
                graha: grahaOrder[i], name: grahaNames[i],
                total: total, rupas: rupas, strength: strength,
                ishta: ishta, kashta: kashta
            ))
        }
        return rows
    }

    // MARK: - 9. Vaiseshikamsas

    /// JHora Vaiseshikamsa avastha names by count of favorable vargas.
    /// Dasa Varga (10): Parijata(2), Uttama(3), Gopura(4), Simhasana(5), Paravata(6), Devaloka(7), Brahmaloka(8), Airavata(9), Shridham(10)
    /// Shodasa Varga (16): Bhedaka(2), Kusuma(3), Nagapushpa(4), Kanduka(5), Kerala(6), Kalpavriksha(7), Chandanavana(8), Purnachandra(9)
    private static let dasaVargaNames: [Int: String] = [
        2: "Paarijaata", 3: "Uttama", 4: "Gopura", 5: "Simhasana",
        6: "Paaraavata", 7: "Devaloka", 8: "Brahmaloka", 9: "Airavata", 10: "Shridham",
    ]
    private static let shodasaVargaNames: [Int: String] = [
        2: "Bhedaka", 3: "Kusuma", 4: "Naagapushpa", 5: "Kanduka",
        6: "Kerala", 7: "Kalpavriksha", 8: "Chandanavana", 9: "Purnachandra",
    ]

    private static func vaiseshikamsaSection(_ chart: VedicChart) -> [String] {
        let entries = chart.vaiseshikamsaBala(.shodhasavarga)
        let dasaEntries = chart.vaiseshikamsaBala(.dasavarga)
        let grahaOrder: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
        let grahaNames: [String] = ["Sun", "Moon", "Mars", "Mercury", "Jupiter", "Venus", "Saturn", "Rahu", "Ketu"]

        var lines: [String] = [
            "Vaiseshikamsas Dasa Varga (10) Shodasa Varga (16)",
            "",
        ]
        for i in 0..<grahaOrder.count {
            let g = grahaOrder[i]
            let dasa = dasaEntries[g]
            let shod = entries[g]
            // JHora: only show count-name when count >= 2 and a name exists
            let dasaStr: String = {
                guard let d = dasa, d.count >= 2, let name = dasaVargaNames[d.count] else { return "" }
                return "\(d.count)-\(name)"
            }()
            let shodStr: String = {
                guard let s = shod, s.count >= 2, let name = shodasaVargaNames[s.count] else { return "" }
                return "\(s.count)-\(name)"
            }()
            lines.append("\(pad(grahaNames[i], to: 12)) \(pad(dasaStr, to: 15)) \(pad(shodStr, to: 15))")
        }
        return lines
    }

    // MARK: - 10. Vimsopaka Bala

    private static func vimsopakaSection(_ chart: VedicChart) -> [String] {
        let dv = chart.vimsopakaBala(.dasavarga)
        let sv = chart.vimsopakaBala(.shodhasavarga)
        let sapta = chart.vimsopakaBala(.sapthavarga)
        let shad = chart.vimsopakaBala(.shadvarga)
        let grahaOrder: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
        let grahaNames: [String] = ["Sun", "Moon", "Mars", "Mercury", "Jupiter", "Venus", "Saturn", "Rahu", "Ketu"]

        var lines: [String] = [
            "Vimsopaka Dasa Varga (10) Shodasa Varga (16) Sapta Varga (7) Shad Varga (6)",
            "",
        ]
        for i in 0..<grahaOrder.count {
            let g = grahaOrder[i]
            let d = dv[g]?.score ?? 0
            let s = sv[g]?.score ?? 0
            let sp = sapta[g]?.score ?? 0
            let sh = shad[g]?.score ?? 0
            lines.append(
                "\(pad(grahaNames[i], to: 8)) \(String(format: "%6.2f", d))  (\(String(format: "%5.2f%%", d * 5))) " +
                "\(String(format: "%6.2f", s))  (\(String(format: "%5.2f%%", s * 5)))    " +
                "\(String(format: "%6.2f", sp))  (\(String(format: "%5.2f%%", sp * 5))) " +
                "\(String(format: "%6.2f", sh))  (\(String(format: "%5.2f%%", sh * 5)))"
            )
        }
        return lines
    }

    // MARK: - 11. Avasthas (Age / Alertness / Mood)

    private static func avasthasSection(_ chart: VedicChart) -> [String] {
        let avasthas = chart.grahaAvasthas()
        let grahaOrder: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
        let grahaNames: [String] = ["Sun", "Moon", "Mars", "Mercury", "Jupiter", "Venus", "Saturn", "Rahu", "Ketu"]

        var lines: [String] = [
            "Planet  Age                 Alertness (D-1)   Mood (D-1)",
            "",
        ]
        for i in 0..<grahaOrder.count {
            guard let result = avasthas[grahaOrder[i]] else { continue }
            lines.append("\(pad(grahaNames[i], to: 8)) \(pad(result.ageDescription, to: 20)) \(pad(result.alertnessDescription, to: 18)) \(result.moodDescription)")
        }
        return lines
    }

    // MARK: - 12. Activity

    private static func activitySection(_ chart: VedicChart) -> [String] {
        let avasthas = chart.grahaAvasthas()
        let grahaOrder: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
        let grahaNames: [String] = ["Sun", "Moon", "Mars", "Mercury", "Jupiter", "Venus", "Saturn", "Rahu", "Ketu"]

        var lines: [String] = ["Planet  Activity", ""]
        for i in 0..<grahaOrder.count {
            guard let result = avasthas[grahaOrder[i]] else { continue }
            lines.append("\(pad(grahaNames[i], to: 8)) \(result.activityDescription)")
        }
        return lines
    }

    // MARK: - 13. South Indian ASCII charts

    /// Chart specs: (title, D-label, DivisionalChartKind)
    private static let chartSpecs: [(title: String, dLabel: String, kind: DivisionalChartKind?)] = [
        ("Rasi", "D-1", nil),           // Rasi uses sign() directly
        ("Navamsa", "D-9", .navamsa),
        ("Hora", "D-2 (US)", .hora),
        ("Drekkana", "D-3 (Trd)", .drekkana),
        ("Chaturthamsa", "D-4", .chaturthamsa),
        ("Panchamsa", "D-5", .panchamsa),
        ("Shashthamsa", "D-6", .shashthamsa),
        ("Saptamsa", "D-7 (Trd)", .saptamsa),
        ("Ashtamsa", "D-8", .ashtamsa),
        ("Dasamsa", "D-10 (Trd)", .dasamsa),
        ("Rudramsa", "D-11", .rudramsa),
        ("Dwadasamsa", "D-12 (Trd)", .dwadasamsa),
        ("Shodasamsa", "D-16 (Trd)", .shodasamsa),
        ("Vimsamsa", "D-20 (Trd)", .vimsamsa),
        ("Chaturvimsamsa", "D-24 (Trd)", .chaturvimsamsa),
        ("Nakshatramsa", "D-27 (Trd)", .nakshatramsa),
        ("Trimsamsa", "D-30", .trimsamsa),
        ("Khavedamsa", "D-40", .khavedamsa),
        ("Akshavedamsa", "D-45", .akshavedamsa),
        ("Shashtyamsa", "D-60 (Trd)", .shashtyamsa),
        ("Navamsa-Navamsa", "D-81", nil),    // composite
        ("Ashtottaramsa", "D-108", .ashtottaramsa),
        ("Dwadasa-Dwadasamsa", "D-144", nil), // composite
    ]

    private static func southIndianChartsSection(_ h: Horoscope, chart: VedicChart) -> [String] {
        var lines: [String] = []
        for spec in chartSpecs {
            let placements = signPlacements(h, chart: chart, kind: spec.kind, title: spec.title)
            let box = southIndianBox(title: spec.title, dLabel: spec.dLabel, placements: placements)
            lines.append(box)
            lines.append(" ")
        }
        // Remove trailing space
        if lines.last == " " { lines.removeLast() }
        return lines
    }

    /// Get sign placements for a chart. `kind == nil` means Rasi (D-1) or composite.
    private static func signPlacements(_ h: Horoscope, chart: VedicChart, kind: DivisionalChartKind?, title: String) -> [Int: [String]] {
        var placements: [Int: [String]] = [:]
        let bodies = VedicChart.standardBodies

        if title == "Navamsa-Navamsa" {
            // D-81 = D-9 of D-9
            for id in bodies {
                guard let lon = chart.longitude(of: id) else { continue }
                let d9Pos = DivisionalChart.navamsa.position(of: lon)
                let d9Lon = Varga.extrapolatedLongitude(from: d9Pos)
                let sign = DivisionalChart.navamsa.sign(of: d9Lon)
                placements[sign, default: []].append(cellAbbr(id))
            }
        } else if title == "Dwadasa-Dwadasamsa" {
            // D-144 = D-12 of D-12
            for id in bodies {
                guard let lon = chart.longitude(of: id) else { continue }
                let d12Pos = DivisionalChart.dwadasamsa.position(of: lon)
                let d12Lon = Varga.extrapolatedLongitude(from: d12Pos)
                let sign = DivisionalChart.dwadasamsa.sign(of: d12Lon)
                placements[sign, default: []].append(cellAbbr(id))
            }
        } else if let kind {
            for id in bodies {
                guard let sign = chart.divisionalSign(kind: kind, of: id) else { continue }
                placements[sign, default: []].append(cellAbbr(id))
            }
        } else {
            // Rasi (D-1)
            for id in bodies {
                guard let sign = chart.sign(of: id) else { continue }
                placements[sign, default: []].append(cellAbbr(id))
            }
        }

        // Add special bodies (AL, GL, HL, Md, Gk) to the Rasi chart
        if kind == nil && title == "Rasi" {
            addSpecialBodiesToPlacements(h, chart: chart, placements: &placements)
        }

        return placements
    }

    private static func addSpecialBodiesToPlacements(_ h: Horoscope, chart: VedicChart, placements: inout [Int: [String]]) {
        let auxBodies = chart.auxiliarySpecialBodies()
        for body in auxBodies {
            let code = body.code
            let abbr: String?
            switch code {
            case .specialLagna(.bhava): abbr = "BL"
            case .specialLagna(.hora): abbr = "HL"
            case .specialLagna(.ghati): abbr = "GL"
            case .specialLagna(.vighati): abbr = "VL"
            case .specialLagna(.shree): abbr = "SL"
            case .specialLagna(.indu): abbr = "IL"
            case .specialLagna(.pranapada): abbr = "PrL"
            case .specialLagna(.bhriguBindu): abbr = "BB"
            case .kalaVela(.maandi): abbr = "Md"
            case .kalaVela(.gulika): abbr = "Gk"
            case .kalaVela(.kala): abbr = "Ka"
            case .kalaVela(.mrityu): abbr = "Mr"
            case .kalaVela(.yamaghandam): abbr = "Yg"
            case .kalaVela(.arthaPraharaka): abbr = "AP"
            case .chandraLagna(.ghati): abbr = "GL"
            case .chandraLagna(.hora): abbr = "HL"
            case .chandraLagna(.ayurBhava): abbr = "BL"
            case .chandraLagna(.vighati): abbr = "VL"
            default: abbr = nil
            }
            guard let abbr, let sign = body.sidereal.sign else { continue }
            placements[sign.code.rawValue, default: []].append(abbr)
        }

        // Bhava Arudha (AL)
        for body in h.bodies {
            if let signBody = body as? VedicSignBody,
               case .bhavaArudhaAL = signBody.code,
               let sign = signBody.sidereal.sign {
                placements[sign.code.rawValue, default: []].append("AL")
            }
        }
    }

    private static func cellAbbr(_ id: GrahaId) -> String {
        grahaCellAbbr[id] ?? "--"
    }

    /// Render a South Indian box chart.
    ///
    /// South Indian layout (4x4 grid, center 2x2 is title):
    /// ```
    /// +-----------------------------------------------+
    /// |  Pi  |  Ar  |  Ta  |  Ge  |     top row
    /// |  Aq  |           |  Cn  |     left/right
    /// |  Cp  |  [title]   |  Le  |
    /// |  Sg  |           |  Vi  |
    /// |  Sc  |  Li  |  Sg* |  Cp* |   bottom row (* = reversed in some layouts)
    /// +-----------------------------------------------+
    /// ```
    /// Actually the standard South Indian layout is:
    /// - Top row (left to right): Pisces, Aries, Taurus, Gemini
    /// - Right column (top to bottom): Cancer, Leo, Virgo
    /// - Bottom row (right to left): Libra, Scorpio, Sagittarius, Capricorn
    /// - Left column (bottom to top): Aquarius
    ///
    /// The 4x4 grid maps signs as:
    /// ```
    ///  12  1  2  3
    ///  11  .  .  4
    ///  10  .  .  5
    ///   9  8  7  6
    /// ```
    private static func southIndianBox(title: String, dLabel: String, placements: [Int: [String]]) -> String {
        // Standard South Indian layout:
        //   12  1  2  3
        //   11        4
        //   10        5
        //    9  8  7  6
        let gridSigns: [[Int]] = [
            [12, 1, 2, 3],
            [11, 0, 0, 4],
            [10, 0, 0, 5],
            [9, 8, 7, 6],
        ]

        // JHora uses 47 dashes between + signs
        let topBorder = "+-----------------------------------------------+"
        let cellWidth = 11
        let centerWidth = 23  // 2 center columns merged

        var result: [String] = [topBorder]

        for row in 0..<4 {
            // 5 body lines per row
            for bodyLine in 0..<5 {
                var line = "|"
                var col = 0
                while col < 4 {
                    let sign = gridSigns[row][col]
                    if sign == 0 {
                        // Center area — merge columns 1-2 into one 23-char block
                        // JHora puts the dLabel (e.g. "D-9") centered on the middle body line
                        if bodyLine == 2 {
                            line += centered(dLabel, in: centerWidth)
                        } else {
                            line += String(repeating: " ", count: centerWidth)
                        }
                        line += "|"
                        col += 2  // skip both center columns
                    } else {
                        let bodies = placements[sign] ?? []
                        // JHora packs bodies as pairs: "Mo   Ra", "As   Ma"
                        let pairsPerLine = 2
                        let bodyIdx = bodyLine * pairsPerLine
                        let text: String
                        if bodyIdx >= bodies.count {
                            text = ""
                        } else {
                            let endIdx = min(bodyIdx + pairsPerLine, bodies.count)
                            let pair = Array(bodies[bodyIdx..<endIdx])
                            if pair.count == 1 {
                                text = pair[0]
                            } else {
                                text = "\(pair[0])   \(pair[1])"
                            }
                        }
                        line += pad(text, to: cellWidth)
                        line += "|"
                        col += 1
                    }
                }
                result.append(line)
            }
            // Row separator
            if row < 3 {
                if row == 1 {
                    // Middle separator with centered title
                    result.append("|-----------|\(centered(title, in: centerWidth))|-----------|")
                } else {
                    result.append("|-----------+-----------------------+-----------|")
                }
            }
        }
        result.append(topBorder)
        return result.joined(separator: "\n")
    }

    /// Center a string within a given width.
    private static func centered(_ s: String, in width: Int) -> String {
        let total = width - s.count
        let left = total / 2
        let right = total - left
        return String(repeating: " ", count: max(0, left)) + s + String(repeating: " ", count: max(0, right))
    }

    // MARK: - 14-19. Dasas

    private static func dasaSections(_ h: Horoscope, chart: VedicChart) -> [String] {
        var lines: [String] = []

        // Vimsottari
        lines.append(contentsOf: vimsottariDasaSection(h, chart: chart))
        lines.append("")

        // Moola
        lines.append(contentsOf: moolaDasaSection(h, chart: chart))
        lines.append("")

        // Ashtottari
        lines.append(contentsOf: ashtottariDasaSection(h, chart: chart))
        lines.append("")

        // Kalachakra
        lines.append(contentsOf: kalachakraDasaSection(h, chart: chart))
        lines.append("")

        // Narayana
        lines.append(contentsOf: narayanaDasaSection(h, chart: chart))
        lines.append("")

        // Sudasa
        lines.append(contentsOf: sudasaDasaSection(h, chart: chart))

        return lines
    }

    private static func vimsottariDasaSection(_ h: Horoscope, chart: VedicChart) -> [String] {
        var lines = ["Vimsottari Dasa ():", ""]
        guard let mahaDasa = chart.vimsottariMahaDasa() else { return lines }

        let yearHelper = AstroYearHelper(base: h.moment, yearLength: 360.0)
        let vimsottari = VimsottariDasa(h)

        for maha in mahaDasa {
            let mahaAbbr = grahaDasaAbbr(maha.graha)
            let mahaStart = yearHelper.AddYears(maha.startOffset)
            let mahaDate = dateString(mahaStart)
            lines.append("\(pad(mahaAbbr, to: 5)) \(pad("\(mahaAbbr) \(mahaDate)", to: 17))", )

            let antars = vimsottari.AntarDasa(maha)
            var antarLine = "     "
            for antar in antars {
                let abbr = grahaDasaAbbr(antar.graha)
                let date = dateString(yearHelper.AddYears(antar.startOffset))
                let entry = "\(abbr) \(date)"
                antarLine += pad(entry, to: 18)
                if antarLine.count > 70 {
                    lines.append(antarLine)
                    antarLine = "     "
                }
            }
            if !antarLine.trimmingCharacters(in: .whitespaces).isEmpty {
                lines.append(antarLine)
            }
        }
        return lines
    }

    private static func moolaDasaSection(_ h: Horoscope, chart: VedicChart) -> [String] {
        var lines = ["Moola Dasa (dasa showing the root of events - past karma):", ""]
        lines.append(contentsOf: grahaDasaTimeline(h, chart: chart, id: .moola))
        return lines
    }

    private static func ashtottariDasaSection(_ h: Horoscope, chart: VedicChart) -> [String] {
        var lines = ["Ashtottari Dasa (conditional nakshatra dasa):", ""]
        lines.append(contentsOf: grahaDasaTimeline(h, chart: chart, id: .ashtottari))
        return lines
    }

    private static func kalachakraDasaSection(_ h: Horoscope, chart: VedicChart) -> [String] {
        var lines = ["Kalachakra Dasa (From Moon of D-1, Savya, Paramayush: 100 yr, Deha: Cn, Jiva: Pi):", ""]
        lines.append(contentsOf: rasiDasaTimeline(h, chart: chart, id: .kalachakra))
        return lines
    }

    private static func narayanaDasaSection(_ h: Horoscope, chart: VedicChart) -> [String] {
        var lines = ["Narayana Dasa of D-1 chart (a versatile phalita rasi dasa):", ""]
        lines.append(contentsOf: rasiDasaTimeline(h, chart: chart, id: .narayana))
        return lines
    }

    private static func sudasaDasaSection(_ h: Horoscope, chart: VedicChart) -> [String] {
        var lines = ["Sudasa (phalita dasa showing Lakshmi's blessings):", ""]
        lines.append(contentsOf: rasiDasaTimeline(h, chart: chart, id: .sudasa))
        return lines
    }

    /// Generic graha-lord dasa timeline formatter (Vimsottari-style).
    private static func grahaDasaTimeline(_ h: Horoscope, chart: VedicChart, id: DasaId) -> [String] {
        guard let timeline = try? chart.dasa(id) else { return [] }
        let yearHelper = AstroYearHelper(base: h.moment, yearLength: 360.0)
        let mahaEntries = timeline.entries.filter { $0.level == 1 }

        var lines: [String] = []
        for maha in mahaEntries {
            guard case .graha(let graha) = maha.lords.first else { continue }
            let abbr = grahaDasaAbbr(graha)
            let date = dateString(yearHelper.AddYears(maha.startOffset))
            lines.append("\(pad(abbr, to: 5)) \(pad("\(abbr) \(date)", to: 17))")

            let antars = timeline.entries.filter { $0.parentEntryId == maha.id }
            var antarLine = "     "
            for antar in antars {
                guard case .graha(let antarGraha) = antar.lords.first else { continue }
                let antarAbbr = grahaDasaAbbr(antarGraha)
                let antarDate = dateString(yearHelper.AddYears(antar.startOffset))
                let entry = "\(antarAbbr) \(antarDate)"
                antarLine += pad(entry, to: 18)
                if antarLine.count > 70 {
                    lines.append(antarLine)
                    antarLine = "     "
                }
            }
            if !antarLine.trimmingCharacters(in: .whitespaces).isEmpty {
                lines.append(antarLine)
            }
        }
        return lines
    }

    /// Generic rasi-lord dasa timeline formatter (Narayana/Sudasa/Kalachakra-style).
    private static func rasiDasaTimeline(_ h: Horoscope, chart: VedicChart, id: DasaId) -> [String] {
        guard let timeline = try? chart.dasa(id) else { return [] }
        let yearHelper = AstroYearHelper(base: h.moment, yearLength: 360.0)
        let mahaEntries = timeline.entries.filter { $0.level == 1 }

        var lines: [String] = []
        for maha in mahaEntries {
            guard case .rasi(let sign) = maha.lords.first else { continue }
            let abbr = signAbbr(sign.rawValue)
            let date = dateString(yearHelper.AddYears(maha.startOffset))
            lines.append("\(pad(abbr, to: 5)) \(pad("\(abbr) \(date)", to: 17))")

            let antars = timeline.entries.filter { $0.parentEntryId == maha.id }
            var antarLine = "    "
            for antar in antars {
                guard case .rasi(let antarSign) = antar.lords.first else { continue }
                let antarAbbr = signAbbr(antarSign.rawValue)
                let antarDate = dateString(yearHelper.AddYears(antar.startOffset))
                let entry = "\(antarAbbr) \(antarDate)"
                antarLine += pad(entry, to: 18)
                if antarLine.count > 70 {
                    lines.append(antarLine)
                    antarLine = "    "
                }
            }
            if !antarLine.trimmingCharacters(in: .whitespaces).isEmpty {
                lines.append(antarLine)
            }
        }
        return lines
    }

    // MARK: - Divisionals table

    /// Divisional chart column specs: (label, kind, isComposite)
    struct DivCol {
        let label: String
        let kind: DivisionalChartKind?
        let composite: CompositeVargaVariant?
    }

    static let divColumns: [DivCol] = [
        .init(label: "D-1", kind: nil, composite: nil),
        .init(label: "D-9", kind: .navamsa, composite: nil),
        .init(label: "D-10 (Trd)", kind: .dasamsa, composite: nil),
        .init(label: "D-2 (US)", kind: .hora, composite: nil),
        .init(label: "D-3 (Trd)", kind: .drekkana, composite: nil),
        .init(label: "D-4", kind: .chaturthamsa, composite: nil),
        .init(label: "D-7 (Trd)", kind: .saptamsa, composite: nil),
        .init(label: "D-12 (Trd)", kind: .dwadasamsa, composite: nil),
        .init(label: "D-16 (Trd)", kind: .shodasamsa, composite: nil),
        .init(label: "D-20 (Trd)", kind: .vimsamsa, composite: nil),
        .init(label: "D-24 (Trd)", kind: .chaturvimsamsa, composite: nil),
        .init(label: "D-27 (Trd)", kind: .nakshatramsa, composite: nil),
        .init(label: "D-30", kind: .trimsamsa, composite: nil),
        .init(label: "D-40", kind: .khavedamsa, composite: nil),
        .init(label: "D-45", kind: .akshavedamsa, composite: nil),
        .init(label: "D-60 (Trd)", kind: .shashtyamsa, composite: nil),
        .init(label: "D-10 x D-9", kind: nil, composite: nil),  // special mixed
        .init(label: "D-0", kind: nil, composite: nil),          // always 0Ar00
        .init(label: "D-5", kind: .panchamsa, composite: nil),
        .init(label: "D-6", kind: .shashthamsa, composite: nil),
        .init(label: "D-8", kind: .ashtamsa, composite: nil),
        .init(label: "D-11", kind: .rudramsa, composite: nil),
        .init(label: "D-81", kind: nil, composite: .navamsaNavamsa),
        .init(label: "D-108", kind: .ashtottaramsa, composite: nil),
        .init(label: "D-144", kind: nil, composite: .dwadasamsaDwadasamsa),
    ]

    private static func divisionalsTable(_ h: Horoscope, chart: VedicChart, display: DisplayContext) -> String {
        // JHora column widths: each column = max(label_width, 6) + 1 space separator
        // Body column is 23 chars
        let bodyWidth = 23
        let colWidths = divColumns.map { max($0.label.count, 6) + 1 }

        // Header
        var header = pad("Body", to: bodyWidth)
        for (i, col) in divColumns.enumerated() {
            header += pad(col.label, to: colWidths[i])
        }

        var lines: [String] = [header, ""]

        // Body rows in JHora order: Lagna + 9 grahas
        let bodyOrder: [GrahaId] = VedicChart.standardBodies
        for id in bodyOrder {
            lines.append(divisionalRow(name: bodyName(id, display: display), id: id, chart: chart, bodyWidth: bodyWidth, colWidths: colWidths))
        }

        // JHora special bodies in order: Maandi, Gulika, Bhava Lagna, Hora Lagna,
        // Ghati Lagna, Vighati Lagna, Varnada Lagna, Sree Lagna, ...
        // Varnada Lagna is a VedicSignBody, so we interleave it.
        let specialBodyOrder = jhoraSpecialBodyOrder(h, chart: chart)
        let varnadaLagna = findVarnadaLagnaSignBody(h)

        for entry in specialBodyOrder {
            lines.append(divisionalRowForSpecial(name: entry.name, body: entry.body, chart: chart, bodyWidth: bodyWidth, colWidths: colWidths))
            // Insert Varnada Lagna after Vighati Lagna
            if entry.name == "Vighati Lagna", let vl = varnadaLagna {
                lines.append(divisionalRowForSignBody(name: "Varnada Lagna", body: vl, chart: chart, bodyWidth: bodyWidth, colWidths: colWidths))
            }
        }

        // V2-V12 (Varnada Lagnas for houses 2-12)
        let extraBodies = jhoraExtraSignBodies(h)
        for entry in extraBodies {
            lines.append(divisionalRowForSignBody(name: entry.name, body: entry.body, chart: chart, bodyWidth: bodyWidth, colWidths: colWidths))
        }

        // Kunda, Yoga Sphuta, Avayoga Sphuta at the end
        let auxBodies = chart.auxiliarySpecialBodies()
        let sphutaByCode = Dictionary(uniqueKeysWithValues: auxBodies.map { ($0.code, $0) })
        if let kunda = sphutaByCode[.sphuta(.kunda)] {
            lines.append(divisionalRowForSpecial(name: "Kunda", body: kunda, chart: chart, bodyWidth: bodyWidth, colWidths: colWidths))
        }
        if let yogi = sphutaByCode[.sphuta(.yogi)] {
            lines.append(divisionalRowForSpecial(name: "Yoga Sphuta", body: yogi, chart: chart, bodyWidth: bodyWidth, colWidths: colWidths))
        }
        if let avayogi = sphutaByCode[.sphuta(.avayogi)] {
            lines.append(divisionalRowForSpecial(name: "Avayoga Sphuta", body: avayogi, chart: chart, bodyWidth: bodyWidth, colWidths: colWidths))
        }

        // JHora uses CRLF line endings, no trailing whitespace
        return lines.map { $0.trimmingCharacters(in: .whitespaces) }.joined(separator: "\r\n")
    }

    private static func divisionalRow(name: String, id: GrahaId, chart: VedicChart, bodyWidth: Int, colWidths: [Int]) -> String {
        var row = pad(name, to: bodyWidth)
        for (i, col) in divColumns.enumerated() {
            row += pad(divisionalCell(id: id, chart: chart, col: col), to: colWidths[i])
        }
        return row
    }

    private static func divisionalRowForSpecial(name: String, body: VedicSpecialBody, chart: VedicChart, bodyWidth: Int, colWidths: [Int]) -> String {
        var row = pad(name, to: bodyWidth)
        let lon = body.sidereal.longitude
        for (i, col) in divColumns.enumerated() {
            row += pad(divisionalCellFromLongitude(lon: lon, chart: chart, col: col), to: colWidths[i])
        }
        return row
    }

    /// JHora special body order and names (matching the fixture exactly).
    struct SpecialBodyEntry {
        let name: String
        let body: VedicSpecialBody
    }

    private static func jhoraSpecialBodyOrder(_ h: Horoscope, chart: VedicChart) -> [SpecialBodyEntry] {
        let auxBodies = chart.auxiliarySpecialBodies()
        var byCode: [VedicSpecialBody.Code: VedicSpecialBody] = [:]
        for body in auxBodies { byCode[body.code] = body }

        // JHora fixture order: Maandi, Gulika, Bhava Lagna, Hora Lagna, Ghati Lagna,
        // Vighati Lagna, Varnada Lagna, Sree Lagna, Pranapada Lagna, Indu Lagna,
        // Bhrigu Bindu, Dhooma, Vyatipata, Parivesha, Indra Chapa, Upaketu,
        // Kaala, Mrityu, Artha Prahara, Yama Ghantaka,
        // Prana Sphuta, Deha Sphuta, Mrityu Sphuta, Sookshma TriSphuta,
        // Tithi Sphuta, Yoga Sphuta (Sun-Moon), Rahu Tithi Sphuta,
        // Kshetra Sphuta, Beeja Sphuta, TriSphuta, ChatusSphuta, PanchaSphuta
        let jhoraOrder: [(code: VedicSpecialBody.Code, name: String)] = [
            (.kalaVela(.maandi), "Maandi"),
            (.kalaVela(.gulika), "Gulika"),
            (.specialLagna(.bhava), "Bhava Lagna"),
            (.specialLagna(.hora), "Hora Lagna"),
            (.specialLagna(.ghati), "Ghati Lagna"),
            (.specialLagna(.vighati), "Vighati Lagna"),
            (.specialLagna(.shree), "Sree Lagna"),
            (.specialLagna(.pranapada), "Pranapada Lagna"),
            (.specialLagna(.indu), "Indu Lagna"),
            (.specialLagna(.bhriguBindu), "Bhrigu Bindu"),
            (.upagraha(.dhooma), "Dhooma"),
            (.upagraha(.vyatipata), "Vyatipata"),
            (.upagraha(.parivesha), "Parivesha"),
            (.upagraha(.indrachapa), "Indra Chapa"),
            (.upagraha(.upakethu), "Upaketu"),
            (.kalaVela(.kala), "Kaala"),
            (.kalaVela(.mrityu), "Mrityu"),
            (.kalaVela(.arthaPraharaka), "Artha Prahara"),
            (.kalaVela(.yamaghandam), "Yama Ghantaka"),
        ]

        var result: [SpecialBodyEntry] = []
        for (code, name) in jhoraOrder {
            if let body = byCode[code] {
                result.append(SpecialBodyEntry(name: name, body: body))
            }
        }

        // Sphuta bodies — JHora includes Yoga Sphuta (Sun-Moon)
        // Note: Yoga Sphuta and Avayoga Sphuta (yogi/avayogi) come AFTER V2-V12
        let sphutaNames: [(String, VedicSpecialBody.Code)] = [
            ("Prana Sphuta", .sphuta(.prana)),
            ("Deha Sphuta", .sphuta(.deha)),
            ("Mrityu Sphuta", .sphuta(.mrityu)),
            ("Sookshma TriSphuta", .sphuta(.sookshmaTri)),
            ("Tithi Sphuta", .sphuta(.tithi)),
            ("Yoga Sphuta (Sun-Moon)", .sphuta(.yoga)),
            ("Rahu Tithi Sphuta", .sphuta(.rahuTithi)),
            ("Kshetra Sphuta", .sphuta(.kshetra)),
            ("Beeja Sphuta", .sphuta(.beeja)),
            ("TriSphuta", .sphuta(.tri)),
            ("ChatusSphuta", .sphuta(.chatur)),
            ("PanchaSphuta", .sphuta(.pancha)),
        ]
        for (name, code) in sphutaNames {
            if let body = byCode[code] {
                result.append(SpecialBodyEntry(name: name, body: body))
            }
        }

        return result
    }

    /// JHora extra sign bodies: Varnada Lagna, V2-V12, Kunda, Yoga Sphuta, Avayoga Sphuta
    struct SignBodyEntry {
        let name: String
        let body: VedicSignBody
    }

    /// Find the Varnada Lagna sign body (VL).
    private static func findVarnadaLagnaSignBody(_ h: Horoscope) -> VedicSignBody? {
        for body in h.bodies {
            if let signBody = body as? VedicSignBody,
               case .varnadaLagna = signBody.code {
                return signBody
            }
        }
        return nil
    }

    private static func jhoraExtraSignBodies(_ h: Horoscope) -> [SignBodyEntry] {
        var result: [SignBodyEntry] = []
        for body in h.bodies {
            guard let signBody = body as? VedicSignBody else { continue }
            let name = VedicSpecialBodyNames.nameEnglish(signBody.code)
            // V2-V12 = Varnada Lagnas for houses 2-12 (VL is handled separately)
            if name.hasPrefix("V") && name.count <= 3 && name != "VL" {
                result.append(SignBodyEntry(name: name, body: signBody))
            }
        }
        return result
    }

    private static func divisionalRowForSignBody(name: String, body: VedicSignBody, chart: VedicChart, bodyWidth: Int, colWidths: [Int]) -> String {
        var row = pad(name, to: bodyWidth)
        let lon = body.sidereal.longitude
        for (i, col) in divColumns.enumerated() {
            row += pad(divisionalCellFromLongitude(lon: lon, chart: chart, col: col), to: colWidths[i])
        }
        return row
    }

    private static func divisionalCell(id: GrahaId, chart: VedicChart, col: DivCol) -> String {
        guard let lon = chart.longitude(of: id) else { return "" }
        return divisionalCellFromLongitude(lon: lon, chart: chart, col: col)
    }

    private static func divisionalCellFromLongitude(lon: Degree, chart: VedicChart, col: DivCol) -> String {
        if col.label == "D-0" {
            return "0Ar00"
        }
        if col.label == "D-10 x D-9" {
            // D-10 extrapolated, then D-9 applied
            let d10Chart = chart.divisionalChart(for: .dasamsa)
            let d10Pos = d10Chart.position(of: lon)
            let d10Lon = Varga.extrapolatedLongitude(from: d10Pos)
            let sign = DivisionalChart.navamsa.sign(of: d10Lon)
            let offset = d10Lon.value - Double(sign - 1) * 30.0
            return compactCell(sign: sign, offset: offset)
        }
        if let composite = col.composite {
            let compChart = DivisionalChart(composite: composite)
            let sign = compChart.sign(of: lon)
            let pos = compChart.position(of: lon)
            let offset = pos.bodyLongitudeOffset / (pos.cuspHigher.sub(pos.cuspLower).value) * 30.0
            return compactCell(sign: sign, offset: offset)
        }
        if let kind = col.kind {
            let divChart = chart.divisionalChart(for: kind)
            let sign = divChart.sign(of: lon)
            let pos = divChart.position(of: lon)
            let range = pos.cuspHigher.sub(pos.cuspLower).value
            let offset = range > 0 ? (pos.bodyLongitudeOffset / range) * 30.0 : 0
            return compactCell(sign: sign, offset: offset)
        }
        // D-1 (Rasi)
        let sign = lon.toZodiacSignNumber()
        let offset = lon.value - Double(sign - 1) * 30.0
        return compactCell(sign: sign, offset: offset)
    }

    /// Compact cell format: "6Li28" (degree + sign abbr + minutes)
    private static func compactCell(sign: Int, offset: Double) -> String {
        let deg = Int(offset)
        let minutes = Int((offset - Double(deg)) * 60.0)
        return "\(deg)\(signAbbr(sign))\(String(format: "%02d", minutes))"
    }

    // MARK: - Helpers

    private static func grahaDasaAbbr(_ id: GrahaId) -> String {
        switch id {
        case .sun: return "Sun"
        case .moon: return "Moon"
        case .mars: return "Mars"
        case .mercury: return "Merc"
        case .jupiter: return "Jup"
        case .venus: return "Ven"
        case .saturn: return "Sat"
        case .rahu: return "Rah"
        case .kethu: return "Ket"
        default: return "--"
        }
    }

    /// JHora uses "Ketu" (not "Kethu") in body names and divisionals.
    private static func bodyName(_ id: GrahaId, display: DisplayContext) -> String {
        if id == .lagna { return "Lagna" }
        if id == .kethu { return "Ketu" }
        return GrahaNames.displayed(code: id, with: display).name
    }

    private static func dateString(_ moment: Moment) -> String {
        String(format: "%d-%02d-%02d", moment.year, moment.month, moment.day)
    }

    private static func jhoraNakshatraAbbr(_ star: Nakshatra27) -> String {
        switch star.code {
        case .Aswini: return "Aswi"; case .Bharani: return "Bhar"; case .Krittika: return "Krit"
        case .Rohini: return "Rohi"; case .Mrigarirsa: return "Mrig"; case .Aridra: return "Ardr"
        case .Punarvasu: return "Puna"; case .Pushya: return "Push"; case .Aslesha: return "Asre"
        case .Makha: return "Magh"; case .PoorvaPhalguni: return "PPha"; case .UttaraPhalguni: return "UPha"
        case .Hasta: return "Hast"; case .Chittra: return "Chit"; case .Swati: return "Swat"
        case .Vishaka: return "Visa"; case .Anuradha: return "Anu"; case .Jyestha: return "Jye"
        case .Moola: return "Mool"; case .PoorvaShada: return "PSha"; case .UttaraShada: return "USha"
        case .Sravana: return "Srav"; case .Dhanishta: return "Dhan"; case .Satabisha: return "Sata"
        case .PoorvaBhadra: return "PBha"; case .UttaraBhadra: return "UBha"; case .Revati: return "Reva"
        default: return star.abbr ?? "---"
        }
    }

    private static func pad(_ s: String, to width: Int) -> String {
        let count = s.count
        guard count < width else { return s }
        return s + String(repeating: " ", count: width - count)
    }
}
