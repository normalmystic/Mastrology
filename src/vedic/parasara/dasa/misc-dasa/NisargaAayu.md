# Nisarga Aayu Dasa

## Summary

Nisarga Aayurdaya is the natural-longevity method of the Aayu family: planet longevity comes from the Nisarga full-longevity table scaled by each planet's arc past deep exaltation, then reduced by haranas.

## Identity

- Wire id: `nisarga_aayu` (`DasaId.graha(.nisargaAayu)`).
- Engine type: `AayuDasa` (forced to the Nisarga method; conforms to `MixedDasaTimelineSource`).
- Access: `try chart.dasa(.nisargaAayu)` returns a `DasaTimeline`. See [Aayu.md](Aayu.md) for the shared mechanics.
- Family/domain: graha dasa (mixed-lord result).

## Calculation

### Longevity base

Each planet uses the Nisarga full-longevity table `[20, 1, 2, 9, 18, 20, 50]` scaled by its arc past deep exaltation (same arc rule as Pinda). The seed lord is the Moon (`"1"`).

### Reductions

Haranas (astangata, shatru-kshetra, chakrapata, krurodaya) multiply down by the smallest factor. Lagna longevity is derived from the stronger of D-1/D-9 ascendant. Nisarga does not apply Amsa bharana factors.

### Sub-periods and depth

Equal division across the planet order, depth clamped 1...6, optional rounding.

## What it is used for

The classical "nisargayu" natural-longevity calculation.

## Source notes

- Engine type `AayuDasa` (Nisarga branch).
- JHora `aayu.py::get_dhasa_antardhasa` (Nisarga) ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/nisarga_aayu.json` via `DasaGoldenTests`.
