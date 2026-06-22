import Foundation

public struct KPRulingPlanets: Sendable {
    public let dayLords: [GrahaId]
    public let lagnaSignLords: [GrahaId]
    public let lagnaStarLords: [GrahaId]
    public let lagnaSubLords: [GrahaId]
    public let moonSignLords: [GrahaId]
    public let moonStarLords: [GrahaId]
    public let moonSubLords: [GrahaId]

    public var all: [GrahaId] {
        dayLords + lagnaSignLords + lagnaStarLords + lagnaSubLords
            + moonSignLords + moonStarLords + moonSubLords
    }

    public init(in h: Horoscope) {
        dayLords = [KPLookup.dayLord(for: h)]
        lagnaSignLords = [KPLookup.signLord(of: .lagna, in: h)]
        lagnaStarLords = [KPLookup.starLord(of: .lagna, in: h)]
        lagnaSubLords = [KPLookup.subLord(of: .lagna, in: h)]
        moonSignLords = [KPLookup.signLord(of: .moon, in: h)]
        moonStarLords = [KPLookup.starLord(of: .moon, in: h)]
        moonSubLords = [KPLookup.subLord(of: .moon, in: h)]
    }
}
