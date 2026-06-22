# Chathurvidha Utthara (Trikona) Dasa

## Summary

Chathurvidha Utthara dasa runs the 12 signs forward from a seed with progressively increasing shares of a 78-year cycle (1/78, 2/78, … 12/78). The Trikona variant seeds from the strongest of the trines.

## Identity

- Wire id: `chathurvidha_trikona_utthara` (`DasaId.rasi(.chathurvidhaTrikonaUtthara)`).
- Engine type: `ChathurvidhaUttharaDasa` (trikona method; conforms to `RasiDasaTimelineSource`). Shares the engine with the lagna/kendra/dasha variants — see [ChathurvidhaLagnaUtthara.md](ChathurvidhaLagnaUtthara.md), [ChathurvidhaKendraUtthara.md](ChathurvidhaKendraUtthara.md), [ChathurvidhaDashaUtthara.md](ChathurvidhaDashaUtthara.md).
- Access: `try chart.dasa(.chathurvidhaTrikonaUtthara)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed

The Trikona variant seeds from the strongest of the trines from Lagna (1st / 5th / 9th).

### Durations

Running the 12 signs forward from the seed, the i-th sign (1-based) takes `i/78` of the 78-year cycle; sub-periods apply the same triangular split recursively to depth.

## What it is used for

The Trikona-seeded member of the Chathurvidha (four-fold) Utthara family.

## Source notes

- Engine type `ChathurvidhaUttharaDasa` (trikona seed via `strongestRasi`).
- JHora `raasi/chathurvidha_utthara.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/chathurvidha_trikona_utthara.json` via `DasaGoldenTests`.
