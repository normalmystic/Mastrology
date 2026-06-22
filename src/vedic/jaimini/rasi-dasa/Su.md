# Su Dasa

## Summary

Su (Sree-lagna) Rasi dasa seeds from the Sree lagna (strengthened against its 7th), runs 12 signs by seed parity with Narayana durations, appends a 12-sign complement pass, and anchors the cycle on the Sree-lagna's within-sign offset.

## Identity

- Wire id: `su` (`DasaId.rasi(.su)`).
- Engine type: `SuDasa` ( `RasiDasaBase` subclass; conforms to `DasaTimelineSourceContext`).
- Access: `try chart.dasa(.su)` returns a `DasaTimeline` of sign lords (entrypoint `mahaDasa`).
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The seed is the Sree-lagna sign, strengthened against its 7th by the Narayana rasi rules. Progression is forward for odd seeds, reverse for even, stepping through the Jaimini order `[0,1,4,7,10,2,5,8,11,3,6,9,12]`.

### Durations

Per-sign years use the Narayana dasa length (`NarayanaDasa.narayanaDasaLength`). A second pass appends each sign for its `12 − length` complement. The full cycle is 144 years, shifted back by the Sree-lagna's fractional position within its sign.

### Sub-periods

Antardasa walks 12 signs in reverse from the parent (same Jaimini step order), splitting `parent/12`.

## What it is used for

A Sree-lagna-anchored Jaimini timeline.

## Source notes

- Engine type `SuDasa` (Jaimini sign math, Narayana length).
- `/_refactor/Vedic/Jaimini/Dasa/Su.cs` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/su.json` via `DasaGoldenTests`.
