# Varsha Narayana Dasa

## Summary

Varsha Narayana is the annual (solar-return) form of Narayana rasi dasa: the Narayana sign progression computed on the solar-return chart, scaled into the year via day-based offsets.

## Identity

- Wire id: `varsha_narayana` (`DasaId.annual(.varshaNarayana)`).
- Engine type: `NarayanaWaveDasa` (the `varshaNarayana` branch; conforms to `RasiDasaTimelineSource`). Shares the engine with `narayana` — see [Narayana.md](Narayana.md).
- Access: `try chart.dasa(.varshaNarayana)` returns a `DasaTimeline` of sign lords.
- Family/domain: annual dasa.

## Calculation

### Seed and chart

The chart is recomputed at the solar return (`SolarReturnTransit.nextSolarDate`). The seed is the owner-sign of the annual house `(asc + (years−1) + divisions − 1) mod 12`, with the same Ketu/Saturn progression exceptions as Narayana.

### Durations

Sign durations are `dhasaDuration × 3` (annual scaling) plus the complement pass, expressed in year-fractions through a `yearDays/360` day factor; offsets are measured in years from birth.

### Sub-periods

Antardasa uses the same Narayana antardasa order; children split with a small remainder correction on the 12th child, recursing to the requested depth.

## What it is used for

Annual (varshaphal) Narayana sign timing.

## Source notes

- Engine type `NarayanaWaveDasa` (varsha branch; year length via `DasaYearDuration`).
- JHora `raasi/narayana.py::varsha_narayana_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/varsha_narayana.json` via `DasaGoldenTests`.
