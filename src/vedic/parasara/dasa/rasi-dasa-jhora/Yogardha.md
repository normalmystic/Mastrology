# Yogardha Dasa

## Summary

Yogardha Rasi dasa averages the Narayana and Sthira durations: it runs the 12 signs from the stronger of Lagna/7th, each sign lasting the mean of its Narayana and fixed (7/8/9) years.

## Identity

- Wire id: `yogardha` (`DasaId.rasi(.yogardha)`).
- Engine type: `YogardhaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.yogardha)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The seed is the stronger of the ascendant sign and its 7th; forward for odd seeds, backward for even, across 12 signs.

### Durations

Each sign's years are `0.5 × (Narayana dhasaDuration + sthira-duration)`, where sthira-duration is 7/8/9 by modality.

### Sub-periods

Each successive level rotates the previous level's order by one (drop first, append it), splitting `parent/12`, recursing to depth.

## What it is used for

A blended (yoga = sum/average) Jaimini timeline combining Chara and Sthira.

## Source notes

- Engine type `YogardhaDasa` (Narayana + Sthira durations).
- JHora `raasi/yogardha.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/yogardha.json` via `DasaGoldenTests`.
