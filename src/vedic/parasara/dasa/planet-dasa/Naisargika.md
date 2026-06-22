# Naisargika Dasa

## Summary

Naisargika dasa (JHora/Parasara form) is a fixed-length planet dasa: eight maha lords with natural year lengths summing to 132 years, and house-selected, equally split bhukthis.

## Identity

- Wire id: `naisargika` (`DasaId.graha(.naisargika)`).
- Engine type: `NaisargikaParasaraDasa` (conforms to `GrahaDasaTimelineSource`).
- Access: `try chart.dasa(.naisargika)` returns a `DasaTimeline`.
- Family/domain: graha dasa.
- Distinct from the Sanjay-Rath `NaisargikaGrahaDasa` (see [NaisargikaGraha.md](NaisargikaGraha.md)) and the rasi-form `naisargika_rasi` (see [../rasi-dasa/NaisargikaRasi.md](../rasi-dasa/NaisargikaRasi.md)).

## Calculation

### Seed and chart

Positions come from `JHoraChartAdapter.divisionalChart` for the configured divisional chart. Only Lagna + Sun…Saturn are kept (JHora's Naisargika set).

### Sequence and durations

The maha sequence (insertion order) is Moon 1, Mars 2, Mercury 9, Venus 20, Jupiter 18, Sun 20, Saturn 50, Lagna 12 — summing to 132 years.

### Sub-periods and depth

Bhukthis are house-selected relative to the parent lord's sign using the offset list `[0,3,6,9,1,4,7,10,2,5,8,11]`, collecting the planets occupying each resulting house, then split equally. Lagna and the nodes are removed from bhukthis. Options `naisargikaAntardhasaOption1/2` drop exempt house offsets, and `mahadhasaLordHasNoAntardhasa` removes the maha lord from its own bhukthis. Depth follows `DasaPeriodTree.expand`.

## What it is used for

A natural-strength planet timeline in the JHora/Parasara tradition.

## Source notes

- Engine type `NaisargikaParasaraDasa` (chart via `JHoraChartAdapter`, expansion via `DasaPeriodTree`).
- JHora `naisargika.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/naisargika.json` via `DasaGoldenTests`.
