"""Shared helpers for PyJHora golden fixture generators (dev-only)."""

from __future__ import annotations

import pathlib
import sys
from typing import Any

DEFAULT_DATE = "2024-01-01"
DEFAULT_TIME = "12:00:00"
DEFAULT_PLACE = "Trichy,10.49,78.41,5.5"


def repo_root() -> pathlib.Path:
    return pathlib.Path(__file__).resolve().parents[2]


def pyjhora_src(root: pathlib.Path) -> pathlib.Path:
    return root / "compare" / "PyJHora-main" / "src"


def coerce(value: str) -> Any:
    if value == "True":
        return True
    if value == "False":
        return False
    if value == "None":
        return None
    try:
        return int(value)
    except ValueError:
        pass
    try:
        return float(value)
    except ValueError:
        pass
    return value


def parse_options(pairs: list[str] | None) -> dict[str, Any]:
    options: dict[str, Any] = {}
    for pair in pairs or []:
        if "=" not in pair:
            raise SystemExit(f"--option must be name=value, got: {pair}")
        name, _, raw = pair.partition("=")
        options[name] = coerce(raw)
    return options


def mastrology_ephemeris_path(root: pathlib.Path | None = None) -> pathlib.Path:
    root = root or repo_root()
    return root / "src" / "core" / "ephemeris" / "SwissEphemeris" / "EphemerisData"


def setup_pyjhora() -> None:
    root = repo_root()
    sys.path.insert(0, str(pyjhora_src(root)))

    from jhora import const, utils
    from jhora.panchanga import drik

    const.set_node_mode(True)
    const._DEFAULT_AYANAMSA_MODE = "LAHIRI"
    # Setting the const alone does not reconfigure Swiss Ephemeris; the ayanamsa
    # mode must be applied through drik so the sidereal frame matches the validated
    # Swift pipeline (Lahiri ~24.19 deg in 2024, not the ~25.07 deg true-Chitra
    # default that swisseph may otherwise be left in).
    drik.set_ayanamsa_mode("LAHIRI")

    import swisseph as swe

    swe.set_ephe_path(str(mastrology_ephemeris_path(root)))

    # Match Mastrology body flags: true positions, no nutation on positions.
    const.PLANET_POSITIONS_TRUE = True
    const.PLANET_POSITIONS_USE_NUTATION = False
    utils.set_flags_for_planet_positions()
    utils.set_flags_for_rise_set(flags_for_rise=True)
    utils.set_flags_for_rise_set(flags_for_rise=False)
    drik.refresh_planet_flags()


def parse_birth(date: str, time: str, place_text: str):
    from jhora import utils
    from jhora.panchanga import drik

    year, month, day = [int(part) for part in date.split("-")]
    hour, minute, second = [int(part) for part in time.split(":")]
    name, lat_s, lon_s, tz_s = place_text.rsplit(",", 3)
    dob = drik.Date(year, month, day)
    tob = (hour, minute, second)
    place = drik.Place(name, float(lat_s), float(lon_s), float(tz_s))
    jd = utils.julian_day_number(dob, tob)
    return dob, tob, place, jd
