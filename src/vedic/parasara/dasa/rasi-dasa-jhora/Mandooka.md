# Mandooka Dasa

## Summary

Mandooka (K.N. Rao) Rasi dasa seeds from the stronger of Lagna/7th and reads its 12-sign "frog-leap" order from a per-seed table (reverse for even seeds), with K.N. Rao lord-distance durations.

## Identity

- Wire id: `mandooka` (`DasaId.rasi(.mandooka)`).
- Engine type: `MandookaWaveDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.mandooka)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.
- The traditional `MandookaDasa` is documented at [../rasi-dasa/Mandooka.md](../rasi-dasa/Mandooka.md).

## Calculation

### Seed and progression

The seed is the stronger of the ascendant sign and its 7th. The global 12-sign order comes from the `dhasaOrder[seed]` table (forward or reverse by seed parity).

### Durations

K.N. Rao duration: signs-to-lord by parity (+1), 12 if lord in own sign, 10 if lord in the 7th. Single cycle.

### Sub-periods

Child order rotates the global order to start at each parent sign, recursing to depth.

## What it is used for

A leap-pattern Jaimini timeline (K.N. Rao form).

## Source notes

- Engine type `MandookaWaveDasa` (per-seed order table, K.N. Rao duration).
- JHora `raasi/mandooka.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/mandooka.json` via `DasaGoldenTests`.
