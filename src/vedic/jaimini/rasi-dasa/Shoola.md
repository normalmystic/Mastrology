# Shoola Dasa (traditional)

## Summary

Shoola dasa is a Jaimini rasi dasa with a fixed 9 years per sign over a 108-year cycle, seeded from the Lagna. This is the traditional traditional implementation, distinct from the JHora `shoola` wave.

## Identity

- Engine type: `ShoolaDasa` (a `RasiDasaBase` subclass).
- Access: `chart.dasa(.shoolaNew)` returns a `DasaTimeline`. The raw `[DasaEntry]` shape is also available by instantiating directly — `ShoolaDasa(horoscope).MahaDasa(cycle:)` returns `[DasaEntry]`; sub-periods via `antarDasa(_:)`.
- Family/type: traditional Jaimini rasi dasa.
- Not the same engine as the JHora wave `shoola` (`ShoolaWaveDasa`); see [../rasi/Shoola.md](../rasi/Shoola.md).

## Calculation

### Seed

Strength rules `FindStronger.rulesNarayanaDasaRasi`. Seed sign is the Lagna sign, then the stronger of {seed, 7th-from-seed}.

### Sequence and direction

Twelve maha signs run forward (zodiacal) by stepping 1...12 from the seed.

### Period durations

Every sign gets a fixed 9 years, so the full cycle is 108 years (`dasaLengthInYears` = 108). There is no Narayana length table and no shadow pass.

### Sub-periods

`antarDasa(_:)` generates 12 sub-signs from the stronger of {parent sign, its 7th}, each `parent.length / 12`.

## What it is used for

A fixed-length Jaimini sign timeline (often used for longevity/maraka analysis); the traditional companion to the routed JHora `shoola` wave.

## Source notes

- Engine type `ShoolaDasa` (base `RasiDasaBase`).

## Status
