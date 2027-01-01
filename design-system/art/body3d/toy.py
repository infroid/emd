"""The friendly organs: the carried ones, rounder, fuller and in clear colours. Touched in the app, they turn into the true ones of true.py.

    python -I toy.py <work> [f|m]        writes <work>/toy_<f|m>.npz
"""

import json
import sys
import time
from multiprocessing import get_context
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import clay3d as clay  # noqa: E402  brings bpy, which has to come first
import numpy as np  # noqa: E402
from clay3d import linear  # noqa: E402
from layers import ways  # noqa: E402

# step and thicker by, in mm; how soft; triangles; colour (none: its own, clearer). Eyes, ears, mouth and the small glands stay as they are.
HOW = {
    "Lungs": (1.6, 0.8, 2.6, 7000, "#F48FA6"), "Heart": (1.0, 0.6, 2.0, 12000, None), "Liver": (1.6, 1.2, 3.2, 3600, "#A8482A"),
    "Stomach": (1.5, 1.2, 2.8, 2600, "#F8AE7C"), "Large bowel": (1.3, 0.5, 1.7, 11000, "#EC7285"), "Small bowel": (1.1, 0.2, 1.3, 15000, "#F9A39C"),
    "Brain": (1.2, 0.3, 1.7, 12000, "#F6A6AE"), "Kidneys": (1.2, 1.2, 2.4, 2400, "#C24A43"), "Spleen": (1.3, 1.0, 2.6, 1600, "#9A4E93"),
    "Pancreas": (1.1, 1.2, 2.2, 2200, "#F3BE74"), "Gallbladder": (0.8, 1.2, 2.0, 1400, "#79B356"), "Bladder": (1.1, 0.8, 2.4, 1600, "#F6CB62"),
    "Windpipe": (0.8, 0.8, 1.4, 7000, "#CFE3F2"), "Voice box": (0.7, 0.6, 1.6, 3600, "#BBD7EC"), "Food pipe": (0.9, 1.0, 1.6, 1400, "#E98F7E"),
    "Thyroid": (0.7, 0.8, 1.8, 1800, "#E0635A"), "Thymus": (1.0, 0.8, 2.0, 1400, "#F7D0B4"), "Adrenal glands": (0.7, 0.8, 1.6, 1400, "#F0A640"),
    "Urine pipes": (0.8, 1.1, 1.2, 2600, "#F3CF86"), "Womb and ovaries": (0.9, 0.8, 1.8, 6000, None),
}  # fmt: skip
HEART = 1.12  # so much larger than life: the true one lies deep between the lungs, and here one should see it


def heart(v: np.ndarray) -> np.ndarray:
    mid = v.mean(0)
    return mid + (v - mid) * HEART + [0, 0, 0.008]


def piece(z: dict, p: dict) -> list[np.ndarray]:
    (a, m), (b, k) = p["points"], p["faces"]
    return [z["v"][a : a + m].astype(float), z["f"][b : b + k] - a, z["n"][a : a + m].astype(float), z["c"][a : a + m].astype(float)]


NOW: dict = {}


def friendly(p: dict) -> tuple:
    v, f, n, c = piece(NOW, p)
    if p["name"] == "Heart":
        v = heart(v)
    if p["name"] not in HOW:
        return v, f, ways(v, f, n), c
    step, pad, soft, many, own = HOW[p["name"]]
    x = clay.form(v, f, step / 1000, pad / 1000, soft, close=0.006 if p["name"] == "Lungs" else 0.0)
    if p["name"] == "Lungs":  # they make room for the heart, with a round edge
        hv, hf, *_ = piece(NOW, next(q for q in NOW["parts"] if q["name"] == "Heart"))
        d, r = -clay.form(heart(hv), hf, step / 1000, 0.0025, 2.0, space=(x.low, x.phi.shape)).phi, 0.004
        w = np.clip(0.5 + 0.5 * (d - x.phi) / r, 0, 1)
        x.phi[:] = x.phi * (1 - w) + d * w + r * w * (1 - w)
    q, t = clay.skin(x, many)
    if own:
        colour = np.repeat(linear(own)[None], len(q), 0)
    else:
        colour = clay.paint(q, v, c, 0.0018)
        grey = colour.mean(1, keepdims=True)
        colour = np.clip(grey + (colour - grey) * 1.45, 0, 1)
    return q, t, ways(q, t, x.normal(q)), colour


if __name__ == "__main__":
    work = Path(sys.argv[1])
    for sex in sys.argv[2:] or ["f", "m"]:
        t0, z = time.time(), np.load(work / f"out_{sex}_organs.npz")
        NOW |= {**{k: z[k] for k in "vfnc"}, "parts": json.loads(str(z["parts"]))}
        with get_context("fork").Pool(4) as pool:
            got = pool.map(friendly, NOW["parts"], chunksize=1)
        np.savez(work / f"toy_{sex}.npz", **{f"{k}{i}": g[j] for i, g in enumerate(got) for j, k in enumerate("vfnc")}, parts=json.dumps(NOW["parts"]))
        print(sex, len(got), "organs", sum(len(g[1]) for g in got), "triangles", round(time.time() - t0), "s", flush=True)
