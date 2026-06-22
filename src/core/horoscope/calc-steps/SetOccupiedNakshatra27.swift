public struct SetOccupiedNakshatra27 {
    @discardableResult
    public init(h: inout Horoscope) {
        for i in 0..<h.bodies.count {
            let b = h.bodies[i]
            var star = toNakshatra27(b.tropical) 
            star.lord = getSignLord(of: star, h)                
            h.bodies[i].tropical.set(star: star)

            star = toNakshatra27(b.sidereal) 
            star.lord = getSignLord(of: star, h)                
            h.bodies[i].sidereal.set(star: star)
        }
    }

    fileprivate func toNakshatra27(_ z: ZodiacCoordinate) ->  Nakshatra27 {
        let starNo = z.longitude.toNakshatra27Number();
        return Nakshatra27(starNo)
    }
    
    fileprivate func getSignLord(of star: Nakshatra27, _ h: Horoscope ) -> any Graha
    {
        let bn = VimsottariDasaSystem.LordOfNakshatra(star.code);
        let graha = h.graha(bn)
        return graha!;
    }

    public init(){}
}