
public struct VimsottariDasa: NakshatraDasa {
    public let h: Horoscope
    public let definition: any DasaDefinition
    public let dasaLords: NakshatraDasaLordCycle

    public init(_ h: Horoscope, definition: (any DasaDefinition)? = nil) {
        self.h = h
        self.definition = definition ?? Self.definitions[0]
        self.dasaLords = VimsottariDasaSystem.lordCycle()
    }

    public func Description() -> String {
        "Vimsottari Dasa Seeded from \(getStartBody()?.name ?? "Moon")"
    }

    public func lordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        VimsottariDasaSystem.LordOfNakshatra(star)
    }

    public static func LengthOfDasa(_ graha: GrahaId) -> Double {
        VimsottariDasaSystem.lengthOfDasa(graha)
    }

    public static func LordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        VimsottariDasaSystem.LordOfNakshatra(star)
    }

    public static func LordOfNakshatra(_ n: Nakshatra27.Name) -> GrahaId {
        VimsottariDasaSystem.LordOfNakshatra(n)
    }

    public func getStartBody() -> (any Graha)? {
        h.graha(.moon)
    }

    public func MahaDasa(cycle: Int = 0) -> [DasaEntry] {
        guard let moon = h.graha(.moon)?.sidereal.longitude else { return [] }
        return VimsottariDasaSystem.mahaDasa(moon: moon, dasa: self, cycle: cycle)
    }
}

extension VimsottariDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [
            GrahaDasaDefinition(id: .vimsottari, entrypoint: .getVimsottariDhasaBhukthi),
            GrahaDasaDefinition(id: .rasiBhukthiVimsottari, entrypoint: .getVimsottariDhasaBhukthi),
        ]
    }
}
