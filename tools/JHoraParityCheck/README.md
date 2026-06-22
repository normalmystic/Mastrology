# JHoraParityCheck

`JHoraParityCheck` is a reusable command-line oracle checker for comparing
Mastrology against a live Jagannatha Hora extraction produced by JHoraKit.

It reads JHoraKit's consolidated `chart.json`, computes the same chart with
Mastrology, and reports:

- standard body longitude deltas for Lagna, Sun, Moon, Mars, Mercury, Jupiter,
  Venus, Saturn, Rahu, and Ketu;
- sign mismatches across supported divisional charts;
- optional Swiss Ephemeris flag-profile sweeps for diagnosing systematic offsets.

## Sample Data

The target owns a built-in Gandhi fixture:

```text
tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/
├── chart.json
├── chart_data.txt
├── divisionals.txt
└── input.jhd
```

These files are copied from a live JHora/JHoraKit extraction and are included as
SwiftPM resources for the executable target. Running the tool with no
`--chart-json` uses this sample:

```bash
swift run JHoraParityCheck
```

## Checking A New Live Extraction

First produce a new `chart.json` with JHoraKit:

```bash
cd ../JHoraKit
JHORA_OUT_DIR=/tmp/jhora_full_check \
  swift run jhora-extract --jhd "$HOME/.wine/drive_c/Program Files (x86)/Jagannatha Hora/data/Mahatma Gandhi.jhd"
```

Then run the checker against that output:

```bash
cd ../Mastrology
swift run JHoraParityCheck \
  --chart-json /tmp/jhora_full_check/Mahatma_Gandhi/<timestamp>/chart.json \
  --flag-sweep
```

## Gandhi Defaults

With no flags, the checker assumes the live Gandhi chart:

```text
birth_utc: 1869-10-02 02:40:44
location:  69.8166666667 E, 21.6166666667 N
ayanamsa:  trueLahiri
```

The checker always uses **Mastrology's computed ayanamsa**. It does not subtract
JHora's exported `birth.ayanamsa` value, because the point of the tool is to catch
our own ayanamsa and ephemeris drift. With the computed `trueLahiri` ayanamsa
(geometric mean-ecliptic Spica longitude, matching JHora's `TruePositions=1`,
nutation-free handling), all Gandhi D1 bodies match JHora to **< 0.1″** except the
Moon (~0.6″, a long-standing separate difference).

Override these when checking another chart:

```bash
swift run JHoraParityCheck \
  --chart-json /path/to/chart.json \
  --date 1996-12-07 \
  --time 05:04:00 \
  --lon 80.2785 \
  --lat 13.0878 \
  --ayanamsa lahiri
```

## Current Known Output

For the built-in Gandhi sample, the checker currently reports:

- All standard body longitudes match JHora within 1″ (`planet_failures=0`); the
  worst is the Moon at ~0.6″.
- D1 and almost all implemented divisionals match by sign.
- D2 (`Hora`) and D108 (`Ashtottaramsa`) still mismatch, indicating formula-mode
  differences that need follow-up.
- Use `--flag-sweep` to diagnose Swiss/JHora flag parity for the planet engine.

The command exits non-zero when any planet exceeds `--planet-tolerance` or any
implemented divisional sign mismatches. This is intentional so it can become a CI
gate once the known parity gaps are closed.
