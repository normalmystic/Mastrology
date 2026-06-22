# Chaturaaseeti Sama Dasa

## Summary

Chaturaaseeti Sama is an 84-year "sama" (equal) nakshatra dasa: seven lords each holding a fixed 12 years, seeded cyclically from Swati.

## Identity

- Wire id: `chaturaaseeti_sama` (`DasaId.graha(.chaturaaseetiSama)`).
- Engine type: `ChaturashitiSamaDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.chaturaaseetiSama)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraCyclic(seedLord: .sun, direction: 1)` with default seed star 15. The lord lookup anchors the ring at Swati.

### Sequence and durations

The lord ring is Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, each with an equal 12 years — summing to 84 years.

### Sub-periods and depth

Child division is equal; a single base cycle.

## What it is used for

A conditional equal-period timeline applied under Chaturaaseeti Sama eligibility (e.g. the 10th lord in the 10th).

## Source notes

- Engine type `ChaturashitiSamaDasa`; `Chaturashiti Sama.cs::ChaturashitiSamaDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/chaturaaseeti_sama.json` via `DasaGoldenTests`.
