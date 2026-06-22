# Varnada Dasa

## Summary

Varnada Rasi dasa seeds from the stronger of Lagna/Hora-lagna, runs 12 signs forward/backward by seed parity, with each sign's years measured from the Varnada lagna.

## Identity

- Wire id: `varnada` (`DasaId.rasi(.varnada)`).
- Engine type: `VarnadaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.varnada)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Special lagnas

The Hora lagna is computed from sunrise and elapsed time; the Varnada lagna is derived from the odd/even counts of the Lagna and Hora lagna (summed or differenced per parity match).

### Seed and progression

The seed is the stronger of the ascendant and the Hora-lagna sign; progression is forward for odd seeds, backward for even, across 12 signs.

### Durations

Each sign's years equal `(sign − varnadaLagna) mod 12`. Children walk forward 12 signs from the parent, splitting `parent/12`, recursing to depth.

## What it is used for

A Varnada-lagna-based Jaimini timeline.

## Source notes

- Engine type `VarnadaDasa` (Hora/Varnada lagna math).
- JHora `raasi/varnada.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/varnada.json` via `DasaGoldenTests`.
