"""Carries everything into the woman and the man: one net per figure and layer, with the list of its parts.

    python -I layers.py <downloads> <work> [f|m] [layer ...]        writes <work>/out_<f|m>_<layer>.npz

A part is what one can touch: a bone, a muscle with all its heads, an organ. toy.py makes the organs friendly, ship.py packs the files.
"""

import json
import re
import sys
import time
from multiprocessing import get_context
from pathlib import Path

import numpy as np
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

sys.path.insert(0, str(Path(__file__).resolve().parent))

import clay3d as clay  # noqa: E402
from names import ORGANS, blood, named, side  # noqa: E402
from carry import Warp, half_thick  # noqa: E402
from clay3d import linear, ramp  # noqa: E402
from pack import in_order  # noqa: E402

SKULL = set("frontal parietal occipital temporal sphenoid ethmoid maxilla mandible zygomatic nasal lacrimal palatine vomer concha tooth hyoid cartilage".split())
PALE = ("tendon", "retinac", "iliotib", "linea alba", "interosseous membrane", "ligament")
TEETH = ("Incisors", "Canines", "Premolars", "Molars")
SHADE = {"bones": 0.030, "muscles": 0.016, "vessels": 0.010, "organs": 0.028, "nerves": 0.012, "lymph": 0.012}
LAYERS = ("muscles", "bones", "organs", "vessels", "nerves", "lymph")


def ways(v, f, like=None):
    q = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    n = np.zeros_like(v)
    for i in range(3):
        np.add.at(n, f[:, i], q)
    size = np.linalg.norm(n, axis=1, keepdims=True)
    n = np.where(size > 1e-14, n / np.maximum(size, 1e-14), [[0.0, 0, 1]] if like is None else like)
    return n if like is None else np.where((n * like).sum(1, keepdims=True) < 0, -n, n)


class Pile:
    """Pieces of one layer, gathered under the part they belong to."""

    def __init__(self) -> None:
        self.parts: dict[tuple, list] = {}

    def add(self, plain, medical, where, v, f, n, c, hidden=False, his=None, **more) -> None:
        """`his`: where the same points lie in the measured man. From that follows how the true form lies here."""
        self.parts.setdefault((plain, where), [medical, hidden, [], more])[2].append((v, f, n, c, his))

    def net(self):
        vs, fs, ns, cs, parts, seen, tris = [], [], [], [], [], 0, 0
        rank = lambda x: (x[1][1], ("Skull", "Jaw").index(x[0][0]) if x[0][0] in ("Skull", "Jaw") else 2 if x[1][0] in TEETH else 3)  # noqa: E731
        for (plain, where), (medical, hidden, many, more) in sorted(self.parts.items(), key=rank):
            v = np.concatenate([m[0] for m in many])
            f = np.concatenate([m[1] + o for m, o in zip(many, np.cumsum([0, *(len(m[0]) for m in many)]))])
            n, c = (np.concatenate([m[k] for m in many]) for k in (2, 3))
            if all(m[4] is not None for m in many):
                more = more | {"fit": fit(np.concatenate([m[4] for m in many]).astype(float), v)}
            order, f = in_order(v, f)
            v, n, c = v[order], n[order], c[order]
            parts.append({"name": plain, "medical": medical, **({"side": where} if where else {}), **({"hidden": True} if hidden else {}), **more, "faces": [tris, len(f)], "points": [seen, len(v)]})
            vs.append(v), ns.append(n), cs.append(c), fs.append(f + seen)
            seen += len(v)
            tris += len(f)
        return np.concatenate(vs), np.concatenate(fs), np.concatenate(ns), np.concatenate(cs), parts


# ---- what lies where ----


def pieces(work: Path, w: Warp, sex: str):
    d, about = np.load(work / "pieces.npz"), json.loads((work / "man.json").read_text())
    drawn, told = np.load(work / "drawn.npz"), json.loads((work / "drawn.json").read_text())
    ids, at, to = d["who"], d["points"], d["faces"]
    shell = {int(k[5:-2]) for k in drawn.files if k.startswith("skull") and k.endswith("_v")}
    piles = {k: Pile() for k in LAYERS}
    rng = np.random.default_rng(2)
    p = w(d["v"])
    for q, i in enumerate(ids):
        a = about[i]
        if a["kind"] == "bone" and not SKULL & set(a["name"].lower().replace("costal cartilage", "").split()):
            s = slice(at[q], at[q + 1])
            p[s] = w.straight(d["v"][s])
    # Thin muscles and tendons keep their thickness under the skin: their inner side stays deeper than the outer.
    p = w.under(p, np.where((d["n"] * w.depth(p)[2]).sum(1) < -0.2, 0.0042, 0.0028))
    tubes = {}
    for q, i in enumerate(ids):
        s, t = slice(at[q], at[q + 1]), slice(to[q], to[q + 1])
        if about[i]["kind"] in ("artery", "vein") and np.median(half := half_thick(d["v"][s], d["f"][t] - at[q], d["n"][s])) < 0.006:
            tubes[q] = half  # the great vessels go with the heart, point by point
    here = np.concatenate([np.arange(at[q], at[q + 1]) for q in tubes])
    p[here] = w.vessels(d["v"][here], d["n"][here], np.concatenate(list(tubes.values())), np.repeat(list(tubes), np.diff(at)[list(tubes)]), 0.0022)
    for q, i in enumerate(ids):
        if i in shell:
            continue
        a = about[i]
        low, kind = a["name"].lower(), a["kind"]
        s = slice(at[q], at[q + 1])
        v, f = p[s], d["f"][to[q] : to[q + 1]] - at[q]
        plain, medical = named(a["name"], kind)
        if sex == "f" and plain.startswith("Testicle"):
            continue
        if kind == "muscle":
            t = np.clip((d["full"][s][:, None] - 0.30) / 0.32, 0, 1)
            c = linear("#FBEFE2") * (1 - t) + linear("#F4AC9E") * (1 + rng.uniform(-0.06, 0.06)) * t
            if any(x in low for x in PALE):
                c = np.repeat(linear("#FBEFE2")[None], len(v), 0)
        else:
            tone = {"bone": "#D6E5EF" if "cartilage" in low or "disk" in low else "#F8ECD8", "tooth": "#FFFDF8", "artery": "#F27F7B", "vein": "#8F97EA"}[blood(plain, kind)]
            c = np.repeat(linear(tone)[None], len(v), 0)
        layer = {"bone": "bones", "tooth": "bones", "muscle": "muscles"}.get(kind, "vessels")
        piles[layer].add(plain, medical, side(plain, a["name"], d["v"][s][:, 0].mean()), v, f, ways(v, f), c, his=d["v"][s])
    for i in shell:
        k = f"skull{i}"
        v = w.under(w(drawn[k + "_v"]), 0.0028)
        piles["bones"].add("Skull", "Cranium", "", v, drawn[k + "_f"], ways(v, drawn[k + "_f"]), drawn[k + "_c"], his=drawn[k + "_v"])
    for k, (plain, medical, layer) in told.items():
        v = w(drawn[k + "_v"])
        v = w.under(v, np.where((drawn[k + "_n"] * w.depth(v)[2]).sum(1) < -0.2, 0.0036, 0.0022))
        name, _, where = plain.partition(", ")
        piles[layer].add(name, medical, where.capitalize(), v, drawn[k + "_f"], ways(v, drawn[k + "_f"]), drawn[k + "_c"], his=drawn[k + "_v"])
    return piles


def organs(work: Path, src: Path, w: Warp, sex: str, piles) -> None:
    o = np.load(work / "organs.npz")
    for k in sorted({x[:-2] for x in o.files}):
        if k in ("urethra_m", "diaphragm", "male" if sex == "f" else "female"):  # rest.py has the first, the second stands with the muscles
            continue
        v, f, c = w(o[k + "_v"]), o[k + "_f"], o[k + "_c"]
        if k == "eyes":
            v = round_eyes(o[k + "_v"], v, f)
        if k not in ("ears", "eyes", "tears"):
            v = w.under(v, 0.0035)
        if k == "windpipe":  # its last twigs would come out of the lungs
            lung = clay.form(w.under(w(o["lungs_v"]), 0.0035), o["lungs_f"], 0.0025)
            free = (lung.at(v) > -0.002) & (np.abs(v[:, 0]) > 0.042)
            f = f[~free[f].any(1)]
        n = ways(v, f)
        if k == "lungs":
            v = over_heart(v, f, n, clay.form(w.under(w(o["heart_v"]), 0.0035), o["heart_f"], 0.002))
        own = clay.shade(v, n, [(v, f)], 0.012, 48)
        c = c * (0.62 + 0.38 * own[:, None] ** 1.2) * np.array([1, 1, 1])
        plain, medical = ORGANS[k]
        if k == "male":  # what lies outside the belly would stick through the shorts
            _, whose = connected_components(coo_matrix((np.ones(3 * len(f)), (f.ravel(), np.roll(f, 1, 1).ravel())), shape=(len(v), len(v))), directed=False)
            low = np.bincount(whose, o[k + "_v"][:, 1]) / np.bincount(whose) < 0.74  # metres, as he was measured
            out = low[whose[f[:, 0]]]
            for part, (name, latin), hidden in ((f[out], ORGANS["testes"], True), (f[~out], (plain, medical), False)):
                if len(part):
                    used, back = np.unique(part, return_inverse=True)
                    piles["organs"].add(name, latin, "", v[used], back.reshape(-1, 3), n[used], c[used], hidden)
            continue
        piles["organs"].add(plain, medical, "", v, f, n, c)
        if k == "brain":
            piles["nerves"].add(plain, medical, "", v, f, n, c)
        if k == "heart":
            piles["vessels"].add(plain, medical, "", v, f, n, c)
        if k in ("spleen", "thymus", "tonsils"):
            piles["lymph"].add(plain, medical, "", v, f, n, c)
    if sex == "f":
        v, f, n, c = breasts(src, w)
        piles["organs"].add(*ORGANS["breasts"], "", v, f, n, c, hidden=True)


def fit(p: np.ndarray, q: np.ndarray) -> list[float]:
    """Size, turn and place that carry the points p best onto q. Sixteen numbers, column by column."""
    mp, mq = p.mean(0), q.mean(0)
    u, g, vt = np.linalg.svd((p - mp).T @ (q - mq))
    keep = np.array([1, 1, np.sign(np.linalg.det(u @ vt))])
    R, s, m = (u @ np.diag(keep) @ vt).T, (g * keep).sum() / ((p - mp) ** 2).sum(), np.eye(4)
    m[:3, :3], m[:3, 3] = s * R, mq - s * R @ mp
    return [float(x) for x in m.T.ravel()]


def rest(work: Path, w: Warp, sex: str, piles) -> None:
    """What rest.py made: small and inner parts, and the lymph system."""
    z, told = np.load(work / "rest.npz"), json.loads((work / "rest.json").read_text())
    for k, a in told.items():
        if a.get("sex", sex) != sex:
            continue
        his, f, n, c = (z[f"{k}_light_{x}"] for x in "vfnc")
        his = his.astype(float)
        if a["layer"] == "bones":
            v = w.straight(his)
        elif a["layer"] == "organs":
            v = w.under(w(his), 0.0035)
        else:
            v = w(his)
            if a["layer"] == "lymph":  # finer than a hair on a phone, so here it is thicker than life
                v = v + ways(v, f) * 0.0011
            v = w.under(v, np.where((n * w.depth(v)[2]).sum(1) < -0.2, 0.0036, 0.0022))
        piles[a["layer"]].add(a["name"], a["medical"], a.get("side", ""), v, f, ways(v, f), c, a.get("hidden", False), his=his, **{k: a[k] for k in ("file", "quiet") if k in a})


def over_heart(v: np.ndarray, f: np.ndarray, n: np.ndarray, heart: clay.Form, free: float = 0.003) -> np.ndarray:
    """The thin edge of the lung in front of the heart: the heart must not look through it, also when it beats."""
    v, h = v.copy(), 1e-3
    link = coo_matrix((np.ones(6 * len(f)), (np.r_[f.ravel(), np.roll(f, 1, 1).ravel()], np.r_[np.roll(f, 1, 1).ravel(), f.ravel()])), shape=(len(v), len(v))).tocsr()
    for _ in range(4):
        far = heart.at(v)
        out = np.stack([heart.at(v + h * e) - heart.at(v - h * e) for e in np.eye(3)], 1)
        out /= np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-9)
        front = ((n * out).sum(1) > 0.2) & (far < free) & (far > -0.015)
        move = np.where(front, free - far, 0)
        # What lies around goes along a little, so the lung gets no step.
        soft = move
        for _ in range(6):
            soft = np.maximum(move, (link @ soft) / np.maximum(link.sum(1).A1, 1))
        v += out * np.where((n * out).sum(1) > 0, soft, 0)[:, None]
    return v


def round_eyes(his: np.ndarray, v: np.ndarray, f: np.ndarray) -> np.ndarray:
    """The figure has larger eyes than he: they grow evenly and stay round. The nerve behind them bends over to its place."""
    _, whose = connected_components(coo_matrix((np.ones(3 * len(f)), (f.ravel(), np.roll(f, 1, 1).ravel())), shape=(len(v), len(v))), directed=False)
    v = v.copy()
    for side_ in (his[:, 0] > 0, his[:, 0] < 0):
        front = side_ & (his[:, 2] > his[side_, 2].max() - 0.022)
        ball = whose == np.bincount(whose[front]).argmax()
        a, b = (np.linalg.lstsq(np.c_[2 * x[ball], np.ones(ball.sum())], (x[ball] ** 2).sum(1), rcond=None)[0][:3] for x in (his, v))
        r, now = (np.median(np.linalg.norm(x[ball] - m, axis=1)) for x, m in ((his, a), (v, b)))
        far = ramp(r * 1.12, r * 1.12 + 0.008, np.linalg.norm(his - a, axis=1))[:, None]
        v = np.where(side_[:, None], (b + (his - a) * now / r) * (1 - far) + v * far, v)
        print(f"  eye: {r * 1000:.1f} mm in him, {now * 1000:.1f} mm here", flush=True)
    return v


def breasts(src: Path, w: Warp):
    """The milk glands with their ducts. They lie in front of everything, so they are only shown when someone asks for them."""
    from organs import Glb

    g = Glb(src / "hra" / "3d-vh-f-united.glb")
    out = []
    skin = w.skin[(w.skin[:, 1] > 1.10) & (w.skin[:, 1] < 1.40) & (np.abs(w.skin[:, 0]) < 0.16)]
    for s, sign in (("L", 1), ("R", -1)):
        got = {}
        for part, tone, many in (("mammary_lobes", "#F6C6A8", 5200), ("main_lactiferous_(ducts|sinuses)", "#F2A7B4", 2400)):
            nets = [g.mesh(i) for i, n in enumerate(g.nodes) if "mesh" in n and re.search(rf"VH_F_{part}_{s}$", n["name"])]
            v = np.concatenate([a for a, _ in nets]).astype(float)
            f = np.concatenate([b + o for (_, b), o in zip(nets, np.cumsum([0, *(len(a) for a, _ in nets)]))])
            _, first, same = np.unique(np.round(v / 2e-5).astype(np.int64), axis=0, return_index=True, return_inverse=True)
            f = same.ravel()[f]
            got[tone] = clay.fewer(v[first], f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])], many)
        every = np.concatenate([v for v, _ in got.values()])
        mid = (every.min(0) + every.max(0)) / 2
        side_ = skin[skin[:, 0] * sign > 0.03]
        tip = side_[side_[:, 2].argmax()]
        size = 0.115 / np.ptp(every, axis=0)[:2].max()
        for tone, (v, f) in got.items():
            p = (v - mid) * size + [tip[0], tip[1] + 0.004, tip[2] - np.ptp(every, axis=0)[2] * size / 2 - 0.006]
            out.append((p, f, ways(p, f), np.repeat(linear(tone)[None], len(p), 0)))
    at = np.cumsum([0, *(len(x[0]) for x in out)])
    return (np.concatenate([x[0] for x in out]), np.concatenate([x[1] + o for x, o in zip(out, at)]), np.concatenate([x[2] for x in out]), np.concatenate([x[3] for x in out]))


JOB: dict = {}


def write(k: str) -> str:
    work, sex = JOB["work"], JOB["sex"]
    v, f, n, c, parts = JOB["piles"][k].net()
    size = np.linalg.norm(n, axis=1, keepdims=True)
    n = np.where(np.isfinite(size) & (size > 0.1), n / np.maximum(size, 0.1), [[0.0, 0, 1]])
    shown = np.concatenate([f[p["faces"][0] : sum(p["faces"])] for p in parts if not p.get("hidden")])
    if k == "muscles":  # in a flat muscle the two sides can cross: an inner side that lies open is lit like an outer one
        scene = EmbreeScene()
        TriangleMesh(scene, v[shown].astype(np.float32))
        bare = scene.run((v - 1.5e-4 * n).astype(np.float32), (-n).astype(np.float32), query="DISTANCE") > 0.08
        n = np.where(bare[:, None], -n, n)
    a = clay.shade(v, n, [(v, shown)], SHADE[k], 48)
    if k == "bones":
        parts[0]["with"] = sum(p["name"] == "Jaw" or p["medical"] in TEETH for p in parts)  # the skull takes jaw and teeth along
    np.savez(work / f"out_{sex}_{k}.npz", v=v, f=f, n=n, c=c, a=a, parts=json.dumps(parts))
    return f"  {sex} {k:8} {len(f):7} triangles {len(v):7} points {len(parts):4} parts"


if __name__ == "__main__":
    src, work = map(Path, sys.argv[1:3])
    for sex in [a for a in sys.argv[3:] if a in "fm"] or ["f", "m"]:
        t = time.time()
        w = Warp(work, sex)
        piles = pieces(work, w, sex)
        organs(work, src, w, sex, piles)
        rest(work, w, sex, piles)
        JOB |= {"work": work, "sex": sex, "piles": piles}
        with get_context("fork").Pool(3) as pool:
            for line in pool.imap(write, [k for k in LAYERS if k in sys.argv[3:] or not set(sys.argv[3:]) & set(LAYERS)]):
                print(line, flush=True)
        print(f"  {sex} {time.time() - t:.0f} s")
