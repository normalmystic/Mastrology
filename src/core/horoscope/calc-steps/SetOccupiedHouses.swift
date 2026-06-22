public struct SetOccupiedHouses {
    @discardableResult
    public init(h: inout Horoscope, with ctx: DisplayContext) {
        for i in 0..<h.bodies.count {
            let b = h.bodies[i]
            let house = getHouseContaining(b.tropical, h) 
            if let house = house {
                h.bodies[i].tropical.set(house : house)
            }

            let house2 = getHouseContaining(b.sidereal, h) 
            if let house2 = house2 {
                h.bodies[i].sidereal.set(house : house2)
            }            
        }
    }
    
    fileprivate func getHouseContaining(_ z: ZodiacCoordinate, _ h: Horoscope) -> ZodiacHouse?
    {
        for house in h.houses {
            if house.contains(deg: z) {
                return house;
            }
        }

        return nil;
    }

    public init(){}
}