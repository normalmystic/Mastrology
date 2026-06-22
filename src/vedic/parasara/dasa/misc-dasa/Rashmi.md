# Rashmi Dasa

## Summary

Rashmi dasa weights periods by each planet's "rays" (rashmi) — a strength score from distance to debilitation, dignity multipliers, and combustion — anchored at a solar return and ordered by a configurable method.

## Identity

- Wire id: `rashmi` (`DasaId.graha(.rashmi)`).
- Engine type: `RashmiDasa` (conforms to `GrahaDasaTimelineSource`; `multiCycleCount` 8).
- Access: `try chart.dasa(.rashmi)` returns a `DasaTimeline`.
- Family/domain: graha dasa.

## Calculation

### Seed and chart

The chart is recomputed at the solar return (`nextSolarDate`) for D-1 and D-9. Rays per planet (Sun…Saturn) are `(distance-from-debilitation / 180) × maxRay`, doubled for exaltation, doubled again for D-1==D-9 sign (or ×4/3 for own sign), and halved when combust. A small per-planet Lahiri longitude correction keeps JHora parity.

### Ordering and durations

`rashmiMethod` chooses the maha order: natural (0...6), Vimsottari (lord ring from the Moon's nakshatra with a balance factor for the first maha), or BPHS highest-ray-first. Each planet's maha years equal its rays; sub-periods split proportionally by `rays/totalRays`.

### Depth and span

The timeline recurses up to 8 cycles, stopping once 120 years accumulate; depth clamped 1...6.

## What it is used for

A strength-proportional planet timeline favoring planets with more "rays".

## Source notes

- Engine type `RashmiDasa` (solar date / retrograde via `JHoraSolarAndRetrograde`).
- JHora `rashmi.py::get_rashmi_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/rashmi.json` via `DasaGoldenTests`.
