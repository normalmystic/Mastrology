# Chathurvidha Utthara (Kendra) Dasa

## Summary

Chathurvidha Utthara dasa runs the 12 signs forward from a seed with progressively increasing shares of a 78-year cycle (1/78, 2/78, … 12/78). The Kendra variant seeds from the strongest of the four quadrants.

## Identity

- Wire id: `chathurvidha_kendra_utthara` (`DasaId.rasi(.chathurvidhaKendraUtthara)`).
- Engine type: `ChathurvidhaUttharaDasa` (kendra method; conforms to `RasiDasaTimelineSource`). Shares the engine with the lagna/trikona/dasha variants — see [ChathurvidhaLagnaUtthara.md](ChathurvidhaLagnaUtthara.md), [ChathurvidhaTrikonaUtthara.md](ChathurvidhaTrikonaUtthara.md), [ChathurvidhaDashaUtthara.md](ChathurvidhaDashaUtthara.md).
- Access: `try chart.dasa(.chathurvidhaKendraUtthara)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed

The Kendra variant seeds from the strongest of the four quadrants from Lagna (1st / 4th / 7th / 10th).

### Durations

Running the 12 signs forward from the seed, the i-th sign (1-based) takes `i/78` of the 78-year cycle; sub-periods apply the same triangular split recursively to depth.

## What it is used for

The Kendra-seeded member of the Chathurvidha (four-fold) Utthara family.

## Source notes

- Engine type `ChathurvidhaUttharaDasa` (kendra seed via `strongestRasi`).
- JHora `raasi/chathurvidha_utthara.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/chathurvidha_kendra_utthara.json` via `DasaGoldenTests`.
