# Nirayaana Shoola Dasa

## Summary

Nirayaana Shoola Rasi dasa seeds from the 2nd-from-seed (strengthened against its 7th), runs 12 signs by seed parity at 7/8/9-by-modality years (96-year cycle), with Narayana sub-periods.

## Identity

- Wire id: `nirayaana_shoola` (`DasaId.rasi(.nirayaanaShoola)`).
- Engine type: `NirayaanaShoolaDasa` ( `RasiDasaBase` subclass; conforms to `DasaTimelineSourceContext`).
- Access: `try chart.dasa(.nirayaanaShoola)` returns a `DasaTimeline` of sign lords (entrypoint `mahaDasa`).
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The seed is `seedSign + 2`, strengthened against its 7th by the Narayana rasi rules. Progression is forward for odd seeds, reverse for even, across 12 signs.

### Durations

Per-sign years are 7/8/9 by `sign mod 3` (movable/fixed/dual), giving a 96-year cycle, with the standard cycle offset applied.

### Sub-periods

Antardasa delegates to `NarayanaDasa.antarDasa` (Narayana progression) on the parent period.

## What it is used for

A maraka/longevity Jaimini timeline (2nd-seeded Shoola form). Closely related to the JHora-wave `niryaana` ([../rasi/Niryaana.md](../rasi/Niryaana.md)).

## Source notes

- Engine type `NirayaanaShoolaDasa` (Jaimini sign math, Narayana antardasa).
- `/_refactor/Vedic/Jaimini/Dasa/NirayaanaShoola.cs` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/nirayaana_shoola.json` via `DasaGoldenTests`.
