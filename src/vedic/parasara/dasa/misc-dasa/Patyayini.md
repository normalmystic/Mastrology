# Patyayini Dasa

## Summary

Patyayini dasa is an annual (varsha/tajaka) dasa: planets are weighted by the longitude arcs between consecutive bodies, distributing the year proportionally.

## Identity

- Wire id: `patyayini` (`DasaId.annual(.patyayini)`).
- Engine type: `PatyayiniDasa` (conforms to `GrahaDasaTimelineSource`; domain `annual`).
- Access: `try chart.dasa(.patyayini)` returns a `DasaTimeline`.
- Family/domain: annual dasa.

## Calculation

### Seed and weights

Chart bodies (excluding the last two rows) are sorted by longitude-in-sign. The first body's arc is its longitude-in-sign; each subsequent body's arc is its gap from the previous. Each planet's weight is `arc / totalArc`.

### Durations

Maha periods follow the sorted order, each lasting `weight × year`. Sub-periods recurse cyclically from the parent index, multiplying by the same weights; offsets are measured in years from birth using the configured year-day length.

### Depth

Depth follows the recursion clamped 1...6.

## What it is used for

Annual (varshaphal) timing, distributing the year among planets by arc separation.

## Source notes

- Engine type `PatyayiniDasa` (chart via `RasiDasaChart`, year length via `DasaYearDuration`).
- JHora `annual/patyayini.py::get_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/patyayini.json` via `DasaGoldenTests`.
