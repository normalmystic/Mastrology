
import Foundation

public struct RasiChartRow: Sendable, Equatable {
    public let graha: GrahaId
    public let sign: ZodiacSign.Name
    public let longitudeInSign: Double

    public init(graha: GrahaId, sign: ZodiacSign.Name, longitudeInSign: Double) {
        self.graha = graha
        self.sign = sign
        self.longitudeInSign = longitudeInSign
    }

    /// Wire-format graha identity ("L" for Lagna, "0"…"8" for Sun–Ketu).
    public var id: String { DasaLordValue.grahaWireValue(graha) }

    /// 1-based sign number (1 = Aries … 12 = Pisces) for arithmetic use.
    public var signNumber: Int { sign.rawValue }

    public var absoluteLongitude: Double {
        Double(sign.rawValue - 1) * 30.0 + longitudeInSign
    }

    /// True for Sun…Ketu (the nine grahas), excluding Lagna.
    public var isGrahaUpToKetu: Bool { graha.isGrahaUpToKetu }

    /// True for Lagna or any of Sun…Ketu (all ten chart bodies).
    public var isLagnaOrGrahaUpToKetu: Bool { graha.isLagnaOrGrahaUpToKetu }

    /// True for Lagna or Sun…Saturn (excluding Rahu/Ketu).
    public var isLagnaOrSunToSaturn: Bool { graha.isLagnaOrSunToSaturn }
}

/// JHora-faithful rasi/varga chart projection for the native rasi-wave dasas.
/// Wraps `[RasiChartRow]` (Lagna 'L' + planets "0"..."8", 1-based signs) and
/// exposes the sign-level lookups the rasi dasas need.
struct RasiDasaChart {
    enum ChartError: Error, CustomStringConvertible, Sendable {
        case missingBody(GrahaId)

        var description: String {
            switch self {
            case .missingBody(let body):
                return "Missing body \(body.rawValue) in horoscope."
            }
        }
    }

    let rows: [RasiChartRow]

    init(horoscope: Horoscope, chart: DivisionalChart = .rasi) throws {
        rows = try Self.rows(from: horoscope, chart: chart)
    }

    static func rows(from horoscope: Horoscope, chart: DivisionalChart = .rasi) throws -> [RasiChartRow] {
        try rows(from: VedicChart(horoscope), chart: chart)
    }

    private static func rows(from chartView: VedicChart, chart: DivisionalChart) throws -> [RasiChartRow] {
        try VedicChart.standardBodies.map { body in
            guard let longitude = chartView.longitude(of: body) else {
                throw ChartError.missingBody(body)
            }
            let signNumber = chart.sign(of: longitude)
            return RasiChartRow(
                graha: body,
                sign: ZodiacSign.Name(rawValue: signNumber) ?? .Unknown,
                longitudeInSign: longitude.value - longitude.toZodiacSignBase()
            )
        }
    }

 /// 0-based sign occupied by the ascendant ('L').
    var ascendantHouse: Int { houseOf(graha: .lagna) ?? 0 }

 /// 0-based sign for a 0...8 planet index, or nil if absent.
    func house(ofPlanet index: Int) -> Int? {
        guard let graha = DasaLordValue.graha(fromIndex: index) else { return nil }
        return houseOf(graha: graha)
    }

 /// Absolute longitude (0...360 in this varga) of a 0...8 planet, or nil.
    func absoluteLongitude(ofPlanet index: Int) -> Double? {
        guard let graha = DasaLordValue.graha(fromIndex: index) else { return nil }
        return rows.first { $0.graha == graha }?.absoluteLongitude
    }

 /// Absolute longitude (0...360 in this varga) of the ascendant.
    var ascendantLongitude: Double? { rows.first { $0.graha == .lagna }?.absoluteLongitude }

    private func houseOf(graha: GrahaId) -> Int? {
        rows.first { $0.graha == graha }.map { $0.sign.rawValue - 1 }
    }

 /// JHora `house.stronger_rasi_from_planet_positions` (0-based signs).
 /// `FindStronger_JHora` works in 1-based signs, so convert on the boundary.
    func strongerRasi(_ a: Int, _ b: Int) -> Int {
        FindStronger_JHora.strongerRasi(from: rows, a + 1, b + 1) - 1
    }

    func strongestRasi(in signs: [Int]) -> Int {
        signs.dropFirst().reduce(signs.first ?? ascendantHouse) { strongest, sign in
            strongerRasi(strongest, sign)
        }
    }

 /// JHora `house.house_owner_from_planet_positions` -> 0-based planet index.
    func houseOwnerIndex(of sign: Int, checkDuringDasa: Bool = false) -> Int {
        let graha = FindStronger_JHora.houseOwner(from: rows, sign: sign + 1, checkDuringDasa: checkDuringDasa)
        return graha.grahaIndex ?? 0
    }

 /// 0-based sign occupied by the lord of `sign`.
    func houseOfLord(of sign: Int, checkDuringDasa: Bool = false) -> Int {
        house(ofPlanet: houseOwnerIndex(of: sign, checkDuringDasa: checkDuringDasa)) ?? sign
    }

 /// JHora `house.chara_karakas` -> 0-based planet indices, strongest first.
    var charaKarakaIndices: [Int] {
        FindStronger_JHora.charaKarakas(from: rows).compactMap { DasaLordValue.grahaIndex($0) }
    }
}
