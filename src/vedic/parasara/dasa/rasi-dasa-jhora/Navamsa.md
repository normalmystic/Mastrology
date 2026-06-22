# Navamsa Dasa

## Summary

Navamsa Rasi dasa is built on the D-9 chart: the seed comes from an adhipati table indexed by the navamsa lagna sign, the 12 signs run at a fixed 9 years, and the child order comes from an antardhasa table.

## Identity

- Wire id: `navamsa` (`DasaId.rasi(.navamsa)`).
- Engine type: `NavamsaWaveDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.navamsa)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- The traditional `NavamsaDasa` is documented at [../rasi-dasa/Navamsa.md](../rasi-dasa/Navamsa.md).

## Calculation

### Seed and progression

Computed on D-9. The seed is `adhipatiList[navamsa lagna]` (the table cycles {Aries, Leo, Sagittarius...}); progression is forward for odd seeds, and a `seed + 6 − i` style reverse for even seeds.

### Durations

Each sign is a fixed 9 years. Single cycle.

### Sub-periods

The child order starts from `antardhasaList[parent]` and runs forward 12 signs, recursing to depth.

## What it is used for

A navamsa-anchored fixed-length Jaimini timeline.

## Source notes

- Engine type `NavamsaWaveDasa` (D-9 adhipati/antardhasa tables).
- JHora `raasi/navamsa.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/navamsa.json` via `DasaGoldenTests`.
