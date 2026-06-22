public protocol KPSubOccupying: CelestialBody {
    var occupiedSub: KPSub? { get set }
    var occupiedSubSub: KPSubSub? { get set }
}
