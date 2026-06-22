# Karaka Kendradi Graha Dasa

## Summary

Karaka Kendradi Graha dasa is a chart-strength-ordered planet dasa over a 120-year frame, seeded from the Atmakaraka and ordered by kendras from its sign, with karaka-distance-derived lengths and equal nine-fold sub-periods.

## Identity

- Wire id: `karaka_kendradi_graha` (`DasaId.graha(.karakaKendradiGraha)`).
- Engine type: `KarakaKendradiGrahaDasa` (a `PlanetDasa` subclass; `entrypoint: .mahaDasa`).
- Access: `try chart.dasa(.karakaKendradiGraha)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa(cycle:)`.
- Family/domain: graha dasa.

## Calculation

### Seed and strengths

The seed body is the strongest karaka (Atmakaraka) via `BodyKarakaComparer.sort` over Sun…Rahu. Rasi strengths are grouped by kendra/panaphara/apoklima from the seed sign, ordered by `FindStronger.rulesKarakaKendradiGrahaDasaRasi`, with a forward/backward decision from seed parity and Saturn/Ketu placement. Graha strengths flatten these into a planet order.

### Sequence and durations

Maha lords follow the strength order. Each planet's length comes from `KarakaKendradiGrahaDasaLength.lengthOfDasa`. A second pass appends shadow periods of `|length − vimsottariYear|`.

### Sub-periods

Antardasa runs the strength order starting from the parent lord, with each sub-period an equal `parent.length / 9`.

## What it is used for

A Jaimini-flavored planet timeline anchored on the Atmakaraka and kendra strength.

## Source notes

- Engine type `KarakaKendradiGrahaDasa` (base `PlanetDasa`; lengths via `KarakaKendradiGrahaDasaLength`).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`. No dedicated JHora golden fixture; behaviour matches the traditional reference.
