# Narayana Dasa (traditional)

## Summary

Narayana (Padakrama) dasa is a Jaimini rasi (sign) dasa: a 144-year sign timeline seeded from the Lagna, with sign durations from the Narayana year-length rule. This is the traditional traditional implementation, distinct from the JHora `narayana` wave.

## Identity

- Engine type: `NarayanaDasa` (a `RasiDasaBase` subclass); routed through the thin `NarayanaDasaNew` subclass (`NarayanaDasa` is the base of `NarayanaSamaDasa`, so the base cannot conform directly).
- Access: `chart.dasa(.narayanaNew)` returns a `DasaTimeline`. The raw `[DasaEntry]` shape is also available by instantiating directly — `NarayanaDasaNew(horoscope).MahaDasa(cycle:)` returns `[DasaEntry]`; sub-periods via `antarDasa(_:)`.
- Family/type: traditional Jaimini rasi dasa (id in `DasaId.addedNewly`).
- Not the same engine as the JHora wave `narayana` (`NarayanaWaveDasa`); see [../rasi/Narayana.md](../rasi/Narayana.md) for the routed JHora version.

## Calculation

### Seed

Strength rules `FindStronger.rulesNarayanaDasaRasi`. The seed sign is the Lagna's sign (`seedRasi` = Lagna sign, `seedHouse` = 1). It is then replaced by the stronger of {seed, 7th-from-seed} using the 7th-pair strength table.

### Sequence and direction

The maha order is chosen by the seed sign's modality (`seedSign % 3`):

- Moveable: `[1,2,3,4,5,6,7,8,9,10,11,12]`
- Fixed: `[1,6,11,4,9,2,7,12,5,10,3,8]`
- Dual: `[1,5,9,10,2,6,7,11,3,4,8,12]`

Direction is forward when the 9th-from-seed is odd-footed, else backward. The Saturn exception forces the moveable order and forward direction; the Ketu exception flips the direction.

### Period durations

Each of the 12 signs gets `NarayanaDasaLength`: houses counted from the sign to its lord's sign (forward for odd-footed signs, reverse for even-footed), minus 1, clamped to 1...12, with +1 if the lord is exalted and -1 if debilitated. A second pass appends a "shadow" period per sign with length `12 - firstLength`, so every sign totals 12 years and the full cycle is 144 years (`dasaLengthInYears` = 144).

### Sub-periods

`antarDasa(_:)` builds 12 sub-signs from the lord of the stronger of {next sign, its 7th}, running forward/backward by that lord's sign parity, each `parent.length / 12`.

## What it is used for

The primary Jaimini sign-based life timeline; the traditional companion to the JHora `narayana` wave when direct `[DasaEntry]` output is required.

## Source notes

- Engine type `NarayanaDasa` (base `RasiDasaBase`); length table `NarayanaDasaLength`.

## Status
