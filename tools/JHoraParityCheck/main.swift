import Foundation
import Mastrology

struct FlagVariant {
    let name: String
    let truePositions: Bool
    let includeNutation: Bool
    let includeAberration: Bool
    let includeDeflection: Bool
}

struct Options {
    var chartJSONPath: String?
    var year = 1869
    var month = 10
    var day = 2
    var hour = 2
    var minute = 40
    var second = 44
    var longitude = 69.8166666667
    var latitude = 21.6166666667
    var timezoneAbbr = "GMT"
    var ayanamsa: AyanamshaType = .trueLahiri
    var planetToleranceArcseconds = 1.0
    var includeFlagSweep = false
    var includeVargaSweep = false
    var sweepAyanamsas = false
    var sweepAyanamsasDir: String?
}

enum CLIError: Error, CustomStringConvertible {
    case missingValue(String)
    case badArgument(String)
    case badJSON(String)

    var description: String {
        switch self {
        case .missingValue(let flag): return "Missing value for \(flag)"
        case .badArgument(let message): return message
        case .badJSON(let message): return "Bad chart.json: \(message)"
        }
    }
}

let standardBodies: [(name: String, id: GrahaId)] = [
    ("Lagna", .lagna),
    ("Sun", .sun),
    ("Moon", .moon),
    ("Mars", .mars),
    ("Mercury", .mercury),
    ("Jupiter", .jupiter),
    ("Venus", .venus),
    ("Saturn", .saturn),
    ("Rahu", .rahu),
    ("Ketu", .kethu),
]

let signs = [
    "Aries", "Taurus", "Gemini", "Cancer", "Leo", "Virgo",
    "Libra", "Scorpio", "Sagittarius", "Capricorn", "Aquarius", "Pisces",
]

let chartMap: [(jhoraName: String, swift: DivisionalChart)] = [
    ("Rasi (D1)", .rasi),
    ("Hora (D2)", .horaJHora),
    ("Drekkana (D3)", .drekkanaJHora),
    ("Chaturthamsa (D4)", .chaturthamsa),
    ("Panchamsa (D5)", .panchamsa),
    ("Shashthamsa (D6)", .shashthamsa),
    ("Saptamsa (D7)", .saptamsaJHora),
    ("Ashtamsa (D8)", .ashtamsa),
    ("Navamsa (D9)", .navamsa),
    ("Dasamsa (D10)", .dasamsaJHora),
    ("Rudramsa (D11)", .rudramsa),
    ("Dwadasamsa (D12)", .dwadasamsa),
    ("Shodasamsa (D16)", .shodasamsaJHora),
    ("Vimsamsa (D20)", .vimsamsa),
    ("Siddhamsa (D24)", .chaturvimsamsaJHora),
    ("Nakshatramsa (D27)", .nakshatramsa),
    ("Trimsamsa (D30)", .trimsamsa),
    ("Khavedamsa (D40)", .khavedamsa),
    ("Akshavedamsa (D45)", .akshavedamsa),
    ("Shashtiamsa (D60)", .shashtyamsaJHora),
    ("Ashtottaramsa (D108)", .ashtottaramsaJHora),
]

// JHora `UserSelectedAyanamsa` index → (folder name, Mastrology AyanamshaType?).
// nil means the ayanamsa has no Mastrology equivalent — the JHora dump is still
// generated for reference, but parity is skipped. See JHoraInternals.md §2 and
// tools/JHoraParityCheck/scripts/generate_ayanamsa_dumps.sh.
let ayanamsaSweepMap: [(idx: Int, folder: String, type: AyanamshaType?)] = [
    (0,  "00_Traditional_Lahiri",          .lahiri),
    (1,  "01_Jagannatha",                  .jagannatha),
    (2,  "02_Raman",                       .Raman),
    (3,  "03_Deva-datta",                  .devadatta), // JHora: ephemeris-based precession, epoch 313 AD
    (4,  "04_Krishnamoorthy_KP",           .krishnamurti),
    (5,  "05_Usha-Shashi",                 .Ushashashi),
    (6,  "06_Yukteshwar",                  .Yukteshwar),
    (7,  "07_JN_Bhasin",                   .jnBhasin),
    (8,  "08_Chandra_Hari",                .TrueMula),   // Swiss SE_SIDM_TRUE_MULA = "True Mula (Chandra Hari)"
    (9,  "09_Fagan",                       .FaganBradley),
    (10, "10_Deluce",                      .deluce),
    (11, "11_Djwhal_Khul",                 .djwhalKhul),
    (12, "12_Aldebaran_15Tau0",            .aldebaran15Taurus),
    (13, "13_Galaxy_center_0Sg0",          .galacticCenterZeroSagittarius),
    (14, "14_Hipparchos",                  .hipparchos),
    (15, "15_Sassanian",                   .sassanian),
    (16, "16_Tropical_sayana",             .None),
    (17, "17_True_Lahiri_Chitrapaksha",    .trueLahiri),
    (18, "18_Sri_Surya_Siddhanta",         .suryaSiddhanta),
    (19, "19_Fixed-star_custom",           .customStar(name: ",deCnc", siderealLongitude: 106.0)), // this install: δ Cancri @ 106°
    (20, "20_Rohini-paksha",               .rohiniPaksha),
    (21, "21_Pushya-paksha",               .pushyaPaksha),
]

func usage() -> Never {
    print("""
    Usage:
      swift run JHoraParityCheck [options]
      swift run JHoraParityCheck --chart-json /path/to/chart.json [options]
      swift run JHoraParityCheck --sweep-ayanamsas [DIR]

    Defaults are set for the live JHora Mahatma Gandhi chart:
      tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json
      1869-10-02 02:40:44 UT, Porbandar 69.8166667E 21.6166667N, True Lahiri.

    Options:
      --chart-json PATH
      --date YYYY-MM-DD
      --time HH:MM[:SS]
      --lon DEG
      --lat DEG
      --tz-abbr ABBR              default: GMT
      --ayanamsa trueLahiri|trueChitrapaksha|jagannatha|lahiri|pushyaPaksha|...
      --planet-tolerance ARCSEC   default: 1.0
      --flag-sweep                print planet deltas for common Swiss flag profiles
      --varga-sweep               print alternate divisional-formula mismatch counts
      --sweep-ayanamsas [DIR]     check all ayanamsas/<NN>_<Name>/ subfolders
                                  (default DIR: tools/JHoraParityCheck/sample-data/ayanamsas/)
    """)
    exit(2)
}

func parseOptions() throws -> Options {
    var options = Options()
    let args = Array(CommandLine.arguments.dropFirst())
    var i = 0

    func next(_ flag: String) throws -> String {
        guard i + 1 < args.count else { throw CLIError.missingValue(flag) }
        i += 1
        return args[i]
    }

    while i < args.count {
        let arg = args[i]
        switch arg {
        case "--help", "-h":
            usage()
        case "--chart-json":
            options.chartJSONPath = try next(arg)
        case "--date":
            let parts = try next(arg).split(separator: "-").map(String.init)
            guard parts.count == 3, let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]) else {
                throw CLIError.badArgument("Expected --date YYYY-MM-DD")
            }
            options.year = y; options.month = m; options.day = d
        case "--time":
            let parts = try next(arg).split(separator: ":").map(String.init)
            guard (2...3).contains(parts.count),
                  let h = Int(parts[0]), let m = Int(parts[1]) else {
                throw CLIError.badArgument("Expected --time HH:MM[:SS]")
            }
            options.hour = h; options.minute = m
            options.second = parts.count == 3 ? (Int(parts[2]) ?? 0) : 0
        case "--lon":
            guard let value = Double(try next(arg)) else { throw CLIError.badArgument("Expected numeric --lon") }
            options.longitude = value
        case "--lat":
            guard let value = Double(try next(arg)) else { throw CLIError.badArgument("Expected numeric --lat") }
            options.latitude = value
        case "--tz-abbr":
            options.timezoneAbbr = try next(arg)
        case "--ayanamsa":
            options.ayanamsa = try parseAyanamsa(try next(arg))
        case "--planet-tolerance":
            guard let value = Double(try next(arg)) else { throw CLIError.badArgument("Expected numeric --planet-tolerance") }
            options.planetToleranceArcseconds = value
        case "--flag-sweep":
            options.includeFlagSweep = true
        case "--varga-sweep":
            options.includeVargaSweep = true
        case "--sweep-ayanamsas":
            options.sweepAyanamsas = true
            // Optional directory argument; if next token looks like a flag, use default.
            if i + 1 < args.count, !args[i + 1].hasPrefix("--") {
                options.sweepAyanamsasDir = try next(arg)
            }
        default:
            throw CLIError.badArgument("Unknown argument: \(arg)")
        }
        i += 1
    }

    if options.chartJSONPath == nil {
        options.chartJSONPath = defaultGandhiChartJSONPath()
    }
    return options
}

func defaultGandhiChartJSONPath() -> String {
    let sourceRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
    let sourceFixture = sourceRoot.appendingPathComponent("tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json").path
    if FileManager.default.fileExists(atPath: sourceFixture) { return sourceFixture }

    let cwdFixture = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        .appendingPathComponent("tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json")
        .path
    return cwdFixture
}

func parseAyanamsa(_ raw: String) throws -> AyanamshaType {
    switch raw.lowercased() {
    case "truelahiri", "true-lahiri", "true_lahiri": return .trueLahiri
    case "truechitrapaksha", "true-chitrapaksha", "true_chitrapaksha": return .trueChitrapaksha
    case "jagannatha": return .jagannatha
    case "lahiri": return .lahiri
    case "pushyapaksha", "pushya-paksha", "pushya_paksha", "truepushya", "true-pushya", "true_pushya": return .pushyaPaksha
    case "rohinipaksha", "rohini-paksha", "rohini_paksha": return .rohiniPaksha
    case "raman": return .Raman
    case "krishnamurti", "kp": return .krishnamurti
    case "ushashashi", "usha-shashi", "usha_shashi": return .Ushashashi
    case "yukteshwar": return .Yukteshwar
    case "jnbhasin", "jn-bhasin", "jn_bhasin": return .jnBhasin
    case "truemula", "true-mula", "true_mula", "chandrahari", "chandra-hari": return .TrueMula
    case "fagan", "faganbradley", "fagan-bradley": return .FaganBradley
    case "deluce", "de-luce": return .deluce
    case "djwhalkhul", "djwhal-khul", "djwhal_khul": return .djwhalKhul
    case "aldebaran15taurus", "aldebaran-15-taurus": return .aldebaran15Taurus
    case "galacticcenterzerosagittarius", "galactic-center-0-sag": return .galacticCenterZeroSagittarius
    case "hipparchos": return .hipparchos
    case "sassanian": return .sassanian
    case "none", "tropical", "sayana": return .None
    case "suryasiddhanta", "surya-siddhanta": return .suryaSiddhanta
    default:
        if let type = AyanamshaType.fromJHoraKey(raw) { return type }
        throw CLIError.badArgument("Unsupported --ayanamsa \(raw)")
    }
}

func loadJSON(path: String) throws -> (planets: [String: [String: Any]], divisionals: [String: [String: [String: Any]]]) {
    let data = try Data(contentsOf: URL(fileURLWithPath: path))
    guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
        throw CLIError.badJSON("root is not an object")
    }
    guard let planets = root["planets"] as? [String: [String: Any]] else {
        throw CLIError.badJSON("missing planets object")
    }
    guard let divisionals = root["divisionals"] as? [String: [String: [String: Any]]] else {
        throw CLIError.badJSON("missing divisionals object")
    }
    return (planets, divisionals)
}

func loadAyanamsaValue(path: String) -> String? {
    guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
          let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let birth = root["birth"] as? [String: String] else { return nil }
    return birth["ayanamsa"]
}

func defaultAyanamsasDir() -> String {
    let sourceRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
    let sourceDir = sourceRoot.appendingPathComponent("tools/JHoraParityCheck/sample-data/ayanamsas").path
    if FileManager.default.fileExists(atPath: sourceDir) { return sourceDir }
    return URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        .appendingPathComponent("tools/JHoraParityCheck/sample-data/ayanamsas").path
}

// Runs parity for one ayanamsa entry. Returns (worstArcsec, planetFailures, divisionalFailures).
func runOneAyanamsaParity(entry: (idx: Int, folder: String, type: AyanamshaType?), dir: String, options: Options) -> (worst: Double, planetFail: Int, divFail: Int)? {
    let folderPath = "\(dir)/\(entry.folder)"
    let chartPath = "\(folderPath)/chart.json"
    guard FileManager.default.fileExists(atPath: chartPath) else { return nil }
    guard let type = entry.type else { return nil }

    let json: (planets: [String: [String: Any]], divisionals: [String: [String: [String: Any]]])
    do { json = try loadJSON(path: chartPath) } catch { return nil }
    let values = swiftLongitudes(options: options, ayanamsaOverride: type)

    var worst = 0.0
    var planetFail = 0
    for (name, id) in standardBodies {
        guard let jhoraLongitude = json.planets[name]?["longitude"] as? Double,
              let swiftLongitude = values[id] else { planetFail += 1; continue }
        let delta = abs(signedArcseconds(swiftLongitude - jhoraLongitude))
        if delta > worst { worst = delta }
        if delta > options.planetToleranceArcseconds { planetFail += 1 }
    }

    var divFail = 0
    for (jhoraName, chart) in chartMap {
        guard let jhoraChart = json.divisionals[jhoraName] else { divFail += 1; continue }
        for (bodyName, id) in standardBodies {
            guard let longitude = values[id], let jhoraSign = jhoraChart[bodyName]?["sign"] as? String else { continue }
            let projected = DivisionalLongitude(
                source: Degree(longitude),
                chart: chart,
                reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: true
            ).ecliptic.value
            let swiftSign = signName(Degree(projected).toZodiacSignNumber())
            if swiftSign != jhoraSign {
                let boundaryTolerance = divisionalToleranceArcseconds(chart: chart, baseTolerance: options.planetToleranceArcseconds)
                if let jhoraLongitude = jhoraChart[bodyName]?["longitude"] as? Double,
                   abs(signedArcseconds(projected - jhoraLongitude)) <= boundaryTolerance {
                    continue
                }
                divFail += 1
            }
        }
    }
    return (worst, planetFail, divFail)
}

func runAyanamsaSweep(options: Options) -> Int {
    let dir = options.sweepAyanamsasDir ?? defaultAyanamsasDir()
    print("JHoraParityCheck — Ayanamsa Sweep")
    print("ayanamsas_dir: \(dir)")
    print("birth_utc: \(String(format: "%04d-%02d-%02d %02d:%02d:%02d", options.year, options.month, options.day, options.hour, options.minute, options.second))")
    print("location: lon=\(options.longitude) lat=\(options.latitude) tz=\(options.timezoneAbbr)")
    print("planet_tolerance: \(options.planetToleranceArcseconds) arcsec")
    print("")

    var totalFailures = 0
    var rows: [(idx: Int, name: String, jhoraAyanamsa: String, worst: Double, planetFail: Int, divFail: Int, status: String)] = []

    for entry in ayanamsaSweepMap {
        let folderPath = "\(dir)/\(entry.folder)"
        let chartPath = "\(folderPath)/chart.json"
        let jhoraAyanamsa = loadAyanamsaValue(path: chartPath) ?? "?"

        guard FileManager.default.fileExists(atPath: chartPath) else {
            print("[\(String(format: "%02d", entry.idx))] \(entry.folder) — NO chart.json, skipping")
            rows.append((entry.idx, entry.folder, jhoraAyanamsa, 0, 0, 0, "MISSING"))
            continue
        }

        guard let type = entry.type else {
            print("[\(String(format: "%02d", entry.idx))] \(entry.folder) — SKIP (no Mastrology equivalent) jhora_ayanamsa=\(jhoraAyanamsa)")
            rows.append((entry.idx, entry.folder, jhoraAyanamsa, 0, 0, 0, "SKIP"))
            continue
        }

        guard let result = runOneAyanamsaParity(entry: entry, dir: dir, options: options) else {
            print("[\(String(format: "%02d", entry.idx))] \(entry.folder) — ERROR loading chart")
            rows.append((entry.idx, entry.folder, jhoraAyanamsa, 0, 0, 0, "ERROR"))
            totalFailures += 1
            continue
        }

        let status = (result.planetFail == 0 && result.divFail == 0) ? "PASS" : "FAIL"
        let symbol = status == "PASS" ? "✓" : "✗"
        print("[\(String(format: "%02d", entry.idx))] \(entry.folder) \(symbol) jhora_ayanamsa=\(jhoraAyanamsa) worst=\(String(format: "%+.3f", result.worst))as planet_fail=\(result.planetFail) div_fail=\(result.divFail) mastrology=\(type)")
        rows.append((entry.idx, entry.folder, jhoraAyanamsa, result.worst, result.planetFail, result.divFail, status))
        totalFailures += result.planetFail + result.divFail
    }

    print("")
    print("AYANAMSA_SWEEP_SUMMARY")
    print("idx  name                                      jhora_ayanamsa    worst_arcsec  planet_fail  div_fail  status")
    for row in rows {
        let idxStr = String(format: "%02d", row.idx)
        let namePad = row.name.padding(toLength: 38, withPad: " ", startingAt: 0)
        let ayanPad = row.jhoraAyanamsa.padding(toLength: 16, withPad: " ", startingAt: 0)
        let worstStr = String(format: "%+.3f", row.worst)
        print("\(idxStr)  \(namePad) \(ayanPad) \(worstStr)         \(row.planetFail)            \(row.divFail)          \(row.status)")
    }
    let passCount = rows.filter { $0.status == "PASS" }.count
    let failCount = rows.filter { $0.status == "FAIL" }.count
    let skipCount = rows.filter { $0.status == "SKIP" }.count
    let missingCount = rows.filter { $0.status == "MISSING" }.count
    print("")
    print("TOTALS pass=\(passCount) fail=\(failCount) skip=\(skipCount) missing=\(missingCount) total_failures=\(totalFailures)")
    return totalFailures
}

func swiftLongitudes(options: Options, variant: FlagVariant? = nil, ayanamsaOverride: AyanamshaType? = nil) -> [GrahaId: Double] {
    EphemerisDataManager.loadFiles()
    let place = Place("JHora parity place", longitude: options.longitude, latitude: options.latitude, timezoneAbbr: options.timezoneAbbr)
    let moment = Moment(options.year, options.month, options.day, options.hour, options.minute, options.second, place)

    var ephemerisOptions = EphemerisOptions()
    ephemerisOptions.ayanamshaType = ayanamsaOverride ?? options.ayanamsa
    ephemerisOptions.planetPositionType = (variant?.truePositions ?? true) ? .True : .apparent
    ephemerisOptions.lunarNodesPositionType = .True
    ephemerisOptions.IncludeNutation_WhileCalculatingBody = variant?.includeNutation ?? false
    ephemerisOptions.IncludeAnnualAberration_WhileCalculatingBody = variant?.includeAberration ?? true
    ephemerisOptions.IncludeGravitationalDeflection_WhileCalculatingBody = variant?.includeDeflection ?? true
    ephemerisOptions.observerPosition = .geocentric

    let sidereal = JagannathaHora_Compatible_SwissEphemeris(config: ephemerisOptions)
    var values: [GrahaId: Double] = [.lagna: sidereal.ascendant(at: moment).longitude.value]
    for (_, id) in standardBodies where id != .lagna {
        values[id] = sidereal.position(for: id.toEphemerisBody(), at: moment).longitude.value
    }
    return values
}

func comparePlanetLongitudes(planets: [String: [String: Any]], swift: [GrahaId: Double], tolerance: Double) -> Int {
    print("PLANET_LONGITUDE_DELTAS_ARCSEC")
    var failures = 0
    var rows: [(String, Double)] = []
    for (name, id) in standardBodies {
        guard let jhoraLongitude = planets[name]?["longitude"] as? Double, let swiftLongitude = swift[id] else {
            print("\(name): missing")
            failures += 1
            continue
        }
        let delta = signedArcseconds(swiftLongitude - jhoraLongitude)
        rows.append((name, delta))
        if abs(delta) > tolerance { failures += 1 }
        print("\(name): \(String(format: "%+.3f", delta))")
    }
    if let worst = rows.max(by: { abs($0.1) < abs($1.1) }) {
        print("PLANET_WORST \(worst.0) \(String(format: "%+.3f", worst.1)) arcsec")
    }
    return failures
}

func printFlagSweep(planets: [String: [String: Any]], options: Options) {
    let variants = [
        FlagVariant(name: "true_nut_aberr_defl", truePositions: true, includeNutation: true, includeAberration: true, includeDeflection: true),
        FlagVariant(name: "true_nonut_aberr_defl", truePositions: true, includeNutation: false, includeAberration: true, includeDeflection: true),
        FlagVariant(name: "apparent_nut_aberr_defl", truePositions: false, includeNutation: true, includeAberration: true, includeDeflection: true),
        FlagVariant(name: "apparent_nonut_aberr_defl", truePositions: false, includeNutation: false, includeAberration: true, includeDeflection: true),
        FlagVariant(name: "apparent_nut_noaberr_nodefl", truePositions: false, includeNutation: true, includeAberration: false, includeDeflection: false),
        FlagVariant(name: "apparent_nonut_noaberr_nodefl", truePositions: false, includeNutation: false, includeAberration: false, includeDeflection: false),
    ]

    print("PLANET_FLAG_VARIANTS")
    for variant in variants {
        let values = swiftLongitudes(options: options, variant: variant)
        let deltas = standardBodies.compactMap { name, id -> Double? in
            guard id != .lagna, let jhoraLongitude = planets[name]?["longitude"] as? Double, let swiftLongitude = values[id] else { return nil }
            return abs(signedArcseconds(swiftLongitude - jhoraLongitude))
        }
        let worst = deltas.max() ?? 0
        let avg = deltas.reduce(0, +) / Double(max(1, deltas.count))
        print("\(variant.name): avg=\(String(format: "%.3f", avg)) worst=\(String(format: "%.3f", worst))")
    }
}

func compareDivisionals(divisionals: [String: [String: [String: Any]]], swift: [GrahaId: Double], baseTolerance: Double) -> Int {
    print("DIVISIONAL_SIGN_AND_LONGITUDE_MISMATCHES")
    var failures = 0
    for (jhoraName, chart) in chartMap {
        guard let jhoraChart = divisionals[jhoraName] else {
            print("\(jhoraName): missing from JHora JSON")
            failures += 1
            continue
        }
        var signMismatches: [String] = []
        var longitudeMismatches: [String] = []
        for (bodyName, id) in standardBodies {
            guard let longitude = swift[id], let jhoraSign = jhoraChart[bodyName]?["sign"] as? String else { continue }
            let swiftSign = signName(chart.sign(of: Degree(longitude)))
            if swiftSign != jhoraSign { signMismatches.append("\(bodyName) \(swiftSign)≠\(jhoraSign)") }

            if let jhoraLongitude = jhoraChart[bodyName]?["longitude"] as? Double {
                let swiftDivisionalLongitude = DivisionalLongitude(
                    source: Degree(longitude),
                    chart: chart,
                    reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: true
                ).ecliptic.value
                let delta = signedArcseconds(swiftDivisionalLongitude - jhoraLongitude)
                if abs(delta) > divisionalToleranceArcseconds(chart: chart, baseTolerance: baseTolerance) {
                    longitudeMismatches.append("\(bodyName) \(String(format: "%+.2f", delta))as")
                }
            }
        }
        failures += signMismatches.count + longitudeMismatches.count
        let details = (signMismatches + longitudeMismatches).joined(separator: "; ")
        print("\(jhoraName): signs=\(signMismatches.count) longitudes=\(longitudeMismatches.count)\(details.isEmpty ? "" : " — " + details)")
    }
    print("DIVISIONAL_TOTAL_MISMATCHES \(failures)")
    return failures
}

func printVargaSweep(divisionals: [String: [String: [String: Any]]], swift: [GrahaId: Double]) {
    let candidates: [(jhoraName: String, options: [(String, DivisionalChart)])] = [
        ("Hora (D2)", [
            ("horaJHora", .horaJHora),
            ("horaParivrittiDwaya", .horaParivrittiDwaya),
            ("horaKashinath", .horaKashinath),
            ("horaParasara", .horaParasara),
            ("horaJagannath", .horaJagannath),
        ]),
        ("Drekkana (D3)", [
            ("drekkanaJHora", .drekkanaJHora),
            ("drekkanaParasara", .drekkanaParasara),
            ("drekkanaParivrittitraya", .drekkanaParivrittitraya),
            ("drekkanaJagannath", .drekkanaJagannath),
            ("drekkanaSomnath", .drekkanaSomnath),
        ]),
        ("Saptamsa (D7)", [
            ("saptamsa", .saptamsa),
            ("saptamsaJHora", .saptamsaJHora),
        ]),
        ("Ashtamsa (D8)", [
            ("ashtamsa", .ashtamsa),
            ("ashtamsaRaman", .ashtamsaRaman),
        ]),
        ("Dasamsa (D10)", [
            ("dasamsa", .dasamsa),
            ("dasamsaJHora", .dasamsaJHora),
        ]),
        ("Rudramsa (D11)", [
            ("rudramsa", .rudramsa),
            ("rudramsaRaman", .rudramsaRaman),
        ]),
        ("Shodasamsa (D16)", [
            ("shodasamsa", .shodasamsa),
            ("shodasamsaJHora", .shodasamsaJHora),
        ]),
        ("Siddhamsa (D24)", [
            ("chaturvimsamsa", .chaturvimsamsa),
            ("chaturvimsamsaJHora", .chaturvimsamsaJHora),
        ]),
        ("Trimsamsa (D30)", [
            ("trimsamsa", .trimsamsa),
            ("trimsamsaParivritti", .trimsamsaParivritti),
            ("trimsamsaSimple", .trimsamsaSimple),
        ]),
        ("Shashtiamsa (D60)", [
            ("shashtyamsa", .shashtyamsa),
            ("shashtyamsaJHora", .shashtyamsaJHora),
        ]),
        ("Ashtottaramsa (D108)", [
            ("ashtottaramsa", .ashtottaramsa),
            ("ashtottaramsaJHora", .ashtottaramsaJHora),
        ]),
    ]

    print("VARGA_FORMULA_SWEEP")
    for (jhoraName, options) in candidates {
        guard let jhoraChart = divisionals[jhoraName] else {
            print("\(jhoraName): missing from JHora JSON")
            continue
        }
        let summary = options.map { name, chart in
            let mismatches = standardBodies.reduce(0) { count, body in
                guard let longitude = swift[body.id], let jhoraSign = jhoraChart[body.name]?["sign"] as? String else { return count }
                return count + (signName(chart.sign(of: Degree(longitude))) == jhoraSign ? 0 : 1)
            }
            return "\(name)=\(mismatches)"
        }.joined(separator: " ")
        print("\(jhoraName): \(summary)")
    }
}

func signName(_ sign: Int) -> String {
    signs[max(1, min(12, sign)) - 1]
}

func divisionalToleranceArcseconds(chart: DivisionalChart, baseTolerance: Double) -> Double {
    30.0 + Double(chart.divisions) * baseTolerance
}

func signedArcseconds(_ degrees: Double) -> Double {
    var delta = degrees.truncatingRemainder(dividingBy: 360.0)
    if delta > 180 { delta -= 360 }
    if delta < -180 { delta += 360 }
    return delta * 3600.0
}

do {
    let options = try parseOptions()

    if options.sweepAyanamsas {
        let totalFailures = runAyanamsaSweep(options: options)
        exit(totalFailures == 0 ? 0 : 1)
    }

    let json = try loadJSON(path: options.chartJSONPath!)
    let values = swiftLongitudes(options: options)

    print("JHoraParityCheck")
    print("chart_json: \(options.chartJSONPath!)")
    print("birth_utc: \(String(format: "%04d-%02d-%02d %02d:%02d:%02d", options.year, options.month, options.day, options.hour, options.minute, options.second))")
    print("location: lon=\(options.longitude) lat=\(options.latitude) tz=\(options.timezoneAbbr)")
    print("ayanamsa: \(options.ayanamsa)")
    print("ayanamsa_source: computed")
    print("")

    let planetFailures = comparePlanetLongitudes(planets: json.planets, swift: values, tolerance: options.planetToleranceArcseconds)
    print("")
    if options.includeFlagSweep {
        printFlagSweep(planets: json.planets, options: options)
        print("")
    }
    let divisionalFailures = compareDivisionals(
        divisionals: json.divisionals,
        swift: values,
        baseTolerance: options.planetToleranceArcseconds
    )
    if options.includeVargaSweep {
        print("")
        printVargaSweep(divisionals: json.divisionals, swift: values)
    }

    let totalFailures = planetFailures + divisionalFailures
    print("")
    print("SUMMARY planet_failures=\(planetFailures) divisional_failures=\(divisionalFailures)")
    exit(totalFailures == 0 ? 0 : 1)
} catch {
    FileHandle.standardError.write(Data(("ERROR: \(error)\n").utf8))
    exit(2)
}
