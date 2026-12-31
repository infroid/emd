"""What no free model holds, drawn by us in the measured man's space: the broad back muscle, the straight belly muscle, two chewing muscles,
the spinal cord with its nerves, the main nerves of arms and legs, and the piece of the neck vessels that is missing.

The nerves run along the bones and arteries that the textbooks name as their neighbours. They show the way, not every branch.

    python -I drawn.py <downloads> <work>      writes <work>/drawn.npz and drawn.json
"""

import json
import sys
from pathlib import Path

import numpy as np
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from scipy.ndimage import gaussian_filter, maximum_filter

sys.path.insert(0, str(Path(__file__).resolve().parent))

from scipy.interpolate import CubicSpline
from scipy.spatial import cKDTree

import clay3d as clay
from clay3d import linear
from organs import TISSUE, Man, Made, merged, pipe, round_
from shapes import flesh, leaf

TISSUE |= {"nerve": "#F3C64B", "cord": "#F6D67E", "artery": "#F27F7B", "vein": "#8F97EA"}


def mix(a: str, b: str, t: np.ndarray) -> np.ndarray:
    return linear(a) * (1 - t[:, None]) + linear(b) * t[:, None]


def sheet(b: Man, a: np.ndarray, z: np.ndarray, way, on, thick, soft=(1.5, 2.5), many=(28, 44), tone=None, lift=0.0006, bow=None, free=None, near=0.05):
    """A flat muscle from line `a` to line `z`. It lies on whatever `on` is, seen along `way`, as thick as `thick(u, t)` says."""
    s = EmbreeScene()
    TriangleMesh(s, (on[0][on[1]]).astype("f4"))
    u, t = np.meshgrid(np.linspace(0, 1, many[0]), np.linspace(0, 1, many[1]), indexing="ij")
    line = lambda q, x: np.stack([np.interp(x, np.linspace(0, 1, len(q)), q[:, i]) for i in range(3)], -1)
    p = (bow or (lambda a, z, u, t: a * (1 - t[..., None]) + z * t[..., None]))(line(a, u), line(z, u), u, t)
    d = way(p)
    far = 0.30
    hit = s.run((p + d * far).reshape(-1, 3).astype("f4"), -d.reshape(-1, 3).astype("f4"), query="DISTANCE").reshape(u.shape)
    up = np.where(hit < 2 * far, far - hit, np.nan)
    up = np.where(np.isfinite(up) & (np.abs(up) < near), up, np.nan)
    high = maximum_filter(np.nan_to_num(up, nan=-9), tuple(int(2 * x) + 1 for x in soft))  # it bridges what lies deeper
    up = np.where(high > -1, high, np.nan)
    ends = np.zeros_like(up) if free is None else free(u, t)  # 1: the line itself counts, not what lies below
    ok = np.isfinite(up)
    w = gaussian_filter(ok.astype(float), soft)
    up = gaussian_filter(np.where(ok, up, 0), soft) / np.maximum(w, 1e-3)
    up = up * (1 - ends)
    h = thick(u, t)
    inner, outer = p + d * (up + lift)[..., None], p + d * (up + lift + h)[..., None]
    n, m = u.shape
    v = np.concatenate([outer.reshape(-1, 3), inner.reshape(-1, 3)])
    i, j = np.meshgrid(np.arange(n - 1), np.arange(m - 1), indexing="ij")
    q = np.stack([i * m + j, (i + 1) * m + j, (i + 1) * m + j + 1, i * m + j + 1], -1).reshape(-1, 4)
    rim = np.r_[np.arange(m), np.arange(1, n) * m + m - 1, (n - 1) * m + np.arange(m - 2, -1, -1), np.arange(n - 2, 0, -1) * m]
    side = np.stack([rim, np.roll(rim, -1), np.roll(rim, -1) + n * m, rim + n * m], 1)
    q = np.concatenate([q, q[:, ::-1] + n * m, side])
    f = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    if np.einsum("ij,ij->", np.cross(v[f[: len(i.ravel()), 1]] - v[f[: len(i.ravel()), 0]], v[f[: len(i.ravel()), 2]] - v[f[: len(i.ravel()), 0]]), d.reshape(-1, 3)[f[: len(i.ravel()), 0]]) < 0:
        f = f[:, ::-1]
    one = Made.__new__(Made)
    one.v, one.f, one.n = v, f, smooth_ways(v, f)
    c = mix("#FBEFE2", "#F4AC9E", tone(u, t).ravel())
    one.c = np.concatenate([c, c])
    return one


def smooth_ways(v, f):
    q = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    n = np.zeros_like(v)
    for i in range(3):
        np.add.at(n, f[:, i], q)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-15)


def mirrored(m: Made) -> Made:
    o = Made.__new__(Made)
    o.v, o.n, o.c, o.f = m.v * [-1, 1, 1], m.n * [-1, 1, 1], m.c, m.f[:, ::-1]
    return o


def skull(b: Man) -> dict[int, tuple]:
    """The bones of the skull as one closed shell, then given back to their owners. In the source they do not quite meet."""
    ids = b.ids(r"^(frontal bone|occipital bone|sphenoid bone|ethmoid|(left|right) (parietal|temporal|zygomatic|nasal|lacrimal|palatine) bone|(left|right) maxilla|vomer)$")
    each = [clay.dots(*b.take([i]), 0.0012)[0] for i in ids]
    x = clay.form(*b.take(ids), 0.0011, 0.0004, 1.0, None, 0.0045)
    v, f = clay.skin(x, 17000)
    tree = cKDTree(np.concatenate(each))
    own = np.repeat(np.arange(len(ids)), [len(e) for e in each])
    _, near = tree.query(v[f].mean(1), k=9)
    vote = np.stack([(own[near] == i).sum(1) for i in range(len(ids))], 1)
    whose = vote.argmax(1)
    # a seam: darker where two bones meet
    apart = np.stack([cKDTree(e).query(v)[0] for e in each], 1)
    apart.sort(1)
    seam = np.exp(-(((apart[:, 1] - apart[:, 0]) / 0.0011) ** 2)) * (apart[:, 1] < 0.004)
    c = linear("#F8ECD8") * (1 - 0.30 * seam[:, None]) + linear("#D9B48F") * 0.30 * seam[:, None]
    n = x.normal(v)
    return {i: (v, f[whose == k], n, c) for k, i in enumerate(ids)}


def ramp(a, b, x):
    x = np.clip((x - a) / (b - a), 0, 1)
    return x * x * (3 - 2 * x)


# ---- muscles ----


def broad_back(b: Man) -> Made:
    on = b.get(r"left .*rib$|left (serratus anterior|serratus posterior inferior|external oblique|iliocostalis (thoracis|lumborum)|longissimus thoracis|spinalis)|left scapula|vertebra$|left external intercostal|left hip bone|sacrum$|left rhomboid major|left infraspinatus|left gluteus medius")
    spine = lambda y: b.get("vertebra$|^sacrum$")[0]
    s = spine(0)
    s = s[np.abs(s[:, 0]) < 0.004]
    back = lambda y: s[np.abs(s[:, 1] - y) < 0.010][:, 2].min()
    hip = b.get("left hip bone$")[0]
    crest = np.array([hip[np.abs(hip[:, 0] - x) < 0.003][hip[np.abs(hip[:, 0] - x) < 0.003][:, 1].argmax()] for x in (0.050, 0.070, 0.088, 0.100)])
    a = np.array([[0.002, y, back(y)] for y in np.linspace(1.195, 0.925, 12)] + [[0.030, 0.935, 0.012], *crest])
    s_ = np.r_[0, np.cumsum(np.linalg.norm(np.diff(a, axis=0), axis=1))]
    a = np.stack([np.interp(np.linspace(0, s_[-1], 60), s_, a[:, i]) for i in range(3)], 1)
    z = np.array([[0.176, 1.262, 0.079], [0.181, 1.235, 0.083]])
    axis = np.array([0, 0.075])

    def bow(a, z, u, t):
        def polar(p):
            q = p[..., [0, 2]] - axis
            return np.arctan2(q[..., 0], -q[..., 1]), np.linalg.norm(q, axis=-1)

        (fa, ra), (fz, rz) = polar(a), polar(z)
        rise = t ** (1.0 + 0.55 * u)  # the lower fibres climb late, along the flank
        turn = t ** (1.0 - 0.10 * u)
        f, r = fa + (fz - fa) * turn, ra + (rz - ra) * t
        return np.stack([axis[0] + r * np.sin(f), a[..., 1] + (z[..., 1] - a[..., 1]) * rise, axis[1] - r * np.cos(f)], -1)

    def way(p):
        q = p[..., [0, 2]] - axis
        q = q / np.linalg.norm(q, axis=-1, keepdims=True)
        return np.stack([q[..., 0], 0 * q[..., 0], q[..., 1]], -1)

    def thick(u, t):
        start = 0.14 + 0.22 * np.sin(np.pi * np.clip(u * 1.05, 0, 1)) ** 2  # the white sheet of the lower back
        body = ramp(start - 0.05, start + 0.12, t)
        edge = ramp(0, 0.06, u) * ramp(0, 0.06, 1 - u)
        return 0.0007 + (0.0032 + 0.0070 * ramp(0.45, 0.85, t)) * body * (0.35 + 0.65 * edge) * (1 - 0.55 * ramp(0.90, 1.0, t))

    tone = lambda u, t: ramp(0.10, 0.24, t - 0.24 * np.sin(np.pi * np.clip(u * 1.05, 0, 1)) ** 2) * ramp(0, 0.05, 1 - t)
    return sheet(b, a, z, way, on, thick, (1.4, 1.4), (28, 40), tone, bow=bow, free=lambda u, t: ramp(0.72, 0.92, t))


def straight_belly(b: Man) -> Made:
    on = b.get(r"left external oblique|linea alba|left .*rib$|costal cartilage|left hip bone")
    a = np.array([[0.006, 0.800, 0.13], [0.036, 0.812, 0.13]])
    z = np.array([[0.012, 1.150, 0.14], [0.050, 1.160, 0.14], [0.088, 1.128, 0.13]])

    def bow(a, z, u, t):
        p = a * (1 - t[..., None]) + z * t[..., None]
        p[..., 0] += np.sin(np.pi * np.clip(t, 0, 1)) * 0.022 * u + 0.004 * np.sin(np.pi * t) * (1 - u)
        return p

    bands = lambda u, t: sum(np.exp(-(((t - at - 0.014 * np.sin(5 * u + 9 * at)) / 0.011) ** 2)) for at in (0.52, 0.68, 0.84))

    def thick(u, t):
        side = (ramp(0, 0.20, u) * ramp(0, 0.20, 1 - u)) ** 0.6
        return 0.0006 + 0.0072 * side * (1 - 0.55 * bands(u, t)) * ramp(0, 0.12, t) * ramp(0, 0.09, 1 - t)

    tone = lambda u, t: (1 - 0.8 * bands(u, t)) * ramp(0.01, 0.10, t) * ramp(0.0, 0.05, 1 - t)

    return sheet(b, a, z, lambda p: np.broadcast_to(np.array([0.0, 0, 1]), p.shape), on, thick, (1.4, 2.0), (15, 62), tone, lift=-0.0002, bow=bow, near=0.15)


def chewing(b: Man) -> tuple[Made, Made]:
    """Temporalis: a fan on the temple that goes down behind the cheekbone arch to the tip of the jaw. Masseter: from the arch to the corner of
    the jaw. Places are (z, y), seen from his left."""
    bones = b.get(r"^left (parietal|temporal|zygomatic) bone$|^(frontal|sphenoid) bone$|^mandible$")
    scene = EmbreeScene()
    TriangleMesh(scene, bones[0][bones[1]].astype("f4"))

    def hit(q):
        p = np.stack([np.full(q.shape[:-1], 0.4), q[..., 1], q[..., 0]], -1).reshape(-1, 3).astype("f4")
        return 0.4 - scene.run(p, np.tile(np.array([-1, 0, 0], "f4"), (len(p), 1)), query="DISTANCE").reshape(q.shape[:-1])

    def grid(many):
        return np.meshgrid(np.linspace(0, 1, many[0]), np.linspace(0, 1, many[1]), indexing="ij")

    at = lambda x, q: np.stack([x, q[..., 1], q[..., 0]], -1)  # noqa: E731
    u, t = grid((34, 30))
    k = np.linspace(-0.30, np.pi * 1.10, 34)
    rim = np.stack([0.099 + np.where(np.cos(k) > 0, 0.044, 0.050) * np.cos(k), 1.548 + 0.044 * np.sin(k)], 1)
    v = np.linspace(0, 1, 34)[:, None]
    gate = np.array([0.142, 1.517]) * (1 - v) + np.array([0.104, 1.520]) * v
    foot = np.array([0.139, 1.492]) * (1 - v) + np.array([0.128, 1.491]) * v
    q = CubicSpline([0, 0.72, 1], np.stack([rim, gate, foot]), axis=0)(np.linspace(0, 1, 30)).transpose(1, 0, 2)
    on = gaussian_filter(np.where(q[..., 1] > 1.523, hit(q), 0.050), (1.2, 1.2), mode="nearest")
    thick = (0.0010 + 0.0052 * ramp(0, 0.45, t)) * (0.45 + 0.55 * np.sin(np.pi * u) ** 0.5) * (1 + 0.07 * np.cos(2 * np.pi * 9 * u))
    behind = ramp(0.55, 0.74, t)  # there the arch lies over it
    outer = (on + 0.0006 + thick) * (1 - behind) + (0.0535 - 0.0045 * ramp(0.74, 1, t)) * behind
    temple = leaf(at(outer, q), at(np.minimum(on + 0.0004, outer - 0.0010) * (1 - behind) + (outer - 0.0042) * behind, q), flesh(ramp(0.0, 0.14, t) * ramp(0, 0.30, 1 - t)))
    u, t = grid((22, 26))
    top = np.array([0.144, 1.4905]) * (1 - u[..., None]) + np.array([0.108, 1.4985]) * u[..., None]
    low = np.array([0.121, 1.4425]) * (1 - u[..., None]) + np.array([0.0965, 1.4570]) * u[..., None]
    q = top * (1 - t[..., None]) + low * t[..., None]
    base = 0.0605 * (1 - ramp(0, 1, t)) + 0.0425 * ramp(0, 1, t)  # its deep side, from the arch to the jaw
    body = np.sin(np.pi * np.clip(t * 0.9 + 0.07, 0, 1)) ** 0.7 * np.sin(np.pi * np.clip(u * 0.96 + 0.02, 0, 1)) ** 0.5
    outer = base + 0.0012 + 0.0075 * body * (1 + 0.06 * np.cos(2 * np.pi * 5 * u))
    cheek = leaf(at(outer, q), at(base - 0.0022 * body, q), flesh(ramp(0, 0.26, t + 0.05 * np.cos(2 * np.pi * 3 * u)) * ramp(0, 0.12, 1 - t)))
    return temple, cheek


# ---- nerves ----


class Guide:
    """Middle lines of long bones and arteries on his left."""

    def __init__(self, b: Man) -> None:
        self.b = b

    def at(self, name: str, y: float, room: float = 0.006) -> tuple[np.ndarray, np.ndarray]:
        v = self.b.get(f"^{name}$")[0]
        s = v[np.abs(v[:, 1] - y) < room]
        while len(s) < 4:
            room *= 1.6
            s = v[np.abs(v[:, 1] - y) < room]
        lo, hi = s.min(0), s.max(0)
        return np.array([(lo[0] + hi[0]) / 2, y, (lo[2] + hi[2]) / 2]), (hi - lo) / 2

    def by(self, name: str, ys, dx=0.0, dz=0.0, out=(0.0, 0.0)) -> list[np.ndarray]:
        """Points beside a bone or artery: `out` counts in its own half widths, dx and dz in metres."""
        got = []
        for y in ys:
            c, r = self.at(name, y)
            got.append(c + [out[0] * r[0] + dx, 0, out[1] * r[2] + dz])
        return got

    def middle(self, name: str) -> np.ndarray:
        v = self.b.get(f"^{name}$")[0]
        return (v.min(0) + v.max(0)) / 2


def nerve(points, thick0: float, thick1: float, sides=8, many=None, colour="nerve", flat=1.0) -> Made:
    p = np.array(points, float)
    n = many or max(12, int(np.linalg.norm(np.diff(p, axis=0), axis=1).sum() / 0.009))
    return pipe(round_(p, n), np.linspace(thick0, thick1, n), colour, sides, flat)


def canal(b: Man) -> np.ndarray:
    """The middle of the canal between the vertebrae, top to bottom: the places with bone close by on all four sides."""
    v, f = b.get("vertebra$|^axis$|^sacrum$")
    s = EmbreeScene()
    TriangleMesh(s, v[f].astype("f4"))
    y, z = np.meshgrid(np.arange(1.468, 0.870, -0.002), np.arange(0.0, 0.110, 0.001), indexing="ij")
    p = np.stack([0 * y, y, z], -1).reshape(-1, 3)
    near = np.stack([s.run(p.astype("f4"), np.tile(np.array(d, "f4"), (len(p), 1)), query="DISTANCE") for d in ((1, 0, 0), (-1, 0, 0), (0, 0, 1), (0, 0, -1))], 1)
    ok = ((near[:, :2] < 0.017) & (near[:, :2] > 0.004)).all(1) & (near[:, 2:] < 0.018).all(1) & (near[:, 2:].sum(1) > 0.009)
    ok = ok.reshape(y.shape)
    ys = np.array([a for a, k in zip(y[:, 0], ok) if k.sum() > 5])
    zs = np.array([np.median(b_[k]) for b_, k in zip(z, ok) if k.sum() > 5])
    for _ in range(3):  # leave out what does not fit its neighbours
        line = np.polynomial.Polynomial.fit(ys, zs, 9)
        good = np.abs(line(ys) - zs) < 0.006
        ys, zs = ys[good], zs[good]
    line = np.polynomial.Polynomial.fit(ys, zs, 9)
    names = ["axis", *(f"{w} cervical vertebra" for w in ("third", "fourth", "fifth", "sixth", "seventh")), *(f"{w} thoracic vertebra" for w in ("first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth", "eleventh", "twelfth")), *(f"{w} lumbar vertebra" for w in ("first", "second", "third", "fourth", "fifth"))]
    at = np.array([g[:, 1].max() * 0.55 + g[:, 1].min() * 0.45 for g in (b.get(f"^{n}$")[0] for n in names)])
    return np.stack([0 * at, at, line(np.clip(at, ys.min(), ys.max()))], 1)


def exits(b: Man, c: np.ndarray) -> list[np.ndarray]:
    """Where each nerve leaves on his left, C1 to S3: between two vertebrae, beside the canal."""
    v = c[:, :3]
    holes = [np.array([0.019, 1.470, 0.062]), np.array([0.021, 1.452, 0.062])]  # C1, C2
    holes += [np.array([0.017 if i < 5 else 0.016 if i < 17 else 0.020, (v[i, 1] + v[i + 1, 1]) / 2, (v[i, 2] + v[i + 1, 2]) / 2 + 0.004]) for i in range(len(v) - 1)]
    holes += [np.array([0.020, v[-1, 1] - 0.024, v[-1, 2] + 0.002])]  # below L5
    sac = b.get("^sacrum$")[0]
    for i in range(3):
        yy = 0.893 - 0.022 * i
        s = sac[(np.abs(sac[:, 1] - yy) < 0.004) & (np.abs(sac[:, 0] - 0.022) < 0.006)]
        holes.append(np.array([0.022 - 0.002 * i, yy, s[:, 2].max() + 0.001]))
    return holes


def nerves(b: Man) -> dict[str, tuple[str, str, Made]]:
    g, c = Guide(b), canal(b)
    print("  canal mm", (1000 * c[:, 1:]).round(0).tolist())
    line = c[:, :3].copy()
    top = np.array([[0, 1.492, 0.071], [0, 1.474, 0.066]])
    line = np.concatenate([top, line])
    end = np.interp(1.025, line[::-1, 1], np.arange(len(line))[::-1])  # the cord ends beside the first lumbar disk
    k = np.linspace(0, end, 70)
    path = np.stack([np.interp(k, np.arange(len(line)), line[:, i]) for i in range(3)], 1)
    y = path[:, 1]
    r = 0.0044 + 0.0016 * np.exp(-(((y - 1.385) / 0.035) ** 2)) + 0.0010 * np.exp(-(((y - 1.075) / 0.03) ** 2))
    r *= ramp(1.020, 1.050, y) * 0.86 + 0.14
    cord = pipe(path, r, "cord", 14)
    out = {"cord": ("Spinal cord", "Spinal cord", cord)}

    holes = exits(b, c)
    print("  nerves leaving", len(holes), "(C1 to S3)")
    segs = np.r_[np.linspace(1.478, 1.372, 8), np.linspace(1.355, 1.110, 12), np.linspace(1.098, 1.062, 5), np.linspace(1.055, 1.036, 3)]
    on = lambda yy: np.array([np.interp(yy, path[::-1, 1], path[::-1, i]) for i in range(3)])
    roots, tail = [], []
    for h, s in zip(holes, segs):
        a = on(s) + [0.003, 0, 0]
        if s - h[1] > 0.05:  # the horse's tail: they run down inside the canal first
            yy = np.linspace(s - 0.012, h[1] + 0.012, 5)
            inside = np.stack([np.linspace(0.0035, 0.0065, 5), yy, np.interp(yy, line[::-1, 1], line[::-1, 2])], 1)
            tail.append(nerve([a, *inside, h, h + [0.008, -0.010, 0.003]], 0.0009, 0.0016, 6))
        else:
            roots.append(nerve([a, (a + h) / 2 + [0, 0.002, 0], h, h + [0.009, -0.006, 0.004]], 0.0010, 0.0017, 6, 9))
    out["roots"] = ("Nerves of the spine", "Spinal nerves", merged(*roots, *map(mirrored, roots)))
    out["tail"] = ("Nerve ends of the spine", "Cauda equina", merged(*tail, *map(mirrored, tail)))

    # Along the ribs: under the lower edge, from the spine to the side of the breastbone.
    ribs, order = [], "first second third fourth fifth sixth seventh eighth ninth tenth eleventh twelfth".split()
    for i, w in enumerate(order):
        q = b.get(f"^left {w} rib$")[0]
        mid = np.array([0, np.interp(q[:, 1].mean(), line[::-1, 1], line[::-1, 2]) + 0.055])
        fi = np.arctan2(q[:, 0], -(q[:, 2] - mid[1]))
        pts = []
        for a in np.linspace(np.percentile(fi, 6), np.percentile(fi, 98), 15 if i < 10 else 9):
            s = q[np.abs(fi - a) < 0.10]
            if len(s) < 5:
                continue
            low = s[s[:, 1] < np.percentile(s[:, 1], 25)].mean(0)
            into = np.array([mid[0], low[1], mid[1]]) - low
            pts.append(low + into / np.linalg.norm(into) * 0.0015 + [0, -0.0022, 0])
        pts = np.array(pts)
        for _ in range(2):
            pts[1:-1] = 0.25 * pts[:-2] + 0.5 * pts[1:-1] + 0.25 * pts[2:]
        h = holes[8 + i] + [0.009, -0.006, 0.004]
        ribs.append(nerve([h - [0.004, 0, 0.002], *pts], 0.0015, 0.0008, 6, 36))
    out["ribs"] = ("Nerves between the ribs", "Intercostal nerves", merged(*ribs, *map(mirrored, ribs)))

    def both(key: str, plain: str, latin: str, *many: Made) -> None:
        one = merged(*many)
        out[key + "_l"] = (plain + ", left", latin, one)
        out[key + "_r"] = (plain + ", right", latin, mirrored(one))

    # The arm
    ax = "left axillary artery"
    trunk = np.array([0.055, 1.352, 0.083])
    under = np.array([0.098, 1.322, 0.086])
    plexus = [nerve([holes[4 + i] + [0.004, -0.003, 0.002], trunk + [-0.012, 0.012 - 0.006 * i, 0.002 * i], trunk + [0.012, -0.004 - 0.002 * i, 0], under + [0.003 * (i - 2), 0.002 * (2 - i), 0.003 * (i - 2)]], 0.0020, 0.0022, 7) for i in range(5)]
    pit = g.at("left axillary artery", 1.275)[0]
    plexus += [nerve([under + [0.002 * d, 0, 0.002 * e], (under + pit) / 2 + [0.004 * d, 0.004, 0.006 * e], pit + [0.006 * d, 0, 0.006 * e]], 0.0024, 0.0022, 7) for d, e in ((1, -0.6), (-1, -0.6), (0, 1))]
    both("plexus", "Arm nerve network", "Brachial plexus", *plexus)
    br, hu, ra, ul = "left brachial artery", "left humerus", "left radius", "left ulna"
    hand = {k: [g.middle(f"left {w} metacarpal bone"), g.middle(f"proximal phalanx of left {n}"), g.middle(f"distal phalanx of left {n}")] for k, (w, n) in enumerate([("first", "thumb"), ("second", "index finger"), ("third", "middle finger"), ("fourth", "ring finger"), ("fifth", "little finger")])}
    wrist = g.middle("left capitate") + [0, 0.006, 0.014]

    def finger(start, k: int, side: float) -> Made:
        m, p, d = hand[k]
        along = d - m
        across = np.cross(along / np.linalg.norm(along), [0, 0, 1.0])
        across *= -np.sign(across[0]) * side  # +1: the side of the thumb
        w = 0.0065 if k else 0.008
        return nerve([start, (np.array(start) + m) / 2 + [0, 0, 0.004], m + [0, 0, 0.010] + across * w * 0.5, p + [0, 0, 0.0065] + across * w, (p + d) / 2 + [0, 0, 0.005] + across * w, d + [0, 0, 0.004] + across * w * 0.7], 0.0010, 0.0006, 6, 26)

    med = [pit + [0.002, 0, 0.007], *g.by(br, (1.20, 1.15, 1.10), 0.004, 0.004), *g.by(br, (1.045,), -0.008, 0.004), [0.221, 0.990, 0.092], [0.229, 0.930, 0.103], [0.238, 0.870, 0.112], [0.250, 0.820, 0.129], wrist]
    both("median", "Middle arm nerve", "Median nerve", nerve(med, 0.0024, 0.0017), *(finger(wrist, k, s) for k, s in ((0, 1), (0, -1), (1, 1), (1, -1), (2, 1), (2, -1), (3, 1))))
    funny = g.at(hu, 1.040)
    uw = g.middle("left pisiform") + [0.007, 0, 0.004]
    uln = [pit + [-0.004, 0, -0.001], *g.by(br, (1.20, 1.15), -0.005, -0.002), [0.186, 1.095, 0.064], [funny[0][0] - funny[1][0] + 0.004, 1.040, funny[0][2] - funny[1][2] + 0.004], [0.199, 1.008, 0.062], *g.by("left ulnar artery", (0.940, 0.890, 0.845), -0.004, 0.0), uw]
    both("ulnar", "Funny bone nerve", "Ulnar nerve", nerve(uln, 0.0021, 0.0015), *(finger(uw, k, s) for k, s in ((3, -1), (4, 1), (4, -1))))
    rad = [pit + [0.002, 0, -0.008], *g.by(hu, (1.225,), -0.004, -0.004, (-0.5, -1.0)), *g.by(hu, (1.180,), 0, -0.006, (0.1, -1)), *g.by(hu, (1.140,), 0.005, -0.003, (0.9, -0.6)), *g.by(hu, (1.100,), 0.005, 0.003, (0.9, 0.5)), *g.by(hu, (1.050,), 0.0, 0.006, (0.45, 1)), *g.by(ra, (1.000, 0.950, 0.900), 0.004, 0.003, (0.9, 0.7)), *g.by(ra, (0.850,), 0.004, 0, (1, 0.1)), *g.by(ra, (0.812,), 0.002, -0.003, (0.9, -0.6))]
    m1, m2 = hand[0][0], hand[1][0]
    back = np.array(rad[-1])
    ends = [nerve([back, m1 + [0.004, 0.010, -0.010], hand[0][1] + [0.003, 0, -0.008]], 0.0010, 0.0006, 6), nerve([back, (back + m2) / 2 + [0, 0, -0.012], m2 + [0, 0, -0.009], hand[1][1] + [0, 0, -0.008]], 0.0010, 0.0006, 6), nerve([back, (back + hand[2][0]) / 2 + [0, 0, -0.014], hand[2][0] + [0, 0, -0.009], hand[2][1] + [0, 0, -0.008]], 0.0010, 0.0006, 6)]
    both("radial", "Back of arm nerve", "Radial nerve", nerve(rad, 0.0025, 0.0011), *ends)
    mus = [pit + [0.005, 0.002, 0.005], [0.176, 1.235, 0.092], [0.190, 1.180, 0.094], [0.206, 1.110, 0.098], [0.226, 1.055, 0.102], [0.243, 0.980, 0.104], [0.254, 0.900, 0.108]]
    both("musculo", "Front upper arm nerve", "Musculocutaneous nerve", nerve(mus, 0.0018, 0.0008))

    # The leg
    fa, fe, ti, fi_ = "left femoral artery", "left femur", "left tibia", "left fibula"
    groin = g.at(fa, 0.812)[0] + [0.014, 0, 0.001]
    lum = [np.array([0.052, 0.965, 0.066]), np.array([0.068, 0.905, 0.082]), np.array([0.072, 0.860, 0.108])]
    start = [nerve([holes[k] + [0.006, -0.008, 0.002], lum[0] + [-0.006, 0.016 * (22.5 - k), 0], lum[1], lum[2]], 0.0016, 0.0019, 7) for k in (21, 22, 23)]
    thigh = nerve([lum[2], groin, *g.by(fa, (0.770, 0.735), 0.012, 0.0)], 0.0032, 0.0024)
    fan = [nerve([g.at(fa, 0.735)[0] + [0.012, 0, 0], *g.by(fa, (0.690,), a, z), [x, 0.600, zz], [x2, 0.500, zz2]], 0.0014, 0.0007, 6) for a, z, x, zz, x2, zz2 in ((0.028, 0.004, 0.092, 0.140, 0.094, 0.138), (0.040, 0.0, 0.124, 0.122, 0.128, 0.108), (0.018, 0.002, 0.062, 0.128, 0.056, 0.120))]
    saph = nerve([g.at(fa, 0.735)[0] + [0.010, 0, 0], *g.by(fa, (0.690, 0.640, 0.590, 0.540), 0.008, 0.003), [0.043, 0.470, 0.092], [0.034, 0.400, 0.086], [0.036, 0.330, 0.090], [0.040, 0.220, 0.092], [0.042, 0.110, 0.084], [0.044, 0.030, 0.086], [0.046, -0.020, 0.112]], 0.0014, 0.0008)
    both("femoral", "Front thigh nerve", "Femoral nerve", *start, thigh, *fan, saph)
    obt = [holes[21] + [0.006, -0.008, 0.002], [0.044, 0.945, 0.062], [0.054, 0.895, 0.066], [0.056, 0.855, 0.090], [0.040, 0.822, 0.106], [0.040, 0.795, 0.108], [0.048, 0.740, 0.108], [0.054, 0.680, 0.112]]
    both("obturator", "Inner thigh nerve", "Obturator nerve", nerve(obt, 0.0017, 0.0009))
    gate = np.array([0.060, 0.862, 0.032])
    sacral = [nerve([holes[k] + [0.006, -0.008, 0.001], (holes[k] + gate) / 2 + [0.004, 0, 0.012], gate], 0.0020, 0.0028, 7) for k in range(23, 28)]
    buttock = np.array([0.086, 0.812, 0.022])
    sci = [gate, (gate + buttock) / 2 + [0.004, 0.004, -0.004], buttock, [0.092, 0.760, 0.028], *g.by(fe, (0.690, 0.610, 0.540), -0.004, -0.014, (0, -1)), [0.078, 0.475, 0.056]]
    split = np.array(sci[-1])
    po, pt, at_ = "left popliteal artery", "left posterior tibial artery", "left anterior tibial artery"
    toe = lambda n: (g.middle(f"left {n[0]} metatarsal bone"), g.middle(f"proximal phalanx of left {n[1]}"))
    toes = [toe(x) for x in (("first", "big toe"), ("second", "second toe"), ("third", "third toe"), ("fourth", "fourth toe"), ("fifth", "little toe"))]
    ankle = np.array([0.046, 0.005, 0.066])
    heel = np.array([0.058, -0.030, 0.088])
    tib = [split, *g.by(po, (0.430, 0.390, 0.350), 0.002, -0.008), *g.by(pt, (0.270, 0.200, 0.130, 0.070), 0.004, -0.004), ankle, heel]
    sole = [nerve([heel, (heel + m) / 2 + [0, -0.004, 0], m + [0, -0.012, 0.004], p + [0.004, -0.008, 0]], 0.0013, 0.0007, 6) for m, p in toes]
    both("sciatic", "Sciatic nerve", "Sciatic nerve", *sacral, nerve(sci, 0.0052, 0.0044, 10, flat=0.7))
    both("tibial", "Calf nerve", "Tibial nerve", nerve(tib, 0.0030, 0.0018), *sole)
    neck, wide = g.at(fi_, 0.325)
    fib = [split, [0.100, 0.420, 0.054], [neck[0] + wide[0] - 0.002, 0.355, neck[2] - wide[2] - 0.004], neck + [wide[0] + 0.004, 0, 0.0], [0.108, 0.295, 0.092], *g.by(at_, (0.250, 0.190, 0.120, 0.060), 0.004, 0.001), [0.076, 0.008, 0.108]]
    top_ = np.array(fib[-1])
    tops = [nerve([top_, (top_ + m) / 2 + [0, 0.016, 0], m + [0, 0.010, 0.002], p + [0.004, 0.008, 0]], 0.0011, 0.0006, 6) for m, p in toes]
    both("fibular", "Shin nerve", "Common fibular nerve", nerve(fib, 0.0026, 0.0013), *tops)

    # The two long ones to heart, lungs and belly
    ca = "left internal carotid artery"
    vag = [[0.020, 1.500, 0.080], *g.by(ca, (1.470, 1.445), 0.007, -0.006), [0.024, 1.400, 0.098], [0.025, 1.360, 0.104], [0.026, 1.320, 0.106], [0.024, 1.285, 0.088], [0.016, 1.240, 0.070], [0.010, 1.190, 0.078], [0.008, 1.140, 0.098], [0.014, 1.108, 0.118], [0.022, 1.080, 0.128]]
    both("vagus", "Vagus nerve", "Vagus nerve", nerve(vag, 0.0017, 0.0010))
    phr = [holes[3] + [0.006, -0.004, 0.004], [0.034, 1.385, 0.092], [0.032, 1.350, 0.098], [0.032, 1.315, 0.112], [0.040, 1.270, 0.128], [0.058, 1.220, 0.135], [0.066, 1.180, 0.134], [0.064, 1.158, 0.130]]
    both("phrenic", "Breathing nerve", "Phrenic nerve", nerve(phr, 0.0013, 0.0009))
    return out


def neck(b: Man) -> dict[str, tuple[str, str, Made]]:
    """His model stops at the thyroid and starts again under the skull: the stretch between is ours."""
    g, out = Guide(b), {}
    for s, low, high in (("left", 1.366, 1.440), ("right", 1.366, 1.440)):
        a, r = g.at(f"{s} common carotid artery", low)
        c, _ = g.at(f"{s} internal carotid artery", high)
        sign = 1 if s == "left" else -1
        fork = (a + c) / 2 + [0.004 * sign, 0.012, 0]
        face = [fork, fork + [0.006 * sign, 0.018, 0.006], fork + [0.018 * sign, 0.045, -0.004], fork + [0.030 * sign, 0.075, -0.016], fork + [0.034 * sign, 0.110, -0.012]]
        out[f"carotid_{s[0]}"] = (f"Neck artery, {s}", "Carotid artery", merged(pipe(round_(np.array([a - [0, 0.004, 0], (a + fork) / 2, fork]), 16), np.linspace(0.0033, 0.0040, 16), "artery", 12), pipe(round_(np.array([fork, (fork + c) / 2, c + [0, 0.004, 0]]), 14), np.linspace(0.0034, 0.0026, 14), "artery", 12)))
        out[f"face_{s[0]}"] = (f"Face and scalp artery, {s}", "External carotid artery", pipe(round_(np.array(face), 26), np.linspace(0.0028, 0.0014, 26), "artery", 10))
        j, _ = g.at(f"{s} internal jugular vein", 1.374)
        up = [j - [0, 0.004, 0], j + [0.005 * sign, 0.030, -0.006], j + [0.006 * sign, 0.065, -0.016], [0.029 * sign, 1.475, 0.088], [0.030 * sign, 1.500, 0.074]]
        out[f"jugular_{s[0]}"] = (f"Neck vein, {s}", "Internal jugular vein", pipe(round_(np.array(up), 26), np.linspace(0.0046, 0.0036, 26), "vein", 12))
    return out


if __name__ == "__main__":
    src, work = Path(sys.argv[1]), Path(sys.argv[2])
    b = Man(src, work)
    temple, cheek = chewing(b)
    made: dict[str, tuple[str, str, str, Made]] = {}
    for key, plain, latin, m in (("lat", "Broad back muscle", "Latissimus dorsi", broad_back(b)), ("rectus", "Straight belly muscle", "Rectus abdominis", straight_belly(b)), ("temple", "Temple muscle", "Temporalis", temple), ("cheek", "Chewing muscle", "Masseter", cheek)):
        made[key + "_l"], made[key + "_r"] = (plain + ", left", latin, "muscles", m), (plain + ", right", latin, "muscles", mirrored(m))
    made |= {k: (p, l, "nerves", m) for k, (p, l, m) in nerves(b).items()}
    made |= {k: (p, l, "vessels", m) for k, (p, l, m) in neck(b).items()}
    bones = {}
    for i, (v, f, n, c) in skull(b).items():
        used, back = np.unique(f, return_inverse=True)
        bones |= {f"skull{i}_{a}": x for a, x in zip("vfnc", (v[used], back.reshape(-1, 3), n[used], c[used]))}
    np.savez(work / "drawn.npz", **bones, **{f"{k}_{a}": getattr(x[3], a) for k, x in made.items() for a in "vfnc"})
    (work / "drawn.json").write_text(json.dumps({k: list(x[:3]) for k, x in made.items()}, indent=0))
    print(len(made), "pieces", sum(len(x[3].f) for x in made.values()), "triangles")
