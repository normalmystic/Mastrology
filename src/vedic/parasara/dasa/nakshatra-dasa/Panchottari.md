# Panchottari Dasa

## Summary

Panchottari is a 105-year nakshatra dasa over a seven-lord ring, seeded cyclically from Anuradha.

## Identity

- Wire id: `panchottari` (`DasaId.graha(.panchottari)`).
- Engine type: `PanchottariDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.panchottari)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraCyclic(seedLord: .sun, direction: 1)` with default seed star 17. The lord lookup anchors the ring at Anuradha.

### Sequence and durations

The lord ring is Sun, Mercury, Saturn, Mars, Venus, Moon, Jupiter with years Sun 12, Mercury 13, Saturn 14, Mars 15, Venus 16, Moon 17, Jupiter 18 — summing to 105 years.

### Sub-periods and depth

Child division is equal; a single base cycle.

## What it is used for

A conditional classical timeline applied under Panchottari eligibility (associated with Cancer-rising / specific Lagna conditions).

## Source notes

- Engine type `PanchottariDasa`; `Panchottari.cs::PanchottariDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/panchottari.json` via `DasaGoldenTests`.
