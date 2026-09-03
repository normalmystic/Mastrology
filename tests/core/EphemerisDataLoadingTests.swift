import Foundation
import Testing
import CSwissEphemeris
@testable import Mastrology

@Suite("Swiss Ephemeris data loading")
struct EphemerisDataLoadingTests {

    @Test("Natal pipeline opens packaged Swiss Ephemeris data files")
    func natalPipelineOpensPackagedDataFiles() {
        let place = Place("Chennai", longitude: 80.2785, latitude: 13.0878)
        let moment = Moment(1996, 12, 7, 10, 34, 0, place)

        _ = VedicCalc().generate(for: moment)

        let files = EphemerisDataManager.currentFileData()
        #expect(!files.isEmpty)
        #expect(files.contains { $0.filePath.contains("EphemerisData") })
        #expect(files.contains { $0.filePath.hasSuffix(".se1") })
        #expect(files.allSatisfy { FileManager.default.fileExists(atPath: $0.filePath) })
        // Real .se1 data has a non-zero JD range; Moshier fallback reports 0.0.
        #expect(files.contains { $0.startJulianDay != 0 && $0.endJulianDay != 0 })
    }

    @Test("Without bundled data, Swiss Eph falls back to Moshier (no real .se1 data)")
    func noRealDataWithoutBundledFiles() {
        // Reset Swiss Ephemeris state so prior tests' loaded files don't leak.
        swe_close()

        // Point at a non-existent directory so Swiss Eph can't find any .se1
        // files and falls back to the built-in Moshier ephemeris.
        let bogusPath = "/tmp/nonexistent-ephe-\(UUID().uuidString)"
        bogusPath.withCString { swe_set_ephe_path(strdup($0)) }

        var xx = [Double](repeating: 0, count: 6)
        var serr = [CChar](repeating: 0, count: 256)
        let jd: Double = 2460630.5 // ~2026-01-01
        _ = swe_calc_ut(jd, 0, 2, &xx, &serr) // SEFLG_SWIEPH = 2

        // Swiss Eph may report a constructed file path, but in Moshier fallback
        // the JD range is 0.0 and the file doesn't exist on disk.
        let files = EphemerisDataManager.currentFileData()
        let realFiles = files.filter {
            $0.startJulianDay != 0 && $0.endJulianDay != 0
            && FileManager.default.fileExists(atPath: $0.filePath)
        }
        #expect(realFiles.isEmpty)

        // Restore the ephemeris path for subsequent tests on this thread.
        EphemerisDataManager.loadFiles()
    }

    @Test("Positive test assertions would fail without bundled EphemerisData")
    func positiveTestAssertionsFailWithoutBundledData() {
        // Simulate the exact scenario where EphemerisData is not bundled:
        // reset Swiss Eph and point at a non-existent directory, then calculate
        // the same date used by the positive test.
        swe_close()
        let bogusPath = "/tmp/nonexistent-ephe-\(UUID().uuidString)"
        bogusPath.withCString { swe_set_ephe_path(strdup($0)) }

        var xx = [Double](repeating: 0, count: 6)
        var serr = [CChar](repeating: 0, count: 256)
        let jd: Double = 2450449.5 // 1996-12-07 ~ the positive test's moment
        _ = swe_calc_ut(jd, 0, 2, &xx, &serr) // SEFLG_SWIEPH = 2

        let files = EphemerisDataManager.currentFileData()

        // Every assertion from the positive test MUST be false here, proving
        // the positive test is not vacuous — it would fail without bundled data.
        #expect(files.allSatisfy { !$0.filePath.contains("EphemerisData") })
        #expect(files.allSatisfy { $0.startJulianDay == 0 || $0.endJulianDay == 0 })
        #expect(files.allSatisfy { !FileManager.default.fileExists(atPath: $0.filePath) })

        // Restore for subsequent tests.
        EphemerisDataManager.loadFiles()
    }
}
