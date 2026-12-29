"""Makes the two bodies of the 3D body map: a calm figure with its organs in place, painted, as one .glb each.

    python -I make.py <work> <out> [f|m ...]

`work` holds what sources.py and figure.py wrote. True shape and place come from the measured models, softness, colour and light
from us. A clinician still has to look at the result: nothing here may be called medically checked.
"""

import json
import multiprocessing
import struct
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import clay3d as clay  # noqa: E402  brings bpy, which has to come first
import numpy as np  # noqa: E402
from scipy.interpolate import PchipInterpolator  # noqa: E402
from scipy.ndimage import gaussian_filter  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402

# The colours of sculpt.py, a little calmer, so an organ looks like its icon.
TISSUE = {
    "heart": "#B92836", "atrium": "#A3283A", "fat": "#F0C67C", "artery": "#D2333F", "vein": "#6A62C8", "fine_artery": "#D8474A", "fine_vein": "#7D5496", "lung": "#E8939A", "airway": "#F3E4DC",
    "ring": "#DDE2EC", "cartilage": "#E4E8F0", "brain": "#E9B4A6", "cerebellum": "#D28F85", "stem": "#F1D3B8", "liver": "#A44B42", "bile": "#7D9E50",
    "kidney": "#A9473F", "pelvis": "#F6E3CC", "stomach": "#E58474", "gut": "#D27C6C", "small_gut": "#F0B8A2", "pancreas": "#E9B27E", "spleen": "#8C3B52",
    "bladder": "#E7B98F", "figure": "#E9E8EE",
}  # fmt: skip

# How the measured body is laid into our figure. For heights from the floor (part of the whole height): how wide, how deep, how far to the front.
# The measured woman and man are heavier than the figure, so what lies in them is drawn in a little, as in a slimmer person.
FIT = {
    "m": [(0.46, 0.96, 0.80, 0.090), (0.56, 0.96, 0.82, 0.095), (0.61, 0.95, 0.86, 0.087), (0.66, 0.95, 0.87, 0.080), (0.72, 0.96, 0.90, 0.090),
          (0.78, 0.98, 0.90, 0.084), (0.82, 0.96, 0.90, 0.082), (0.86, 1.0, 0.95, 0.098), (0.89, 1.0, 0.98, 0.112), (0.915, 0.97, 0.96, 0.120), (1.0, 0.97, 0.96, 0.120)],
    "f": [(0.46, 0.88, 0.82, 0.160), (0.55, 0.86, 0.82, 0.163), (0.60, 0.84, 0.84, 0.160), (0.65, 0.80, 0.80, 0.182), (0.70, 0.82, 0.83, 0.183),
          (0.75, 0.86, 0.88, 0.178), (0.80, 0.88, 0.88, 0.160), (0.835, 0.90, 0.88, 0.150), (0.86, 0.92, 0.90, 0.136), (0.89, 0.94, 0.94, 0.160), (0.915, 0.93, 0.90, 0.178), (1.0, 0.93, 0.90, 0.178)],
}  # fmt: skip
HEAD_DROP = {"m": 0.008, "f": 0.012}  # the brain sits this much lower than measured, under a calmer crown


def linear(name: str) -> np.ndarray:
    h = TISSUE[name]
    c = np.array([int(h[i : i + 2], 16) / 255 for i in (1, 3, 5)])
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


class Body:
    def __init__(self, sex: str, work: Path) -> None:
        self.sex, self.work = sex, work
        fig = np.load(work / f"figure_{sex}.npz")
        self.fv, self.ff = fig["v"].astype(float), fig["f"].astype(np.int64)
        self.tall = np.ptp(self.fv[:, 1])
        measured = self._raw("skin")[0]
        self.floor, self.ratio = measured[:, 1].min(), self.tall / np.ptp(measured[:, 1])
        trunk = measured[(np.abs(measured[:, 0]) < 0.12)]
        self.mid = (trunk[:, 0].min() + trunk[:, 0].max()) / 2 if sex == "m" else -0.006
        keys = np.array(FIT[sex])
        self.wide, self.deep, self.fore = (PchipInterpolator(keys[:, 0], keys[:, i], extrapolate=True) for i in (1, 2, 3))

    def _raw(self, name: str):
        d = np.load(self.work / f"{self.sex}_{name}.npz")
        return d["v"].astype(float), d["f"].astype(np.int64), d["l"], [str(x) for x in d["names"]]

    def place(self, p: np.ndarray) -> np.ndarray:
        """A measured point, in our figure."""
        t = np.clip((p[:, 1] - self.floor) * self.ratio / self.tall, 0.46, 1)
        y = (p[:, 1] - self.floor) * self.ratio + 0.45 * self.tall * np.maximum(0.53 - t, 0) - HEAD_DROP[self.sex] * np.clip((t - 0.885) / 0.03, 0, 1)
        return np.c_[(p[:, 0] - self.mid) * self.ratio * self.wide(t), y, p[:, 2] * self.ratio * self.deep(t) + self.fore(t)]

    def raw(self, name: str):
        v, f, l, names = self._raw(name)
        return self.place(v), f, l, names

    def borrowed(self, name: str):
        """From BodyParts3D, laid between the same neighbours: spleen, pancreas and the two kidneys."""
        d = np.load(self.work / f"bp_{name}.npz")
        here, there = [], []
        kv, _, kl, kn = self._raw("kidneys")
        for part, at in (("spleen", None), ("pancreas", None), ("kidney_l", 1), ("kidney_r", -1)):
            w = np.load(self.work / f"bp_{part}.npz")["v"]
            there += [(w.min(0) + w.max(0)) / 2]
            v = self._raw(part)[0] if at is None else kv[np.sign(kv[:, 0]) == at]
            here += [(v.min(0) + v.max(0)) / 2]
        here, there = np.array(here), np.array(there)
        size = np.sqrt(((here - here.mean(0)) ** 2).sum(0) / ((there - there.mean(0)) ** 2).sum(0))
        size = np.clip(size, 0.9, 1.06)
        print(f"  {name}: laid in with sizes {size.round(2)}, off by {np.linalg.norm((there - there.mean(0)) * size + here.mean(0) - here, axis=1).round(3)} m")
        return self.place((d["v"] - there.mean(0)) * size + here.mean(0)), d["f"].astype(np.int64)


def pick(names: list[str], *words: str) -> list[int]:
    return [i for i, n in enumerate(names) if any(w in n for w in words)]


def some(f: np.ndarray, l: np.ndarray, ids: list[int]) -> np.ndarray:
    return f[np.isin(l[f[:, 0]], ids)]


class Made:
    """One organ, ready: points, triangles, normals, colours, and how much its neighbours shade it while it is in place."""

    def __init__(self, x: clay.Form, triangles: int, src: list[tuple[np.ndarray, str]], soft: float = 0.0015, islands: bool = False, level: float = 0.0):
        self.v, self.f = clay.skin(x, triangles, level, islands)
        self.n = x.normal(self.v)
        pts = np.concatenate([p for p, _ in src])
        col = np.concatenate([np.repeat(linear(c)[None], len(p), 0) for p, c in src])
        self.c = clay.paint(self.v, pts, col, soft)


def dots(v, f, step=0.0015):
    return clay.dots(v, f, step)[0]


def heart(b: Body) -> dict[str, Made]:
    """The heart with the first piece of every great vessel. The rest of aorta and vena cava stays in the body."""
    hv, hf, hl, hn = b.raw("heart")
    vv, vf, vl, vn = b.raw("vessels")
    red = pick(vn, "aortic_arch", "ascending_aorta", "brachiocephalic_artery", "carotid", "subclavian", "descending_aorta_a", "pulmonary_vein")
    blue = pick(vn, "pulmonary_artery", "pulmonary_trunk", "vena_cava_a", "superior_vena_cava", "brachiocephalic_vein")
    far = pick(vn, "descending_aorta_b", "vena_cava_b")
    small = [i for i in range(len(vn)) if i not in {*red, *blue, *far}]
    small_red = [i for i in small if "artery" in vn[i] or "marginal_branch" in vn[i] or "ventricular_branch" in vn[i]]
    small_blue = [i for i in small if i not in small_red]
    step, top = 0.0011, hv[:, 1].max()
    arch, cava = vv[np.isin(vl, pick(vn, "aortic_arch"))], vv[np.isin(vl, pick(vn, "superior_vena_cava"))]
    bend = vv[np.isin(vl, pick(vn, "descending_aorta_a"))]
    bend = bend[bend[:, 1] > top]
    # The block ends where the vessels are cut: just above the arch, just beside the vena cava, and a little left of the pulmonary trunk.
    low = np.array([min(hv[:, 0].min(), cava[:, 0].min()), hv[:, 1].min(), min(hv[:, 2].min(), bend[:, 2].min() + 0.012)]) - 0.016
    high = np.array([hv[:, 0].max(), arch[:, 1].max() + 0.012, hv[:, 2].max()]) + 0.016
    room = (low, tuple(np.ceil((high - low) / step).astype(int)))
    x, y = (np.arange(n) * step + low[k] for k, n in enumerate(room[1][:2]))
    x, y = x[:, None, None], y[None, :, None]
    side = np.maximum(cava[:, 0].min() - 0.003 - x, x - (np.median(arch[:, 0]) + 0.046))

    def pipes(ids: list[int], height: float) -> clay.Form:
        f = clay.tubes(vv, vf, vl, ids, step, 0.0004, 1.0, room)
        f.phi = np.maximum(f.phi, np.maximum(y - height, side))
        return f

    down = pick(vn, "descending_aorta_a")
    reds, blues, turn = pipes([i for i in red if i not in down], arch[:, 1].max() + 0.012), pipes(blue, arch[:, 1].max() - 0.004), pipes(down, 9)
    turn.phi = np.maximum(turn.phi, top + 0.006 - y)  # the way down stays in the body, only its first bend comes along
    reds = clay.join([reds, turn])
    muscle = clay.form(hv, hf, step, 0.0004, 1.3, room, 0.007)
    muscle.phi = np.minimum(muscle.phi, clay.filled(clay.join([muscle, reds, blues]), 0.007).phi + np.where(np.minimum(reds.phi, blues.phi) < 0.0015, 1.0, 0.0))
    fine = [clay.form(vv, some(vf, vl, k), step, 0.0010, 0.7, room) for k in (small_red, small_blue)]
    layers = [muscle, reds, blues, *fine]
    whole = clay.join(layers)
    whole.phi = gaussian_filter(whole.phi, 0.9)
    chamber = [(dots(hv, some(hf, hl, ids), 0.001), c) for c, ids in {"atrium": pick(hn, "atrium"), "heart": pick(hn, "ventric", "septum")}.items()]
    made = Made(whole, 34000, chamber, 0.0015)
    # Which layer a point belongs to decides its colour, so a colour ends where the form has its crease.
    w = np.exp(-np.stack([x.at(made.v) for x in layers], 1) / 0.00035)
    w /= w.sum(1, keepdims=True)
    made.c = made.c * w[:, :1] + sum(w[:, k : k + 1] * linear(c) for k, c in ((1, "artery"), (2, "vein"), (3, "fine_artery"), (4, "fine_vein")))

    rest = [*far, *pick(vn, "descending_aorta_a")]
    t = some(vf, vl, rest)
    room = clay.block(vv[t].reshape(-1, 3), 0.0014, 0.016)
    x = clay.tubes(vv, t, vl, rest, 0.0014, 0.0002, 1.0, room)
    y = (np.arange(room[1][1]) * 0.0014 + room[0][1])[None, :, None]
    x.phi = np.maximum(x.phi, y - (top + 0.006))
    vessels = Made(x, 4000, [(dots(vv, some(vf, vl, pick(vn, "descending_aorta"))), "artery"), (dots(vv, some(vf, vl, pick(vn, "vena_cava_b"))), "vein")], islands=True)
    return {"heart": made, "vessels": vessels}


def lungs(b: Body) -> dict[str, Made]:
    """Each lobe is filled for itself, so the lines between the lobes stay."""
    v, f, l, n = b.raw("lungs")
    low = pick(n, "basal", "left_superior_b", "right_superior_b")
    middle = pick(n, "right_lateral_broncho", "right_medial_broncho")
    hilum = pick(n, "hilum")
    upper = [i for i in range(len(n)) if i not in {*low, *middle, *hilum}]
    left = np.array([v[l == i][:, 0].mean() > 0 for i in range(len(n))])
    room = clay.block(v, 0.0016, 0.010)
    lobes = [[i for i in g if left[i] == s] for g in (upper, middle, low) for s in (True, False)]
    forms = [clay.form(v, some(f, l, g), 0.0016, 0.0006, 1.5, room, 0.003) for g in lobes if g]
    return {"lungs": Made(clay.join(forms, 0.0035, 0.0024), 11000, [(dots(v, f, 0.003), "lung")])}


def airway(b: Body) -> dict[str, Made]:
    """The windpipe with its rings, and the voice box as a part of its own."""
    out = {}
    v, f, l, n = b.raw("trachea")
    rings = pick(n, "cartilage")
    room = clay.block(v, 0.0010, 0.012)
    x = clay.join([clay.form(v, f, 0.0010, 0.0, 1.0, room, 0.008), clay.form(v, some(f, l, rings), 0.0010, 0.0006, 0.8, room)])
    # It ends at its first ring. Above that the voice box begins.
    x.phi = np.maximum(x.phi, (np.arange(room[1][1]) * 0.0010 + room[0][1])[None, :, None] - v[np.isin(l, rings)][:, 1].max() - 0.001)
    out["windpipe"] = Made(x, 9000, [(dots(v, some(f, l, rings), 0.001), "ring"), (dots(v, some(f, l, [i for i in range(len(n)) if i not in rings]), 0.001), "airway")], 0.0008)
    v, f, l, n = b.raw("larynx")
    out["larynx"] = Made(clay.form(v, f, 0.0007, 0.0004, 1.0), 6000, [(dots(v, f), "cartilage")], islands=True)
    return out


def upper_belly(b: Body) -> dict[str, Made]:
    out = {}
    v, f, l, n = b.raw("liver")
    room = clay.block(v, 0.0016, 0.03)
    g = gallbladder(b)
    out["liver"] = Made(clay.join([clay.form(v, f, 0.0016, 0.0006, 1.6, room, 0.004), clay.form(*g, 0.0016, 0.0004, 1.2, room)]), 7000, [(dots(v, f), "liver"), (dots(*g), "bile")], 0.0012)
    v, f = b.borrowed("stomach")
    out["stomach"] = Made(clay.form(v, f, 0.0015, 0.0004, 1.5), 5000, [(dots(v, f), "stomach")])
    v, f, _, _ = b.raw("pancreas")
    out["pancreas"] = Made(clay.form(v, f, 0.0012, 0.0004, 1.2, close=0.002), 3500, [(dots(v, f), "pancreas")])
    v, f, _, _ = b.raw("spleen")
    out["spleen"] = Made(clay.form(v, f, 0.0014, 0.0003, 1.4), 2500, [(dots(v, f), "spleen")])
    return out


def kidneys(b: Body) -> dict[str, Made]:
    """Kidneys, ureters and bladder belong together."""
    v, f, _, _ = b.raw("kidneys")
    u, uf, ul, un = b.raw("ureter")
    w, wf, _, _ = b.raw("bladder")
    uf = some(uf, ul, [i for i, x in enumerate(un) if "ureter" in x or "renal_pelvis" in x])
    room = clay.block(np.concatenate([v, u, w]), 0.0014, 0.016)
    x = clay.join([clay.form(v, f, 0.0014, 0.0004, 1.4, room, 0.010), clay.form(u, uf, 0.0014, 0.0014, 0.7, room), clay.form(w, wf, 0.0014, 0.0004, 1.3, room, 0.006)])
    return {"kidneys": Made(x, 9000, [(dots(v, f), "kidney"), (dots(u, uf), "pelvis"), (dots(w, wf), "bladder")], islands=True)}


def gut(b: Body) -> dict[str, Made]:
    v, f, _, _ = b.raw("small")
    s = Made(clay.form(v, f, 0.0013, 0.0, 1.1, close=0.0015), 14000, [(dots(v, f), "small_gut")])
    v, f, _, _ = b.raw("large")
    return {"digestion": both(s, Made(clay.form(v, f, 0.0014, 0.0003, 1.2, close=0.003), 10000, [(dots(v, f), "gut")]))}


def brain(b: Body) -> dict[str, Made]:
    v, f, l, n = b.raw("brain")
    names = {"cerebellum": pick(n, "cerebell"), "stem": pick(n, "pons", "medulla", "midbrain", "tectum", "tegmentum", "stem")}
    names["brain"] = [i for i in range(len(n)) if not any(i in g for g in names.values())]
    return {"brain": Made(clay.form(v, f, 0.0010, 0.0, 0.9), 18000, [(dots(v, some(f, l, g), 0.002), c) for c, g in names.items()], 0.002)}


MAKERS = (heart, gut, brain, airway, upper_belly, lungs, kidneys)  # the slow ones first


def gallbladder(b: Body) -> tuple[np.ndarray, np.ndarray]:
    """The measured man has a gallbladder. The measured woman had hers taken out, so her figure gets the one of BodyParts3D."""
    return b.raw("gall")[:2] if b.sex == "m" else b.borrowed("gall")


def both(a: Made, b: Made) -> Made:
    b.f = np.concatenate([a.f, b.f + len(a.v)])
    for k in "vnc":
        setattr(b, k, np.concatenate([getattr(a, k), getattr(b, k)]))
    return b


def piece(m: Made, which: np.ndarray) -> Made:
    used, back = np.unique(m.f[which], return_inverse=True)
    one = Made.__new__(Made)
    one.v, one.n, one.c, one.a, one.f = m.v[used], m.n[used], m.c[used], m.a[used], back.reshape(-1, 3)
    return one


def window(p: np.ndarray, tall: float) -> np.ndarray:
    """Where the skin can clear: trunk, neck and head. Arms and legs stay clay, with a soft seam."""

    def step(a: float, z: float, x: np.ndarray) -> np.ndarray:
        t = np.clip((x - a) / (z - a), 0, 1)
        return t * t * (3 - 2 * t)

    t = p[:, 1] / tall
    arm = np.where(t > 0.80, 0.115, 0.165)
    return step(0.455, 0.52, t) * (1 - step(0, 0.045, np.abs(p[:, 0]) - arm))


def inside(b: Body, name: str, v: np.ndarray) -> str:
    """How far the organ stays under the skin at its nearest point, in millimetres. Minus: it sticks out."""
    tree = cKDTree(b.fv)
    d, i = tree.query(v)
    deep = -((v - b.fv[i]) * b.fn[i]).sum(1)
    k = deep.argmin()
    return f"{name:10} {len(v):6} points  under the skin by {deep.min() * 1000:5.1f} mm at {np.round(v[k], 3)}  less than 4 mm: {(deep < 0.004).sum()}"


def write(path: Path, parts: dict[str, Made], about: dict[str, object]) -> None:
    blob, views, acc, meshes, nodes = b"", [], [], [], []

    def put(x: np.ndarray, kind: int, shape: str, target: int, norm: bool = False) -> int:
        nonlocal blob
        blob += b"\0" * (-len(blob) % 4)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": x.nbytes, "target": target})
        blob += x.tobytes()
        a: dict[str, object] = {"bufferView": len(views) - 1, "componentType": kind, "count": len(x), "type": shape}
        if norm:
            a["normalized"] = True
        if shape == "VEC3" and not acc_is_normal(x):
            a |= {"min": x.min(0).tolist(), "max": x.max(0).tolist()}
        acc.append(a)
        return len(acc) - 1

    for name, m in parts.items():
        rgba = np.round(np.clip(np.c_[m.c, m.a], 0, 1) * 65535).astype("<u2")
        attr = {"POSITION": put(m.v.astype("<f4"), 5126, "VEC3", 34962), "NORMAL": put(m.n.astype("<f4"), 5126, "VEC3", 34962), "COLOR_0": put(rgba, 5123, "VEC4", 34962, True)}
        big = len(m.v) > 65535
        attr_i = put(m.f.astype("<u4" if big else "<u2").reshape(-1, 1), 5125 if big else 5123, "SCALAR", 34963)
        meshes.append({"name": name, "primitives": [{"attributes": attr, "indices": attr_i, "material": 0}]})
        nodes.append({"name": name, "mesh": len(meshes) - 1})
    j = {
        "asset": {"version": "2.0", "generator": "EaseMyDisease body3d", "copyright": about["credit"]},
        "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "meshes": meshes, "materials": [{"name": "clay"}],
        "accessors": acc, "bufferViews": views, "buffers": [{"byteLength": len(blob)}],
    }  # fmt: skip
    text = json.dumps(j, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    blob += b"\0" * (-len(blob) % 4)
    path.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(blob)) + struct.pack("<I4s", len(text), b"JSON") + text + struct.pack("<I4s", len(blob), b"BIN\0") + blob)


def acc_is_normal(x: np.ndarray) -> bool:
    return bool(np.allclose(np.linalg.norm(x[:50], axis=1), 1, atol=0.02))


CREDIT = "Organs: Human Reference Atlas (HuBMAP, NIH) and BodyParts3D (DBCLS), CC BY 4.0, changed. Brain: Allen Human Reference Atlas 3D, CC BY 4.0, changed. Figure: Anny (Naver Labs), CC0."


def main(work: Path, out: Path, who: list[str], only: list[str]) -> None:
    """`only` names makers, to look at one organ while working on it."""
    out.mkdir(parents=True, exist_ok=True)
    for sex in who:
        print(sex, flush=True)
        b = Body(sex, work)
        fn = np.zeros_like(b.fv)
        n = np.cross(b.fv[b.ff[:, 1]] - b.fv[b.ff[:, 0]], b.fv[b.ff[:, 2]] - b.fv[b.ff[:, 0]])
        for k in range(3):
            np.add.at(fn, b.ff[:, k], n)
        b.fn = fn / np.linalg.norm(fn, axis=1, keepdims=True)
        with multiprocessing.get_context("fork").Pool(4) as pool:
            parts = {k: x for made in [pool.apply_async(f, (b,)) for f in MAKERS if not only or f.__name__ in only] for k, x in made.get().items()}
        for name, m in parts.items():
            print(" ", inside(b, name, m.v), len(m.f), flush=True)
            alone = clay.shade(m.v, m.n, [(m.v, m.f)], 0.035)
            others = clay.shade(m.v, m.n, [(o.v, o.f) for k, o in parts.items() if k != name], 0.045)
            m.c = m.c * (0.34 + 0.66 * clay.evened(alone, m.f))[:, None] ** np.array([[0.95, 1.12, 1.05]])
            m.a = 0.30 + 0.70 * clay.evened(others, m.f)
        fig = Made.__new__(Made)
        fig.v, fig.f = clay.fewer(b.fv, b.ff, 17000)
        fig.n = b.fn[cKDTree(b.fv).query(fig.v)[1]]
        open_ = clay.evened(clay.shade(fig.v, fig.n, [(fig.v, fig.f)], 0.16), fig.f)
        fig.c = linear("figure")[None] * (0.45 + 0.55 * open_)[:, None]
        fig.a = window(fig.v, b.tall)
        # Two pieces, so the app can draw arms and legs as they are and only blend the piece that clears.
        clears = (fig.a[fig.f] > 0).any(1)
        write(out / f"body_{sex}.glb", {"limbs": piece(fig, ~clears), "figure": piece(fig, clears), **parts}, {"credit": CREDIT})
        print(f"  {sum(len(m.f) for m in parts.values()) + len(fig.f)} triangles, {(out / f'body_{sex}.glb').stat().st_size / 1e6:.2f} MB", flush=True)


if __name__ == "__main__":
    words = sys.argv[3:]
    main(Path(sys.argv[1]), Path(sys.argv[2]), [w for w in words if w in ("f", "m")] or ["f", "m"], [w for w in words if w not in ("f", "m")])
