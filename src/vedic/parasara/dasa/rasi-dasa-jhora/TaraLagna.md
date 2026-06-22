# Tara Lagna Dasa

## Summary

Tara Lagna Rasi dasa seeds from the ascendant offset by the Moon's twelfth-of-nakshatra position, runs 12 signs forward/backward by seed parity at a fixed 9 years, with an Atmakaraka-based child order.

## Identity

- Wire id: `tara_lagna` (`DasaId.rasi(.taraLagna)`).
- Engine type: `TaraLagnaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.taraLagna)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The Moon's position within its nakshatra is split into twelfths; the seed is `ascendant + twelfth`. Progression is backward for even seeds, forward for odd, across 12 signs.

### Durations

Each sign is a fixed 9 years. Single cycle.

### Sub-periods

The child order is fixed by the Atmakaraka's sign: backward when in 2/6/8/11 (1-based 1/5/7/10), else forward, recursing to depth.

## What it is used for

A Tara (star-lagna) based Jaimini sign timeline.

## Source notes

- Engine type `TaraLagnaDasa` (chara karakas via `RasiDasaChart`).
- JHora `raasi/tara_lagna.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/tara_lagna.json` via `DasaGoldenTests`.
