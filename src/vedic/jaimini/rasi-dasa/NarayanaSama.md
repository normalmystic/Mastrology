# Narayana Sama Dasa

## Summary

Narayana Sama Rasi dasa is the Narayana timeline run in "sama" mode: the same Lagna-seeded sign progression as Narayana, but each sign takes an equalized period rather than the standard lord-distance length.

## Identity

- Wire id: `narayana_sama` (`DasaId.rasi(.narayanaSama)`).
- Engine type: `NarayanaSamaDasa` ( `NarayanaDasa` subclass with `isSamaDasa = true`; conforms to `DasaTimelineSourceContext`).
- Access: `try chart.dasa(.narayanaSama)` returns a `DasaTimeline` of sign lords (entrypoint `mahaDasa`).
- Family/domain: rasi (sign) dasa.

## Calculation

### Seed and progression

Identical seed and 12-sign progression to the traditional `NarayanaDasa` (Lagna-seeded, parity-based direction).

### Durations

The `isSamaDasa` flag switches the per-sign length from the standard Narayana lord-distance rule to the equalized ("sama") period.

### Sub-periods

Inherited from `NarayanaDasa` (Narayana antardasa progression).

## What it is used for

An equal-period variant of the Narayana timeline.

## Source notes

- Engine type `NarayanaSamaDasa` (subclass of `NarayanaDasa`).
- `/_refactor/Vedic/Jaimini/Dasa/NarayanaSama.cs` ().
- The JHora-wave Narayana is documented at [../rasi/Narayana.md](../rasi/Narayana.md).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/narayana_sama.json` via `DasaGoldenTests`.
