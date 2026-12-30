"""Carries everything into the woman and the man and writes the files the app reads: one per figure and layer.

    python -I layers.py <downloads> <work> <out> [f|m] [layer ...]

A file holds one net and a list of its parts. A part is what one can touch: a bone, a muscle with all its heads, an organ.
How the bytes lie is told in `packed`, the reader is app/packages/emd_body3d/lib/src/body_net.dart.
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
from names import ORGANS, named, side  # noqa: E402
from person import linear, ramp  # noqa: E402
from carry import Warp, half_thick  # noqa: E402

SKULL = set("frontal parietal occipital temporal sphenoid ethmoid maxilla mandible zygomatic nasal lacrimal palatine vomer concha tooth hyoid cartilage".split())
PALE = ("tendon", "retinac", "iliotib", "linea alba", "interosseous membrane", "ligament")
TEETH = ("Incisors", "Canines", "Premolars", "Molars")
SHADE = {"bones": 0.030, "muscles": 0.016, "vessels": 0.010, "organs": 0.028, "nerves": 0.012, "person": 0.060}
LAYERS = ("person", "muscles", "bones", "organs", "vessels", "nerves")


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

    def add(self, plain, medical, where, v, f, n, c, hidden=False) -> None:
        self.parts.setdefault((plain, where), [medical, hidden, []])[2].append((v, f, n, c))

    def net(self):
        vs, fs, ns, cs, parts, seen, tris = [], [], [], [], [], 0, 0
        rank = lambda x: (x[1][1], ("Skull", "Jaw").index(x[0][0]) if x[0][0] in ("Skull", "Jaw") else 2 if x[1][0] in TEETH else 3)  # noqa: E731
        for (plain, where), (medical, hidden, many) in sorted(self.parts.items(), key=rank):
            v = np.concatenate([m[0] for m in many])
            f = np.concatenate([m[1] + o for m, o in zip(many, np.cumsum([0, *(len(m[0]) for m in many)]))])
            n, c = (np.concatenate([m[k] for m in many]) for k in (2, 3))
            f = in_order(v, f)
            used, first = np.unique(f.ravel(), return_index=True)
            order = used[np.argsort(first)]
            new = np.empty(len(v), int)
            new[order] = np.arange(len(order))
            v, n, c, f = v[order], n[order], c[order], new[f]
            parts.append({"name": plain, "medical": medical, **({"side": where} if where else {}), **({"hidden": True} if hidden else {}), "faces": [tris, len(f)], "points": [seen, len(v)]})
            vs.append(v), ns.append(n), cs.append(c), fs.append(f + seen)
            seen += len(v)
            tris += len(f)
        return np.concatenate(vs), np.concatenate(fs), np.concatenate(ns), np.concatenate(cs), parts


def in_order(v, f):
    """Neighbours follow each other: the phone draws that faster, and it packs smaller."""
    q = v[f].mean(1)
    q = ((q - q.min(0)) / max(np.ptp(q, axis=0).max(), 1e-9) * 1023).astype(np.int64)
    key = np.zeros(len(q), np.int64)
    for b in range(10):
        for a in range(3):
            key |= ((q[:, a] >> b) & 1) << (3 * b + a)
    return f[np.argsort(key, kind="stable")]


def small(x: np.ndarray) -> bytes:
    """Whole numbers, small ones short: seven bits a byte, the sign in the lowest bit."""
    u = np.where(x < 0, -2 * x - 1, 2 * x).astype(np.uint64)
    out = np.zeros((len(u), 4), np.uint8)
    keep = np.zeros((len(u), 4), bool)
    for i in range(4):
        rest = u >> np.uint64(7 * (i + 1))
        out[:, i] = (u >> np.uint64(7 * i)) & np.uint64(127)
        keep[:, i] = (u > 0) if i else True
        keep[:, i] = True if i == 0 else (u >> np.uint64(7 * i)) > 0
        out[:, i] |= np.where(rest > 0, 128, 0).astype(np.uint8)
    return out[keep].tobytes()


STEP = 0.0001


def packed(v, f, n, c, a, uv, parts) -> bytes:
    """'EMB1', number of points, of triangles, bytes of the list, bytes of each block. Then:
    the list (JSON) | places: tenths of a millimetre, each as the step from the last | ways out: octahedron, 2 bytes | colour: roots, 3 bytes, and
    shade, 1 byte | masks: 4 bytes if there are any | corners: how far below the highest point so far."""
    q = np.round(v / STEP).astype(np.int64)
    places = small(np.diff(q, axis=0, prepend=np.zeros((1, 3), int)).ravel())
    m = n / np.maximum(np.abs(n).sum(1, keepdims=True), 1e-9)
    o = m[:, :2].copy()
    low = m[:, 2] < 0
    o[low] = (1 - np.abs(m[low][:, 1::-1])) * np.where(m[low][:, :2] >= 0, 1, -1)
    out = np.clip(np.round(o * 127), -127, 127).astype(np.int8).tobytes()
    colour = np.c_[np.clip(np.round(np.sqrt(np.clip(c, 0, 1)) * 63), 0, 63) * 4, np.clip(np.round(a * 63), 0, 63) * 4].astype(np.uint8).tobytes()
    masks = b"" if uv is None else np.clip(np.round(uv * 255), 0, 255).astype(np.uint8).tobytes()
    flat = f.ravel()
    high = np.maximum.accumulate(np.r_[-1, flat[:-1]]) + 1
    corners = small(high - flat)
    text = json.dumps(parts, separators=(",", ":"), ensure_ascii=False).encode()
    head = b"EMB1" + np.array([len(v), len(f), len(text), len(places), len(masks), len(corners)], "<u4").tobytes()
    return head + text + places + out + colour + masks + corners


# ---- what lies where ----


def pieces(work: Path, w: Warp):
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
        if kind == "muscle":
            t = np.clip((d["full"][s][:, None] - 0.30) / 0.32, 0, 1)
            c = linear("#FBEFE2") * (1 - t) + linear("#F4AC9E") * (1 + rng.uniform(-0.06, 0.06)) * t
            if any(x in low for x in PALE):
                c = np.repeat(linear("#FBEFE2")[None], len(v), 0)
        else:
            tone = {"bone": "#D6E5EF" if "cartilage" in low or "disk" in low else "#F8ECD8", "tooth": "#FFFDF8", "artery": "#F27F7B", "vein": "#8F97EA"}[kind]
            c = np.repeat(linear(tone)[None], len(v), 0)
        layer = {"bone": "bones", "tooth": "bones", "muscle": "muscles"}.get(kind, "vessels")
        plain, medical = named(a["name"], kind)
        piles[layer].add(plain, medical, "" if plain == "Skull" else side(a["name"]), v, f, ways(v, f, d["n"][s]), c)
    for i in shell:
        k = f"skull{i}"
        v = w.under(w(drawn[k + "_v"]), 0.0028)
        piles["bones"].add("Skull", "Cranium", "", v, drawn[k + "_f"], ways(v, drawn[k + "_f"], drawn[k + "_n"]), drawn[k + "_c"])
    for k, (plain, medical, layer) in told.items():
        v = w(drawn[k + "_v"])
        v = w.under(v, np.where((drawn[k + "_n"] * w.depth(v)[2]).sum(1) < -0.2, 0.0036, 0.0022))
        name, _, where = plain.partition(", ")
        piles[layer].add(name, medical, where.capitalize(), v, drawn[k + "_f"], ways(v, drawn[k + "_f"], drawn[k + "_n"]), drawn[k + "_c"])
    return piles


def organs(work: Path, src: Path, w: Warp, sex: str, piles) -> None:
    o = np.load(work / "organs.npz")
    for k in sorted({x[:-2] for x in o.files}):
        if k in (("male", "urethra_m") if sex == "f" else ("female",)) or k == "diaphragm":  # it stands with the muscles, here it would hide the liver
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
        n = ways(v, f, o[k + "_n"])
        if k == "lungs":
            v = over_heart(v, f, n, clay.form(w.under(w(o["heart_v"]), 0.0035), o["heart_f"], 0.002))
        own = clay.shade(v, n, [(v, f)], 0.012, 48)
        c = c * (0.62 + 0.38 * own[:, None] ** 1.2) * np.array([1, 1, 1])
        plain, medical = ORGANS[k]
        if k in ("male", "urethra_m"):  # what lies outside the belly would stick through the shorts
            hip = json_bone(work, sex, "upperleg01.L")[1]
            _, whose = connected_components(coo_matrix((np.ones(3 * len(f)), (f.ravel(), np.roll(f, 1, 1).ravel())), shape=(len(v), len(v))), directed=False)
            low = np.bincount(whose, v[:, 1]) / np.bincount(whose) < hip - 0.045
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
    if sex == "f":
        v, f, n, c = breasts(src, w)
        piles["organs"].add(*ORGANS["breasts"], "", v, f, n, c, hidden=True)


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


def json_bone(work: Path, sex: str, name: str) -> np.ndarray:
    d = np.load(work / f"person_{sex}.npz")
    return d["bones"][list(d["labels"]).index(name)]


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


def person(work: Path, sex: str):
    """Skin, face, hair and clothes as one net, and where it clears. The marks: 1 for what always stays (eyes, brows, lashes), nothing,
    1 for clothes, 1 for what vanishes without an edge (hair and clothes). The window tells the shader where the trunk, the neck and the
    crown are: it works out for every dot of the screen how clear the skin is there, so the edge is soft however large the triangles are."""
    d = np.load(work / f"person_{sex}.npz")
    bone = {k: d["bones"][i] for i, k in enumerate(d["labels"])}
    arm, eye = bone["upperarm01.L"], d["eyes"].mean(0)
    window = [bone["upperleg01.L"][1], arm[0] * 0.98, arm[1], bone["neck02"][1], eye[1], eye[2]]
    vs, fs, ns, cs, ms, ks, seen = [], [], [], [], [], [], 0
    for k, marks in (("skin", (0, 0, 0, 0)), ("face", (1, 0, 0, 0)), ("hair", (0, 0, 0, 1)), ("clothes", (0, 0, 1, 1))):
        v, f = d[k + "_v"].astype(float), d[k + "_f"]
        f = in_order(v, f)
        vs.append(v), fs.append(f + seen), ns.append(d[k + "_n"]), cs.append(d[k + "_c"]), ms.append(np.tile(np.array(marks, float), (len(v), 1))), ks.append(np.full(len(v), len(ks)))
        seen += len(v)
    v, f, n, c, m, what = (np.concatenate(x) for x in (vs, fs, ns, cs, ms, ks))
    used, first = np.unique(f.ravel(), return_index=True)
    order = used[np.argsort(first)]
    new = np.empty(len(v), int)
    new[order] = np.arange(len(order))
    return v[order], new[f], n[order], c[order], m[order], what[order], [round(float(x), 4) for x in window]


JOB: dict = {}


def write(k: str) -> str:
    out, sex, piles, who = JOB["out"], JOB["sex"], JOB["piles"], JOB["person"]
    if k == "person":
        v, f, n, c, m, what, window = who
        # The skin is shaded without hair and cloth: it shows when they clear, and then nothing may lie dark on it.
        own = [(v, f[np.isin(what[f[:, 0]], w)]) for w in ((0, 1), (0, 1), (0, 1, 2), (0, 3))]
        a = np.ones(len(v))
        for i, near in enumerate(own):
            a[what == i] = clay.shade(v[what == i], n[what == i], [near], SHADE[k], 64)
        data = packed(v, f, n, c, a, m, [{"name": "Skin", "window": window, "faces": [0, len(f)], "points": [0, len(v)]}])
        parts = [1]
    else:
        v, f, n, c, parts = piles[k].net()
        size = np.linalg.norm(n, axis=1, keepdims=True)
        n = np.where(np.isfinite(size) & (size > 0.1), n / np.maximum(size, 0.1), [[0.0, 0, 1]])
        shown = np.concatenate([f[p["faces"][0] : sum(p["faces"])] for p in parts if not p.get("hidden")])
        near = [(v, shown)]
        if k == "muscles":  # in a flat muscle the two sides can cross: an inner side that lies open is lit like an outer one
            scene = EmbreeScene()
            TriangleMesh(scene, v[shown].astype(np.float32))
            bare = scene.run((v - 1.5e-4 * n).astype(np.float32), (-n).astype(np.float32), query="DISTANCE") > 0.08
            n = np.where(bare[:, None], -n, n)
        a = clay.shade(v, n, near, SHADE[k], 48)
        if k == "bones":
            parts[0]["with"] = sum(p["name"] == "Jaw" or p["medical"] in TEETH for p in parts)  # the skull takes jaw and teeth along
        data = packed(v, f, n, c, a, None, parts)
    (out / f"{sex}_{k}.body").write_bytes(data)
    np.savez(JOB["work"] / f"out_{sex}_{k}.npz", v=v, f=f, n=n, c=c, a=a, shown=len(f) if k == "person" else len(shown), **({"m": m, "window": window} if k == "person" else {}))
    return f"  {sex} {k:8} {len(f):7} triangles {len(v):7} points {len(parts):4} parts {len(data) / 1e6:5.2f} MB"


if __name__ == "__main__":
    src, work, out = map(Path, sys.argv[1:4])
    out.mkdir(parents=True, exist_ok=True)
    for sex in [a for a in sys.argv[4:] if a in "fm"] or ["f", "m"]:
        t = time.time()
        w = Warp(work, sex)
        piles = pieces(work, w)
        organs(work, src, w, sex, piles)
        JOB |= {"out": out, "sex": sex, "piles": piles, "person": person(work, sex), "work": work}
        with get_context("fork").Pool(3) as pool:
            for line in pool.imap(write, [k for k in LAYERS if k in sys.argv[4:] or not set(sys.argv[4:]) & set(LAYERS)]):
                print(line, flush=True)
        print(f"  {sex} {time.time() - t:.0f} s")
