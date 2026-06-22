
public struct SetupOccupiedSubsAndSubSubs {
    private let subMap: KPSubMap

    public init(subMap: KPSubMap = KPSubMap()) {
        self.subMap = subMap
    }

    @discardableResult
    public init(h: inout Horoscope, subMap: KPSubMap = KPSubMap()) {
        self.subMap = subMap
        apply(to: &h)
    }

    @discardableResult
    public func callAsFunction(_ h: inout Horoscope) -> Bool {
        apply(to: &h)
        return true
    }

    private func apply(to h: inout Horoscope) {
        for index in h.bodies.indices {
            guard var body = h.bodies[index] as? any KPSubOccupying else { continue }
            apply(to: &body)
            h.bodies[index] = body
        }
    }

    private func apply(to body: inout any KPSubOccupying) {
        let longitude = body.longi
        body.occupiedSub = subMap.sub(for: longitude)
        body.occupiedSubSub = subMap.subSub(for: longitude)
    }
}
