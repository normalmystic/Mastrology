# ShatTrimsha Sama Dasa

## Summary

ShatTrimsha Sama is a 36-year nakshatra dasa over an eight-lord ring with 1...8-year graduated lengths, seeded cyclically from Sravana.

## Identity

- Wire id: `shattrimsa_sama` (`DasaId.graha(.shattrimsaSama)`).
- Engine type: `ShatTrimshaSamaDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.shattrimsaSama)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraCyclic(seedLord: .moon, direction: 1)` with default seed star 22. The lord lookup anchors the ring at Sravana.

### Sequence and durations

The lord ring is Moon, Sun, Jupiter, Mars, Mercury, Saturn, Venus, Rahu with years Moon 1, Sun 2, Jupiter 3, Mars 4, Mercury 5, Saturn 6, Venus 7, Rahu 8 — summing to 36 years.

### Sub-periods and depth

Child division is equal; `baseCycleCount` is 3, so the 36-year ring repeats across three base cycles.

## What it is used for

A conditional 36-year timeline applied under ShatTrimsha Sama eligibility (day/night birth and Lagna conditions).

## Source notes

- Engine type `ShatTrimshaSamaDasa`; `ShatTrimsha Sama.cs::ShatTrimshaSamaDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/shattrimsa_sama.json` via `DasaGoldenTests`.
