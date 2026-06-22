# Sandhya Dasa

## Summary

Sandhya Rasi dasa is a zodiacal 12-sign wheel from the ascendant, each sign a fixed 10 years, with equally split sub-periods.

## Identity

- Wire id: `sandhya` (`DasaId.rasi(.sandhya)`).
- Engine type: `SandhyaDasa` (sandhya variant; conforms to `RasiDasaTimelineSource`). Shares the engine with `pachaka` — see [Pachaka.md](Pachaka.md).
- Access: `try chart.dasa(.sandhya)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The maha runs zodiacally forward through all 12 signs from the ascendant.

### Durations

Each sign is a fixed 10 years.

### Sub-periods

Plain Sandhya splits each parent equally into 12 (uniform child weights), recursing to depth. The Pachaka variation uses the same forward order but non-uniform child weights.

## What it is used for

A simple zodiacal sign wheel timeline.

## Source notes

- Engine type `SandhyaDasa` (uniform child weights).
- JHora `raasi/sandhya.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/sandhya.json` via `DasaGoldenTests`.
