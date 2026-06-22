// The shared graha-ring `.jhora` engine.
//
// Every nakshatra/element-family dasa (Vimsottari, Ashtottari, Yogini, the
// seed-list dasas, and the tithi/yoga/karana element dasas) walks the same maha
// ring and the same antardhasa recursion; they differ only in their lord ring
// (taken from `dasaLords`), how the starting lord/offset is seeded, the child
// split, and the cycle/tribhagi counts carried in `NakshatraDasaDefinition`. This file
// holds that one helper plus the seeding maths, so no dasa re-implements them.

import Foundation

enum DasaCalculationError: Error, CustomStringConvertible, Sendable {
    case invalidSeedStar(Int)
    case missingSeedLord(Int)
    case missingBody(String)
    case unsupportedOption(String)

    var description: String {
        switch self {
        case .invalidSeedStar(let star): return "seed_star must be in 1...27, got \(star)."
        case .missingSeedLord(let number): return "Unable to determine dasa lord for element \(number)."
        case .missingBody(let body): return "Dasa requires populated \(body)."
        case .unsupportedOption(let message): return message
        }
    }
}

enum DasaGrahaTimeline {
    private static var oneStar: Double { Nakshatra27.arcLength }

 /// Builds leaf periods over `ring`, starting at `startLord`/`startOffset`,
 /// repeating `cycleCount` cycles and recursing to `depth`.
    static func periods(
        ring: NakshatraDasaLordCycle,
        startLord: GrahaId,
        startOffset: Double,
        childDivision: NakshatraDasaDefinition.ChildDivision,
        antardhasaOption: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption,
        cycleCount: Int,
        depth: Int
    ) -> [GrahaDasaPeriod] {
        let orderedLords = ring.ordered.map(\.lord)
        guard !orderedLords.isEmpty else { return [] }
        let humanSpan = ring.totalLength

        var maha: [DasaPeriodTree.Maha<GrahaId>] = []
        for cycle in 0..<cycleCount {
            let cycleOffset = Double(cycle) * humanSpan
            var cursor = startOffset + cycleOffset
            var lord = startLord
            for _ in orderedLords {
                let duration = ring.length(of: lord)
                maha.append(.init(token: lord, startOffset: cursor, durationYears: duration))
                cursor += duration
                lord = nextLord(after: lord, in: orderedLords, direction: 1)
            }
        }

        let leaves = DasaPeriodTree.expand(maha: maha, targetDepth: depth) { parentLord, _, parentDuration in
            children(
                of: parentLord,
                parentDuration: parentDuration,
                orderedLords: orderedLords,
                ring: ring,
                humanSpan: humanSpan,
                childDivision: childDivision,
                option: antardhasaOption
            )
        }

        return leaves.map {
            DasaPeriod(
                lords: $0.tokens,
                startOffset: $0.startOffset,
                durationYears: $0.durationYears
            )
        }
    }

    private static func children(
        of parentLord: GrahaId,
        parentDuration: Double,
        orderedLords: [GrahaId],
        ring: NakshatraDasaLordCycle,
        humanSpan: Double,
        childDivision: NakshatraDasaDefinition.ChildDivision,
        option: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption
    ) -> [(token: GrahaId, durationYears: Double)] {
        let start = startLordAndDirection(parentLord: parentLord, option: option, orderedLords: orderedLords)
        let equalDuration = parentDuration / Double(orderedLords.count)
        var lord = start.lord
        var result: [(token: GrahaId, durationYears: Double)] = []
        for _ in orderedLords {
            let duration: Double
            switch childDivision {
            case .equal:
                duration = equalDuration
            case .proportional:
                duration = parentDuration * (ring.length(of: lord) / humanSpan)
            }
            result.append((lord, duration))
            lord = nextLord(after: lord, in: orderedLords, direction: start.direction)
        }
        return result
    }

    private static func startLordAndDirection(
        parentLord: GrahaId,
        option: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption,
        orderedLords: [GrahaId]
    ) -> (lord: GrahaId, direction: Int) {
        switch option {
        case .sameForward: return (parentLord, 1)
        case .sameBackward: return (parentLord, -1)
        case .nextForward: return (nextLord(after: parentLord, in: orderedLords, direction: 1), 1)
        case .nextBackward: return (nextLord(after: parentLord, in: orderedLords, direction: 1), -1)
        case .previousForward: return (nextLord(after: parentLord, in: orderedLords, direction: -1), 1)
        case .previousBackward: return (nextLord(after: parentLord, in: orderedLords, direction: -1), -1)
        }
    }

    static func nextLord(after lord: GrahaId, in orderedLords: [GrahaId], direction: Int) -> GrahaId {
        guard let index = orderedLords.firstIndex(of: lord) else { return lord }
        let next = FixNumber.withinRange_ExcludeUpper(index + direction, lower: 0, upper: orderedLords.count)
        return orderedLords[next]
    }

 // MARK: - Seeding (maha starting lord + back-dated offset)

 /// Resolves the maha starting lord and its (negative) back-dated start offset
 /// for the nakshatra/element seeding modes.
    static func start(
        seeding: NakshatraDasaDefinition.Seeding,
        seed: Degree,
        seedStar: Int,
        tithiIndex: Int,
        ring: NakshatraDasaLordCycle,
        elapsedFractionOverride: Double? = nil
    ) throws -> (lord: GrahaId, offset: Double) {
        let orderedLords = ring.ordered.map(\.lord)
        switch seeding {
        case .nakshatraCyclic, .nakshatraGrouped:
            let mapping = starLordMap(seeding: seeding, seedStar: seedStar, orderedLords: orderedLords)
            let nak = Int(seed.value / oneStar) + 1
            guard let lord = mapping[nak] else { throw DasaCalculationError.missingSeedLord(nak) }
            let remainder = seed.value - Double(nak - 1) * oneStar
            return (lord, -(remainder / oneStar * ring.length(of: lord)))

        case .nakshatraAshtottari:
            let nak = Int(seed.value / oneStar) + 1
            let segments = ashtottariSegments(seedStar: seedStar, orderedLords: orderedLords)
            guard let segment = segments.first(where: { stars(from: $0.range.start, to: $0.range.end).contains(nak) }) else {
                throw DasaCalculationError.missingSeedLord(nak)
            }
            let startDegree = Double(segment.range.start - 1) * oneStar
            var planetLongitude = seed.value
            if segment.range.end < segment.range.start, planetLongitude < startDegree {
                planetLongitude += 360.0
            }
            let span = Double(stars(from: segment.range.start, to: segment.range.end).count) * oneStar
            let elapsed = ((planetLongitude - startDegree) / span) * ring.length(of: segment.lord)
            return (segment.lord, -elapsed)

        case .vimsottariAdhipati:
            let nak = Int(seed.value / oneStar)
            let remainder = seed.value - Double(nak) * oneStar
 // Anchor the nakshatra→adhipati rotation to Ketu (the Ashwini lord)
 // wherever it sits in the ring, so the maha lord is correct
 // regardless of the ring's starting rotation. `seedStar` keeps its
 // JHora-relative shift (default 3 is the neutral natural-lord value).
            let ketuIndex = orderedLords.firstIndex(of: .kethu) ?? 0
            let index = FixNumber.withinRange_ExcludeUpper(ketuIndex + nak - seedStar + 3, lower: 0, upper: orderedLords.count)
            let lord = orderedLords[index]
            return (lord, -(remainder / oneStar * ring.length(of: lord)))

        case .element(let source, let span, let lordByElement):
            let offset = source == .tithi ? tithiIndex : 1
            let elementNumber = FixNumber.withinRange(
                Int(seed.value / span) + offset,
                lower: 1,
                upper: Int((360.0 / span).rounded())
            )
            guard let lord = lordByElement[elementNumber] else {
                throw DasaCalculationError.missingSeedLord(elementNumber)
            }
            let elapsedFraction = elapsedFractionOverride ?? seed.value.truncatingRemainder(dividingBy: span) / span
            return (lord, -(elapsedFraction * ring.length(of: lord)))
        }
    }

    private static func starLordMap(
        seeding: NakshatraDasaDefinition.Seeding,
        seedStar: Int,
        orderedLords: [GrahaId]
    ) -> [Int: GrahaId] {
        switch seeding {
        case .nakshatraCyclic(let seedLord, let direction):
            guard let seedIndex = orderedLords.firstIndex(of: seedLord) else { return [:] }
            var mapping: [Int: GrahaId] = [:]
            var star = seedStar - 1
            var lordIndex = seedIndex
            for _ in 0..<27 {
                mapping[star + 1] = orderedLords[lordIndex]
                star = FixNumber.withinRange_ExcludeUpper(star + direction, lower: 0, upper: 27)
                lordIndex = FixNumber.withinRange_ExcludeUpper(lordIndex + 1, lower: 0, upper: orderedLords.count)
            }
            return mapping
        case .nakshatraGrouped(let groups):
            var mapping: [Int: GrahaId] = [:]
            var star = seedStar
            for group in groups {
                for _ in 0..<group.starCount {
                    mapping[star == 0 ? 27 : star] = group.lord
                    star = (star + 1) % 28
                }
            }
            return mapping
        default:
            return [:]
        }
    }

    private static func ashtottariSegments(
        seedStar: Int,
        orderedLords: [GrahaId]
    ) -> [(lord: GrahaId, range: (start: Int, end: Int))] {
        let counts = [4, 3, 4, 3, 3, 3, 4, 3]
        var result: [(lord: GrahaId, range: (start: Int, end: Int))] = []
        var star = seedStar
        for (index, lord) in orderedLords.enumerated() {
            let start = star
            let end = FixNumber.withinRange(star + (counts[safe: index] ?? 0) - 1, lower: 1, upper: 27)
            result.append((lord, (start, end)))
            star = FixNumber.withinRange(end + 1, lower: 1, upper: 27)
        }
        return result
    }

    private static func stars(from start: Int, to end: Int) -> [Int] {
        var result = [start]
        var cursor = start
        while cursor != end {
            cursor = FixNumber.withinRange(cursor + 1, lower: 1, upper: 27)
            result.append(cursor)
        }
        return result
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
