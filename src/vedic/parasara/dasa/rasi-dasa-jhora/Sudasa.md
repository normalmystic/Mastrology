# Sudasa Dasa

## Summary

Sudasa (Sree-lagna Kendraadhi) Rasi dasa seeds from the Sree-lagna sign, orders signs by the kendras of the first three houses, uses Narayana durations (first maha scaled by the Sree-lagna fraction left), and follows with a complement cycle.

## Identity

- Wire id: `sudasa` (`DasaId.rasi(.sudasa)`).
- Engine type: `SudasaDasa` (conforms to `RasiDasaTimelineSource`).
- Access: `try chart.dasa(.sudasa)` returns a `DasaTimeline` of sign lords.
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

The Sree-lagna is `ascendantLongitude + (Moon mod 13°20′) × 27`, reduced to a sign and longitude. Direction is by Sree-lagna sign parity with Saturn/Ketu exceptions. The maha order visits the kendra offsets `[0,3,6,9,1,4,7,10,2,5,8,11]`.

### Durations

Narayana `dhasaDuration` per sign; the first maha is scaled by the fraction of the Sree-lagna sign still to elapse. The complement pass uses `12 − dur/12^(depth−1)` (dropping non-positive complements).

### Sub-periods

Child order uses the antardhasa-option-2 seed (stronger of parent and its 7th), stepping by sign parity, recursing to depth.

## What it is used for

A Sree-lagna-anchored Jaimini timeline emphasizing prosperity (sree) timing.

## Source notes

- Engine type `SudasaDasa` (Sree-lagna via `drik.sree_lagna`).
- JHora `raasi/sudasa.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/sudasa.json` via `DasaGoldenTests`.
