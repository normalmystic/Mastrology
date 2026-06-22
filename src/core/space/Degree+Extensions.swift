import Foundation

extension  Degree {
    public func isZodiacSignBase() ->  Bool {
 //This is done to convert the number with decimal fraction into an integer
        let intValue = Int(value * Double(100))
        return  (intValue % 30) == 0;
    }
        
    public func toZodiacSignNumber() -> Int  {
        let znum = Int(floor(value / 30.0) + 1.0);
        return znum;
    }

    public func toZodiacSignCode() -> ZodiacSign.Name {
        ZodiacSign.Name(rawValue: toZodiacSignNumber()) ?? .Unknown
    }
        
    public func toZodiacSign(with display: DisplayContext) -> ZodiacSign {
        let znum = toZodiacSignNumber();
        return ZodiacSign(znum, with: display);
    }
        
    public func toZodiacSignBase() -> Double
    {
        let znum = Int(toZodiacSignNumber());
        let cusp = Double(znum - 1) * 30.0;
        return cusp;
    }
    
    public func toNakshatra27Number() -> Int 
    {
        let snum = Int((floor(value / (360.0 / 27.0))) + 1.0);
        return snum
    }

    public func toNakshatra27() -> Nakshatra27
    {
        let snum = toNakshatra27Number()
        return Nakshatra27(snum);
    }
        
    public func percentageOfNakshatra27() -> Double
    {
        let offset = toNakshatra27Offset();
        let perc = offset / (360.0 / 27.0) * 100;
 //Trace.Assert(perc >= 0 && perc <= 100);
        return perc;
    }
        
    public func toNakshatra27Offset() -> Double
    {
        let znum = Int(toNakshatra27Number());
        let cusp = Double(znum - 1) * (360.0 / 27.0);
        let ret = value - cusp;
 //Trace.Assert(ret >= 0.0 && ret <= (360.0 / 27.0));
        return ret;
    }
        
    public func toNakshatra27Pada() -> Int
    {
        let offset = toNakshatra27Offset();
        let val = Int(floor(offset / (360.0 / (27.0 * 4.0))) + 1);
 //Trace.Assert(val >= 1 && val <= 4);
        return val;
    }
        
    public func toAbsoluteNakshatra27Pada() -> Int
    {
        let n = toNakshatra27Number();
        let p = toNakshatra27Pada();
        return ((n - 1) * 4) + p;
    }

    public func toNakshatra27PadaOffset() -> Double
    {
        let pnum = toAbsoluteNakshatra27Pada();
        let cusp = Double(pnum - 1) * (360.0 / (27.0 * 4.0));
        let ret = value - cusp;
 //Trace.Assert(ret >= 0.0 && ret <= (360.0 / 27.0));
        return ret;
    }

    public func toNakshatra27PadaPercentage() -> Double
    {
        let offset = toNakshatra27PadaOffset();
        let perc = offset / (360.0 / (27.0 * 4.0)) * 100;
 //Trace.Assert(perc >= 0 && perc <= 100);
        return perc;
    }

 // MARK: - Wrap-aware longitude comparison

 /// Circular "less than": treats longitudes near the 0°/360° boundary as
 /// belonging to one semicircle before comparing, so e.g. 350° < 10°.
 /// from the reference: Foundation/_Shared_/Astronomy/Place/Longitude.cs::isLessThan
    public func isLessThan(_ other: Degree) -> Bool {
        let (x, y) = Self.alignedForCircularComparison(value, other.value)
        return x < y
    }

 /// from the reference: Foundation/_Shared_/Astronomy/Place/Longitude.cs::isGreaterThan
    public func isGreaterThan(_ other: Degree) -> Bool {
        let (x, y) = Self.alignedForCircularComparison(value, other.value)
        return x > y
    }

 /// from the reference: Foundation/_Shared_/Astronomy/Place/Longitude.cs::IsEqualTo
    public func isEqual(to other: Degree) -> Bool {
        abs(value - other.value) <= Double.ulpOfOne
    }

 /// from the reference: Foundation/_Shared_/Astronomy/Place/Longitude.cs::isLessThanOrEqual
    public func isLessThanOrEqual(_ other: Degree) -> Bool {
        isLessThan(other) || isEqual(to: other)
    }

 /// from the reference: Foundation/_Shared_/Astronomy/Place/Longitude.cs::isGreaterThanOrEqual
    public func isGreaterThanOrEqual(_ other: Degree) -> Bool {
        isGreaterThan(other) || isEqual(to: other)
    }

 /// Whether this longitude lies on the forward arc from `start` to `end`,
 /// inclusive. Mirrors the reference `Longitude.isBetween`.
    public func isBetween(start: Degree, end: Degree) -> Bool {
        isGreaterThanOrEqual(start) && isLessThanOrEqual(end)
    }

 /// Shifts a pair into the same semicircle when they straddle 0°/360°.
    private static func alignedForCircularComparison(_ a: Double, _ b: Double) -> (Double, Double) {
        guard abs(a - b) > 180 else { return (a, b) }
        var x = a
        var y = b
        if x < 180, y > 180 { x += 360 }
        if y < 180, x > 180 { y += 360 }
        return (x, y)
    }
    

    /* public static Tithi toTithi()
    {
        int tIndex = (int)(Math.Floor(value / (360.0 / 30.0)) + 1);
        Tithi t = new Tithi((Tithi.Name)tIndex);
        return t;
    }

    public static Karana toKarana()
    {
        int kIndex = (int)(Math.Floor(value / (360.0 / 60.0)) + 1);
        Karana k = new Karana((Karana.Name)kIndex);
        return k;
    }
        
    public static PanchangYoga toPanchangYoga()
    {
        int smIndex = (int)(Math.Floor(value / (360.0 / 27.0)) + 1);
        var smYoga = new PanchangYoga((PanchangYoga.Name)smIndex);
        return smYoga;
    }
        
    public static double toSunMoonYogaBase()
    {
        int num = toPanchangYoga().Number;
        double cusp = ((double)(num - 1)) * (360.0 / 27.0);
        return cusp;
    }

    public static double toSunMoonYogaOffset()
    {
        return (value - toSunMoonYogaBase());
    }


    public static double toKaranaBase()
    {
        int num = toKarana().Number;
        double cusp = ((double)(num - 1)) * (360.0 / 60.0);
        return cusp;
    }

    public static double toKaranaOffset()
    {
        return (value - toKaranaBase());
    }
    */
    
}