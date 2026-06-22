enum KPSignificatorsFormat {
    private static let houseAbbrs = [
        "", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII",
    ]

    static func grahaAbbr(_ id: GrahaId, display: DisplayContext) -> String {
        GrahaNames.displayed(code: id, with: display).abbr
    }

    static func grahaList(_ ids: [GrahaId], display: DisplayContext, empty: String = "-") -> String {
        guard !ids.isEmpty else { return empty }
        return ids.map { grahaAbbr($0, display: display) }.joined(separator: " ")
    }

    static func houseAbbr(_ houseNo: Int) -> String {
        guard houseNo >= 1, houseNo < houseAbbrs.count else { return "\(houseNo)" }
        return houseAbbrs[houseNo]
    }

    static func houseList(_ houses: [Int], empty: String = "-") -> String {
        guard !houses.isEmpty else { return empty }
        return houses.map(houseAbbr).joined(separator: " ")
    }
}
