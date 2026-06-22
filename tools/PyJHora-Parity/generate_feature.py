#!/usr/bin/env python3
"""Generate static PyJHora feature golden fixtures for Mastrology tests.

This script is dev-only. It may execute the canonical Python source under
`compare/PyJHora-main`, but the Swift library and test suite must never execute
Python at runtime. Checked-in JSON fixtures produced by this tool are the oracle.
"""

from __future__ import annotations

import argparse
import dataclasses
import json
import math
import pathlib
import traceback
from collections.abc import Mapping, Sequence
from typing import Any, Callable

from common import DEFAULT_DATE, DEFAULT_PLACE, DEFAULT_TIME, parse_birth, parse_options, setup_pyjhora


def jsonable(value: Any) -> Any:
    """Convert PyJHora return values to stable JSON-compatible values."""
    if value is None or isinstance(value, (str, bool, int)):
        return value
    if isinstance(value, float):
        if math.isnan(value) or math.isinf(value):
            return str(value)
        return value
    if dataclasses.is_dataclass(value):
        return jsonable(dataclasses.asdict(value))
    if hasattr(value, "_asdict"):
        return jsonable(value._asdict())
    if isinstance(value, Mapping):
        return {str(jsonable(key)): jsonable(item) for key, item in value.items()}
    if isinstance(value, Sequence) and not isinstance(value, (bytes, bytearray, str)):
        return [jsonable(item) for item in value]
    return str(value)


def capture(name: str, call: Callable[[], Any], *, allow_failures: bool) -> dict[str, Any]:
    try:
        return {"name": name, "ok": True, "value": jsonable(call())}
    except Exception as exc:  # pragma: no cover - dev-only diagnostic path
        if not allow_failures:
            raise
        return {
            "name": name,
            "ok": False,
            "error": str(exc),
            "traceback": traceback.format_exc(),
        }


def feature_sphuta(ctx: dict[str, Any]) -> list[dict[str, Any]]:
    from jhora.horoscope.chart import sphuta

    dob, tob, place = ctx["dob"], ctx["tob"], ctx["place"]
    kwargs = {
        "divisional_chart_factor": ctx["options"].get("divisional_chart_factor", 1),
        "chart_method": ctx["options"].get("chart_method", 1),
    }
    names = [
        "tri_sphuta",
        "chatur_sphuta",
        "pancha_sphuta",
        "prana_sphuta",
        "deha_sphuta",
        "mrityu_sphuta",
        "sookshma_tri_sphuta",
        "beeja_sphuta",
        "kshetra_sphuta",
        "tithi_sphuta",
        "yoga_sphuta",
        "yogi_sphuta",
        "avayogi_sphuta",
        "rahu_tithi_sphuta",
    ]
    return [
        capture(
            name,
            lambda fn=getattr(sphuta, name): fn(dob, tob, place, **kwargs),
            allow_failures=ctx["allow_failures"],
        )
        for name in names
    ]


def feature_ashtakavarga_sodhana(ctx: dict[str, Any]) -> list[dict[str, Any]]:
    from jhora.horoscope.chart import ashtakavarga

    chart = ctx["options"].get(
        "chart",
        ["8/5", "", "2/0/3", "", "6/4", "L", "7", "", "", "", "", "1"],
    )
    if isinstance(chart, str):
        chart = chart.split(",")

    def full_pipeline():
        bav, samudhaya, prastara = ashtakavarga.get_ashtaka_varga(chart)
        return {
            "chart": chart,
            "bav": bav,
            "samudhaya": samudhaya,
            "prastara": prastara,
            "sodhayaPindas": ashtakavarga.sodhaya_pindas(bav, chart),
        }

    return [
        capture("get_ashtaka_varga_with_sodhaya_pindas", full_pipeline, allow_failures=ctx["allow_failures"])
    ]


def feature_shadbala(ctx: dict[str, Any]) -> list[dict[str, Any]]:
    from jhora.horoscope.chart import charts, strength
    from jhora.panchanga import drik

    dob, tob, place, jd = ctx["dob"], ctx["tob"], ctx["place"], ctx["jd"]
    chart = charts.divisional_chart(jd, place)

    calls: list[tuple[str, Callable[[], Any]]] = [
        ("bhaava_madhya_kp", lambda: drik.bhaava_madhya_kp(jd, place)),
        ("bhaava_madhya_sripathi", lambda: drik.bhaava_madhya_sripathi(jd, place)),
        ("shad_bala", lambda: strength.shad_bala(jd, place)),
        ("bhava_bala", lambda: strength.bhava_bala(jd, place)),
        ("bhava_drishti_bala", lambda: strength.bhava_drishti_bala(jd, place)),
        ("pancha_vargeeya_bala", lambda: strength.pancha_vargeeya_bala(jd, place)),
        ("dwadhasa_vargeeya_bala", lambda: strength.dwadhasa_vargeeya_bala(jd, place)),
        ("harsha_bala", lambda: strength.harsha_bala(dob, tob, place)),
        ("planet_aspect_relationship_table", lambda: strength.planet_aspect_relationship_table(chart)),
        ("planet_aspect_relationship_table_pvr", lambda: strength.planet_aspect_relationship_table_pvr(chart)),
    ]
    return [
        capture(name, call, allow_failures=ctx["allow_failures"])
        for name, call in calls
    ]


def feature_tajaka(ctx: dict[str, Any]) -> list[dict[str, Any]]:
    from jhora.horoscope.transit import tajaka

    jd, place = ctx["jd"], ctx["place"]
    years = int(ctx["options"].get("years", 1))
    months = int(ctx["options"].get("months", 1))
    sixty_hours = int(ctx["options"].get("sixty_hours", 1))
    varga = int(ctx["options"].get("divisional_chart_factor", 1))

    calls: list[tuple[str, Callable[[], Any]]] = [
        ("varsha_pravesh", lambda: tajaka.varsha_pravesh(jd, place, varga, years)),
        ("annual_chart", lambda: tajaka.annual_chart(jd, place, varga, years)),
        ("maasa_pravesh", lambda: tajaka.maasa_pravesh(jd, place, varga, years, months)),
        ("monthly_chart", lambda: tajaka.monthly_chart(jd, place, varga, years, months)),
        (
            "sixty_hour_chart",
            lambda: tajaka.sixty_hour_chart(jd, place, varga, years, months, sixty_hours),
        ),
        ("lord_of_the_year", lambda: tajaka.lord_of_the_year(jd, place, years)),
        ("lord_of_the_month", lambda: tajaka.lord_of_the_month(jd, place, years, months)),
    ]
    return [
        capture(name, call, allow_failures=ctx["allow_failures"])
        for name, call in calls
    ]


def feature_matchmaking(ctx: dict[str, Any]) -> list[dict[str, Any]]:
    from jhora.horoscope.match.compatibility import Ashtakoota, Match

    boy_star = int(ctx["options"].get("boy_star", 4))
    boy_pada = int(ctx["options"].get("boy_pada", 2))
    girl_star = int(ctx["options"].get("girl_star", 13))
    girl_pada = int(ctx["options"].get("girl_pada", 1))

    def score(method: str):
        return Ashtakoota(boy_star, boy_pada, girl_star, girl_pada, method=method).compatibility_score()

    def partners():
        return Match(
            boy_nakshatra_number=boy_star,
            boy_paadham_number=boy_pada,
            minimum_score=ctx["options"].get("minimum_score", 18.0),
        ).get_matching_partners()

    calls: list[tuple[str, Callable[[], Any]]] = [
        ("ashtakoota_north", lambda: score("North")),
        ("ashtakoota_south", lambda: score("South")),
        ("matching_partners", partners),
    ]
    return [
        capture(name, call, allow_failures=ctx["allow_failures"])
        for name, call in calls
    ]


def feature_panchang(ctx: dict[str, Any]) -> list[dict[str, Any]]:
    from jhora.panchanga import drik

    jd, place = ctx["jd"], ctx["place"]
    calls: list[tuple[str, Callable[[], Any]]] = [
        ("tithi", lambda: drik.tithi(jd, place)),
        ("tithi_using_planet_speed", lambda: drik.tithi_using_planet_speed(jd, place)),
        ("nakshatra", lambda: drik.nakshatra(jd, place)),
        ("yogam", lambda: drik.yogam(jd, place)),
        ("karana", lambda: drik.karana(jd, place)),
        ("lunar_month", lambda: drik.lunar_month(jd, place)),
        ("vedic_date", lambda: drik.vedic_date(jd, place)),
        ("solar_month_date", lambda: drik.solar_month_date(jd, place)),
        ("next_sankranti_date_from_jd", lambda: drik.next_sankranti_date_from_jd(jd, place)),
        ("previous_sankranti_date_from_jd", lambda: drik.previous_sankranti_date_from_jd(jd, place)),
        ("gauri_choghadiya", lambda: drik.gauri_choghadiya(jd, place)),
        ("trikalam_raahu", lambda: drik.trikalam(jd, place, option="raahu kaalam")),
        ("trikalam_yamagandam", lambda: drik.trikalam(jd, place, option="yamagandam")),
        ("trikalam_gulikai", lambda: drik.trikalam(jd, place, option="gulikai")),
        ("durmuhurtam", lambda: drik.durmuhurtam(jd, place)),
        ("abhijit_muhurta", lambda: drik.abhijit_muhurta(jd, place)),
        ("varjyam", lambda: drik.varjyam(jd, place)),
        ("thaaraabalam", lambda: drik.thaaraabalam(jd, place)),
        ("muhurthas", lambda: drik.muhurthas(jd, place)),
        ("chandrabalam", lambda: drik.chandrabalam(jd, place)),
        ("panchaka_rahitha", lambda: drik.panchaka_rahitha(jd, place)),
    ]
    return [
        capture(name, call, allow_failures=ctx["allow_failures"])
        for name, call in calls
    ]


FEATURES: dict[str, Callable[[dict[str, Any]], list[dict[str, Any]]]] = {
    "sphuta": feature_sphuta,
    "ashtakavarga-sodhana": feature_ashtakavarga_sodhana,
    "shadbala": feature_shadbala,
    "tajaka": feature_tajaka,
    "matchmaking": feature_matchmaking,
    "panchang": feature_panchang,
}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--feature", required=True, choices=sorted(FEATURES))
    parser.add_argument("--date", default=DEFAULT_DATE)
    parser.add_argument("--time", default=DEFAULT_TIME)
    parser.add_argument("--place", default=DEFAULT_PLACE)
    parser.add_argument("--option", action="append", default=[])
    parser.add_argument(
        "--allow-failures",
        action="store_true",
        help="Record per-call failures in JSON instead of aborting. Useful while auditing optional PyJHora deps.",
    )
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    setup_pyjhora()
    dob, tob, place, jd = parse_birth(args.date, args.time, args.place)
    options = parse_options(args.option)
    ctx = {
        "dob": dob,
        "tob": tob,
        "place": place,
        "jd": jd,
        "options": options,
        "allow_failures": args.allow_failures,
    }

    output = pathlib.Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    calls = FEATURES[args.feature](ctx)
    fixture = {
        "feature": args.feature,
        "settings": {
            "ayanamsa": "LAHIRI",
            "trueNodes": True,
            "calculationType": "drik",
            "options": {name: str(value) for name, value in options.items()},
        },
        "date": args.date,
        "time": args.time,
        "place": args.place,
        "julianDay": jd,
        "calls": calls,
    }

    output.write_text(json.dumps(fixture, indent=2, sort_keys=True) + "\n")
    print(f"wrote {output} ({len(calls)} calls)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
