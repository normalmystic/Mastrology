# Amsa Aayu Dasa

## Summary

Amsa Aayurdaya is the navamsa-based longevity method of the Aayu family: planet longevity comes from a longitude/200 amsa scaling, reduced by haranas and then adjusted by bharana factors.

## Identity

- Wire id: `amsa_aayu` (`DasaId.graha(.amsaAayu)`).
- Engine type: `AayuDasa` (forced to the Amsa method; conforms to `MixedDasaTimelineSource`).
- Access: `try chart.dasa(.amsaAayu)` returns a `DasaTimeline`. See [Aayu.md](Aayu.md) for the shared mechanics.
- Family/domain: graha dasa (mixed-lord result).

## Calculation

### Longevity base

Each planet's base is `(longitude × 60 / 200) mod 12` (the amsa scaling). The seed lord is `"2"` when the method is forced.

### Reductions and bharana

Haranas apply (krurodaya is skipped for amsayu), then bharana factors multiply: retrograde / debilitated planets get ×3; navamsa/drekkana own-sign or exaltation conditions get ×2. Lagna longevity uses the stronger of D-1/D-9 ascendant.

### Sub-periods and depth

Equal division across the planet order, depth clamped 1...6, optional rounding.

## What it is used for

The classical "amsayu" navamsa-weighted longevity calculation.

## Source notes

- Engine type `AayuDasa` (Amsa branch).
- JHora `aayu.py::get_dhasa_antardhasa` (Amsa) ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/amsa_aayu.json` via `DasaGoldenTests`.
