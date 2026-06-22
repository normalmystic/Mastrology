# Pinda Aayu Dasa

## Summary

Pinda Aayurdaya is the body-based longevity method of the Aayu family: planet longevity comes from the Pinda full-longevity table scaled by each planet's arc past deep exaltation, then reduced by haranas.

## Identity

- Wire id: `pinda_aayu` (`DasaId.graha(.pindaAayu)`).
- Engine type: `AayuDasa` (forced to the Pinda method; conforms to `MixedDasaTimelineSource`).
- Access: `try chart.dasa(.pindaAayu)` returns a `DasaTimeline`. See [Aayu.md](Aayu.md) for the shared mechanics.
- Family/domain: graha dasa (mixed-lord result).

## Calculation

### Longevity base

Each planet (Sun…Saturn) uses the Pinda full-longevity table `[19, 25, 15, 12, 15, 21, 20]` scaled by its arc past deep exaltation: arc > 180° → `full × arc/360`, else `full − full × arc/360`. The seed lord is the Sun (`"0"`).

### Reductions

Haranas (astangata, shatru-kshetra, chakrapata, krurodaya) multiply down by the smallest applicable factor. Lagna longevity is derived from the stronger of D-1/D-9 ascendant. Pinda does not apply Amsa bharana factors.

### Sub-periods and depth

Equal division across the planet order, depth clamped 1...6, optional rounding.

## What it is used for

The classical "pindayu" longevity calculation.

## Source notes

- Engine type `AayuDasa` (Pinda branch).
- JHora `aayu.py::get_dhasa_antardhasa` (Pinda) ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/pinda_aayu.json` via `DasaGoldenTests`.
