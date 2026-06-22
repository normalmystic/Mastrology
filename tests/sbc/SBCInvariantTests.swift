// Structural invariants for the Sarvato Bhadra Chakra vedha tables.
//
// JHora has no SBC vedha expected values (its Sarvatobadra is a UI grid only), and the
// star/sign tables were transcribed from the `Graha.StarVedhas/SignVedhas`
// switch. To guard against transcription error *without* re-checking against the
// same source (which would be circular), these tests assert geometric properties
// the chakra must satisfy by construction:
//
// • Front vedha is an involution: if A front-afflicts B then B front-afflicts A.
// • Left and right vedhas are mutual inverses: if A right-afflicts B then B
// left-afflicts A (the chakra is mirror-symmetric across its diagonal).
//
// A single mistyped star in either table breaks one of these, so passing all 28
// stars is strong independent evidence the tables are internally consistent.

import Testing
@testable import Mastrology

@Suite("SBC vedha — structural invariants")
struct SBCInvariantTests {

    private let strategy = SBCStrategy()
    private let stars = Nakshatra28.Name.allCases.filter { $0 != .Unknown }

 // Motions chosen so `direction(...)` yields each vedha kind.
    private func front(_ s: Nakshatra28.Name) -> Nakshatra28.Name? {
        strategy.afflictedStar(from: s, motion: .normal, isNode: false)
    }
    private func left(_ s: Nakshatra28.Name) -> Nakshatra28.Name? {
        strategy.afflictedStar(from: s, motion: .fastOrSlow, isNode: false)
    }
    private func right(_ s: Nakshatra28.Name) -> Nakshatra28.Name? {
        strategy.afflictedStar(from: s, motion: .retrograde, isNode: false)
    }

    @Test("Front vedha is an involution across all 28 stars")
    func frontInvolution() {
        for a in stars {
            guard let b = front(a) else {
                Issue.record("\(a) has no front vedha"); continue
            }
            #expect(front(b) == a, "\(a) front→\(b), but \(b) front→\(String(describing: front(b)))")
        }
    }

    @Test("Right vedha is the inverse of left vedha across all 28 stars")
    func leftRightInverse() {
        for a in stars {
            guard let b = right(a) else {
                Issue.record("\(a) has no right vedha"); continue
            }
            #expect(left(b) == a, "\(a) right→\(b), but \(b) left→\(String(describing: left(b)))")
        }
    }

    @Test("Every star casts a distinct star in each of the three directions")
    func directionsDistinct() {
        for a in stars {
            let f = front(a), l = left(a), r = right(a)
            #expect(f != nil && l != nil && r != nil, "\(a) missing a vedha direction")
            #expect(Set([f, l, r]).count == 3, "\(a) repeats a target across directions")
        }
    }
}
