public struct CalculateHousePos {
    
    public func cuspPoints(at date:Moment, with  ctx: Context) -> [ZodiacCuspPoint] {
        let tropicalPos = tropicalHouses(at: date, with: ctx)        
        let siderealPos = siderealHouses(at: date, with: ctx)

        var cusps:[ZodiacCuspPoint] = []

        for pt in tropicalPos {
            let siderealPt = siderealPos.first(where : { $0.houseNo == pt.houseNo})!
            let cusp = ZodiacCuspPoint(pt.houseNo, tropical: pt.lowerBound, sidereal:siderealPt.lowerBound)
            cusps.append(cusp)
        }

        return cusps;
    }

    func tropicalHouses(at date:Moment, with  ctx: Context) -> [ZodiacHouse] {
        let eph = ctx.tropicalEphemeris
        let tropicalPos = generateCusps(at: date, eph: eph, with: ctx)
        let houses = getHouses(tropicalPos)
        return houses;
    }

    func siderealHouses(at date:Moment, with  ctx: Context) -> [ZodiacHouse] {
        let eph = ctx.siderealEphemeris
        let siderealPos = generateCusps(at: date, eph: eph, with: ctx)
        let houses = getHouses(siderealPos)
        return houses;
    }

    fileprivate func getHouses(_ cusps: [NumberedPosition]) -> [ZodiacHouse] {
        var houses: [ZodiacHouse] = []

        for i in 0..<12
        {
            let cusp1 = cusps[i];
            let nextHouse = FixNumber.withinRange_ExcludeUpper(i + 1, lower: 0, upper: 12)
            let cusp2 = cusps[nextHouse];
                
            houses.append(ZodiacHouse(i + 1, lower: cusp1.position, upper: cusp2.position));
        }

        return houses
    }
    
    
    fileprivate func generateCusps(at date:Moment, eph: Ephemeris, with  ctx: Context) -> [NumberedPosition] {           
        let houseType = ctx.calcOptions.houses.houseCalculationType;

        switch (houseType)
        {
            case .PadaOffsetFromLagna:
                return GenerateCuspsForPadaOffsetFromLagna(at: date, eph: eph, with: ctx)
            case .SignOffsetFromLagna:
                return GenerateCuspsForSignOffsetFromLagna(at: date, eph: eph, with: ctx)
            case .WholeSignFromLagna:
                return GenerateCuspsForWholeSignFromLagna(at: date, eph: eph, with: ctx)
            case .UsingZodiacCuspalPoints:
                return GenerateCuspsFromHouseSystem(at: date, eph: eph, with: ctx)
                    
        }
    }
        
 //This method is reused by other areas like in Krishnamurthy paddhathi, etc
    fileprivate func GenerateCuspsFromHouseSystem(at date:Moment, eph: Ephemeris, with  ctx: Context)-> [NumberedPosition]  {
        let cusps = eph.houses(at: date)
        return cusps;
    }
        
    fileprivate func GenerateCuspsForWholeSignFromLagna(at date:Moment, eph: Ephemeris, with  ctx: Context) -> [NumberedPosition] {
        let asc = eph.ascendant(at: date)
        let deg = Degree(pos: asc)
        let offset = deg.toZodiacSign(with: ctx.display).start
        return PopulateCuspsUsing(offset: Degree(offset), with: ctx)
    }
        
    fileprivate func GenerateCuspsForSignOffsetFromLagna(at date:Moment, eph: Ephemeris, with  ctx: Context) -> [NumberedPosition] {
        let asc = eph.ascendant(at: date)
        let deg = Degree(pos: asc)
        let offset = deg.value
        return PopulateCuspsUsing(offset: Degree(offset), with: ctx)
    }

    fileprivate func GenerateCuspsForPadaOffsetFromLagna(at date:Moment, eph: Ephemeris, with  ctx: Context) -> [NumberedPosition] {
        let asc = eph.ascendant(at: date)
        let deg = Degree(pos: asc)
        let offset = deg.toNakshatra27PadaOffset()
        return PopulateCuspsUsing(offset: Degree(offset), with: ctx)
    }
        
    fileprivate func PopulateCuspsUsing(offset: Degree, with  ctx: Context) -> [NumberedPosition] {
        let cuspStartPos = ctx.calcOptions.houses.cuspPositionForHouseCalc;

        var cusps:[NumberedPosition] = []

        if (cuspStartPos == .CuspAsHouseMiddle)
        {
            for i in 0..<12 {
                let value = Double(offset.add(i * 30  - 15).value)
                cusps.append(NumberedPosition(i+1, longitude:  value))
            }
        }
        else //from start
        {
            for i in 0..<12 {
                let value = offset.add(i * 30).value
                cusps.append(NumberedPosition(i+1, longitude:  value))
            }
        }

        return cusps
    }

    public init(){}
}