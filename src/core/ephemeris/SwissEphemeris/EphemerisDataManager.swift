import Foundation
import CSwissEphemeris

/// Utility class for setting the path to the ephemeris files.
public final class EphemerisDataManager {

    public struct CurrentFileData: Equatable, Sendable {
        public let index: Int
        public let filePath: String
        public let startJulianDay: Double
        public let endJulianDay: Double
        public let ephemerisNumber: Int
    }

 /// Directory containing Swiss Ephemeris data files inside `Bundle.module`.
    public static var ephemerisDirectoryPath: String? {
        if let url = Bundle.module.url(forResource: "ast_list", withExtension: "txt") {
            return url.deletingLastPathComponent().path
        }
        guard let base = Bundle.module.resourcePath else { return nil }
        return (base as NSString).appendingPathComponent("EphemerisData")
    }

 /// Sets the ephemeris path for Swiss Ephemeris.
    public static func loadFiles() {
        guard let path = ephemerisDirectoryPath else { return }
        path.withCString { swe_set_ephe_path(strdup($0)) }
    }

 /// Returns the Swiss Ephemeris files opened by the current thread after a
 /// calculation. Useful for proving that `.se1` data, not a fallback, was used.
    public static func currentFileData() -> [CurrentFileData] {
        (0...4).compactMap { index in
            let start = UnsafeMutablePointer<Double>.allocate(capacity: 1)
            let end = UnsafeMutablePointer<Double>.allocate(capacity: 1)
            let ephemerisNumber = UnsafeMutablePointer<Int32>.allocate(capacity: 1)
            defer {
                start.deallocate()
                end.deallocate()
                ephemerisNumber.deallocate()
            }

            start.initialize(to: 0)
            end.initialize(to: 0)
            ephemerisNumber.initialize(to: 0)

            guard let file = swe_get_current_file_data(Int32(index), start, end, ephemerisNumber) else {
                return nil
            }

            let path = String(cString: file)
            guard !path.isEmpty else { return nil }
            return CurrentFileData(index: index,
                                   filePath: path,
                                   startJulianDay: start.pointee,
                                   endJulianDay: end.pointee,
                                   ephemerisNumber: Int(ephemerisNumber.pointee))
        }
    }
}
