# Paryaaya Dasa

## Summary

Paryaaya Rasi dasa is computed on a shashthamsa-defaulted chart: the seed and per-sign order depend on the seed sign's modality (trine / quadrant / 7th-pair strength), with lord-distance durations over two cycles.

## Identity

- Wire id: `paryaaya` (`DasaId.rasi(.paryaaya)`).
- Engine type: `ParyaayaDasa` (conforms to `RasiDasaTimelineSource`; `multiCycleCount` 2).
- Access: `try chart.dasa(.paryaaya)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Chart and seed

When the divisional chart is D-1 it defaults to D-6 (shashthamsa). The seed is `(ascendant + divisions − 1) mod 12`.

### Progression

By seed modality: dual → strongest of the trines with offset pattern `[1,5,9,...]`; movable → strongest of the quadrants with `[1,4,7,10,...]`; fixed → stronger of seed/7th with `[1,7,2,8,...]`; reversed for even-footed strongest signs.

### Durations and cycles

Each sign's years are the lord-distance `(lordHouse − sign + 13) mod 12` (reverse for even signs). The whole timeline repeats for two cycles (six at one-third scale under the tribhagi variation). Children recompute the modality order from the parent sign.

## What it is used for

A modality-sensitive Jaimini sign timeline.

## Source notes

- Engine type `ParyaayaDasa` (`RasiDasaChart`).
- JHora `raasi/paryaaya.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/paryaaya.json` via `DasaGoldenTests`.
