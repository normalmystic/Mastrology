#!/bin/bash
#
# generate_chitra_paksha_dumps.sh — drive live JHora with the Chitrapaksha
# (True Lahiri, UserSelectedAyanamsa=17) ayanamsa across 50 different charts
# at different Indian places spanning years 1800..2100, saving each dump under
#   tools/JHoraParityCheck/sample-data/chitra-paksha/<NN>_<Place>_<YYYY-MM-DD>/
#
# Each subfolder gets chart.json, chart_data.txt, divisionals.txt (the full
# JHoraKit extraction). Re-runnable: skips entries that already have a
# chart.json.
#
# Usage:
#   bash tools/JHoraParityCheck/scripts/generate_chitra_paksha_dumps.sh
#
# Env overrides:
#   WINE_PREFIX / WINEPREFIX  Wine prefix (default ~/.wine)
#   JHORA_OUT_DIR             temp working dir for JHoraKit output
#                             (default: a mktemp dir, cleaned on exit)
#   JHORAKIT_DIR              path to the JHoraKit repo
#                             (default: sibling of this repo at ../JHoraKit)
set -eu

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# tools/JHoraParityCheck/scripts -> repo root
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
DEST_DIR="$REPO_ROOT/tools/JHoraParityCheck/sample-data/chitra-paksha"

PREFIX="${WINE_PREFIX:-${WINEPREFIX:-$HOME/.wine}}"
[[ "$PREFIX" == "~"* ]] && PREFIX="$HOME${PREFIX:1}"

JHORAKIT_DIR="${JHORAKIT_DIR:-$REPO_ROOT/../JHoraKit}"
if [[ ! -d "$JHORAKIT_DIR" ]]; then
  JHORAKIT_DIR="$(cd "$REPO_ROOT/.." && pwd)/JHoraKit"
fi
if [[ ! -d "$JHORAKIT_DIR" ]]; then
  echo "JHoraKit repo not found. Set JHORAKIT_DIR to its path." >&2
  exit 1
fi

# Locate JHora install inside the Wine prefix (for jhora.ini backup/restore).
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

# JHoraKit output directory (cleaned on exit unless overridden).
OUT_BASE="${JHORA_OUT_DIR:-$(mktemp -d -t jhora_chitra_sweep.XXXXXX)}"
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

# Ensure ayanamsa = 17 (True Lahiri / Chitrapaksha) and zero the delta.
TMP_INI="$(mktemp -t jhora.ini.XXXXXX)"
awk '
  /^UserSelectedAyanamsa=/ { print "UserSelectedAyanamsa=17"; next }
  /^DeltaFromUserSelectedAyanamsa=/ { print "DeltaFromUserSelectedAyanamsa=0.000000"; next }
  { print }
' "$INI" > "$TMP_INI" && mv "$TMP_INI" "$INI"

mkdir -p "$DEST_DIR"

# Pre-build jhora-extract so the loop doesn't rebuild each iteration.
echo "Building jhora-extract..."
swift build --package-path "$JHORAKIT_DIR" 2>&1 | tail -1
JHORA_BIN="$JHORAKIT_DIR/.build/debug/jhora-extract"
[[ -x "$JHORA_BIN" ]] || { echo "jhora-extract binary not found after build" >&2; exit 1; }

# ── 50 charts: 50 distinct Indian places, years 1800..2094 (step 6) ──
# Format: "Place|Lat|Lon|YYYY-MM-DD|HH:MM"
# All timezone = 5.5 (IST). One chart per year step; months/days/times varied
# to exercise different seasonal and diurnal positions across the 300-year span.
declare -a CHARTS=(
  "Porbandar|21.6333|69.6000|1800-01-14|03:25"
  "Delhi|28.6139|77.2090|1806-03-22|11:45"
  "Mumbai|19.0760|72.8777|1812-05-08|18:10"
  "Kolkata|22.5726|88.3639|1818-07-19|22:35"
  "Chennai|13.0827|80.2707|1824-02-03|06:50"
  "Bangalore|12.9716|77.5946|1830-09-27|14:20"
  "Hyderabad|17.3850|78.4867|1836-11-12|09:05"
  "Ahmedabad|23.0225|72.5714|1842-04-16|16:40"
  "Jaipur|26.9124|75.7873|1848-06-25|01:15"
  "Pune|18.5204|73.8567|1854-10-09|12:30"
  "Surat|21.1702|72.8311|1860-08-17|05:45"
  "Nagpur|21.1458|79.0882|1866-12-03|20:00"
  "Indore|22.7196|75.8577|1872-01-28|07:55"
  "Bhopal|23.2599|77.4126|1878-03-14|15:25"
  "Patna|25.5941|85.1376|1884-05-21|23:10"
  "Lucknow|26.8467|80.9462|1890-07-07|04:35"
  "Chandigarh|30.7333|76.7794|1896-09-19|13:50"
  "Bhubaneswar|20.2961|85.8245|1902-11-30|19:15"
  "Thiruvananthapuram|8.5241|76.9366|1908-02-12|08:40"
  "Guwahati|26.1445|91.7362|1914-04-26|17:00"
  "Ranchi|23.3441|85.3096|1920-06-15|10:25"
  "Raipur|21.2514|81.6296|1926-08-22|02:50"
  "Dehradun|30.3165|78.0322|1932-10-04|21:35"
  "Shimla|31.1048|77.1734|1938-12-18|06:05"
  "Srinagar|34.0837|74.7973|1944-01-09|14:55"
  "Jammu|32.7266|74.8570|1950-03-27|11:20"
  "Amritsar|31.6340|74.8723|1956-05-16|18:45"
  "Ludhiana|30.9010|75.8573|1962-07-02|05:30"
  "Jodhpur|26.2389|73.0243|1968-09-11|13:10"
  "Udaipur|24.5854|73.7125|1974-11-23|22:25"
  "Varanasi|25.3176|82.9739|1980-02-06|07:40"
  "Prayagraj|25.4358|81.8463|1986-04-20|16:15"
  "Agra|27.1767|78.0081|1992-06-08|12:00"
  "Kanpur|26.4499|80.3319|1998-08-29|03:45"
  "Gwalior|26.2183|78.1828|2004-10-17|19:30"
  "Jabalpur|23.1815|79.9864|2010-12-05|09:50"
  "Vijayawada|16.5062|80.6480|2016-01-22|15:05"
  "Visakhapatnam|17.6868|83.2185|2022-03-13|23:40"
  "Tirupati|13.6288|79.4192|2028-05-30|04:20"
  "Madurai|9.9252|78.1197|2034-07-18|17:55"
  "Coimbatore|11.0168|76.9558|2040-09-07|10:35"
  "Kochi|9.9312|76.2673|2046-11-21|01:25"
  "Kozhikode|11.2588|75.7804|2052-02-14|14:10"
  "Mangalore|12.9141|74.8560|2058-04-28|20:50"
  "Mysore|12.2958|76.6394|2064-06-10|06:15"
  "Panaji|15.4909|73.8278|2070-08-26|13:40"
  "Shillong|25.5788|91.8933|2076-10-19|22:05"
  "Itanagar|27.0844|93.6053|2082-12-02|08:30"
  "Gangtok|27.3389|88.6065|2088-02-15|17:25"
  "Leh|34.1526|77.5771|2094-04-09|05:00"
)

TOTAL=${#CHARTS[@]}
echo ""
echo "Chitrapaksha dump generation"
echo "  wine prefix: $PREFIX"
echo "  jhora.ini:   $INI"
echo "  jhorakit:    $JHORAKIT_DIR"
echo "  out base:    $OUT_BASE"
echo "  dest:        $DEST_DIR"
echo "  charts:      $TOTAL"
echo "  ayanamsa:    17 (True Lahiri / Chitrapaksha)"
echo ""

OK=0
FAIL=0
SKIP=0
IDX=0
for entry in "${CHARTS[@]}"; do
  IDX=$((IDX + 1))
  IFS='|' read -r PLACE LAT LON DATE TIME <<< "$entry"
  # Sanitize place name for folder: replace spaces with underscores.
  PLACE_SAFE="${PLACE// /_}"
  SUBFOLDER="$(printf "%02d" $IDX)_${PLACE_SAFE}_${DATE}"
  DEST="$DEST_DIR/$SUBFOLDER"

  if [[ -f "$DEST/chart.json" ]]; then
    echo "[$(printf "%02d" $IDX)/$TOTAL] $SUBFOLDER — already exists, skipping"
    SKIP=$((SKIP + 1))
    continue
  fi

  echo "[$(printf "%02d" $IDX)/$TOTAL] $SUBFOLDER — generating..."
  CHART_NAME="Chart_$(printf "%02d" $IDX)_${PLACE_SAFE}"

  # Run JHoraKit extraction with birth details.
  if ! JHORA_OUT_DIR="$OUT_BASE" \
       WINE_PREFIX="$PREFIX" \
       DISPLAY="${DISPLAY:-:1}" \
       "$JHORA_BIN" \
       --name "$CHART_NAME" \
       --date "$DATE" \
       --time "$TIME" \
       --lat "$LAT" \
       --lon "$LON" \
       --tz 5.5 \
       --place "$PLACE" \
       >/tmp/jhora_chitra_$IDX.log 2>&1; then
    echo "  FAILED — see /tmp/jhora_chitra_$IDX.log"
    tail -5 /tmp/jhora_chitra_$IDX.log | sed 's/^/    /'
    FAIL=$((FAIL + 1))
    continue
  fi

  # Find the generated output (newest chart.json under OUT_BASE).
  GENERATED=$(find "$OUT_BASE" -name chart.json -print0 2>/dev/null | xargs -0 ls -t 2>/dev/null | head -1 || true)
  if [[ -z "$GENERATED" || ! -f "$GENERATED" ]]; then
    echo "  FAILED — no chart.json produced"
    FAIL=$((FAIL + 1))
    continue
  fi

  SRC_DIR="$(dirname "$GENERATED")"
  mkdir -p "$DEST"
  cp "$SRC_DIR/chart.json"      "$DEST/chart.json"
  cp "$SRC_DIR/chart_data.txt"  "$DEST/chart_data.txt"
  cp "$SRC_DIR/divisionals.txt" "$DEST/divisionals.txt"
  rm -rf "$SRC_DIR"

  AYAN=$(grep -a -E "Ayanamsa:" "$DEST/chart_data.txt" 2>/dev/null | head -1 | sed -E 's/.*Ayanamsa:[[:space:]]*//' || echo "?")
  echo "  OK — ayanamsa=$AYAN"
  OK=$((OK + 1))
done

echo ""
echo "Done. $OK generated, $SKIP skipped, $FAIL failed."
echo "Dumps saved under: $DEST_DIR"
