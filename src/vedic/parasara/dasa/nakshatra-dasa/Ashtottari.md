# Ashtottari Dasa

## Summary

Ashtottari is a 108-year nakshatra dasa over an eight-lord ring (Ketu omitted), with a JHora-specific seed-star segmentation.

## Identity

- Wire id: `ashtottari` (`DasaId.graha(.ashtottari)`).
- Engine type: `AshtottariDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.ashtottari)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraAshtottari` seeding with default seed star 6. The lord-of-nakshatra mapping uses the Ashtottari star segmentation rather than a simple fixed lookup.

### Sequence and durations

The lord ring is Sun, Moon, Mars, Mercury, Saturn, Jupiter, Rahu, Venus (no Ketu). The 108-year cycle is Sun 6, Moon 15, Mars 8, Mercury 17, Saturn 10, Jupiter 19, Rahu 12, Venus 21.

### Sub-periods and depth

Child division is proportional. `tribhagiCycleMultiplier` is 1, so even under the tribhagi variation it does not emit three repeated cycles (years scale but the cycle count stays one).

## What it is used for

An alternate classical timing lens applied under Ashtottari eligibility conditions (e.g. certain Lagna/Rahu placements).

## Source notes

- Engine type `AshtottariDasa`; `Ashtottari.cs::AshtottariDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/ashtottari.json` via `DasaGoldenTests`.
