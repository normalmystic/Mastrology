//
// Builds the full KP sub (249) and sub-sub (2193) tables across the zodiac.
// Each of the 27 nakshatras is divided into 9 Vimsottari sub-parts
// (``Nakshatra27SubMap``); any part straddling a sign boundary is split there,
// which lifts 243 → 249 subs and 2187 → 2193 sub-subs.

import Foundation

/// The KP sub / sub-sub lookup table for the whole zodiac.
public struct KPSubMap: Sendable {
    public private(set) var subs: [KPSub] = []
    public private(set) var subSubs: [KPSubSub] = []

    public init() {
        generate()
    }

 /// The sub containing `longitude`, or `nil`. // from the reference KPSubList.getSubContaining
    public func sub(for longitude: Degree) -> KPSub? {
        if let startingSub = subs.first(where: { Self.sameLongitude($0.span.start, longitude) }) {
            return startingSub
        }
        return subs.first { $0.contains(longitude) }
    }

 /// The sub-sub containing `longitude`, or `nil`. // from the reference KPSubSubList.getSubSubContaining
    public func subSub(for longitude: Degree) -> KPSubSub? {
        if let startingSubSub = subSubs.first(where: { Self.sameLongitude($0.span.start, longitude) }) {
            return startingSubSub
        }
        return subSubs.first { $0.contains(longitude) }
    }

    private static func sameLongitude(_ lhs: Degree, _ rhs: Degree) -> Bool {
        abs(lhs.value - rhs.value) <= 1e-9
    }

    private mutating func generate() {
        let subdivider = Nakshatra27SubMap()
        let stars = Nakshatra27SubMap.allStars()
        generateSubs(from: stars, using: subdivider)
        generateSubSubs(from: stars, using: subdivider)
    }

    private mutating func generateSubs(from stars: [Nakshatra27], using subdivider: Nakshatra27SubMap) {
        var subNo = 1
        for star in stars {
            for region in subdivider.subParts(of: star) {
                subs.append(makeSub(region, number: subNo,
                                    starId: star.code,
                                    starLord: Nakshatra27SubMap.lord(of: star)))
                subNo += 1
            }
        }
    }

    private mutating func generateSubSubs(from stars: [Nakshatra27], using subdivider: Nakshatra27SubMap) {
 //total subs = 27 x 9 = 243.
 //But, KP sub is split further when, a sub crossed signs
 //so, temporarily generate the subs for each star, without any further split; so, 243 in total;
        var tmpSubs: [KPSub] = []
        var subNo = 1
        for star in stars {
            for region in subdivider.subParts(of: star, splitAtSignBoundaries: false) {
                tmpSubs.append(makeSub(region, number: subNo,
                                       starId: star.code,
                                       starLord: Nakshatra27SubMap.lord(of: star)))
                subNo += 1
            }
        }

        var subSubNo = 1
        for sub in tmpSubs {
            for region in subdivider.subParts(of: sub.span) {
                subSubs.append(makeSubSub(region, number: subSubNo, parent: sub))
                subSubNo += 1
            }
        }
    }

    private func makeSub(_ region: ZodiacSpan, number: Int, starId: Nakshatra27.Name, starLord: GrahaId) -> KPSub {
        let sign = region.start.toZodiacSignCode()
        return KPSub(span: region, number: number, starId: starId, starLord: starLord,
                     signId: sign, signLord: VedicLookup.SimpleLordOfZodiacHouse(sign))
    }

    private func makeSubSub(_ region: ZodiacSpan, number: Int, parent: KPSub) -> KPSubSub {
        let sign = region.start.toZodiacSignCode()
        return KPSubSub(span: region, number: number, subNo: parent.number, subLord: parent.subLord,
                        starId: parent.starId, starLord: parent.starLord,
                        signId: sign, signLord: VedicLookup.SimpleLordOfZodiacHouse(sign))
    }
}
