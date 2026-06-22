//
// A KP sub (1…249) and sub-sub (1…2193): a zodiac span carrying its star, sub
// and sign lords. Subs/sub-subs are split at sign boundaries, which is why the
// counts exceed the bare 27×9 = 243 and 243×9 = 2187.

import Foundation

/// A KP sub-division of a nakshatra (numbered 1…249).
public struct KPSub: Sendable {
    public let span: ZodiacSpan

    private var _number: Int
 // from the reference KPSub.Number — `FixNumber.withinRange(value, 1, 249)`
    public var number: Int {
        get { _number }
        set { _number = FixNumber.withinRange(newValue, lower: 1, upper: 249) }
    }

    public let starId: Nakshatra27.Name
    public let starLord: GrahaId
    public let signId: ZodiacSign.Name
    public let signLord: GrahaId

 /// The sub-lord — the span's own lord.
    public var subLord: GrahaId { span.lord }

    public func contains(_ longitude: Degree) -> Bool { span.contains(longitude) }

    init(_ star: Nakshatra27, in sign: ZodiacSign) {
        let starLord = Nakshatra27SubMap.lord(of: star)
        let span = ZodiacSpan(number: star.Number,
                              start: star.start,
                              length: star.length,
                              lord: starLord)
        let signLord = sign.lord?.code ?? .unknown
        
        self.init(span: span, number: star.Number,
                  starId: star.code, starLord: starLord,
                  signId: sign.code, signLord: signLord)
    }

    init(span: ZodiacSpan, number: Int, starId: Nakshatra27.Name, starLord: GrahaId,
         signId: ZodiacSign.Name, signLord: GrahaId) {
        self.span = span
        self._number = FixNumber.withinRange(number, lower: 1, upper: 249)
        self.starId = starId
        self.starLord = starLord
        self.signId = signId
        self.signLord = signLord
    }
}

/// A KP sub-sub-division (numbered 1…2193).
public struct KPSubSub: Sendable {
    public let span: ZodiacSpan

    private var _number: Int
 // from the reference KPSubSub.Number — `FixNumber.withinRange(value, 1, 2193)`
    public var number: Int {
        get { _number }
        set { _number = FixNumber.withinRange(newValue, lower: 1, upper: 2193) }
    }

    public let subNo: Int
    public let subLord: GrahaId
    public let starId: Nakshatra27.Name
    public let starLord: GrahaId
    public let signId: ZodiacSign.Name
    public let signLord: GrahaId

 /// The sub-sub lord — the span's own lord.
    public var subSubLord: GrahaId { span.lord }

    public func contains(_ longitude: Degree) -> Bool { span.contains(longitude) }

    init(_ sub: KPSub, star: Nakshatra27, in sign: ZodiacSign) {
        let signLord = sign.lord?.code ?? .unknown

        self.init(span: sub.span,
                  number: sub.number,
                  subNo: sub.number,
                  subLord: sub.subLord,
                  starId: star.code,
                  starLord: Nakshatra27SubMap.lord(of: star),
                  signId: sign.code,
                  signLord: signLord)
    }

    init(span: ZodiacSpan, number: Int, subNo: Int, subLord: GrahaId,
         starId: Nakshatra27.Name, starLord: GrahaId,
         signId: ZodiacSign.Name, signLord: GrahaId) {
        self.span = span
        self._number = FixNumber.withinRange(number, lower: 1, upper: 2193)
        self.subNo = subNo
        self.subLord = subLord
        self.starId = starId
        self.starLord = starLord
        self.signId = signId
        self.signLord = signLord
    }
}
