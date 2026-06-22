# Dwadashottari Dasa

## Summary

Dwadashottari is a 112-year nakshatra dasa over an eight-lord ring, seeded in reverse from Revati.

## Identity

- Wire id: `dwadasottari` (`DasaId.graha(.dwadashottari)`).
- Engine type: `DwadashottariDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.dwadashottari)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraCyclic(seedLord: .sun, direction: -1)` with default seed star 27. The lord-of-nakshatra lookup anchors at Revati and walks in reverse (`NakshatraDasaLordLookup.lord(anchoredAt: .Revati, reverse: true)`).

### Sequence and durations

The lord ring is Sun, Jupiter, Ketu, Mercury, Rahu, Mars, Saturn, Moon with years Sun 7, Jupiter 9, Ketu 11, Mercury 13, Rahu 15, Mars 17, Saturn 19, Moon 21 — summing to 112 years.

### Sub-periods and depth

Child division is equal; a single base cycle.

## What it is used for

A conditional classical timeline applied under Dwadashottari eligibility (e.g. navamsa Lagna in the 1st/6th).

## Source notes

- Engine type `DwadashottariDasa`; `Dwadashottari.cs::DwadashottariDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/dwadasottari.json` via `DasaGoldenTests`.
