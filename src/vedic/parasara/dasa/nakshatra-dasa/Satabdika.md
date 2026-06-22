# Shatabdika Dasa

## Summary

Shatabdika is a 100-year nakshatra dasa over a seven-lord ring with graduated 5/10/20/30-year lengths, seeded cyclically from Revati.

## Identity

- Wire id: `satabdika` (`DasaId.graha(.satabdika)`).
- Engine type: `ShatabdikaDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.satabdika)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraCyclic(seedLord: .sun, direction: 1)` with default seed star 27. The lord lookup anchors the ring at Revati.

### Sequence and durations

The lord ring is Sun, Moon, Venus, Mercury, Jupiter, Mars, Saturn with years Sun 5, Moon 5, Venus 10, Mercury 10, Jupiter 20, Mars 20, Saturn 30 — summing to 100 years.

### Sub-periods and depth

Child division is equal; a single base cycle.

## What it is used for

A conditional classical 100-year timeline applied under Shatabdika eligibility.

## Source notes

- Engine type `ShatabdikaDasa`; `Shatabdika.cs::ShatabdikaDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/satabdika.json` via `DasaGoldenTests`.
