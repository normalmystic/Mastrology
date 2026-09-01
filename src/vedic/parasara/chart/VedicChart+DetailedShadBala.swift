public extension VedicChart {
    func shadBala() -> [[Double]] {
        DetailedShadBala(horoscope).shadBala()
    }

    func bhavaBala() -> [[Double]] {
        DetailedShadBala(horoscope).bhavaBala()
    }

    func bhavaDrishtiBala() -> [Double] {
        DetailedShadBala(horoscope).bhavaDrishtiBala()
    }

    func panchaVargeeyaBala() -> [Int: Double] {
        DetailedShadBala(horoscope).panchaVargeeyaBala()
    }

    func dwadhasaVargeeyaBala() -> [Int: Int] {
        DetailedShadBala(horoscope).dwadhasaVargeeyaBala()
    }

    func harshaBala() -> [Int: Double] {
        DetailedShadBala(horoscope).harshaBala()
    }

    func planetAspectRelationshipTable() -> [[Double]] {
        DetailedShadBala(horoscope).aspectRelationshipTable()
    }

    func planetAspectRelationshipTablePVR() -> [[Int]] {
        DetailedShadBala(horoscope).aspectRelationshipTablePVR()
    }

    func bhaavaMadhya(_ houseSystem: HouseSystem) -> [Double] {
        DetailedShadBala(horoscope).bhaavaMadhya(houseSystem)
    }

    // MARK: - Ishta/Kashta Phala

    /// BPHS (linear) Ishta/Kashta Phala for the seven grahas (Sun–Saturn).
    /// Use this for general Parashara code paths.
    func ishtaKashtaPhalaBPHS() -> [IshtaKashtaPhala] {
        DetailedShadBala(horoscope).ishtaKashtaPhalaBPHS()
    }

    /// JHora-compatible (geometric mean) Ishta/Kashta Phala for the seven
    /// grahas (Sun–Saturn).  Use this for JHora-specific code paths.
    func ishtaKashtaPhalaJHora() -> [IshtaKashtaPhala] {
        DetailedShadBala(horoscope).ishtaKashtaPhalaJHora()
    }

    // MARK: - Graha Avasthas

    /// All four Avastha systems (Age, Alertness, Mood, Activity) for all
    /// nine grahas (Sun–Ketu).
    func grahaAvasthas() -> [GrahaId: GrahaAvasthaResult] {
        DetailedShadBala(horoscope).grahaAvasthas()
    }
}
