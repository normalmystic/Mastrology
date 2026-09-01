# PP Transit PDF Example Fixtures

This file documents `PPTransitSamples+PDFExamples.swift`, the golden fixture catalog for P.V.R. Narasimha Rao's Pushya-paksha transit PDF examples.

The fixture file is intentionally data-heavy. It encodes all PDF examples (`Ex1` through `Ex41`) as runnable `PPTransitSample` values so tests and reports can exercise the PP transit engine with the same anchor moments, divisional longitudes, contacts, and conclusions described in the PDF.

## Purpose

`PPTransitSamples+PDFExamples.swift` is not an algorithm implementation. It is the authority-backed example corpus used to validate and demonstrate the analysis engine.

It is expected to:

- Preserve the PDF's birth data, event data, anchor dates, anchor planets, rasi longitudes, divisional longitudes, contacted natal points, roles, and conclusions.
- Document known source issues, such as PDF typos, rounded rasi positions, loose orbs, or event/anchor year mismatches.
- Keep finance as a separate event domain where the PDF switches from D-10 career analysis to D-2 hora analysis.
- Provide runnable examples for `PPTransitSystem.explain(...)` and report generation.
- Support test assertions in `tests/analysis/PPTransitRunnableSamplesTests.swift`.

## Important Rule

The printed PDF rasi longitudes are often rounded to the nearest minute, while the PDF/JHora divisional longitudes may have been computed from more precise internal longitudes. Because of that, a fixture's `transitDivLongitudes` field is treated as the PDF/JHora golden value for known-anchor explain mode.

Tests verify contact geometry using the encoded divisional longitudes, not by blindly deriving every divisional longitude from the rounded rasi string.

## Top-Level Structure

The extension exposes one main collection:

```swift
public extension PPTransitSamples {
    static var allPDFExamples: [PPTransitSample] { ... }
}
```

`PPTransitSamples.all` points to `allPDFExamples`, so callers and tests can iterate the entire PDF corpus.

Expected shape:

- `allPDFExamples.count == 41`
- IDs are ordered exactly as `Ex1`, `Ex2`, ..., `Ex41`
- Multi-event examples stay under one sample:
  - `Ex15` contains Sachin Tendulkar's eight sub-events.
  - `Ex39` contains four George W. Bush rectification events.
  - `Ex40` contains five Indira Gandhi rectification events.

## Place Constants

The fixture defines reusable `Place` constants:

```swift
static let pondicherry = Place(...)
static let mumbai = Place(...)
static let newHaven = Place(...)
```

Each place captures:

- `name`: Human-readable location name from the PDF.
- `longitude`: East-positive decimal longitude.
- `latitude`: North-positive decimal latitude.
- `timezoneAbbr` or `timezoneOffsetHours`: The local time basis used by the PDF birth data.

Use `timezoneAbbr: "IST"` for Indian standard time examples. Use `timezoneOffsetHours` for fixed historical offsets such as Honolulu UTC-10, EDT UTC-4, or Calcutta LMT.

Expected:

- Do not replace fixed-offset examples with modern timezone identifiers unless the PDF explicitly uses them.
- Keep coordinates in decimal degrees, converted from PDF notation such as `81e08, 16n10`.

## `PPTransitSample`

Defined in `PPTransitSamples.swift`.

```swift
public struct PPTransitSample {
    public let id: String
    public let title: String
    public let birth: BirthInput
    public let events: [PPTransitSampleEvent]
    public let sourceIssue: String?
    public let rectification: RectificationExpectation?
}
```

### `id`

The PDF example ID, such as `"Ex7"` or `"Ex40"`.

Expected:

- Must match the PDF numbering.
- Must be unique.
- Must preserve corpus order.

### `title`

Short human-readable title for the example, usually the PDF heading.

Examples:

- `"Marriage"`
- `"Academic Distinction"`
- `"George W Bush Rectification"`

### `birth`

The native's birth data as a `BirthInput`.

Expected:

- Use the exact date/time/place given in the PDF.
- If the PDF gives seconds, encode seconds.
- If the PDF gives a rectified or candidate birth time, encode the stated sample time and use `rectification` for the expected final window.

### `events`

One or more `PPTransitSampleEvent` rows.

Expected:

- Most examples have one event.
- `Ex15`, `Ex39`, and `Ex40` have multiple events.
- Every event must have at least one anchor.

### `sourceIssue`

Optional note documenting a PDF inconsistency or special data-quality condition.

Use this when:

- The PDF has a typo that must be corrected for the geometry to make sense.
- The printed rasi longitude and divisional longitude cannot be reconciled from rounded values.
- The contact is deliberately looser than the default 3 deg orb.
- The event year and anchor year disagree in the PDF.

Expected:

- Do not silently correct PDF issues. Put the corrected data in the fixture and explain it here.

### `rectification`

Optional `RectificationExpectation`, used for Ex39-Ex41.

Expected:

- Present for rectification examples.
- Absent for ordinary explain examples.

## `RectificationExpectation`

Defined in `PPTransitSamples.swift`.

```swift
public struct RectificationExpectation {
    public let favoredLagna: String
    public let chart: DivisionalChart
    public let window: String
    public let rationale: String
}
```

### `favoredLagna`

The lagna or lagna combination favored by the PDF's rectification reasoning.

Examples:

- `"Gemini"`
- `"Aries D-10 / Leo D-7"`
- `"Pisces"`

### `chart`

The primary divisional chart used for the rectification conclusion.

Examples:

- `Ex39`: `.dasamsaJHora`
- `Ex40`: `.dasamsaJHora` as the primary chart, with D-9 and D-7 event checks encoded in events.
- `Ex41`: `.vimsamsa`

### `window`

The expected birth-time window stated by the PDF.

Examples:

- `"after 7:25:20 am"`
- `"between 10:47:20 pm and 10:50:20 pm"`
- `"before 5:09:42 am"`

### `rationale`

Short explanation of why the lagna/window is preferred.

Expected:

- Mention the relevant varga and event logic.
- Keep it human-readable for reports and tests.

## `PPTransitSampleEvent`

Defined in `PPTransitSamples.swift`.

```swift
public struct PPTransitSampleEvent {
    public let label: String?
    public let eventMoment: Moment
    public let eventType: EventType
    public let principle: AnchorPrinciple
    public let anchors: [ExpectedAnchor]
    public let conclusion: String
}
```

### `label`

Optional sub-event label.

Expected:

- Use `nil` for single-event examples.
- Use values like `"Event 1"` for multi-event examples.

### `eventMoment`

The event date from the PDF, represented as a `Moment`.

Expected:

- Use noon when the PDF only gives a date or approximate month/day.
- Use a representative date when the PDF only gives a month, and keep any ambiguity in `sourceIssue` or `conclusion`.
- The analysis engine uses known anchors for these fixtures, so eventMoment is mainly for report context and anchor-window semantics.

### `eventType`

The event domain.

Examples:

- `.marriage`
- `.progeny`
- `.career`
- `.finance`
- `.spiritual`
- `.power`
- `.accident`

Expected:

- Use `.finance` for D-2 wealth/gain examples, not `.career`.
- Use `.abroad` for relocation/foreign travel examples.
- Use `.vehicles` only for vehicle-specific readings if the event is not primarily injury/accident. Current accident examples use `.accident`.

### `principle`

Which PP transit principle the PDF is demonstrating:

- `.stationary`: Principle 1, stationary transit.
- `.mutualAspect`: Principle 2, exact conjunction/trine/seventh transit.
- `.eclipse`: Reserved for eclipse-anchor examples; the PDF mentions eclipses as possible anchors but does not include a worked eclipse example.

### `anchors`

One or more `ExpectedAnchor` values. These are the actual anchor moments the PDF uses for the event.

Expected:

- Stationary examples usually have one anchor with one body.
- Mutual-aspect examples have one anchor with two bodies.
- Rectification events may have multiple anchors.

### `conclusion`

Short PDF-style conclusion for the event.

Expected:

- State the activated transit signature and the event domain.
- Keep it concise; detailed prose belongs in reports.

## `ExpectedAnchor`

Defined in `PPTransitSamples.swift`.

```swift
public struct ExpectedAnchor {
    public let date: Moment
    public let kind: AnchorKind
    public let bodies: [GrahaId]
    public let rasiLongitudes: [String]
    public let varga: DivisionalChart
    public let transitDivLongitudes: [String]
    public let contacts: [ExpectedContact]
}
```

### `date`

The PDF anchor date.

Expected:

- Use the date of station, exact conjunction, exact trine, or exact opposition.
- Use noon if the PDF does not provide a clock time.

### `kind`

The anchor kind:

- `.stationary`: A planet is stationary.
- `.conjunction`: Two bodies are at exact 0 deg separation.
- `.trine120`: Two bodies are at exact 120 deg separation.
- `.opposition180`: Two bodies are at exact 180 deg separation.
- `.trine240`: Two bodies are at exact 240 deg separation.
- `.solarEclipse`, `.lunarEclipse`: Supported by the engine but not used in this PDF fixture file.

Expected:

- Match the PDF description.
- For "samasaptaka", use `.opposition180`.
- For exact trines, use `.trine120` or `.trine240` based on the directed separation implied by the rasi positions.

### `bodies`

The transiting body or bodies involved in the anchor.

Expected:

- One body for `.stationary`.
- Two bodies for mutual-aspect anchors.
- Order must correspond to `rasiLongitudes` and `transitDivLongitudes`.

### `rasiLongitudes`

The PDF-stated rasi longitudes as compact strings.

Format:

```text
<degree><sign><minute>
```

Examples:

- `"7Aq42"`
- `"21Li09"`
- `"0Ta34"`

Sign abbreviations:

- `Ar`, `Ta`, `Ge`, `Cn`, `Le`, `Vi`, `Li`, `Sc`, `Sg`, `Cp`, `Aq`, `Pi`

Expected:

- Preserve the PDF's printed rasi longitude unless a known typo is documented in `sourceIssue`.
- These values may be rounded and are not always sufficient to reproduce the printed divisional longitude exactly.

### `varga`

The divisional chart used for the event.

Examples:

- `.navamsa` for marriage.
- `.saptamsa` for progeny.
- `.dasamsaJHora` for career/power/fame in JHora/PVR PP-transit examples.
- `.chaturthamsa` for residence/abroad.
- `.shodasamsa` for vehicles/accidents.
- `.vimsamsa` for spiritual experiences.
- `.chaturvimsamsa` for education.
- `.horaParivrittiDwaya` for finance.
- `.rasi` for D-1 bodily/physical examples.

Expected:

- Match the PDF's chart of interest.
- Use D-2 finance separately when the PDF switches domains.

### `transitDivLongitudes`

The PDF/JHora divisional longitudes of the transiting anchor body or bodies.

Expected:

- Same order as `bodies`.
- Treated as golden fixture values.
- Passed into known-anchor explain runs through `AnchorMoment.divisionalLongitudes`.

Why this exists:

- The PDF often prints rounded rasi longitudes but divisional longitudes that appear to come from more precise internal values.
- Tests therefore validate contacts using this field.

### `contacts`

The expected natal contacts made by the anchor bodies.

Expected:

- At least one contact per anchor.
- Multiple contacts are used when both transiting bodies hit the same natal point or when one anchor hits multiple natal points.

## `ExpectedContact`

Defined in `PPTransitSamples.swift`.

```swift
public struct ExpectedContact {
    public let transitBody: GrahaId
    public let natalPoint: String
    public let natalDivLongitude: String
    public let aspect: ParashariAspectKind
    public let natalRole: String
    public let orbOverride: Degree?
}
```

### `transitBody`

The transiting body making the contact.

Expected:

- Must appear in the parent `ExpectedAnchor.bodies`.

### `natalPoint`

Human-readable natal point label.

Examples:

- `"Mars"`
- `"Saturn"`
- `"Lagna"`
- `"A7"`
- `"Rahu"`

Expected:

- Use graha display names for planets.
- Use `"Lagna"` for divisional ascendant.
- Use arudha labels like `"A7"` when the PDF contacts an arudha pada.

### `natalDivLongitude`

The natal divisional longitude of the contacted natal point.

Format is the same compact longitude string as rasi/divisional fields:

```text
10Sg19
4Aq41
23Cn17
```

Expected:

- Preserve the PDF value.
- This is used to validate contact aspect class and orb.

### `aspect`

The exact Parashari aspect class used by the engine.

Values:

- `.conjunction`
- `.full`
- `.threeQuarter`
- `.half`
- `.quarter`

Important:

- The PDF often says "aspect" generically.
- Fixtures should encode the engine's exact discrete class.
- The tests validate this by comparing the transit divisional longitude and natal divisional longitude sign relationship.

### `natalRole`

Free-text role or significance from the PDF.

Examples:

- `"7th lord"`
- `"lagna lord"`
- `"yogakaraka"`
- `"12th lord aspecting 12th-from-AK Moon"`
- `"exalted 10th lord"`

Expected:

- Not empty.
- Preserve the PDF's interpretive reason for why the contacted natal point matters.
- It is currently free text because some PDF roles are compound and interpretive.

### `orbOverride`

Optional loose-orb allowance.

Expected:

- `nil` for ordinary within-3-deg contacts.
- Set only when the PDF-stated contact exceeds the default 3 deg limit or sits at a documented boundary.

Examples:

- Ex14 has a known slightly loose contact.
- Ex21 and Ex29 include known loose-orb cases.
- Rectification examples may need overrides when the PDF's rounded values exceed the default by a small amount.

## Helper Constructors

The private helpers at the bottom keep fixture rows compact:

```swift
sample(...)
birth(...)
event(...)
anchor(...)
contact(...)
```

### `sample(...)`

Builds a `PPTransitSample`.

Use the single-event overload for most examples:

```swift
sample("Ex7", "Marriage", birth: ..., event: ...)
```

Use the multi-event overload for examples such as Ex15, Ex39, and Ex40:

```swift
sample("Ex15", "Sachin Tendulkar Career Sequence", birth: ..., events: [...])
```

### `birth(...)`

Builds a `BirthInput`.

Expected:

- Arguments are local civil date/time at the PDF location.
- Seconds are explicit.
- The `Place` carries the timezone.

### `event(...)`

Builds a `PPTransitSampleEvent`.

Expected:

- Use the labeled overload for multi-event examples.
- Use noon as the event moment time, unless the exact time is material and known.

### `anchor(...)`

Builds an `ExpectedAnchor`.

Expected:

- `bodies`, `rasiLongitudes`, and `transitDivLongitudes` must have the same count.
- The order must align across all three arrays.

### `contact(...)`

Builds an `ExpectedContact`.

Expected:

- The first argument must be one of the parent anchor bodies.
- The aspect must be the exact engine aspect kind, not just the PDF's generic "aspect" wording.
- Add `orb:` only when needed.

## Test Expectations

The fixtures are validated by `PPTransitRunnableSamplesTests`.

The test suite expects:

- All 41 examples exist and are ordered.
- Every sample has at least one event.
- Every event has at least one anchor.
- Every anchor's body/rasi/divisional arrays align.
- Every contact has a valid aspect relationship from encoded transit divisional longitude to encoded natal divisional longitude.
- Every contact is inside the default orb or its explicit override.
- Every contact has non-empty role text.
- Rectification examples carry `RectificationExpectation`.
- Engine-locked examples (`Ex7`, `Ex17`, `Ex34`) still produce analyzer findings and expected projections.

## Adding Or Updating An Example

When adding or correcting an example:

1. Read the PDF block and identify the event, anchor, varga, transit divisional longitude, natal point, natal divisional longitude, aspect wording, and conclusion.
2. Encode the birth data with the correct `Place`.
3. Encode the event with the right `EventType` and `AnchorPrinciple`.
4. Encode each anchor with aligned `bodies`, `rasiLongitudes`, and `transitDivLongitudes`.
5. Encode each contact with the exact `ParashariAspectKind` verified by the geometry test.
6. Add `sourceIssue` for any PDF typo, mismatch, loose orb, or ambiguity.
7. Add `rectification` for rectification examples.
8. Run:

```shell
swift test --filter PPTransitRunnableSamplesTests
```

Then run the broader PP tests:

```shell
swift test --filter PPTransit
```

## Known Limitations

- Some values are authoritative fixture data because the PDF's rounded rasi longitude cannot exactly reproduce the PDF/JHora divisional longitude.
- `natalRole` is currently free text; it intentionally preserves PDF prose even when roles are compound.
- Not every fixture is required to produce a computed analyzer finding yet. The geometry is fully asserted for all examples; analyzer finding assertions are reserved for engine-locked examples where natal sensitive point modeling is already implemented and stable.
- Eclipse anchors are supported by the engine but not represented in this PDF example file.

