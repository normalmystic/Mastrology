# Shashtisama Dasa

## Summary

Shashtisama (Shashtihayani, 60-year) is a grouped-star nakshatra dasa over an eight-lord ring, implemented in Swift as `ShastihayaniDasa`. It is a `.jhora`-only seed engine.

## Identity

- Wire id: `shashtisama` (`DasaId.graha(.shashtisama)`).
- Engine type: `ShastihayaniDasa` (conforms to `NakshatraSeedDasa`).
- Access: `try chart.dasa(.shashtisama)` returns a `DasaTimeline`. There is no traditional `MahaDasa()` surface; the shared `NakshatraSeedDasa` helper drives the timeline.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraGrouped` seeding with default seed star 1: Jupiter 3 stars, Sun 4, Mars 3, Moon 4, Mercury 3, Venus 4, Saturn 3, Rahu 4 (the 3/4 star runs across the 27 nakshatras).

### Sequence and durations

The lord ring is Jupiter, Sun, Mars, Moon, Mercury, Venus, Saturn, Rahu with years Jupiter 10, Sun 10, Mars 10, Moon 6, Mercury 6, Venus 6, Saturn 6, Rahu 6 — summing to 60 years.

### Sub-periods and depth

Child division is equal; `baseCycleCount` is 2, so the 60-year ring repeats across two base cycles.

## What it is used for

The 60-year Shashtisama/Shashtihayani scheme, often a conditional companion to the larger nakshatra family.

## Source notes

- Engine type `ShastihayaniDasa` (public id is `shashtisama`).
- JHora `shastihayani.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/shashtisama.json` via `DasaGoldenTests`.
