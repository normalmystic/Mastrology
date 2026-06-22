#!/usr/bin/env python3
"""Generate static PyJHora dasa golden fixtures for Mastrology tests.

This script is dev-only. It may execute the canonical Python source under
`compare/PyJHora-main`, but the Swift library and test suite must never execute
Python at runtime.
"""

from __future__ import annotations

import argparse
import importlib
import inspect
import json
import pathlib

from common import DEFAULT_DATE, DEFAULT_PLACE, DEFAULT_TIME, parse_birth, parse_options, setup_pyjhora


def resolve_module_path(domain: str, module: str) -> str:
    """Map fixture domain/module metadata to a PyJHora import path."""
    if module == "sudharsana_chakra":
        return "jhora.horoscope.dhasa.sudharsana_chakra"
    if domain == "special":
        return f"jhora.horoscope.dhasa.{module}"
    if domain == "annual" and module == "narayana":
        return "jhora.horoscope.dhasa.raasi.narayana"
    folder = "raasi" if domain == "rasi" else domain
    return f"jhora.horoscope.dhasa.{folder}.{module}"


def normalize_row(row):
    if not isinstance(row, (list, tuple)) or len(row) < 2:
        return None
    lords = row[0]
    if not isinstance(lords, (list, tuple)):
        lords = (lords,)
    start = row[1]
    duration = row[2] if len(row) > 2 else None
    return {
        "lords": [str(item) for item in lords],
        "start": list(start) if isinstance(start, (list, tuple)) else str(start),
        "durationYears": float(duration) if isinstance(duration, (int, float)) else None,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--dasa-id", required=True)
    parser.add_argument("--entrypoint", required=True)
    parser.add_argument("--module", required=True)
    parser.add_argument("--domain", default="graha")
    # Full dotted module path override (e.g. for ids whose canonical module is
    # not under the graha/raasi domain folder, such as sudharsana_chakra).
    parser.add_argument("--python-module", default=None)
    # Repeatable PyJHora kwargs forwarded to the entrypoint when its signature
    # accepts them. Values are coerced to bool/int/float/str.
    parser.add_argument("--option", action="append", default=[])
    # Optional dhasa_level_index override (1 = maha, 2 = antara, ...).
    parser.add_argument("--level", type=int, default=None)
    parser.add_argument("--date", default=DEFAULT_DATE)
    parser.add_argument("--time", default=DEFAULT_TIME)
    parser.add_argument("--place", default=DEFAULT_PLACE)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    setup_pyjhora()
    dob, tob, place, jd = parse_birth(args.date, args.time, args.place)

    if args.python_module:
        module_path = args.python_module
    else:
        module_path = resolve_module_path(args.domain, args.module)
    module = importlib.import_module(module_path)
    func = getattr(module, args.entrypoint)

    signature = inspect.signature(func)
    params = list(signature.parameters)

    options = parse_options(args.option)
    if args.level is not None:
        options["dhasa_level_index"] = args.level
    # Only forward kwargs the entrypoint actually accepts.
    accepts_kwargs = any(
        p.kind == inspect.Parameter.VAR_KEYWORD for p in signature.parameters.values()
    )
    kwargs = {
        name: value
        for name, value in options.items()
        if accepts_kwargs or name in params
    }

    if params and params[0] in ("jd", "jdut1", "jd_at_dob", "jd_years"):
        result = func(jd, place, **kwargs)
    else:
        result = func(dob, tob, place, **kwargs)

    rows = result[1] if isinstance(result, tuple) and len(result) == 2 else result
    fixture = {
        "dasaId": args.dasa_id,
        "module": args.module,
        "domain": args.domain,
        "entrypoint": args.entrypoint,
        "settings": {
            "ayanamsa": "LAHIRI",
            "trueNodes": True,
            "calculationType": "drik",
            "options": {name: str(value) for name, value in kwargs.items()},
        },
        "date": args.date,
        "time": args.time,
        "place": args.place,
        "rows": [row for row in (normalize_row(row) for row in rows or []) if row],
    }

    output = pathlib.Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(fixture, indent=2, sort_keys=True) + "\n")
    print(f"wrote {output} ({len(fixture['rows'])} rows)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
