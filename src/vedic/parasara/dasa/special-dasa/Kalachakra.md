# Kalachakra Dasa (traditional)

## Summary

Kalachakra dasa is a nakshatra-pada-driven sign dasa: the Moon's nakshatra and pada select a savya/apasavya sign sequence of nine signs with fixed per-sign year lengths over a 144-year frame. This is the traditional traditional implementation, distinct from the JHora `kalachakra` wave.

## Identity

- Engine type: `KalachakraDasa` (a `Dasa` struct).
- Access: `chart.dasa(.kalachakraNew)` returns a `DasaTimeline`. The raw `[DasaEntry]` shape is also available by instantiating directly — `KalachakraDasa(horoscope).MahaDasa()` returns `[DasaEntry]`.
- Family/type: traditional special/sign dasa.
- Not the same engine as the JHora wave `kalachakra` (`KalachakraWaveDasa`); see [../rasi/Kalachakra.md](../rasi/Kalachakra.md).

## Calculation

### Seed

The Moon's nakshatra maps to one of four groups — savya, savya-mirrored, apasavya, apasavya-mirrored. The savya order is built from Aquarius (+1...12) followed by each sign's co-lord's other sign; the apasavya order is the same from Sagittarius. The Moon's pada selects a 9-sign window into the 24-entry order (mirrored groups add an offset of 12).

### Sequence and durations

Nine maha signs are taken from the window. Per-sign year lengths are: Aries/Scorpio 7, Taurus/Libra 16, Gemini/Virgo 9, Cancer 21, Leo 5, Sagittarius/Pisces 10, Capricorn/Aquarius 4. The full conceptual cycle is 144 years (`DasaLengthInYears` = 144). Start offsets are shifted back by the Moon's fractional progress through its pada.

### Sub-periods

`AntarDasa(_:)` returns empty — antardasa was a TODO in the reference source and is preserved as unimplemented.

## What it is used for

The classical Kalachakra timeline based on the Moon's pada; the traditional companion to the routed JHora `kalachakra` wave (which provides full antardasa).

## Source notes

- Engine type `KalachakraDasa` (struct conforming to `Dasa`).

## Status
