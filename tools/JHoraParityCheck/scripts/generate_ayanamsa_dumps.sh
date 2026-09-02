#!/bin/bash
#
# generate_ayanamsa_dumps.sh — drive live JHora across all 22 ayanamsa settings
# and save each chart dump under
#   tools/JHoraParityCheck/sample-data/ayanamsas/<NN>_<Name>/
#
# For each JHora `UserSelectedAyanamsa` index (0..21) this script:
#   1. Edits jhora.ini to set the ayanamsa index (and zero the delta).
#   2. Runs JHoraKit's `jhora-extract --jhd <gandhi.jhd>` via Wine + AutoHotkey.
#   3. Moves the generated chart.json / chart_data.txt / divisionals.txt into
#      the ayanamsas/<NN>_<Name>/ subfolder.
#
# JHora REWRITES jhora.ini on exit, so this script backs it up first and
# restores it at the end. See JHoraKit/JHoraInternals.md.
#
# Usage:
#   bash tools/JHoraParityCheck/scripts/generate_ayanamsa_dumps.sh
#
# Env overrides:
#   WINE_PREFIX / WINEPREFIX  Wine prefix (default ~/.wine)
#   JHORA_JHD                 full path to the .jhd chart (default: JHoraKit
#                             sample-data/Mahatma_Gandhi/input.jhd, falling back
#                             to the JHora install's bundled Gandhi chart)
#   JHORA_OUT_DIR             temp working dir for JHoraKit output
#                             (default: a mktemp dir, cleaned on exit)
#   JHORAKIT_DIR              path to the JHoraKit repo
#                             (default: sibling of this repo at ../JHoraKit)
set -eu

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# tools/JHoraParityCheck/scripts -> repo root
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
AYANAMSAS_DIR="$REPO_ROOT/tools/JHoraParityCheck/sample-data/ayanamsas"

PREFIX="${WINE_PREFIX:-${WINEPREFIX:-$HOME/.wine}}"
[[ "$PREFIX" == "~"* ]] && PREFIX="$HOME${PREFIX:1}"
WINE_BIN="${WINE_BIN:-wine}"

JHORAKIT_DIR="${JHORAKIT_DIR:-$REPO_ROOT/../JHoraKit}"
if [[ ! -d "$JHORAKIT_DIR" ]]; then
  # Try absolute sibling path resolution.
  JHORAKIT_DIR="$(cd "$REPO_ROOT/.." && pwd)/JHoraKit"
fi
if [[ ! -d "$JHORAKIT_DIR" ]]; then
  echo "JHoraKit repo not found. Set JHORAKIT_DIR to its path." >&2
  exit 1
fi

# Locate JHora install inside the Wine prefix.
JHDIR=""
for programs in "Program Files (x86)" "Program Files"; do
  candidate="$PREFIX/drive_c/$programs/Jagannatha Hora"
  if [[ -f "$candidate/jhcore/jhora.ini" && -f "$candidate/bin/jhora.exe" ]]; then
    JHDIR="$candidate"
    break
  fi
done
if [[ -z "$JHDIR" ]]; then
  echo "Jagannatha Hora install not found under: $PREFIX/drive_c" >&2
  exit 1
fi
INI="$JHDIR/jhcore/jhora.ini"

# Resolve the JHD to use.
JHD_SRC="${JHORA_JHD:-}"
if [[ -z "$JHD_SRC" ]]; then
  if [[ -f "$JHORAKIT_DIR/sample-data/Mahatma_Gandhi/input.jhd" ]]; then
    JHD_SRC="$JHORAKIT_DIR/sample-data/Mahatma_Gandhi/input.jhd"
  elif [[ -f "$JHDIR/data/Mahatma Gandhi.jhd" ]]; then
    JHD_SRC="$JHDIR/data/Mahatma Gandhi.jhd"
  else
    echo "No JHD found. Set JHORA_JHD to a .jhd chart file." >&2
    exit 1
  fi
fi
[ -f "$JHD_SRC" ] || { echo "JHD not found: $JHD_SRC" >&2; exit 1; }
[ -f "$INI" ]     || { echo "jhora.ini not found: $INI" >&2; exit 1; }

# JHoraKit output directory (cleaned on exit).
OUT_BASE="${JHORA_OUT_DIR:-$(mktemp -d -t jhora_ayanamsa_sweep.XXXXXX)}"
CLEANUP_OUT=0
if [[ -z "${JHORA_OUT_DIR:-}" ]]; then CLEANUP_OUT=1; fi

# Backup jhora.ini and restore on exit (JHora rewrites it).
INI_BACKUP="$(mktemp -t jhora.ini.XXXXXX)"
cp "$INI" "$INI_BACKUP"
cleanup() {
  cp "$INI_BACKUP" "$INI"
  echo "restored jhora.ini from $INI_BACKUP"
  if [[ "$CLEANUP_OUT" -eq 1 && -d "$OUT_BASE" ]]; then
    rm -rf "$OUT_BASE"
  fi
  rm -f "$INI_BACKUP"
}
trap cleanup EXIT

mkdir -p "$AYANAMSAS_DIR"

# JHora ayanamsa index -> folder name. Matches JHoraInternals.md §2 table.
# Folder naming: <NN>_<SanitizedName> where NN is the zero-padded index.
declare -a ENTRIES=(
  "00_Traditional_Lahiri"
  "01_Jagannatha"
  "02_Raman"
  "03_Deva-datta"
  "04_Krishnamoorthy_KP"
  "05_Usha-Shashi"
  "06_Yukteshwar"
  "07_JN_Bhasin"
  "08_Chandra_Hari"
  "09_Fagan"
  "10_Deluce"
  "11_Djwhal_Khul"
  "12_Aldebaran_15Tau0"
  "13_Galaxy_center_0Sg0"
  "14_Hipparchos"
  "15_Sassanian"
  "16_Tropical_sayana"
  "17_True_Lahiri_Chitrapaksha"
  "18_Sri_Surya_Siddhanta"
  "19_Fixed-star_custom"
  "20_Rohini-paksha"
  "21_Pushya-paksha"
)

echo "JHora ayanamsa sweep"
echo "  wine prefix: $PREFIX"
echo "  jhora.ini:   $INI"
echo "  jhd:         $JHD_SRC"
echo "  jhorakit:    $JHORAKIT_DIR"
echo "  out base:    $OUT_BASE"
echo "  ayanamsas:   $AYANAMSAS_DIR"
echo ""

for IDX in $(seq 0 21); do
  ENTRY="${ENTRIES[$IDX]}"
  DEST="$AYANAMSAS_DIR/$ENTRY"

  # Skip if already generated (re-runnable).
  if [[ -f "$DEST/chart.json" ]]; then
    echo "[$IDX] $ENTRY — already exists, skipping"
    continue
  fi

  echo "[$IDX] $ENTRY — generating..."

  # Edit jhora.ini: set UserSelectedAyanamsa and zero the delta.
  TMP_INI="$(mktemp -t jhora.ini.XXXXXX)"
  awk -v idx="$IDX" '
    /^UserSelectedAyanamsa=/ { print "UserSelectedAyanamsa=" idx; next }
    /^DeltaFromUserSelectedAyanamsa=/ { print "DeltaFromUserSelectedAyanamsa=0.000000"; next }
    { print }
  ' "$INI" > "$TMP_INI" && mv "$TMP_INI" "$INI"

  # Run JHoraKit extraction. JHORA_OUT_DIR controls where it writes.
  # jhora-extract writes to <OUT_BASE>/<safeName>/<timestamp>/
  if ! JHORA_OUT_DIR="$OUT_BASE" \
       WINE_PREFIX="$PREFIX" \
       DISPLAY="${DISPLAY:-:1}" \
       swift run --package-path "$JHORAKIT_DIR" jhora-extract --jhd "$JHD_SRC" >/tmp/jhora_sweep_$IDX.log 2>&1; then
    echo "  FAILED — see /tmp/jhora_sweep_$IDX.log"
    cat /tmp/jhora_sweep_$IDX.log | tail -5 | sed 's/^/    /'
    continue
  fi

  # Find the generated output (newest timestamped subfolder under OUT_BASE).
  GENERATED=$(find "$OUT_BASE" -mindepth 2 -maxdepth 2 -name chart.json -newer "$INI_BACKUP" -print -quit 2>/dev/null || true)
  if [[ -z "$GENERATED" || ! -f "$GENERATED" ]]; then
    # Fallback: pick the newest chart.json anywhere under OUT_BASE.
    GENERATED=$(find "$OUT_BASE" -name chart.json -print0 2>/dev/null | xargs -0 ls -t 2>/dev/null | head -1 || true)
  fi
  if [[ -z "$GENERATED" || ! -f "$GENERATED" ]]; then
    echo "  FAILED — no chart.json produced"
    continue
  fi

  SRC_DIR="$(dirname "$GENERATED")"
  mkdir -p "$DEST"
  cp "$SRC_DIR/chart.json"      "$DEST/chart.json"
  cp "$SRC_DIR/chart_data.txt"  "$DEST/chart_data.txt"
  cp "$SRC_DIR/divisionals.txt" "$DEST/divisionals.txt"

  # Read the ayanamsa value from chart_data.txt for confirmation.
  AYAN=$(grep -a -E "Ayanamsa:" "$DEST/chart_data.txt" 2>/dev/null | head -1 | sed -E 's/.*Ayanamsa:[[:space:]]*//' || echo "?")
  echo "  OK — ayanamsa=$AYAN"

  # Clean the OUT_BASE subfolder so the next iteration's find is unambiguous.
  rm -rf "$SRC_DIR"
done

echo ""
echo "Done. Dumps saved under: $AYANAMSAS_DIR"
echo "Run parity check with:"
echo "  swift run JHoraParityCheck --sweep-ayanamsas"
