# Varsha Vimsottari Dasa

## Summary

Varsha Vimsottari is the annual Vimsottari variant produced by the Mudda engine: the Vimsottari proportions compressed into one solar year via the `varsha_vimsottari` entrypoint.

## Identity

- Wire id: `varsha_vimsottari` (`DasaId.annual(.varshaVimsottari)`).
- Engine type: `MuddaDasa` (the `varshaVimsottariDhasaBhukthi` entrypoint; conforms to `GrahaDasaTimelineSource`, domain `annual`). Shares the engine with `mudda` — see [Mudda.md](Mudda.md).
- Access: `try chart.dasa(.varshaVimsottari)` returns a `DasaTimeline`.
- Family/domain: annual dasa.

## Calculation

Mechanically identical to Mudda: start lord from the Moon's nakshatra plus elapsed years, varsha ring `[Sun, Moon, Mars, Rahu, Jupiter, Saturn, Mercury, Ketu, Venus]` with day-weights summing to 360 (one year), and proportional sub-periods. The difference is the JHora entrypoint label (`varsha_vimsottari` vs `mudda`), so callers can select the Varsha Vimsottari naming/output explicitly.

## What it is used for

Annual (varshaphal) Vimsottari timing, addressed by the Varsha Vimsottari name.

## Source notes

- Engine type `MuddaDasa` (varsha-vimsottari entrypoint).
- JHora `annual/mudda.py::varsha_vimsottari_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/varsha_vimsottari.json` via `DasaGoldenTests`.
