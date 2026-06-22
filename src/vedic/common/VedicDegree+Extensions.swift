import Foundation

extension Degree {
 /// D-9 navamsa sign (Parashara regular division).
    public func toNavamsaSign(with display: DisplayContext) -> ZodiacSign {
        let signNum = toZodiacSignNumber()
        let offset = value - Double(signNum - 1) * 30.0
        let part = Int(floor(offset / (30.0 / 9.0))) + 1
        let navSignNum = ((signNum - 1) * 9 + part - 1) % 12 + 1
        return ZodiacSign(navSignNum, with: display)
    }
}
