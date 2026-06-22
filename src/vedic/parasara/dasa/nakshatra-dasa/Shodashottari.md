# Shodashottari Dasa

## Summary

Shodashottari is a 116-year nakshatra dasa over a seven-lord ring (Ketu replaces the lunar nodes set), seeded cyclically from Pushya.

## Identity

- Wire id: `shodasottari` (`DasaId.graha(.shodashottari)`).
- Engine type: `ShodashottariDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.shodashottari)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraCyclic(seedLord: .sun, direction: 1)` with default seed star 8. The lord-of-nakshatra lookup anchors the ring at Pushya (`NakshatraDasaLordLookup.lord(anchoredAt: .Pushya)`).

### Sequence and durations

The lord ring is Sun, Mars, Jupiter, Saturn, Ketu, Moon, Mercury, Venus with years Sun 11, Mars 12, Jupiter 13, Saturn 14, Ketu 15, Moon 16, Mercury 17, Venus 18 — summing to 116 years.

### Sub-periods and depth

Child division is equal; a single base cycle.

## What it is used for

A conditional classical timeline applied under Shodashottari eligibility (Lagna/nakshatra conditions).

## Source notes

- Engine type `ShodashottariDasa`; `Shodashottari.cs::ShodashottariDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/shodasottari.json` via `DasaGoldenTests`.
