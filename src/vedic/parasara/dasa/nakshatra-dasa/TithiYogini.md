# Tithi Yogini Dasa

## Summary

Tithi Yogini uses the 36-year Yogini lord ring but seeds from the tithi (Moon − Sun elongation) instead of the Moon's nakshatra. It is a `.jhora`-only seed engine.

## Identity

- Wire id: `tithi_yogini` (`DasaId.graha(.tithiYogini)`).
- Engine type: `TithiYoginiDasa` (conforms to `NakshatraSeedDasa`).
- Access: `try chart.dasa(.tithiYogini)` returns a `DasaTimeline`. There is no traditional `MahaDasa()` surface; the shared `NakshatraSeedDasa` helper drives the timeline.
- Family/domain: nakshatra / graha dasa (panchanga-element seeded).

## Calculation

### Seed

`element(source: .tithi, span: 12°, lordByElement: DasaElementMaps.tithi)`. The tithi element is `Moon − Sun` (sidereal); the first period uses the tithi's elapsed fraction via `JHoraTithiTiming`.

### Sequence and durations

The lord ring is borrowed from `YoginiDasa`: Moon 1, Sun 2, Jupiter 3, Mars 4, Mercury 5, Saturn 6, Venus 7, Rahu 8 (36-year cycle).

### Sub-periods and depth

Child division is equal. `baseCycleCount` is 3 and `tribhagiDurationFactor` is 1.0, so the 36-year ring repeats across three base cycles.

## What it is used for

A tithi-seeded Yogini variation for quick-turnover timing anchored on the lunar day.

## Source notes

- Engine type `TithiYoginiDasa` (tithi map `DasaElementMaps.tithi`, ring from `YoginiDasa`).
- JHora `tithi_yogini.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/tithi_yogini.json` via `DasaGoldenTests`.
