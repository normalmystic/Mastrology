# Karaka Dasa

## Summary

Karaka dasa is a Jaimini chara-karaka dasa: the eight chara karakas (Atmakaraka … Dara/Data karaka) are weighted by the house distance from the karaka to the ascendant.

## Identity

- Wire id: `karaka` (`DasaId.karaka(.karaka)`).
- Engine type: `KarakaDasa` (conforms to `KarakaDasaTimelineSource`; result shape `tupleLord`).
- Access: `try chart.dasa(.karaka)` returns a `DasaTimeline` whose lords are (karaka-name, graha) tuples.
- Family/domain: karaka dasa.

## Calculation

### Karaka order

Planets Sun…Rahu are sorted by descending longitude-in-sign (Rahu uses `30 − longitude`) to assign the chara karakas: atma, amatya, bhratri, maitri, pitri, putra, jnaati, data.

### Durations

Each karaka's maha years equal the house distance from its sign to the ascendant `((house − asc + 12) % 12)`; total = the sum (lifespan). Sub-periods cycle the karaka order from the parent, splitting `distance/lifespan × parentYears`.

### Depth

Depth follows the recursion; durations are rounded.

## What it is used for

A Jaimini karaka-based timeline keyed to the soul-significator order.

## Source notes

- Engine type `KarakaDasa` (chart via `RasiDasaChart`).
- JHora `graha/karaka.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/karaka.json` via `DasaGoldenTests`.
