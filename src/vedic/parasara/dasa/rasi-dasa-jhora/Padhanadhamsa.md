# Padhanadhamsa Dasa

## Summary

Padhanadhamsa Rasi dasa (Irangatti Rangacharya method) is computed on a Krishna-Mishra navamsa, seeded from the arudha-lagna lord's stronger sign, with modality-based progression and lord-distance durations.

## Identity

- Wire id: `padhanadhamsa` (`DasaId.rasi(.padhanadhamsa)`).
- Engine type: `PadhanadhamsaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.padhanadhamsa)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Chart and seed

A Krishna-Mishra navamsa is derived from D-1. The arudha lagna is computed on D-1; its lord (with Mars/Ketu and Saturn/Rahu co-lord resolution for Scorpio/Aquarius arudhas) is located in the KM navamsa, and the seed is the stronger of that sign and its 7th.

### Progression and durations

Progression is forward/backward by seed parity: step 1 (movable), step 5 (fixed), or a dual offset pattern `[1,4,7,10,5,8,11,2,9,12,3,6]`. Duration: 12 if lord in own sign, 10 if in the 7th, else signs-to-lord by parity.

### Sub-periods

Each child level reuses the same modality progression from the parent sign, splitting `parent/12`, recursing to depth.

## What it is used for

A navamsa-based Jaimini timeline (Rangacharya method).

## Source notes

- Engine type `PadhanadhamsaDasa` (Krishna-Mishra navamsa, arudha lagna).
- JHora `raasi/padhanadhamsa.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/padhanadhamsa.json` via `DasaGoldenTests`.
