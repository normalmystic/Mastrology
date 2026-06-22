# Yogini Dasa

## Summary

Yogini is a 36-year nakshatra dasa over an eight-Yogini ring (named yoginis mapped to planets), with short integer year lengths.

## Identity

- Wire id: `yogini` (`DasaId.graha(.yogini)`).
- Engine type: `YoginiDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.yogini)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()`.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

`nakshatraCyclic(seedLord: .sun, direction: 1)` with default seed star 7. The lord of a nakshatra is `nakshatraLords[(star + 3) % 8]` over the ring [Moon, Sun, Jupiter, Mars, Mercury, Saturn, Venus, Rahu].

### Sequence and durations

The lord ring with years is Moon 1, Sun 2, Jupiter 3, Mars 4, Mercury 5, Saturn 6, Venus 7, Rahu 8 — summing to 36 years.

### Sub-periods and depth

Child division is equal. `baseCycleCount` is 3 and `tribhagiDurationFactor` is 1.0, so the timeline repeats the 36-year ring across three base cycles.

## What it is used for

A short-cycle nakshatra timeline favored in some North-Indian traditions for quick dasa turnover.

## Source notes

- Engine type `YoginiDasa`; `Yogini.cs::YoginiDasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/yogini.json` via `DasaGoldenTests`.
