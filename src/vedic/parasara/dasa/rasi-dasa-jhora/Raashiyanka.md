# Raashiyanka Dasa

## Summary

Raashiyanka Rasi dasa seeds from the navamsa position of the ascendant lord (configurable Tara-Chand-Shastri / Ganesh-Dutt-Pathak method), runs the 12 signs forward, with configurable per-sign durations and sub-period split.

## Identity

- Wire id: `raashiyanka` (`DasaId.rasi(.raashiyanka)`).
- Engine type: `RaashiyankaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.raashiyanka)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The ascendant lord is located in the navamsa. Tara-Chand-Shastri seeds directly from that navamsa sign; Ganesh-Dutt-Pathak seeds from the navamsa lagna or the lord's navamsa depending on which of Lagna / lord-in-D1 is stronger. The maha runs forward 12 signs from the seed (`raashiyankaProgressionMethod`).

### Durations

Per-sign years follow `raashiyankaDurationMethod`: K.N. Rao lord-distance (12 own / 10 seventh / else distance), Sanjay-Rath fixed 7/8/9 by modality, or a `reference` variant adding a house-strength/exaltation guard.

### Sub-periods

Children rotate the maha order from each parent; the split is equal or proportional to the per-sign durations (`raashiyankaSublevelSplit`), recursing to depth.

## What it is used for

A navamsa-lord-seeded Jaimini timeline with method options.

## Source notes

- Engine type `RaashiyankaDasa` (navamsa lord seed, configurable methods).
- JHora `raasi/raashiyanka.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/raashiyanka.json` via `DasaGoldenTests`.
