# Mandooka Dasa (traditional)

## Summary

Mandooka ("frog") dasa is a Jaimini rasi dasa that leaps in alternating steps over a 96-year cycle, with modality-based sign durations. This is the traditional traditional implementation, distinct from the JHora `mandooka` wave.

## Identity

- Engine type: `MandookaDasa` (a `RasiDasaBase` subclass).
- Access: `chart.dasa(.mandookaNew)` returns a `DasaTimeline`. The raw `[DasaEntry]` shape is also available by instantiating directly — `MandookaDasa(horoscope).MahaDasa(cycle:)` returns `[DasaEntry]`; sub-periods via `antarDasa(_:)`.
- Family/type: traditional Jaimini rasi dasa.
- Not the same engine as the JHora wave `mandooka` (`MandookaWaveDasa`); see [../rasi/Mandooka.md](../rasi/Mandooka.md).

## Calculation

### Seed

Strength rules `FindStronger.rulesNavamsaDasaRasi`. The seed sign is shifted from the Lagna sign by +3 (if odd) or -3 (if even); direction is zodiacal when the shifted seed is odd.

### Sequence and direction

The maha "frog-leap" sequence is `[1,3,5,7,9,11,2,4,6,8,10,12]`, applied forward or reversed from the seed.

### Period durations

Sign length is by modality: moveable 7, fixed 8, dual 9 years — summing to 96 years (`dasaLengthInYears` = 96).

### Sub-periods

`antarDasa(_:)` builds 12 sub-signs from `parent + 1` (replaced by its adarsa/mirror sign if even), each `parent.length / 12`.

## What it is used for

A leap-pattern Jaimini timeline; the traditional companion to the routed JHora `mandooka` wave.

## Source notes

- Engine type `MandookaDasa` (base `RasiDasaBase`).

## Status
