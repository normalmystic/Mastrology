import Foundation
import Mastrology

func log(_ message: String) {
    FileHandle.standardError.write(Data("\(message)\n".utf8))
}

let outputURL: URL
if CommandLine.arguments.count > 1 {
    outputURL = URL(fileURLWithPath: CommandLine.arguments[1])
} else {
    outputURL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .appendingPathComponent("reports-output", isDirectory: true)
        .appendingPathComponent("examples", isDirectory: true)
}

do {
    log("Writing report examples to \(outputURL.path)")
    let written = try ReportPrintExamples.writeAll(to: outputURL, progress: { stem in
        log("- \(stem).md")
    })

    print("Wrote \(written.count) report files/assets to:")
    print(outputURL.path)
    for url in written {
        print("- \(url.path)")
    }
} catch {
    log("Failed to write report examples: \(error)")
    Foundation.exit(1)
}
