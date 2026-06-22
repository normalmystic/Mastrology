# Lagna Kendraadhi Dasa

## Summary

Lagna Kendraadhi Rasi dasa orders signs by the kendras of the first three houses from a Lagna-derived seed, with Narayana durations and a complement cycle.

## Identity

- Wire id: `lagna_kendraadhi` (`DasaId.rasi(.lagnaKendraadhi)`).
- Engine type: `KendradhiDasa` (lagna variant; conforms to `RasiDasaTimelineSource`). Shares the engine with `karaka_kendraadhi` — see [KarakaKendraadhi.md](KarakaKendraadhi.md).
- Access: `try chart.dasa(.lagnaKendraadhi)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- The traditional `LagnaKendradiDasa` is documented at [../rasi-dasa/LagnaKendradi.md](../rasi-dasa/LagnaKendradi.md).

## Calculation

### Seed and progression

The seed is the stronger of the ascendant sign and its 7th. Direction is forward for Saturn-in-seed or odd seeds, backward for Ketu-in-seed or even seeds. The 12-sign maha order visits the kendra offsets `[0,3,6,9,1,4,7,10,2,5,8,11]` from the seed in that direction.

### Durations

Sign years use Narayana `dhasaDuration`, then a complement pass appends `12 − dur` per sign.

### Sub-periods

Child order runs forward/backward from each parent sign by the Saturn/odd vs Ketu exceptions, recursing to depth via `RasiDasaWave.periods`.

## What it is used for

A kendra-ordered Jaimini timeline anchored on the Lagna.

## Source notes

- Engine type `KendradhiDasa` (Narayana `dhasaDuration`).
- JHora `raasi/kendradhi_rasi.py::lagna_kendradhi_rasi_dhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/lagna_kendraadhi.json` via `DasaGoldenTests`.
