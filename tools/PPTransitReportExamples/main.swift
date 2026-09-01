import Foundation
import Mastrology

private var defaultOutputURL: URL {
    URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent() // tools/PPTransitReportExamples
        .deletingLastPathComponent() // tools
        .deletingLastPathComponent() // repo root
        .appendingPathComponent("outputs", isDirectory: true)
        .appendingPathComponent("analysis-reports", isDirectory: true)
}

func log(_ message: String) {
    FileHandle.standardError.write(Data("\(message)\n".utf8))
}

let outputURL: URL
if CommandLine.arguments.count > 1 {
    outputURL = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
} else {
    outputURL = defaultOutputURL
}

do {
    log("Writing PP transit analysis reports to \(outputURL.path)")
    let written = try PPTransitReportWriter.writeAll(to: outputURL) { stem in
        log("- \(stem)")
    }
    print("Wrote \(written.count) report files to:")
    print(outputURL.path)
    for url in written {
        print("- \(url.lastPathComponent)")
    }
} catch {
    log("Failed to write PP transit reports: \(error)")
    Foundation.exit(1)
}
