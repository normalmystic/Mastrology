# Chathurvidha Utthara (Lagna) Dasa

## Summary

Chathurvidha Utthara dasa runs the 12 signs forward from a seed with progressively increasing shares of a 78-year cycle (1/78, 2/78, … 12/78). The Lagna variant seeds from the ascendant.

## Identity

- Wire id: `chathurvidha_lagna_utthara` (`DasaId.rasi(.chathurvidhaLagnaUtthara)`).
- Engine type: `ChathurvidhaUttharaDasa` (lagna method; conforms to `RasiDasaTimelineSource`). Shares the engine with the kendra/trikona/dasha variants — see [ChathurvidhaKendraUtthara.md](ChathurvidhaKendraUtthara.md), [ChathurvidhaTrikonaUtthara.md](ChathurvidhaTrikonaUtthara.md), [ChathurvidhaDashaUtthara.md](ChathurvidhaDashaUtthara.md).
- Access: `try chart.dasa(.chathurvidhaLagnaUtthara)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed

The Lagna variant seeds from the ascendant sign.

### Durations

Running the 12 signs forward from the seed, the i-th sign (1-based) takes `i/78` of the 78-year cycle; sub-periods apply the same triangular split recursively to depth.

## What it is used for

The Lagna-seeded member of the Chathurvidha (four-fold) Utthara family.

## Source notes

- Engine type `ChathurvidhaUttharaDasa` (lagna seed).
- JHora `raasi/chathurvidha_utthara.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/chathurvidha_lagna_utthara.json` via `DasaGoldenTests`.
