# Mastrology — Agent Guide

This file gives AI agents the context needed to work effectively on this codebase.
This needs to be self updating to keep this accurate.
---

## What This Project Is

**Mastrology** is a Swift Package library for computing and reasoning about Vedic and KP astrology horoscopes. It is a native Swift library for Vedic and KP astrology computation. Do not scaffold or generate large amounts of code speculatively — implement only what is explicitly requested.

---

## Architecture

### Package targets

| Target | Kind | Path | Role |
|--------|------|------|------|
| `Mastrology` | library | `src/` (excludes `main.swift`) | All library code |
| `MastrologyCLI` | executable | `src/main.swift` | Dev runner / smoke test |
| `CSwissEphemeris` | C library | `CSwissEphemeris/` | Vendored Swiss Ephemeris |
| `MastrologyTests` | tests | `tests/` | Unit tests |

Ephemeris data files are bundled from `src/core/ephemeris/SwissEphemeris/EphemerisData/`.

### Module layout

```
src/
├── core/                 # Tradition-neutral primitives
│   ├── aspects/          # DegreeAspect (Western-style degree aspects)
│   ├── bodies/           # Graha, CelestialBody, body types
│   ├── canvas/           # AstroCanvas protocol + shared canvas plumbing
│   ├── comparison/       # Shared comparison helpers
│   ├── context/          # Context, DisplayContext, CalculationOptions
│   ├── cycles/           # Planet/nakshatra cycle primitives
│   ├── display/          # GrahaNames, shared name tables
│   ├── ephemeris/        # Ephemeris protocol, SwissEphemeris FFI, houses, eclipses, sun-time
│   ├── extensions/       # Shared extensions on core types
│   ├── horoscope/        # Horoscope + calc-steps/ (SetOccupied*, CalculateHousePos)
│   ├── math/             # FixNumber and numeric helpers
│   ├── place/            # Place, Longitude, Latitude, Places
│   ├── space/            # Degree, ZodiacSign, Nakshatra27/28, coordinates
│   └── time/             # Moment, PeriodLength
├── vedic/                # Vedic / Parashara system
│   ├── common/           # VedicCalc, VedicCanvas, VedicContext, VedicLookup, navamsa, timing
│   │   ├── bodies/       # VedicGraha + body tables
│   │   ├── dasa/         # nakshatra-dasa lord lookups
│   │   └── display/      # Vedic display name tables
│   ├── parasara/         # Parashara computations
│   │   ├── ashtakavarga/ # Ashtakavarga (BAV/PAV/SAV/SAV-Rao) + tables
│   │   ├── chart/        # VedicChart read-through view
│   │   ├── dasa/         # Dasa timelines — misc-dasa/, rasi-dasa-jhora/, special-dasa/, common/
│   │   ├── divisional/   # DivisionalChart + Varga math (D-1 … D-150)
│   │   ├── matchmaking/  # Kuta (Varna, Gana, Nadi, Yoni, Rajju, …)
│   │   └── strengths/    # FindStronger, ShadBalas, DetailedShadBala
│   ├── jaimini/          # Jaimini karakas + rasi dasas
│   └── experts/          # JHoraCanvas, JHoraChartReport, JHoraExpert
├── kp/                   # KP system
│   └── common/           # KPCalc, KPCanvas, KPContext, KPLookup, sub-lords, significators
├── panchang/             # Panchang — Tithi, Yoga, Karana, Horai, Kaalam, Muhurta, Nakshatra
│   └── common/           # bodies/, display/
├── stellar28/            # Stellar28 — Sarvato Bhadra Chakra, kota-chakra scaffold
│   └── sarvato-bhadra-chakra/common/  # SBCVedha, SBCCanvas, …
├── nadi/                 # Nadi — BhriguBindu
├── transit/              # Transit scrubbers + TransitCoordinator wrapper facade
│   └── common/           # EphemerisSearch, PlanetMover, TransitLocator, TransitEvent
├── analysis/             # Higher-level analysis engines (PP Pushya-paksha transits)
│   └── pp-transits/      # Explain/scan/rectify engine, anchors, reports, samples
├── search/               # Query DSL search module (semi-natural and/or/not queries, multi-system)
│   ├── README.md         # Human usage guide — SearchSystem API, cookbook, options, reports
│   ├── CUSTOMISE.md      # Exhaustive reference + engine extension (facts, systems, lexicon)
│   ├── AI-CONTEXT.md     # AI-agent spec — free-text → query translation (read before translating)
│   ├── samples/          # Worked translation + trace examples (see DharmaKarmadhipatiYoga.md)
│   ├── QuerySearch.swift # Public facade: parse → system → strategy (scan/analytic/auto) → [SearchResult]
│   ├── SearchSystem.swift# Recommended entry point — results, plan, trace, reports per method
│   ├── grammar/          # QueryExpression AST + pegex-backed QueryParser + FactFactory (provider dispatch)
│   ├── facts/            # SearchFact protocol + SearchFactProvider seam + lexicon
│   │   ├── vedic/        # positions, dignity, lordship, relations, aspects
│   │   ├── kp/           # KP facts (sublord identity, signifies, ruling) + KPFactProvider
│   │   ├── stellar28/    # SBC vedha facts (system-neutral overlay)
│   │   └── panchang/     # tithi/karana/yoga/horai/kala/day facts
│   ├── engine/           # SearchOptions/Context/Result, ChartRequirements, SearchChartBuilder, Scan/Analytic strategies
│   ├── closeness/        # Closeness model, ClosenessPolicy, dignity tables, peak refiner
│   └── trace/            # ExpressionTrace, boundary reasons, SearchTraceReport renderer
├── reports/              # Reporting facades for structured horoscope reports
│   ├── common/           # TextReport (Markdown), HTMLReport (visual/print), ReportTimeline, formatting + svg/
│   ├── vedic/            # Vedic horoscope report pages
│   ├── kp/               # KP horoscope and diagnostics reports
│   ├── panchang/         # Panchang report page
│   ├── stellar28/        # Sarvato Bhadra Chakra report page
│   └── search/           # Search/transit result report formatter
├── stellar28/            # kota-chakra scaffold, sarvato-bhadra-chakra (future Stellar28)
└── main.swift            # CLI entry point
tools/
├── JHoraParityCheck/     # Live-JHora parity checker + sample data
│   ├── main.swift        # Single-chart + --sweep-ayanamsas modes
│   ├── scripts/          # generate_ayanamsa_dumps.sh — JHora ayanamsa sweep
│   └── sample-data/      # Mahatma_Gandhi/ + ayanamsas/<NN>_<Name>/
└── ReportExamples/       # Executable for writing sample reports
```

### Transit mover wrapper

When implementing features that need “next transit” / “move next” behaviour, check
`src/transit/TransitCoordinator.swift` before composing individual scrubbers.
The public wrapper type is `TransitCoordinator`; it is the page/controller-style
facade over all current transit scrubbers and returns normalized `TransitMoveInfo`
rows with `body`, `foundUT`, `foundMoment`, and `displayString`.

Use `TransitCoordinator` when a caller needs one configurable transit mover with
history and repeated `moveNext()` calls. It wraps:

- `PlanetLocationScrubber` for planet or Lagna touching a sign cusp or longitude.
- `PlanetMotionScrubber` for direct/retrograde direction changes.
- `MutualAspectScrubber` for exact two-planet 0/120/180/240° angular separations.
- `SolarTimelineScrubber` for solar day/month/year boundaries.
- `LunarTimelineScrubber` for lunar day/month/tithi boundaries.
- `PanchangTransitTracker` for tithi, karana, yoga, and nakshatra boundaries.
- `EclipseFinder` for local/global solar and lunar eclipse events.

The PP transit analysis engine in `src/analysis/pp-transits/` adapts transit
scrubbers into analysis anchors. Stationary anchors wrap `PlanetMotionScrubber`,
mutual trine/seventh anchors wrap `MutualAspectScrubber`, and eclipse anchors
wrap `EclipseFinder`. Keep reusable transit search math in `src/transit`; keep
event-specific reasoning, reports, samples, and Pushya-paksha divisional
projection in `src/analysis/`. Its `YogaCatalog` is provider-driven and uses
query-backed definitions where the existing `src/search` DSL can express the
yoga, with programmatic helpers only for analysis-local gaps. `PPTransitSamples`
contains runnable samples plus a corpus checklist for all 41 PDF examples.

Use the lower-level scrubbers directly only when the feature needs their detailed
result type, injected pure closures for tests, or specialized cursor behaviour.
`TransitCoordinator` is only a wrapper; do not add transit math there. Add new
search algorithms to the appropriate concrete scrubber/tracker, then expose them
through the coordinator if a unified “move next” API is useful.

### Search module documentation

`src/search/` ships four companion markdown files (excluded from the SPM compile target in
`Package.swift` — reference only, not bundled library resources). Pick the doc that matches
the task; do not guess query grammar from code alone.

| Document | Primary audience | Use when |
|----------|------------------|----------|
| [`README.md`](src/search/README.md) | Human developers | Running queries via `SearchSystem`, options, reports, cookbook examples |
| [`CUSTOMISE.md`](src/search/CUSTOMISE.md) | Engine extenders | Full predicate/verb reference, trace/closeness anatomy, adding facts/systems/lexicon |
| [`AI-CONTEXT.md`](src/search/AI-CONTEXT.md) | **AI agents** | Turning free-text astrological conditions into valid, runnable query strings |
| [`samples/DharmaKarmadhipatiYoga.md`](src/search/samples/DharmaKarmadhipatiYoga.md) | Humans + agents | End-to-end worked example: yoga prose → query → `SearchSystem` run → leaf-by-leaf trace |

**Code entry point:** `SearchSystem` (`src/search/SearchSystem.swift`) — preferred facade over
`QuerySearch`. Use `results(from:to:)`, `plan(_:)` (parse/validate without scanning),
`run(from:to:)` (results + full explainability bundle), and `report(from:to:)` (Markdown/HTML).

#### When to read `AI-CONTEXT.md`

Read **`src/search/AI-CONTEXT.md` top to bottom** (or at minimum §1 Mental model, §5 Translation
procedure, §8 NOT expressible, §9 Validation checklist) before you:

- Translate a user's natural-language condition into a search query string.
- Answer whether the search DSL can express a given astrological idea (and how to approximate it if not).
- Produce a **translation playbook**: resolved assumptions, clause-by-clause mapping, runnable
  query string(s), suggested time range/step, and what trace output should confirm.
- Review or implement anything that turns prose/yoga descriptions into `SearchSystem` input.

**Do not** use `AI-CONTEXT.md` when the task is engine implementation (new `SearchFact` types,
`SearchFactProvider` wiring, lexicon changes) — use `CUSTOMISE.md` and the `facts/` / `grammar/`
code instead. **Do not** use it for transit scrubber / `TransitCoordinator` work — that lives under
`src/transit/`.

#### What `AI-CONTEXT.md` contains

Self-contained translation spec (no other search doc required for grammar):

1. **Mental model** — search answers *"WHEN does a condition hold?"* over a time range; subjects
   resolve to grahas; transit vs natal operands; houses as positions; natal yoga via a tiny range
   around the birth moment.
2. **Boolean structure** — `and` / `or` / `not`, precedence, parenthesisation rules.
3. **Subjects & operands** — planets, house lords, sign/star/sub-lords, groups (`benefics`, …),
   `transit`/`natal` qualification.
4. **Predicate grammar** — every supported form (positions, dignity, aspects, KP, panchang, SBC,
   aggregates, divisional scope, transit-to-natal, …).
5. **Translation procedure** — step-by-step clause decomposition and mapping to query text.
6. **Vocabulary tables** — canonical tokens and synonyms.
7. **Semantics & gotchas** — non-obvious behaviour agents must not invent.
8. **NOT expressible — and workarounds** — explicit limits plus approved approximations.
9. **Validation checklist** — run before handing a query to the user or tests.
10. **Free-text → query patterns** and an **EBNF-ish grammar summary**.

#### Agent workflow (free-text → query → run)

1. **Read** `AI-CONTEXT.md` (sections above as needed).
2. **Decompose** the user's condition into clauses; state assumptions (system, divisional chart,
   benefic/malefic lists, orbs) explicitly in the playbook.
3. **Map** each clause to DSL text; parenthesise `or`-groups; use workarounds from §8 when the
   DSL cannot state something literally.
4. **Validate** syntax with `SearchSystem.plan(query)` — catches parse errors and unknown
   predicates with did-you-mean hints (no ephemeris scan).
5. **Execute** (when a range is known) via `SearchSystem.results` or `run`; for a **natal
   structural yoga**, the caller scans a *tiny* window around the birth moment — the trace on the
   first hit shows whether each clause held at birth.
6. **Format** like the sample: see `samples/DharmaKarmadhipatiYoga.md` for expected playbook
   structure and how to read trace leaves. Tests: `tests/search/DharmaKarmadhipatiSampleTests.swift`.

#### Human vs agent doc split

- **Humans** learning the API or copying cookbook queries → `README.md`.
- **Humans** extending the engine → `CUSTOMISE.md`.
- **Agents** producing query strings from prose → `AI-CONTEXT.md` first; cross-check runnable
  examples in `README.md` / the Dharma Karmadhipati sample.

### Tradition-specific vs core code

**Anything specific to an astrology system must live inside that system's folder — never in `core/`.**

`core/` holds tradition-neutral primitives that any system could reuse: degrees, moments, places, ephemeris, bodies, tropical/sidereal coordinates, and generic horoscope structure.

| Folder | What belongs here | Examples |
|--------|-------------------|----------|
| `core/` | Shared astronomy and domain primitives | `Degree`, `Moment`, `Place`, `Graha`, `SwissEphemeris`, `Horoscope`, `SetOccupiedSigns` |
| `vedic/` | Vedic / Parashara-specific logic and display | Navamsa (D-9), `VedicLookup`, `VedicCalc`, `VimsottariDasa`, `JHoraCanvas` |
| `kp/` | KP-specific logic | `KPContext`, `KPLookup`, sub-lords, `KPRulingPlanets`, `KPHouseSignificators` |

**Placement test:** if removing Vedic (or KP) support would make a type, extension, or function unnecessary, it does not belong in `core/`.

Extensions follow the same rule — e.g. `Degree.toNavamsaSign` lives in `vedic/common/VedicDegree+Extensions.swift`, not `core/space/Degree+Extensions.swift`. Display and report formatting for a tradition belong in that tradition's folder (e.g. `vedic/experts/`).

### Horoscope pipeline (current)

Vedic natal chart generation today:

1. **`VedicCalc.generate`** — creates `Horoscope`, populates Lagna + 9 grahas via Swiss Ephemeris (dual tropical/sidereal coordinates), computes sidereal houses, runs enrichment steps.
2. **Enrichment steps** (`core/horoscope/Steps/`) — `SetOccupiedSigns`, `SetOccupiedNakshatra27`, `SetOccupiedHouses` assign sign, nakshatra, and house to each body's coordinates.
3. **`VedicCanvas` / `JHoraCanvas`** — canvas layer applies display names from `DisplayContext` after calculation. Canvas owns display; calc owns positions.

### Design philosophy

- **Protocol-oriented**: core concepts are protocols; concrete types implement them.
- **Pipeline / step pattern**: horoscope generation is a series of small, focused structs — each step enriches a mutable horoscope (e.g. assign signs → assign nakshatras → assign houses).
- **Dual-coordinate model**: every celestial body carries both a `tropical` and `sidereal` position.
- **Canvas handles display**: calculation produces positions; canvas applies language-specific names and text reports.
- **No existential overuse**: prefer concrete generics over `any Protocol` where possible in Swift 6 (e.g. `Horoscope.updateGrahas`).
- **Callable structs**: use `callAsFunction` for computation steps that behave like functions.
- **Namespace enums**: use caseless `enum` for namespacing utilities (no unnecessary classes or singletons).

### Layer dependencies (strict, no cycles)

```
reports, search  →  vedic, kp, sbc, panchang, nadi, transit  →  core  →  CSwissEphemeris (C)
```

Dasa timelines live under `vedic/parasara/dasa/` (there is no separate `predict/` target).
`core/` must not import from `vedic/` or `kp/`. Tradition folders may depend on `core/` but not on each other.

---

## Domain Knowledge

### Celestial bodies (Grahas)
Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, Rahu (North Node), Ketu (= Rahu + 180°).
Ketu is derived, not directly from ephemeris.

### Coordinates
- **Tropical**: ecliptic longitude without ayanamsa correction
- **Sidereal**: tropical minus ayanamsa (≈ 23.85° in 2024 for Lahiri)
- Every body stores both; Vedic sign assignment uses sidereal

### House systems
- **Whole-sign from Lagna** (default Vedic): house 1 = Lagna's sign, each subsequent sign = next house
- **KP cuspal houses**: unequal houses using Placidus or similar, houses have degree-precise cusps

### Nakshatra system
27 nakshatras (Ashwini through Revati), each 13°20'. Each has a lord planet used for Vimsottari Dasa.

### Vimsottari Dasa
120-year planetary period cycle. Sequence: Sun(6), Moon(10), Mars(7), Rahu(18), Jupiter(16), Saturn(19), Mercury(17), Ketu(7), Venus(20).

### KP sub-lord
Each nakshatra is subdivided into 9 sub-divisions by the Vimsottari proportions. The sub-lord is the KP-critical factor for prediction.

---

## Code Conventions

- **Swift 6.2**, strict concurrency (`Sendable`, actors where appropriate)
- File names match the primary type they define
- One primary type per file; related extensions in separate `Type+Topic.swift` files
- Tamil language support for names is a feature — include Tamil string properties on relevant types
- Prefer `struct` over `class`; use `class` only when reference semantics are required (canvases are `final class`)
- No force-unwraps (`!`) in library code; use `throws` or `Optional` + `guard`
- Keep each step struct small and focused — max ~60 lines per step

---

## What Exists vs. What Is Being Built

The canonical "what exists vs. what is being built" status tracker now lives in the
[`README.md` → Feature Scope](README.md#feature-scope) section. Update that table (not this file)
whenever a feature's status changes, and keep it accurate as the codebase evolves.

---

## Important Constraints

- **Tradition-specific code stays in its folder**: navamsa, sub-lords, dasa systems, tradition-specific display — never in `core/` (see Architecture above).
- **Do not over-scaffold**: add files only when explicitly asked. The user is building this step by step.
- **JHora `.jhora` dasa mode is native Swift only**: for `.jhora` dasa behavior, checked-in golden fixtures are the canonical reference; library and test code must never execute external generators at runtime. Dev-only fixture regeneration may use local generators in `tools/` (`generate_dasa.py`, `generate_feature.py`); checked-in fixtures drive tests.
- **Minimal external SPM dependencies**: keep this package essentially self-contained (Swiss Ephemeris is vendored as a C target). One deliberate exception is allowed: the search-module grammar (`src/search/`) depends on **`PegexBuilder`** (a RegexBuilder-like PEG DSL, `modelhike/pegex`, pinned to a specific revision since it has no tagged releases) and its transitive dependency **`pointfreeco/swift-parsing`**. Do not add further external dependencies without explicit approval.
