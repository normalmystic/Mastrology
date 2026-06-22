# Sthira Dasa

## Summary

Sthira Rasi dasa seeds from the Brahma graha's sign and runs the 12 signs forward at fixed 7/8/9-by-modality years.

## Identity

- Wire id: `sthira` (`DasaId.rasi(.sthira)`).
- Engine type: `SthiraDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.sthira)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The seed is the sign occupied by the Brahma graha (`FindStronger_PyJhora.brahmaGraha`), falling back to the ascendant. The maha runs forward through 12 signs.

### Durations

Per-sign years are 7 (movable), 8 (fixed), 9 (dual). Single cycle.

### Sub-periods

Child order at each level runs forward 12 signs from the parent, recursing to depth.

## What it is used for

A fixed-length Jaimini timeline anchored on the Brahma graha.

## Source notes

- Engine type `SthiraDasa` (Brahma graha via `FindStronger_PyJhora`).
- JHora `raasi/sthira.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/sthira.json` via `DasaGoldenTests`.
