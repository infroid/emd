"""The shape in rough, flat colours from all sides, so that the painter knows where skin, hair and cloth are.

    python tint.py <work> f|m        writes <work>/clay/*.png and the jobs for draw.py, <work>/paint_<f|m>.json

With a plain grey shape the painter leaves the arms grey.
"""

import json
import sys
from pathlib import Path

import numpy as np
from matplotlib.path import Path as Outline
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from rays import clay, normals, scene  # noqa: E402

WORK, key = Path(sys.argv[1]), sys.argv[2]
L = json.loads((HERE / "marks.json").read_text())[key]

T = L["tint"]
z = np.load(WORK / f"{key}_mesh.npz")
v, f = z["v"].astype(float), z["f"]
n = normals(v, f)
s = scene(v, f)
S, off = float(z["scale"]), z["off"]
neck = L["neck"] * S + off[1]
rgb = lambda h: np.array([int(h[i : i + 2], 16) / 255 for i in (1, 3, 5)])
C = {k: rgb(x) for k, x in T["colours"].items()}
K = ["skin", "hair", "top", "legs"]
x, y = abs(v[:, 0]), v[:, 1]
I = np.interp
arm = x > I(y, *T["arm"])
cloth = np.where(y > T["hem"], 2, np.where(y > I(x, *T["short"]), 3, 0))
kind = np.where(arm & (y < I(x, *T["sleeve"])), 0, cloth)
kind[y > I(v[:, 2], *T["collar"])] = 0  # where cloth ends, in metres
head = v[:, 1] > neck - 0.01
poly = Outline(np.array(T["skin"]))
inside = poly.contains_points(np.c_[v[:, 2], v[:, 1]])
kind[head] = np.where(inside[head], 0, 1)
col = np.stack([C[k] for k in K])[kind]
np.save(WORK / f"kind_{key}.npy", kind.astype(np.int8))  # paint.py asks which is which
wear = T["wear"]
say = {
    0: "seen exactly from the front",
    90: "seen exactly from the side, in profile",
    180: "seen exactly from behind",
    270: "seen exactly from the side, in profile",
}
VB = dict(half=L["half"], mid=(0, L["midy"], 0))
VH = dict(half=L["head_half"], mid=(0, L["head_y"], L.get("head_z", 0)))
jobs = {}


def light(t, w, h, **k):
    im = np.asarray(clay(v, f, t, w, h, n=n, s=s, col=col * 1.02, **k))
    return Image.fromarray(im)


(WORK / "clay").mkdir(exist_ok=True)
kindw = T["who"]
for t in (0, 180, 90, 270):
    light(t, 768, 1360, **VB).save(WORK / f"clay/{key}_{t}.png")
    jobs[f"{key}_{t}"] = dict(
        text=f"Image 2 is a rough, unfinished 3D model of the {kindw} of image 1, {say[t]}, with flat colours. Finish it as a frame of the same premium 3D animated feature film as image 1: keep the exact outline, pose, size and position of image 2, and keep each colour where it is. {T['skin_say']} on the {'face, ' if t != 180 else ''}neck, arms, hands, legs and feet, {wear}. Fine fabric detail, soft skin, soft even studio light, plain white background. No text.",
        size=[768, 1360],
        refs=[str(WORK / x) for x in (f"{key}.png", f"clay/{key}_{t}.png")],
        ref_size=[[384, 680], [768, 1360]],
        seed=1,
    )
for t in (0, 180, 90, 270):
    light(t, 768, 768, **VH).save(WORK / f"clay/{key}_h{t}.png")
    jobs[f"{key}_h{t}"] = dict(
        text=f"Image 2 is a rough, unfinished 3D model of the head of the {kindw} of image 1, {say[t]}, with flat colours. Finish it as a close-up frame of the same premium 3D animated feature film as image 1: keep the exact outline, pose, size and position of image 2, and keep each colour where it is. {'The face of image 1 with its warm smile, bright kind dark brown eyes and brows, ' if t != 180 else ''}{T['hair_say']}, {T['skin_say'].lower()}, {T['top_say']}. Real hair strands, soft skin with a gentle glow, soft even studio light, plain white background. No text.",
        size=[768, 768],
        refs=[str(WORK / x) for x in (f"{key}_face.png", f"clay/{key}_h{t}.png")],
        ref_size=[[512, 512], [768, 768]],
        seed=1,
    )
(WORK / f"paint_{key}.json").write_text(json.dumps(jobs, indent=1))
print({K[a]: int((kind == a).sum()) for a in range(4)})
