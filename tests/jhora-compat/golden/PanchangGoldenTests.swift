// GOLDEN values from JHora: tests/pvr_tests.py::chapter_1_tests
// (book exercises from "Vedic Astrology – An Integrated Approach" by PVR Rao)
//
// These validate the Tithi / PanchangYoga against an *independent* expected values
// (JHora's book values), not just against the reference source they were from.

import Foundation
import Testing
@testable import Mastrology

@Suite("Panchang — JHora book golden values")
struct PanchangGoldenTests {

 // Helper to build a longitude from sign-index (0 = Aries) + d°m'.
    private func lon(_ sign: Int, _ deg: Int, _ min: Double) -> Degree {
        Degree(Double(sign) * 30 + Double(deg) + min / 60.0)
    }

    @Test("Tithi — Exercise 3: Moon 12°45′ Leo, Sun 28°13′ Cp → tithi 17")
    func tithiExercise3() {
 // JHora: int(((4*30+12+45/60) - (9*30+28+13/60) + 360) % 360 / 12) + 1 == 17
        let moon = lon(4, 12, 45)
        let sun = lon(9, 28, 13)
        #expect(Tithi(sun: sun, moon: moon).number == 17)
    }

    @Test("Yoga — Example 3: Sun 23°50′ Cp, Moon 17°20′ Li → yoga 10")
    func yogaExample3() {
 // JHora: int((9*30+23+50/60 + 6*30+17+20/60 - 360) / (13+20/60)) + 1 == 10
        let sun = lon(9, 23, 50)
        let moon = lon(6, 17, 20)
        #expect(PanchangYoga(sun: sun, moon: moon).number == 10)
    }

    @Test("Yoga — Exercise 4: Moon 14°43′ Leo, Sun 28°13′ Cp → yoga 6")
    func yogaExercise4() {
 // JHora: int((4*30+14+43/60 + 9*30+28+13/60 - 360) / (13+20/60)) + 1 == 6
        let moon = lon(4, 14, 43)
        let sun = lon(9, 28, 13)
        #expect(PanchangYoga(sun: sun, moon: moon).number == 6)
    }
}
