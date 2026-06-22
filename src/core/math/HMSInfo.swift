import Foundation

public struct HMSInfo: Sendable {
	public var roundOffSeconds = false
    let hour:Int
    let minute:Int
    let second:Double
    let direction:dir_type

    init(_ value: Double)
    {       
		var hms = value     
        let hour = floor (hms)
		hms = (hms - hour) * 60.0
		let min = floor (hms)
		hms = (hms - min) * 60.0
		let sec = (hms)
            
		self.hour = Int(hour)
		self.minute = Int(min)

		if(self.roundOffSeconds) {
			self.second = Numeric.GetMeaningfulRoundedNumber(sec);
		}
		else {
			self.second = sec
		}

		self.direction = dir_type.NS
    }

    func toDouble () -> Double
	{
		if (self.hour >= 0) {
			return (Double(self.hour) + (Double(self.minute) / 60.0) + (Double(self.second) / 3600.0));
        } else {
			return -1 * (Double(self.hour) + (Double(self.minute) / 60.0) + (Double(self.second) / 3600.0));
        }
	}

    public enum dir_type: Int, Sendable
	{
         case NS=1, EW=2
	}
}