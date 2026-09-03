# Mastrology Search — Customisation & Full Reference

This is the **deep reference**: every API surface, every query verb, the full vocabulary
tables, the complete explainability/trace model, and how to customise or extend the engine
(vocabulary, display language, new systems).

> New here? Start with the **[README](./README.md)** for a task-focused tour built around the
> `SearchSystem` facade. Come back here when you need the exhaustive detail.

Both entry points appear throughout this document:
- **`SearchSystem`** — the recommended facade (results + every explainability facet + reports).
- **`QuerySearch`** — the underlying engine (`SearchSystem` wraps it; customisation hooks like
 custom lexicons and fact providers are configured here).

---

## Contents

1. [Quick start](#quick-start)
2. [The API surface](#the-api-surface)
 - [`QuerySearch` (core engine)](#querysearch-core-engine)
 - [`SearchSystem` (explainability facade)](#searchsystem-explainability-facade)
3. [Building moments & places](#building-moments--places)
4. [Query language overview](#query-language-overview)
5. [Boolean structure: and / or / not / grouping](#boolean-structure)
6. [Subjects & operands](#subjects--operands)
7. [Predicate reference (every verb)](#predicate-reference)
8. [Aggregates: count / any / all](#aggregates)
9. [Divisional scope](#divisional-scope)
10. [Vocabulary tables (synonyms)](#vocabulary-tables)
11. [Systems: Vedic, KP, SBC overlay](#systems)
12. [Natal charts & transit-to-natal](#natal-charts)
13. [Search options](#search-options)
14. [Closeness & ranking](#closeness--ranking)
15. [Explainability: traces](#explainability-traces)
 - [How to enable it](#how-to-enable-it)
 - [The trace tree (`ExpressionTrace`)](#the-trace-tree-expressiontrace)
 - [Leaf detail (`FactTrace`)](#leaf-detail-facttrace)
 - [Rendering traces](#rendering-traces)
 - [A complete worked sample](#a-complete-worked-sample-what-you-actually-get)
 - [Reading `FactTrace` fields in code](#reading-facttrace-fields-in-code)
 - [Per-clause closeness anatomy (`Closeness`)](#per-clause-closeness-anatomy-closeness)
 - [Boundary reasons (`BoundaryReason`)](#boundary-reasons-boundaryreason)
 - [Sub-step peak refinement (`PeakRefiner`)](#sub-step-peak-refinement-peakrefiner)
16. [Reports (Markdown / HTML)](#reports)
 - [The summary table](#the-summary-table)
 - [Output formats](#output-formats)
 - [Dry-run "report": `QueryPlan`](#dry-run-report-queryplan)
17. [Errors & "did you mean"](#errors--did-you-mean)
18. [Extensibility & customization](#extensibility--customization)
19. [Performance tips](#performance-tips)
20. [Cookbook](#cookbook)
21. [Advanced examples (worked)](#advanced-examples-worked)

---

## Quick start

```swift
import Mastrology

let place = Places.defaultPlace
let start = Moment(2024, 1, 1, 0, 0, 0, place)
let end = Moment(2024, 12, 31, 0, 0, 0, place)

let search = QuerySearch() // sensible defaults
let results = try await search.search("moon in aries", from: start, to: end)

for r in results {
 print("#\(r.rank) \(r.start.date) → \(r.end.date) \(r.message)")
}
```

`search(_:from:to:)` is `async throws`. It throws on a parse error and returns
`[SearchResult]` (possibly empty) on success.

---

## The API surface

There are two entry points:

- **`QuerySearch`** — the core engine (parse → strategy → scan → ranked results).
- **`SearchSystem`** — a thin facade over `QuerySearch` that adds one-call accessors for
 every explainability facet and report. Use it when you care about *why*, not just *what*.

### `QuerySearch` (core engine)

```swift
let search = QuerySearch(
 options: .default, // SearchOptions — see below
 natal: nil, // optional natal Moment, enables `natal ...` operands
 lexicon: .shared, // word→entity tables (extensible)
 sugarLexicon: .default, // syntax sugar tables (house sets, macro phrases)
 display: DisplayContext() // names language (English/Tamil)
)
```

Three things you can do with it:

```swift
// 1. Run a search over a range.
let results: [SearchResult] = try await search.search("jupiter is exalted", from: start, to: end)

// 2. Dry-run: parse + see the plan (chosen strategy, system, required bodies) WITHOUT scanning.
let plan: QueryPlan = try search.explain("count(malefics in 8) >= 2")
print(plan.description)

// 3. Run + wrap in a renderable report (Markdown/HTML), with the explanation trace.
let report: QuerySearchReport = try await search.report("mars aspects venus", from: start, to: end)
print(report.rendered())
```

### `SearchSystem` (explainability facade)

`SearchSystem` takes the same configuration as `QuerySearch` (or wrap an existing engine via
`SearchSystem(engine:)`) and exposes each explainability slice as its own method, plus a
single `run(...)` that computes everything from one scan:

```swift
let system = SearchSystem(
 options: .default,
 lexicon: .shared,
 sugarLexicon: .default
)
let q = "moon in aries and not saturn is retrograde"

// One scan → the whole bundle (see `SearchExplanation` below):
let x = try await system.run(q, from: start, to: end)

// …or a single facet at a time (each runs one scan):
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

`run(...)` returns a `SearchExplanation` bundle so you can pull several facets without
re-scanning:

| Member | Gives you |
|--------|-----------|
| `.results` | The ranked `[SearchResult]` |
| `.plan` | The `QueryPlan` (strategy / system / requirements) |
| `.traces` | `[ExpressionTrace]` — one audit tree per result |
| `.factTraces` / `.allFactTraces` | Leaf `FactTrace`s per result / flattened |
| `.closenesses` | `[ResultCloseness]` per result |
| `.boundaries` | `[SearchBoundary]` (rank + start/end reasons) |
| `.traceText()` | All traces as indented text |
| `.traceMarkdown()` | All traces as Markdown |
| `.report(showTrace:)` | A `QuerySearchReport` (table + optional traces) |

```swift
let x = try await system.run(q, from: start, to: end)
print(x.plan.description)
print(x.traceText())
try x.report().writeHTML(to: URL(fileURLWithPath: "/tmp/search.html"))
```

### `SearchResult`

| Field | Meaning |
|-------|---------|
| `start`, `end` | The contiguous `Moment` interval over which the query matched |
| `message` | Human-readable summary of what matched |
| `rank` | 1-based rank after sorting |
| `durationDays` | Interval length in days |
| `closeness` | `ResultCloseness?` — peak/average/endpoints (see [Closeness](#closeness--ranking)) |
| `trace` | `ExpressionTrace?` — per-clause audit of why it matched |
| `startReason`, `endReason` | Why the interval began/ended, e.g. `"Matched: Moon … in sign Aries"` (see [Boundary reasons](#boundary-reasons-boundaryreason)) |

### `QueryPlan` (from `explain`)

Fields: `query` / `originalQuery`, readable `expandedQuery`, flattened `canonicalQuery`,
`expression` (the parsed AST), `requirements` (bodies/houses/panchang/… the query needs),
`strategy` (`scan`/`analytic`), `system` (`vedic`/`kp`), `expansionNotes`,
`expansionSteps`, and descriptor-only `postFilterDescriptors`. Use it to debug why a query is
slow, which chart it will build, and exactly how sugar/CNL was lowered.

---

## Building moments & places

```swift
// A built-in place
let trichy = Places.defaultPlace

// A custom place (longitude/latitude in decimal degrees)
let london = Place("London", longitude: -0.1276, latitude: 51.5072, timezoneAbbr: "GMT")

// A moment: year, month, day, hour, minute, second, place
let when = Moment(2024, 6, 17, 9, 30, 0, london)
```

The search range is `[from, to]`. The scan steps from `from` to `to` at the configured
[step granularity](#search-options).

---

## Query language overview

A query is a boolean combination of **predicates**. A predicate is a run of
space-separated words such as `moon in aries`, `saturn is retrograde`, or
`count(malefics in 8) >= 2`.

- **Case-insensitive** — `Moon IN Aries` == `moon in aries`.
- **Whitespace-separated** — words, not punctuation, carry meaning (except `(`, `)`, `..`, and comparison operators).
- Most names accept **synonyms and abbreviations** (`mo`/`moo`/`moon`, `ari`/`aries`/`sign1`).
- The words `and`, `or`, `not` are **reserved** (operators); everything else is predicate content.

---

## Boolean structure

Combine predicates with `and`, `or`, `not`, and parentheses.

```text
moon in aries
moon in aries and sun in leo
moon in aries or moon in taurus
not saturn is retrograde
(moon in aries or moon in taurus) and not saturn is retrograde
```

**Precedence** (tightest first): `not` > `and` > `or`. So:

```text
a and b or c == (a and b) or c
not a and b == (not a) and b
```

Use parentheses to override. There is no limit to nesting depth.

---

## Subjects & operands

Most predicates start with a **subject** — the planet the predicate talks about.

### Bodies

`sun moon mars mercury jupiter venus saturn rahu ketu lagna` (plus `uranus neptune pluto`).
See the [vocabulary table](#vocabulary-tables) for all abbreviations.

### Chart qualifier: transit (default) vs natal

Prefix an operand with `transit` (the moving sky, default) or `natal` (the birth chart you
passed via `QuerySearch(natal:)`):

```text
saturn aspects natal moon
transit jupiter conjoins natal sun
```

### Derived operands (lord chains)

An operand can be **derived** from another planet's position. These nest arbitrarily:

| Form | Meaning |
|------|---------|
| `starlordof <planet>` | the nakshatra (Vimsottari) lord of that planet's star |
| `signlordof <planet>` | the sign lord of that planet's sign |
| `<house> lord` / `lordof<house>` / `signlordof <house>` | the sign lord of that house/cusp (`10th lord`, `lordof10`) |
| `starlordof <house>` | the nakshatra lord of that house/cusp longitude |
| `sublordof <planet-or-house>` | the KP sub-lord of that planet longitude or house cusp *(forces KP)* |
| `subsublordof <planet-or-house>` | the KP sub-sub-lord of that planet longitude or house cusp *(forces KP)* |

```text
moon is signlordof sun # is the Moon the lord of the Sun's sign?
saturn is starlordof signlordof moon # nesting
10th lord in cancer # dynamic house lord
starlordof signlordof 10th in libra # nested house-lord chain
mercury is sublordof sun # KP
saturn is sublordof 10th # KP cusp sub-lord
```

---

## Predicate reference

Every predicate family, with all accepted verbs and examples. `<p>` = a subject operand.

### Query sugar layer

`PegexQueryParser` first runs a deterministic sugar expander, then parses the flattened
canonical DSL. `parse(_:)` still returns a `QueryExpression`; use `parseExpanded(_:)` or
`SearchSystem.plan(_:)` when you need `originalQuery`, readable `expandedQuery`,
`canonicalQuery`, expansion steps, or descriptor-only post-filter notes.

The expander is strict: unsupported sugar/CNL, alias collisions, or expanded-query parse
failures throw. It does not retry the original query, silently drop clauses, or approximate
unknown astrology terms.

Supported sugar:

```text
moon in [aries, taurus]
mercury in kendraOrTrikona
jupiter aspects [moon, lagna]
all([9th lord, 10th lord] in kendraOrTrikona)
none([mars, saturn, rahu, ketu] afflicts [9th lord, 10th lord])
[9th lord, 10th lord] in kendraOrTrikona
[mars, saturn, rahu, ketu] not afflicts [9th lord, 10th lord]
9th lord exchanges 10th lord
9th lord mutual aspects 10th lord
9th lord dignified
in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }
```

Leading subject lists are shorthand quantifiers. `[a, b] <predicate>` means
`all([a, b] <predicate>)`; `[a, b] not <predicate>` means
`none([a, b] <predicate>)`.

House-set aliases are syntax-only: `kendra` = 1/4/7/10, `trikona` = 5/9,
`kendraOrTrikona` = 1/4/5/7/9/10, `dusthana` = 6/8/12, `upachaya` = 3/6/10/11,
`panapara` = 2/5/8/11, `apoklima` = 3/6/9/12.

Spaced and hyphenated lord aliases normalize before parsing:
`sign lord of` / `sign-lord-of` → `signlordof`; similarly for `starlordof`,
`sublordof`, `subsublordof`, and `houselordof`.

Controlled natural-language templates are intentionally finite:

```text
neither [9th lord, 10th lord] is afflicted
neither [9th lord, 10th lord] is afflicted unless the malefic owns a friendly house
both [9th lord, 10th lord] are dignified
both lords are dignified # requires an earlier explicit list
both lords are in kendra or trikona # requires an earlier explicit list
the yoga is strongest during the dasha of either lord
```

The first form becomes an exact `none([... ] afflicts [...])` expansion. The `unless` form
emits descriptor-only `postFilterDescriptors`; it does **not** silently drop the exception or
mutate result intervals. Dasha timing is also descriptor-only and not automatically applied.

Custom sugar lives in `QuerySugarLexicon`; domain words still belong in `SearchLexicon`:

```swift
var lexicon = SearchLexicon.shared
lexicon.registerSign("mesha", .aries)
lexicon.registerHouse("career", 10)

var sugar = QuerySugarLexicon.default
sugar.registerHouseSet("dharmasthana", [1, 5, 9])
sugar.registerPhraseAlias("sign ruler of", "signlordof")

let parser = PegexQueryParser(lexicon: lexicon, sugarLexicon: sugar)
```

Strict failure rule: unsupported sugar/CNL, subject lists with no predicate, empty lists,
malformed blocks, unknown `unless` clauses, and expanded-query parse failures throw errors with
the offending snippet. The parser does not retry the original query or ignore unknown clauses.
(A leading subject list *with* a predicate is valid shorthand — see above — only a predicate-less
list like `[mars, saturn]` fails.)

Collision rule: sugar aliases and domain aliases cannot silently overlap. If a custom
`SearchLexicon` registers a sign/body/house/division alias that is also a sugar word such as
`kendra`, parsing fails with `QuerySugarError` and asks you to rename the alias or use an
explicit list.

### Position — `<p> in …`

| Query form | Meaning |
|------------|---------|
| `<p> in <sign>` | planet is in that zodiac sign |
| `<p> in <sign> <lo> <hi>` | in that sign **and** between `lo`–`hi`° within it (e.g. `moon in aries 15 30`) |
| `<p> in <star>` | planet is in that nakshatra |
| `<p> in <house>` | planet is in that whole-sign house (from Lagna by default) |
| `<p> in <house> from <ref>` | house counted **from** another body (e.g. `mars in 7 from moon`) |
| `<p> in own` (`ownsign`, `swakshetra`) | planet in its own sign |
| `<p> in moolatrikona` (`mt`, `moolthrikona`) | planet in its moolatrikona |
| `<p> in friendly` (`friend`, `friendlysign`, `friendsign`) | planet in a sign owned by a natural friend |
| `<p> in enemy` (`enemysign`) | planet in a sign owned by a natural enemy |
| `<p> in neutral` (`neutralsign`) | planet in a sign owned by a natural neutral |
| `<p> in decanate <1-3>` (`drekkana`, `dec`) | planet in that decanate of its sign |
| `<p> in half <1-2>` (`signhalf`) | first/second half of its sign |

```text
sun house in 1..3 # combine with comparison/range — see below
moon in aries 0 10
jupiter in own
jupiter in friendly
mars in 4 from moon
```

### Dignity / state — `<p> is …`

The `is` is **optional** for all of these (`saturn retrograde` == `saturn is retrograde`).

| Keyword(s) | Meaning |
|-----------|---------|
| `exalted` / `exalt` / `exa` | planet exalted |
| `debilitated` / `debilitate` / `deb` | planet debilitated |
| `retrograde` / `retro` | planet retrograde |
| `malefic` | planet is a (functional/natural) malefic at that moment |
| `benefic` | planet is a benefic at that moment |
| `starlordof <p-or-house>` | planet is the star-lord of `<p>` or a house/cusp (identity test) |
| `signlordof <p-or-house>` | planet is the sign-lord of `<p>` or a house/cusp (identity test) |

```text
jupiter is exalted
mars debilitated
saturn retrograde
moon is signlordof sun
moon is signlordof 10th
```

### Relations between two planets

| Verb(s) | Meaning |
|---------|---------|
| `with` / `samesign` / `conjunct1` | same sign as the other planet |
| `samestar` | same nakshatra (27) |
| `samestar28` | same nakshatra (28-star scheme, includes Abhijit) |
| `ahead <p>` | subject is ahead of the other (zodiacally) |
| `behind <p>` | subject is behind the other |
| `speed <class>` | motion speed class: `vfast` / `fast` / `slow` / `normal` |

```text
moon with sun
mars samestar saturn
venus ahead sun
mercury speed fast
```

### Aspects

Two flavours: **Vedic graha-drishti** (whole-sign) and **Western degree aspects** (orb-based).

| Verb | Meaning |
|------|---------|
| `<p> aspects <p>` | Vedic sign graha-drishti |
| `<p> aspects <kind> <p>` | a specific degree aspect (e.g. `aspects trine moon`) |
| `<p> degaspects <p>` | any degree aspect |
| `<p> conjoins <p>` (`conjunct`, `conj`) | conjunction (degree) |
| `<p> afflicts <p>` | malefic affliction (degree) |
| `<p> star28aspects <p>` | 28-star dristi |

Degree aspects accept a **kind** or a `major`/`minor` filter, and an optional orb:

```text
jupiter aspects moon # Vedic drishti
sun conjoins moon within 5 # conjunction, 5° orb
mars afflicts venus
saturn degaspects major jupiter # any major aspect
venus aspects trine moon within 2 # specific kind + orb
```

**Orb:** default is 3° (configurable via `SearchOptions.defaultOrb`). Append `within N` to a
degree-aspect predicate to override per-predicate.

Aspect kinds: `conjunction semisextile semiquintile semisquare sextile quintile square
tredecile trine sesquare biquintile quincunx opposition`.

### SBC vedha (Sarvato Bhadra Chakra) — system-neutral overlay

| Verb | Meaning |
|------|---------|
| `<p> starvedha <p>` (`vedha`) | star-vedha between two planets' nakshatras |
| `<p> signvedha <sign>` | sign-vedha onto a sign |

```text
mars starvedha saturn
saturn signvedha aries
```

### KP predicates *(auto-switch to a KP chart)*

| Form | Meaning |
|------|---------|
| `<p> signifies <house>` (`signifieshouse`) | planet signifies that house |
| `<p> is ruling` (`rulingplanet`) | planet is a ruling planet |
| `<p> is sublordof <p-or-house>` | identity: planet is the KP sub-lord of the other planet or house cusp |
| `<p> is subsublordof <p-or-house>` | identity: planet is the KP sub-sub-lord of the other planet or house cusp |

As with dignity states, the `is` is **optional** on these — `jupiter ruling`,
`moon sublordof sun`, and `saturn rulingplanet` all work.

```text
saturn signifies 5
jupiter is ruling
moon is sublordof sun
mercury subsublordof venus
saturn is sublordof 10th
mercury is subsublordof 7th
```

Any KP predicate (or a `sublordof`/`subsublordof` operand) makes the **whole query** run on
a KP chart (KP ayanamsa + Placidus cusps). See [Systems](#systems).

### Panchang (standalone — no subject)

| Form | Meaning |
|------|---------|
| `tithi <n>` | the given tithi number is active |
| `karana <n>` | the given karana number |
| `yoga <n>` | the given (panchang) yoga number |
| `horai <body>` (`hora`) | the hora (planetary hour) ruled by `<body>` |
| `kala <body>` (`kaala`, `kaalam`) | the kala period ruled by `<body>` |
| `day <weekday>` (`weekday`) | the weekday (e.g. `day monday`) |
| `daytime <day\|night>` | day or night portion |

```text
tithi 5
yoga 3
horai sun
day monday
daytime night
```

### Changes (boundary crossings)

Match the **instant/step** where something transitions.

| Form | Meaning |
|------|---------|
| `<p> changes sign` | the planet crosses into a new sign |
| `<p> changes star` (`nakshatra`) | crosses into a new nakshatra |
| `<p> changes pada` | crosses into a new pada |
| `tithi changes` | tithi boundary |
| `karana changes` | karana boundary |
| `yoga changes` | yoga boundary |
| `horai changes` / `kala changes` | hora / kala boundary |

```text
moon changes star
yoga 3 changes # NOTE: `yoga changes` (boundary) vs `yoga 3` (specific)
horai changes
```

### Comparison & range (numeric properties)

Any of these scalar **properties** can be compared:
`longitude` (`lon`), `speed` (`spd`), `sign` (`rasi`), `star` (`nak`), `pada`, `house`
(`bhava`), `decanate` (`dec`), `half`.

Operators: `>` `>=` `<` `<=` `==` `!=`, or a range with `in <lo>..<hi>`.

```text
saturn longitude > 280
moon pada == 2
sun house in 1..3
mercury speed < 0 # retrograde-ish (negative speed)
mars sign != 8
```

---

## Aggregates

Quantify a predicate over a **group** of planets. Groups: `benefics`, `malefics`, `planets`.

| Form | Meaning |
|------|---------|
| `count(<group> <predicate>) <op> <n>` | how many group members satisfy the predicate |
| `any(<group> <predicate>)` | at least one member satisfies it |
| `all(<group> <predicate>)` | every member satisfies it |

```text
count(malefics in 8) >= 2
any(benefics in 1)
all(planets is retrograde)
count(planets aspects moon) > 3
```

The predicate inside the parentheses is the same grammar as a normal subject-led
predicate, applied to each member (`benefics`/`malefics` membership is evaluated per
moment).

---

## Divisional scope

Prefix a predicate with `in <division>` to evaluate sign/star-derived facts in a
**divisional (varga) chart** instead of the D-1 rasi chart:

```text
in navamsa moon in aries
in d9 jupiter is exalted
in dasamsa sun in capricorn
```

Divisions accept names or `dN` / `d-N` forms — see the table below. Scope applies to the
single predicate that follows it.

---

## Vocabulary tables

All words are matched case-insensitively. Abbreviations and `signN`/`starN`/`houseN`/`dN`
numeric forms are accepted.

### Bodies
`su/sun`, `mo/moo/moon`, `ma/mar/mars`, `me/mer/merc/mercury`, `ju/jup/jupi/jupiter`,
`ve/ven/venus`, `sa/sat/saturn`, `ra/rah/rahu`, `ke/ket/ketu/kethu`,
`la/lag/lagna/asc/ascendant`, `ur/ura/uranus`, `ne/nep/neptune`, `pl/plu/pluto`.

### Signs
`sign1..sign12`, plus `aries(ari) taurus(tau) gemini(gem) cancer(can) leo virgo(vir)
libra(lib) scorpio(sco) sagittarius(sag) capricorn(cap) aquarius(aqu) pisces(pis)`.

### Nakshatras
`star1..star27` (27-star) / `star1..star28` (28-star, adds Abhijit), plus names like
`aswini bharani krittika rohini … revati` with common spellings/abbreviations.

### Houses
`house1..house12`, or just `1..12`, or ordinals `1st 2nd 3rd 4th …`.

### Divisional charts
`rasi/d1`, `hora/d2`, `drekkana/d3`, `chaturthamsa/d4`, `panchamsa/d5`, `shashthamsa/d6`,
`saptamsa/d7`, `ashtamsa/d8`, `navamsa/d9`, `dasamsa/d10`, `rudramsa/d11`, `dwadasamsa/d12`,
`shodasamsa/d16`, `vimsamsa/d20`, `chaturvimsamsa/d24`, `nakshatramsa/d27`, `trimsamsa/d30`,
`khavedamsa/d40`, `akshavedamsa/d45`, `shashtyamsa/d60`, `ashtottaramsa/d108`,
`nadiamsa/d150` (also `d-9` style).

### Weekdays
`sunday(sun) monday(mon) tuesday(tue) wednesday(wed) thursday(thu) friday(fri)
saturday(sat)`.

> **Nuance — overlapping abbreviations:** `sun`/`sat` are valid for both a body and a
> weekday. The meaning is positional: after `day`/`weekday` they're weekdays
> (`day sun` = Sunday), as a subject they're planets (`sun in leo`). To be unambiguous,
> prefer `sunday`/`saturday` for weekdays.

### Speed classes
`vfast` (`veryfast`/`vf`), `fast` (`f`), `slow` (`s`), `normal` (`n`/`mean`).

---

## Systems

The engine supports multiple astrology systems through one query language.

```swift
// Force a system for the whole search:
let kp = QuerySearch(options: SearchOptions(system: .kp))
let vedic = QuerySearch(options: SearchOptions(system: .vedic)) // default
```

- **Vedic (default)** — Lahiri ayanamsa, whole-sign houses from Lagna.
- **KP** — KP ayanamsa, Placidus cusps, sub/sub-sub-lords. **Auto-selected** whenever a
 query contains a KP predicate (`signifies`, `is ruling`, `sublordof`, `subsublordof`),
 even if `system` is `.vedic`. `explain(...).system` tells you which was chosen.
- **SBC vedha** (`starvedha`, `signvedha`) is a **system-neutral overlay** — it runs in
 whatever system is active.

---

## Natal charts

To use `natal` operands or transit-to-natal predicates, pass a natal `Moment`:

```swift
let birth = Moment(1985, 7, 21, 6, 15, 0, place)
let search = QuerySearch(options: .default, natal: birth)

let hits = try await search.search("transit saturn aspects natal moon", from: start, to: end)
```

Without a natal moment, `natal ...` operands resolve to nothing (no match). The natal chart
is built in the same system the query runs in.

---

## Search options

```swift
let options = SearchOptions(
 mode: .auto, // .scan | .analytic | .auto
 system: .vedic, // .vedic | .kp
 step: .hours(6), // scan granularity: .minutes/.hours/.days/.months
 traceLevel: .summary, // .off | .summary | .verbose
 defaultOrb: 3.0, // degree-aspect orb when not overridden by `within N`
 minDurationDays: nil, // drop coalesced matches shorter than this (Julian days)
 sort: .byTime, // .byTime | .byPeakCloseness | .byAverageCloseness | .byDuration
 closenessPolicy: .default, // how closeness folds across AND/OR (see below)
 parallelism: 1 // scan worker count; >1 parallelizes the scan
)
```

### Modes

| Mode | Behaviour |
|------|-----------|
| `scan` | Step the whole range, build a chart per step, evaluate the query. Works for **every** predicate. |
| `analytic` | Jump straight to event instants via transit scrubbers. Fast, but only some facts are analytically solvable. |
| `auto` (default) | Use `analytic` if the **entire** expression is analytically solvable, else fall back to `scan`. |

Analytic currently covers single-fact (or `or`-of) queries over: sign position, star
position, retrograde/exalted/debilitated, tithi/karana/yoga, and their `changes` forms.
`and`/`not` always fall back to scan. (Use `explain` to see the chosen strategy.)

### Step granularity

Smaller steps = more precise interval boundaries but more charts to build. Typical: `.hours(6)`
or `.days(1)` for year-scale searches; `.minutes(...)` for intra-day precision. Adjacent
matching steps are **coalesced** into one interval; `minDurationDays` drops short ones.

---

## Closeness & ranking

Every match carries a **closeness** score (0–1) describing how *strongly* it matched — e.g.
an aspect exactly on degree scores near 1, one at the edge of orb scores near 0.

`SearchResult.closeness` is a `ResultCloseness`:

| Field | Meaning |
|-------|---------|
| `peak.score` / `peak.moment` | the strongest score and the exact moment it occurred |
| `average` | mean closeness across the interval |
| `atStart` / `atEnd` | closeness at the interval endpoints |

```swift
if let c = r.closeness {
 print("peak \(Int(c.peak.score*100))% at \(c.peak.moment.date), avg \(c.average)")
}
```

`ResultCloseness` is the closeness *over the range*. For the per-clause reading at one
instant (raw orb, unit, and applying/separating trend), see
[Per-clause closeness anatomy](#per-clause-closeness-anatomy-closeness). The peak moment is
sub-step refined — see [Sub-step peak refinement](#sub-step-peak-refinement-peakrefiner).

### Sorting

Set `SearchOptions.sort`:
- `byTime` (default) — chronological
- `byPeakCloseness` — strongest matches first
- `byAverageCloseness` — best sustained matches first
- `byDuration` — longest intervals first

### Closeness policy (how AND/OR fold)

`ClosenessPolicy.combiner` controls how an `and` node combines its children:
- `.min` (default) — a chain is only as strong as its loosest clause
- `.weightedAverage` — average of clause closeness
- `.product` — multiply (heavily penalises any loose clause)

You can also weight specific predicate kinds:

```swift
var policy = ClosenessPolicy(combiner: .product)
policy.weights[.aspectDegree] = 2.0 // keyed by SearchFact.factKind
let opts = SearchOptions(closenessPolicy: policy)
```

Built-in facts use the compiler-checked `FactKind` cases. An external `SearchFact`
uses a stable namespaced custom value, such as
`var factKind: FactKind { .custom("my-system.foo") }`, and callers weight it with
that same `.custom("my-system.foo")` value.

---

## Explainability: traces

A search produces several layered outputs, from raw programmatic data up to shareable
documents. Pick the layer that fits your need:

| Output | Type | What it gives you | Best for |
|--------|------|-------------------|----------|
| Result list | `[SearchResult]` | Matched intervals, each with closeness + trace | Driving your own UI / logic |
| Closeness | `ResultCloseness` | peak / average / start / end strength (0–1) | Ranking, "how exact?" |
| Expression trace | `ExpressionTrace` | AST tree of which clauses matched + per-node closeness | Auditing *why* a window matched |
| Fact trace | `FactTrace` (tree leaves) | subject / predicate / expected / observed / explanation / source | Drilling into one clause |
| Trace render | `SearchTraceReport` | Text tree + Markdown of traces | Logs, CLI dumps |
| Full report | `QuerySearchReport` | Ranked table + closeness bars + optional traces; text / Markdown / HTML | Shareable documents |
| Query plan | `QueryPlan` (from `explain`) | Dry-run: strategy, system, bodies, needs — no scan | Debugging cost / chart choice |

The rest of this section covers the **trace** layers; [Reports](#reports) covers the rendered
documents, and [`QueryPlan`](#queryplan-from-explain) covers the pre-scan dry run.

### How to enable it

**Explainability is ON by default.** `SearchOptions.traceLevel` defaults to `.summary`, so
every `SearchResult` already carries a `.trace` and `.closeness`. You enable it simply by
*reading those fields* — there is no separate flag to flip:

```swift
let search = QuerySearch() // traceLevel defaults to .summary
let results = try await search.search("moon in aries and not saturn is retrograde",
 from: start, to: end)

for r in results {
 print(r.message) // what matched
 print(r.startReason ?? "", "→", r.endReason ?? "") // why it began / ended
 if let c = r.closeness {
 print("peak \(Int(c.peak.score * 100))% at \(c.peak.moment.date)")
 }
 if let trace = r.trace { // the audit tree
 print(SearchTraceReport.tree(trace, indent: 0).joined(separator: "\n"))
 }
}
```

To **change the level**, set `traceLevel` on `SearchOptions`:

```swift
// Turn it OFF (fastest; closeness is still computed for ranking, but `r.trace` is nil-ish):
let lean = QuerySearch(options: SearchOptions(traceLevel: .off))

// Maximum detail (records near-misses on clauses that did NOT match, plus a scan log):
let deep = QuerySearch(options: SearchOptions(traceLevel: .verbose))
```

| Level | `r.trace` populated? | Near-misses recorded? | Use when |
|-------|----------------------|-----------------------|----------|
| `.off` | no | no | Throughput matters, you only need intervals |
| `.summary` *(default)* | yes | no | Normal use — full per-clause audit |
| `.verbose` | yes | yes | Debugging why something *didn't* match |

If you want a ready-made document instead of walking the fields yourself, jump to
[Reports](#reports) (`search.report(...)` renders the trace into text/Markdown/HTML).

### The trace tree (`ExpressionTrace`)

With `traceLevel` ≥ `.summary` (the default), each `SearchResult` carries an
`ExpressionTrace` that mirrors the parsed AST. Every node records whether it matched and its
combined closeness; the leaves carry the concrete chart values that satisfied (or failed)
each clause.

```swift
if let trace = r.trace {
 print(SearchTraceReport.tree(trace, indent: 0).joined(separator: "\n"))
}
```

Example trace output (note how `AND` / `NOT` nodes show the *folded* closeness, and each leaf
shows expected-vs-observed plus a one-line explanation):

```text
✓ AND [86%]
 ✓ position.sign [100%]: Moon expected Aries, got Aries
 ↳ Moon at 12°34' Aries
 ✓ NOT [72%]
 ✗ dignity.retrograde: Saturn expected retrograde, got direct
```

### Leaf detail (`FactTrace`)

Each leaf is a `FactTrace` with these fields — useful when you want structured data instead
of rendered text:

| Field | Meaning |
|-------|---------|
| `subject` | The body/operand as read from the chart, e.g. `Moon @ 12°34' Aries (★ Bharani, house 5)` |
| `predicate` | The verb, e.g. `in sign`, `is exalted`, `aspects` |
| `expected` | What the clause required, e.g. `Aries` |
| `observed` | What the chart actually showed, e.g. `Taurus` |
| `matched` | Whether the (un-negated) clause matched |
| `source` | Which chart it was read from (`transit` / `natal`) |
| `closeness` | The clause's `Closeness?` reading (0–1 + metric/unit/trend) |
| `explanation` | One-line human summary |

Walk the tree yourself via the `ExpressionTrace` cases (`.fact`, `.and`, `.or`, `.not`),
each of which exposes `.matched` and `.closeness`.

### Rendering traces

`SearchTraceReport` turns traces into text or Markdown without building a full report:

```swift
// One result's tree as indented text lines:
let lines = SearchTraceReport.tree(r.trace!, indent: 0)

// One result as Markdown (heading + timings + closeness + fenced tree):
let block = SearchTraceReport.resultMarkdown(r, total: results.count)

// A whole run as a single Markdown document:
print(SearchTraceReport.markdown(results, query: "moon in aries and not saturn is retrograde"))
```

Helpers `SearchTraceReport.pct(_:)` and `SearchTraceReport.bar(_:)` format a 0–1 score as
`"86%"` and `"[████████··]"` respectively.

### A complete worked sample (what you actually get)

This ties it together. Given:

```swift
let opts = SearchOptions(step: .hours(6), traceLevel: .summary, sort: .byPeakCloseness)
let search = QuerySearch(options: opts)
let results = try await search.search(
 "moon in aries and jupiter aspects moon and not saturn is retrograde",
 from: start, to: end)

let r = results[0]
print("MATCH : \(r.message)")
print("WHEN : \(r.start.date) → \(r.end.date) (\(String(format: "%.1f", r.durationDays))d)")
print("START : \(r.startReason ?? "-")")
print("END : \(r.endReason ?? "-")")
if let c = r.closeness {
 print("PEAK : \(Int(c.peak.score*100))% at \(c.peak.moment.date)")
 print("AVG/ENDS: avg \(Int(c.average*100))% · start \(Int(c.atStart*100))% · end \(Int(c.atEnd*100))%")
}
print("TRACE :")
print(SearchTraceReport.tree(r.trace!, indent: 1).joined(separator: "\n"))
```

…you get output like this. Note what each part contains:

```text
MATCH : Moon in Aries AND Jupiter aspects Moon AND NOT (Saturn retrograde)
WHEN : 2024-04-09 03:00:00 +0000 → 2024-04-11 09:00:00 +0000 (2.3d)
START : Matched: Moon @ 18°02' Aries (★ Bharani, house 1) in sign Aries
END : Held while: Moon @ 18°02' Aries (★ Bharani, house 1) in sign
PEAK : 88% at 2024-04-10 11:24:00 +0000
AVG/ENDS: avg 81% · start 64% · end 59%
 ✓ AND [88%]
 ✓ AND [88%]
 ✓ position.sign [100%]: Moon expected Aries, got Aries
 ↳ Moon at 18°02' Aries (★ Bharani, house 1)
 ✓ aspects [76%]: Jupiter expected aspect to Moon, got 7th-house dristi (orb 4.1°)
 ↳ Jupiter at 22°10' Taurus aspecting Moon
 ✓ NOT [100%]
 ✗ dignity.retrograde: Saturn expected retrograde, got direct
 ↳ Saturn direct at 14°33' Aquarius
```

How to read it:

- **`MATCH`** is `r.message` — a flat human summary of every clause.
- **`WHEN` / `START` / `END`** come from `r.start`/`r.end` and `r.startReason`/`r.endReason`.
 The reasons use the `"Matched: …"` / `"Held while: …"` form produced by
 [`BoundaryReason`](#boundary-reasons-boundaryreason).
- **`PEAK` / `AVG/ENDS`** come from `r.closeness` (`ResultCloseness`). Note the peak time
 (`11:24`) falls *between* the 6-hour scan steps — it is interpolated by
 [`PeakRefiner`](#sub-step-peak-refinement-peakrefiner).
- **`TRACE`** is the `ExpressionTrace` tree. Each line is one AST node:
 - `✓`/`✗` = did that node match; the `[NN%]` after a boolean node is its **folded** closeness.
 - A leaf shows `predicate [closeness]: subject expected <X>, got <Y>` and an `↳` explanation
 line with the concrete chart reading.
 - The `NOT` node is `✓` (100%) **because** its child clause (`Saturn retrograde`) is `✗` — the
 negation succeeded since Saturn was direct.

With `traceLevel: .verbose`, leaves that *failed* also carry a near-miss closeness (e.g. an
aspect that was just outside orb shows how close it came) instead of a bare `✗`.

### Reading `FactTrace` fields in code

`SearchTraceReport.tree(...)` is just a *renderer*. If you want the structured data — to feed
your own UI, store it, or filter clauses — walk the `ExpressionTrace` and read the
`FactTrace` at each leaf yourself. There's no built-in collector, so here's the recursive
one-liner plus field access:

```swift
// Collect every leaf FactTrace from a result's expression trace.
func leaves(_ t: ExpressionTrace) -> [FactTrace] {
 switch t {
 case .fact(let f): return [f]
 case .and(let l, let r, _, _),
 .or(let l, let r, _, _): return leaves(l) + leaves(r)
 case .not(let c, _, _): return leaves(c)
 }
}

for f in leaves(r.trace!) {
 print("\(f.matched ? "✓" : "✗") \(f.predicate)")
 print(" subject : \(f.subject)") // body as read from the chart
 print(" expected: \(f.expected)") // what the clause required
 print(" observed: \(f.observed)") // what the chart showed
 print(" source : \(f.source)") // .transit or .natal
 if let c = f.closeness {
 print(" close : \(Int(c.normalized * 100))% — \(c.explanation)")
 }
 print(" note : \(f.explanation)")
}
```

For the `moon in aries` clause above, that prints:

```text
✓ in sign
 subject : Moon @ 18°02' Aries (★ Bharani, house 1)
 expected: Aries
 observed: Aries
 source : transit
 close : 100% — Moon in Aries
 note : Moon at 18°02' Aries (★ Bharani, house 1)
```

Every field in the table under [Leaf detail (`FactTrace`)](#leaf-detail-facttrace) is
available this way. The `ExpressionTrace` boolean nodes (`.and`/`.or`/`.not`) also expose
`.matched` and `.closeness` if you want the folded per-node scores while you recurse.

### Per-clause closeness anatomy (`Closeness`)

The `[NN%]` in a trace is only the *normalized* score. The underlying `Closeness` value
(`FactTrace.closeness`, and every `ExpressionTrace` node's `.closeness`) carries far more —
this is what explains *why* a score is what it is, and which way it is trending:

| Field | Meaning |
|-------|---------|
| `normalized` | The rankable `0…1` score (1 = exact / peak) |
| `metric` | The raw human quantity behind the score (e.g. an orb of `0.42`) |
| `unit` | What `metric` measures — a `ClosenessUnit` (see below) |
| `direction` | `ClosenessTrend?` — `applying` / `separating` / `stationary` (when a relative speed is known) |
| `isBinary` | `true` when the clause has no continuous metric (score is only 0 or 1) |
| `explanation` | One-line human summary, e.g. `"orb 0.42°, applying"` |

`ClosenessUnit` tells you how to read `metric`:

| Unit | `metric` is… |
|------|--------------|
| `degrees` | An orb / angular distance |
| `signFraction` | Depth within a sign (peaks mid-sign) |
| `nakshatraFraction` | Depth within a nakshatra / pada |
| `panchangFraction` | Depth within a tithi / yoga / karana span |
| `speed` | A speed in degrees/day |
| `count` | A count (aggregate / quantifier facts) |
| `threshold` | Distance from a numeric threshold (comparison predicates) |
| `dimensionless` | A pure 0…1 score with no external unit |
| `none` | No continuous metric (binary fact) |

Accessing it:

```swift
for f in leaves(r.trace!) where !(f.closeness?.isBinary ?? true) {
 let c = f.closeness!
 print("\(f.predicate): \(Int(c.normalized*100))% metric=\(c.metric)\(c.unit) \(c.direction.map { "(\($0))" } ?? "")")
 print(" \(c.explanation)")
}
```

```text
aspects: 76% metric=4.1degrees (applying)
 orb 4.1°, applying
```

The **`direction`** is a powerful filter: an `applying` aspect is tightening toward exact, a
`separating` one is loosening. How scores are derived: orb-based facts use
`1 − |orb| / maxOrb` (exact angle → 1, edge of orb → 0); zone-depth facts (sign/nakshatra/
panchang) peak at the centre of the zone and fall to 0 at the cusps.

### Boundary reasons (`BoundaryReason`)

`r.startReason` / `r.endReason` answer "why did the window open and close here". They are
produced by `BoundaryReason` from the trace captured at the peak, using the **first matched
leaf** of the expression:

- `start` → `"Matched: <subject> <predicate> <observed>"`
- `end` → `"Held while: <subject> <predicate>"`

```swift
let r = results[0]
print(r.startReason ?? "-")
print(r.endReason ?? "-")

// You can also derive them from any trace yourself:
let why = BoundaryReason.start(from: r.trace!)
```

```text
Matched: Moon @ 18°02' Aries (★ Bharani, house 1) in sign Aries
Held while: Moon @ 18°02' Aries (★ Bharani, house 1) in sign
```

Nuance for negation: under a `NOT`, the "matched" leaf is the child clause that *failed*
(because its failure is what satisfied the `NOT`), so the boundary reason names that clause.

### Sub-step peak refinement (`PeakRefiner`)

Scan mode samples on a discrete grid (`step`), so the strongest *sampled* step rarely lands
exactly on the true peak. `PeakRefiner` fits a parabola through the peak sample and its two
neighbours, estimates the sub-step vertex, and re-evaluates closeness there. That is why
`r.closeness.peak.moment` can sit *between* your scan steps (e.g. `11:24` on a 6-hour grid)
and reads slightly higher than any sampled step.

This happens automatically in `ScanStrategy`. You can also call it directly to refine your
own sampled series:

```swift
let readings = samples.map { PeakRefiner.Reading(date: $0.date, score: $0.score) }
let peak = PeakRefiner.refine(readings: readings) { date in
 // return closeness (0…1) at this instant
 closenessAt(date)
}
print("refined peak \(Int(peak.score*100))% at \(peak.date)")
```

Practical implication: to get a tighter peak time, use a finer `step`; the refiner improves
accuracy but cannot invent detail between very coarse samples (it needs the peak's two
neighbours, i.e. a run of ≥ 3 samples).

---

## Reports

`QuerySearchReport` is the document-level output: a ranked summary table (closeness bars +
peak time) plus an optional per-result explanation, rendered as plain text, Markdown, or
self-contained HTML. It is built on the shared `TextReport` pipeline, so it gets the same
visual/print theming as the other Mastrology reports.

Get one directly from the engine (`report(...)` runs the search and wraps it), or construct
`QuerySearchReport` yourself from an existing `[SearchResult]`:

```swift
// Convenience: search + wrap. showTrace defaults to true.
let report = try await search.report("mars aspects venus", from: start, to: end)

// Or wrap results you already have (table-only):
let report = QuerySearchReport(queryText: q, results: results,
 placeName: start.place.name, showTrace: false)
```

When wrapping sugared queries manually, pass `expandedQuery`, `postFilterDescriptors`, and
`expansionNotes` from `QueryPlan` so the rendered report can show the readable desugared query
and which judgement notes were descriptor-only.

### The summary table

Every report leads with a ranked table. Columns:

| Column | Content |
|--------|---------|
| `#` | Rank (1 = best, after sorting) |
| `Timings` | `start → end` of the matched interval |
| `Days` | Interval length in days |
| `Peak` | Peak closeness as a percentage |
| `Closeness` | A bar visualisation of the peak score |
| `Match` | The result's human-readable `message` |

Example rendered text (`report.rendered()`):

```text
Search - Mastrology
Bangalore, India
mars aspects venus

 # Timings Days Peak Closeness Match
 1 2024-03-02 04:10 → 2024-03-19 22:40 17.8 91% [█████████·] Mars aspects Venus
 2 2024-08-11 13:25 → 2024-08-27 06:50 15.7 78% [████████··] Mars aspects Venus
```

With `showTrace: true`, each result is followed by its start/end reasons and the full
`ExpressionTrace` tree described above.

### Output formats

```swift
let text = report.rendered() // plain text
let md = report.markdown() // Markdown (images as embedded data URIs by default)
let html = report.html(mode: .visual) // rich colour HTML; use .print for B/W, page-break-aware

// File output:
// writeMarkdown returns the URLs of the Markdown file + any image assets it wrote.
let assets: [URL] = try report.writeMarkdown(to: URL(fileURLWithPath: "/tmp/search.md"))
let htmlURL: URL = try report.writeHTML(to: URL(fileURLWithPath: "/tmp/search.html"), mode: .print)
```

If the search returned no matches, the report renders a `"No matches found."` body instead
of a table.

### Dry-run "report": `QueryPlan`

`explain(...)` returns a `QueryPlan` — not a result report, but a description of *how* the
query will run (chosen strategy, effective system, the bodies/houses/panchang it needs).
For sugared queries it also shows `Expanded:`, `Canonical:` when the readable and parser
forms differ, plus `expansionSteps`, `expansionNotes`, and descriptor-only
`postFilterDescriptors`. Print it before launching a long scan to confirm the engine will do
what you expect:

```swift
print(try search.explain("count(malefics in 8) >= 2 and saturn signifies 7").description)
```

```text
Query: count(malefics in 8) >= 2 and saturn signifies 7
AST: (count(malefics in 8) >= 2 and saturn signifies 7)
Strategy: scan
System: kp
Bodies: Jupiter, Mars, Moon, Saturn, Sun, ...
Needs: houses=true speeds=false panchang=false sunrise=false divisional=0 natal=false
```

Sugared dry run:

```swift
print(try search.explain("all([9th lord, 10th lord] in kendraOrTrikona)").description)
```

```text
Query: all([9th lord, 10th lord] in kendraOrTrikona)
Expanded: ((9th lord in 1 or 9th lord in 4 or 9th lord in 5 or 9th lord in 7 or 9th lord in 9 or 9th lord in 10) and ...)
AST: ...
```

Scoped-block sugar keeps braces in the readable expansion so varga scope remains obvious:

```text
Query: in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }
Expanded: in navamsa { not 9th lord is debilitated and not 10th lord is debilitated }
Canonical: (not in navamsa 9th lord is debilitated and not in navamsa 10th lord is debilitated)
```

---

## Errors & "did you mean"

Parsing throws on bad input. Main error types:

- `QueryParseError` — boolean/structural problems (unbalanced parens, trailing input).
- `QuerySugarError` — strict sugar/CNL failures before canonical parsing (empty list,
 predicate-less subject list, unknown `unless` template, placeholder token, sugar/domain alias
 collision, unsupported CNL).
- `FactParseError` — a predicate the grammar didn't understand; includes a **did-you-mean**
 suggestion from the lexicon (Levenshtein-based).

```swift
do {
 _ = try await search.search("moon in arries", from: start, to: end) // typo
} catch {
 print(error) // -> unknown position target 'arries' — did you mean "aries"?
}
```

Tip: use `explain(...)` to validate a query string without running a full scan.

---

## Extensibility & customization

### Custom vocabulary (synonyms / aliases)

Build a `SearchLexicon`, register extra words, and pass it to `QuerySearch`. This lets you
add nicknames, other-language terms, or house/sign aliases without touching the grammar.

```swift
var lexicon = SearchLexicon() // starts from the default tables
lexicon.registerBody("chandra", .moon) // chandra → Moon
lexicon.registerBody("guru", .jupiter)
lexicon.registerSign("mesha", .aries)
lexicon.registerHouse("career", 10)
lexicon.registerStar27("ashvini", .Aswini)
lexicon.registerDivision("d-9-chart", .navamsa)

let search = QuerySearch(options: .default, lexicon: lexicon)
let results = try await search.search("chandra in mesha and career lord in cancer", from: start, to: end)
```

Registration methods: `registerBody`, `registerSign`, `registerStar27`, `registerStar28`,
`registerHouse`, `registerDivision`. New aliases also feed the "did you mean" suggester.

### Custom sugar vocabulary

Use `QuerySugarLexicon` only for syntax sugar that does not name chart entities by itself:
house sets, phrase aliases, and similar deterministic rewrites. Domain words still belong in
`SearchLexicon`.

```swift
var lexicon = SearchLexicon()
lexicon.registerSign("mesha", .aries)

var sugar = QuerySugarLexicon.default
sugar.registerHouseSet("dharmasthana", [1, 5, 9])
sugar.registerPhraseAlias("sign ruler of", "signlordof")

let parser = PegexQueryParser(lexicon: lexicon, sugarLexicon: sugar)
let expr = try parser.parse("moon in dharmasthana and sign ruler of 10th in cancer")
```

If a sugar alias collides with a domain alias, parsing fails fast. For example, registering
`kendra` as a sign alias makes `moon in kendra` ambiguous, so the query must be rewritten with
an explicit sign or explicit house list.

### Display language (English / Tamil)

Names in messages and traces come from a `DisplayContext`. Switch bodies/signs/stars to
Tamil (or change the vocabulary terms):

```swift
var display = DisplayContext()
display.Bodies.DisplayLanguage = .Tamil
display.Signs.DisplayLanguage = .Tamil
display.Nakshatra27.DisplayLanguage = .Tamil

let search = QuerySearch(options: .default, display: display)
```

> Note: `DisplayContext` controls **output names only** — query input still uses the
> lexicon words above.

### Adding a whole new system (predicate provider)

New astrology systems extend the grammar through the `SearchFactProvider` seam instead of
editing the core factory. KP is implemented exactly this way (`KPFactProvider`). A provider
recognises its own verbs / state keywords / standalone heads and returns a `SearchFact`
(or `nil` to defer):

```swift
public protocol SearchFactProvider: Sendable {
 var name: String { get }
 func makeFact(verb: String, subject: PlanetOperand, rest: [String], parsing: any FactParsing) throws -> (any SearchFact)?
 func makeState(keyword: String, subject: PlanetOperand, rest: [String], parsing: any FactParsing) throws -> (any SearchFact)?
 func makeStandalone(head: String, tokens: [String], parsing: any FactParsing) throws -> (any SearchFact)?
}
```

Providers are registered on a `FactFactory` (the built-in list is
`FactFactory.defaultProviders`, which contains `KPFactProvider`). To run a custom provider
you construct the parser yourself and drive a strategy with it:

```swift
let factory = FactFactory(lexicon: .shared, providers: FactFactory.defaultProviders + [MyProvider()])
let parser = PegexQueryParser(factory: factory)
let expr = try parser.parse("mars myverb venus")
let results = await ScanStrategy(expression: expr, options: .default).run(from: start, to: end)
```

> The `QuerySearch` facade currently wires `FactFactory.defaultProviders` (Vedic + KP). Use
> the explicit `FactFactory`/`PegexQueryParser`/strategy path above when integrating a new
> system's provider.

---

## Performance tips

- **Pick the right step.** Coarser `step` = fewer charts. Use `.days(1)` for month/year
 scans; only go to `.minutes` when you need precise boundaries.
- **Use `parallelism > 1`** for large scans. Each worker builds its own chart context;
 results are identical to a serial run.
- **Prefer `auto` mode.** Analytically-solvable queries skip the scan entirely.
- **Limit bodies implicitly.** The engine builds only the bodies/houses your query needs
 (`explain(...).requirements` shows them); simpler queries are cheaper.
- **Set `minDurationDays`** to discard noise from momentary boundary flickers.
- **Lower `traceLevel`** to `.off` when you don't need explanations.

---

## Cookbook

A grab-bag of complete, copy-pasteable queries.

```text
# Positions
moon in aries
sun in leo and moon in cancer
mars in 7 from moon
jupiter in own
in navamsa moon in aries

# Dignity / state
jupiter is exalted
saturn retrograde
mars debilitated
moon is benefic
mercury in friendly
venus in enemy

# Sugar
moon in [aries, taurus]
mercury in kendraOrTrikona
none([mars, saturn, rahu, ketu] afflicts [9th lord, 10th lord])
9th lord exchanges 10th lord
9th lord mutual aspects 10th lord
in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }

# Relations
moon with sun
venus ahead sun
mercury speed fast
mars samestar saturn

# Aspects
jupiter aspects moon
sun conjoins moon within 5
mars afflicts venus
saturn aspects opposition jupiter within 2

# Comparisons & ranges
saturn longitude > 280
moon pada == 2
sun house in 1..3

# Aggregates
count(malefics in 8) >= 2
any(benefics in 1)
all(planets is retrograde)

# Panchang
tithi 5
yoga 3
horai sun
day monday

# Changes
moon changes star
yoga 3 changes
horai changes

# KP (runs on a KP chart)
saturn signifies 5
jupiter is ruling
moon is sublordof sun

# SBC vedha (system-neutral)
mars starvedha saturn
saturn signvedha aries

# Transit-to-natal (requires QuerySearch(natal:))
transit saturn aspects natal moon

# Compound
(moon in aries or moon in taurus) and not saturn is retrograde
sun in leo and jupiter aspects moon and count(malefics in 8) < 2
```

For a programmatic catalog of representative queries, see `QuerySearch.sampleQueries`.

---

## Advanced examples (worked)

This section builds non-trivial queries step by step and shows the matching code, so you
can see how the pieces compose. Every query here is valid against the grammar above.

### A. Complex query patterns

Each pattern lists the query, what it finds, and the nuance it demonstrates.

**1. Benefic support without malefic interference (nested groups + negation)**

```text
(jupiter aspects moon or venus aspects moon) and not (saturn aspects moon or mars aspects moon)
```

Finds windows where Jupiter **or** Venus aspects the Moon while **neither** Saturn **nor**
Mars does. Nuance: parentheses force the `or`s to group before the top-level `and`; `not`
applies to the whole parenthesized malefic clause.

**2. Moon in a kendra, well-disposed, on an auspicious weekday (election)**

```text
(moon in 1 or moon in 4 or moon in 7 or moon in 10) and not moon is debilitated and day thursday
```

Nuance: `and` binds tighter than `or`, so the kendra alternatives **must** be parenthesized;
otherwise `day thursday` would only attach to the last `or` branch.

**3. Sade Sati — Saturn transiting 12/1/2 from the natal Moon (transit-to-natal, house-from-ref)**

```text
transit saturn in 12 from natal moon or transit saturn in 1 from natal moon or transit saturn in 2 from natal moon
```

Nuance: `in <house> from <ref>` counts the house from another body; the reference operand
can itself be chart-qualified (`natal moon`). Requires `QuerySearch(natal:)`.

**4. Tight malefic conjunction, both direct (degree aspect + orb + double negation)**

```text
mars conjoins saturn within 1 and not mars is retrograde and not saturn is retrograde
```

Nuance: `within 1` overrides the default 3° orb for this clause only; closeness will peak
when the conjunction is most exact.

**5. Dispositor logic via lord chains**

```text
signlordof moon is exalted and starlordof lagna in 9
```

Finds when the lord of the Moon's sign is exalted **and** the nakshatra-lord of the Lagna
sits in the 9th house. Nuance: derived operands (`signlordof`, `starlordof`) can be the
**subject** of a predicate, and they nest.

**6. Quantified chart conditions (aggregates + comparison predicate)**

```text
count(malefics in 8) >= 2 and any(benefics in 1) and not all(planets is retrograde)
```

Nuance: aggregates take a group (`benefics`/`malefics`/`planets`) plus an inner predicate;
`count(...)` needs a trailing comparison, `any`/`all` do not. `not all(...)` negates the
quantifier.

**7. Stacked planet count by raw longitude**

```text
count(planets longitude > 180) >= 5
```

Finds moments when 5+ of the nine grahas are past 180° ecliptic longitude. Nuance: the inner
predicate is a full comparison on a scalar property.

**8. Divisional-scope subtlety (scope binds to one predicate)**

```text
in navamsa jupiter is exalted and jupiter aspects moon
```

The `in navamsa` scope applies **only** to `jupiter is exalted` (evaluated in D-9); the
`jupiter aspects moon` clause is evaluated in the D-1 rasi chart. To scope both, repeat the
prefix: `in navamsa jupiter is exalted and in navamsa jupiter aspects moon`.

**9. KP combined significators (auto-switches to a KP chart)**

```text
saturn signifies 7 and jupiter signifies 7 and not moon is debilitated
```

Nuance: any KP predicate forces the **entire** query onto a KP chart, so `moon is debilitated`
here is judged on the KP chart too.

**10. Panchang-rich muhurta window**

```text
tithi 11 and day thursday and horai jupiter and not count(malefics in 1) >= 1
```

Ekadashi tithi, on a Thursday, during Jupiter's hora, with no malefic in the 1st. Nuance:
standalone panchang predicates (`tithi`, `day`, `horai`) combine freely with subject-led and
aggregate predicates.

**11. Boundary + state coincidence**

```text
moon changes star and moon in own
```

The instant the Moon ingresses a new nakshatra while in its own sign. Nuance: `changes`
matches the transition step; combine with state predicates to constrain the surrounding
position.

**12. All benefics aspecting the ascendant (universal quantifier + aspect)**

```text
all(benefics aspects lagna)
```

### B. Worked code scenarios

**1. Rank the tightest Mars–Saturn conjunctions of the year, to the hour, in parallel**

```swift
let opts = SearchOptions(
 mode: .scan,
 step: .hours(1), // hourly precision
 defaultOrb: 3.0,
 sort: .byPeakCloseness, // strongest first
 parallelism: 8 // lock-free parallel scan
)
let search = QuerySearch(options: opts)
let hits = try await search.search("mars conjoins saturn within 3", from: start, to: end)

for r in hits.prefix(5) {
 let pct = Int((r.closeness?.peak.score ?? 0) * 100)
 let at = r.closeness?.peak.moment.date ?? r.start.date
 print("#\(r.rank) peak \(pct)% at \(at) (\(String(format: "%.1f", r.durationDays))d window)")
}
```

**2. Sade Sati periods relative to a birth chart**

```swift
let birth = Moment(1990, 4, 12, 7, 45, 0, place)
let search = QuerySearch(options: SearchOptions(step: .days(1)), natal: birth)

let query = """
transit saturn in 12 from natal moon \
or transit saturn in 1 from natal moon \
or transit saturn in 2 from natal moon
"""
let periods = try await search.search(query, from: start, to: end)
for p in periods {
 print("\(p.start.date) → \(p.end.date): \(p.message)")
}
```

**3. Muhurta election with a minimum-duration filter and explanation trace**

```swift
let opts = SearchOptions(
 step: .minutes(15),
 traceLevel: .summary,
 minDurationDays: 30.0 / 1440.0 // ignore windows shorter than 30 minutes
)
let search = QuerySearch(options: opts)

let q = "(moon in 1 or moon in 4 or moon in 7 or moon in 10) and not moon is debilitated and daytime day"
let windows = try await search.search(q, from: dayStart, to: dayEnd)

for w in windows {
 print("Window \(w.start.date) → \(w.end.date)")
 if let trace = w.trace {
 print(SearchTraceReport.tree(trace, indent: 1).joined(separator: "\n"))
 }
}
```

**4. "All clauses must be tight" ranking with a product closeness policy**

```swift
var policy = ClosenessPolicy(combiner: .product) // any loose clause tanks the score
policy.weights[.aspectDegree] = 2.0 // weigh degree aspects double

let opts = SearchOptions(step: .hours(3), sort: .byPeakCloseness, closenessPolicy: policy)
let search = QuerySearch(options: opts)

let hits = try await search.search(
 "jupiter conjoins moon within 4 and venus conjoins moon within 4",
 from: start, to: end
)
```

**5. Dry-run a query before committing to a long scan**

```swift
let plan = try QuerySearch().explain("count(malefics in 8) >= 2 and saturn signifies 7")
print(plan.description)
// Strategy: scan (aggregates + AND aren't analytically solvable)
// System: kp (the `signifies` clause forced KP)
// Bodies: ... (only what the query needs is built)
```

**6. KP ruling-planet screen, rendered as an HTML report**

```swift
let search = QuerySearch(options: SearchOptions(system: .kp, step: .hours(6)))
let report = try await search.report(
 "moon is ruling and moon signifies 11",
 from: start, to: end, showTrace: true
)
try report.writeHTML(to: URL(fileURLWithPath: "/tmp/kp-ruling.html"), mode: .visual)
```
