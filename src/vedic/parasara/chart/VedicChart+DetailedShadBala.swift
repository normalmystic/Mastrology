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
}
