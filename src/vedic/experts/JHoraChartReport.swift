import Foundation

enum JHoraChartReport {
    static func format(_ h: Horoscope, display: DisplayContext) -> String {
        var lines: [String] = []
        let timing = VedicTiming(h)
        let table = VedicBodyTable(h, display: display).dataTable()

        lines.append(h.name)
        lines.append("")
        lines.append(timing.dataSection().rendered())
        lines.append("")
        lines.append(table.headerLine())
        lines.append("")
        lines.append(contentsOf: table.rowLines())

        return lines.joined(separator: "\n")
    }
}
