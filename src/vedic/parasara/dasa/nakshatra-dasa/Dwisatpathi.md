# Dwisaptati Sama Dasa

## Summary

Dwisaptati Sama is a 72-year "sama" (equal) nakshatra dasa: eight lords each holding a fixed 9 years, seeded cyclically from Moola.

## Identity

- Wire id: `dwisatpathi` (`DasaId.graha(.dwisatpathi)`).
- Engine type: `DwisaptatiSamaDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.dwisatpathi)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraCyclic(seedLord: .sun, direction: 1)` with default seed star 19. The lord lookup anchors the ring at Moola.

### Sequence and durations

The lord ring is Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, Rahu, each with an equal 9 years — summing to 72 years.

### Sub-periods and depth

Child division is equal; `baseCycleCount` is 2, so the 72-year ring repeats across two base cycles.

## What it is used for

A conditional equal-period timeline applied under Dwisaptati Sama eligibility (e.g. Lagna lord in the Lagna).

## Source notes

- Engine type `DwisaptatiSamaDasa`; `Dwisaptati Sama.cs::DwisaptatiSamaDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/dwisatpathi.json` via `DasaGoldenTests`.
