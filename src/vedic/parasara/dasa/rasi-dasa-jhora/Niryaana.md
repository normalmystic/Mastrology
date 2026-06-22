# Niryaana Dasa

## Summary

Niryaana Shoola Rasi dasa seeds from the stronger of the 2nd/8th, runs the 12 signs forward or backward by seed parity, with 7/8/9-by-modality durations and a complement cycle.

## Identity

- Wire id: `niryaana` (`DasaId.rasi(.niryaana)`).
- Engine type: `NiryaanaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.niryaana)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- Closely related to `nirayaana_shoola` ([../rasi-dasa/NirayaanaShoola.md](../rasi-dasa/NirayaanaShoola.md)).

## Calculation

### Seed and progression

The seed is the stronger of the 2nd and 8th from Lagna; the progression runs backward for even seeds, forward for odd, across 12 signs.

### Durations

Per-sign years are 7 (movable), 8 (fixed), 9 (dual). A complement pass appends `round(12 − basis, 2)` (basis = `maha/12` for depth > 1).

### Sub-periods

Child order at every level is the Narayana antardasa order, recursing to depth.

## What it is used for

A maraka/longevity-flavored Jaimini timeline (2nd/8th seeded).

## Source notes

- Engine type `NiryaanaDasa` (Narayana antardasa order, `RasiDasaWave`).
- JHora `raasi/niryaana.py::_niryaana_shoola_dhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/niryaana.json` via `DasaGoldenTests`.
