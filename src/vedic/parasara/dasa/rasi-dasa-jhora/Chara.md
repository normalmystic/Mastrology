# Chara Dasa

## Summary

Chara (K.N. Rao) Rasi dasa runs the 12 signs from Lagna (reverse when the 9th house is even-footed), with Narayana durations; the child order at every level is the full maha progression.

## Identity

- Wire id: `chara` (`DasaId.rasi(.chara)`).
- Engine type: `CharaWaveDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.chara)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- The traditional `CharaDasa` is documented at [../rasi-dasa/Chara.md](../rasi-dasa/Chara.md).

## Calculation

### Seed and progression

The maha runs forward from the ascendant sign, or in reverse when the 9th-from-Lagna is even-footed.

### Durations

Per-sign years use Narayana `dhasaDuration` (standard lord). Single cycle.

### Sub-periods

With antardhasa-method 2 the child order at every level is the same full maha progression, recursing to depth.

## What it is used for

The widely used K.N. Rao Chara timeline.

## Source notes

- Engine type `CharaWaveDasa` (Narayana `dhasaDuration`, `RasiDasaWave`).
- JHora `raasi/chara.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/chara.json` via `DasaGoldenTests`.
