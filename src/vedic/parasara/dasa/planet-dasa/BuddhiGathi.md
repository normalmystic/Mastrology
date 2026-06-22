# Buddhi Gathi Dasa

## Summary

Buddhi Gathi dasa builds a chart-derived (planet, duration) progression by walking houses from the 4th, ordering each house's planets by descending longitude, and deriving durations from house distance with exaltation/debilitation tweaks.

## Identity

- Wire id: `buddhi_gathi` (`DasaId.graha(.buddhiGathi)`).
- Engine type: `BuddhiGathiDasa` (conforms to `GrahaDasaTimelineSource`; `multiCycleCount` 2).
- Access: `try chart.dasa(.buddhiGathi)` returns a `DasaTimeline`.
- Family/domain: graha dasa.

## Calculation

### Seed and chart

Positions come from `JHoraChartAdapter.divisionalChart`. Walking starts from the 4th house from the Lagna.

### Sequence and durations

For each house in turn, the occupying planets are ordered by descending longitude. Each planet's duration is the house distance `(ascHouse + h1 + 12 − planetSign) mod 12`, then `+1` if exalted or `−1` if debilitated (house strength via `FindStronger_PyJhora.houseStrength`). The whole progression repeats for two cycles (`maxCycles` = 2).

### Sub-periods and depth

Each parent equal-splits across the same planet ring starting from the parent lord (`parentDuration / count`). Depth follows `DasaPeriodTree.expand`.

## What it is used for

A chart-strength-derived planet timeline whose order and lengths reflect house placement rather than a fixed lord ring.

## Source notes

- Engine type `BuddhiGathiDasa` (chart via `JHoraChartAdapter`, strength via `FindStronger_PyJhora`).
- JHora `buddhi_gathi.py::_build_buddhigathi_progression / get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/buddhi_gathi.json` via `DasaGoldenTests`.
