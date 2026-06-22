# Ashtakavarga (Pinda Planet) Dasa

## Summary

Ashtakavarga pinda-planet dasa distributes a 120-year cycle across the 7 planets in proportion to each planet's shodhya pinda.

## Identity

- Wire id: `ashtaka_varga_pinda` (`DasaId.graha(.ashtakaVargaPinda)`).
- Engine type: `AshtakavargaDasa` (pindaPlanet mode; conforms to `GrahaDasaTimelineSource`). Shares the engine with the planet/sign modes — see [AshtakaVargaPlanet.md](AshtakaVargaPlanet.md) and [AshtakaVargaSign.md](AshtakaVargaSign.md).
- Access: `try chart.dasa(.ashtakaVargaPinda)` returns a `DasaTimeline` of grahas.
- Family/domain: graha (planet) dasa.

## Calculation

### Weights

Each of the 7 planets is weighted by its shodhya pinda (`Ashtakavarga.pindas().shodhya`).

### Order and start

The base order is the natural planet sequence or a strength sort (`ashtakavargaSequenceRule`); the start planet is max-strength or user-defined (`ashtakavargaStartRule`). Invalid combinations are rejected (JHora `validate_av_dasha_options`).

### Durations

A 120-year cycle is split among the 7 planets proportional to their pinda weights, residual drift folded into the last share; sub-periods recurse with the same proportional split.

## What it is used for

A pinda-weighted planet timeline.

## Source notes

- Engine type `AshtakavargaDasa` (PINDA_PLANET), `Ashtakavarga.pindas()`.
- JHora `graha/ashtaka_varga.py::get_ashtaka_varga_dhasa_bhukthi` (PINDA_PLANET; ).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/ashtaka_varga_pinda.json` via `DasaGoldenTests`.
