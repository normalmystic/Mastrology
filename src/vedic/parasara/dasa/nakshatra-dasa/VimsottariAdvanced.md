# Vimsottari Advanced Dasa

## Summary

Vimsottari Advanced is the Vimsottari 120-year dasa with a configurable, chart-strength-derived seed body and divisional-chart extrapolation. It is a traditional engine.

## Identity

- Wire id: `vimsottari_advanced` (`DasaId.graha(.vimsottariAdvanced)`).
- Engine type: `VimsottariDasaAdvanced` (conforms to `NakshatraDasa`).
- Access: `try chart.dasa(.vimsottariAdvanced)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa(cycle:)`.
- Family/domain: nakshatra / graha dasa (`entrypoint: .mahaDasa`).

## Calculation

### Seed

On init it builds a bhava-projected horoscope and uses `FindStronger` (Vimsottari graha rules) to pick the stronger of {Moon, Lagna} as the initial seed body. `seedBodyEnum` can override the seed to Lagna, Moon, Jupiter, Utpanna (Moon, nakshatra offset 5), Kshema (offset 4), Aadhaana (offset 8), Maandi, or Gulika (the last two resolved as kalavela special bodies). A `divChart` may extrapolate the seed longitude through a divisional chart.

### Sequence and durations

The lord ring and 120-year lengths are the standard Vimsottari set (`VimsottariDasaSystem.lordCycle()`). The maha timeline is built via `VimsottariDasaSystem.mahaDasa(seed:nakshatraOffset:cycle:)`.

### Sub-periods and depth

Antardasa follows the standard Vimsottari proportional split; the configured nakshatra offset rotates the starting lord/balance.

## What it is used for

Vimsottari timing when the seed should follow chart strength or an alternate seed body (kshema/utpanna/adhana/maandi/gulika) rather than the Moon alone.

## Source notes

- Engine type `VimsottariDasaAdvanced` (seed strength via `FindStronger`, ring via `VimsottariDasaSystem`).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`. No dedicated JHora golden fixture under `tests/jhora-compat/golden/dasa/`; behaviour matches the traditional reference (covered by the advanced-Vimsottari unit tests).
