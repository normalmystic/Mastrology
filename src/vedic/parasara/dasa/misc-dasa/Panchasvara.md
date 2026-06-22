# Panchasvara Dasa

## Summary

Panchasvara dasa is a five-element ("svara") dasa: five elemental periods (Aakaasha, Agni, Prithvi, Vaayu, Jala) of 12 years each, seeded from the Moon's nakshatra (28-fold) and repeated for two cycles.

## Identity

- Wire id: `panchasvara` (`DasaId.special(.panchasvara)`).
- Engine type: `PanchasvaraDasa` (conforms to `NamedDasaTimelineSource`; domain `special`, `multiCycleCount` 2).
- Access: `try chart.dasa(.panchasvara)` returns a `DasaTimeline` whose lords are element names.
- Family/domain: special dasa (named-element lords).

## Calculation

### Seed

The seed longitude (`JHoraSeedResolver`) maps to a 28-fold nakshatra index, which selects the starting svara via a fixed grouping; the order cycles the five svaras from there. The first maha is shortened by the seed-balance fraction.

### Durations

Each svara maha is 12 years (60-year cycle), repeated twice. Sub-periods divide by `12/60` per svara recursively.

### Depth

Depth follows the recursion clamped 1...6.

## What it is used for

An elemental timing scheme over the five tattvas.

## Source notes

- Engine type `PanchasvaraDasa` (seed via `JHoraSeedResolver`).
- JHora `panchasvara.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/panchasvara.json` via `DasaGoldenTests`.
