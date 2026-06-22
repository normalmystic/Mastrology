# Mastrology Search

A natural-ish **query language** for finding *when* astrological conditions hold over a time
range. Write a query like `moon in aries and jupiter aspects moon`, give it a start and end
date, and get back **ranked, fully-explained** time intervals.

```swift
let system = SearchSystem(options: SearchOptions(sort: .byPeakCloseness))
let hits = try await system.results("jupiter aspects moon and not saturn is retrograde",
 from: start, to: end)
```

This README is a **task-focused tour** built around the `SearchSystem` facade, with a large
[query cookbook](#query-cookbook).

| Doc | Use when |
|-----|----------|
| **[CUSTOMISE.md](./CUSTOMISE.md)** | Exhaustive verb list, vocabulary tables, trace/closeness model, extending the engine |
| **[AI-CONTEXT.md](./AI-CONTEXT.md)** | **AI agents:** free-text conditions → query strings (grammar, semantics, workarounds, validation checklist) |
| **[samples/DharmaKarmadhipatiYoga.md](./samples/DharmaKarmadhipatiYoga.md)** | Full worked translation + trace example |

Also indexed from the repo root [`README.md`](../../README.md) and [`AGENTS.md`](../../AGENTS.md).

---

## Contents

1. [The two entry points](#the-two-entry-points)
2. [Quick start](#quick-start)
3. [Building moments & places](#building-moments--places)
4. [Writing queries](#writing-queries)
 - [Boolean structure](#boolean-structure)
 - [Predicate cheat-sheet](#predicate-cheat-sheet)
 - [Aggregates & quantifiers](#aggregates--quantifiers)
 - [Query sugar](#query-sugar)
 - [Divisional scope](#divisional-scope)
 - [Systems (Vedic / KP / SBC)](#systems-vedic--kp--sbc)
 - [Natal & transit-to-natal](#natal--transit-to-natal)
5. [Getting results & explainability](#getting-results--explainability)
 - [What's in a `SearchResult`](#whats-in-a-searchresult)
 - [The `SearchExplanation` bundle](#the-searchexplanation-bundle)
 - [Each facet on its own](#each-facet-on-its-own)
 - [What a trace contains](#what-a-trace-contains)
 - [Output gallery — every facet](#output-gallery--every-facet)
6. [Reports (Markdown / HTML)](#reports-markdown--html)
7. [Search options](#search-options)
8. [Query cookbook](#query-cookbook)
9. [Worked end-to-end examples](#worked-end-to-end-examples)
10. [Customising](#customising)
11. [Errors](#errors)
12. [Where to go next](#where-to-go-next)

---

## The two entry points

| Type | Use it for |
|------|-----------|
| **`SearchSystem`** *(recommended)* | A facade that runs a search and hands back results **and** every explainability facet (traces, fact-leaves, closeness, boundary reasons) and reports — each via its own method. |
| **`QuerySearch`** | The underlying engine. Use directly for fine control, or to plug in a custom lexicon / fact provider. `SearchSystem` wraps it. |

Both take the same configuration:

```swift
let system = SearchSystem(
 options: .default, // SearchOptions (mode, step, sort, orb, …)
 natal: nil, // optional natal Moment → enables `natal …` operands
 lexicon: .shared, // word→entity tables (extensible — see CUSTOMISE.md)
 sugarLexicon: .default, // syntax sugar tables (house sets, macro phrases)
 display: DisplayContext() // output names language (English / Tamil)
)

// Or wrap an engine you already built:
let system2 = SearchSystem(engine: QuerySearch(options: .default))
```

---

## Quick start

```swift
import Mastrology

let place = Places.defaultPlace
let start = Moment(2024, 1, 1, 0, 0, 0, place)
let end = Moment(2024, 12, 31, 0, 0, 0, place)

let system = SearchSystem(options: SearchOptions(sort: .byPeakCloseness))

let results = try await system.results("moon in aries and not saturn is retrograde",
 from: start, to: end)

for r in results {
 print("#\(r.rank) \(r.start.date) → \(r.end.date) \(r.message)")
}
```

Every method is `async throws`: it throws on a parse error and returns ranked results (or the
requested facet) on success.

---

## Building moments & places

```swift
// A built-in place
let trichy = Places.defaultPlace

// A custom place (longitude / latitude in decimal degrees)
let london = Place("London", longitude: -0.1276, latitude: 51.5072, timezoneAbbr: "GMT")

// A moment: year, month, day, hour, minute, second, place
let when = Moment(2024, 6, 17, 9, 30, 0, london)
```

The search range is `[from, to]`, stepped at the configured [step granularity](#search-options).

---

## Writing queries

A query is a boolean combination of **predicates**. A predicate is a run of space-separated
words such as `moon in aries`, `saturn is retrograde`, or `count(malefics in 8) >= 2`.

- **Case-insensitive** — `Moon IN Aries` == `moon in aries`.
- Names accept **synonyms / abbreviations** — `mo`/`moon`, `ari`/`aries`/`sign1`, `jup`/`jupiter`.
- `and`, `or`, `not` are **reserved** operators; everything else is predicate content.

### Boolean structure

```text
moon in aries
moon in aries and sun in leo
moon in aries or moon in taurus
not saturn is retrograde
(moon in aries or moon in taurus) and not saturn is retrograde
```

**Precedence** (tightest first): `not` > `and` > `or`.

```text
a and b or c == (a and b) or c
not a and b == (not a) and b
```

Parentheses override; nesting is unlimited.

### Predicate cheat-sheet

> The full verb list, every synonym, and the vocabulary tables live in
> [CUSTOMISE.md → Predicate reference](./CUSTOMISE.md#predicate-reference).

| Category | Example query | Finds |
|----------|---------------|-------|
| Sign | `moon in aries` | Moon in Aries (sidereal) |
| Sign + degrees | `moon in taurus 0 10` | Moon in 0–10° Taurus |
| House | `mars in 7` | Mars in the 7th house |
| Nakshatra | `moon in rohini` | Moon in Rohini |
| Pada | `moon pada == 2` | Moon in the 2nd pada |
| Decanate / half | `sun in decanate 2` · `sun in half 1` | drekkana / sign-half |
| Dignity state | `jupiter is exalted` · `mars is debilitated` · `saturn is retrograde` | planet state |
| Nature | `mars is malefic` · `venus is benefic` | functional/natural nature |
| Dignity position | `sun in own` · `mercury in moolthrikona` · `jupiter in friendly` | own sign / moolatrikona / natural friend-enemy-neutral sign |
| Conjunction (by sign) | `moon with sun` | same sign |
| Same nakshatra (27) | `mars samestar saturn` | same star |
| Same nakshatra (28) | `mars samestar28 saturn` | same 28-fold star |
| Ordering | `venus ahead sun` · `venus behind sun` | zodiacal order |
| Speed | `mercury speed fast` · `… slow` · `… retrograde` | speed class |
| Graha dristi (aspect) | `jupiter aspects moon` | Vedic sign aspect |
| 28-star aspect | `jupiter star28aspects moon` | Stellar-28 aspect |
| Affliction | `mars afflicts venus` | malefic affliction |
| Degree aspect | `sun conjoins moon within 5` | conjunction inside a 5° orb |
| Named degree aspect | `mars degaspects trine saturn within 2` · `… opposition …` | exact-angle aspect |
| Aspect group | `mars degaspects major saturn within 3` · `… minor …` | major / minor aspect set |
| Comparison | `saturn longitude > 280` | scalar compare on a property |
| House range | `sun house in 1..3` | house between 1 and 3 |
| Lord chains (subjects) | `10th lord in cancer` · `signlordof moon is exalted` · `starlordof signlordof 10th in 9` | house-lord / dispositor logic |

Property verbs usable with comparisons (`> < >= <= == !=`) or ranges (`in a..b`):
`longitude`, `speed`, `sign`, `star`, `pada`, `house`, `decanate`, `half`.

### Aggregates & quantifiers

Quantify over a group (`benefics`, `malefics`, `planets`):

```text
count(malefics in 8) >= 2 # at least two malefics in the 8th
any(benefics in 1) # any benefic in the 1st
all(planets is retrograde) # every graha retrograde
count(planets longitude > 180) >= 5
```

`count(...)` needs a trailing comparison; `any(...)` / `all(...)` do not. Any aggregate can
be negated: `not all(planets is retrograde)`.

### Query sugar

Before the canonical parser runs, a strict sugar layer expands compact syntax into ordinary
boolean predicates. The readable expanded query is shown in `QueryPlan.description` when it
differs from the original; when a readable form keeps scoped braces, `Canonical:` shows the
flattened parser input.

The sugar layer is deterministic. It never guesses, drops clauses, or retries a failed
expanded parse as if nothing happened. Unsupported sugar/CNL throws a `QuerySugarError`, and
expanded parse failures include both the original and expanded query.

```text
mercury in [1, 4, 5, 7, 9, 10]
moon in [aries, taurus]
jupiter aspects [moon, lagna]
all([9th lord, 10th lord] in kendraOrTrikona)
none([mars, saturn, rahu, ketu] afflicts [9th lord, 10th lord])
[9th lord, 10th lord] in kendraOrTrikona
[mars, saturn, rahu, ketu] not afflicts [9th lord, 10th lord]
in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }
9th lord exchanges 10th lord
9th lord mutual aspects 10th lord
9th lord dignified
```

Built-in house sets: `kendra`, `trikona`, `kendraOrTrikona`, `dusthana`, `upachaya`,
`panapara`, and `apoklima`.

Sugar also normalizes spaced/hyphenated lord phrases:
`sign lord of` / `sign-lord-of` -> `signlordof`, with the same pattern for
`starlordof`, `sublordof`, `subsublordof`, and `houselordof`.

Controlled natural-language templates are finite and hard-error when unsupported. Supported
forms include `neither [9th lord, 10th lord] is afflicted`, `both [9th lord, 10th lord] are
dignified`, `both lords are in kendra or trikona` when an explicit list appeared earlier, and
`the yoga is strongest during the dasha of either lord` when an explicit list can be inferred.
Conditional judgement clauses such as `unless the malefic owns a friendly house` and dasha
timing are preserved as post-filter descriptors and labelled **not automatically applied**;
they are never silently dropped.

For readability, a leading subject list implies a quantifier: `[a, b] in 1` means
`all([a, b] in 1)`, while `[a, b] not afflicts [x, y]` means
`none([a, b] afflicts [x, y])`.

If a custom domain alias collides with a sugar alias, parsing fails fast. For example, if you
register a sign alias named `kendra`, then `moon in kendra` is ambiguous and must be rewritten
as either an explicit sign or an explicit house list.

### Divisional scope

Prefix a clause with `in <chart>` to evaluate it in a divisional (varga) chart:

```text
in navamsa jupiter is exalted # D-9
in dasamsa sun in 10 # D-10
```

The scope binds to **one** predicate. To scope both sides of an `and`, repeat it:
`in navamsa jupiter is exalted and in navamsa moon in aries`.

### Systems (Vedic / KP / SBC)

- **Vedic** is the default chart system.
- **KP** predicates auto-switch the *whole* query onto a KP chart:
 `saturn signifies 5` · `moon is sublordof sun` · `jupiter is ruling`.
- **SBC vedha** is a system-neutral overlay: `mars starvedha saturn` · `saturn signvedha aries`.

```swift
let kp = SearchSystem(options: SearchOptions(system: .kp)) // force KP even without a KP verb
```

### Natal & transit-to-natal

Pass a `natal:` moment to compare the moving (transit) sky against a fixed birth chart:

```swift
let birth = Moment(1990, 4, 12, 7, 45, 0, place)
let system = SearchSystem(natal: birth)

// `transit` (default) vs `natal` qualify an operand; `from <ref>` counts houses from a body.
try await system.results("transit saturn aspects natal moon", from: start, to: end)
try await system.results("transit saturn in 12 from natal moon", from: start, to: end) // Sade Sati leg
```

---

## Getting results & explainability

`SearchSystem` exposes the result list *and* every explainability slice. If you need more
than one slice, call `run(...)` once and read facets off the returned bundle (one scan); if
you need just one, call its dedicated method.

### What's in a `SearchResult`

Each match is one contiguous interval:

| Field | Meaning |
|-------|---------|
| `start`, `end` | The `Moment` interval the query held over |
| `durationDays` | Interval length in days |
| `message` | Human-readable summary of what matched |
| `rank` | 1-based rank after sorting |
| `closeness` | `ResultCloseness?` — `peak` (score + moment), `average`, `atStart`, `atEnd` |
| `trace` | `ExpressionTrace?` — the per-clause audit (nil when `traceLevel: .off`) |
| `startReason`, `endReason` | Why the window opened / closed, e.g. `"Matched: Moon … in sign Aries"` |

```swift
for r in (try await system.results(q, from: start, to: end)) {
 print("#\(r.rank) \(r.start.date) → \(r.end.date) (\(r.durationDays)d)")
 print(" \(r.message) peak=\(Int((r.closeness?.peak.score ?? 0) * 100))%")
}
```

### The `SearchExplanation` bundle

```swift
let q = "moon in aries and jupiter aspects moon and not saturn is retrograde"
let x = try await system.run(q, from: start, to: end) // ← single scan
```

| Member | Gives you |
|--------|-----------|
| `x.results` | The ranked `[SearchResult]` |
| `x.plan` | The `QueryPlan` (chosen strategy / system / required chart data) |
| `x.traces` | `[ExpressionTrace]` — one audit tree per result |
| `x.factTraces` / `x.allFactTraces` | Leaf `FactTrace`s per result / flattened |
| `x.closenesses` | `[ResultCloseness]` (peak / average / endpoints) per result |
| `x.boundaries` | `[SearchBoundary]` — why each window opened / closed |
| `x.traceText()` | All traces as indented plain text |
| `x.traceMarkdown()` | All traces as a Markdown document |
| `x.report(showTrace:)` | A renderable [`QuerySearchReport`](#reports-markdown--html) |
| `x.isEmpty` | `true` when there were no matches |

```swift
print(x.plan.description) // dry-run summary of how the query ran
print(x.traceText()) // human-readable audit of every result
try x.report().writeHTML(to: URL(fileURLWithPath: "/tmp/search.html"))
```

### Each facet on its own

Every member above also has a one-call method (each runs a scan):

```swift
let results: [SearchResult] = try await system.results(q, from: start, to: end)
let plan: QueryPlan = try system.plan(q) // no scan
let traces: [ExpressionTrace] = try await system.traces(q, from: start, to: end)
let leaves: [[FactTrace]] = try await system.factTraces(q, from: start, to: end)
let close: [ResultCloseness] = try await system.closeness(q, from: start, to: end)
let bounds: [SearchBoundary] = try await system.boundaries(q, from: start, to: end)
let text: String = try await system.traceText(q, from: start, to: end)
let md: String = try await system.traceMarkdown(q, from: start, to: end)
let report: QuerySearchReport = try await system.report(q, from: start, to: end)
```

`plan(_:)` is a **dry run** — it parses and reports the strategy/system/chart-requirements
*without* scanning. Use it to sanity-check a query (or its cost) before a long search:

```text
Query: count(malefics in 8) >= 2 and saturn signifies 7
Strategy: scan
System: kp
Bodies: Jupiter, Mars, Moon, Saturn, Sun, …
Needs: houses=true speeds=false panchang=false sunrise=false divisional=0 natal=false
```

For sugared queries, `QueryPlan` also carries `originalQuery`, readable `expandedQuery`,
flattened `canonicalQuery`,
`expansionNotes`, `expansionSteps`, and descriptor-only `postFilterDescriptors`.

### What a trace contains

Explainability is **on by default** (`traceLevel: .summary`). The trace tree mirrors the
query AST; boolean nodes show the *folded* closeness, and each leaf shows expected-vs-observed:

```text
✓ AND [88%]
 ✓ AND [88%]
 ✓ position.sign [100%]: Moon expected Aries, got Aries
 ↳ Moon at 18°02' Aries (★ Bharani, house 1)
 ✓ aspects [76%]: Jupiter expected aspect to Moon, got 7th dristi (orb 4.1°)
 ↳ Jupiter at 22°10' Taurus aspecting Moon
 ✓ NOT [100%]
 ✗ dignity.retrograde: Saturn expected retrograde, got direct
```

To read the structured leaf data instead of text, walk `x.factTraces` — each `FactTrace` has
`subject`, `predicate`, `expected`, `observed`, `matched`, `source`, `closeness`, and
`explanation`. The full trace/closeness model (per-clause `Closeness` units & applying/
separating trend, `BoundaryReason`, sub-step `PeakRefiner`) is documented in
[CUSTOMISE.md → Explainability](./CUSTOMISE.md#explainability-traces).

### Output gallery — every facet

All examples below use the **same** query and one matched result, so you can see exactly what
each accessor returns. (Concrete dates/degrees are illustrative.)

```swift
let q = "moon in aries and jupiter aspects moon and not saturn is retrograde"
let x = try await system.run(q, from: start, to: end)
```

**`x.plan` / `system.plan(q)`** → `QueryPlan.description` (a dry run, no scan):

```text
Query: moon in aries and jupiter aspects moon and not saturn is retrograde
AST: ((Moon in Aries and Jupiter aspects Moon) and not Saturn retrograde)
Strategy: scan
System: vedic
Bodies: Jupiter, Moon, Saturn
Needs: houses=false speeds=true panchang=false sunrise=false divisional=0 natal=false
```

**`x.results` / `system.results(q, …)`** → `[SearchResult]`:

```text
#1 2024-04-09 03:00:00 +0000 → 2024-04-11 09:00:00 +0000 (2.25d)
 Moon in Aries AND Jupiter aspects Moon AND NOT (Saturn retrograde)
```

**`x.traces` / `system.traces(q, …)`** → `[ExpressionTrace]`, rendered with
`SearchTraceReport.tree(_, indent: 0)`:

```text
✓ AND [88%]
 ✓ AND [88%]
 ✓ position.sign [100%]: Moon expected Aries, got Aries
 ↳ Moon at 18°02' Aries (★ Bharani, house 1)
 ✓ aspects [76%]: Jupiter expected aspect to Moon, got 7th dristi (orb 4.1°)
 ↳ Jupiter at 22°10' Taurus aspecting Moon
 ✓ NOT [100%]
 ✗ dignity.retrograde: Saturn expected retrograde, got direct
 ↳ Saturn direct at 14°33' Aquarius
```

**`x.factTraces` / `system.factTraces(q, …)`** → `[[FactTrace]]` (one inner array per result).
Printing each leaf's fields:

```text
result #1 — 3 leaves
 ✓ position.sign subject=Moon @ 18°02' Aries (★ Bharani, house 1)
 expected=Aries observed=Aries source=transit closeness=100%
 ✓ aspects subject=Jupiter @ 22°10' Taurus
 expected=aspect to Moon observed=7th dristi (orb 4.1°) source=transit closeness=76%
 ✗ dignity.retrograde subject=Saturn @ 14°33' Aquarius
 expected=retrograde observed=direct source=transit closeness=0%
```

**`x.closenesses` / `system.closeness(q, …)`** → `[ResultCloseness]`:

```text
peak 88% at 2024-04-10 11:24:00 +0000 · average 81% · atStart 64% · atEnd 59%
```

(The per-clause `Closeness` behind a leaf carries more — raw `metric`, `unit`, and an
applying/separating `direction`, e.g. `aspects: 76% metric=4.1degrees (applying)`.)

**`x.boundaries` / `system.boundaries(q, …)`** → `[SearchBoundary]`:

```text
#1 start: Matched: Moon @ 18°02' Aries (★ Bharani, house 1) in sign Aries
#1 end: Held while: Moon @ 18°02' Aries (★ Bharani, house 1) in sign
```

**`x.traceText()` / `system.traceText(q, …)`** → `String` (all results, indented text):

```text
#1 — 2024-04-09 03:00 → 2024-04-11 09:00
 Start: Matched: Moon @ 18°02' Aries (★ Bharani, house 1) in sign Aries
 End: Held while: Moon @ 18°02' Aries (★ Bharani, house 1) in sign
 ✓ AND [88%]
 ✓ AND [88%]
 ✓ position.sign [100%]: Moon expected Aries, got Aries
 ↳ Moon at 18°02' Aries (★ Bharani, house 1)
 ✓ aspects [76%]: Jupiter expected aspect to Moon, got 7th dristi (orb 4.1°)
 ↳ Jupiter at 22°10' Taurus aspecting Moon
 ✓ NOT [100%]
 ✗ dignity.retrograde: Saturn expected retrograde, got direct
 ↳ Saturn direct at 14°33' Aquarius
```

**`x.traceMarkdown()` / `system.traceMarkdown(q, …)`** → `String` (Markdown document; shown
inside a 4-backtick fence so its own ` ``` ` code block stays visible):

````markdown
# Search: `moon in aries and jupiter aspects moon and not saturn is retrograde`

**1** result.

## #1 of 1 — 2024-04-09 03:00 → 2024-04-11 09:00
- Duration: 2.25 days
- Peak: **88%** at 2024-04-10 11:24 [█████████·]
- Average closeness: 81% · start 64% · end 59%
- Start: Matched: Moon @ 18°02' Aries (★ Bharani, house 1) in sign Aries
- End: Held while: Moon @ 18°02' Aries (★ Bharani, house 1) in sign
- Moon in Aries AND Jupiter aspects Moon AND NOT (Saturn retrograde)

```
✓ AND [88%]
 ✓ AND [88%]
 ✓ position.sign [100%]: Moon expected Aries, got Aries
 ...
```
````

**`x.report()` / `system.report(q, …)`** → `QuerySearchReport`; `report.rendered()`:

```text
Search - Mastrology
Trichy, India
moon in aries and jupiter aspects moon and not saturn is retrograde

 # Timings Days Peak Closeness Match
 1 2024-04-09 03:00 → 2024-04-11 09:00 2.3 88% [█████████·] Moon in Aries AND …
```

With `showTrace: true` (the default), each row is followed by its start/end reasons and the
full trace tree.

---

## Reports (Markdown / HTML)

`SearchSystem.report(...)` (and `SearchExplanation.report(...)`) returns a
`QuerySearchReport`: a ranked table (closeness bars + peak time) plus an optional per-result
trace, rendered as text, Markdown, or self-contained HTML.

```swift
let report = try await system.report("mars aspects venus", from: start, to: end) // showTrace: true

let text = report.rendered() // plain text
let md = report.markdown() // Markdown
let html = report.html(mode: .visual) // rich HTML; .print = B/W, page-break aware

// File output (writeMarkdown returns the .md + any image asset URLs):
let assets: [URL] = try report.writeMarkdown(to: URL(fileURLWithPath: "/tmp/search.md"))
let htmlURL: URL = try report.writeHTML(to: URL(fileURLWithPath: "/tmp/search.html"), mode: .print)
```

Rendered table (excerpt):

```text
 # Timings Days Peak Closeness Match
 1 2024-03-02 04:10 → 2024-03-19 22:40 17.8 91% [█████████·] Mars aspects Venus
 2 2024-08-11 13:25 → 2024-08-27 06:50 15.7 78% [████████··] Mars aspects Venus
```

---

## Search options

```swift
let opts = SearchOptions(
 mode: .auto, // .scan | .analytic | .auto
 system: .vedic, // .vedic | .kp (KP verbs force KP regardless)
 step: .days(1), // .minutes / .hours / .days / .months
 traceLevel: .summary, // .off | .summary | .verbose
 defaultOrb: 3.0, // degrees, when a clause omits `within N`
 minDurationDays: nil, // drop windows shorter than this (Julian days)
 sort: .byTime, // .byTime | .byPeakCloseness | .byAverageCloseness | .byDuration
 closenessPolicy: .default, // how AND/OR fold per-clause closeness
 parallelism: 1 // >1 = lock-free parallel scan
)
let system = SearchSystem(options: opts)
```

| Option | Notes |
|--------|-------|
| `mode` | `auto` uses the fast analytic path when the whole query is analytically solvable, else scans. |
| `step` | Finer steps → more precise boundaries/peaks, more chart builds. |
| `traceLevel` | `.off` for max throughput; `.verbose` records near-misses on failed clauses. |
| `sort` | `byPeakCloseness` ranks strongest matches first. |
| `parallelism` | Splits the range across tasks; results are identical to serial. |

Details and the closeness-policy combiners (`min` / `weightedAverage` / `product`) are in
[CUSTOMISE.md → Search options](./CUSTOMISE.md#search-options) and
[Closeness & ranking](./CUSTOMISE.md#closeness--ranking).

---

## Query cookbook

Copy-paste-ready queries grouped by theme. All are valid against the grammar.

### Positions & dignities

```text
moon in aries
moon in taurus 0 10
mars in 7
moon in rohini
moon pada == 2
sun in decanate 2
jupiter is exalted
mars is debilitated
saturn is retrograde
mars is malefic
venus is benefic
sun in own
mercury in moolthrikona
mercury in friendly
venus in enemy
```

### Relationships & aspects

```text
moon with sun
mars samestar saturn
mars samestar28 saturn
venus ahead sun
venus behind sun
jupiter aspects moon
jupiter star28aspects moon
mars afflicts venus
sun conjoins moon within 5
mars degaspects trine saturn within 2
mars degaspects opposition saturn within 2
mars degaspects major saturn within 3
mars degaspects minor saturn within 1
```

### Comparisons, ranges & speed

```text
saturn longitude > 280
moon speed fast
mercury speed slow
sun house in 1..3
moon star in 1..9
```

### Aggregates & quantifiers

```text
count(malefics in 8) >= 2
count(benefics in 1) >= 1
any(benefics in 1)
all(benefics aspects lagna)
not all(planets is retrograde)
count(planets longitude > 180) >= 5
```

### Divisional charts

```text
in navamsa jupiter is exalted
in dasamsa sun in 10
in navamsa moon in aries and in navamsa jupiter aspects moon
```

### Panchang

```text
tithi 11
yoga 3
karana 4
day thursday
horai jupiter
kaala saturn
daytime day
```

### Boundaries (ingress / changes)

```text
moon changes star
moon changes sign
yoga 3 changes
```

### KP (auto-runs on a KP chart)

```text
saturn signifies 5
jupiter signifies 7 and saturn signifies 7
moon is sublordof sun
mercury is subsublordof moon
saturn is sublordof 10th
jupiter is subsublordof 7th
jupiter is ruling
```

### SBC vedha (system-neutral overlay)

```text
mars starvedha saturn
saturn signvedha aries
```

### Lord chains & transit-to-natal

```text
signlordof moon is exalted
starlordof lagna in 9
10th lord in cancer
starlordof signlordof 10th in libra
transit saturn aspects natal moon
transit saturn in 12 from natal moon
```

---

## Worked end-to-end examples

### 1. Rank the tightest Mars–Saturn conjunctions, hourly, in parallel

```swift
let opts = SearchOptions(mode: .scan, step: .hours(1), defaultOrb: 3.0,
 sort: .byPeakCloseness, parallelism: 8)
let system = SearchSystem(options: opts)

let x = try await system.run("mars conjoins saturn within 3", from: start, to: end)
for r in x.results.prefix(5) {
 let pct = Int((r.closeness?.peak.score ?? 0) * 100)
 let at = r.closeness?.peak.moment.date ?? r.start.date
 print("#\(r.rank) peak \(pct)% at \(at)")
}
```

### 2. Sade Sati relative to a birth chart, with a written audit

```swift
let birth = Moment(1990, 4, 12, 7, 45, 0, place)
let system = SearchSystem(options: SearchOptions(step: .days(1)), natal: birth)

let q = """
transit saturn in 12 from natal moon \
or transit saturn in 1 from natal moon \
or transit saturn in 2 from natal moon
"""
let x = try await system.run(q, from: start, to: end)
for (r, b) in zip(x.results, x.boundaries) {
 print("\(r.start.date) → \(r.end.date)")
 print(" why start: \(b.start ?? "-")")
}
print(x.traceText())
```

### 3. Muhurta election: well-disposed Moon on an auspicious day, as an HTML report

```swift
let opts = SearchOptions(step: .minutes(15), traceLevel: .summary,
 minDurationDays: 30.0 / 1440.0) // ≥ 30-minute windows
let system = SearchSystem(options: opts)

let q = """
(moon in 1 or moon in 4 or moon in 7 or moon in 10) \
and not moon is debilitated and day thursday and horai jupiter
"""
let report = try await system.report(q, from: dayStart, to: dayEnd)
try report.writeHTML(to: URL(fileURLWithPath: "/tmp/muhurta.html"), mode: .visual)
```

### 4. "All clauses must be tight" ranking with a product closeness policy

```swift
var policy = ClosenessPolicy(combiner: .product) // any loose clause tanks the score
policy.weights["aspect.degree"] = 2.0 // weigh degree aspects double

let opts = SearchOptions(step: .hours(3), sort: .byPeakCloseness, closenessPolicy: policy)
let system = SearchSystem(options: opts)

let hits = try await system.results(
 "jupiter conjoins moon within 4 and venus conjoins moon within 4",
 from: start, to: end)
```

### 5. Inspect structured per-clause data

```swift
let x = try await system.run("jupiter aspects moon", from: start, to: end)
for f in x.allFactTraces where !(f.closeness?.isBinary ?? true) {
 let c = f.closeness!
 print("\(f.predicate): \(Int(c.normalized*100))% — \(c.explanation) [\(c.unit)]")
}
```

### 6. Speed up a long scan with lock-free parallelism

```swift
// parallelism > 1 splits the range across tasks. Each task builds its own ephemeris
// context, so the run is lock-free and the results are byte-identical to a serial scan.
let opts = SearchOptions(step: .hours(2), parallelism: 8)
let system = SearchSystem(options: opts)
let results = try await system.results("moon changes star", from: start, to: end)
```

---

## Customising

These are summarised here and covered fully in
[CUSTOMISE.md → Extensibility](./CUSTOMISE.md#extensibility--customization).

```swift
// 1. Extra vocabulary (synonyms / other-language words) — pass a custom lexicon.
var lexicon = SearchLexicon()
lexicon.registerBody("chandra", .moon)
lexicon.registerSign("mesha", .aries)
lexicon.registerHouse("career", 10)

// 2. Extra sugar syntax — pass a custom sugar lexicon.
var sugar = QuerySugarLexicon.default
sugar.registerHouseSet("dharmasthana", [1, 5, 9])
sugar.registerPhraseAlias("sign ruler of", "signlordof")

let s1 = SearchSystem(lexicon: lexicon, sugarLexicon: sugar)
// "chandra in mesha", "career lord in cancer", and "moon in dharmasthana" now parse.

// 3. Output names in Tamil (input still uses the lexicon words).
var display = DisplayContext()
display.Bodies.DisplayLanguage = .Tamil
let s2 = SearchSystem(display: display)

// 4. Add a whole new astrology system via the SearchFactProvider seam (see CUSTOMISE.md);
// KP is implemented exactly this way.
```

---

## Errors

Searching throws on a bad query:

- `QueryParseError` — structural problems (unbalanced parens, trailing input).
- `QuerySugarError` — unsupported or ambiguous sugar/CNL (empty lists, predicate-less subject
 lists, unknown `unless`, sugar/domain alias collisions).
- `FactParseError` — an unrecognised predicate; includes a **did-you-mean** suggestion.

```swift
do {
 _ = try await system.results("moon in arries", from: start, to: end) // typo
} catch {
 print(error) // → unknown position target 'arries' — did you mean "aries"?
}
```

Tip: `system.plan(query)` validates a query without running a scan.

---

## Where to go next

Everything in depth — every verb and synonym, the full vocabulary tables, the complete
trace/closeness anatomy, performance tuning, and how to **customise/extend** the engine
(custom lexicon, display language, adding a new astrology system) — is in
**[CUSTOMISE.md](./CUSTOMISE.md)**.

Turning **free-text conditions into queries** (e.g. with an LLM)? The full translation
specification — grammar, vocabulary, semantics, and what is *not* expressible plus
workarounds — is in **[AI-CONTEXT.md](./AI-CONTEXT.md)**.

Want a fully **worked example** — a real free-text yoga translated to a query, run, and
explained leaf-by-leaf with verbatim trace output? See
**[samples/DharmaKarmadhipatiYoga.md](./samples/DharmaKarmadhipatiYoga.md)**.
