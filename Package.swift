// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "Mastrology",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "Mastrology",
            targets: ["Mastrology"]
        ),
        .executable(
            name: "MastrologyCLI",
            targets: ["MastrologyCLI"]
        ),
        .executable(
            name: "JHoraParityCheck",
            targets: ["JHoraParityCheck"]
        ),
        .executable(
            name: "ReportExamples",
            targets: ["ReportExamples"]
        ),
        .executable(
            name: "PPTransitReportExamples",
            targets: ["PPTransitReportExamples"]
        ),
        .executable(
            name: "PPTransitCustomScenario",
            targets: ["PPTransitCustomScenario"]
        ),
    ],
    dependencies: [
        // External SPM dependency (deliberate exception, see AGENTS.md): the search
        // grammar is built on PegexBuilder, a RegexBuilder-like PEG DSL, which sits on
        // pointfreeco/swift-parsing. pegex has no tagged releases, so it is pinned to a
        // specific revision. Swiss Ephemeris remains vendored as a C target.
        .package(
            url: "https://github.com/modelhike/pegex",
            revision: "6b2fd5558747189f1d4c58e8218115c2c2458d6a"
        ),
    ],
    targets: [
        .target(
            name: "Mastrology",
            dependencies: [
                "CSwissEphemeris",
                .product(name: "PegexBuilder", package: "pegex"),
            ],
            path: "src",
                        exclude: [
                "main.swift",
                "main_backup.swift",
                "core/ephemeris/SwissEphemeris/EphemerisData",
                "search/README.md",
                "search/CUSTOMISE.md",
                "search/AI-CONTEXT.md",
                "search/samples/DharmaKarmadhipatiYoga.md",
                "analysis/README.md",
                "analysis/pp-transits/PPTransitSamples+PDFExamples.README.md",
                "vedic/jaimini/rasi-dasa/Chara.md",
                "vedic/jaimini/rasi-dasa/Drig.md",
                "vedic/jaimini/rasi-dasa/LagnaKendradi.md",
                "vedic/jaimini/rasi-dasa/Mandooka.md",
                "vedic/jaimini/rasi-dasa/NaisargikaRasi.md",
                "vedic/jaimini/rasi-dasa/Narayana.md",
                "vedic/jaimini/rasi-dasa/NarayanaSama.md",
                "vedic/jaimini/rasi-dasa/Navamsa.md",
                "vedic/jaimini/rasi-dasa/NirayaanaShoola.md",
                "vedic/jaimini/rasi-dasa/Shoola.md",
                "vedic/jaimini/rasi-dasa/Su.md",
                "vedic/jaimini/rasi-dasa/Trikona.md",
                "vedic/parasara/dasa/README.md",
                "vedic/parasara/dasa/misc-dasa/Aayu.md",
                "vedic/parasara/dasa/misc-dasa/AmsaAayu.md",
                "vedic/parasara/dasa/misc-dasa/Kaala.md",
                "vedic/parasara/dasa/misc-dasa/Karaka.md",
                "vedic/parasara/dasa/misc-dasa/Mudda.md",
                "vedic/parasara/dasa/misc-dasa/NisargaAayu.md",
                "vedic/parasara/dasa/misc-dasa/Panchasvara.md",
                "vedic/parasara/dasa/misc-dasa/Patyayini.md",
                "vedic/parasara/dasa/misc-dasa/PindaAayu.md",
                "vedic/parasara/dasa/misc-dasa/Rashmi.md",
                "vedic/parasara/dasa/misc-dasa/RasiBhukthiVimsottari.md",
                "vedic/parasara/dasa/misc-dasa/VarshaVimsottari.md",
                "vedic/parasara/dasa/nakshatra-dasa/Ashtottari.md",
                "vedic/parasara/dasa/nakshatra-dasa/ChaturaaseetiSama.md",
                "vedic/parasara/dasa/nakshatra-dasa/Dwadashottari.md",
                "vedic/parasara/dasa/nakshatra-dasa/Dwisatpathi.md",
                "vedic/parasara/dasa/nakshatra-dasa/KaranaChaturaaseethiSama.md",
                "vedic/parasara/dasa/nakshatra-dasa/Panchottari.md",
                "vedic/parasara/dasa/nakshatra-dasa/Satabdika.md",
                "vedic/parasara/dasa/nakshatra-dasa/Shashtisama.md",
                "vedic/parasara/dasa/nakshatra-dasa/ShattrimsaSama.md",
                "vedic/parasara/dasa/nakshatra-dasa/Shodashottari.md",
                "vedic/parasara/dasa/nakshatra-dasa/TithiAshtottari.md",
                "vedic/parasara/dasa/nakshatra-dasa/TithiYogini.md",
                "vedic/parasara/dasa/nakshatra-dasa/Vimsottari.md",
                "vedic/parasara/dasa/nakshatra-dasa/VimsottariAdvanced.md",
                "vedic/parasara/dasa/nakshatra-dasa/YogaVimsottari.md",
                "vedic/parasara/dasa/nakshatra-dasa/Yogini.md",
                "vedic/parasara/dasa/planet-dasa/BuddhiGathi.md",
                "vedic/parasara/dasa/planet-dasa/KarakaKendradiGraha.md",
                "vedic/parasara/dasa/planet-dasa/Moola.md",
                "vedic/parasara/dasa/planet-dasa/Naisargika.md",
                "vedic/parasara/dasa/planet-dasa/NaisargikaGraha.md",
                "vedic/parasara/dasa/planet-dasa/NaisargikaGrahaSP.md",
                "vedic/parasara/dasa/planet-dasa/SaptharishiNakshathra.md",
                "vedic/parasara/dasa/planet-dasa/Tara.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/AshtakaVargaPinda.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/AshtakaVargaPlanet.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/AshtakaVargaSign.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Brahma.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Chakra.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Chara.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/ChathurvidhaDashaUtthara.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/ChathurvidhaKendraUtthara.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/ChathurvidhaLagnaUtthara.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/ChathurvidhaTrikonaUtthara.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Drig.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Kalachakra.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/KarakaKendraadhi.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/LagnaKendraadhi.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Lagnamsaka.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Mandooka.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Narayana.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Navamsa.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Niryaana.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Pachaka.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Padhanadhamsa.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Paryaaya.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Raashiyanka.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Sandhya.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Shoola.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Sthira.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/SudarsanaChakra.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Sudasa.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/TaraLagna.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Trikona.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Varnada.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/VarshaNarayana.md",
                "vedic/parasara/dasa/rasi-dasa-jhora/Yogardha.md",
                "vedic/parasara/dasa/special-dasa/Kalachakra.md",
                "vedic/parasara/dasa/special-dasa/SudarshanaChakra.md",
            ],
            resources: [
                .copy("core/ephemeris/SwissEphemeris/EphemerisData")
            ]
        ),
        .executableTarget(
            name: "MastrologyCLI",
            dependencies: ["Mastrology"],
            path: "src",
            exclude: [
                "analysis",
                "core",
                "kp",
                "nadi",
                "panchang",
                "reports",
                                "search",
                "stellar28",
                "transit",
                "vedic",
            ],
            sources: ["main.swift"]
        ),
        .executableTarget(
            name: "JHoraParityCheck",
            dependencies: ["Mastrology"],
            path: "tools/JHoraParityCheck",
            exclude: ["README.md", "scripts"],
            resources: [
                .copy("sample-data")
            ]
        ),
        .executableTarget(
            name: "ReportExamples",
            dependencies: ["Mastrology"],
            path: "tools/ReportExamples"
        ),
        .executableTarget(
            name: "PPTransitReportExamples",
            dependencies: ["Mastrology"],
            path: "tools/PPTransitReportExamples"
        ),
        .executableTarget(
            name: "PPTransitCustomScenario",
            dependencies: ["Mastrology"],
            path: "tools/PPTransitCustomScenario"
        ),
        .testTarget(
            name: "MastrologyTests",
            dependencies: ["Mastrology"],
            path: "tests",
            resources: [
                .copy("jhora-compat/golden/dasa"),
                .copy("jhora-compat/golden/dasa-year-duration"),
                .copy("jhora-compat/golden/ashtakavarga-sodhana"),
                .copy("jhora-compat/golden/matchmaking"),
                .copy("jhora-compat/golden/panchang"),
                .copy("jhora-compat/golden/shadbala"),
                .copy("jhora-compat/golden/gandhi"),
                .copy("jhora-compat/golden/sphuta"),
                .copy("jhora-compat/golden/tajaka"),
            ]
        ),
        .target(
            name: "CSwissEphemeris",
            path: "CSwissEphemeris")
    ]
)
