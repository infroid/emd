"""Every organ as soft clay, still inside the measured man. carry.py carries them into the two figures.

    python -I organs.py <downloads> <work> [maker ...]

Shape and place: BodyParts3D (DBCLS, CC BY 4.0). What it does not have comes from the Human Reference Atlas (HuBMAP, NIH, CC BY 4.0):
parotid glands, tonsils, spinal cord, breasts, womb, ovaries, her pelvis. Drawn by us after the textbook, because no free model has
them: lungs, thyroid, inner ear. A clinician still has to look at all of it.
"""

import json
import multiprocessing
import re
import sys
import time
import traceback
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import clay3d as clay  # noqa: E402  brings bpy, which has to come first
import numpy as np  # noqa: E402
from clay3d import linear, ramp  # noqa: E402
from scipy.interpolate import CubicSpline  # noqa: E402
from scipy.ndimage import binary_closing, binary_dilation, binary_erosion, distance_transform_edt, gaussian_filter, label, map_coordinates, maximum_filter  # noqa: E402
from sources import Glb  # noqa: E402

TISSUE = {
    "brain": "#F3BDB0", "cerebellum": "#E9A797", "stem": "#F7DCC4", "white": "#FBF6F0", "iris": "#7A4B2C", "pupil": "#231818", "nerve": "#F6D88C", "eye_muscle": "#F5C2B6",
    "gland": "#F2C6A0", "gum": "#F2A6A2", "tooth": "#FFFDF8", "tongue": "#EE8C8C", "tonsil": "#EFA79B", "cartilage": "#CFE0EE", "epiglottis": "#F2D9B0", "thyroid": "#E8887A",
    "thymus": "#F3D3A8", "airway": "#F7ECE4", "ring": "#D5E3EF", "lung": "#F6B0B2", "ventricle": "#E8646A", "atrium": "#D65A6B", "artery": "#F0716E", "vein": "#8089E6",
    "diaphragm": "#EFA08F", "tendon": "#F8E9DA", "gullet": "#EFAA95", "stomach": "#F3A190", "liver": "#C47263", "bile": "#9CC07A", "pancreas": "#F4C894", "spleen": "#B0668A",
    "small": "#F8C6AE", "duodenum": "#F3B08F", "large": "#E8997F", "taenia": "#F4BDA4", "appendix": "#E07F6B", "kidney": "#CB6F62", "ureter": "#F8E4CC", "adrenal": "#F4C76E", "bladder": "#F4CE9F",
    "womb": "#F09C98", "cervix": "#E98683", "tube": "#F6B9A6", "ovary": "#F6D9BE", "vagina": "#F0A8A0", "band": "#F8E3D4", "prostate": "#E9A58C", "vesicle": "#F2C9A6", "testis": "#F3D2BC",
    "breast_fat": "#F7DDA6", "lobe": "#F4A9A0", "duct": "#F8D9C0", "ear": "#E3AC87", "drum": "#F2D9CC", "canal": "#BFD6EE", "cochlea": "#F3C27E", "bone": "#F6E9D2",
    "deep": "#D889A4", "valve": "#FFF3DF", "omentum": "#F7CB6B", "lining": "#F08F93", "node": "#A6D08A", "lymph": "#6FBF93", "skin": "#EDB68C", "true_skin": "#F2A08A", "fat": "#FBE08C",
    "hair": "#4A342A", "nail": "#FCDAD3", "marrow": "#B4474C", "ligament": "#EBDDBB", "sweat": "#9CC7E8", "resting": "#E9E4E2",
}  # fmt: skip

MORE = [1.0]  # how many more triangles: 3.4 for the pages that show an organ alone


class Made:
    def __init__(self, x: clay.Form, triangles: int, paint: list, soft: float = 0.0012, islands: bool = False) -> None:
        """`paint` is a list of (points, colour name): each spot takes the colour of what is nearest."""
        self.v, self.f = clay.skin(x, int(triangles * MORE[0]), 0.0, islands)
        self.n = x.normal(self.v)
        self.c = clay.paint(self.v, np.concatenate([p for p, _ in paint]), np.concatenate([np.repeat(linear(TISSUE[c])[None], len(p), 0) for p, c in paint]), soft)


def merged(*many: Made) -> Made:
    out = Made.__new__(Made)
    off = np.cumsum([0, *(len(m.v) for m in many)])
    out.f = np.concatenate([m.f + o for m, o in zip(many, off)])
    out.v, out.n, out.c = (np.concatenate([getattr(m, k) for m in many]) for k in "vnc")
    return out


def dots(m: tuple[np.ndarray, np.ndarray], step: float = 0.0015) -> np.ndarray:
    return clay.dots(m[0], m[1], step)[0]


class Man:
    """The measured man, and what is lent to him."""

    def __init__(self, src: Path, work: Path) -> None:
        self.src, self.work = src, work
        d = np.load(work / "man.npz")
        self.v, self.f, self.k = d["v"].astype(float), d["f"].astype(np.int64), d["k"]
        self.about = json.loads((work / "man.json").read_text())
        self.low = [a["name"].lower() for a in self.about]
        self.start = np.searchsorted(self.k, np.arange(len(self.about) + 1))

    def ids(self, words: str, no: str = r"$^", group: str = "") -> list[int]:
        return [i for i, n in enumerate(self.low) if (re.search(words, n) and not re.search(no, n)) and (not group or group in self.about[i]["groups"])]

    def take(self, ids: list[int]) -> tuple[np.ndarray, np.ndarray]:
        f = np.concatenate([self.f[self.start[i] : self.start[i + 1]] for i in ids])
        used, back = np.unique(f, return_inverse=True)
        return self.v[used], back.reshape(-1, 3)

    def get(self, words: str, no: str = r"$^", group: str = "") -> tuple[np.ndarray, np.ndarray]:
        found = self.ids(words, no, group)
        assert found, words
        return self.take(found)

    def atlas(self, sex: str, *names: str) -> tuple[np.ndarray, np.ndarray]:
        """Pieces of the other atlas, as they lie there."""
        g = Glb(self.src / "hra" / f"3d-vh-{sex}-united.glb") if sex not in GLB else GLB[sex]
        GLB[sex] = g
        ids = [i for i, n in enumerate(g.nodes) if "mesh" in n and any(re.search(w, n["name"]) for w in names)]
        assert ids, names
        vs, fs, seen = [], [], 0
        for i in ids:
            v, f = g.mesh(i)
            vs.append(v)
            fs.append(f + seen)
            seen += len(v)
        return np.concatenate(vs).astype(float), np.concatenate(fs)


GLB: dict[str, Glb] = {}


def boxed(here: np.ndarray, there: np.ndarray):
    """From one body into the other: the same part of both fills the same box."""
    a, b = (np.percentile(x, [1, 99], axis=0) for x in (here, there))
    s = (b[1] - b[0]) / (a[1] - a[0])
    return lambda p: (p - a.mean(0)) * s + b.mean(0)


def solid(m, step, pad=0.0004, soft=1.2, close=0.0, space=None) -> clay.Form:
    return clay.form(m[0], m[1], step, pad, soft, space, close)


def simple(m, colour, triangles, step=0.0012, pad=0.0003, soft=1.2, close=0.0, islands=True) -> Made:
    return Made(solid(m, step, pad, soft, close), triangles, [(dots(m), colour)], islands=islands)


# ---- head ----


def brain(b: Man) -> dict[str, Made]:
    no = r"arter|vein|interped|colliculus|peduncle of cer"
    parts = {
        "brain": b.get(r"gyrus|lobule|occipital lobe|insula", no),
        "cerebellum": b.get(r"^cerebellum", no),
        "stem": b.get(r"^pons|^medulla|^midbrain|peduncle of midbrain", no),
    }
    room = clay.block(np.concatenate([p[0] for p in parts.values()]), 0.0010, 0.008)
    halves = []
    v, f = parts["brain"]
    for s in (1, -1):  # each half for itself, so the gap between them stays
        halves.append(clay.form(v, f[v[f].mean(1)[:, 0] * s > 0], 0.0010, 0.0004, 1.15, room, 0.0016))
    rest = [clay.form(*parts[k], 0.0010, 0.0002, 1.1, room, 0.002) for k in ("cerebellum", "stem")]
    whole = clay.join([*halves, *rest], 0.0012, 0.0016)
    return {"brain": Made(whole, 24000, [(dots(p, 0.002), c) for c, p in parts.items()], 0.0015)}


def eyeball(middle: np.ndarray, radius: float, way: np.ndarray, iris: str, back: bool = False):
    """A round eye whose rings run about the line of sight, so pupil and iris have clean edges."""
    a = np.radians(np.r_[0, 4, 8, 10.6, 11.4, 14, 19, 24, 28.4, 30, 31.6, 37, 45, 52, 65, 80, 96, *((112, 128, 144, 160, 174) if back else ())])
    b = np.linspace(0, 2 * np.pi, 48, endpoint=False)
    p = np.stack([np.sin(a)[:, None] * np.cos(b), np.sin(a)[:, None] * np.sin(b), np.cos(a)[:, None] * np.ones(48)], -1)
    right = np.cross([0, 1.0, 0], way)
    right /= np.linalg.norm(right)
    p = p.reshape(-1, 3) @ np.stack([right, np.cross(way, right), way])
    i, j = np.meshgrid(np.arange(len(a) - 1), np.arange(48), indexing="ij")
    q = np.stack([i * 48 + j, (i + 1) * 48 + j, (i + 1) * 48 + (j + 1) % 48, i * 48 + (j + 1) % 48], -1).reshape(-1, 4)
    own, dark, white = linear(iris), linear("#1D1414"), linear("#FBF7F4")
    deg = np.degrees(a)[:, None]
    c = np.where(deg < 10.8, dark, np.where(deg < 29, own * (0.85 + 1.25 * ramp(11, 26, deg)), np.where(deg < 31, own * 0.45, white * (1 - 0.10 * ramp(40, 80, deg)))))
    ring = np.repeat(c[:, None], 48, 1).reshape(-1, 3)
    v = middle + p * radius * (1 + 0.035 * np.exp(-((np.repeat(np.degrees(a), 48) / 27) ** 2)))[:, None]
    f = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    # The spot of light that makes an eye look awake.
    spot = way + right * -0.20 + np.cross(way, right) * 0.23
    spot /= np.linalg.norm(spot)
    s1 = np.cross([0, 1.0, 0], spot)
    s1 /= np.linalg.norm(s1)
    s2 = np.cross(spot, s1)
    k = np.linspace(0, 2 * np.pi, 20, endpoint=False)
    rim = spot * 1.046 + 0.082 * (np.cos(k)[:, None] * s1 + np.sin(k)[:, None] * s2)
    dot = np.r_[[spot * 1.052], rim]
    fan = np.stack([np.zeros(20, int), np.arange(20) + 1, (np.arange(20) + 1) % 20 + 1], 1)
    white = np.repeat(linear("#FFFFFF")[None] * 1.15, 21, 0)
    e = Made.__new__(Made)
    e.v, e.f, e.n, e.c = np.r_[v, middle + dot * radius], np.r_[f, fan + len(v)], np.r_[p, np.repeat(spot[None], 21, 0)], np.r_[ring, white]
    return e


def eyes(b: Man) -> dict[str, Made]:
    """The muscles that turn the eyes stand with the muscles."""
    out, tears = [], []
    for side in ("left", "right"):
        ball = b.get(f"{side} sclera")
        m = np.linalg.lstsq(np.c_[2 * ball[0], np.ones(len(ball[0]))], (ball[0] ** 2).sum(1), rcond=None)[0][:3]
        r = float(np.median(np.linalg.norm(ball[0] - m, axis=1)))
        cornea, iris = b.get(f"{side} cornea")[0], b.get(f"{side} iris")[0]
        way = (iris.mean(0) - m) * [0.15, 0.3, 1]  # he looks a little outwards, as eyes at rest do: here they look at one
        way /= np.linalg.norm(way)
        out.append(eyeball(m, r, way, TISSUE["iris"], back=True))
        del cornea
        step = 0.0005
        nerve = b.get(rf"{side} optic nerve")
        out.append(simple(nerve, "nerve", 900, step, 0.0004, 0.9))
        tears.append(simple(b.get(rf"{side} lacrimal gland"), "gland", 500, step, 0.0002, 0.9))
    out.append(simple(b.get("optic chiasm"), "nerve", 700, 0.0005, 0.0003, 0.9))
    return {"eyes": merged(*out), "tears": merged(*tears)}


def pipe(path: np.ndarray, radius: np.ndarray, colour: str, sides: int = 14, flat: float = 1.0) -> Made:
    """A round pipe along points, with closed ends."""
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]
    along = np.gradient(path, s, axis=0)
    along /= np.linalg.norm(along, axis=1, keepdims=True)
    side = np.cross(along[0], [0.31, 0.52, 0.79])
    frames = []
    for a in along:
        side = side - a * (side @ a)
        side /= np.linalg.norm(side)
        frames.append((side.copy(), np.cross(a, side)))
    k = np.linspace(0, 2 * np.pi, sides, endpoint=False)
    radius = np.broadcast_to(radius, len(path)).copy()
    ring = np.stack([np.cos(k)[:, None] * u + np.sin(k)[:, None] * w * flat for u, w in frames])
    v = path[:, None] + ring * radius[:, None, None]
    n = len(path)
    i, j = np.meshgrid(np.arange(n - 1), np.arange(sides), indexing="ij")
    q = np.stack([i * sides + j, i * sides + (j + 1) % sides, (i + 1) * sides + (j + 1) % sides, (i + 1) * sides + j], -1).reshape(-1, 4)
    f = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    caps = [path[0] - along[0] * radius[0] * 0.6, path[-1] + along[-1] * radius[-1] * 0.6]
    v = np.r_[v.reshape(-1, 3), caps]
    a, z = n * sides, n * sides + 1
    f = np.r_[f, np.stack([np.full(sides, a), (np.arange(sides) + 1) % sides, np.arange(sides)], 1), np.stack([np.full(sides, z), (n - 1) * sides + np.arange(sides), (n - 1) * sides + (np.arange(sides) + 1) % sides], 1)]
    one = Made.__new__(Made)
    one.v, one.f, one.n = v, f, np.r_[ring.reshape(-1, 3), -along[:1], along[-1:]]
    one.c = np.repeat(linear(TISSUE[colour])[None], len(v), 0)
    if np.einsum("ij,ij->", np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), one.n[f[:, 0]]) < 0:
        one.f = f[:, ::-1]
    return one


def round_(path: np.ndarray, many: int) -> np.ndarray:
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]
    return CubicSpline(s, path)(np.linspace(0, s[-1], many))


def ear_canal(b: Man, s: int) -> tuple[np.ndarray, np.ndarray]:
    """It starts at the middle of the outer ear and runs 25 mm in, a little forward and up. With it the middle of the hall of the inner ear."""
    v = b.get("^external ear")[0]
    p = v[v[:, 0] * s > 0]
    start = np.array([s * np.percentile(np.abs(p[:, 0]), 25), np.percentile(p[:, 1], 47), np.percentile(p[:, 2], 62)])
    x, y, z = np.array([-s, 0, 0.0]), np.array([0, 1.0, 0]), np.array([0, 0, 1.0])
    path = round_(np.array([start, start + x * 0.009 + y * 0.0015 + z * 0.001, start + x * 0.018 + y * 0.0008 + z * 0.003, start + x * 0.0255 + y * 0.0008 + z * 0.005]), 14)
    return path, path[-1] + x * 0.0105 - z * 0.001


def ears(b: Man) -> dict[str, Made]:
    """The outer ear is measured. The canal, the drum and all that lies further in are ours, see labyrinth.py."""
    from labyrinth import labyrinth  # it stands on this file

    out = [simple(b.get("^external ear"), "ear", 3000, 0.0008, 0.0003, 1.0)]
    for s in (1, -1):
        path, hall = ear_canal(b, s)
        x, y, z = np.array([-s, 0, 0.0]), np.array([0, 1.0, 0]), np.array([0, 0, 1.0])
        drum = path[-1]
        out.append(pipe(path, np.linspace(0.0038, 0.0034, 14), "ear", 12))
        out.append(pipe(np.array([drum, drum + x * 0.0008 + z * 0.0003]), np.array([0.0046, 0.0044]), "drum", 16))
        # Hammer, anvil and stirrup in one small chain.
        out.append(pipe(round_(np.array([drum + x * 0.001 - y * 0.001, drum + x * 0.002 + y * 0.004, drum + x * 0.0035 + y * 0.0045 - z * 0.002, drum + x * 0.004 + y * 0.0005 - z * 0.002, drum + x * 0.0075 - z * 0.001]), 16), np.linspace(0.0009, 0.0006, 16), "bone", 8))
        out.append(labyrinth(hall, s, 4000 if MORE[0] > 1 else 1600, 0.13 if MORE[0] > 1 else 0.2))
    return {"ears": merged(*out)}


def mouth(b: Man) -> dict[str, Made]:
    teeth = b.get("tooth$", group="tooth") if any("tooth" in a["groups"] for a in b.about) else b.get("tooth")
    gums = b.get("^gingiva")
    tongue = b.get("^tongue$")
    muscle = b.get("genioglossus|hyoglossus")
    out = [simple(teeth, "tooth", 7000, 0.0005, 0.0, 0.7), simple(gums, "gum", 3000, 0.0007, 0.0003, 0.9), simple(tongue, "tongue", 2200, 0.0010, 0.0003, 1.6, 0.002), simple(muscle, "eye_muscle", 2000, 0.0010, 0.0, 1.0)]
    # The glands that make spittle: two pairs are measured here, the pair before the ear comes from the other atlas.
    to = boxed(b.atlas("m", "teeth")[0], teeth[0])
    v, f = b.atlas("m", "parotid_gland")
    v = to(v)
    jaw = b.get("^mandible")[0]
    for s in (1, -1):  # beside the branch of the jaw, before the ear
        side = v[:, 0] * s > 0
        branch = jaw[(jaw[:, 0] * s > 0.035) & (jaw[:, 1] > np.percentile(jaw[:, 1], 40))]
        ear = b.get("^external ear")[0]
        goal = np.array([s * (np.abs(branch[:, 0]).max() + 0.004), np.percentile(branch[:, 1], 45), (np.percentile(branch[:, 2], 20) + ear[:, 2].min()) / 2])
        mid = (v[side].min(0) + v[side].max(0)) / 2
        v[side] = goal + (v[side] - mid) * 0.058 / np.ptp(v[side][:, 1])  # 58 mm high, as textbooks give it, his own is far larger
    parotid = simple((v, f), "gland", 1600, 0.0010, 0.0002, 1.4, 0.002)
    glands = merged(parotid, simple(b.get("submandibular gland|sublingual gland", "arter|vein"), "gland", 1400, 0.0008, 0.0002, 1.1))
    t, tf = b.atlas("m", "palatine_tonsil")
    tonsils = simple((to(t), tf), "tonsil", 1000, 0.0007, 0.0003, 1.2)
    return {"mouth": merged(*out), "salivary": glands, "tonsils": tonsils}


# ---- neck and chest ----


def throat(b: Man) -> dict[str, Made]:
    cart = b.get(r"^(thyroid|cricoid) cartilage|arytenoid cartilage|corniculate|cuneiform cartilage")
    lid = b.get("^epiglottis")
    folds = b.get("vocal ligament|conus elasticus|cricothyroid ligament")
    larynx = merged(simple(cart, "cartilage", 4500, 0.0007, 0.0003, 0.9), simple(lid, "epiglottis", 900, 0.0006, 0.0004, 1.0), simple(folds, "band", 1600, 0.0007, 0.0002, 0.9))
    # The thyroid is ours: two lobes beside the ring under the voice box, 45 mm high, joined by a narrow bridge over the second and third ring.
    ring, pipe_, shield = b.get("^cricoid cartilage")[0], b.get("^trachea$"), b.get("^thyroid cartilage")[0]
    low = ring[:, 1].min()
    top = pipe_[0][(pipe_[0][:, 1] < low - 0.010) & (pipe_[0][:, 1] > low - 0.020)]
    c, r = (top.min(0) + top.max(0)) / 2, np.ptp(top[:, 0]) / 2
    step = 0.0008
    space = (np.array([-0.036, low - 0.040, c[2] - 0.030]), (90, 90, 78))
    p = np.stack(np.meshgrid(*(np.arange(n) * step + space[0][k] for k, n in enumerate(space[1])), indexing="ij"), -1)
    phi = np.full(space[1], 1.0)
    for s in (1, -1):
        a, z = np.array([s * (r + 0.0065), low - 0.026, c[2] + 0.002]), np.array([s * (r + 0.0085), low + 0.014, c[2] - 0.006])
        t = np.clip(((p - a) @ (z - a)) / ((z - a) @ (z - a)), 0, 1)
        q = p - (a + t[..., None] * (z - a))
        wide = 0.0085 * (1 - 0.62 * t**1.6) * (0.80 + 0.2 * np.sqrt(np.clip(t * 5, 0, 1)))
        phi = np.minimum(phi, (np.sqrt((q[..., 0] / 0.82) ** 2 + q[..., 1] ** 2 + (q[..., 2] / 1.15) ** 2) - wide) * 0.85)
    ang = np.arctan2(p[..., 0], p[..., 2] - c[2])
    band = np.maximum(np.abs(np.hypot(p[..., 0], p[..., 2] - c[2]) - (r + 0.0028)) - 0.0022, np.maximum(np.abs(p[..., 1] - (low - 0.018)) - 0.0062, np.abs(ang) * r - 0.0125))
    h = np.clip(0.5 + 0.5 * (band - phi) / 0.009, 0, 1)
    phi = band * (1 - h) + phi * h - 0.009 * h * (1 - h)
    for other in (pipe_, b.get("^cricoid cartilage"), b.get("^thyroid cartilage")):  # it lies on them, not in them
        phi = np.maximum(phi, 0.0006 - clay.form(other[0], other[1], step, 0.0, 0.8, space, 0.006).phi)
    x = clay.Form(gaussian_filter(phi, 1.1), space[0], step)
    del shield
    thyroid = Made(x, 2600, [(np.array([[0, 0, 0.0]]), "thyroid")])
    return {"larynx": larynx, "thyroid": thyroid, "thymus": simple(b.get("lobe of thymus"), "thymus", 1800, 0.0010, 0.0003, 1.2)}


def airway(b: Man) -> dict[str, Made]:
    v, f = b.get("^trachea$")
    x = solid((v, f), 0.0009, 0.0003, 0.9, 0.006)
    # Rings stand out from the wall: that is where they are coloured.
    whole = Made(x, 7000, [(np.array([[0, 0, 0.0]]), "airway")])
    axis = (v[:, 1].min(), v[:, 1].max())
    mid = np.array([[(v[(v[:, 1] > y - 0.004) & (v[:, 1] < y + 0.004)][:, k]).mean() for k in (0, 2)] for y in np.linspace(axis[0] + 0.004, axis[1] - 0.004, 30)])
    at = np.clip((whole.v[:, 1] - axis[0]) / (axis[1] - axis[0]) * 29, 0, 29)
    cx, cz = (np.interp(at, np.arange(30), mid[:, k]) for k in (0, 1))
    r = np.hypot(whole.v[:, 0] - cx, whole.v[:, 2] - cz)
    out = ramp(np.median(r) - 0.0004, np.median(r) + 0.0004, r)[:, None]
    whole.c = linear(TISSUE["airway"]) * (1 - out) + linear(TISSUE["ring"]) * out
    tree = b.get("bronch", "arter|vein|branch of arch|bronchial (branch|arter|vein)")
    return {"windpipe": merged(whole, simple(tree, "airway", 9000, 0.0010, 0.0004, 0.8))}


def heart_parts(b: Man) -> dict[str, tuple[np.ndarray, np.ndarray]]:
    no = "cusp|leaflet|cavity"
    return {
        "ventricle": b.get("^wall of ventricle", no),
        "atrium": b.get("^wall of (left|right) atrium", no),
        "red": b.get(r"^ascending aorta|^arch of aorta|^brachiocephalic artery|^left subclavian artery|^left common carotid|^(left|right) (superior|inferior) pulmonary vein$"),
        "blue": b.get(r"^superior vena cava|^pulmonary trunk|^(left|right) pulmonary artery$|^inferior vena cava|brachiocephalic vein"),
    }


def heart(b: Man) -> dict[str, Made]:
    p = heart_parts(b)
    fine_red, fine_blue = b.take([i for i, a in enumerate(b.about) if "coronary artery" in a["groups"]]), b.take([i for i, a in enumerate(b.about) if "cardiac vein" in a["groups"] or "coronary sinus" in b.low[i]])
    step = 0.0010
    body = np.concatenate([p["ventricle"][0], p["atrium"][0]])
    arch = p["red"][0]
    low, high = body.min(0) - 0.010, body.max(0) + 0.010
    high[1] = b.get("^arch of aorta")[0][:, 1].max() + 0.016
    low[0], high[0] = low[0] - 0.012, high[0] + 0.006
    low[2] = min(low[2], arch[:, 2].min() + 0.004)
    space = (low, tuple(np.ceil((high - low) / step).astype(int)))
    x, y, _ = (np.arange(n) * step + low[k] for k, n in enumerate(space[1]))
    muscle = [clay.form(*p[k], step, 0.0004, 1.2, space, 0.004) for k in ("ventricle", "atrium")]
    pipes = [clay.form(*p[k], step, 0.0004, 1.0, space, 0.007) for k in ("red", "blue")]
    side = np.maximum(body[:, 0].min() - 0.008 - x, x - (body[:, 0].max() - 0.004))[:, None, None]
    foot = (body[:, 1].min() + 0.006 - y)[None, :, None]
    for q in pipes:
        q.phi = np.maximum(q.phi, np.maximum(side, foot))
    fine = [clay.form(*m, step * 0.9999, 0.0006, 0.6, space) for m in (fine_red, fine_blue)]
    layers = [*muscle, *pipes, *([] if MORE[0] > 1 else fine)]
    whole = clay.join(layers)
    whole.phi = gaussian_filter(whole.phi, 0.8)
    made = Made(whole, 34000, [(body[:: max(1, len(body) // 20000)], "ventricle")])
    w = np.exp(-np.stack([q.at(made.v) for q in layers], 1) / 0.0004)
    w /= w.sum(1, keepdims=True)
    made.c = sum(w[:, k : k + 1] * linear(TISSUE[c]) for k, c in enumerate(("ventricle", "atrium", "artery", "vein", "artery", "vein")[: len(layers)]))
    if MORE[0] > 1:  # on its own page the vessels lie on the heart as they were measured. In the body they are paint.
        made = merged(made, *(simple(b.take(heart_vessels(b, k)), k, 9000, 0.0005, 0.0004, 0.6) for k in ("artery", "vein")))
    return {"heart": made}


def heart_vessels(b: Man, kind: str) -> list[int]:
    """The vessels that lie on the heart. Those in the wall between its rooms are not seen."""
    words = "coronary artery|conus artery" if kind == "artery" else "cardiac vein|coronary sinus"
    of = [a["kind"] == kind and any(re.search(words, x) for x in (b.low[i], *a["groups"])) for i, a in enumerate(b.about)]
    return [i for i, yes in enumerate(of) if yes and "septal" not in b.low[i]]


def lungs(b: Man) -> dict[str, Made]:
    """No free model of this man has lungs. They fill his chest as they do in life: 3 mm inside ribs and the muscles between them, on the
    dome of the diaphragm, round the heart, and split into lobes where the textbook puts the lines."""
    step = 0.0021
    mean = lambda m: m[0].mean(0)  # noqa: E731
    walls = [b.get(r"\brib$"), b.get("innermost intercostal"), b.get("costal cartilage$")]
    inner_wall = np.concatenate([dots(m, 0.0025) for m in walls])
    dome = dots(b.get("^diaphragm"), 0.0015)
    p = heart_parts(b)
    space = clay.block(walls[0][0], step, 0.03)
    x, y, z = (np.arange(n) * step + space[0][k] for k, n in enumerate(space[1]))
    x, y, z = x[:, None, None], y[None, :, None], z[None, None, :]
    keep_out = [clay.form(*p[k], step, g, 0.8, space, 0.006).phi for k, g in (("ventricle", 0.003), ("atrium", 0.003), ("red", 0.0015), ("blue", 0.0015))]
    others = ("thoracic vertebra$", "^trachea$", "^esophagus$", "^(descending|descending thoracic) aorta$", "lobe of thymus", "^body of sternum|^manubrium")
    keep_out += [clay.form(*b.get(n, "disk"), step, 0.0025, 0.8, space, 0.006).phi for n in others]
    keep_out = np.minimum.reduce(keep_out)
    # At the top the lung stays behind the collarbone and the front half of the first rib.
    bars = clay.form(*b.get("first rib$|^(left|right) clavicle$"), step, 0.0025, 0.8, space, 0.006).phi
    front = b.get("first rib$")[0][:, 2]
    bars = np.where(z > (front.min() + front.max()) / 2, bars, 0.006)
    keep_out = np.minimum(keep_out, np.minimum.accumulate(bars, axis=2))
    # The highest point of the diaphragm over each place of the floor.
    i, k = ((dome[:, 0] - space[0][0]) / step).astype(int), ((dome[:, 2] - space[0][2]) / step).astype(int)
    roof, seen = np.full((space[1][0], space[1][2]), -1.0), np.zeros((space[1][0], space[1][2]))
    np.maximum.at(roof, (i, k), dome[:, 1])
    seen = (roof > 0).astype(float)
    blur = lambda a, r: gaussian_filter(a, r)  # noqa: E731
    roof = np.where(seen > 0, roof, 0)
    level = blur(roof, 2.5) / np.maximum(blur(seen, 2.5), 1e-3)
    level = np.where(blur(seen, 2.5) > 0.05, level, 0.0)
    out = []
    first, fourth, sixth = (mean(b.get(f"^{w} thoracic vertebra$")) for w in ("first", "fourth", "tenth"))
    for s in (1, -1):
        mine = inner_wall[inner_wall[:, 0] * s > 0.004]
        crown = b.get("^(left|right) first rib$")[0]
        crown = crown[crown[:, 0] * s > 0]
        cx, cz, tip = s * 0.062, (mine[:, 2].min() + mine[:, 2].max()) / 2 - 0.004, crown[:, 1].max() + 0.004
        # How far the wall is from the middle of this half, all round and at every height.
        turn, high = np.arctan2(mine[:, 2] - cz, (mine[:, 0] - cx) * s), mine[:, 1]
        far = np.hypot(mine[:, 0] - cx, mine[:, 2] - cz)
        rows = np.arange(mine[:, 1].min(), tip + 0.02, 0.004)
        near = np.full((len(rows), 96), 9.0)
        np.minimum.at(near, (np.clip(((high - rows[0]) / 0.004).astype(int), 0, len(rows) - 1), ((turn + np.pi) / (2 * np.pi) * 96).astype(int) % 96), far)
        have = (near < 9).astype(float)
        wrap = lambda a: gaussian_filter(np.concatenate([a, a, a], 1), (2.2, 2.2))[:, 96:192]  # noqa: E731
        wall = wrap(np.where(have > 0, near, 0)) / np.maximum(wrap(have), 1e-3)
        sure = wrap(have) > 0.02
        for q in range(1, len(rows)):  # above the first rib the last wall goes on
            wall[q] = np.where(sure[q] | ~sure[: q + 1].any(0), wall[q], wall[q - 1])
        wall = np.where(sure[: len(rows)].any(0), wall, 0.12)
        # The top is a round dome inside the ring of the first rib: the outline below it, drawn together round a middle that moves there.
        top, foot = tip - 0.016, tip - 0.100
        ring = (crown.min(0) + crown.max(0)) / 2 - np.array([s * 0.008, 0, 0])
        t = np.clip((y - foot) / (top - foot), 0, 0.995)
        small = (1 - t**1.3) ** 0.75
        u, w = (x - cx - (ring[0] - cx) * t) / small, (z - cz - (ring[2] - cz) * t) / small
        a = np.broadcast_to((np.arctan2(w, u * s) + np.pi) / (2 * np.pi) * 96 - 0.5, space[1])
        h = np.broadcast_to((np.minimum(y, foot) - rows[0]) / 0.004, space[1])
        lim = map_coordinates(np.concatenate([wall, wall, wall], 1), [h.ravel(), a.ravel() + 96], order=1, mode="nearest").reshape(space[1])
        phi = (np.hypot(u, w) - (lim - 0.003)) * small
        phi = np.maximum.reduce([phi, 0.007 - x * s + np.zeros(space[1]), y - top + np.zeros(space[1])])
        floor = level[:, None, :] + 0.003
        front = np.clip((z - (cz - 0.05)) / 0.12, 0, 1)
        edge = sixth[1] - 0.012 + 0.062 * front  # the lower border: tenth rib at the back, sixth at the front
        chest = np.maximum(np.maximum(phi, floor - y), edge - y)
        phi = np.maximum(chest, -keep_out)
        parts, many = label(binary_erosion(phi < -0.001, iterations=2))
        main = np.bincount(parts.ravel())[1:].argmax() + 1
        phi = np.where(binary_dilation(parts == main, iterations=4), phi, np.maximum(phi, step))
        # The tip of the heart comes so near to the ribs that the lung in front of it would get a hole. A thin sheet closes it.
        shut = binary_dilation(binary_closing(phi < 0, iterations=6) & (y < p["ventricle"][0][:, 1].max()) & (phi >= 0) & (chest < 0) & (chest > -0.008), iterations=2)
        phi = np.where(shut, np.minimum(phi, np.maximum(chest, -0.008 - chest)), phi)
        # The long line runs from the fourth vertebra at the back down to the sixth rib in front, on the right a level one leaves it.
        back, fore = np.array([fourth[1] + 0.004, mine[:, 2].min() + 0.012]), np.array([edge.min() + 0.066, mine[:, 2].max() - 0.012])
        way = (fore - back) / np.linalg.norm(fore - back)
        slant = (y - back[0]) * way[1] - (z - back[1]) * way[0]
        lines = np.exp(-((slant / 0.0022) ** 2)) + np.zeros(space[1])
        if s < 0:
            flat = y - (back[0] + (fore[0] - back[0]) * 0.52)
            lines = np.maximum(lines, np.exp(-((flat / 0.0022) ** 2)) * (slant > 0))
        # In front of the heart the lung is thin: there the line is shallow, or it would cut a hole.
        deep = maximum_filter(distance_transform_edt(phi < 0) * step, 9)
        phi = gaussian_filter(phi, 1.6) + 0.0042 * lines * np.clip((deep - 0.004) / 0.008, 0, 1)
        f = clay.Form(gaussian_filter(phi, 0.6), space[0], step)
        one = Made(f, 7000, [(np.array([[0, 0, 0.0]]), "lung")])
        print("  lung", "left" if s > 0 else "right", "litres", round(float((f.phi < 0).sum() * step**3 * 1000), 2), "high", np.ptp(one.v[:, 1]).round(3))
        out.append(one)
    del first
    return {"lungs": merged(*out)}


def diaphragm(b: Man) -> dict[str, Made]:
    d = b.get("^diaphragm")
    m = Made(solid(d, 0.0013, 0.0006, 1.0), 9000, [(dots(d), "diaphragm")], islands=True)
    mid = np.hypot(m.v[:, 0] / 1.5, m.v[:, 2] - np.median(d[0][:, 2])) + np.maximum(np.percentile(d[0][:, 1], 90) - m.v[:, 1], 0) * 1.2
    t = 1 - ramp(0.035, 0.060, mid)[:, None]
    m.c = m.c * (1 - t) + linear(TISSUE["tendon"]) * t
    return {"diaphragm": m, "gullet": simple(b.get("^esophagus$"), "gullet", 1500, 0.0011, 0.0005, 1.2, 0.004)}


# ---- belly ----


def upper_belly(b: Man) -> dict[str, Made]:
    liver = b.get("^hepatovenous segment|^caudate lobe of liver$")
    ducts = b.get("hepatic duct|cystic duct|bile duct", "arter|vein")
    gall = b.get("^gallbladder$")
    stomach = b.get("^stomach$")
    pan = b.get("^parenchyma of pancreas|^pancreas$")
    return {
        "liver": Made(solid(liver, 0.0016, 0.0006, 1.7, 0.004), 7000, [(dots(liver, 0.003), "liver")]),
        "gallbladder": merged(simple(gall, "bile", 1800, 0.0009, 0.0003, 1.3, 0.003), simple(ducts, "bile", 1800, 0.0007, 0.0006, 0.8)),
        "stomach": Made(solid(stomach, 0.0014, 0.0004, 1.6, 0.004), 5000, [(dots(stomach, 0.003), "stomach")]),
        "pancreas": simple(pan, "pancreas", 3600, 0.0010, 0.0004, 1.2, 0.002),
        "spleen": simple(b.get("^spleen$"), "spleen", 2400, 0.0013, 0.0003, 1.5),
    }


def small_bowel(b: Man) -> dict[str, Made]:
    gut, duo = b.get("(jejunum|ileum)$|ileocecal"), b.get("^duodenum$")
    space = clay.block(np.concatenate([gut[0], duo[0]]), 0.0013, 0.010)
    x = clay.join([clay.form(*gut, 0.0013, 0.0001, 1.0, space, 0.0015), clay.form(*duo, 0.0013, 0.0004, 1.2, space, 0.003)])
    return {"small_bowel": Made(x, 17000, [(dots(gut, 0.002), "small"), (dots(duo, 0.002), "duodenum")], islands=True)}


def large_bowel(b: Man) -> dict[str, Made]:
    gut, bands, tip = b.get("^(ascending|descending|transverse) colon$|^rectum$|^sigmoid|^cecum|^caecum"), b.get("^taenia"), b.get("^appendix$")
    space = clay.block(np.concatenate([gut[0], tip[0]]), 0.0014, 0.012)
    x = clay.join([clay.form(*gut, 0.0014, 0.0003, 1.1, space, 0.004), clay.form(*bands, 0.0014, 0.0005, 0.7, space), clay.form(*tip, 0.0014, 0.0005, 0.9, space)])
    return {"large_bowel": Made(x, 16000, [(dots(gut, 0.002), "large"), (dots(bands, 0.002), "taenia"), (dots(tip, 0.001), "appendix")])}


def kidneys(b: Man) -> dict[str, Made]:
    kid, ur, bl, pipe_ = b.get("^(left|right) kidney$"), b.get("^(left|right) ureter$"), b.get("^urinary bladder$"), b.get("^urethra$")
    space = clay.block(np.concatenate([bl[0], ur[0][ur[0][:, 1] < bl[0][:, 1].max() + 0.01]]), 0.0010, 0.010)
    return {
        "kidneys": simple(kid, "kidney", 5000, 0.0012, 0.0004, 1.5, 0.003),
        "adrenals": simple(b.get("adrenal gland$"), "adrenal", 2200, 0.0008, 0.0003, 1.0),
        "ureters": simple(ur, "ureter", 3200, 0.0009, 0.0007, 0.7),
        "bladder": Made(clay.form(*bl, 0.0010, 0.0004, 1.8, space, 0.004), 2600, [(dots(bl, 0.002), "bladder")]),
        "urethra_m": simple(pipe_, "bladder", 700, 0.0008, 0.0006, 0.9),
    }


def male(b: Man) -> dict[str, Made]:
    return {
        "male": merged(
            simple(b.get("^prostate$"), "prostate", 1400, 0.0008, 0.0003, 1.3, 0.002), simple(b.get("seminal vesicle$"), "vesicle", 1200, 0.0007, 0.0003, 1.0),
            simple(b.get("deferent duct$"), "duct", 2600, 0.0007, 0.0006, 0.7), simple(b.get("testis$", "arter|vein"), "testis", 1400, 0.0009, 0.0003, 1.5), simple(b.get("epididymis$"), "vesicle", 900, 0.0007, 0.0005, 0.9),
        )
    }  # fmt: skip


def her_pelvis(b: Man):
    """Lays the measured woman's pelvis where his is: same hip joints, same top of the sacrum. Turned and sized as a whole, never bent."""
    if (b.work / "pelvis.npz").exists():
        d = np.load(b.work / "pelvis.npz")
        return lambda p: p @ d["m"].T + d["t"]

    def heads(get) -> list[np.ndarray]:
        out = []
        for s in (1, -1):
            v = get(s)
            v = v[v[:, 1] > v[:, 1].max() - 0.05]
            v = v[np.abs(v[:, 0]) < np.abs(v[:, 0]).min() + 0.030]
            m = np.linalg.lstsq(np.c_[2 * v, np.ones(len(v))], (v**2).sum(1), rcond=None)[0][:3]
            out.append(m)
        return out

    def marks(femur, hip, sacrum) -> np.ndarray:
        top = sacrum[sacrum[:, 1] > sacrum[:, 1].max() - 0.012].mean(0)
        crest = [hip[(hip[:, 0] * s > 0)][np.argsort(-(hip[(hip[:, 0] * s > 0)] @ [0.2 * s, 0.9, 0.4]))[:200]].mean(0) for s in (1, -1)]
        return np.array([*heads(femur), top, *crest])

    his = marks(lambda s: b.get(("left" if s > 0 else "right") + " femur$")[0], b.get("hip bone$")[0], b.get("^sacrum$")[0])
    hers = marks(lambda s: b.atlas("f", "femur_L" if s > 0 else "femur_R")[0], b.atlas("f", "ilium_compact_bone")[0], b.atlas("f", "sacrum")[0])
    w = np.array([3.0, 3, 1, 1, 1])[:, None]
    a, c = (hers * w).sum(0) / w.sum(), (his * w).sum(0) / w.sum()
    u, s, vt = np.linalg.svd(((hers - a) * w).T @ (his - c))
    d = np.diag([1, 1, np.sign(np.linalg.det(vt.T @ u.T))])
    turn = vt.T @ d @ u.T
    size = (s * np.diag(d)).sum() / (((hers - a) ** 2) * w).sum()
    m, t = turn * size, c - (turn * size) @ a
    np.savez(b.work / "pelvis.npz", m=m, t=t)
    print("  her pelvis: size", size.round(3), "off by mm", (1000 * np.linalg.norm(hers @ m.T + t - his, axis=1)).round(1))
    return lambda p: p @ m.T + t


def female(b: Man) -> dict[str, Made]:
    to = her_pelvis(b)

    def get(*names: str) -> tuple[np.ndarray, np.ndarray]:
        v, f = b.atlas("f", *names)
        return to(v), f

    womb, neck = get("body_of_uterus|fundus_of_uterus|cornua|wall_of_uterus|lower_uterine"), get("VH_F_cervix|cervicovaginal")
    space = clay.block(np.concatenate([womb[0], neck[0]]), 0.0009, 0.010)
    body = Made(clay.join([clay.form(*womb, 0.0009, 0.0004, 1.6, space, 0.004), clay.form(*neck, 0.0009, 0.0003, 1.4, space, 0.004)]), 4000, [(dots(womb), "womb"), (dots(neck), "cervix")], 0.002)
    tubes = simple(get("ampulla_of_uterine|isthmus_of_fallopian|infundibulum"), "tube", 3000, 0.0008, 0.0011, 1.0, 0.002)
    fringe = simple(get("fibria"), "tube", 1800, 0.0006, 0.0004, 0.7)
    bands = simple(get("round_ligament|ovarian_ligament"), "band", 1500, 0.0008, 0.0012, 0.9)
    return {"female": merged(body, tubes, fringe, simple(get("VH_F_(left|right)_ovary"), "ovary", 900, 0.0008, 0.0003, 1.3), bands, simple(get("VH_F_vagina$"), "vagina", 1500, 0.0010, 0.0003, 1.3, 0.003))}


MAKERS = (heart, lungs, brain, large_bowel, small_bowel, mouth, eyes, throat, female, airway, upper_belly, diaphragm, kidneys, male, ears)


def run(job):
    t = time.time()
    try:
        out = globals()[job](MAN[0])
    except Exception:
        traceback.print_exc()
        return {}
    print(f"{job:12} {time.time() - t:5.1f} s ", {k: len(m.f) for k, m in out.items()}, flush=True)
    return {k: (m.v, m.f, m.n, m.c) for k, m in out.items()}


MAN: list[Man] = []

if __name__ == "__main__":
    src, work = Path(sys.argv[1]), Path(sys.argv[2])
    MAN.append(Man(src, work))
    only = [a for a in sys.argv[3:] if a != "fine"]
    file = work / ("fine_organs.npz" if "fine" in sys.argv[3:] else "organs.npz")
    MORE[0] = 3.4 if "fine" in sys.argv[3:] else 1.0
    done = dict(np.load(file)) if only and file.exists() else {}
    with multiprocessing.get_context("fork").Pool(4) as pool:
        for made in pool.imap_unordered(run, [m.__name__ for m in MAKERS if not only or m.__name__ in only]):
            done |= {f"{k}_{a}": x for k, m in made.items() for a, x in zip("vfnc", m)}
    np.savez(file, **done)
