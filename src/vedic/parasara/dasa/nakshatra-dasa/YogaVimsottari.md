# Yoga Vimsottari Dasa

## Summary

Yoga Vimsottari uses the Vimsottari 120-year lord ring but seeds from the yoga (Sun + Moon longitude sum) instead of the Moon's nakshatra.

## Identity

- Wire id: `yoga_vimsottari` (`DasaId.graha(.yogaVimsottari)`).
- Engine type: `YogaVimsottariDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.yogaVimsottari)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()` computed from `Sun + Moon`.
- Family/domain: nakshatra / graha dasa (panchanga-element seeded).

## Calculation

### Seed

`element(source: .yoga, span: 360/27 ≈ 13.333°, lordByElement: DasaElementMaps.yoga)`. The yoga element longitude is `Sun + Moon` (sidereal). The element index maps to a lord through `DasaElementMaps.yoga`.

### Sequence and durations

The lord ring and 120-year lengths are the standard Vimsottari set (`VimsottariDasaSystem.lordCycle()`): Ketu 7, Venus 20, Sun 6, Moon 10, Mars 7, Rahu 18, Jupiter 16, Saturn 19, Mercury 17.

### Sub-periods and depth

Child division is proportional (same as Vimsottari). The seed element's elapsed fraction shortens the first period. (The engine exposes a `useYogaRemainder` flag mirrored from the reference, but it is never read.)

## What it is used for

A yoga-seeded variation of Vimsottari used when timing is anchored on the Sun-Moon composite rather than the Moon alone.

## Source notes

- Engine type `YogaVimsottariDasa` (yoga element map `DasaElementMaps.yoga`, ring `VimsottariDasaSystem`).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/yoga_vimsottari.json` via `DasaGoldenTests`.
