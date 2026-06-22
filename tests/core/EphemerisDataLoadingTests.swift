import Foundation
import Testing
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
    }
}
