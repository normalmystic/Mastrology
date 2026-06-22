# PyJHora-Parity — golden fixture generators

Dev-only scripts that produce checked-in JSON fixtures under
`tests/jhora-compat/golden/`. The Swift library and CI **never execute Python**
at runtime; only these offline generators may import PyJHora.

## Required layout: where PyJHora must live

PyJHora is **not** vendored in this repository. You must provide it at:

```
compare/PyJHora-main/
```

relative to the **Mastrology repo root** (the directory that contains
`Package.swift`).

A symlink is fine:

```bash
# from the Mastrology repo root
mkdir -p compare
ln -s /path/to/your/PyJHora-main compare/PyJHora-main
```

The generators import from `compare/PyJHora-main/src` (see `common.py`).

### Python environment

Use a virtualenv inside your PyJHora checkout with its dependencies
(including `pyswisseph`):

```bash
cd /path/to/PyJHora-main
python3 -m venv .venv
source .venv/bin/activate
pip install -e .
```

Run the scripts with that interpreter, from `tools/PyJHora-Parity/`:

```bash
cd tools/PyJHora-Parity
/path/to/PyJHora-main/.venv/bin/python3 generate_dasa.py --help
/path/to/PyJHora-main/.venv/bin/python3 generate_feature.py --help
```

## Ephemeris files

`common.setup_pyjhora()` points PyJHora at the same bundled Swiss Ephemeris
data the Swift library uses:

`src/core/ephemeris/SwissEphemeris/EphemerisData/`

## Generators

| Script | Output |
|--------|--------|
| `generate_dasa.py` | `tests/jhora-compat/golden/dasa/<id>.json` |
| `generate_feature.py` | `tests/jhora-compat/golden/<feature>/default.json` |

### Dasa example

```bash
python3 generate_dasa.py \
  --dasa-id vimsottari \
  --output ../../tests/jhora-compat/golden/dasa/vimsottari.json
```

### Feature examples

```bash
python3 generate_feature.py \
  --feature sphuta \
  --output ../../tests/jhora-compat/golden/sphuta/default.json

python3 generate_feature.py \
  --feature shadbala \
  --output ../../tests/jhora-compat/golden/shadbala/default.json
```

Default birth data: `2024-01-01 12:00:00` at `Trichy,10.49,78.41,5.5`.
Override with `--date`, `--time`, and `--place`.


## Golden tests and JHora compat mode

| Test suite | Calc context | Notes |
|------------|--------------|-------|
| `FeatureJHoraGoldenTests` | `calcBehavior = .jhora` | Tajaka, sphuta, panchang, etc. |
| `DasaYearDurationGoldenTests` | `calcBehavior = .jhora` | Year-duration variants |
| `ShadBalaJHoraGoldenTests` | `calcBehavior = .jhora` | Shadbala switches to PyJHora-compatible timing, declination, and legacy drishti only in this mode |

## Verify

```bash
# from repo root
swift test --filter 'DasaGoldenTests|FeatureJHoraGoldenTests|ShadBalaJHoraGoldenTests'
```

To diff a regen against checked-in fixtures, write to a temp directory and
compare JSON. Dasa and feature fixtures, including shadbala, should match
PyJHora within the tolerances used by the Swift golden tests.
