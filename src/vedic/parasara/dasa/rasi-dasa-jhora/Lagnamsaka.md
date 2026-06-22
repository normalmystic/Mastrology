# Lagnamsaka Dasa

## Summary

Lagnamsaka Rasi dasa seeds from the navamsa (D-9) ascendant sign and runs the Narayana sign progression and durations on the working chart, with a complement cycle.

## Identity

- Wire id: `lagnamsaka` (`DasaId.rasi(.lagnamsaka)`).
- Engine type: `LagnamsakaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.lagnamsaka)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The seed is the D-9 ascendant sign. The maha order is the Narayana `normalProgression[seed]` table, swapped to the Ketu/Saturn exception tables when those planets occupy the seed (evaluated on the working divisional chart).

### Durations

Narayana `dhasaDuration` per sign, plus the `12 − dur` complement pass.

### Sub-periods

Children use the Narayana antardasa order, recursing to depth.

## What it is used for

A Narayana-style timeline anchored on the navamsa ascendant.

## Source notes

- Engine type `LagnamsakaDasa` (Narayana progression/duration/antardasa).
- JHora `raasi/lagnamsaka.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/lagnamsaka.json` via `DasaGoldenTests`.
