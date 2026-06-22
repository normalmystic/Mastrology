# Lagna Kendradi Dasa (traditional)

## Summary

Lagna Kendradi Rasi dasa is a Jaimini rasi dasa ordered by kendras-from-Lagna over a 144-year cycle, with Narayana-rule sign durations. This is the traditional traditional implementation, distinct from the JHora `lagna_kendraadhi` wave.

## Identity

- Engine type: `LagnaKendradiDasa` (a `RasiDasaBase` subclass).
- Access: `chart.dasa(.lagnaKendradiNew)` returns a `DasaTimeline`. The raw `[DasaEntry]` shape is also available by instantiating directly — `LagnaKendradiDasa(horoscope).MahaDasa(cycle:)` returns `[DasaEntry]`; sub-periods via `antarDasa(_:)`.
- Family/type: traditional Jaimini rasi dasa.
- Not the same engine as the JHora wave `lagna_kendraadhi` (`KendradhiDasa`, lagna variant); see [../rasi/LagnaKendraadhi.md](../rasi/LagnaKendraadhi.md).

## Calculation

### Seed

Strength rules `FindStronger.rulesNarayanaDasaRasi`. The start sign is the stronger of {seed, 7th-from-seed}.

### Sequence and direction

The maha sequence is the kendra grouping `[1,4,7,10,2,5,8,11,3,6,9,12]`, applied from `start + 1`, forward or reversed by `isZodiacal()` (odd parity, with Saturn/Ketu exceptions flipping direction).

### Period durations

Each sign's length is `NarayanaDasaLength(sign, planetLord)`, then a shadow pass appends `12 - firstLength` per sign, giving 12 years per sign and a 144-year cycle.

### Sub-periods

`antarDasa(_:)` delegates to `NarayanaDasa` (options copied), using the Narayana 12-sub-sign rule.

## What it is used for

A kendra-ordered Jaimini timeline; the traditional companion to the routed JHora `lagna_kendraadhi` wave.

## Source notes

- Engine type `LagnaKendradiDasa` (base `RasiDasaBase`); shared length table `NarayanaDasaLength`; antardasa via `NarayanaDasa`.

## Status
