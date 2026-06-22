# Ashtakavarga (BAV Planet) Dasa

## Summary

Ashtakavarga BAV-planet dasa distributes a 120-year cycle across the 7 planets in proportion to each planet's Bhinnashtakavarga (BAV) bindu total.

## Identity

- Wire id: `ashtaka_varga_planet` (`DasaId.graha(.ashtakaVargaPlanet)`).
- Engine type: `AshtakavargaDasa` (bavPlanet mode; conforms to `GrahaDasaTimelineSource`). Shares the engine with the pinda/sign modes — see [AshtakaVargaPinda.md](AshtakaVargaPinda.md) and [AshtakaVargaSign.md](AshtakaVargaSign.md).
- Access: `try chart.dasa(.ashtakaVargaPlanet)` returns a `DasaTimeline` of grahas.
- Family/domain: graha (planet) dasa.

## Calculation

### Weights

Each of the 7 planets (Sun…Saturn) is weighted by the sum of its own Bhinnashtakavarga (BAV) bindus.

### Order and start

The base order is the natural planet sequence or a strength sort (`ashtakavargaSequenceRule`, allowing `fixedSunSaturn`); the start planet is max-strength or user-defined (`ashtakavargaStartRule`). Invalid combinations are rejected (JHora `validate_av_dasha_options`).

### Durations

A 120-year cycle is split among the 7 planets proportional to their BAV weights, residual drift folded into the last share; sub-periods recurse with the same proportional split.

## What it is used for

A BAV-weighted planet timeline.

## Source notes

- Engine type `AshtakavargaDasa` (BAV_PLANET), `Ashtakavarga.bav(of:)`.
- JHora `graha/ashtaka_varga.py::get_ashtaka_varga_dhasa_bhukthi` (BAV_PLANET; ).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/ashtaka_varga_planet.json` via `DasaGoldenTests`.
