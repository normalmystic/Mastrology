# Worked Sample — Dharma Karmadhipati Yoga

This sample shows how to take a **free-text yoga description**, translate it into a
search query, run it through `SearchSystem`, and read the **detailed trace output** to
understand exactly why each clause passed or failed.

The query strings, chart facts, and match/failure claims below are backed by the test suite
([`tests/search/DharmaKarmadhipatiSampleTests.swift`](../../../tests/search/DharmaKarmadhipatiSampleTests.swift)).
The long trace/plan blocks were generated from that same run and pasted here as concrete
examples. Re-check the sample with:

```bash
swift test --filter DharmaKarmadhipatiSampleTests
```

For the general translation rules used here, see [`AI-CONTEXT.md`](../AI-CONTEXT.md).
For the day-to-day API, see [`README.md`](../README.md).

---

## 1. The free-text condition

> **Dharma Karmadhipati Yoga** — a connection between the lord of the 9th house
> (Dharma) and the lord of the 10th house (Karma).
>
> **Core:** the 9th and 10th lords are conjunct (same house) or exchange signs, and
> both sit in a Kendra (1/4/7/10) or Trikona (5/9).
>
> **Enhancements:** mutual aspect; no affliction by Rahu/Ketu/Saturn/Mars; both in
> dignity (exalted / own / friendly, not debilitated); the dignity is sustained in
> the **D9 (Navamsa)**.

---

## 2. Dynamic house-lord operands

The query DSL can resolve house-lords dynamically from the chart. You can write
`9th lord`, `10th lord`, `lordof10`, `signlordof 10th`, and nested chains such as
`starlordof signlordof 10th`. In KP, cusp lords are also dynamic: `starlordof 10th`,
`sublordof 10th`, and `subsublordof 10th`.

For explanation, it is still useful to show what those operands resolve to in a known chart.

We use **Mahatma Gandhi's** natal chart (a golden fixture):

```
Lagna 186-27-06 (Libra, ★ Swati, house 1)
Mercury 191-44-30 (Libra, ★ Swati, house 1)
Moon 118-00-39 (Cancer, ★ Ashlesha, house 10)
Sun 166-54-14 (Virgo, ★ Hasta, house 12)
Saturn 230-19-57 (Scorpio,★ Jyeshtha, house 2)
```

Lagna is **Libra**, so:

| House | Sign (whole-sign from Lagna) | Lord |
|------:|------------------------------|------|
| 9th | Gemini | **Mercury** |
| 10th | Cancer | **Moon** |

So in this chart, `9th lord` resolves to `mercury`, and `10th lord` resolves to `moon`.
The query below still uses the dynamic operands.

> **Note on natal vs. transit.** This yoga is a *natal* configuration. To evaluate a
> single birth chart we run a **one-step search** over a tiny window starting at the
> birth moment — the engine builds exactly one chart and evaluates the query there.

---

## 3. Building the query, clause by clause

| Free-text condition | Expressible? | Query fragment (latest sugar) |
|---|---|---|
| 9L & 10L conjunct (same house) | ✅ | `9th lord with 10th lord` |
| …or exchange signs (parivartana) | ✅ | `9th lord exchanges 10th lord` |
| Mutual aspect | ✅ | `9th lord mutual aspects 10th lord` |
| Not debilitated | ✅ | `[9th lord, 10th lord] is not debilitated` |
| Exalted / own / moolatrikona / friendly dignity | ✅ | `[9th lord, 10th lord] dignified` |
| Dignity sustained in D9 | ✅ | `in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }` |
| Both in Kendra/Trikona | ✅ | `[9th lord, 10th lord] in kendraOrTrikona` |
| No affliction by malefics | ✅ mechanically / ⚠️ judgement exception manual | `[mars, saturn, rahu, ketu] not afflicts [9th lord, 10th lord]` |

Each sugar fragment desugars into the verbose canonical forms shown below; `9th lord exchanges
10th lord` becomes `10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord`,
`9th lord mutual aspects 10th lord` becomes `9th lord aspects 10th lord and 10th lord aspects
9th lord`, `[9th lord, 10th lord] dignified` becomes the `all(...)` of `is exalted or in own or
in moolatrikona or in friendly`, and `[mars, saturn, rahu, ketu] not afflicts [...]` becomes
`none([mars, saturn, rahu, ketu] afflicts [...])`.

### Connection clauses

The first translation choice is how strict you want to be about the 9L–10L
connection.

**Basic yoga only** (conjunction or sign exchange):

```text
(
 9th lord with 10th lord
 or (10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord)
)
```

`9th lord with 10th lord` means the two dynamically resolved lords share the same sidereal
sign / whole-sign house. The exchange clause is also dynamic: if the 9th lord occupies a
sign owned by the 10th lord, then `10th lord is signlordof 9th lord` becomes true; the
second half checks the reverse.

**Maximum-strength connection** (allow the advanced mutual-aspect form too):

```text
(
 9th lord with 10th lord
 or (10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord)
 or (9th lord aspects 10th lord and 10th lord aspects 9th lord)
)
```

Use this second form when the interpretive rule treats mutual aspect as an alternate
strong connection between the two lords.

With sugar, the same two alternates read as `9th lord exchanges 10th lord` and
`9th lord mutual aspects 10th lord`.

### Kendra / Trikona placement

Kendra = 1/4/7/10. Trikona = 5/9. The latest sugar expresses both lords in one line:

```text
[9th lord, 10th lord] in kendraOrTrikona
```

A leading subject list is shorthand for `all(...)`, and `kendraOrTrikona` is a built-in
house set, so this desugars to:

```text
(9th lord in 1 or 9th lord in 4 or 9th lord in 5 or 9th lord in 7 or 9th lord in 9 or 9th lord in 10)
and
(10th lord in 1 or 10th lord in 4 or 10th lord in 5 or 10th lord in 7 or 10th lord in 9 or 10th lord in 10)
```

Parentheses are important because each `or` group is being ANDed with the rest of the yoga.

### Mechanical no-affliction screen

The DSL has `afflicts`. With sugar, the malefic screen is one line — a leading subject list
plus `not` is shorthand for `none(...)`:

```text
[mars, saturn, rahu, ketu] not afflicts [9th lord, 10th lord]
```

which desugars to:

```text
not mars afflicts 9th lord and not saturn afflicts 9th lord and not rahu afflicts 9th lord and not ketu afflicts 9th lord
and not mars afflicts 10th lord and not saturn afflicts 10th lord and not rahu afflicts 10th lord and not ketu afflicts 10th lord
```

The *exception* — "unless those malefics own friendly/exalted houses" — is compound
conditional judgement. Friendly-sign itself is expressible with `in friendly`, but deciding
whether a specific afflicting malefic qualifies for this exception still belongs in a
post-filter / manual judgement step. The sugar layer can preserve the exception as explicit
descriptor metadata, but it does not automatically remove or keep result intervals for it.

### ⚠️ Gotcha: scope + negation order

A divisional scope (`in navamsa …`) binds to **one** predicate. The boolean `not`
must therefore wrap the **whole** scoped fact:

```text
not in navamsa moon is debilitated ✅ correct
in navamsa not moon is debilitated ❌ Parse error: unexpected trailing input 'not …'
```

This is enforced by the parser (and pinned by a test).

### Best-effort full query

This is the most comprehensive query the current DSL can honestly express for the
free-text description. It includes the core connection, Kendra/Trikona placement,
dignity, D9 non-debilitation, and the mechanical affliction screen.

```text
(
 9th lord with 10th lord
 or (10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord)
 or (9th lord aspects 10th lord and 10th lord aspects 9th lord)
)
and (9th lord in 1 or 9th lord in 4 or 9th lord in 5 or 9th lord in 7 or 9th lord in 9 or 9th lord in 10)
and (10th lord in 1 or 10th lord in 4 or 10th lord in 5 or 10th lord in 7 or 10th lord in 9 or 10th lord in 10)
and not 9th lord is debilitated and not 10th lord is debilitated
and (9th lord is exalted or 9th lord in own or 9th lord in moolatrikona)
and (10th lord is exalted or 10th lord in own or 10th lord in moolatrikona)
and not in navamsa 9th lord is debilitated and not in navamsa 10th lord is debilitated
and not mars afflicts 9th lord and not saturn afflicts 9th lord and not rahu afflicts 9th lord and not ketu afflicts 9th lord
and not mars afflicts 10th lord and not saturn afflicts 10th lord and not rahu afflicts 10th lord and not ketu afflicts 10th lord
```

This exact query is pinned by
[`DharmaKarmadhipatiSampleTests.comprehensiveBestEffortQueryParses`](../../../tests/search/DharmaKarmadhipatiSampleTests.swift),
so the sample cannot drift away from the parser. (This verbose block uses
exalted/own/moolatrikona dignity; the sugar `dignified` macro in the next section also folds in
`in friendly`, so the sugar query is slightly richer.)

### Same query with sugar

The sugar layer keeps the runnable meaning while making the query much easier to audit:

```text
(
 9th lord with 10th lord
 or 9th lord exchanges 10th lord
 or 9th lord mutual aspects 10th lord
)
and [9th lord, 10th lord] in kendraOrTrikona
and [9th lord, 10th lord] dignified
and in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }
and [mars, saturn, rahu, ketu] not afflicts [9th lord, 10th lord]
```

`SearchSystem.plan(query).description` shows the readable desugared query under `Expanded:`.
Scoped varga blocks stay grouped there, e.g. `in navamsa { ... }`; the flattened parser input
appears under `Canonical:` when it differs.
This form is pinned by
[`DharmaKarmadhipatiSampleTests.sugaredBestEffortQueryParsesAndExplainsExpansion`](../../../tests/search/DharmaKarmadhipatiSampleTests.swift).

The CNL form `neither [9th lord, 10th lord] is afflicted unless the malefic owns a friendly
house` is also understood, but the `unless` part is descriptor-only and must be applied by a
caller or report layer.

### Smaller diagnostic query used for the trace below

```text
mercury aspects moon and moon aspects mercury
and not mercury is debilitated and not moon is debilitated
and (mercury is exalted or mercury in own) and (moon is exalted or moon in own)
and not in navamsa mercury is debilitated and not in navamsa moon is debilitated
```

---

## 4. Running it and reading the trace

`SearchSystem.run(...)` returns traces for **matched intervals**. If the whole query is
false at the birth moment, there is no result interval and `traceText()` will correctly say
`No matches found.` For a failed yoga, evaluate the parsed expression directly against the
single chart to inspect the failure tree.

First, set up the one-step natal scan:

```swift
let system = SearchSystem(options: SearchOptions(mode: .scan, step: .minutes(1)))
let birth = Moment(1869, 10, 2, 2, 40, 44,
 Place("Porbandar", longitude: 69.8166666667, latitude: 21.6166666667, timezoneAbbr: "GMT"))
let end = birth.addSeconds(60)
```

When you only want the per-clause breakdown for a **single chart** (matched or not),
evaluate the parsed expression directly against a `SearchContext` and render the tree:

```swift
let diagnosticQuery = """
mercury aspects moon and moon aspects mercury
and not mercury is debilitated and not moon is debilitated
and (mercury is exalted or mercury in own) and (moon is exalted or moon in own)
and not in navamsa mercury is debilitated and not in navamsa moon is debilitated
"""

let ctx = SearchContext(transit: VedicChart(VedicCalc().generate(for: birth)), moment: birth)
let outcome = try PegexQueryParser().parse(diagnosticQuery).evaluate(ctx)
print("matched:", outcome.matched)
print(SearchTraceReport.tree(outcome.trace, indent: 0).joined(separator: "\n"))
```

### Diagnostic strong-form trace (actual output)

```text
matched: false
✗ AND [0%]
 ✗ AND [0%]
 ✗ AND [0%]
 ✗ AND [0%]
 ✗ AND [0%]
 ✗ AND [0%]
 ✗ AND [0%]
 ✗ aspects (drishti) [0%]: Mercury 191-44-30 (Libra, ★ 15, house 1) expected drishti to Moon, got no drishti
 ↳ Mercury drishti 0 to Moon
 ✗ aspects (drishti) [0%]: Moon 118-00-39 (Cancer, ★ 9, house 10) expected drishti to Mercury, got no drishti
 ↳ Moon drishti 0 to Mercury
 ✓ NOT [100%]
 ✗ is debilitated [0%]: Mercury 191-44-30 (Libra, ★ 15, house 1) expected debilitated, got not debilitated
 ↳ Mercury debilitated = false
 ✓ NOT [100%]
 ✗ is debilitated [0%]: Moon 118-00-39 (Cancer, ★ 9, house 10) expected debilitated, got not debilitated
 ↳ Moon debilitated = false
 ✗ OR [0%]
 ✗ is exalted [0%]: Mercury 191-44-30 (Libra, ★ 15, house 1) expected exalted, got not exalted
 ↳ Mercury exalted = false
 ✗ in own sign [0%]: Mercury 191-44-30 (Libra, ★ 15, house 1) expected own sign, got not own
 ↳ Mercury own-sign = false
 ✓ OR [13%]
 ✗ is exalted [0%]: Moon 118-00-39 (Cancer, ★ 9, house 10) expected exalted, got not exalted
 ↳ Moon exalted = false
 ✓ in own sign [13%]: Moon 118-00-39 (Cancer, ★ 9, house 10) expected own sign, got own (Cancer)
 ↳ Moon own-sign = true
 ✓ NOT [100%]
 ✗ is debilitated [0%]: Mercury 191-44-30 (Capricorn, ★ 15, house 1) expected debilitated, got not debilitated
 ↳ Mercury debilitated = false
 ✓ NOT [100%]
 ✗ is debilitated [0%]: Moon 118-00-39 (Pisces, ★ 9, house 10) expected debilitated, got not debilitated
 ↳ Moon debilitated = false
```

### How to read it

- The tree mirrors the **AST**: each `AND` / `OR` / `NOT` node shows its children, and a
 `[NN%]` closeness score.
- **Leaf lines** carry the full story: `predicate [%]: <subject> expected <X>, got <Y>`,
 with an `↳ explanation` underneath.
- Notice the **D9 leaves** report a *different* sign in the subject string —
 `Mercury … (Capricorn …)` and `Moon … (Pisces …)`. That is the Navamsa sign (the
 `in navamsa` scope re-projected the position into D9 before testing dignity).
- **Verdict:** this strict diagnostic version **does not hold** for Gandhi, and the trace says
 precisely why:
 - ❌ **No mutual aspect** — `Mercury drishti 0 to Moon` and vice-versa.
 - ❌ **Mercury fails the diagnostic dignity branch shown here** — this smaller trace checks
 only exalted/own dignity. The full `dignified` sugar macro also includes moolatrikona and
 friendly-sign dignity.
 - ✅ **Moon is dignified** — `own (Cancer)` lights up the `OR` branch at 13%.
 - ✅ **Neither is debilitated** in D1 or D9.

So the chart satisfies *part* of the configuration (Moon's dignity, no debilitation) but
fails the defining mutual-aspect requirement, and this diagnostic query also rejects Mercury
under its narrower dignity screen.

---

## 5. A version that matches — the dignity core

To see a **matched** result with a clean trace, drop to the expressible "no debilitation,
sustained in D9" core:

```text
not mercury is debilitated and not moon is debilitated
and not in navamsa mercury is debilitated and not in navamsa moon is debilitated
```

### `system.plan(core)` — dry run, no scan (actual output)

```text
Query: not mercury is debilitated and not moon is debilitated and not in navamsa mercury is debilitated and not in navamsa moon is debilitated
AST: (((not mercury is debilitated and not moon is debilitated) and not in navamsa mercury is debilitated) and not in navamsa moon is debilitated)
Strategy: scan
System: vedic
Bodies: mercury, moon
Needs: houses=false speeds=false panchang=false sunrise=false divisional=1 natal=false
```

> `divisional=1` confirms the D9 (Navamsa) chart is required; `Bodies: mercury, moon`
> confirms the engine only builds those two grahas (plus the enrichment lords it always
> needs), so the scan is cheap.

### `x.traceText()` (actual output)

```text
#1 — 1869-10-02 02:40 → 1869-10-02 02:41
 Start: Matched: Mercury 191-44-30 (Libra, ★ 15) is debilitated not debilitated
 End: Held while: Mercury 191-44-30 (Libra, ★ 15) is debilitated
 ✓ AND [100%]
 ✓ AND [100%]
 ✓ AND [100%]
 ✓ NOT [100%]
 ✗ is debilitated [0%]: Mercury 191-44-30 (Libra, ★ 15) expected debilitated, got not debilitated
 ↳ Mercury debilitated = false
 ✓ NOT [100%]
 ✗ is debilitated [0%]: Moon 118-00-39 (Cancer, ★ 9) expected debilitated, got not debilitated
 ↳ Moon debilitated = false
 ✓ NOT [100%]
 ✗ is debilitated [0%]: Mercury 191-44-30 (Capricorn, ★ 15) expected debilitated, got not debilitated
 ↳ Mercury debilitated = false
 ✓ NOT [100%]
 ✗ is debilitated [0%]: Moon 118-00-39 (Pisces, ★ 9) expected debilitated, got not debilitated
 ↳ Moon debilitated = false
```

### How to read it

- The header line `#1 — start → end` is the matched **interval** (one step wide here,
 because we searched a single minute at birth).
- `Start:` / `End:` are the **boundary reasons** (`SearchBoundary`). `Matched: …` is why
 the interval opened; `Held while: …` is why it stayed open.
- Every leaf is a `NOT (is debilitated)` that resolves to ✓ because the inner
 `is debilitated` is ✗ (`got not debilitated`) — the double-negative is exactly the
 "**not** debilitated" intent.
- The two `Capricorn` / `Pisces` leaves are the **D9** re-projections again.

---

## 6. Every `SearchSystem` facet for this sample

Use `run(...)` once when you need multiple outputs. It performs one scan and returns a
`SearchExplanation` bundle:

```swift
let x = try await system.run(core, from: birth, to: end)
```

### `x.results`

```text
count = 1
#1
start: 1869-10-02 02:40
end: 1869-10-02 02:41
durationDays: 0.0007
message:
NOT (Mercury is debilitated (Libra). ) AND NOT (Moon is debilitated (Cancer). )
AND NOT (Mercury is debilitated (Capricorn). ) AND NOT (Moon is debilitated (Pisces). )
```

This is the raw matched interval. In a one-step natal scan the interval is deliberately
tiny; for transit searches it can span days, weeks, or months.

### `x.boundaries`

```text
rank: 1
start: Matched: Mercury 191-44-30 (Libra, ★ 15) is debilitated not debilitated
end: Held while: Mercury 191-44-30 (Libra, ★ 15) is debilitated
```

Boundaries explain why a result opened and why it remained true through the sampled
window. For a negated fact, the wording can look double-negative; the trace leaves are
the authoritative explanation.

### `x.factTraces[0]`

```text
1. predicate=is debilitated | matched=false | source=transit
 subject: Mercury 191-44-30 (Libra, ★ 15)
 expected: debilitated
 observed: not debilitated
 closeness: 0% (binary)
 explanation: Mercury debilitated = false

2. predicate=is debilitated | matched=false | source=transit
 subject: Moon 118-00-39 (Cancer, ★ 9)
 expected: debilitated
 observed: not debilitated
 closeness: 0% (binary)
 explanation: Moon debilitated = false

3. predicate=is debilitated | matched=false | source=transit, scoped to D9
 subject: Mercury 191-44-30 (Capricorn, ★ 15)
 expected: debilitated
 observed: not debilitated
 closeness: 0% (binary)
 explanation: Mercury debilitated = false

4. predicate=is debilitated | matched=false | source=transit, scoped to D9
 subject: Moon 118-00-39 (Pisces, ★ 9)
 expected: debilitated
 observed: not debilitated
 closeness: 0% (binary)
 explanation: Moon debilitated = false
```

Important: `FactTrace.matched` is the **raw un-negated fact**. Here each leaf is
`matched=false` because the inner fact "`is debilitated`" is false. The surrounding
`NOT` nodes invert those leaves, which is why the full expression matches.

### `x.closenesses`

```text
#1
peak.moment: 1869-10-02 02:40
peak.score: 100%
average: 100%
atStart: 100%
atEnd: 100%
```

This core query is made of binary negated dignity facts, so the result is either in or
out. Degree-aspect, sign-depth, nakshatra-depth, and range predicates produce more
graduated closeness values.

### `x.traces`

`x.traces` is the structured `ExpressionTrace` tree shown by `x.traceText()`. Use it when
you want to render your own UI instead of using Mastrology's text/Markdown report.

### `x.traceMarkdown()`

```markdown
# Search Trace

Query: not mercury is debilitated and not moon is debilitated and not in navamsa mercury is debilitated and not in navamsa moon is debilitated

## #1 — 1869-10-02 02:40 → 1869-10-02 02:41

Start: Matched: Mercury 191-44-30 (Libra, ★ 15) is debilitated not debilitated
End: Held while: Mercury 191-44-30 (Libra, ★ 15) is debilitated

✓ AND [100%]
 ...
```

Use Markdown when you want a lightweight audit artifact in logs, notebooks, or reports.

### `x.report(showTrace: true)`

```swift
let report = x.report(showTrace: true)
let markdown = report.markdown()
let html = report.html(mode: .visual)
```

The report contains a ranked result table (`Timings`, `Days`, `Peak`, `Closeness`, `Match`)
and, when `showTrace` is true, the same explanation tree under each result. Use this when
the output is meant for a person rather than another program.

---

## 7. What the query can't express (and how to handle it)

| Enhancement | Why it's hard | Practical approach |
|---|---|---|
| "No affliction by Rahu/Ketu/Saturn/Mars **unless** the malefic owns a friendly/exalted house" | The exception clause is conditional lordship logic, not a single predicate | Use the CNL descriptor form (`neither [9th lord, 10th lord] is afflicted unless the malefic owns a friendly house`) or express the mechanical part with `none([... ] afflicts [...])`; apply the exception by hand or post-filter results in Swift |
| "Friendly sign" dignity | Supported as a position predicate | Use `in friendly` (or `in enemy` / `in neutral` for diagnostics); this uses natural friendship to the current sign lord |
| Named parivartana keyword | Supported as deterministic sugar, not as a new fact | Use `9th lord exchanges 10th lord`; the expanded form is `10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord` |
| Kendra/Trikona placement | Supported as house-set sugar | Use `[9th lord, 10th lord] in kendraOrTrikona` (shorthand for `all(...)`); `plan.description` shows the expanded house clauses |

The honest takeaway: the search engine handles every **mechanical** astrological
predicate (position, aspect, dignity, divisional scope) with full explainability, and you
compose descriptor-only **judgement** (conditional exceptions, dasha timing) on top.

---

## 8. Summary

1. Use **dynamic house-lord operands** directly (`9th lord`, `10th lord`, `lordof10`);
 the trace can still show their resolved planets (Gandhi: 9L = Mercury, 10L = Moon).
2. **Translate clause-by-clause** using [`AI-CONTEXT.md`](../AI-CONTEXT.md); mind the
 `not in navamsa …` scope/negation order.
3. **Run via `SearchSystem`** and read `traceText()` / the rendered tree — each leaf tells
 you the subject, the expectation, the observed value, and a closeness %.
4. **Compose descriptor-only judgement** (especially conditional affliction exceptions and
 dasha timing) in Swift around the engine's results; friendliness and sign exchange are now
 directly expressible through `in friendly` and `exchanges`.
