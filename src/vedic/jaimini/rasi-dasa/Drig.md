# Drig Dasa (traditional)

## Summary

Drig dasa is a Jaimini rasi dasa built from trinal (drishti) groupings of signs over a 144-year span, with Narayana-rule sign durations. This is the traditional traditional implementation, distinct from the JHora `drig` wave.

## Identity

- Engine type: `DrigDasa` (a `RasiDasaBase` subclass).
- Access: `chart.dasa(.drigNew)` returns a `DasaTimeline`. The raw `[DasaEntry]` shape is also available by instantiating directly — `DrigDasa(horoscope).MahaDasa(cycle:)` returns `[DasaEntry]`; sub-periods via `antarDasa(_:)`.
- Family/type: traditional Jaimini rasi dasa.
- Not the same engine as the JHora wave `drig` (`DrigWaveDasa`); see [../rasi/Drig.md](../rasi/Drig.md).

## Calculation

### Seed

Strength rules `FindStronger.rulesNarayanaDasaRasi`. The build anchor is the 9th-from-seed sign.

### Sequence and direction

For each of four successive anchor signs, a per-sign trinal helper emits the sign + its three trine offsets, chosen by modality (moveable `[5,8,11]`, fixed `[3,6,9]`, dual `[4,7,10]`), forward or reversed by odd-footed parity. The first 12 of the collected signs form the maha order.

### Period durations

Each sign's length is `NarayanaDasaLength(sign, lord)`. Drig has no shadow-period pass, so durations are the raw Narayana lengths.

### Sub-periods

`antarDasa(_:)` delegates to `NarayanaDasa` (options copied), using the Narayana 12-sub-sign rule.

## What it is used for

A drishti-based Jaimini timeline used alongside Chara/Narayana; the traditional direct companion to the routed JHora `drig` wave.

## Source notes

- Engine type `DrigDasa` (base `RasiDasaBase`); shared length table `NarayanaDasaLength`; antardasa via `NarayanaDasa`.

## Status
