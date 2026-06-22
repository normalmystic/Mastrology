# Karana Chaturaaseethi Sama Dasa

## Summary

Karana Chaturaaseethi Sama uses the 84-year Chaturaaseeti Sama lord ring but seeds from the karana (half-tithi, 6° of Moon − Sun elongation) instead of the nakshatra.

## Identity

- Wire id: `karana_chaturaaseethi_sama` (`DasaId.graha(.karanaChaturaaseethiSama)`).
- Engine type: `KaranaChaturashitiSamaDasa` (conforms to `NakshatraDasa`, `NakshatraSeedDasa`).
- Access: `try chart.dasa(.karanaChaturaaseethiSama)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa()` (with a `karanaOffset`, default 1, clamped 1...30).
- Family/domain: nakshatra / graha dasa (panchanga-element seeded).

## Calculation

### Seed

`element(source: .karana, span: 6°, lordByElement: DasaElementMaps.karana)`. The element is `Moon − Sun` (sidereal); each 6° karana maps to a lord through `DasaElementMaps.karana`.

### Sequence and durations

The lord ring borrows `ChaturashitiSamaDasa`'s ring: Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, each an equal 12 years (84-year cycle).

### Sub-periods and depth

Child division is equal. (The engine exposes a misnamed `useTithiRemainder` flag mirrored from the reference, but it is never read.)

## What it is used for

A karana-seeded Chaturaaseeti Sama variation for timing anchored on the half-tithi.

## Source notes

- Engine type `KaranaChaturashitiSamaDasa` (karana map `DasaElementMaps.karana`, ring from `ChaturashitiSamaDasa`).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/karana_chaturaaseethi_sama.json` via `DasaGoldenTests`.
