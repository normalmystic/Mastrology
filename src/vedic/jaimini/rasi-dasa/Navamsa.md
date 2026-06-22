# Navamsa Dasa (traditional)

## Summary

Navamsa dasa is a Jaimini rasi dasa with a fixed 9 years per sign over a 108-year cycle, seeded from the Lagna with an odd/even adjustment. This is the traditional traditional implementation, distinct from the JHora `navamsa` wave.

## Identity

- Engine type: `NavamsaDasa` (a `RasiDasaBase` subclass).
- Access: `chart.dasa(.navamsaNew)` returns a `DasaTimeline`. The raw `[DasaEntry]` shape is also available by instantiating directly — `NavamsaDasa(horoscope).MahaDasa(cycle:)` returns `[DasaEntry]`; sub-periods via `antarDasa(_:)`.
- Family/type: traditional Jaimini rasi dasa.
- Not the same engine as the JHora wave `navamsa` (`NavamsaWaveDasa`); see [../rasi/Navamsa.md](../rasi/Navamsa.md).

## Calculation

### Seed

Strength rules `FindStronger.rulesNavamsaDasaRasi`. The seed is the Lagna sign; if it is even-footed it is replaced by its adarsa (mirror) sign.

### Sequence and direction

Twelve maha signs run forward by stepping 1...12 from the seed.

### Period durations

Every sign gets a fixed 9 years; the full cycle is 108 years (`dasaLengthInYears` = 108).

### Sub-periods

`antarDasa(_:)` builds 12 sub-signs from `parent + 1` (replaced by its adarsa sign if even), each `parent.length / 12`.

## What it is used for

A fixed-length Jaimini sign timeline anchored on the Lagna; the traditional companion to the routed JHora `navamsa` wave.

## Source notes

- Engine type `NavamsaDasa` (base `RasiDasaBase`).

## Status
