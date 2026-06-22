# Moola Dasa

## Summary

Moola dasa is a chart-strength-ordered planet dasa over a 120-year frame, with per-planet lengths derived from each planet's distance to its moolatrikona sign and Vimsottari-based shadow periods.

## Identity

- Wire id: `moola` (`DasaId.graha(.moola)`).
- Engine type: `MoolaDasa` (a `PlanetDasa` subclass; `entrypoint: .mahaDasa`).
- Access: `try chart.dasa(.moola)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa(cycle:)`.
- Family/domain: graha dasa.

## Calculation

### Seed and strengths

The seed body defaults to the Sun. Rasi strengths are grouped by kendra/panaphara/apoklima from the seed sign, ordered by `FindStronger.rulesMoolaDasaRasi`, with a forward/backward decision from seed parity and Saturn/Ketu placement. Graha strengths flatten these grouped signs into a planet order.

### Sequence and durations

Maha lords follow the strength order. Each planet's length is `numHousesBetween(grahaSign, moolatrikonaSign) − 1` (±1 for exaltation/debilitation), subtracted from the Vimsottari year for that planet (zero falls back to the full Vimsottari year, negatives are made positive). A second pass appends shadow periods of `length − vimsottariYear`.

### Sub-periods

Antardasa runs the strength order starting from the parent lord, each split by `vimsottariYear / 120 × parent.length`.

## What it is used for

A planet timeline emphasizing moolatrikona distance and chart strength, in the Parasara tradition.

## Source notes

- Engine type `MoolaDasa` (base `PlanetDasa`; lengths via `VimsottariDasaSystem` and moolatrikona).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`. No dedicated JHora golden fixture; behaviour matches the traditional reference.
