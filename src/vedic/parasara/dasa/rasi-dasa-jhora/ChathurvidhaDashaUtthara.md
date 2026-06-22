# Chathurvidha Utthara (Dasha) Dasa

## Summary

Chathurvidha Utthara dasa runs the 12 signs forward from a seed with progressively increasing shares of a 78-year cycle (1/78, 2/78, … 12/78). The Dasha variant seeds from the strongest of all 12 signs.

## Identity

- Wire id: `chathurvidha_dasha_utthara` (`DasaId.rasi(.chathurvidhaDashaUtthara)`).
- Engine type: `ChathurvidhaUttharaDasa` (dasha method; conforms to `RasiDasaTimelineSource`). Shares the engine with the lagna/kendra/trikona variants — see [ChathurvidhaLagnaUtthara.md](ChathurvidhaLagnaUtthara.md), [ChathurvidhaKendraUtthara.md](ChathurvidhaKendraUtthara.md), [ChathurvidhaTrikonaUtthara.md](ChathurvidhaTrikonaUtthara.md).
- Access: `try chart.dasa(.chathurvidhaDashaUtthara)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed

The Dasha variant seeds from the strongest of all 12 signs.

### Durations

Running the 12 signs forward from the seed, the i-th sign (1-based) takes `i/78` of the 78-year cycle; sub-periods apply the same triangular split recursively to depth.

## What it is used for

The all-signs-seeded member of the Chathurvidha (four-fold) Utthara family.

## Source notes

- Engine type `ChathurvidhaUttharaDasa` (dasha seed via `strongestRasi`).
- JHora `raasi/chathurvidha_utthara.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/chathurvidha_dasha_utthara.json` via `DasaGoldenTests`.
