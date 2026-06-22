# Aayu Dasa

## Summary

Aayu dasa is a longevity (aayurdaya) dasa: each planet's period equals its computed longevity contribution, after reductions (haranas) and amsayu corrections (bharanas). The plain `aayu` id auto-selects Pinda, Nisarga, or Amsa from chart strength.

## Identity

- Wire id: `aayu` (`DasaId.graha(.aayu)`).
- Engine type: `AayuDasa` (conforms to `MixedDasaTimelineSource`).
- Access: `try chart.dasa(.aayu)` returns a `DasaTimeline`. Specific methods are exposed via [PindaAayu.md](PindaAayu.md), [NisargaAayu.md](NisargaAayu.md), and [AmsaAayu.md](AmsaAayu.md).
- Family/domain: graha dasa (mixed-lord result).

## Calculation

### Method selection

When no method is forced, `autoType` picks: Amsa if the stronger of {Lagna, Sun/Moon house} is the ascendant sign; otherwise Pinda when the Sun is stronger than the Moon, else Nisarga.

### Longevity base and reductions

Each planet's base longevity comes from its arc past deep exaltation against a per-method full-longevity table (Pinda or Nisarga) or from the longitude/200 scaling (Amsa). Haranas (astangata/combustion-retrograde, shatru-kshetra, chakrapata, krurodaya) multiply down by the smallest applicable factor; Amsa additionally applies bharana factors. Lagna longevity is derived from the stronger of D-1/D-9 ascendant.

### Sub-periods and depth

Periods expand by equal division across the same planet order, clamped to depth 1...6, with optional rounding.

> Note: JHora marks the source longevity module as not fully implemented; this engine preserves that behaviour rather than repairing the rules.

## What it is used for

Longevity assessment and longevity-weighted timing.

## Source notes

- Engine type `AayuDasa` (chart via `RasiDasaChart`, strength via `FindStronger_PyJhora`).
- JHora `aayu.py::get_dhasa_antardhasa` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixtures `tests/jhora-compat/golden/dasa/aayu.json` and `aayu_maha.json` via `DasaGoldenTests`.
