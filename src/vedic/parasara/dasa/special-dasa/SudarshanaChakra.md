# Sudarshana Chakra Dasa (traditional)

## Summary

Sudarshana Chakra dasa is a simple 12-year sign wheel from the Lagna: one year per sign, each subdivided into twelve equal antardasa signs. This is the traditional traditional implementation, distinct from the JHora `sudarsana_chakra`.

## Identity

- Engine type: `SudarshanaChakraDasa` (a `Dasa` struct).
- Access: `chart.dasa(.sudarshanaChakraNew)` returns a `DasaTimeline` (default cycle). The raw `[DasaEntry]` shape is also available by instantiating directly — `SudarshanaChakraDasa(horoscope, cycle:).MahaDasa()` returns `[DasaEntry]`; sub-periods via `AntarDasa(_:)`.
- Family/type: traditional special/sign dasa.
- Not the same engine as the JHora `sudarsana_chakra` (`SudarsanaChakraDasa`, a 3-wheel local-JD calendar dasa) routed via `VedicChart.dasa(.sudarsanaChakra)`; see [../rasi/SudarsanaChakra.md](../rasi/SudarsanaChakra.md).

## Calculation

### Seed and sequence

Maha periods start from the Lagna's sign and step forward one sign at a time for twelve signs.

### Period durations

Each sign gets exactly 1 year, so the cycle is 12 years (`DasaLengthInYears` = 12). The `cycle` argument offsets the whole wheel by 12-year multiples.

### Sub-periods

`AntarDasa(_:)` divides each 1-year sign into 12 equal antardasa signs (`parent.length / 12`), stepping forward from the parent sign.

## What it is used for

A compact 12-year Lagna sign wheel for fine intra-year timing; the traditional, single-wheel counterpart to the routed JHora 3-wheel `sudarsana_chakra`.

## Source notes

- Engine type `SudarshanaChakraDasa` (struct conforming to `Dasa`).

## Status
