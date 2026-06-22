# Mastrology Search — AI Translation Context

**Audience: an AI agent.** This document is the complete, self-contained specification for
turning a free-text astrological condition (e.g. *"Mars and Saturn in mutual aspect, both
exalted, no malefic affliction"*) into a valid **Mastrology search translation playbook**:
resolved assumptions, clause-by-clause mapping, runnable query strings, execution recipe,
and trace/explainability expectations.

Read this top to bottom. It defines the engine's mental model, the full grammar, every
vocabulary word, the semantic rules, and — critically — **what cannot be expressed** and how
to approximate it. When you produce a query, also follow the [translation procedure](#5-translation-procedure)
and run the [validation checklist](#9-validation-checklist).

---

## Contents

1. [Mental model (read first)](#1-mental-model-read-first)
2. [Boolean structure](#2-boolean-structure)
3. [Subjects & operands](#3-subjects--operands)
4. [Predicate grammar (every form)](#4-predicate-grammar-every-form)
5. [Translation procedure](#5-translation-procedure)
6. [Vocabulary tables](#6-vocabulary-tables)
7. [Semantics & gotchas](#7-semantics--gotchas)
8. [NOT expressible — and workarounds](#8-not-expressible--and-workarounds)
9. [Validation checklist](#9-validation-checklist)
10. [Free-text → query patterns](#10-free-text--query-patterns)
11. [Grammar summary (EBNF-ish)](#11-grammar-summary-ebnf-ish)

---

## 1. Mental model (read first)

The search engine answers **"WHEN does a condition hold?"** over a time range. It steps
through time, builds a chart at each step, evaluates your boolean expression, and returns the
contiguous intervals where it was true (ranked, with closeness + trace).

Consequences you MUST internalise:

- **Subjects resolve to planets (grahas).** You can talk about `mars`, dynamic house lords
 (`10th lord`, `lordof10`, `signlordof 10th`), the lord of the Moon's sign
 (`signlordof moon`), the nakshatra lord of a house or planet (`starlordof 10th`,
 `starlordof lagna`), KP cusp sub-lords (`sublordof 10th`), nested chains
 (`starlordof signlordof 10th`), or a **group** (`benefics`/`malefics`/`planets`).
- **Two charts at most**: the moving **transit** sky (default) and an optional fixed **natal**
 chart (only if the caller supplies a birth moment). Operands are qualified `transit` (default)
 or `natal`.
- **Houses are positions**, computed whole-sign from the Lagna by default, or counted `from`
 another body. `mars in 7` = Mars in the 7th house; `transit saturn in 12 from natal moon` =
 Saturn 12 signs from the natal Moon.
- **A "natal yoga" (a structural condition in one birth chart) is not naturally a time search.**
 To evaluate a yoga in a single chart, the caller runs a search over a *tiny range around the
 birth moment* (one step) — the first/only result's trace tells you whether each clause held.
 You still express the condition as a normal query; the caller controls the range/step.
- **The query is just a string.** It is parsed into facts; the engine handles execution,
 ranking, and tracing. You only produce the string.

---

## 2. Boolean structure

Combine predicates with `and`, `or`, `not`, and parentheses `(` `)`.

- **Precedence (tightest first): `not` > `and` > `or`.**
 - `a and b or c` ≡ `(a and b) or c`
 - `not a and b` ≡ `(not a) and b`
- **Always parenthesise** an `or`-group that must be ANDed with something else:
 `(moon in 1 or moon in 4) and not saturn is retrograde`.
- Nesting is unlimited. `not` may prefix a parenthesised group: `not (a or b)`.
- Everything is **case-insensitive**. Tokens are whitespace-separated; only `(`, `)`, the
 comparison operators, and `..` are punctuation.

---

## 3. Subjects & operands

A subject resolves to a single graha. Forms:

| Form | Meaning |
|------|---------|
| `<body>` | A graha (see [bodies](#bodies)), read from the transit chart |
| `transit <body>` | Explicitly the transit chart (default) |
| `natal <body>` | The fixed natal chart (requires a natal moment) |
| `signlordof <operand>` | The sign-lord of the operand's sign |
| `starlordof <operand>` | The nakshatra (Vimsottari) lord of the operand's star |
| `sublordof <operand>` | The KP sub-lord of the operand's longitude *(forces KP)* |
| `subsublordof <operand>` | The KP sub-sub-lord *(forces KP)* |
| `<house> lord` / `lordof<house>` / `signlordof <house>` | Sign lord of that house/cusp, e.g. `10th lord`, `lordof10`, `signlordof 10th` |
| `starlordof <house>` | Nakshatra lord of that house/cusp longitude |
| `sublordof <house>` | KP sub-lord of that house cusp *(forces KP)* |
| `subsublordof <house>` | KP sub-sub-lord of that house cusp *(forces KP)* |

Derived operands **nest**: `signlordof starlordof moon` and
`starlordof signlordof 10th` are legal. The chart qualifier applies to the innermost body or
house (`signlordof natal moon`, `sublordof natal 10th`).

**Groups** (only inside aggregates — see [§4](#aggregates)): `benefics`, `malefics`, `planets`.
`benefics`/`malefics` are resolved per-moment (chart-dependent); `planets` is the fixed nine
(Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, Rahu, Ketu).

---

## 4. Predicate grammar (every form)

A predicate is `<subject> <verb> <args…>`, or a **standalone** (panchang) form with no
subject, or an **aggregate**. Notation: `<X>` = required, `[X]` = optional, `a|b` = choice.

### Query sugar and controlled natural language

The parser has a deterministic sugar layer before the canonical DSL parse. Use it freely when
it maps to exact predicates:

| Sugar | Meaning |
|-------|---------|
| `<s> in [a, b, c]` | OR over target list |
| `<s> in kendraOrTrikona` | OR over a named house set |
| `<s> aspects [x, y]` / `<s> afflicts [x, y]` | OR over relationship targets |
| `all([a, b] <predicate>)` | Every listed subject satisfies the expanded predicate |
| `any([a, b] <predicate>)` | At least one listed subject satisfies it |
| `none([a, b] <predicate>)` | No listed subject-target pair satisfies it |
| `[a, b] <predicate>` | Shorthand for `all([a, b] <predicate>)` |
| `[a, b] not <predicate>` | Shorthand for `none([a, b] <predicate>)` |
| `x exchanges y` | `y is signlordof x and x is signlordof y` |
| `x mutual aspects y` | `x aspects y and y aspects x` |
| `x dignified` | `x is exalted or x in own or x in moolatrikona or x in friendly` |
| `in navamsa { a and b }` | Repeat the divisional scope for each leaf |
| `x is not debilitated` / `x is not in [...]` | Natural negation lowering |

House-set aliases: `kendra`, `trikona`, `kendraOrTrikona`, `dusthana`, `upachaya`,
`panapara`, `apoklima`.

Supported CNL templates include:

```text
neither [9th lord, 10th lord] is afflicted
neither [9th lord, 10th lord] is afflicted unless the malefic owns a friendly house
both [9th lord, 10th lord] are dignified
both lords are dignified # requires an earlier explicit list
both lords are in kendra or trikona # requires an earlier explicit list
the yoga is strongest during the dasha of either lord
```

The affliction and dignity/placement forms are exact after expansion. The `unless` and dasha
forms record descriptor-only post-filter notes; they are not automatically applied to results.
If CNL is unsupported or ambiguous (`neither planet` without a resolvable explicit list), the
parser must hard-error. Do not drop unknown `unless`, friendship, dasha, or judgement clauses.

### Position — `<subject> in …`

| Query form | Meaning |
|------------|---------|
| `<s> in <sign>` | In a zodiac sign (sidereal) |
| `<s> in <sign> <lo> <hi>` | In a degree range within the sign, e.g. `moon in taurus 0 10` |
| `<s> in <house>` | In a house (1–12). **Vedic**: whole-sign from the Lagna. **KP**: cuspal (Placidus) houses. |
| `<s> in <house> from <operand>` | House counted from another body (default reference = Lagna), e.g. `… in 12 from natal moon` |
| `<s> in <nakshatra>` | In a nakshatra — **27-fold names only** (the 28-fold set is only for `samestar28` / `star28aspects`) |
| `<s> in decanate <n>` (aliases `drekkana`, `dreshkana`, `dec`) | In drekkana `n` (1–3) |
| `<s> in half <n>` (alias `signhalf`) | In sign-half `n` (1–2) |
| `<s> in moolthrikona` (aliases `moolatrikona`, `mt`) | In its moolatrikona |
| `<s> in own` (aliases `ownsign`, `swakshetra`) | In its own sign |
| `<s> in friendly` (aliases `friend`, `friendlysign`, `friendsign`) | In a sign owned by a natural friend |
| `<s> in enemy` (alias `enemysign`) | In a sign owned by a natural enemy |
| `<s> in neutral` (alias `neutralsign`) | In a sign owned by a natural neutral |

### Dignity / state — `<subject> is …`

The `is` is **optional** for these (`saturn is retrograde` ≡ `saturn retrograde`).

| Query form | Meaning |
|------------|---------|
| `<s> is exalted` | Exalted |
| `<s> is debilitated` | Debilitated |
| `<s> is retrograde` | Retrograde (needs speeds) |
| `<s> is malefic` | Functions as a malefic at this moment |
| `<s> is benefic` | Functions as a benefic at this moment |

> There is **no** `combust` or `direct` keyword.
> "Not retrograde" = `not <s> is retrograde`. Own/moolatrikona/friendly/enemy/neutral are **positions** (`in own`, `in friendly`).

### Relations between two planets

| Query form | Meaning |
|------------|---------|
| `<s> with <o>` (aliases `samesign`, `conjunct1`) | Same sign (sign conjunction) |
| `<s> samestar <o>` | Same 27-nakshatra |
| `<s> samestar28 <o>` | Same 28-nakshatra |
| `<s> ahead <o>` | `s` is ahead of `o` in zodiacal order |
| `<s> behind <o>` | `s` is behind `o` |

### Speed

`<s> speed vfast|fast|slow|normal` (aliases: `veryfast`/`vf`, `f`, `s`, `n`/`mean`).

### Aspects

| Query form | Meaning |
|------------|---------|
| `<s> aspects <o>` | Vedic **graha drishti** (sign/rasi aspect, incl. special aspects of Mars 4/8, Jupiter 5/9, Saturn 3/10) |
| `<s> aspects <kind> <o> [within <orb>]` | A specific exact-angle (degree) aspect |
| `<s> degaspects [major|minor|<kind>] <o> [within <orb>]` | Degree aspect; `major`/`minor` = aspect sets; `<kind>` = a named angle; **if omitted, matches any aspect** |
| `<s> conjoins <o> [within <orb>]` (aliases `conjunct`, `conj`) | Degree conjunction within orb |
| `<s> afflicts <o> [within <orb>]` | Malefic degree affliction |
| `<s> star28aspects <o>` | Stellar-28 aspect |

`<kind>` ∈ {`conjunction`, `semisextile`, `semiquintile`, `semisquare`, `sextile`,
`quintile`, `square`, `tredecile`, `trine`, `sesquare`, `biquintile`, `quincunx`,
`opposition`}. `<orb>` is in degrees; if omitted, the search's default orb applies (≈3°, and
the caller can change it via `SearchOptions.defaultOrb`). **`within` only applies to degree
aspects**, not to `aspects <o>` (graha drishti).

> **Spelling matters for `aspects <kind> <o>`.** If the token after `aspects` is a recognised
> aspect kind it becomes a degree aspect; otherwise it is read as the **operand**. So a
> misspelled kind (`aspects trinee moon`) silently becomes graha-drishti to a body named
> `trinee` (which then fails as an unknown planet). Always use canonical kind spellings.

### SBC vedha (system-neutral overlay)

`<s> starvedha <o>` (alias `vedha`) · `<s> signvedha <sign>`.

### KP (any KP form forces the whole query onto a KP chart)

| Query form | Meaning |
|------------|---------|
| `<s> signifies <house>` (alias `signifieshouse`) | Planet signifies a house (1–12) |
| `<s> is sublordof <o>` (or `<s> sublordof <o>`) | `s` is `o`'s KP sub-lord |
| `<s> is subsublordof <o>` | `s` is `o`'s sub-sub-lord |
| `<s> is ruling` (or `<s> rulingplanet`) | `s` is a ruling planet |

### Panchang (standalone — NO subject)

| Query form | Meaning |
|------------|---------|
| `tithi <n>` | Tithi number |
| `karana <n>` | Karana number |
| `yoga <n>` | Yoga number |
| `horai <body>` (alias `hora`) | Hora lord of the moment |
| `kaala <body>` (aliases `kala`, `kaalam`) | Kaala lord of the moment |
| `day <weekday>` (alias `weekday`) | Weekday |
| `daytime day` / `daytime night` | Day vs night portion |

### Changes (boundary crossings — match the instant of transition)

- Subject form: `<s> changes sign|star|nakshatra|pada`.
- Standalone panchang form: `tithi changes`, `yoga changes`, `karana changes`,
 `horai changes`, `kaala changes`.

### Comparison & range (numeric properties)

- Comparison: `<s> <property> <op> <value>` — e.g. `saturn longitude > 280`.
- Range: `<s> <property> in <a>..<b>` — e.g. `sun house in 1..3` (no spaces around `..`).
- `<op>` ∈ `> >= < <= == !=`.
- `<property>` ∈ `longitude`, `speed`, `sign`, `star` (`nakshatra`/`nak`), `pada`, `house`
 (`bhava`), `decanate` (`dec`), `half`. Values are numbers (sign/star/house as their index).

### Aggregates

| Query form | Meaning |
|------------|---------|
| `count(<group> <predicate>) <op> <n>` | Count of group members satisfying the predicate vs `n` |
| `any(<group> <predicate>)` | At least one member (count ≥ 1) |
| `all(<group> <predicate>)` | Every member |

- `<group>` ∈ `benefics`, `malefics`, `planets`.
- `<predicate>` is any subject-led predicate body **without the subject** — it is applied to
 each member. E.g. `count(malefics in 8) >= 2`, `any(benefics aspects lagna)`,
 `all(planets is retrograde)`, `count(planets longitude > 180) >= 5`.
- `count(...)` **requires** a trailing comparison; `any`/`all` do not. Aggregates can be
 negated: `not all(planets is retrograde)`.

### Divisional scope

`in <division> <fact>` evaluates one fact in a varga chart, e.g. `in navamsa jupiter is
exalted`. **The scope binds to a single predicate.** To scope both sides of an `and`, repeat
it: `in navamsa jupiter is exalted and in navamsa moon in aries`.

---

## 5. Translation procedure

Follow these steps for any free-text condition:

1. **Decide the chart model.** If the text describes a *natal* (birth-chart) structure, the
 caller will scan a tiny range at the birth moment and read the single result's trace; you
 still write a normal query. If it describes *transits* relative to birth, use `transit`
 (default) subjects and `natal` for the reference (e.g. Sade Sati).
2. **Decide the system.** If the text mentions KP concepts (sub-lord, sub-sub-lord,
 significators, ruling planets), use those verbs — they auto-switch to KP. Otherwise Vedic.
3. **Identify subjects.** Map each actor to a graha, a dynamic house lord (`10th lord`,
 `lordof10`, `signlordof 10th`), a cusp lord (`starlordof 10th`, `sublordof 10th`,
 `subsublordof 10th`), or a nested derived chain (`starlordof signlordof 10th`).
4. **Map each condition to a predicate** from [§4](#4-predicate-grammar-every-form).
5. **Compose** with `and`/`or`/`not`, parenthesising every `or`-group that is ANDed.
6. **Add divisional scope** (`in navamsa …`) for any condition stated about a varga; repeat it
 per clause.
7. **Handle "both/all of X"** with aggregates or explicit `and` of each actor.
8. **Use sugar when it makes the query clearer**, especially lists, house sets, scoped blocks,
 implicit subject-list quantifiers, `exchanges`, `mutual aspects`, `dignified`, and
 `[malefics] not afflicts [targets]`.
9. **Drop, approximate, or descriptor-tag** anything unsupported, and clearly note what cannot
 be applied automatically.
10. **Validate** against the [checklist](#9-validation-checklist) and vocabulary.

### Required output: complete translation playbook

Do **not** return only a single query string for complex free-text conditions. For any named
yoga, multi-clause rule, conditional exception, natal/transit judgement, KP judgement, or
anything involving house-lords, divisional charts, affliction, dignity, or dasha timing,
produce a complete translation playbook with the sections below.

#### Copyable playbook skeleton

Use this exact structure for complex requests. Fill every section; write `None` only when a
section genuinely does not apply.

````markdown
## Translation Playbook

### 1. Intent And Chart Model
- Condition type:
- System:
- Range model:
- Required caller inputs:

### 2. Assumptions And Resolved Actors
| Role / phrase | How it is resolved | Query token |
|---------------|--------------------|-------------|
| ... | ... | ... |

Unresolved inputs:
- ...

### 3. Clause Inventory
| Free-text clause | Status | Query fragment | Notes |
|------------------|--------|----------------|-------|
| ... | exact / mechanical / approximation / manual/post-filter / unsupported | `...` or N/A | ... |

### 4. Query Variants
#### Best-effort full query (runnable / template)
```text
...
```

#### Strict/core query (runnable / template)
```text
...
```

#### Diagnostic query (runnable / template)
```text
...
```

### 5. Execution Recipe
```swift
...
```

### 6. Explainability And Report Plan
- Plan:
- Results:
- Trace:
- Fact traces:
- Closeness:
- Boundaries:
- Report:

### 7. Manual/Post-Filter Plan
- ...

### 8. Confidence
Confidence: NN%
Reason:
````

When a query variant contains placeholders like `<L9>`, `<house-sign>`, or `<target>`, label
it **template only — not valid DSL** immediately above the code block.

#### 1. Intent and chart model

State what is being searched:

- **Condition type**: natal yoga, transit condition, KP condition, panchang condition, search
 over time, or single-chart diagnostic.
- **System**: Vedic by default, KP if KP verbs are used, SBC as an overlay when vedha is used.
- **Range model**: for natal yogas, explain that the caller should run a one-step search at
 the birth moment (or directly evaluate one chart for failure traces); for transit searches,
 explain the time range and step size assumptions.
- **Required caller inputs**: birth moment/place, natal moment if `natal` operands are used,
 orb, chart system, and any divisional chart requirement. House-lords can be resolved
 dynamically from the chart with operands like `10th lord`.

#### 2. Assumptions and unresolved inputs

List every assumption. Never hide unresolved astrology inside a query.

- If the text says "9th lord", "10th lord", "lord of the ascendant", etc., use dynamic
 operands (`9th lord`, `10th lord`, `1st lord`) instead of inventing concrete planets.
- If concrete resolution is useful for explanation, show a small resolution table:
 `role -> sign/house -> lord -> query token`.
- If an exchange/parivartana clause is present, prefer the dynamic identity form:
 `10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord`.
 You may also write explicit sign facts when the exchanged signs are already known.

#### 3. Clause inventory table

For each free-text clause, produce a row with:

| Column | Required content |
|--------|------------------|
| `Free-text clause` | The original condition phrase |
| `Status` | `exact`, `mechanical`, `approximation`, `manual/post-filter`, or `unsupported` |
| `Query fragment` | The exact DSL fragment, or `N/A` if no fragment exists |
| `Notes` | Semantics, caveats, repeated scope, required post-filter, or assumptions |

Use these status meanings:

- `exact`: the DSL captures the stated condition directly.
- `mechanical`: the DSL captures the objective part, but not the judgement exception.
 Example: `afflicts` can screen malefic contact, and CNL can record an `unless` exception as
 metadata, but the engine does not automatically apply that exception to result intervals.
- `approximation`: a close proxy, clearly not identical. Example: combustion via
 `conjoins sun within 8`.
- `manual/post-filter`: the search can produce candidates, but external Swift/domain logic
 must decide the clause.
- `unsupported`: do not encode it; report it.

#### 4. Query variants

Produce more than one query when useful:

- **Best-effort full query**: the most complete runnable query the DSL can honestly express.
 Include all exact/mechanical clauses and explicitly omit unsupported judgement.
- **Strict/core query**: the smallest query for the defining condition. Useful when the full
 query is very restrictive or mostly fails.
- **Diagnostic query**: a focused query for explaining why a chart fails or passes. This is
 often shorter than the full query so the trace is readable.
- **Template query**: only when required actors or values truly cannot be expressed/resolved.
 House-lords normally do **not** require templates; use `10th lord` / `lordof10`.

Rules for query variants:

- Always parenthesise any `or` group that is ANDed with other clauses.
- Use canonical tokens from this file; do not use prose words inside the query.
- Repeat divisional scope for every scoped predicate: `in navamsa jupiter is exalted and
 in navamsa moon in aries`.
- For negated divisional facts, write `not in navamsa moon is debilitated`, **not**
 `in navamsa not moon is debilitated`.
- For house sets like Kendra/Trikona, prefer sugar:
 `x in kendraOrTrikona`, or enumerate when showing the fully expanded canonical form:
 `(x in 1 or x in 4 or x in 5 or x in 7 or x in 9 or x in 10)`.

#### 5. Execution recipe

Show how to run the query through `SearchSystem`.

For a natal yoga:

```swift
let system = SearchSystem(options: SearchOptions(mode: .scan, step: .minutes(1)))
let birth = Moment(YYYY, MM, DD, hh, mm, ss, place)
let end = birth.addSeconds(60)
let x = try await system.run(query, from: birth, to: end)
```

For a transit search:

```swift
let system = SearchSystem(options: SearchOptions(mode: .auto, step: .hours(6)))
let x = try await system.run(query, from: start, to: end)
```

If a query is expected to fail and the user needs a failure explanation, explain that
`SearchSystem.run(...)` only returns traces for **matched intervals**. To inspect a failed
single chart, evaluate the parsed expression directly:

```swift
let ctx = SearchContext(transit: VedicChart(VedicCalc().generate(for: moment)), moment: moment)
let outcome = try PegexQueryParser().parse(query).evaluate(ctx)
print(outcome.matched)
print(SearchTraceReport.tree(outcome.trace, indent: 0).joined(separator: "\n"))
```

#### 6. Explainability and report plan

Tell the caller which output to inspect and why:

- `system.plan(query)` / `x.plan`: parsed AST, strategy, system, required bodies, and whether
 houses/speeds/panchang/divisional/natal data is needed. For sugared queries, also inspect
 readable `expandedQuery`, flattened `canonicalQuery`, `expansionSteps`, `expansionNotes`,
 and descriptor-only `postFilterDescriptors`.
- `x.results`: matched intervals, message, duration, rank.
- `x.traceText()`: readable tree for each matched interval.
- `x.traces`: structured `ExpressionTrace` trees for custom UI.
- `x.factTraces`: leaf-level `FactTrace` data (`subject`, `predicate`, `expected`,
 `observed`, `matched`, `source`, `closeness`, `explanation`).
- `x.closenesses`: peak/average/start/end closeness over the interval.
- `x.boundaries`: why each interval opened and ended.
- `x.report(showTrace: true)`: `QuerySearchReport` for Markdown/HTML output.

For complex examples, include small sample output blocks or describe exactly what the trace
should prove (e.g. "D9 leaves should show Navamsa signs", "raw fact trace for a negated fact
will be `matched=false`, while the enclosing `NOT` node matches").

Minimum output examples to include when the user asks for detailed explainability:

```text
plan:
Query: <query>
AST: <parsed expression>
Strategy: scan|analytic|auto
System: vedic|kp
Bodies: <required bodies>
Needs: houses=<bool> speeds=<bool> panchang=<bool> sunrise=<bool> divisional=<n> natal=<bool>
```

```text
results:
#1 start=<YYYY-MM-DD HH:mm> end=<YYYY-MM-DD HH:mm> durationDays=<n> rank=1
message=<human match summary>
```

```text
traceText:
#1 — <start> → <end>
 Start: <why interval opened>
 End: <why interval ended or held>
 ✓/✗ AND [NN%]
 ✓/✗ <predicate> [NN%]: <subject> expected <X>, got <Y>
 ↳ <explanation>
```

```text
factTraces:
predicate=<predicate>
subject=<subject>
expected=<expected>
observed=<observed>
matched=<raw un-negated fact result>
source=transit|natal
closeness=<NN% or binary>
explanation=<one-line reason>
```

```text
closeness:
peak.moment=<moment>
peak.score=<NN%>
average=<NN%>
atStart=<NN%>
atEnd=<NN%>
```

```text
boundaries:
rank=<n>
start=Matched: <reason>
end=Held while: <reason> | Ended: <reason>
```

```text
report:
QuerySearchReport(queryText: <query>, results: <count>, showTrace: true)
render with report.markdown() or report.html(mode: .visual)
```

#### 7. Manual judgement and post-filter plan

For unsupported or judgement-heavy clauses, state how to handle them after the search:

- dasha periods -> compute with the dasha subsystem, then intersect with search intervals.
- conditional affliction exceptions -> run a mechanical affliction screen or candidate query,
 then inspect lordship/friendship/exaltation externally.
- friendly/enemy/neutral sign dignity -> exact with `in friendly`, `in enemy`, or `in neutral`.
- named yoga catalogue -> decompose into predicates; do not invent `gajakesari` or
 `dharmakarmadhipati` tokens.

#### 8. Final confidence statement

End the playbook with a concise confidence assessment:

- **100% within current DSL** only if every encoded clause is valid, every unsupported clause
 is explicitly listed, required assumptions are named, and the query variants are marked as
 runnable vs. templates.
- Use a lower percentage if the chart model is ambiguous, a required value truly cannot be
 represented, or major conditions require manual post-filtering. Unknown house-lords alone
 are **not** a limitation because `9th lord` / `10th lord` resolve dynamically.

---

## 6. Vocabulary tables

### Bodies

`sun`(su) · `moon`(mo/moo) · `mars`(ma/mar) · `mercury`(me/mer/merc) · `jupiter`(ju/jup/jupi) ·
`venus`(ve/ven) · `saturn`(sa/sat) · `rahu`(ra/rah) · `ketu`(ke/ket/kethu) ·
`lagna`(la/lag/ascendant/asc) · `uranus`(ur/ura) · `neptune`(ne/nep) · `pluto`(pl/plu).

### Signs

`aries`(ari/sign1) `taurus`(tau/sign2) `gemini`(gem/sign3) `cancer`(can/sign4) `leo`(sign5)
`virgo`(vir/sign6) `libra`(lib/sign7) `scorpio`(sco/sign8) `sagittarius`(sag/sign9)
`capricorn`(cap/sign10) `aquarius`(aqu/sign11) `pisces`(pis/sign12).

### Nakshatras (27)

`aswini bharani krittika rohini mrigasira ardra punarvasu pushyami ashlesha makha pphalguni
uphalguni hastam chitra swati visakha anuradha jyeshtha moola pashada uashada sravana
dhanishta shatabisha pbhadra ubhadra revathi` — also `star1`…`star27`. The 28-fold set
(`samestar28`/`star28aspects`) inserts `abhijita` as star 22.

### Houses

`1`…`12`, or `1st`/`2nd`/…/`12th`, or `house1`…`house12`.

### Divisional charts

`rasi`(d1) `hora`(d2) `drekkana`(d3) `chaturthamsa`(d4) `panchamsa`(d5) `shashthamsa`(d6)
`saptamsa`(d7) `ashtamsa`(d8) `navamsa`(d9) `dasamsa`(d10) `rudramsa`(d11) `dwadasamsa`(d12)
`shodasamsa`(d16) `vimsamsa`(d20) `chaturvimsamsa`(d24) `nakshatramsa`(d27) `trimsamsa`(d30)
`khavedamsa`(d40) `akshavedamsa`(d45) `shashtyamsa`(d60) `ashtottaramsa`(d108) `nadiamsa`(d150).
Each accepts the `d9` / `d-9` short forms.

### Weekdays

`sunday monday tuesday wednesday thursday friday saturday` (and `sun mon tue wed thu fri sat`).

### Other enumerations

- **Speed classes**: `vfast`, `fast`, `slow`, `normal`.
- **Comparison ops**: `>` `>=` `<` `<=` `==` `!=`.
- **Properties**: `longitude speed sign star pada house decanate half`.
- **Groups**: `benefics malefics planets`.
- **Dignity states**: `exalted debilitated retrograde malefic benefic`.
- **Dignity positions**: `own moolatrikona friendly enemy neutral`.
- **Aspect kinds**: `conjunction semisextile semiquintile semisquare sextile quintile square
 tredecile trine sesquare biquintile quincunx opposition` (+ `major`/`minor` sets).

---

## 7. Semantics & gotchas

- **`with` is sign-conjunction, not house-conjunction.** To require two planets together *in a
 specific house*, add house clauses: `a with b and a in 10`.
- **`aspects` = rasi graha drishti**; for an exact angular aspect use `conjoins`/`degaspects`/
 `aspects <kind>` with `within`.
- **Mutual aspect** is two clauses: `a aspects b and b aspects a`.
- **`signlordof`/`starlordof` are lords of a *planet's* sign/star**, never of a house number.
- **House model depends on the system**: `in <house>` is whole-sign from the Lagna in Vedic,
 but cuspal (Placidus) under KP. `in <house> from <ref>` counts whole signs from `<ref>`
 (default `<ref>` = Lagna).
- **KP auto-switch is global**: one KP verb makes the *entire* query evaluate on a KP chart,
 including its non-KP clauses.
- **Divisional scope binds to one predicate only**; repeat `in <div>` per clause.
- **Retrograde / speed predicates require speeds**; the engine includes them automatically when
 such a predicate is present. Nodes (Rahu/Ketu) and the Sun/Moon never go retrograde.
- **`within N` is degrees and only for degree aspects.**
- **Number values** in comparisons use indices (sign 1–12, star 1–27, house 1–12, pada 1–4).
- **Unknown words throw** a `FactParseError` with a Levenshtein "did you mean" suggestion — so
 prefer canonical spellings from [§6](#6-vocabulary-tables).
- **Sugar/CNL failures throw** `QuerySugarError`; do not catch and reinterpret them as a
 best-effort query. Fix the unsupported phrase, unknown `unless`, empty list, bare subject
 list, placeholder, or sugar/domain alias collision.

---

## 8. NOT expressible — and workarounds

These appear constantly in classical yoga descriptions but the DSL **cannot** state them
directly. Recognise them and either approximate or tell the user.

| Concept | Why not | Workaround |
|---------|---------|------------|
| **Named yoga catalogue** ("Gajakesari", "Dharma Karmadhipati") | No yoga catalog. | Decompose into the underlying position/aspect/dignity predicates. Concrete helper macros such as `x exchanges y`, `x mutual aspects y`, and `x dignified` are supported sugar, not a yoga catalogue. |
| **"Conjunct together in a house"** | `with` is same-sign only. | `a with b and a in <house>`. |
| **Unsupported free-form English** | CNL templates are finite. | Use exact DSL/sugar. `neither [a, b] is afflicted` is supported; unknown prose hard-errors. |
| **Combustion** | No such state keyword. | Approximate combust via `a conjoins sun within 8`. Friendly/enemy/neutral sign dignity is supported as position syntax: `a in friendly`, `a in enemy`, `a in neutral`. |
| **Dasha / planetary-period conditions** | Dasha is a separate subsystem, not searchable here. | Compute the dasha separately; the query layer only finds chart conditions over time. |
| **Conditional exceptions** such as "unless the malefic owns a friendly/exalted house" | Search can keep the instruction as descriptor metadata, but does not apply it automatically. | Use `neither [a, b] is afflicted unless the malefic owns a friendly house` when you need the descriptor; apply the exception externally. |
| **Functional benefic/malefic per a specific lagna** | `is benefic`/`is malefic` use the engine's own rule. | Use the built-in `benefic`/`malefic`, or name planets explicitly. |

---

## 9. Validation checklist

Before returning a translation playbook, confirm:

- [ ] Every word is in the [vocabulary](#6-vocabulary-tables) or is a number/operator.
- [ ] Every `or`-group ANDed with another term is **parenthesised**.
- [ ] Each subject is a graha, a derived lord of a *named planet*, or (inside an aggregate) a group.
- [ ] `count(...)` has a trailing `<op> <n>`; `any`/`all` do not.
- [ ] `within N` is used only on degree aspects (`conjoins`/`degaspects`/`aspects <kind>`/`afflicts`).
- [ ] Divisional scope (`in <div>`) is repeated for every clause that needs it.
- [ ] Ranges use `a..b` with no spaces; comparison ops are one of `> >= < <= == !=`.
- [ ] You used supported house-lord operands (`10th lord`, `lordof10`, `signlordof 10th`) instead of pre-resolving unless explanation requires it.
- [ ] You used supported sugar where appropriate (`x exchanges y`, `x mutual aspects y`, `x dignified`, house sets, lists, implicit subject-list quantifiers), and did not invent unsupported combust or yoga-name predicates.
- [ ] Any descriptor-only post-filter (`unless ...`, dasha timing) is explicitly labelled as not automatically applied.
- [ ] If any condition was dropped/approximated, you listed it explicitly to the user.
- [ ] You included a clause inventory table for any complex/named condition.
- [ ] You marked every query variant as runnable or as a non-runnable template requiring substitution.
- [ ] You included an execution recipe (`SearchSystem.run` for matched intervals, direct expression evaluation for failed single-chart diagnostics).
- [ ] You included an explainability/report plan: `plan`, `results`, `traceText`, `factTraces`, `closenesses`, `boundaries`, and `report(showTrace:)` when relevant.

---

## 10. Free-text → query patterns

| Free text | Query |
|-----------|-------|
| "Moon in Aries and Saturn not retrograde" | `moon in aries and not saturn is retrograde` |
| "Jupiter and Venus both aspect the Moon, no malefic does" | `(jupiter aspects moon and venus aspects moon) and not (mars aspects moon or saturn aspects moon)` |
| "Mars and Saturn in close conjunction, both direct" | `mars conjoins saturn within 1 and not mars is retrograde and not saturn is retrograde` |
| "At least two malefics in the 8th, a benefic in the 1st" | `count(malefics in 8) >= 2 and any(benefics in 1)` |
| "Jupiter exalted in the navamsa and aspecting the Moon" | `in navamsa jupiter is exalted and jupiter aspects moon` |
| "Saturn transiting 12/1/2 from the natal Moon" (Sade Sati) | `transit saturn in 12 from natal moon or transit saturn in 1 from natal moon or transit saturn in 2 from natal moon` |
| "The lord of the Moon's sign is exalted" | `signlordof moon is exalted` |
| "Ekadashi on a Thursday in Jupiter's hora" | `tithi 11 and day thursday and horai jupiter` |
| "Saturn signifies the 7th (KP)" | `saturn signifies 7` |
| "Neither 9th nor 10th lord is afflicted" | `neither [9th lord, 10th lord] is afflicted` |

### Worked decomposition — *Dharma Karmadhipati Yoga*

The text: *9th-lord and 10th-lord conjunct or in sign-exchange; both in kendra/trikona;
(advanced) mutual aspect; no malefic affliction; both dignified (exalted/own/friendly, not
debilitated); the same strength holds in D9; results are strongest in the dasha of the 9th or
10th lord.*

A correct answer is a **playbook**, not just a query:

#### Intent and chart model

- Condition type: **natal Vedic yoga**.
- Execution model: one-step scan at the birth moment for matched intervals, or direct
 expression evaluation for a failed-chart trace.
- Required caller input: birth moment/place. The query can resolve `9th lord` and `10th lord`
 dynamically from the chart.

#### Assumptions / resolved actors

Use dynamic house-lord operands in the runnable query. If the chart has Libra Lagna (as in
the Gandhi sample), the trace will resolve:

| Role | House sign | Lord | Query token |
|------|------------|------|-------------|
| 9th lord | Gemini | Mercury | `mercury` |
| 10th lord | Cancer | Moon | `moon` |

#### Clause inventory

| Free-text clause | Status | Query fragment | Notes |
|------------------|--------|----------------|-------|
| 9L and 10L conjunct / same house | exact | `9th lord with 10th lord` | `with` means same sidereal sign; add house clauses if a specific house is required. |
| 9L and 10L exchange signs | exact | `10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord` | Dynamic parivartana without pre-resolving signs. |
| Mutual aspect | exact | `9th lord aspects 10th lord and 10th lord aspects 9th lord` | `aspects` is one-directional graha drishti. |
| Both in Kendra/Trikona | exact but verbose | `(9th lord in 1 or 9th lord in 4 or 9th lord in 5 or 9th lord in 7 or 9th lord in 9 or 9th lord in 10)` and the same for 10L | Enumerate 1/4/5/7/9/10. |
| Not debilitated | exact | `not 9th lord is debilitated and not 10th lord is debilitated` | Negation wraps the dignity fact. |
| Exalted / own / moolatrikona / friendly dignity | exact | `(9th lord is exalted or 9th lord in own or 9th lord in moolatrikona or 9th lord in friendly)` and the same for 10L | Friendly-sign uses natural friendship to the current sign lord. |
| D9 non-debilitation | exact | `not in navamsa 9th lord is debilitated and not in navamsa 10th lord is debilitated` | Correct order is `not in navamsa ...`; never `in navamsa not ...`. |
| No malefic affliction | mechanical | `not mars afflicts 9th lord ...` | The conditional exception about malefics owning friendly/exalted houses is post-filter/manual. |
| Dasha of 9L/10L | manual/post-filter | N/A | Compute dasha separately and intersect with search results. |

#### Best-effort full query (runnable after lord/sign resolution)

```text
(
 9th lord with 10th lord
 or (10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord)
 or (9th lord aspects 10th lord and 10th lord aspects 9th lord)
)
and (9th lord in 1 or 9th lord in 4 or 9th lord in 5 or 9th lord in 7 or 9th lord in 9 or 9th lord in 10)
and (10th lord in 1 or 10th lord in 4 or 10th lord in 5 or 10th lord in 7 or 10th lord in 9 or 10th lord in 10)
and not 9th lord is debilitated and not 10th lord is debilitated
and (9th lord is exalted or 9th lord in own or 9th lord in moolatrikona or 9th lord in friendly)
and (10th lord is exalted or 10th lord in own or 10th lord in moolatrikona or 10th lord in friendly)
and not in navamsa 9th lord is debilitated and not in navamsa 10th lord is debilitated
and not mars afflicts 9th lord and not saturn afflicts 9th lord and not rahu afflicts 9th lord and not ketu afflicts 9th lord
and not mars afflicts 10th lord and not saturn afflicts 10th lord and not rahu afflicts 10th lord and not ketu afflicts 10th lord
```

#### Template query (not runnable until placeholders are substituted)

Use this only when the lords/signs are not yet resolved:

**TEMPLATE ONLY — NOT VALID DSL UNTIL EVERY `<...>` PLACEHOLDER IS REPLACED. Do not pass
this block to `SearchSystem` as-is.**

```text
(
 <L9> with <L10>
 or (<L9> in <10th-lord-sign> and <L10> in <9th-lord-sign>)
 or (<L9> aspects <L10> and <L10> aspects <L9>)
)
and (<L9> in 1 or <L9> in 4 or <L9> in 5 or <L9> in 7 or <L9> in 9 or <L9> in 10)
and (<L10> in 1 or <L10> in 4 or <L10> in 5 or <L10> in 7 or <L10> in 9 or <L10> in 10)
...
```

Clearly mark this as **not valid DSL** until placeholders are replaced.

#### Execution and explainability plan

For a natal yoga:

```swift
let system = SearchSystem(options: SearchOptions(mode: .scan, step: .minutes(1)))
let end = birth.addSeconds(60)
let x = try await system.run(query, from: birth, to: end)
```

Tell the user to inspect:

- `x.plan` to confirm `System: vedic`, required bodies, houses, divisional requirements.
- `x.results` for the matched one-step interval.
- `x.traceText()` for the boolean tree.
- `x.factTraces` for each leaf's `subject`, `expected`, `observed`, and raw `matched`.
- `x.closenesses` for peak/average/start/end score.
- `x.boundaries` for why the match opened/closed.
- `x.report(showTrace: true)` for Markdown/HTML.

If the full query returns no matches but the user needs to know why, evaluate the expression
directly on the birth chart and render `SearchTraceReport.tree(...)`.

#### Manual/post-filter items to report

Always state these explicitly:

- friendly/enemy/neutral sign dignity is exact with `in friendly`, `in enemy`, or `in neutral`;
- the compound "unless malefic owns friendly/exalted houses" exception is post-filter/manual unless a query-sugar layer lowers it explicitly;
- dasha timing is outside search and must be computed with the dasha subsystem;
- the runnable query depends on correct house-lord/sign resolution for the specific chart.

---

## 11. Grammar summary (EBNF-ish)

The sugar layer runs before this canonical grammar. Lists, house sets, scoped blocks,
`exchanges`, `mutual aspects`, `dignified`, natural negation, and finite CNL templates lower
into the canonical forms below. User-facing `expandedQuery` may keep scoped braces such as
`in navamsa { ... }` for clarity; `canonicalQuery` is the fully flattened parser input.

```
query = orExpr
orExpr = andExpr ("or" andExpr)*
andExpr = notExpr ("and" notExpr)*
notExpr = "not" notExpr | atom
atom = "(" orExpr ")" | aggregate | scoped | predicate
scoped = "in" division predicate
aggregate = ("count" "(" group predBody ")" cmpOp int)
 | (("any" | "all") "(" group predBody ")")
predicate = standalone | subject predBody
standalone = ("tithi"|"karana"|"yoga") (int | "changes")
 | ("horai"|"hora"|"kala"|"kaala"|"kaalam") (body | "changes")
 | ("day"|"weekday") weekday
 | "daytime" ("day"|"night")
subject = ["transit"|"natal"] (lordChain | houseDerived | body)
lordChain = ("signlordof"|"starlordof"|"sublordof"|"subsublordof") subject
houseDerived = house ("lord"|"signlord"|"starlord"|"sublord"|"subsublord")
 | ("lordof"|"houselordof"|"signlordof"|"starlordof"|"sublordof"|"subsublordof") house
group = "benefics" | "malefics" | "planets"
predBody = "in" posTarget
 | ["is"] state
 | ("with"|"samesign"|"samestar"|"samestar28"|"ahead"|"behind") subject
 | "speed" speedClass
 | "aspects" subject (* graha drishti *)
 | "aspects" aspectKind subject ["within" number]
 | "degaspects" [aspectMode] subject ["within" number]
 | ("conjoins"|"conjunct"|"conj") [aspectMode] subject ["within" number]
 | "afflicts" [aspectMode] subject ["within" number]
 | "star28aspects" subject
 | ("vedha"|"starvedha") subject | "signvedha" sign
 | "signifies" int (* KP *)
 | "changes" ("sign"|"star"|"nakshatra"|"pada")
 | property cmpOp number (* comparison *)
 | property "in" number ".." number (* range *)
posTarget = sign [number number] | nakshatra | house ["from" subject]
 | "decanate" int | "half" int | "moolthrikona" | "own"
 | "friendly" | "enemy" | "neutral"
state = "exalted"|"debilitated"|"retrograde"|"malefic"|"benefic"
 | "ruling"|"sublordof" subject|"subsublordof" subject (* KP *)
aspectMode = "major" | "minor" | aspectKind
cmpOp = ">" | ">=" | "<" | "<=" | "==" | "!="
```

*This grammar is descriptive; the authoritative parser lives in `src/search/grammar/`.
For human usage and the full trace/closeness model, see `README.md` and `CUSTOMISE.md`.*
