# Kalachakra Dasa

## Summary

Kalachakra Rasi dasa (PVR-book default) uses the Moon's nakshatra/pada to select a savya/apasavya nine-sign cycle, rotates the maha sequence from the sign reached at birth (first maha scaled by pada fraction), and continues into the next pada's cycle.

## Identity

- Wire id: `kalachakra` (`DasaId.rasi(.kalachakra)`).
- Engine type: `KalachakraWaveDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.kalachakra)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- The traditional `KalachakraDasa` (maha-only) is documented at [../special-dasa/Kalachakra.md](../special-dasa/Kalachakra.md).

## Calculation

### Seed and progression

The Moon's longitude gives a nakshatra (group: savya / savya-mirrored / apasavya / apasavya-mirrored) and pada, which select a 9-sign cycle from the `kalachakraRasis` table. The maha rotates from the sign reached at birth; the first maha is shortened by the pada fraction already elapsed (scaled by the group/pada paramayush), and the sequence flows into the next pada's cycle.

### Durations

Per-sign years come from the fixed `dhasaDuration` weights `[7,16,9,21,5,9,16,7,10,4,4,10]` (by sign).

### Sub-periods

Antardasa rotates the owning pada's cycle from each parent and splits proportionally to those per-sign weights, recursing to depth.

## What it is used for

The classical Kalachakra timeline with full antardasa.

## Source notes

- Engine type `KalachakraWaveDasa` (group/pada cycle tables, paramayush).
- JHora `raasi/kalachakra.py::kalachakra_dhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/kalachakra.json` via `DasaGoldenTests`.
