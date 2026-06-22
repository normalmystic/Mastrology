import Foundation

public final class KPNumber {
    private let moment: Moment
    private let ctx: Context
    private let subMap: KPSubMap

    public init(moment: Moment, ctx: Context = KPContext(), subMap: KPSubMap = KPSubMap()) {
        self.moment = moment
        self.ctx = ctx
        self.subMap = subMap
    }

    public func gethousesFor(no kpNo: Int) -> [ZodiacHouse]? {
        guard let cusps = cuspLongitudesFor(no: kpNo, using: ctx.siderealEphemeris) else { return nil }
        return houses(from: cusps)
    }

    public func cuspPointsFor(no kpNo: Int) -> [ZodiacCuspPoint]? {
        guard let siderealCusps = cuspLongitudesFor(no: kpNo, using: ctx.siderealEphemeris) else { return nil }
        let ayanamsa = ctx.siderealEphemeris.ayanamsa(at: moment)
        let tropicalStart = siderealCusps[0].add(ayanamsa)
        let tropicalCusps = cuspLongitudesFor(no: kpNo, using: ctx.tropicalEphemeris, startingAt: tropicalStart)

        return siderealCusps.enumerated().map { index, siderealCusp in
            ZodiacCuspPoint(
                index + 1,
                tropical: tropicalCusps?[index] ?? siderealCusp.add(ayanamsa),
                sidereal: siderealCusp
            )
        }
    }

    public func houses(from cusps: [ZodiacCuspPoint]) -> [ZodiacHouse] {
        cusps.indices.map { index in
            let nextIndex = FixNumber.withinRange_ExcludeUpper(index + 1, lower: 0, upper: cusps.count)
            return ZodiacHouse(index + 1, lower: cusps[index].sidereal.longitude, upper: cusps[nextIndex].sidereal.longitude)
        }
    }

    private func cuspLongitudesFor(no kpNo: Int, using ephemeris: Ephemeris, startingAt start: Degree? = nil) -> [Degree]? {
        guard let swissEphemeris = ephemeris as? SwissEphemeris else { return nil }

        guard let sub = subMap.subs.first(where: { $0.number == kpNo }) else { return nil }
        
        let shiftedStart = start ?? sub.span.start
        let cusps = swissEphemeris.houses(at: moment, startingAt: shiftedStart).filter { (1...12).contains($0.number) }
        guard cusps.count == 12 else { return nil }
        var longitudes = cusps.map { $0.position.longitude }
        longitudes[0] = shiftedStart
        return longitudes
    }

    private func houses(from cuspLongitudes: [Degree]) -> [ZodiacHouse] {
        cuspLongitudes.indices.map { index in
            let nextIndex = FixNumber.withinRange_ExcludeUpper(index + 1, lower: 0, upper: cuspLongitudes.count)
            return ZodiacHouse(index + 1, lower: cuspLongitudes[index], upper: cuspLongitudes[nextIndex])
        }
    }
}
