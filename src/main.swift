import Foundation
import Mastrology

// Dev runner: run a query-search over a date range and write a report.
// Every step — build, run, render, write — is spelled out below.

let place = Places.defaultPlace
let start = Moment(2024, 1, 1, 0, 0, 0, place)
let end = Moment(2024, 12, 31, 0, 0, 0, place)

let query = "jupiter aspects moon and  saturn is not retrograde"

// Build the report straight from the query — it runs the single scan internally.
let report = try await QuerySearchReport(
    query: query,
    from: start,
    to: end,
    options: SearchOptions(step: .days(1), sort: .byPeakCloseness),
    showTrace: true
)

// Inspect the plan and the rendered text report from that one scan.
print(report.explanation.plan.description)
print("")
print(report.rendered())

// Write Markdown + HTML alongside the package.
let outputDir = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()      // src/
    .deletingLastPathComponent()      // package root
    .appendingPathComponent("outputs", isDirectory: true)
    .appendingPathComponent("search-report-output", isDirectory: true)
try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

let mdURL = outputDir.appendingPathComponent("search.md")
let htmlURL = outputDir.appendingPathComponent("search.html")
try report.writeMarkdown(to: mdURL)
try report.writeHTML(to: htmlURL, mode: .visual)

print("""

Found \(report.results.count) result(s).
Wrote report to:
- \(mdURL.path)
- \(htmlURL.path)

""")
