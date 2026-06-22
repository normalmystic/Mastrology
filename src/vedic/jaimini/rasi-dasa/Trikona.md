# Trikona Dasa (traditional)

## Summary

Trikona dasa is a Jaimini rasi dasa ordered by trines over a 144-year cycle, seeded from the strongest trine, with Narayana-rule sign durations. This is the traditional traditional implementation, distinct from the JHora `trikona` wave.

## Identity

- Engine type: `TrikonaDasa` (a `RasiDasaBase` subclass).
- Access: `chart.dasa(.trikonaNew)` returns a `DasaTimeline`. The raw `[DasaEntry]` shape is also available by instantiating directly — `TrikonaDasa(horoscope).MahaDasa(cycle:)` returns `[DasaEntry]`; sub-periods via `antarDasa(_:)`.
- Family/type: traditional Jaimini rasi dasa.
- Not the same engine as the JHora wave `trikona` (`TrikonaWaveDasa`); see [../rasi/Trikona.md](../rasi/Trikona.md).

## Calculation

### Seed

Strength rules `FindStronger.rulesNavamsaDasaRasi`. Trinal strengths are computed for {seed+1, seed+5, seed+9}; the seed becomes the strongest trine sign, then the stronger of {seed, 7th-from-seed}.

### Sequence and direction

The maha sequence is `[1,5,9,2,6,10,3,7,11,4,8,12]`, applied forward when the seed is odd, else reversed.

### Period durations

Each sign's length is `NarayanaDasaLength(sign, lord)`, then a shadow pass appends `12 - firstLength` per sign, giving 12 years per sign and a 144-year cycle.

### Sub-periods

`antarDasa(_:)` delegates to `NarayanaDasa` (options copied), using the Narayana 12-sub-sign rule.

## What it is used for

A trine-ordered Jaimini timeline; the traditional companion to the routed JHora `trikona` wave.

## Source notes

- Engine type `TrikonaDasa` (base `RasiDasaBase`); shared length table `NarayanaDasaLength`; antardasa via `NarayanaDasa`.

## Status
