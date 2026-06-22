# Sudarsana Chakra Dasa

## Summary

Sudarsana Chakra dasa is a three-wheel (Lagna / Moon / Sun) timeline: each period is a tuple of the three houses reached, rolling the three wheels together over a solar-anchored calendar.

## Identity

- Wire id: `sudarsana_chakra` (`DasaId.special(.sudarsanaChakra)`).
- Engine type: `SudarsanaChakraDasa` (`DasaTimelineSourceContext`; emits tuple lords, `resultShape: .tupleLord`, `multiCycleCount` 9).
- Access: `try chart.dasa(.sudarsanaChakra)` returns a `DasaTimeline`; chakra arguments (cycles, years-from-dob, antardasa-from-lord, depth) come from `VedicCalculationOptions.DasaCalcOptions.sudarsanaChakra`.
- Family/domain: special dasa (rasi-derived three-wheel).

## Calculation

### Base wheels

The base triple is `(ascendant house, Moon house, Sun house)` (0-based) on the working chart.

### Progression

Each level rolls all three wheels forward together by the same step; antardasa seeds optionally start from the lords of the parent's three signs (`antardhasaFromLordOfDasaSign`). The maha repeats for `dasaCycles` cycles (default 9).

### Calendar

Periods are placed on a solar calendar: the anchor is the solar return `yearsFromDob` after birth, and durations use the configured year basis (`yearDuration`, defaulting to the tropical year). Calendar math runs in JHora's "local time as Julian Day" space (`LocalJulianDay`) so start instants round-trip against the golden JSON fixtures.

## What it is used for

A composite three-lagna timing wheel.

## Source notes

- Engine type `SudarsanaChakraDasa` (tuple lords, local-JD calendar).
- JHora `sudharsana_chakra.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/sudarsana_chakra.json` via `DasaGoldenTests`.
