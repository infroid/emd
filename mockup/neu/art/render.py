"""Render the object set.  python render.py OUT_DIR [--px 256] [--samples 96] [name ...]

Needs Python 3.13 and `pip install bpy==5.2.6 pillow` (Blender as a module). Dev tool only, the app ships the WebP.
OUT_DIR is ../assets/obj for the app. kit.py has the rules of the set.
"""
from __future__ import annotations

import argparse
import importlib
import logging
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import kit  # noqa: E402

log = logging.getLogger("art")


def main() -> int:
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    ap = argparse.ArgumentParser()
    ap.add_argument("out", type=Path)
    ap.add_argument("names", nargs="*")
    ap.add_argument("--px", type=int, default=256)
    ap.add_argument("--samples", type=int, default=96)
    ap.add_argument("--only", help="load just this set file, e.g. set_health (faster while modelling)")
    a = ap.parse_args()
    failed = 0
    for f in sorted(HERE.glob(f"{a.only or 'set_*'}.py")):
        try:
            importlib.import_module(f.stem)
        except Exception:
            failed += 1
            log.exception("skipped %s", f.name)
    a.out.mkdir(parents=True, exist_ok=True)
    for name in a.names or sorted(kit.ARTS):
        try:
            kit.render(name, str(a.out / f"{name}.webp"), a.px, a.samples)
            log.info("ok %s", name)
        except Exception:
            failed += 1
            log.exception("failed %s", name)
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
