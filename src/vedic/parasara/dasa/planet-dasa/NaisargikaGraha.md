# Naisargika Graha Dasa (traditional, Sanjay Rath)

## Summary

Naisargika Graha dasa is a fixed-length planet (graha) dasa in the Sanjay-Rath style: an eight-step planetary order with naisargika (natural) year lengths summing to 120 years. This is the traditional traditional implementation.

## Identity

- Engine type: `NaisargikaGrahaDasa` (a `PlanetDasa` subclass).
- Access: `chart.dasa(.naisargikaGrahaNew)` returns a `DasaTimeline`, routed through the thin `NaisargikaGrahaDasaNew` subclass (`NaisargikaGrahaDasa` is the base of `NaisargikaGrahaDasaSP`, so the base cannot conform directly). The raw `[DasaEntry]` shape is also available by instantiating directly — `NaisargikaGrahaDasaNew(horoscope).MahaDasa(cycle:)` returns `[DasaEntry]`; sub-periods via `antarDasa(_:)`.
- Family/type: traditional planet dasa.
- Distinct from the routed `naisargika` (`NaisargikaParasaraDasa`, a JHora graha dasa) — see [Naisargika.md](Naisargika.md) — and from the rasi-form `naisargika_rasi` (`NaisargikaRasiDasa`) in [../rasi-dasa/NaisargikaRasi.md](../rasi-dasa/NaisargikaRasi.md).

## Calculation

### Seed and strengths

On init it computes co-lords — stronger of {Mars, Ketu} for Scorpio and {Saturn, Rahu} for Aquarius — then rasi strengths via `FindStronger.rulesNaisargikaDasaRasi` (kendras from the Lagna sign) and graha strengths via `FindStronger.rulesNaisargikaDasaGraha`.

### Sequence and durations

The maha order is fixed: Moon, Mars, Mercury, Venus, Jupiter, Sun, Saturn, Lagna. Natural year lengths are Sun 20, Moon 1, Mars 2, Mercury 9, Jupiter 18, Venus 20, Saturn 50, Lagna 0 — summing to 120 years (`dasaLengthInYears` = 120).

### Sub-periods

`antarDasa(_:)` orders antardasa grahas by the precomputed strengths starting from the dasa sign's kendra, then assigns weights by house-distance between the dasa-lord sign and each antar-lord sign (7→12, 1→42, 4/8→21, 5/9→28, 2/3/6/10/11/12→84) and splits `parent.length` proportionally. By default it excludes the nodes and the dasa lord itself (`excludeNodes`, `excludeDasaLord`); optional `exclude3_10` / `exclude2_6_11_12` filters are available.

## What it is used for

A natural-strength planet timeline in the Sanjay-Rath tradition, used as an alternative to nakshatra-seeded graha dasas.

## Source notes

- Engine type `NaisargikaGrahaDasa` (base `PlanetDasa`); strength rules via `FindStronger`.

## Status
