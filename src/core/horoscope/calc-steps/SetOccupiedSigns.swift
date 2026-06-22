public struct SetOccupiedSigns {
    @discardableResult
    public init(h: inout Horoscope, with ctx: DisplayContext) {
        for i in 0..<h.bodies.count {
            let b = h.bodies[i]
            var sign = toZodiacSign(b.tropical, with: ctx) 
            sign.lord = getSignLord(of: sign, h)                
            h.bodies[i].tropical.set(sign: sign)

            sign = toZodiacSign(b.sidereal, with: ctx) 
            sign.lord = getSignLord(of: sign, h)                
            h.bodies[i].sidereal.set(sign: sign)
        }
    }

    fileprivate func toZodiacSign(_ z: ZodiacCoordinate, with ctx: DisplayContext) ->  ZodiacSign {
        let signNo = z.longitude.toZodiacSignNumber();
        return ZodiacSign(signNo, with: ctx)
    }
    
    fileprivate func getSignLord(of sign: ZodiacSign, _ h: Horoscope ) -> any Graha
    {
        let bn = VedicLookup.SimpleLordOfZodiacHouse(sign.code);
        let graha = h.graha(bn)
        return graha!;
    }

    public init(){}
}