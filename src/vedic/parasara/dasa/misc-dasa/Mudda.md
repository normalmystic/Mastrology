# Mudda Dasa

## Summary

Mudda (Varsha Vimsottari) dasa is an annual Vimsottari: the 120-year proportions are compressed into one solar year, starting from a lord derived from the Moon's nakshatra plus the elapsed years.

## Identity

- Wire id: `mudda` (`DasaId.annual(.mudda)`).
- Engine type: `MuddaDasa` (conforms to `GrahaDasaTimelineSource`; domain `annual`). The same engine also serves `varsha_vimsottari` — see [VarshaVimsottari.md](VarshaVimsottari.md).
- Access: `try chart.dasa(.mudda)` returns a `DasaTimeline`.
- Family/domain: annual dasa.

## Calculation

### Seed

From the Moon's nakshatra the natal Vimsottari lord is found; the Mudda start lord is `varshaLords[(natalLord + years) % 9]`. The start is back-dated by the elapsed fraction of the seed nakshatra times the lord's varsha-day period.

### Durations

Lords cycle the varsha ring `[Sun, Moon, Mars, Rahu, Jupiter, Saturn, Mercury, Ketu, Venus]` with day-weights `{Sun 18, Moon 30, Mars 21, Rahu 54, Jupiter 48, Saturn 57, Mercury 51, Ketu 21, Venus 60}` (sum 360 days = 1 year). Maha = `weight × yearDays / 360`; sub-periods split proportionally by `weight/360`.

### Depth

Depth follows the recursion clamped 1...6, with rounding.

## What it is used for

Annual (varshaphal) prediction compressing Vimsottari into the solar year.

## Source notes

- Engine type `MuddaDasa` (year length via `DasaYearDuration`).
- JHora `annual/mudda.py::mudda_dhasa_bhukthi` ().

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`; golden fixture `tests/jhora-compat/golden/dasa/mudda.json` via `DasaGoldenTests`.
