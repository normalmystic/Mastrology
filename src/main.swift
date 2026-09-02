import Foundation
import Mastrology

// Dev runner: generate JHora-compatible ASCII horoscope dumps for parity testing.
// Writes chart_data + divisionals text files under outputs/jhora-parity-output/.

let place = Place("Porbandar", longitude: 69.8167, latitude: 21.6167, timezoneOffsetHours: 4.6544)
let moment = Moment(1869, 10, 2, 7, 20, 0, place)
let options = VedicCalculationOptions()
options.applyJHoraAuthorPreset()
let ctx = VedicContext(options: options, place: place)
let canvas = JHoraCanvas(name: "Mahatma Gandhi", for: moment, vedicContext: ctx)

let chartData = canvas.chartDataText()
let divisionals = canvas.divisionalsText()

// Write outputs alongside the package, like main_backup.swift does.
let outputDir = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()      // src/
    .deletingLastPathComponent()      // package root
    .appendingPathComponent("outputs", isDirectory: true)
    .appendingPathComponent("jhora-parity-output", isDirectory: true)
try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

let chartURL = outputDir.appendingPathComponent("chart_data.txt")
let divURL = outputDir.appendingPathComponent("divisionals.txt")
try chartData.write(to: chartURL, atomically: true, encoding: .utf8)
try divisionals.write(to: divURL, atomically: true, encoding: .utf8)

print("""
Wrote JHora parity dumps to:
- \(chartURL.path) (\(chartData.count) chars, \(chartData.components(separatedBy: "\n").count) lines)
- \(divURL.path) (\(divisionals.count) chars, \(divisionals.components(separatedBy: "\n").count) lines)

""")
