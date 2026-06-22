# Shoola Dasa

## Summary

Shoola Rasi dasa seeds from the stronger of the 1st/7th, runs 12 signs forward at a fixed 9 years each (108-year cycle), with an antardhasa-option-2 child seed.

## Identity

- Wire id: `shoola` (`DasaId.rasi(.shoola)`).
- Engine type: `ShoolaWaveDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.shoola)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- The traditional `ShoolaDasa` is documented at [../rasi-dasa/Shoola.md](../rasi-dasa/Shoola.md).

## Calculation

### Seed and progression

The seed is the stronger of the ascendant sign (house_index 1) and its 7th; the maha runs forward through 12 signs.

### Durations

Each sign is a fixed 9 years (108-year cycle). Single cycle.

### Sub-periods

Child order (option 2) seeds from the stronger of the parent and its 7th, then runs forward through 12 signs, recursing to depth.

## What it is used for

A fixed-length Jaimini sign timeline used for maraka/longevity work.

## Source notes

- Engine type `ShoolaWaveDasa` (`RasiDasaWave`).
- JHora `raasi/shoola.py::shoola_dhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/shoola.json` via `DasaGoldenTests`.
