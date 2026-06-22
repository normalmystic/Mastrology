# Ashtakavarga (SAV Sign) Dasa

## Summary

Ashtakavarga SAV-sign dasa distributes a 120-year cycle across the 12 signs in proportion to their Sarvashtakavarga (SAV) bindu totals.

## Identity

- Wire id: `ashtaka_varga_sign` (`DasaId.rasi(.ashtakaVargaSign)`).
- Engine type: `AshtakavargaDasa` (savSign mode; conforms to `RasiDasaTimelineSource`). Shares the engine with the planet/pinda modes — see [AshtakaVargaPlanet.md](AshtakaVargaPlanet.md) and [AshtakaVargaPinda.md](AshtakaVargaPinda.md).
- Access: `try chart.dasa(.ashtakaVargaSign)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Weights

The Sarvashtakavarga (SAV) bindu total of each sign is its weight (from the full `Ashtakavarga` build over the working chart).

### Order and start

The base order is zodiacal or strength-sorted (`ashtakavargaSequenceRule`); the start sign is the max-strength sign, the lagna sign, the janma rasi, or a user-defined sign (`ashtakavargaStartRule`). Invalid rule/start combinations are rejected, mirroring JHora's `validate_av_dasha_options`.

### Durations

A 120-year cycle is split across the 12 signs proportional to their SAV weights, with residual drift folded into the last share. Sub-periods recurse with the same proportional split (optional decimal rounding via `ashtakavargaRoundingMode`).

## What it is used for

A bindu-weighted sign timeline.

## Source notes

- Engine type `AshtakavargaDasa` (SAV_SIGN), `Ashtakavarga.sav()`.
- JHora `graha/ashtaka_varga.py::get_ashtaka_varga_dhasa_bhukthi` (SAV_SIGN; ).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/ashtaka_varga_sign.json` via `DasaGoldenTests`.
