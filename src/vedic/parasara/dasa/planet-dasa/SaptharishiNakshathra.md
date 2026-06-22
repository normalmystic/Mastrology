# Saptharishi Nakshathra Dasa

## Summary

Saptharishi Nakshathra dasa is a nakshatra-lord dasa: ten maha lords (the seed nakshatra and the nine preceding ones), each a fixed 10 years, beginning at birth.

## Identity

- Wire id: `saptharishi_nakshathra` (`DasaId.nakshatra(.saptharishiNakshathra)`).
- Engine type: `SaptharishiNakshatraDasa` (conforms to `NakshatraLordDasaTimelineSource`; result shape `nakshatraLord`).
- Access: `try chart.dasa(.saptharishiNakshathra)` returns a `DasaTimeline` whose lords are nakshatras (not grahas).
- Family/domain: nakshatra dasa.

## Calculation

### Seed

The seed nakshatra is `seed.value / arcLength` from `JHoraSeedResolver.nakshatraSeedLongitude`.

### Sequence and durations

The ten maha lords are `seedNak − index (mod 27)` for index 0...9 — i.e. the seed star and the nine preceding stars — each 10 years (100-year frame). The tribhagi variation runs three cycles of one-third (≈3.33-year) maha periods.

### Sub-periods and depth

Each parent expands over ten consecutive descending nakshatras from the parent lord; the antardasa start index and direction follow `antardhasaOption` (sameForward/backward, next…, previous…), each child `parentDuration / 10`. Depth follows `DasaPeriodTree.expand`.

## What it is used for

A nakshatra-based timeline keyed to the Saptharishi (seven-sages) reckoning.

## Source notes

- Engine type `SaptharishiNakshatraDasa` (seed via `JHoraSeedResolver`, expansion via `DasaPeriodTree`).
- JHora `saptharishi_nakshathra.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/saptharishi_nakshathra.json` via `DasaGoldenTests`.
