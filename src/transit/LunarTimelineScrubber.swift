//
// Uses the tithi boundary tracker to provide lunar day/month/year/tithi
// timelines. this advances by one second after each boundary to avoid a stuck
// search while preserving the intended "find the next matching tithi" behaviour.

public struct LunarTimelineScrubber: TransitMoving {
    public enum Name: Sendable {
        case lunarDay
        case lunarMonth
        case lunarYear
        case lunarTithi
    }

    public enum MonthStartType: Sendable {
        case amavasya
        case paurnami
    }

    public var lunarMoverType: Name
    public var searchStartUT: Double
    public var currentUT: Double?
    public var tithiToFind: Tithi.Name
    public var monthStartType: MonthStartType
    public var maxBoundarySearches: Int
    public let relativeLongitude: PanchangTransitTracker.LongitudeAt

    public init(searchStartUT: Double,
                lunarMoverType: Name = .lunarDay,
                tithiToFind: Tithi.Name = .amavasya,
                monthStartType: MonthStartType = .amavasya,
                maxBoundarySearches: Int = 40,
                relativeLongitude: @escaping PanchangTransitTracker.LongitudeAt) {
        self.searchStartUT = searchStartUT
        self.lunarMoverType = lunarMoverType
        self.tithiToFind = tithiToFind
        self.monthStartType = monthStartType
        self.maxBoundarySearches = maxBoundarySearches
        self.relativeLongitude = relativeLongitude
    }

    public init(searchStartUT: Double,
                lunarMoverType: Name = .lunarDay,
                tithiToFind: Tithi.Name = .amavasya,
                monthStartType: MonthStartType = .amavasya,
                maxBoundarySearches: Int = 40,
                context: any Context) {
        self.init(searchStartUT: searchStartUT,
                  lunarMoverType: lunarMoverType,
                  tithiToFind: tithiToFind,
                  monthStartType: monthStartType,
                  maxBoundarySearches: maxBoundarySearches,
                  relativeLongitude: PanchangTransitTracker.tithiLongitude(context: context))
    }

 /// from the reference LunarTimelineScrubber.findNextDate / FindNextTithi
    public func moveNext(from startUT: Double) -> TransitBoundaryResult<Tithi>? {
        switch lunarMoverType {
        case .lunarDay:
            return PanchangTransitTracker.nextTithi(from: startUT, relativeLongitude: relativeLongitude)
        case .lunarMonth, .lunarTithi:
            return findNextTithi(from: startUT, target: targetTithi())
        case .lunarYear:
            return nil
        }
    }

 /// from the reference TimelineScrubber.Next + LunarTimelineScrubber.UpdateDateForNextSearch
    public mutating func next() -> TransitBoundaryResult<Tithi>? {
        let seed = currentUT ?? searchStartUT
        let found = moveNext(from: seed)
        if let found {
            currentUT = found.foundUT + (lunarMoverType == .lunarDay ? JulianDayDuration.oneMinute : 1.0)
        }
        return found
    }

    private func targetTithi() -> Tithi.Name {
        switch lunarMoverType {
        case .lunarDay:
            return tithiToFind
        case .lunarMonth:
            return monthStartType == .amavasya ? .amavasya : .paurnami
        case .lunarYear:
            return .unknown
        case .lunarTithi:
            return tithiToFind
        }
    }

    private func findNextTithi(from startUT: Double,
                               target: Tithi.Name) -> TransitBoundaryResult<Tithi>? {
        var seed = startUT
        for _ in 0..<maxBoundarySearches {
            let found = PanchangTransitTracker.nextTithi(from: seed, relativeLongitude: relativeLongitude)
            if found.value.name == target {
                return found
            }
            seed = found.foundUT + JulianDayDuration.oneSecond
        }
        return nil
    }
}
