import Foundation

public struct Degree : CustomStringConvertible, CustomDebugStringConvertible, Sendable, Equatable, Hashable {
    public var value: Double = 0.0 {
        didSet {
            populateDMS()
        }
    }

    private(set) public var degree: Int = 0
	private(set) public var minutes: Int = 0
	private(set) public var seconds: Int = 0
    private(set) public var hundrethSec: Int = 0

    public func JustBeforeself() -> Degree
    {
        let l = self
                          
        return l.subSeconds(1);
            
        /*
        if (self.Seconds != 0)
        {
 //l.Seconds -= self.Seconds;
            l.subSeconds(1);
            return l;
        }
        
        if (self.Minutes != 0) // one sec before 
        {
            l.Minutes -= self.Minutes;
            l.Seconds = 59;
            return l;
        }
        
 //one minute before
        l.Degree -= self.Degree;
        l.Minutes = 59;
        return l;*/
    }
        
    public func add(_ b: Degree) -> Degree
    {
        return Degree(value + b.value);
    }

    public func add(_ b: Double) -> Degree
    {
        return self.add(Degree(b));
    }

    public func add(_ b: Int) -> Degree
    {
        return self.add(Degree(b));
    }

    public func addSeconds(_ s: Int) -> Degree
    {
        let l = self
        return l.add(Degree(0, minute: 0, second: s));
    }
        
    public func subSeconds(_ s: Int) -> Degree
    {
        let l = self
        return l.sub(Degree(0, minute: 0, second: s));
    }
        
    public func addMinutes(_ m: Int) -> Degree
    {
        let l = self
        return l.add(Degree(0, minute: m, second: 0));
    }
        
    public func subMinutes(_ m: Int) -> Degree
    {
        let l = self
        return l.sub(Degree(0, minute: m, second: 0));
    }
        
    public func sub(_ b: Degree) -> Degree
    {
        return Degree(value - b.value);
    }

    public func sub(_ b: Double) -> Degree
    {
        return self.sub(Degree(b));
    }

    public func sub(_ b: Int) -> Degree
    {
        return self.sub(Degree(b));
    }

    public func divided(by value: Double) -> Degree
    {
        return Degree(self.value / value)
    }

    mutating func populateDMS() {
        let (d, m, s, hu) = degreeMinSecHundrethSecond
        self.degree = d
        self.minutes = m
        self.seconds = s
        self.hundrethSec = hu
    }

    public init(pos: Position) {
        let val = FixNumber.withinRange_ExcludeUpper(pos.longitude.value, lower: 0.0, upper:360.0);
        self.value = val
        populateDMS()
    }

    public init(_ degreeDouble: Double) {
        let val = FixNumber.withinRange_ExcludeUpper(degreeDouble, lower: 0.0, upper:360.0);
        self.value = val
        populateDMS()
    }

    public init(_ degreeInt: Int) {
        let val = FixNumber.withinRange_ExcludeUpper(degreeInt, lower: 0, upper:360);
        self.value = Double(val)
        populateDMS()
    }

    init(_ degree: Int, minute: Int, second: Int) {
        var val = Double(degree) + Double(minute/60) + Double(second/3600)
        val = FixNumber.withinRange_ExcludeUpper(val, lower: 0.0, upper:360.0);
        self.value = val
        populateDMS()
    }
    
    var degreeMinuteSecond: (degree: Int, minute: Int, second: Int) {
        let seconds = Int(value * 3600)
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }

    var degreeMinSecHundrethSecond: (degree: Int, minute: Int, second: Int, hundrethSec: Int) {
        let total = value * 3600
        let decimalPart = (total - Double(floor(total))) * 100
        let seconds = (Int(total) % 3600) % 60
        let hundrethSec = Int(decimalPart)
        return (Int(total) / 3600, (Int(total) % 3600) / 60, Int(seconds), Int(hundrethSec))
    }

     public var description: String {
		return "\(value)"
	}

    public var debugDescription : String { description }

    public func formattedDMS(separator: String = "-") -> String {
        String(format: "%d\(separator)%02d\(separator)%02d", degree, minutes, seconds)
    }

}