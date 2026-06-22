# Pachaka Dasa

## Summary

Pachaka Rasi dasa is the Sandhya wheel with a non-uniform "pachaka" antardasa split: the 12-sign maha runs zodiacally from the ascendant at 10 years each, but sub-periods use weighted child durations.

## Identity

- Wire id: `pachaka` (`DasaId.rasi(.pachaka)`).
- Engine type: `SandhyaDasa` (pachaka variant; conforms to `RasiDasaTimelineSource`). Shares the engine with `sandhya` — see [Sandhya.md](Sandhya.md).
- Access: `try chart.dasa(.pachaka)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The maha runs zodiacally forward through all 12 signs from the ascendant, each a fixed 10 years (identical to Sandhya).

### Sub-periods

The pachaka variation weights the child split as `[60, 30, 30, 30, 20, 20, 20, 20, 20, 20, 20, 20] / 31`, applied forward from each parent and recursed to depth.

## What it is used for

A Sandhya-wheel timeline with the pachaka antardasa weighting.

## Source notes

- Engine type `SandhyaDasa` (pachaka child weights).
- JHora `raasi/sandhya.py::use_pachaka_variation` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/pachaka.json` via `DasaGoldenTests`.
