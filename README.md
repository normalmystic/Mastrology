# Mastrology

A Swift astrology computation library for **Vedic (Parashara)** and **KP (Krishnamurti Paddhathi)** systems, backed by the Swiss Ephemeris.

---

## What It Is

Mastrology is a native Swift library for Vedic and KP astrology computation. It computes planetary positions, house systems, nakshatras, divisional charts, dasa timelines, panchang, and full horoscopes with high astronomical precision — and adds a transit/search engine, a natural-language query DSL, and a Markdown/HTML reporting subsystem on top.

It is a **Swift Package** with a library target and small executables for local development and report generation. There is no UI — display and presentation are handled by canvas/report types in the library (e.g. JHora text reports, HTML reports) or by consumer apps.

---

## Tradition-specific code

Anything specific to an astrology system lives in that system's folder, not in `core/`.

| Folder | Examples |
|--------|----------|
| `core/` | `Degree`, `Moment`, `SwissEphemeris`, `Horoscope`, sign/nakshatra/house enrichment |
| `vedic/` | Navamsa, `VedicCalc`, divisional charts, dasa timelines, `JHoraChartReport` |
| `kp/` | `KPCalc`, sub-lords, significators, ruling planets, KP cuspal houses |

---

## What Works Today

- Swiss Ephemeris via the vendored `CSwissEphemeris` C library (thread-local state — safe per thread)
- Dual tropical + sidereal coordinates (Lahiri ayanamsa default, configurable)
- Vedic natal horoscope: Lagna, nine grahas, sidereal whole-sign houses, enrichment (sign, nakshatra-27, house)
- KP charts: KP ayanamsa, Placidus cusps, sub/sub-sub-lords, house significators, ruling planets
- Divisional charts D-1 … D-150 (varga math)
- Ashtakavarga (BAV/PAV/SAV/SAV-Rao)
- Panchang: tithi, yoga, karana, horai/kaalam day divisions, muhurta, nakshatra
- Dasa timelines: Vimsottari and other nakshatra/planet/rasi dasas, plus the JHora-compat `.jhora` dasa path
- Jaimini karakas + rasi dasas; a Strengths/ShadBala subset
- Special bodies: upagrahas (Dhooma … Upakethu), kala-vela points (Gulika, Maandi, Kala, Mrityu, …), special & chandra lagnas (Shree, Indu, Pranapada, BhriguBindu, Bhava/Hora/Ghati/Vighati), 35 sahamas, sphutas, bhava/graha arudhas, varnadas
- Tajaka annual charts: varsha/maasa/sixty-hour pravesh charts, Muntha, and Tajaka sign aspects/deeptamsa helpers
- Kuta match-making (10 kutas); Sarvato Bhadra Chakra vedha; Nadi Bhrigu Bindu
- Transit/search scrubbers: longitude crossings, retrograde-aware planet motion, planet/lagna locators, exact two-planet angular-separation scrubber, panchang boundary trackers, solar/lunar timelines, eclipse lookup, and the `TransitCoordinator` facade
- **PP Transit Analysis** (`src/analysis/pp-transits/`) — Pushya-paksha stationary/mutual-aspect/eclipse anchor analysis over divisional longitudes, with explain/scan/rectify facades and Markdown/HTML reports
- **Query DSL search** (`src/search/`) — semi-natural `and`/`or`/`not` queries over a time range (see below)
- **Reports** (`src/reports/`) — Markdown and self-contained HTML (visual + print) for Vedic, KP, Panchang, SBC, and Search
- JHora-style text chart dump (`JHoraCanvas.dumpHoroscope()`)
- English and Tamil graha display names via `DisplayContext`

---

## Query DSL Search

The search stack parses a semi-natural query, picks a strategy, scans a time range, and returns **ranked** `SearchResult`s with closeness scores and an explainable trace. The recommended entry point is **`SearchSystem`** (`src/search/SearchSystem.swift`) — a facade over `QuerySearch` that hands back results *and* every explainability facet (traces, fact-leaves, closeness, boundary reasons) and reports, each via its own method.

```swift
let system = SearchSystem(options: .default)
let start = Moment(2024, 1, 1, 0, 0, 0, Places.defaultPlace)
let end   = Moment(2024, 12, 31, 0, 0, 0, Places.defaultPlace)

// Run a query over a date range
let results = try await system.results("sun in leo and moon in cancer", from: start, to: end)

// Dry-run: parse + requirements + chosen strategy, no scan
let plan = try system.plan("count(malefics in 8) >= 2")

// One scan → results + every explainability facet
let x = try await system.run("jupiter aspects moon", from: start, to: end)
print(x.traceText())

// Run + render a report (Markdown/HTML), with trace
let report = try await system.report("jupiter aspects moon", from: start, to: end)
```

### Search documentation

| Document | Audience | Purpose |
|----------|----------|---------|
| [`src/search/README.md`](src/search/README.md) | Developers | Task-focused tour: `SearchSystem` API, query cookbook, options, reports, trace output |
| [`src/search/CUSTOMISE.md`](src/search/CUSTOMISE.md) | Extend the engine | Exhaustive verb/predicate reference, trace/closeness model, custom lexicon, new `SearchFact` / `AstroSystem` |
| [`src/search/AI-CONTEXT.md`](src/search/AI-CONTEXT.md) | **AI agents** | Free-text → query translation spec: mental model, full grammar, vocabulary, semantics, what is *not* expressible, validation checklist |
| [`src/search/samples/DharmaKarmadhipatiYoga.md`](src/search/samples/DharmaKarmadhipatiYoga.md) | Developers & agents | Worked example: yoga description → query strings → `SearchSystem` run → verbatim trace (backed by `DharmaKarmadhipatiSampleTests`) |

**Choosing a doc:** run a known query or explore the API → `README.md`. Add predicates or a new astrology system → `CUSTOMISE.md`. An LLM or agent must turn *"Mars and Saturn in mutual aspect, both exalted"* into a runnable string → read **`AI-CONTEXT.md` first** (then validate with `system.plan(query)` before scanning). These files are excluded from the compiled library target in `Package.swift`; they are repository reference only.

Highlights:

- **Multi-system**: Vedic + KP today, extensible via the `AstroSystem` enum and the `SearchFactProvider` seam. A KP predicate (`signifies <house>`, `is sublordof …`, `is ruling`) auto-runs the query on a KP chart; SBC vedha is a system-neutral overlay; `SearchOptions.system` can force a system.
- **Predicate coverage**: positions, dignity, lordship, relations, graha/degree/star-28 aspects, SBC vedha, KP, panchang, changes, comparison/range (`> 280`, `1..3`), `within N` orb, `count`/`any`/`all` aggregates, divisional scope (`in navamsa …`), and transit-to-natal.
- **Strategies**: configurable `scan` / `analytic` / `auto` over the transit engine, with a lightweight per-system `SearchChartBuilder`.
- **Closeness ranking**: per-predicate metrics, AST aggregation, peak-over-time with parabolic refinement, and sorting.
- **Lock-free parallel scan**: each task builds its own ephemeris context (Swiss Ephemeris keeps global state in thread-local storage), so parallel scans run without serialization and match the serial result exactly.
- **Explainability**: full `ExpressionTrace` + `SearchTraceReport` so you can see exactly why each result matched.

See `QuerySearch.sampleQueries` for a catalog of representative queries.

---

## Transit Wrapper

`TransitCoordinator` in `src/transit/TransitCoordinator.swift` is a stateful wrapper facade over the transit scrubbers. It is intended for callers that want one page/controller-style API instead of talking to each scrubber directly.

Configure one movement with a `set...` method, then repeatedly call `moveNext()`. Each successful call appends a display-ready `TransitMoveInfo` row to `moves` and returns the same row. The row contains the related body when there is one, the found Julian UT, the local `Moment`, and a short display string.

The wrapper currently covers:

- Planet or Lagna touching a sign cusp via `PlanetLocationScrubber`.
- Planet or Lagna touching an explicit longitude via `PlanetLocationScrubber`.
- Planet direction changes via `PlanetMotionScrubber`.
- Exact two-planet angular separations via `MutualAspectScrubber` / `setMutualAspect(...)`.
- Solar day/month/year boundaries via `SolarTimelineScrubber`.
- Lunar day/month/tithi boundaries via `LunarTimelineScrubber`.
- Tithi, karana, yoga, and nakshatra boundaries via `PanchangTransitTracker`.
- Local/global solar and lunar eclipse events via `EclipseFinder`.

`TransitCoordinator` does not implement transit math itself. It owns only wrapper state: the active scrubber, the next search seed, and the accumulated move history. Accuracy and detailed event data remain in the concrete scrubbers.

---

## Reports

`src/reports/` provides structured report facades for Vedic, KP, Panchang, SBC, and Search, rendered as:

- **Markdown** via `markdown` / `writeMarkdown` (SVG charts embed as data URIs or linked assets).
- **Self-contained HTML** via `html` / `writeHTML` in two modes: `visual` (rich colour, per-tradition accent theme, sticky contents rail, collapsible sections, proportional Vimsottari dasa timeline) and `print` (black/white, page-break-aware). HTML embeds inline SVG charts.

Run `swift run ReportExamples` to write sample reports for every tradition and format into `tools/ReportExamples/reports-output/`.

---

## Building & Running

```bash
# Build library + executables
swift build

# Run the dev CLI (prints a JHora-style natal chart for the moment in main.swift)
swift run MastrologyCLI

# Compare Mastrology against the bundled live-JHora Gandhi fixture
swift run JHoraParityCheck

# Write sample Markdown + HTML reports for all traditions
swift run ReportExamples

# Run the test suite (440+ tests)
swift test
```

> Golden fixtures under `tests/jhora-compat/golden/` are produced offline by the
> dev-only Python generators in `tools/PyJHora-Parity/`. The Swift library and CI
> never execute Python at runtime — checked-in JSON is the canonical reference.

### Package targets

| Target | Kind | Description |
|--------|------|-------------|
| `Mastrology` | library | Main library — import in apps |
| `MastrologyCLI` | executable | Executable smoke test |
| `JHoraParityCheck` | executable | Parity checker against JHoraKit `chart.json` fixtures |
| `ReportExamples` | executable | Writes sample reports in all formats |
| `CSwissEphemeris` | C library | Vendored Swiss Ephemeris C code |
| `MastrologyTests` | tests | Main test target |

---

## Tech Stack

| Layer | Technology |
|-------|------------|
| Language | Swift 6.2 (strict concurrency) |
| Package manager | Swift Package Manager |
| Ephemeris engine | Swiss Ephemeris (vendored C library, thread-local state) |
| Ayanamsa | Lahiri (default), configurable via `VedicCalculationOptions` |
| House system | Whole-sign from Lagna (Vedic); Placidus cusps (KP) |
| Traditions | Vedic Parashara, KP (both working) |
| Dependencies | Essentially self-contained; the search grammar uses `PegexBuilder` (`modelhike/pegex`) + its transitive `pointfreeco/swift-parsing` (deliberate, pinned exception) |

---

## Domain Vocabulary

| Term | Meaning |
|------|---------|
| Graha | Planet (Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, Rahu, Ketu) |
| Lagna | Ascendant (1st house cusp) |
| Nakshatra | Lunar mansion — 27-star division of the zodiac |
| Navamsa | D-9 divisional chart sign |
| Ayanamsa | Sidereal offset between tropical and sidereal zodiac |
| Dasa | Planetary period system (Vimsottari: 120-year cycle) |
| KP | Krishnamurti Paddhathi — cuspal-house-focused Vedic sub-system |
| Sub-lord | KP: nakshatra sub-division lord of a cusp or body |
| Upagraha | Shadow/auxiliary point (e.g. Gulika, Maandi, Dhooma) |
| Sahama | Sensitive lot computed from planet/lagna longitudes |
| Tajaka | Annual (varshaphala) chart system; Muntha is its progressed point |
| Canvas | Display layer that applies names/reports on top of a calculated horoscope |

---

## Feature Scope

This is the canonical "what exists vs. what is being built" tracker. Keep it accurate as the codebase evolves.

| Status | Item |
|--------|------|
| ✅ Built | `CSwissEphemeris` C target and Swiss Ephemeris FFI (`SwissEphemeris.swift`) — includes a public ayanamsa-mode registry/alias lookup (incl. custom Jagannatha-compatible and True Chitrapaksha modes, validated against live JHora) and configurable true/mean lunar-node mode through `VedicCalculationOptions.bodies.lunarNodesPositionType` |
| ✅ Built | Ephemeris data bundled as SPM resources |
| ✅ Built | Core domain models — `Degree`, `ZodiacSign`, `Nakshatra27`, `Graha`, `Place`, `Moment`, `Horoscope` |
| ✅ Built | Dual-coordinate ephemeris pipeline (tropical + sidereal via `VedicContext`) |
| ✅ Built | Horoscope enrichment steps — signs, nakshatras, houses (`SetOccupied*`) |
| ✅ Built | Vedic natal calculation — `VedicCalc`, `VedicCanvas`, `VedicGraha` |
| ✅ Built | Navamsa sign (D-9) — `vedic/common/VedicDegree+Extensions.swift` |
| ✅ Built | JHora text chart report — `JHoraChartReport`, `JHoraCanvas.dumpHoroscope()` |
| ✅ Built | `MastrologyCLI` executable for local dev (`swift run MastrologyCLI`) |
| ✅ Built | KP sub map (`kp/common/sub-calc/`) — 249 subs / 2193 sub-subs, `KPSub`/`KPSubSub`, `DegAspect` (validated) |
| ✅ Built | Divisional charts (`vedic/parasara/divisional/`) — D-1 … D-150 varga math (validated) |
| ✅ Built | Ashtakavarga (`vedic/parasara/ashtakavarga/`) — BAV/PAV/SAV/SAV-Rao + tables, trikona/ekadhipatya sodhana and pindas (validated, incl. JHora sodhana golden) |
| ✅ Built | Panchang (`panchang/`) — Tithi, Yoga, Karana (validated), Yogi/Avayogi point, Horai/Kaalam day divisions, Muhurta, expanded JHora-style day features on `Panchang` (trikalam, sankranti, abhijit/brahma/godhuli muhurta, durmuhurta, amrita gadiya, varjyam), Tamil and Hijri calendars, vratha finder, and Pancha Pakshi timeline |
| ✅ Built | Kuta match-making (`vedic/parasara/matchmaking/`) — 10 kutas (validated) |
| ✅ Built | SBC vedha (`stellar28/sarvato-bhadra-chakra/common/`) — star/sign vedha tables + star dristi (validated) |
| ✅ Built | Nadi Bhrigu Bindu (`nadi/`) (validated) |
| ✅ Built | Dasa timeline core + Vimsottari (`vedic/common/dasa/`, `vedic/parasara/dasa/`) — Parashara nakshatra/panchang/planet dasas, Sudarshana/Kalachakra (validated) |
| ✅ Built | JHora `.jhora` dasa wave (`misc-dasa/`, `rasi-dasa-jhora/`, `special-dasa/`) — routed via `DasaSystem` + `DasaId.native` (validated) |
| ✅ Built | Jaimini rasi dasas (`vedic/jaimini/rasi-dasa/`) + traditional `*New` engines in `DasaId.addedNewly` (validated) |
| ✅ Built | Sudarshana Chakra chart (`vedic/parasara/chart/SudarshanaChakra.swift`) — independent 3-wheel chart (Lagna / Moon / Sun whole-sign views over the same placements), modelled like `BhavaChart`. Reachable via `VedicChart.sudarshanaChakra()` |
| ✅ Built | Sudarshana Chakra dasa (`rasi-dasa-jhora/SudarsanaChakraDasa.swift`) — routed via `VedicChart.dasa(.sudarsanaChakra)` (validated) |
| ✅ Built | Unified dasa surface (`DasaSystem`, `VedicChart.dasa(_:)`) — single chart-level entry for all routed ids (validated) |
| ✅ Built | Strengths / FindStronger / ShadBalas + DetailedShadBala (`vedic/parasara/strengths/`) (validated) |
| ✅ Built | Jaimini karakas + rasi dasas (`vedic/jaimini/`) (validated) |
| ✅ Built | Transit engine (`src/transit/`) — crossing finder, retrograde-aware `PlanetMover`, transit locators/scrubbers, exact mutual-aspect scrubber (`MutualAspectScrubber`), solar/lunar timelines, panchang boundary trackers, eclipse facades, and `TransitCoordinator` wrapper facade over all current scrubbers (validated with synthetic search tests) |
| 🟡 Partial | PP Transit Analysis (`src/analysis/pp-transits/`) — Pushya-paksha stationary transit, mutual trine/seventh, and eclipse-anchor analysis with PVR/JHora divisional longitude projection, event-domain/yoga/report registries, query-backed yoga definitions where the existing Search DSL can express them, explain/scan/rectify facades, runnable sample fixtures, a 41-example corpus checklist, and Markdown/HTML reports. Tests cover core divisional math, selected live-JHora JSON divisional longitude parity, mutual-aspect scrubber, coordinator hook, and Ex7-style known-anchor flow; the remaining expansion is converting every corpus entry into fully runnable golden assertions. |
| ✅ Built | Query DSL search module (`src/search/`) — semi-natural `and`/`or`/`not` queries with grouping/precedence via a pegex-backed `QueryParser`; **multi-system** (Vedic + KP today, extensible via `AstroSystem` + the `SearchFactProvider` seam): a KP predicate (sub/sub-sub-lord identity, `signifies <house>`, `is ruling`) auto-runs the query on a KP chart (KP ayanamsa + Placidus cusps), SBC vedha is a system-neutral overlay, and `SearchOptions.system` forces a system; full predicate coverage (positions, dignity, lordship, relations, graha/degree/star-28 aspects, SBC vedha, KP, panchang, changes, comparison/range, `within N` orb, `count`/`any`/`all` aggregates, divisional scope, transit-to-natal); configurable scan/analytic/auto strategies over the transit engine; lightweight `SearchChartBuilder` (per-system); first-class closeness ranking (per-predicate metrics, AST aggregation, peak-over-time + parabolic refine, sort); lock-free parallel scan via `TaskGroup` with one ephemeris context per task (Swiss Ephemeris global state is thread-local `__thread`, so per-thread contexts run concurrently without serialization); full `ExpressionTrace` + `SearchTraceReport`/`QuerySearchReport` (validated, incl. Gandhi golden chart + KP/SBC + analytic==scan + parallel==serial + a 16×-concurrent determinism stress test, since ThreadSanitizer is unavailable on the local toolchain) |
| ✅ Built | Reports subsystem (`reports/`) — structured report facades for Vedic, KP, Panchang, SBC, and Search rendered as Markdown (`markdown`/`writeMarkdown`) or self-contained HTML (`html`/`writeHTML`) in `visual` (rich colour) and `print` (black/white, page-break-aware) modes; SVG charts embed as data URIs / linked assets (Markdown) or inline SVG (HTML); Vedic reports surface chart conditions and Ashtakavarga pindas, Panchang reports surface expanded calendar/Hijri/Pancha Pakshi rows; the **visual** theme adds a per-tradition accent (`ReportTheme`), a sticky contents rail, collapsible `<details>` sections, and a proportional Vimsottari dasa timeline (`ReportTimeline`) — print/Markdown stay flat/tabular and unchanged; `ReportExamples` executable writes sample reports in every format |
| ✅ Built | JHora compat test harness + shared primitives (`tests/jhora-compat/`) — 445 tests passing |
| ✅ Built | Shared dasa primitives (`vedic/common/dasa/`) — active infrastructure (`DasaTimeline`, `DasaId`, `VimsottariDasaSystem`, nakshatra-dasa math) reused across parasara dasas, KP, panchang, search, and strengths; the `VimsottariDasa` engine itself lives in `vedic/parasara/dasa/` and is JHora-validated |
| ✅ Built | KP chart pipeline (`kp/common/`) — `KPContext` (Krishnamurti ayanamsa, topocentric, Placidus cusps), `KPCalc`/`KPCanvas` full natal calc + sub/sub-sub annotation (validated); higher-level KP judgment remains deferred (see To build) |
| ✅ Built | KP ruling planets + house significators (`KPRulingPlanets` / `KPHouseSignificators` / `KPPlanetSignifications` with `KPCalc` convenience methods) — wired into reports and search facts; nodes participate as significators (smoke-tested). No dedicated node-expansion rules and no JHora significator golden yet |
| ✅ Built | Bhava chart + arudhas (`vedic/parasara/chart/BhavaChart.swift`, `vedic/parasara/divisional/calc/*Arudha*`, `VedicSpecialBodyNames`) (validated) |
| ✅ Built | Tajaka / Varshaphal (`vedic/parasara/tajaka/Tajaka.swift`) — annual/monthly/60-hour pravesh charts (via `SolarReturnTransit`), Muntha, sign aspects, deeptamsa/Ithasala, lord of year/month; Tajaka annual dasas (Mudda, Patyayini, Varsha Vimsottari, Varsha Narayana) routed via `DasaSystem`. JHora golden for charts + lord of year (lord of month not yet golden-validated) |
| ✅ Built | Vedic auxiliary points (`vedic/parasara/chart/VedicSpecialBodies.swift`) — sahams, sphutas (sphuta JHora golden), upagrahas, kala-vela points (Gulika/Maandi/…), special and chandra lagnas (validated) |
| ✅ Built | Vedic house judgment + chart conditions (`vedic/parasara/chart/VedicHouseExtras.swift`, `VedicChartConditions.swift`, `VedicPlanetAttributes.swift`) — argala, baadhaka, marakas, longevity markers; combust/graha-yuddha/retrograde, vimsopaka/vaiseshikamsa varga balas, varnada (validated) |
| 🟡 Partial | Sunrise-relative panchang — sunrise/sunset ephemeris (`core/ephemeris/SunTime.swift`) and sunrise-anchored day divisions (Horai, Kaalam, Muhurtas, weekday) are built; the sunrise-anchored pancha-anga day model (tithi/yoga/karana/nakshatra *at sunrise*, end times, multi-per-day, vedic day date) is still pending — pancha-anga is currently instant-only |
| 🔲 To build | KP judgment — prediction layer (Prashna/horary, fructification, significator-chain synthesis, RP + significator + dasha event timing); KP chart pipeline and significators already built |
| 🔲 Future | Stellar28 |
| 🔲 Future | PDF report rendering pipeline (HTML reports already built; PDF export still pending) |

---

## Value compatibility checking

Mastrology is validated against **Jagannatha Hora (JHora)** — the de facto reference for Vedic chart software. Compatibility is checked in two complementary ways: checked-in golden fixtures for CI (originally produced via PyJHora), and a live oracle checker against real JHora extractions.

```
                    ┌─────────────────────────────────────┐
                    │         JHora (reference)           │
                    └──────────────┬──────────────────────┘
                                   │
              ┌────────────────────┼────────────────────┐
              │                    │                    │
              ▼                    ▼                    ▼
     PyJHora (Python)      JHoraKit extract      (same ephemeris
     offline generators    chart.json             data bundled
              │                    │               in Swift)
              ▼                    ▼
     tests/jhora-compat/   tools/JHoraParityCheck/
     golden/*.json          (live oracle CLI)
              │                    │
              └────────┬───────────┘
                       ▼
              Mastrology Swift code
              swift test  /  swift run JHoraParityCheck
```

### Golden fixtures + `swift test` (PyJHora-Parity)

The primary CI gate is `tests/jhora-compat/` — 445+ golden tests that assert Mastrology output against checked-in JSON fixtures. Fixtures cover the natal pipeline, divisional charts, ashtakavarga, panchang, matchmaking, dasa timelines (60+ systems), Tajaka, sphuta, shadbala, and more.

**Important:** the Swift library and CI **never execute Python at runtime**. Golden JSON is the canonical reference once checked in.

Fixtures are produced offline by dev-only generators in [`tools/PyJHora-Parity/`](tools/PyJHora-Parity/):

| Script | Output |
|--------|--------|
| `generate_dasa.py` | `tests/jhora-compat/golden/dasa/<id>.json` |
| `generate_feature.py` | `tests/jhora-compat/golden/<feature>/default.json` |

PyJHora is not vendored — place it at `compare/PyJHora-main/` (symlink is fine) and run the scripts with a PyJHora virtualenv. The generators point PyJHora at the same bundled Swiss Ephemeris data the Swift library uses.

```bash
# Regenerate a dasa golden, then verify
cd tools/PyJHora-Parity
python3 generate_dasa.py \
  --dasa-id vimsottari \
  --output ../../tests/jhora-compat/golden/dasa/vimsottari.json

# from repo root
swift test --filter 'DasaGoldenTests|FeatureJHoraGoldenTests|ShadBalaJHoraGoldenTests'
```

Most golden suites run with `calcBehavior = .jhora` so the Swift pipeline matches JHora's calculation modes. See [`tools/PyJHora-Parity/README.md`](tools/PyJHora-Parity/README.md) for setup, shadbala compatibility notes, and the full generator reference.

### Live oracle checker (JHoraParityCheck)

For end-to-end checks against **live JHora** (not PyJHora), use [`tools/JHoraParityCheck/`](tools/JHoraParityCheck/). This executable reads a JHoraKit `chart.json` extraction, recomputes the same chart in Mastrology, and reports body longitude deltas and divisional sign mismatches. It is the right tool when you need to confirm parity against the actual Windows JHora binary — for example after ephemeris flag changes, ayanamsa tweaks, or new divisional vargas.

With no arguments it uses the bundled Gandhi sample (`tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json`):

```bash
swift run JHoraParityCheck
```

To check a fresh live extraction, produce `chart.json` with JHoraKit and pass it in:

```bash
# in JHoraKit repo
JHORA_OUT_DIR=/tmp/jhora_full_check \
  swift run jhora-extract --jhd "/path/to/chart.jhd"

# in Mastrology repo
swift run JHoraParityCheck \
  --chart-json /tmp/jhora_full_check/Mahatma_Gandhi/<timestamp>/chart.json \
  --flag-sweep
```

`--flag-sweep` helps diagnose systematic Swiss Ephemeris flag/profile differences. The checker uses Mastrology's computed ayanamsa (it does not trust JHora's exported ayanamsa value) so drift in our own ephemeris path is caught. It exits non-zero on planet or divisional sign failures — suitable as a future CI gate once known gaps are closed.

See [`tools/JHoraParityCheck/README.md`](tools/JHoraParityCheck/README.md) for Gandhi defaults, override flags (`--date`, `--time`, `--lon`, `--lat`, `--ayanamsa`), and current known parity gaps (e.g. D2 Hora, D108 Ashtottaramsa).

---

## Source Layout

```
src/
├── core/        # Tradition-neutral primitives shared by all systems
│   ├── aspects/     # DegreeAspect (Western-style degree aspects)
│   ├── bodies/      # Graha, CelestialBody, coordinates on bodies
│   ├── canvas/      # AstroCanvas protocol + shared canvas plumbing
│   ├── ephemeris/   # Swiss Ephemeris FFI, ayanamsa, houses, eclipses
│   ├── horoscope/   # Horoscope model + enrichment calc-steps
│   ├── place/ space/ time/ math/ context/ display/ … # domain primitives
├── vedic/       # Vedic / Parashara
│   ├── common/      # VedicCalc, VedicCanvas, VedicContext, VedicLookup, navamsa
│   ├── parasara/    # ashtakavarga, divisional (D-1…D-150), matchmaking, chart, dasa, tajaka
│   ├── jaimini/       # Jaimini karakas + rasi dasas
│   ├── parasara/strengths/  # FindStronger, ShadBalas, DetailedShadBala
│   └── experts/     # JHoraCanvas, JHoraChartReport
├── kp/          # KP — KPCalc, KPContext, sub-lords, significators, ruling planets
├── panchang/    # Tithi, Yoga, Karana, Horai, Kaalam, Muhurta, Nakshatra
├── stellar28/   # Sarvato Bhadra Chakra (vedha), kota-chakra scaffold
├── nadi/        # Bhrigu Bindu
├── transit/     # Transit scrubbers + TransitCoordinator wrapper facade
├── analysis/    # Higher-level analysis engines (PP Pushya-paksha transits)
├── search/      # Query DSL search module (semi-natural and/or/not, multi-system)
├── reports/     # Markdown + HTML (visual/print) report facades per tradition
└── main.swift   # CLI entry point

tools/
├── JHoraParityCheck/   # Live-JHora parity checker + sample data
├── PyJHora-Parity/     # Dev-only Python generators for checked-in JHora golden fixtures
└── ReportExamples/     # Writes sample reports (Markdown + HTML) for all traditions
```
