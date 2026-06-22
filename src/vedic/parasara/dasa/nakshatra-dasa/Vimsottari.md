# Vimsottari Dasa

## Summary

Vimsottari is the standard 120-year Parashara nakshatra dasa, seeded from the Moon's birth nakshatra. It is the default timing system for most Vedic natal work in this package.

## Identity

- Wire id: `vimsottari` (`DasaId.graha(.vimsottari)`). The `rasi_bhukthi_vimsottari` variant shares the same engine.
- Engine type: `VimsottariDasa` (conforms to `NakshatraDasa`).
- Access: `try chart.dasa(.vimsottari)` returns a `DasaTimeline`. The struct also exposes a traditional `VimsottariDasa(horoscope).MahaDasa(cycle:)` returning `[DasaEntry]` seeded from the Moon.
- Family/domain: nakshatra / graha dasa.

## Calculation

### Seed

The start body is the Moon. `VimsottariDasaSystem.LordOfNakshatra` gives the lord of the Moon's occupied nakshatra. In the routed timeline, the seed longitude resolves through `JHoraSeedResolver`, so options such as birth/kshema/utpanna/adhana seed position and explicit seed-star overrides are honored.

### Sequence and durations

The lord ring is Ketu, Venus, Sun, Moon, Mars, Rahu, Jupiter, Saturn, Mercury. The 120-year cycle is Ketu 7, Venus 20, Sun 6, Moon 10, Mars 7, Rahu 18, Jupiter 16, Saturn 19, Mercury 17. The first period is reduced by the elapsed fraction of the seed nakshatra.

### Sub-periods and depth

Children are split proportionally by the same lord-year durations, so a longer maha-lord receives a larger antardasa share. The tribhagi variation scales years to one third and emits three cycles. JHora depth options can nest deeper rows.

## What it is used for

The primary life-period timeline for general Vedic prediction: planetary maturation, house-lord results, event timing, and report display.

## Source notes

- Engine type `VimsottariDasa` (uses `VimsottariDasaSystem`). Clean-room base, matches standard JHora `vimsottari.py`.

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/vimsottari.json` (and `rasi_bhukthi_vimsottari.json`) via `DasaGoldenTests`.
