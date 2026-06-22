import Foundation

public struct DurMuhurta {
    public let day: PanchangDinaDivisions

    public init(day: PanchangDinaDivisions) {
        self.day = day
    }

    public func windows() -> [PanchangTimeWindow] {
        let slots = day.getPeriodsForWholeDay(dayParts: Self.muhurtasPerHalfDay, type: .SunrisetLocalHour)
        guard let firstDaySlot = slots.daySlots.first else { return [] }
        let dayMuhurtaSeconds = Int(
            firstDaySlot.end.timeIntervalSince(firstDaySlot.start).rounded()
        )

        return Self.rules[day.suntime.wday.panchangIndex].enumerated().map { index, rule in
            let start = rule.start(in: slots)
            let end = start.addSeconds(dayMuhurtaSeconds)
            return PanchangTimeWindow(kind: .durmuhurta, start: start, end: end, index: index + 1)
        }
    }

    private enum MuhurtaSlot: Int, Sendable {
        case third = 3
        case fourth = 4
        case sixth = 6
        case seventh = 7
        case eighth = 8
        case ninth = 9
        case twelfth = 12
        case fourteenth = 14
    }

    private struct Rule: Sendable {
        private enum Half: Sendable {
            case day
            case night
        }

        private let half: Half
        private let slot: MuhurtaSlot

        static func day(_ slot: MuhurtaSlot) -> Self {
            Self(half: .day, slot: slot)
        }

        static func night(_ slot: MuhurtaSlot) -> Self {
            Self(half: .night, slot: slot)
        }

        func start(in slots: WholeDaySlots) -> Moment {
            switch half {
            case .day:
                return slots.daySlots[slot.rawValue].start
            case .night:
                return slots.nightSlots[slot.rawValue].start
            }
        }
    }

    private static let muhurtasPerHalfDay = 15
    private static let rules: [[Rule]] = [
        [.day(.fourteenth)],                 // Sunday
        [.day(.ninth), .day(.twelfth)],      // Monday
        [.day(.fourth), .night(.seventh)],   // Tuesday
        [.day(.eighth)],                     // Wednesday
        [.day(.sixth), .day(.twelfth)],      // Thursday
        [.day(.fourth), .day(.ninth)],       // Friday
        [.day(.third)],                      // Saturday
    ]
}
