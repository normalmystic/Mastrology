# Chakra Dasa

## Summary

Chakra Rasi dasa is a solar-return-anchored 12-sign wheel: the seed depends on the birth time-of-day window (lagna / lagna+1 / lagna-lord house), and each sign runs a fixed 10 years.

## Identity

- Wire id: `chakra` (`DasaId.rasi(.chakra)`).
- Engine type: `ChakraDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.chakra)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Chart and seed

The chart is taken at the solar return (or birth when years/months/sixtyHours are all 1). The seed is chosen by the birth time-of-day: dawn/dusk → `lagna + 1`; day → lagna-lord's house; night → lagna.

### Durations

Each of the 12 signs forward from the seed runs a fixed 10 years (120-year wheel); offsets are measured in years from birth.

### Sub-periods

Children walk forward 12 signs from the parent, splitting `parent/12`, recursing to depth.

## What it is used for

A time-of-day-seeded 12-sign wheel timeline.

## Source notes

- Engine type `ChakraDasa` (solar date + sun-times via `JHoraSolarAndRetrograde`/`SunTime`).
- JHora `raasi/chakra.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/chakra.json` via `DasaGoldenTests`.
