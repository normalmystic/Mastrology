# Analysis Workflows

This folder contains higher-level analysis engines built on top of the core,
Vedic, transit, search, and report layers. Today the main engine here is
`pp-transits`, which automates the Pushya-paksha transit method from the PP
transits PDF.

Use this guide when the 41 PDF examples are already working and you want to run
a new, real scenario: one birth chart, one or more events, and a generated
narrative report.

## What The PP Transit Engine Does

`PPTransitSystem` supports three workflows:

- Explain/confirm: analyze a known event date and produce a report showing which
  anchor, divisional projection, natal contact, yoga context, and event-domain
  significance were found.
- Predict/scan: scan a date range for possible PP transit anchors and report the
  signatures found in that range.
- Rectify: compare candidate birth times against multiple historical events and
  count which candidate produces stronger signatures.

The default analysis uses:

- Pushya-paksha ayanamsa.
- JHora-style divisional longitude projection through `DivisionalLongitude`.
- Stationary transit anchors.
- Mutual conjunction / trine / seventh-opposition anchors.
- Optional eclipse anchors.
- Parashari sign aspects with a default 3 degree in-sign orb.
- Query-backed yoga definitions from `YogaCatalog`.
- Event-domain defaults from `EventDomainRegistry`.
- Narrative Markdown, visual HTML, and print HTML reports through `TextReport`.

## Files To Know

- `pp-transits/PPTransitSystem.swift`: public facade for `explain`, `scan`, and
  `rectify`.
- `pp-transits/reporting/AnalysisReporting.swift`: report pipeline and
  `PPTransitReport`.
- `pp-transits/reporting/visuals/PPTransitVisuals.swift`: summary cards,
  timelines, contact diagrams, signature cards, and rectification cards.
- `pp-transits/event-domain/EventDomain.swift`: event types, default event
  domains, primary vargas, and significance text.
- `pp-transits/yoga/YogaCatalog.swift`: default yoga definitions and provider
  extension point.
- `pp-transits/PPTransitSamples.swift`: reusable sample model types.
- `pp-transits/PPTransitSamples+PDFExamples.swift`: the 41 PDF examples only.
- `tools/PPTransitReportExamples/`: dev executable that writes the PDF-example
  reports under `outputs/analysis-reports/`.

## New Scenario Checklist

For a new scenario, collect this first:

- Native name.
- Birth date, exact birth time, and birthplace.
- Place coordinates and timezone offset.
- Event date/time. If the event time is unknown, use a reasonable local time and
  document that assumption.
- Event type, such as `.marriage`, `.progeny`, `.career`, `.power`, `.finance`,
  `.spiritual`, `.accident`, or a custom `EventType`.
- Preferred varga, if you want to override the domain default.
- Whether to let the engine discover anchors, or whether you are confirming a
  known anchor from JHora / a PDF / an external note.
- Desired output folder and file stem.

Do not add a new scenario to `PPTransitSamples+PDFExamples.swift` unless it is
part of the original PDF corpus. For your own regression scenarios, prefer a
separate extension file such as `PPTransitSamples+CustomScenarios.swift`, or a
tool under `tools/` if it is only for local report generation.

## Quick Start: Explain A Known Event

This is the normal workflow when you have a birth chart and a known event date,
but you want the engine to discover the PP transit anchors.

```swift
import Foundation
import Mastrology

let place = Place(
    "Chennai",
    longitude: 80.2707,
    latitude: 13.0827,
    timezoneOffsetHours: 5.5
)

let birth = BirthInput(
    name: "Scenario Native",
    year: 1985,
    month: 7,
    day: 14,
    hour: 6,
    minute: 25,
    place: place
)

let eventMoment = Moment(2024, 11, 20, 12, 0, 0, place)

let options = PPTransitOptions(
    anchorWindowDays: 60,
    includeStationaryAnchors: true,
    includeMutualAspectAnchors: true,
    includeEclipseAnchors: false
)

let system = PPTransitSystem(options: options)
let result = system.explain(
    title: "Scenario Native - Marriage",
    birth: birth,
    eventMoment: eventMoment,
    eventType: .marriage,
    varga: .navamsa
)

let report = PPTransitReport(result: result, options: options).textReport()

let output = URL(fileURLWithPath: "outputs/analysis-reports/scenario-native-marriage", isDirectory: true)
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

try report.writeMarkdown(
    to: output.appendingPathComponent("scenario-native-marriage.md"),
    imageDirectoryName: "images/scenario-native-marriage"
)
try report.writeHTML(
    to: output.appendingPathComponent("scenario-native-marriage.html"),
    mode: .visual
)
try report.writeHTML(
    to: output.appendingPathComponent("scenario-native-marriage.print.html"),
    mode: .print
)
```

The generated report will include:

- an at-a-glance summary card,
- a narrative overview,
- the natal foundation in the chosen varga,
- anchor timing,
- a Birth -> Anchor -> Event timeline,
- divisional projection explanation,
- a South-Indian contact diagram,
- role and yoga explanations,
- event-domain significance,
- a final signature card.

## Reusable Report Writer Helper

For one-off exploration, inline report-writing code is fine. For repeated
scenarios, use a small helper so every run emits the same three output modes and
uses an isolated image folder for Markdown SVG assets.

```swift
import Foundation
import Mastrology

func writePPTransitReport(
    result: AnalysisResult,
    options: PPTransitOptions,
    outputFolder: URL,
    stem: String
) throws -> [URL] {
    try FileManager.default.createDirectory(
        at: outputFolder,
        withIntermediateDirectories: true
    )

    let report = PPTransitReport(result: result, options: options).textReport()
    let markdownURL = outputFolder.appendingPathComponent("\(stem).md")
    let visualURL = outputFolder.appendingPathComponent("\(stem).html")
    let printURL = outputFolder.appendingPathComponent("\(stem).print.html")

    var written: [URL] = []
    written.append(contentsOf: try report.writeMarkdown(
        to: markdownURL,
        imageDirectoryName: "images/\(stem)"
    ))
    written.append(try report.writeHTML(to: visualURL, mode: .visual))
    written.append(try report.writeHTML(to: printURL, mode: .print))
    written.append(markdownURL)
    return written
}
```

Use it like this:

```swift
let output = URL(fileURLWithPath: "outputs/analysis-reports", isDirectory: true)
try writePPTransitReport(
    result: result,
    options: options,
    outputFolder: output,
    stem: "scenario-native-marriage"
)
```

If you convert this into a dev executable under `tools/`, follow the pattern in
`tools/PPTransitReportExamples/main.swift`: resolve the repo root from
`#filePath`, write under `outputs/analysis-reports/`, and do not commit the
generated output.

## Complete Custom Scenario Executable

There is a concrete smoke-test executable for the new-scenario workflow:

```sh
swift run PPTransitCustomScenario
```

It writes:

```text
outputs/analysis-reports/custom-scenario-ex14/
├── custom-scenario-ex14-sudden-limelight.md
├── custom-scenario-ex14-sudden-limelight.html
├── custom-scenario-ex14-sudden-limelight.print.html
├── custom-scenario-ex14-sudden-limelight-scan.md
├── custom-scenario-ex14-sudden-limelight-scan.html
├── custom-scenario-ex14-sudden-limelight-scan.print.html
├── birth-anchor-event.svg
└── dasamsa-jhoraauthor-d-10-contact.svg
```

The scenario intentionally uses the data from Ex14, but models it as an
independent ad-hoc case rather than reading from `PPTransitSamples.all`:

- native: Swami Vivekananda,
- birth: 12 Jan 1863, 18:32:50, Calcutta LMT,
- event: sudden limelight / fame on 11 Sep 1893,
- anchor: Stationary Jupiter on 19 Sep 1893,
- rasi anchor longitude: Jupiter `10Ta13`,
- D-10 projected longitude: Jupiter `17Ge46`,
- event chart: D-10 / JHora author variant (`.dasamsaJHora`),
- analysis orb: `3.2°`, preserving the Ex14 fixture note that this example has
  a slightly loose source contact.

The executable validates the result before writing files. It fails if the engine
does not produce:

- at least one finding,
- Jupiter contacting natal Mars,
- a conjunction aspect,
- the `yogakaraka` role on Mars,
- report text containing `Jupiter stationary transit`,
- report text containing `conjunction contact to natal Mars`,
- report text containing `Within-orb contact confirmed`.

Expected console output:

```text
Custom Ex14 scenario produced the expected Stationary Jupiter -> D-10 Mars contact.
Scan comparison:
- Scan discovered Stationary Jupiter: yes
- Scan Jupiter rasi longitude: 10Ta13
- Scan computed D-10 projection: 17Ge46
- Known-anchor explain D-10 override: 17Ge46
- Exact explain contact reproduced by scan: yes
Wrote 10 files to .../outputs/analysis-reports/custom-scenario-ex14:
```

The generated custom explain and scan reports should agree at the engine-output
level. In the current analyzer, the narrative contact is:

```text
Jupiter at its projected position forms a conjunction contact to natal Mars at 17Ge11, with an orb of 0-35-14.
```

The known-anchor explain run supplies the PDF/JHora projected longitude as a
fixture override. The scan run does not carry that override: it recomputes
Jupiter `10Ta13` as `17Ge46` through `.dasamsaJHora` plus JHora's
`DivLongFromEndToo=1` in-sign reverse count.

The same scenario is also covered by formal tests:

```sh
swift test --filter 'PPTransitCustomScenarioTests'
```

Those tests cover:

- known-anchor `explain` parity and all three report modes,
- discovered-anchor `scan` behavior, including native `.dasamsaJHora` D-10
  projection parity with the known-anchor explain run,
- `rectify` candidate scoring for the exact birth time against a nearby time.

PP-transit options enable JHora's visible reverse-reckoning longitude setting
(`DivLongFromEndToo=1`) by default. That setting changes how longitude is counted
inside a divisional sign when the chart already uses reverse sign reckoning. It
is paired with the modeled JHora/PVR D-10 variant (`.dasamsaJHora`), whose even
signs start from the reverse 9th sign and continue backward.

## Let The Event Type Pick The Varga

If you omit `varga`, the system asks `EventDomainRegistry` for the primary varga
for that event type:

```swift
let result = system.explain(
    title: "Scenario Native - Career Promotion",
    birth: birth,
    eventMoment: eventMoment,
    eventType: .career
)
```

Default examples:

- `.marriage` -> D-9 / navamsa.
- `.progeny` -> D-7 / saptamsa.
- `.career`, `.fame`, `.power` -> D-10 / JHora author dasamsa (`.dasamsaJHora`).
- `.finance` -> D-2 / hora.
- `.residence`, `.abroad` -> D-4 / chaturthamsa.
- `.vehicles`, `.accident` -> D-16 / shodasamsa, with accident also allowing
  rasi.
- `.education` -> D-24 / chaturvimsamsa.
- `.spiritual` -> D-20 / vimsamsa.

Pass `varga:` when you want to force a chart for a specific experiment or
comparison.

## Confirm A Known Anchor

Use `knownAnchors` when you already know the anchor moment and longitudes, for
example from JHora or from a fixture. This is also the right path for reproducing
an external example exactly, because you can provide golden divisional
longitudes.

```swift
let anchorMoment = Moment(2024, 10, 12, 9, 30, 0, place)

let knownAnchor = AnchorMoment(
    kind: .opposition180,
    bodies: [.saturn, .mars],
    foundUT: 0,
    foundMoment: anchorMoment,
    rasiLongitudes: [
        .saturn: Degree(315.55), // example only
        .mars: Degree(135.55),
    ],
    divisionalLongitudes: [
        DivisionalChart.navamsa.identifier: [
            .saturn: Degree(247.90),
            .mars: Degree(67.90),
        ],
    ],
    note: "Anchor supplied from external calculation."
)

let result = system.explain(
    title: "Scenario Native - Known Anchor",
    birth: birth,
    eventMoment: eventMoment,
    eventType: .marriage,
    varga: .navamsa,
    knownAnchors: [knownAnchor]
)
```

Rules of thumb:

- For normal analysis, do not supply `knownAnchors`; let the engine scan.
- For parity with an external source, supply `knownAnchors`.
- Include `divisionalLongitudes` when the external source has authoritative
  projected divisional positions. The analyzer will use those overrides for that
  chart identifier.
- Use `note` to preserve assumptions, source names, or manual choices.

## Scan A Range For Possible Events

Use `scan` when there is no fixed event date yet and you want the engine to
search a date range for qualifying anchor contacts.

```swift
let start = Moment(2026, 1, 1, 0, 0, 0, place)
let end = Moment(2026, 12, 31, 23, 59, 0, place)

let result = system.scan(
    title: "Scenario Native - 2026 Career Scan",
    birth: birth,
    from: start,
    to: end,
    eventType: .career,
    varga: .dasamsaJHora
)

let markdown = PPTransitReport(result: result, options: options).markdown()
```

`scan` returns one `AnalysisResult` containing the anchors and findings found
inside the date range. If the report has multiple findings, the narrative
composer adds a trigger roll-up before the per-trigger explanations.

## Rectify Birth Time

Use `rectify` when you have several candidate birth times and one or more
historical events. The current rectification output is deliberately simple: each
candidate gets a report result with the number of qualifying signatures found.

```swift
let candidates = [
    BirthInput(name: "Candidate 1", year: 1985, month: 7, day: 14, hour: 6, minute: 20, place: place),
    BirthInput(name: "Candidate 2", year: 1985, month: 7, day: 14, hour: 6, minute: 25, place: place),
    BirthInput(name: "Candidate 3", year: 1985, month: 7, day: 14, hour: 6, minute: 30, place: place),
]

let events = [
    RectificationEvent(
        title: "Marriage",
        eventMoment: Moment(2024, 11, 20, 12, 0, 0, place),
        eventType: .marriage,
        varga: .navamsa
    ),
    RectificationEvent(
        title: "Career Promotion",
        eventMoment: Moment(2025, 3, 15, 12, 0, 0, place),
        eventType: .career,
        varga: .dasamsaJHora
    ),
]

let candidateResults = system.rectify(
    title: "Scenario Native Rectification",
    candidates: candidates,
    events: events
)
```

For a richer rectification report, attach a `rectificationNote` to the
`AnalysisResult` you write, or model the scenario as a reusable sample with a
`RectificationExpectation`.

## Add A Custom Event Type

`EventType` is string-backed, so you can create a new type without changing the
enum-like defaults:

```swift
let award = EventType(rawValue: "award")
```

If you want correct chart choice and meaningful significance text, provide an
event-domain provider:

```swift
struct CustomEventDomains: EventDomainProvider {
    var domains: [EventType: EventDomain] {
        [
            EventType(rawValue: "award"): EventDomain(
                type: EventType(rawValue: "award"),
                label: "award",
                primaryVargas: [.dasamsaJHora],
                naturalKarakas: [.sun, .jupiter],
                relevantHouses: [1, 5, 9, 10],
                emphasizedGroups: [.dharma, .artha],
                significanceTemplate: "{anchor} activates {point}, linking the contact to public recognition."
            ),
        ]
    }
}

let options = PPTransitOptions(
    eventDomains: EventDomainRegistry(providers: [
        DefaultEventDomains(),
        CustomEventDomains(),
    ])
)
```

Then call `explain`, `scan`, or `rectify` with `eventType: award`.

## Add Custom Yoga Logic

The yoga layer is provider-driven. Use it when a scenario needs extra natal
promise checks beyond the defaults. Prefer query-backed definitions when the
condition can be stated in the search DSL; use a programmatic evaluator only for
logic the query system cannot express yet.

Query-backed example:

```swift
struct CustomYogaProvider: YogaProvider {
    var definitions: [YogaDefinition] {
        [
            YogaDefinition(
                id: "award-gaja-kesari",
                name: "Award Gaja Kesari Support",
                definition: "Jupiter and Moon are joined or mutually aspecting.",
                benefit: "Supports public honour, recognition, counsel, and protection.",
                applicableVargas: [.dasamsaJHora],
                query: "jupiter with moon or jupiter mutual aspects moon"
            ),
        ]
    }
}

let options = PPTransitOptions(
    yogaCatalog: YogaCatalog(providers: [
        DefaultYogaProvider(),
        CustomYogaProvider(),
    ])
)
```

Programmatic example:

```swift
struct CustomProgrammaticYogaProvider: YogaProvider {
    var definitions: [YogaDefinition] {
        [
            YogaDefinition(
                id: "lagna-lord-trinal",
                name: "Lagna Lord Trinal Support",
                definition: "The lagna lord occupies or owns a trinal house in the event varga.",
                benefit: "Adds personal agency and event-bearing strength.",
                applicableVargas: [.navamsa, .dasamsaJHora]
            ) { chart in
                let lagnaSign = chart.lagnaSign
                let lagnaLord = chart.lords(ofSign: lagnaSign).first
                guard let lagnaLord else {
                    return YogaEvaluation(
                        matched: false,
                        trace: ["✗ Could not resolve lagna lord."]
                    )
                }

                let owned = chart.housesOwned(by: lagnaLord)
                let matched = !Set(owned).intersection([1, 5, 9]).isEmpty
                return YogaEvaluation(
                    matched: matched,
                    trace: [
                        matched
                            ? "✓ Lagna lord \(NatalDivisionalChart.displayName(lagnaLord)) owns trinal house(s): \(owned)"
                            : "✗ Lagna lord \(NatalDivisionalChart.displayName(lagnaLord)) does not own a trinal house."
                    ]
                )
            },
        ]
    }
}
```

Guidelines:

- Keep a yoga definition focused on natal promise, not report prose.
- Put event-specific meaning in `EventDomainProvider`, not in the yoga name.
- Include useful `trace` lines; the narrative report shows them under the yoga
  audit section.
- Read `search/AI-CONTEXT.md` before writing new query strings from natural
  language.
- If the query parser cannot express the rule, keep the evaluator local to the
  provider and add tests before making it part of defaults.

## Control The Report Style

The default report pipeline uses narrative mode with visuals enabled:

```swift
let report = PPTransitReport(result: result, options: options)
let markdown = report.markdown()
let visualHTML = report.html(mode: .visual)
let printHTML = report.html(mode: .print)
```

To turn visuals off but keep the narrative prose:

```swift
let textOnlyPipeline = AnalysisReportPipeline(
    contributors: [DefaultAnalysisContributor()],
    sectionOrder: [
        .narrative, .inputs, .natalSnapshot, .anchor, .projection,
        .contact, .role, .yoga, .significance, .conclusion, .rectification,
    ],
    style: .narrative,
    theme: .vedic,
    visuals: false
)

let textOnlyReport = PPTransitReport(
    result: result,
    options: options,
    pipeline: textOnlyPipeline
)
```

To add extra explanation blocks, implement `AnalysisContributor` and include it
in the pipeline. The narrative composer appends custom observations under
`Additional Explanations` while keeping the core report structure intact.

## How To Read The Generated Visual Report

The report is narrative-first, but the visual blocks give a fast structural
audit:

- `At a glance`: confirms the input interpretation: event type, native, birth
  details, varga, anchor principle, anchor date, anchor-to-event gap, primary
  contact, and whether the analyzer found a within-orb contact.
- `Overview`: states the report mode and the reasoning chain. If this paragraph
  does not match the intended event/varga, fix the inputs before reading further.
- `The natal foundation`: lists the sensitive points and roles carried into the
  active varga. This tells you what the transit is allowed to contact.
- `Birth -> Anchor -> Event` timeline: checks the timing relationship. The
  anchor is the trigger moment; the event is the real-world occurrence. The gap
  should be plausible for the technique being tested.
- `Projecting into the chart`: shows how each anchor body moved from rasi
  longitude into the event varga using the PP/JHora-style projection.
- `Contact With Sensitive Point`: names the actual Parashari contact, natal
  point, and orb. This is the central confirmation section.
- Contact diagram: shows the same contact geometrically. `T:` marks transit
  projections, `N:` marks natal sensitive points, `*` marks contacted points,
  and dashed lines show aspect relationships. It is intentionally grayscale-safe
  for print mode.
- `What the contacted point means`: explains why the contacted point matters for
  the selected event domain.
- `Yoga context`: records the supporting natal yogas and includes trace output
  for reproducibility.
- `Significance`: applies the event-domain template to the specific contacted
  point and anchor.
- `Signature`: compresses the reading into one chain:
  chart -> transit trigger -> natal contact -> yoga/domain support -> event.

Use the visual HTML for reading and inspection. Use print HTML when the report
needs to be archived, shared as PDF, or printed; the SVGs are designed to remain
legible after the print theme applies grayscale.

## Persist A Scenario As A Reusable Sample

Use `PPTransitSample` when a scenario should be regression-tested or regenerated
repeatedly.

```swift
extension PPTransitSamples {
    static let customScenario = PPTransitSample(
        id: "Custom1",
        title: "Scenario Native Marriage",
        birth: BirthInput(
            name: "Scenario Native",
            year: 1985,
            month: 7,
            day: 14,
            hour: 6,
            minute: 25,
            place: Place("Chennai", longitude: 80.2707, latitude: 13.0827, timezoneOffsetHours: 5.5)
        ),
        events: [
            PPTransitSampleEvent(
                eventMoment: Moment(2024, 11, 20, 12, 0, 0, Place("Chennai", longitude: 80.2707, latitude: 13.0827, timezoneOffsetHours: 5.5)),
                eventType: .marriage,
                principle: .mutualAspect,
                anchors: [],
                conclusion: "Marriage scenario used for local regression."
            ),
        ],
        sourceIssue: "Local scenario; not part of the PP transit PDF."
    )
}
```

For fixture-style samples that must reproduce a known external source, populate
`ExpectedAnchor` and `ExpectedContact` just like the PDF examples do. For normal
ad-hoc analysis, a direct `PPTransitSystem.explain` call is simpler.

## Output Location

Generated report output belongs under the repo-root `outputs/` directory. The
current convention is:

- `outputs/analysis-reports/` for PP transit analysis reports.
- `outputs/horos-output/` for general horoscope report examples.

`outputs/` is ignored by git. Regenerate reports when needed rather than
committing generated HTML, Markdown, or SVG assets.

When writing Markdown with SVG visuals, use a per-report image folder:

```swift
try textReport.writeMarkdown(
    to: output.appendingPathComponent("scenario.md"),
    imageDirectoryName: "images/scenario"
)
```

This avoids collisions because SVG asset names are derived from captions such as
`birth-anchor-event.svg` and `navamsa-d-9-contact.svg`.

## Troubleshooting No-Finding Reports

If a report says no qualifying PP-transit contact was found, work through this
matrix before changing the engine:

| Symptom | Likely Cause | What To Try |
| --- | --- | --- |
| No anchors listed, or very few anchors | Search window too narrow, anchor types disabled, or event date assumption too strict | Increase `anchorWindowDays`; enable stationary and mutual-aspect anchors; confirm event date/time and timezone |
| Anchors appear but no contacts | Transit projections do not touch modeled sensitive points within orb | Check chosen varga; widen `orb` only for exploration; compare projected divisional longitudes; inspect whether the needed sensitive point is modeled |
| Contact appears in an external source but not here | Known anchor or JHora divisional longitude differs from engine-discovered data | Supply `knownAnchors` with rasi and `divisionalLongitudes`; verify chart identifier keys such as `.navamsa.identifier`; for D-10 PDF/JHora examples prefer `.dasamsaJHora`; confirm whether the source relies on reverse-reckoned divisional longitudes |
| Report uses the wrong event language | Event type is too generic or missing a domain | Add or override an `EventDomainProvider` with correct primary varga and significance template |
| Yoga section feels irrelevant | Default yoga catalog is too broad for this scenario | Add a custom `YogaProvider`, or use a report pipeline with extra contributors explaining why a yoga should be ignored |
| Rectification candidate scores are flat | Candidate times do not change the modeled varga/lagna enough, or events are too few | Add more historical events; choose events across different vargas; inspect candidate charts directly |
| Print chart is hard to read | SVG has too many contacts or labels overlap | Generate visual HTML first; reduce inputs to one event/trigger for review; improve the SVG component before relying on print |
| Markdown image is wrong or duplicated | Multiple reports wrote same SVG names into one image folder | Use `imageDirectoryName: "images/<stem>"` for every report |

If the no-finding report is for a new real scenario, it may still be a valid
negative result. Only change the engine when you can identify a missing
astrological rule, missing sensitive point, or calculation mismatch.

## Validation Checklist

Before trusting or sharing a new report:

- Confirm the birth place coordinates and timezone offset.
- Confirm the event date/time assumption.
- Confirm the event type and varga.
- Decide whether anchors are discovered by the engine or supplied as known
  anchors.
- Check whether the report has at least one finding. If it does not, read the
  no-finding narrative: the scenario may need a different varga, a wider anchor
  window, a custom event domain, or additional sensitive-point modeling.
- For known-anchor parity, compare rasi and divisional longitudes against the
  external source.
- Generate all three output modes: Markdown, visual HTML, and print HTML.
- Spot-check print HTML for grayscale legibility of the timeline and contact
  diagram.
- Run focused tests after code changes:

```sh
swift test --filter 'PPTransitFoundationTests|PPTransitRunnableSamplesTests'
```

## Current Limits

- The PDF examples are runnable, but not every external scenario is guaranteed
  to produce a positive finding until the relevant sensitive-point rules are
  modeled.
- `rectify` currently scores candidates by qualifying findings; deeper
  birth-time boundary explanation should be modeled explicitly when needed.
- JHora parity for divisional longitude is handled through the PP-specific
  projection path. Do not change core divisional longitude behavior for a PP
  report unless the broader library behavior is intentionally being updated.
- Custom event meanings should go through `EventDomainProvider`; custom yogas
  should go through `YogaCatalog` providers instead of hard-coding report text.

