# Tithi Ashtottari Dasa

## Summary

Tithi Ashtottari uses the Ashtottari 108-year lord ring but seeds from the tithi (Moon − Sun elongation) instead of the Moon's nakshatra.

## Identity

- Wire id: `tithi_ashtottari` (`DasaId.graha(.tithiAshtottari)`).
- Engine type: `TithiAshtottariDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.tithiAshtottari)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()` (with a `tithiOffset`, default 1).
- Family/domain: nakshatra / graha dasa (panchanga-element seeded).

## Calculation

### Seed

`element(source: .tithi, span: 12°, lordByElement: DasaElementMaps.tithi)`. The tithi element is `Moon − Sun` (sidereal); each 12° tithi maps to a lord through `DasaElementMaps.tithi`. The first period uses the tithi's elapsed fraction via `JHoraTithiTiming`.

### Sequence and durations

The lord ring borrows `AshtottariDasa`'s ring and 108-year lengths: Sun 6, Moon 15, Mars 8, Mercury 17, Saturn 10, Jupiter 19, Rahu 12, Venus 21.

### Sub-periods and depth

Child division is proportional. `defaultAntardhasaOption` is `.nextForward` (antardasa begins from the lord after the maha lord). In traditional (non-`.jhora`) mode the struct removes the partial-tithi offset before mapping.

## What it is used for

A tithi-seeded Ashtottari variation, used where timing is anchored on the lunar day rather than the nakshatra.

## Source notes

- Engine type `TithiAshtottariDasa` (tithi map `DasaElementMaps.tithi`, ring from `AshtottariDasa`).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/tithi_ashtottari.json` via `DasaGoldenTests`.
