import Foundation
import Mastrology

private var defaultOutputURL: URL {
    URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent() // tools/ReportExamples
        .deletingLastPathComponent() // tools
        .deletingLastPathComponent() // repo root
        .appendingPathComponent("outputs", isDirectory: true)
        .appendingPathComponent("horos-output", isDirectory: true)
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
    log("Writing report examples to \(outputURL.path)")
    var written = try ReportPrintExamples.writeAll(to: outputURL, progress: { stem in
        log("- \(stem).md")
    })
    let diagnostics = KPDiagnosticsReport(display: DisplayContext())
    let diagnosticsMarkdownURL = outputURL.appendingPathComponent("kp-diagnostics.md")
    let diagnosticsHTMLURL = outputURL.appendingPathComponent("kp-diagnostics.html")

    log("- kp-diagnostics.md")
    written.append(diagnosticsMarkdownURL)
    written.append(contentsOf: try diagnostics.writeMarkdown(to: diagnosticsMarkdownURL, includeSubSubs: false))
    written.append(try diagnostics.writeHTML(to: diagnosticsHTMLURL, mode: .print, includeSubSubs: false))

    print("Wrote \(written.count) report files/assets to:")
    print(outputURL.path)
    for url in written {
        print("- \(url.path)")
    }
} catch {
    log("Failed to write report examples: \(error)")
    Foundation.exit(1)
}