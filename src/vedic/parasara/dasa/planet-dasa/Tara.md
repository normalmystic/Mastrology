# Tara Dasa

## Summary

Tara dasa is Vimsottari-shaped (120-year span, proportional sub-periods) but uses a per-method nine-planet lord ring and a chart-derived starting lord (strongest planet among the Lagna kendras).

## Identity

- Wire id: `tara` (`DasaId.graha(.tara)`).
- Engine type: `TaraDasa` (conforms to `GrahaDasaTimelineSource`).
- Access: `try chart.dasa(.tara)` returns a `DasaTimeline`.
- Family/domain: graha dasa.

## Calculation

### Seed and chart

Positions come from `JHoraChartAdapter.divisionalChart`. The starting maha lord is the strongest planet among the planets occupying the Lagna kendras (1/4/7/10), grouped by occupant count and resolved by `FindStronger_PyJhora.strongerPlanet`. The first maha is back-dated by the Moon-nakshatra elapsed fraction.

### Sequence and durations

The lord ring and durations depend on `taraMethod`:

- Sanjay Rath: Venus 20, Moon 10, Ketu 7, Saturn 19, Jupiter 16, Mercury 17, Rahu 18, Mars 7, Sun 6.
- Parasara: Venus 20, Sun 6, Moon 10, Mars 7, Rahu 18, Jupiter 16, Saturn 19, Mercury 17, Ketu 7.

Both sum to 120 years; the ring advances cyclically from the starting lord.

### Sub-periods and depth

Each parent splits proportionally by `durations[lord] / 120` over the same ring (Vimsottari-style). Depth follows `DasaPeriodTree.expand`.

## What it is used for

A Vimsottari-shaped timeline re-anchored on chart strength rather than the Moon's nakshatra lord.

## Source notes

- Engine type `TaraDasa` (chart via `JHoraChartAdapter`, strength via `FindStronger_PyJhora`).
- JHora `tara.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/tara.json` via `DasaGoldenTests`.
