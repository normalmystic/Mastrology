# Brahma Dasa

## Summary

Brahma Rasi dasa seeds from the Brahma graha's sign, runs 12 signs forward (or an 18-offset reverse for even seeds), with durations from the lord-of-6th distance rule.

## Identity

- Wire id: `brahma` (`DasaId.rasi(.brahma)`).
- Engine type: `BrahmaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.brahma)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The seed is the sign of the Brahma graha (`FindStronger_PyJhora.brahmaGraha`), else the ascendant. Forward for odd seeds; for even seeds the sequence is `(seed + 18 − i) mod 12`.

### Durations

Years come from the 6th-lord distance: `(lordHouse − sign)` (or reverse for even signs) plus 13, mod 12, minus 1; 0 if the 6th-lord sits in the sign; ±1 for that lord's exaltation/debilitation.

### Sub-periods

Child order runs forward 12 signs from the parent, recursing to depth.

## What it is used for

A Brahma-graha-anchored Jaimini timeline.

## Source notes

- Engine type `BrahmaDasa` (Brahma graha + 6th-lord duration).
- JHora `raasi/brahma.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/brahma.json` via `DasaGoldenTests`.
