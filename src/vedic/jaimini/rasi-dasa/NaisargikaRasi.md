# Naisargika Rasi Dasa

## Summary

Naisargika Rasi dasa runs a fixed 12-sign sequence from the Lagna with paramayus-dependent durations (short/middle/long), giving a 96/108/120-year cycle.

## Identity

- Wire id: `naisargika_rasi` (`DasaId.rasi(.naisargikaRasi)`).
- Engine type: `NaisargikaRasiDasa` ( `RasiDasaBase` subclass; conforms to `DasaTimelineSourceContext`).
- Access: `try chart.dasa(.naisargikaRasi)` returns a `DasaTimeline` of sign lords (entrypoint `mahaDasa`).
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

From the Lagna sign, signs run in the fixed offset sequence `[4,2,8,10,12,6,5,11,1,7,9,3]`.

### Durations

By paramayus type: long → 10 years each (120-year cycle), middle (default) → 9 years each (108), short → 7/8/9 by `sign mod 3` (96).

### Sub-periods

Antardasa is unimplemented in the reference source (returns empty), so only maha periods are produced.

## What it is used for

A natural-order Jaimini sign timeline with paramayus length selection.

## Source notes

- Engine type `NaisargikaRasiDasa` (paramayus length table).
- `/_refactor/Vedic/Jaimini/Dasa/Naisargika.cs` ().
- The graha-domain Naisargika dasas are `naisargika` and `naisargika_graha_sp` (see ../planet-dasa/).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/naisargika_rasi.json` via `DasaGoldenTests`.
