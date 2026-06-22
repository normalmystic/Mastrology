# Karaka Kendraadhi Dasa

## Summary

Karaka Kendraadhi Rasi dasa is the Atmakaraka-seeded form of Kendraadhi: signs ordered by the kendras of the first three houses from the Atmakaraka's sign, with Narayana durations and a complement cycle.

## Identity

- Wire id: `karaka_kendraadhi` (`DasaId.rasi(.karakaKendraadhi)`).
- Engine type: `KendradhiDasa` (karaka variant; conforms to `RasiDasaTimelineSource`). Shares the engine with `lagna_kendraadhi` — see [LagnaKendraadhi.md](LagnaKendraadhi.md).
- Access: `try chart.dasa(.karakaKendraadhi)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The seed base is the sign of the Atmakaraka (first chara karaka), then the stronger of that sign and its 7th. Direction and the kendra offset order `[0,3,6,9,1,4,7,10,2,5,8,11]` follow the same rule as the Lagna variant (Saturn/odd forward, Ketu/even backward).

### Durations

Narayana `dhasaDuration` plus the `12 − dur` complement pass.

### Sub-periods

Child order runs forward/backward from each parent sign with the Saturn/Ketu exceptions, recursing to depth.

## What it is used for

A kendra-ordered Jaimini timeline anchored on the Atmakaraka.

## Source notes

- Engine type `KendradhiDasa` (karaka variant; chara karakas via `RasiDasaChart`).
- JHora `raasi/kendradhi_rasi.py::karaka_kendradhi_rasi_dhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/karaka_kendraadhi.json` via `DasaGoldenTests`.
