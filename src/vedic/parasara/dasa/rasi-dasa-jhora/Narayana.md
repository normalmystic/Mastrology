# Narayana Dasa

## Summary

Narayana (Padakrama) rasi dasa is the canonical Jaimini sign timeline: a 12-sign maha progression seeded from the stronger of Lagna/7th, each sign's years from the Narayana duration rule, followed by a complement cycle so every sign totals 12 years.

## Identity

- Wire id: `narayana` (`DasaId.rasi(.narayana)`).
- Engine type: `NarayanaWaveDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.narayana)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- This is the routed JHora wave. The traditional `NarayanaDasa` is documented separately at [../rasi-dasa/Narayana.md](../rasi-dasa/Narayana.md).

## Calculation

### Seed and progression

The seed is the stronger of the ascendant sign and its 7th. The 12-sign maha order comes from the fixed `normalProgression[seed]` table, replaced by `ketuProgression`/`saturnProgression` when Ketu/Saturn occupy the seed.

### Durations

Each sign's years use `dhasaDuration`: signs counted from the sign to its lord's sign (reverse for even-footed signs), minus 1 (0→12), ±1 for the lord's exaltation/debilitation. A complement pass appends `12 − dur` per sign, so each sign totals 12 years and a full cycle is 144 years.

### Sub-periods

Antardasa order seeds from the stronger of the dispositors of the maha sign and its 7th, stepping forward/backward by parity with the Saturn/Ketu exceptions. Built by the shared `RasiDasaWave.periods` recursion to the requested depth.

## What it is used for

The primary Jaimini sign-based life timeline.

## Source notes

- Engine type `NarayanaWaveDasa` (shared `RasiDasaWave`, `RasiDasaChart`).
- JHora `raasi/narayana.py::narayana_dhasa_for_rasi_chart` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/narayana.json` via `DasaGoldenTests`.
