// Validation for Batch 11 (SBC vedha). The refactor turned per-nakshatra
// switches into tables, so these tests pin the direction logic, a sampling of
// the transcribed star/sign vedhas, table completeness, and star dristi.

import Testing
@testable import Mastrology

@Suite("SBC — vedha direction, tables & star dristi")
struct SBCVedhaTests {
    private let strategy = SBCStrategy()

    @Test("Vedha direction follows motion and node status")
    func direction() {
        #expect(strategy.direction(motion: .normal, isNode: false) == .front)
        #expect(strategy.direction(motion: .fastOrSlow, isNode: false) == .left)
        #expect(strategy.direction(motion: .retrograde, isNode: false) == .right)
 // Nodes always cast a right vedha regardless of motion.
        #expect(strategy.direction(motion: .normal, isNode: true) == .right)
        #expect(strategy.direction(of: .rahu, motion: .normal) == .right)
    }

    @Test("Star vedhas match the reference switch for sampled stars")
    func starVedhas() {
        #expect(strategy.afflictedStar(from: .Aswini, motion: .normal, isNode: false) == .PoorvaPhalguni)
        #expect(strategy.afflictedStar(from: .Aswini, motion: .retrograde, isNode: false) == .Jyestha)
        #expect(strategy.afflictedStar(from: .Aswini, motion: .fastOrSlow, isNode: false) == .Rohini)
        #expect(strategy.afflicts(star: .Rohini, motion: .normal, isNode: false, target: .Abhijit))
        #expect(strategy.starVedhaType(from: .Aswini, motion: .normal, isNode: false, on: .PoorvaPhalguni) == .front)
        #expect(strategy.starVedhaType(from: .Aswini, motion: .normal, isNode: false, on: .Rohini) == .none)
    }

    @Test("Sign vedhas match the reference switch and respect direction")
    func signVedhas() {
        #expect(strategy.afflictedSigns(from: .Aswini, motion: .retrograde, isNode: false) == [.pisces, .sagittarius])
 // Aswini only casts a sign vedha when its vedha is to the right.
        #expect(strategy.afflictedSigns(from: .Aswini, motion: .normal, isNode: false).isEmpty)
 // Stars marked "nothing to add" never cast a sign vedha.
        for motion in [GrahaMotion.normal, .fastOrSlow, .retrograde] {
            #expect(strategy.afflictedSigns(from: .Aridra, motion: motion, isNode: false).isEmpty)
            #expect(strategy.afflictedSigns(from: .Hasta, motion: motion, isNode: false).isEmpty)
        }
    }

    @Test("Every one of the 28 stars has a complete star-vedha row")
    func starTableComplete() {
        let stars = (1...28).map { Nakshatra28.Name(rawValue: $0)! }
        for star in stars {
            for dir in [VedhaType.front, .left, .right] {
                let motion: GrahaMotion = dir == .front ? .normal : (dir == .left ? .fastOrSlow : .retrograde)
                #expect(strategy.afflictedStar(from: star, motion: motion, isNode: false) != nil)
            }
        }
    }

    @Test("Star dristi: universal 7th plus planet-specific aspects")
    func starDristi() {
 // 15 stars away is the universal opposition aspect for any planet.
        let target15 = Nakshatra28.Name(rawValue: ((1 + 14 - 1) % 28) + 1)!
        #expect(strategy.starDristiNumber(of: .mars, from: .Aswini, to: target15) == 15)
 // Saturn's special 3rd; Sun does not share it → 0.
        let target3 = Nakshatra28.Name(rawValue: 3)!
        #expect(strategy.starDristiNumber(of: .saturn, from: .Aswini, to: target3) == 3)
        #expect(strategy.starDristiNumber(of: .sun, from: .Aswini, to: target3) == 0)
        #expect(strategy.starDristiNumber(of: .jupiter, from: .Aswini, to: target3) == 0)
 // Uranus mirrors Saturn.
        #expect(strategy.starDristiNumber(of: .uranus, from: .Aswini, to: target3) == 3)
    }

    @Test("starsBetween wraps on the 28-ring and is 1-based")
    func starsBetween() {
        #expect(Nakshatra28.starsCount(from: .Aswini, to: .Aswini) == 1)
        #expect(Nakshatra28.starsCount(from: .Aswini, to: .Bharani) == 2)
        #expect(Nakshatra28.starsCount(from: .Revati, to: .Aswini) == 2) // 28 → 1 wraps
    }

    @Test("Nakshatra28 longitude mapping includes Abhijit")
    func nakshatra28LongitudeMapping() {
        #expect(Nakshatra28(longitude: Degree(0)).code == .Aswini)
        #expect(Nakshatra28(longitude: Degree(270 + 6.0 + 40.0 / 60.0)).code == .Abhijit)
        #expect(Nakshatra28(longitude: Degree(270 + 10.0 + 53.0 / 60.0 + 20.0 / 3600.0)).code == .Abhijit)
        #expect(Nakshatra28(longitude: Degree(281)).code == .Sravana)
    }

    @Test("Nakshatra28 lord lookup Mirrors the reference Lookup.LordOfNakshatra28")
    func nakshatra28LordLookup() {
        #expect(Nakshatra28.lord(of: .Aswini) == .kethu)
        #expect(Nakshatra28.lord(of: .UttaraShada) == .sun)
        #expect(Nakshatra28.lord(of: .Abhijit) == .moon)
        #expect(Nakshatra28.lord(of: .Sravana) == .mars)
    }

    @Test("SetupOccupiedStar28 assigns displayed 28-star positions")
    func setupOccupiedStar28() {
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: VedicContext()
        )
        h.add(VedicGraha(.moon, tropical: Position(longitude: 0), sidereal: Position(longitude: 0)))
        h.add(VedicGraha(.mars, tropical: Position(longitude: 0), sidereal: Position(longitude: 0)))
        h.add(VedicGraha(.sun, tropical: Position(longitude: 276.75), sidereal: Position(longitude: 281.0)))

        #expect(SetupOccupiedStar28()(&h, with: DisplayContext()))

        let sun = h.graha(.sun)
        let tropicalStar = sun?.tropical.star as? Nakshatra28
        let siderealStar = sun?.sidereal.star as? Nakshatra28

        #expect(tropicalStar?.code == .Abhijit)
        #expect(tropicalStar?.name == "Abhijit")
        #expect(tropicalStar?.abbr == "Abhiji")
        #expect(tropicalStar?.lord?.code == .moon)
        #expect(siderealStar?.code == .Sravana)
        #expect(siderealStar?.lord?.code == .mars)
    }

    @Test("SBCStrategy generates concrete SBC bodies with 28-star occupancy")
    func strategyGeneratesSBCBodies() throws {
        let h = strategy.generate(for: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))

        #expect(h.grahas.count == 10)

        let sun = try #require(h.graha(.sun) as? SBCGraha)
        let lagna = try #require(h.graha(.lagna) as? SBCGraha)

        #expect(sun.sidereal.star is Nakshatra28)
        #expect(!(sun.sidereal.star is Nakshatra27))
        #expect(sun.star28.code != .Unknown)
        #expect((1...4).contains(sun.nakshatraPada))
        #expect(lagna.sidereal.star is Nakshatra28)
    }

    @Test("SBCCanvas populates 28-star positions and SBC grid labels")
    func sbcCanvasPopulatesStar28() {
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: VedicContext()
        )
        h.add(VedicGraha(.moon, tropical: Position(longitude: 0), sidereal: Position(longitude: 0)))
        h.add(VedicGraha(.mars, tropical: Position(longitude: 0), sidereal: Position(longitude: 0)))
        h.add(VedicGraha(.sun, tropical: Position(longitude: 276.75), sidereal: Position(longitude: 281.0)))

        let canvas = SBCCanvas(h, with: DisplayContext())
        let sun = canvas.h.graha(.sun)
        let tropicalStar = sun?.tropical.star as? Nakshatra28
        let siderealStar = sun?.sidereal.star as? Nakshatra28

        #expect(canvas.consonents.text(at: 2) == "Krittika")
        #expect(tropicalStar?.code == .Abhijit)
        #expect(siderealStar?.code == .Sravana)
        #expect(canvas.bodies(in: .Sravana).count == 1)

        let sunVedha = canvas.starVedhas.first { $0.graha == .sun }
        #expect(sunVedha?.sourceStar == .Sravana)
        #expect(sunVedha?.targetStar == .Krittika)
        #expect(sunVedha?.vedha == .front)
        #expect(canvas.starVedhas(on: .Krittika).contains { $0.graha == .sun })
    }

    @Test("SBCCanvas calculates sign vedhas from planet stars")
    func sbcCanvasCalculatesSignVedhas() {
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: VedicContext()
        )
        h.add(SBCGraha(.saturn, tropical: Position(longitude: 0, speed: -1), sidereal: Position(longitude: 0, speed: -1)))

        let canvas = SBCCanvas(h, with: DisplayContext())

        #expect(canvas.signVedhas.count == 2)
        #expect(Set(canvas.signVedhas.map(\.targetSign)) == [.pisces, .sagittarius])
        #expect(canvas.signVedhas.allSatisfy { $0.graha == .saturn && $0.sourceStar == .Aswini && $0.vedha == .right })
        #expect(canvas.signVedhas(on: .pisces).contains { $0.graha == .saturn })
    }

    @Test("SBCCanvas can generate from SBCStrategy directly")
    func sbcCanvasGeneratesWithDefaultStrategy() throws {
        let canvas = SBCCanvas(for: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace), with: DisplayContext())
        let moon = try #require(canvas.h.graha(.moon) as? SBCGraha)

        #expect(moon.sidereal.star is Nakshatra28)
        #expect(canvas.consonents.cells.count == 81)
    }
}
