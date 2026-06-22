# Trikona Dasa

## Summary

Trikona Rasi dasa seeds from the strongest of the trines (1st/5th/9th), runs the 12 signs forward (odd seed) or backward (even seed), with Narayana durations.

## Identity

- Wire id: `trikona` (`DasaId.rasi(.trikona)`).
- Engine type: `TrikonaWaveDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.trikona)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- The traditional `TrikonaDasa` is documented at [../rasi-dasa/Trikona.md](../rasi-dasa/Trikona.md).

## Calculation

### Seed and progression

The seed is the strongest of the trines from Lagna (1st/5th/9th, compared pairwise). Progression runs forward when the seed is odd, backward when even, across 12 signs.

### Durations

Per-sign years use Narayana `dhasaDuration`. Single cycle.

### Sub-periods

The child order at every level runs forward/backward from the parent by its parity, recursing to depth.

## What it is used for

A trine-ordered Jaimini timeline.

## Source notes

- Engine type `TrikonaWaveDasa` (Narayana `dhasaDuration`, `RasiDasaWave`).
- JHora `raasi/trikona.py::trikona_dhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/trikona.json` via `DasaGoldenTests`.
