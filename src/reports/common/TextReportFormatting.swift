import Foundation

enum TextReportFormatting {
    static func date(_ moment: Moment, format: String = "dd/MM/yyyy") -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.timeZone = moment.place.timezone
        return formatter.string(from: moment.date)
    }

    static func dateTime(_ moment: Moment) -> String {
        "\(date(moment)) - \(moment.formattedTime())"
    }

    static func hour(_ value: Double) -> String {
        let totalSeconds = Int((value * 3_600.0).rounded())
        let hours = FixNumber.withinRange(totalSeconds / 3_600, lower: 0, upper: 23)
        let minutes = (totalSeconds % 3_600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    static func grahaName(_ id: GrahaId, display: DisplayContext) -> String {
        GrahaNames.displayed(code: id, with: display).name
    }

    static func grahaAbbr(_ id: GrahaId, display: DisplayContext) -> String {
        GrahaNames.displayed(code: id, with: display).abbr
    }

    static func grahaList(_ ids: [GrahaId], display: DisplayContext, empty: String = "-") -> String {
        guard !ids.isEmpty else { return empty }
        return ids.map { grahaAbbr($0, display: display) }.joined(separator: " ")
    }

    static func signName(_ sign: ZodiacSign.Name, display: DisplayContext) -> String {
        ZodiacSign(sign, with: display).name ?? "---"
    }

    static func signAbbr(_ sign: ZodiacSign.Name, display: DisplayContext) -> String {
        ZodiacSign(sign, with: display).abbr ?? "--"
    }

    static func nakshatraName(_ star: Nakshatra27.Name, display: DisplayContext) -> String {
        Nakshatra27Names.displayed(star, with: display).name
    }

    static func nakshatraAbbr(_ star: Nakshatra27.Name, display: DisplayContext) -> String {
        Nakshatra27Names.displayed(star, with: display).abbr
    }

    static func weekdayName(_ weekday: Weekday, display: DisplayContext) -> String {
        WeekdayNames.displayed(weekday, with: display)
    }

    static func timezoneAbbreviation(for moment: Moment) -> String {
        moment.place.timezone.abbreviation(for: moment.date)
            ?? moment.place.timezone.identifier
    }
}
