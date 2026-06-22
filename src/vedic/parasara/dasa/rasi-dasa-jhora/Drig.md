# Drig Dasa

## Summary

Drig Rasi dasa (PVR-paper variant) builds its 12-sign sequence from the 9th/10th/11th anchors plus each anchor's three rasi-drishti aspected signs, with 7/8/9-by-modality durations.

## Identity

- Wire id: `drig` (`DasaId.rasi(.drig)`).
- Engine type: `DrigWaveDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.drig)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- The traditional `DrigDasa` is documented at [../rasi-dasa/Drig.md](../rasi-dasa/Drig.md).

## Calculation

### Seed and progression

For each anchor at offsets 9/10/11 from Lagna, the engine emits the anchor followed by its three rasi-drishti aspected signs, ordered by distance (zodiacal for fixed and odd-dual anchors, else reverse) with a lord tie-break (prefer previous-sign lord, then anchor lord). These concatenate into the 12-sign maha order.

### Durations

Per-sign years are 7 (movable), 8 (fixed), 9 (dual).

### Sub-periods

The paper antardasa order seeds from the stronger of the parent and its 7th, stepping by 1 (movable), 5 (fixed), or trine groups of 3 (dual), recursing to depth.

## What it is used for

A drishti-based Jaimini timeline (PVR paper form).

## Source notes

- Engine type `DrigWaveDasa` (rasi-drishti table, `RasiDasaWave`).
- JHora `raasi/drig.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/drig.json` via `DasaGoldenTests`.
