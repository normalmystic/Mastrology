# Rasi Bhukthi Vimsottari Dasa

## Summary

Rasi Bhukthi Vimsottari is the Vimsottari maha-dasa with rasi (sign) sub-periods: each graha maha is divided into twelve equal sign bhukthis cycling from the maha lord's sign.

## Identity

- Wire id: `rasi_bhukthi_vimsottari` (`DasaId.graha(.rasiBhukthiVimsottari)`).
- Engine type: `VimsottariDasa` (the rasi-bhukthi branch of `VimsottariDasa+Paths`; conforms to `MixedDasaTimelineSource`).
- Access: `try chart.dasa(.rasiBhukthiVimsottari)` returns a `DasaTimeline` with mixed graha→rasi lords.
- Family/domain: graha dasa (mixed maha-graha / antara-rasi).

## Calculation

### Seed and sequence

Maha periods are the standard Vimsottari ring (Ketu 7, Venus 20, Sun 6, Moon 10, Mars 7, Rahu 18, Jupiter 16, Saturn 19, Mercury 17), seeded by the `nak − seedStar + 3` adhipati rule from the Moon's nakshatra.

### Sub-periods and depth

Each maha is split into 12 equal sign periods (`mahaDuration / 12`) cycling forward from the maha lord's rasi. This variation is supported only at antara depth — deeper requests throw `unsupportedOption`. The tribhagi variation scales the ring and repeats cycles.

## What it is used for

A Vimsottari reading where sub-periods are expressed as transiting signs rather than sub-lords.

## Source notes

- Engine type `VimsottariDasa` (rasi-bhukthi path; shares `VimsottariDasaSystem` ring and `RasiDasaChart` sign lookup).
- JHora `vimsottari.py` rasi-bhukthi variation ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/rasi_bhukthi_vimsottari.json` via `DasaGoldenTests`.
