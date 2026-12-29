"""The sums behind app-readability.md. python3 measure.py <results of measure.sh>, or
python3 measure.py compare <results> <results with CLEAR=true> for the same parts with and without clear edges, or
python3 measure.py glare <lux> <picture.png> <result.png> to see what bright light leaves of a picture."""

import collections
import json
import math
import statistics
import sys
from pathlib import Path

import numpy as np
from PIL import Image

PIXELS = 2  # of the picture, for one dp
SCREEN_NITS = 450  # assumed: a low-cost LCD at full brightness
REFLECTED = 0.05  # assumed: share of the light that the glass throws back
GUIDE_EDGE, GUIDE_TOUCH = 3.0, 48


def linear(rgb: np.ndarray) -> np.ndarray:
    v = rgb.astype(float) / 255
    return np.where(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055) ** 2.4)


def contrast(a: float, b: float) -> float:
    """WCAG 2, for a room."""
    return (max(a, b) + 0.05) / (min(a, b) + 0.05)


def contrast_in(lux: float, a: float, b: float) -> float:
    """Light of the screen plus the light it reflects, for a place with this much light."""
    glass = lux * REFLECTED / math.pi
    return (max(a, b) * SCREEN_NITS + glass) / (min(a, b) * SCREEN_NITS + glass)


def edge(light: np.ndarray, box: list[float]) -> tuple[float, float] | None:
    """The brightness of the part, and the brightness that differs most from it on its edge or up to 9 dp outside, in the middle of each side."""
    x, y, w, h = (v * PIXELS for v in box)
    rows, cols = light.shape
    best: tuple[float, float] | None = None
    for side in "lrtb":
        lines = []
        for t in (0.42, 0.46, 0.5, 0.54, 0.58):
            line = []
            for d in range(-10, 19):
                px, py = {"l": (x - d, y + h * t), "r": (x + w - 1 + d, y + h * t), "t": (x + w * t, y - d), "b": (x + w * t, y + h - 1 + d)}[side]
                px, py = round(px), round(py)
                line.append(light[py, px] if 0 <= px < cols and 0 <= py < rows else math.nan)
            lines.append(line)
        p = np.array(lines)
        p = p[:, ~np.isnan(p).any(axis=0)]
        if p.shape[1] < 17:
            continue
        p = np.median(p, axis=0)
        face = float(np.median(p[:4]))
        for out in (float(p[7:].min()), float(p[7:].max())):
            if best is None or contrast(face, out) > contrast(*best):
                best = face, out
    return best


def read(folder: Path) -> tuple[list[dict], list[dict], list[tuple[str, str]]]:
    presses, still, cut = [], [], []
    files = sorted(folder.glob("*/*.json"))
    if not files:
        sys.exit(f"No results in {folder}")
    for file in files:
        data = json.loads(file.read_text())
        light = linear(np.asarray(Image.open(file.with_suffix(".png")).convert("RGB"))) @ np.array([0.2126, 0.7152, 0.0722])
        cut += [(data["screen"], w["text"]) for w in data["words"] if w["cut"]]
        for kind, into in (("presses", presses), ("still", still)):
            for part in data[kind]:
                x, y, w, h = part["box"]
                if y * PIXELS >= light.shape[0] or x * PIXELS >= light.shape[1] or y + h <= 0 or x + w <= 0:
                    continue
                reliefs = [r for r in part.get("reliefs", [part]) if r["up"] or r["dent"]]
                own = max(reliefs, key=lambda r: r["box"][2] * r["box"][3], default=None)
                into.append({**part, "screen": data["screen"], "relief": own, "edge": edge(light, own["box"]) if own else None})
    return presses, still, cut


def sign(p: dict) -> str:
    """What tells a person that this can be pressed, the strongest first."""
    if p["edge"] and contrast(*p["edge"]) >= GUIDE_EDGE:
        return "filled, or a clear edge"
    if p["role"] in ("toggle", "checkbox", "radio"):
        return "switch, tick or choice"
    if any(w.startswith("\ue101") for w in p["words"]):
        return "arrow"
    if p["role"] == "tab":
        return "bottom bar"
    if p["relief"] and p["relief"]["up"]:
        return "soft edge only"
    return "words or a picture, no edge"


def is_disc(relief: dict) -> bool:
    w, h = relief["box"][2:]
    return abs(w - h) < 3 and 40 <= w <= 100


def show(name: str, edges: list[tuple[float, float]]) -> None:
    print(f"{name}: {statistics.median(contrast(*e) for e in edges):.2f} to 1 in a room, guideline {GUIDE_EDGE:.0f} to 1")
    for lux in (1_000, 10_000, 30_000):
        print(f"  {statistics.median(contrast_in(lux, *e) for e in edges):.2f} to 1 at {lux:,} lux")


def compare(before: Path, after: Path) -> None:
    """The parts that have only a soft edge in the first results, measured in both. So the choice does not depend on the second result."""

    def place(p: dict) -> tuple:
        return p["screen"], p["label"], *map(round, p["box"])

    then = {place(p): p["edge"] for p in read(after)[0]}
    soft = [p for p in read(before)[0] if sign(p) == "soft edge only"]
    pairs = [(p["edge"], then[place(p)]) for p in soft if then.get(place(p))]
    if not pairs:
        sys.exit("No part is in both results")
    print(f"{len(pairs)} of {len(soft)} parts with only a soft edge found in both")
    show("before", [b for b, _ in pairs])
    show("after", [a for _, a in pairs])


def report(folder: Path) -> None:
    presses, still, cut = read(folder)
    signs = collections.Counter(sign(p) for p in presses)
    print(f"{len(presses)} parts to press on {len({p['screen'] for p in presses})} screens")
    for name, n in signs.most_common():
        print(f"  {n:4}  {name}")
    soft = [p["edge"] for p in presses if sign(p) == "soft edge only" and p["edge"]]
    if soft:
        show("parts with only a soft edge", soft)
    discs = [s for s in still if is_disc(s) and s["owner"] in ("EmdSigns", "EmdMiniDial") and (s["up"] or s["owner"] == "EmdSigns")]
    print(f"{len(discs)} round discs that do nothing, on {len({d['screen'] for d in discs})} screens")
    small = [p for p in presses if min(p["box"][2:]) < GUIDE_TOUCH - 0.01]  # 0.01: rounding of the layout
    print(f"{len(small)} parts under {GUIDE_TOUCH} dp, the smallest {min((min(p['box'][2:]) for p in presses), default=0):.1f}")
    print(f"{len(cut)} cut lines: {cut}")


def glare(lux: float, source: Path, result: Path) -> None:
    glass = lux * REFLECTED / math.pi
    seen = (linear(np.asarray(Image.open(source).convert("RGB"))) * SCREEN_NITS + glass) / (SCREEN_NITS + glass)
    back = np.where(seen <= 0.0031308, seen * 12.92, 1.055 * seen ** (1 / 2.4) - 0.055)
    Image.fromarray((back * 255).round().astype("uint8")).save(result)


if __name__ == "__main__":
    if sys.argv[1] == "compare":
        compare(Path(sys.argv[2]), Path(sys.argv[3]))
    elif sys.argv[1] == "glare":
        glare(float(sys.argv[2]), Path(sys.argv[3]), Path(sys.argv[4]))
    else:
        report(Path(sys.argv[1]))
