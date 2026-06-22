// Validation for Batch 12 (Nadi Bhrigu Bindu). Pins the forward-midpoint
// semantics, including the wrap behaviour that distinguishes it from a naive
// average.

import Testing
@testable import Mastrology

@Suite("Nadi — Bhrigu Bindu")
struct BhriguBinduTests {

    private func graha(_ id: GrahaId, tropical: Double, sidereal: Double) -> VedicGraha {
        VedicGraha(
            id,
            tropical: Position(longitude: tropical),
            sidereal: Position(longitude: sidereal)
        )
    }

    private func longitude(
        moon: Double,
        rahu: Double,
        ring: (BhriguBindu) -> ZodiacCoordinate = { $0.sidereal }
    ) -> Degree {
        let bindu = BhriguBindu(
            moon: graha(.moon, tropical: moon, sidereal: moon),
            rahu: graha(.rahu, tropical: rahu, sidereal: rahu)
        )
        return ring(bindu).longitude
    }

    @Test("Midpoint of a simple forward arc")
    func simpleArc() {
 // Rahu 10°, Moon 50° → forward arc 40°, half 20°, +Rahu = 30°.
        let b = longitude(moon: 50.0, rahu: 10.0)
        #expect(abs(b.value - 30.0) < 1e-6)
    }

    @Test("Forward arc wraps across 0° (not the shortest arc)")
    func wrapsForward() {
 // Rahu 350°, Moon 10° → forward arc 20°, half 10°, +Rahu = 360° → 0°.
        let b = longitude(moon: 10.0, rahu: 350.0)
        #expect(abs(b.value - 0.0) < 1e-6)
    }

    @Test("Direction matters: swapping Moon and Rahu gives the opposite point")
    func directional() {
 // Rahu 50°, Moon 10° → forward arc 320°, half 160°, +Rahu = 210°.
        let b = longitude(moon: 10.0, rahu: 50.0)
        #expect(abs(b.value - 210.0) < 1e-6)
    }

    @Test("Coincident Moon and Rahu collapse to that longitude")
    func coincident() {
        let b = longitude(moon: 123.45, rahu: 123.45)
        #expect(abs(b.value - 123.45) < 1e-6)
    }

    @Test("Dual coordinate path preserves tropical and sidereal Reference BodyLongitude behavior")
    func dualCoordinate() {
        let b = BhriguBindu(
            moon: graha(.moon, tropical: 50.0, sidereal: 10.0),
            rahu: graha(.rahu, tropical: 10.0, sidereal: 50.0)
        )

        #expect(abs(b.tropical.longitude.value - 30.0) < 1e-6)
        #expect(abs(b.sidereal.longitude.value - 210.0) < 1e-6)
    }

    @Test("Calculated body updates both longitudes like the reference point")
    func calculatedBody() {
        let b = BhriguBindu(
            moon: graha(.moon, tropical: 50.0, sidereal: 10.0),
            rahu: graha(.rahu, tropical: 10.0, sidereal: 50.0)
        )

        #expect(b.code == "bhriguBindu")
        #expect(b.name == "Bhrigu Bindu")
        #expect(abs(b.tropical.longitude.value - 30.0) < 1e-6)
        #expect(abs(b.sidereal.longitude.value - 210.0) < 1e-6)
    }
}
