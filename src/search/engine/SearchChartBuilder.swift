// Builds the per-step chart the engine evaluates facts against. Driven by the query's
// ChartRequirements, it computes only the bodies/houses the query references (the
// lightweight path), falling back to the full VedicCalc.generate when needed.

import Foundation

/// Reference type: it caches a `VedicContext` (ephemeris handles). All properties are
/// `let` and the cached `ctx` is never shared — the parallel scan creates one builder
/// per task, so each task owns its own context. Swiss Ephemeris keeps its global state
/// in thread-local storage (`TLS __thread`) and our wrapper re-initialises that state
/// per thread, so concurrent per-task builders are safe without serialization. The
/// `@unchecked Sendable` is needed only because `VedicContext`/`Ephemeris` are not
/// `Sendable`; it is sound given the task-confined, read-only usage above.
public final class SearchChartBuilder: @unchecked Sendable {
    public let requirements: ChartRequirements
 /// The system selected by options; a fact's `requiredSystem` overrides it.
    public let optionSystem: AstroSystem
    private let ctx = VedicContext()

 /// All nine grahas. The enrichment steps resolve each body's sign lord
 /// (7 classical) and nakshatra lord (Vimsottari, which includes Rahu/Ketu)
 /// against the chart, so every graha must be present.
    static let enrichmentBodies: Set<GrahaId> = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]

    public init(requirements: ChartRequirements, system: AstroSystem = .vedic) {
        self.requirements = requirements
        self.optionSystem = system
    }

 /// The system the chart is actually built in: a KP-requiring fact forces KP, else
 /// the option-selected system.
    public var effectiveSystem: AstroSystem {
        requirements.requiredSystem ?? optionSystem
    }

 /// Build the transit (stepping) chart for a moment.
    public func build(at moment: Moment) -> VedicChart {
        switch effectiveSystem {
        case .kp:
 // KP needs Placidus cusps + sub annotations for lords/significators; the full
 // KP pipeline is the correct (and currently only) source for those.
            return VedicChart(KPCalc().generate(for: moment))
        case .vedic:
            if requirements.needsFullChart {
                return VedicChart(VedicCalc().generate(for: moment))
            }
            return VedicChart(lightweight(at: moment))
        }
    }

    private func lightweight(at moment: Moment) -> Horoscope {
        var h = Horoscope(moment: moment, ctx: ctx)

        var bodies = requirements.bodies
        bodies.formUnion(Self.enrichmentBodies)
 // Lagna is needed for whole-sign houses.
        if requirements.needsHouses { bodies.insert(.lagna) }

        for id in bodies {
            h.add(grahaPos(id, at: moment))
        }

        if requirements.needsHouses {
            h.houses = CalculateHousePos().siderealHouses(at: moment, with: ctx)
        }

        SetOccupiedSigns(h: &h, with: ctx.display)
        SetOccupiedNakshatra27(h: &h)
        if requirements.needsHouses {
            SetOccupiedHouses(h: &h, with: ctx.display)
        }
        return h
    }

    private func grahaPos(_ id: GrahaId, at date: Moment) -> any Graha {
        let tEph = ctx.tropicalEphemeris
        let sEph = ctx.siderealEphemeris
        if id == .lagna {
            return VedicGraha(id, tropical: tEph.ascendant(at: date), sidereal: sEph.ascendant(at: date))
        }
        let celestialId = id.toEphemerisBody()
        return VedicGraha(id, tropical: tEph.position(for: celestialId, at: date),
                          sidereal: sEph.position(for: celestialId, at: date))
    }
}
