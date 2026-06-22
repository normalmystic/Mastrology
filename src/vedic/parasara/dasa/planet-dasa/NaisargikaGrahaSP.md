# Naisargika Graha Dasa (SP)

## Summary

The "SP" Naisargika Graha dasa is a fixed equal-period planet dasa: a nine-planet order, each holding 4 years, repeated across three cycles for a 108-year span.

## Identity

- Wire id: `naisargika_graha_sp` (`DasaId.graha(.naisargikaGrahaSP)`).
- Engine type: `NaisargikaGrahaDasaSP` (a `NaisargikaGrahaDasa` subclass; `entrypoint: .mahaDasa`).
- Access: `try chart.dasa(.naisargikaGrahaSP)` returns a `DasaTimeline`; the struct also exposes a traditional `MahaDasa(cycle:)`.
- Family/domain: graha dasa.
- Distinct from the Sanjay-Rath `NaisargikaGrahaDasa` (see [NaisargikaGraha.md](NaisargikaGraha.md)) and the JHora `naisargika` (see [Naisargika.md](Naisargika.md)).

## Calculation

### Sequence and durations

The maha order is Moon, Mercury, Mars, Venus, Jupiter, Sun, Ketu, Rahu, Saturn — nine planets, each a fixed 4 years, repeated three times for 108 years (`dasaLengthInYears` = 108).

### Sub-periods

Antardasa is inherited from `NaisargikaGrahaDasa` (strength-ordered, house-distance-weighted, proportional split).

## What it is used for

An equal-period variant of the Sanjay-Rath Naisargika scheme.

## Source notes

- Engine type `NaisargikaGrahaDasaSP` (base `NaisargikaGrahaDasa`).

## Validation status

Registered in `DasaId.native`, routed by `DasaSystem.route`. No dedicated JHora golden fixture; behaviour matches the traditional reference.
