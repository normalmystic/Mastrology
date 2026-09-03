public extension VedicChart {
    func shadBala() -> ShadBalaResult {
        DetailedShadBala(horoscope).shadBala()
    }

    func bhavaBala() -> BhavaBalaResult {
        DetailedShadBala(horoscope).bhavaBala()
    }

    func bhavaDrishtiBala() -> BhavaDrishtiBalaResult {
        DetailedShadBala(horoscope).bhavaDrishtiBala()
    }

    func panchaVargeeyaBala() -> PanchaVargeeyaBalaResult {
        DetailedShadBala(horoscope).panchaVargeeyaBala()
    }

    func dwadhasaVargeeyaBala() -> DwadhasaVargeeyaBalaResult {
        DetailedShadBala(horoscope).dwadhasaVargeeyaBala()
    }

    func harshaBala() -> HarshaBalaResult {
        DetailedShadBala(horoscope).harshaBala()
    }

    func planetAspectRelationshipTable() -> AspectRelationshipTable {
        DetailedShadBala(horoscope).aspectRelationshipTable()
    }

    func planetAspectRelationshipTablePVR() -> AspectRelationshipTable {
        DetailedShadBala(horoscope).aspectRelationshipTablePVR()
    }

    func bhaavaMadhya(_ houseSystem: HouseSystem) -> BhaavaMadhyas {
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
