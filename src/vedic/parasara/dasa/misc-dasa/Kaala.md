# Kaala Dasa

## Summary

Kaala dasa is a solar-return-anchored graha dasa whose two 120-year half-cycles are split by a birth-time-of-day fraction, with triangular (1...9 / 45) maha and sub weighting over the nine planets.

## Identity

- Wire id: `kaala` (`DasaId.graha(.kaala)`).
- Engine type: `KaalaDasa` (conforms to `GrahaDasaTimelineSource`).
- Access: `try chart.dasa(.kaala)` returns a `DasaTimeline`.
- Family/domain: graha dasa.

## Calculation

### Seed and chart

The timeline begins at the solar return `years/months/sixtyHours` from birth (`JHoraSolarAndRetrograde.nextSolarDate`). A day-segment fraction is computed from the birth time relative to JHora's dawn/day/dusk/night windows (Hindu sunrise via Swiss Ephemeris `swe_rise_trans`).

### Sequence and durations

The 120 years are split into a first cycle (`120 × fraction`) and a second (`120 − first`). Within each cycle the nine planet maha periods are triangular: planet i (1-based) gets `cycleYears × i / 45`. Sub-periods recursively apply the same triangular split, scaled by the day/night phase fraction.

### Depth

Depth follows the recursive expansion clamped to 1...6, with optional duration rounding.

## What it is used for

A solar-return ("varsha") graha timeline weighting periods by time-of-day and triangular planet order.

## Source notes

- Engine type `KaalaDasa` (solar date + sun-rise via `JHoraSolarAndRetrograde` / Swiss Ephemeris).
- JHora `kaala.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/kaala.json` exists. Strict timeline-start parity remains an open validation item (tracked in ``).
