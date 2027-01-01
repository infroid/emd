"""Organs and insides that no free model holds as one piece, drawn by us after the textbook: the eye and a bone cut open, the skin,
a nail, small glands. Each is made to the size and place of what was measured beside it.
"""

import clay3d as clay
import numpy as np
from clay3d import linear, ramp
from drawn import mirrored
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from inner import cut, raw
from organs import Made, Man, ear_canal, ears, her_pelvis, merged, pipe, simple, solid
from scipy.ndimage import distance_transform_edt
from scipy.spatial import cKDTree
from shapes import blob, cord, leaf, line, lumps, melt, net, rod, spline, tint, turned


def noise(p: np.ndarray, size: float, seed: int = 0) -> np.ndarray:
    """A soft irregular pattern between -1 and 1."""
    r, out = np.random.default_rng(seed), np.zeros(len(p))
    for _ in range(7):
        d = r.normal(size=3)
        out += np.sin(p @ d / np.linalg.norm(d) * 2 * np.pi / size * r.uniform(0.7, 1.4) + r.uniform(0, 6.3))
    return out / 3.5


# ---- head ----


def eye_inside(b: Man) -> dict:
    """His left eye without its outer half: cornea, iris, lens, glass body, retina, choroid, white coat, and the nerve at the back."""
    ball, iris = b.get("^left sclera$")[0], b.get("^left iris$")[0]
    m = np.linalg.lstsq(np.c_[2 * ball, np.ones(len(ball))], (ball**2).sum(1), rcond=None)[0][:3]
    big = float(np.median(np.linalg.norm(ball - m, axis=1)))
    way = (iris.mean(0) - m) * [0.15, 0.3, 1]
    way /= np.linalg.norm(way)
    k, parts = big / 0.0120, []
    arc = lambda r, a, z, n: [(r * np.sin(t), r * np.cos(t)) for t in np.radians(np.linspace(a, z, n))]  # noqa: E731
    half = dict(middle=m, axis=way, zero=[-1.0, 0, 0], start=-90, end=90, many=40)  # the half towards the nose stays
    side = lambda q: np.array(q) * k  # noqa: E731

    def shell(outside: list, inside: list, colour: str) -> None:
        """A coat of the eye, closed where it is cut."""
        a, z = side(outside), side(inside)
        loop = np.concatenate([a, z[::-1], a[:1]])
        parts.append(turned(loop, colour=colour, **half))
        n = len(a)
        u = np.cross(way, [0, 1.0, 0])
        up = np.cross(u, way) / np.linalg.norm(np.cross(u, way))
        for s in (1, -1):  # the cut face, above and below the line of sight
            p = np.concatenate([a, z])
            v = m + p[:, :1] * up * s + p[:, 1:] * way
            q = np.stack([np.arange(n - 1), np.arange(1, n), np.arange(1, n) + n, np.arange(n - 1) + n], 1)
            f = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
            parts.append(net(v, f if s < 0 else f[:, ::-1], tint(colour), np.repeat([[1.0, 0, 0]], len(v), 0)))

    shell(arc(0.0120, 30, 176, 50), arc(0.0111, 30, 176, 50), "white")
    shell(arc(0.0111, 38, 176, 46), arc(0.0106, 38, 176, 46), "atrium")
    shell(arc(0.0106, 62, 176, 42), arc(0.0100, 62, 176, 42), "lining")
    dome = [(0.0078 * np.sin(t), 0.0053 + 0.0078 * np.cos(t)) for t in np.radians(np.linspace(0, 50, 18))]
    thin = [(0.0072 * np.sin(t), 0.0053 + 0.0072 * np.cos(t)) for t in np.radians(np.linspace(0, 50, 18))]
    shell(dome, thin, "canal")
    shell([(0.0022, 0.0090), (0.0040, 0.0092), (0.0062, 0.0093)], [(0.0022, 0.0086), (0.0040, 0.0086), (0.0062, 0.0086)], "iris")
    shell([(0.0062, 0.0081), (0.0076, 0.0070), (0.0086, 0.0056)], [(0.0054, 0.0072), (0.0064, 0.0060), (0.0078, 0.0049)], "eye_muscle")
    t = np.linspace(0, np.pi, 22)
    parts.append(turned(side(np.c_[0.0046 * np.sin(t), 0.0066 + 0.0020 * np.cos(t)]), middle=m, axis=way, zero=[-1.0, 0, 0], colour="epiglottis", many=40))
    nerve = b.get("^left optic nerve$")[0]  # the measured one has steps: a smooth curve through it, from the ball to where it enters the skull
    nerve, z = nerve[nerve[:, 2] > 0.108], np.linspace(0.129, 0.110, 5)
    curve = np.stack([np.polyval(np.polyfit(nerve[:, 2], nerve[:, k], 2), z) for k in (0, 1)], 1)
    parts.append(cord([m - way * 0.0106 * k, m - way * 0.0134 * k, *np.c_[curve, z]], 0.0019, 0.0019, "nerve", 16))
    up = np.cross(np.cross(way, [0, 1.0, 0]), way)
    up /= np.linalg.norm(up)
    r = np.random.default_rng(2)  # the fine vessels on the retina, from where the nerve enters
    for i in range(9):
        a, tone = np.radians(100 + 19 * i + r.uniform(-5, 5)), ("artery", "vein")[i % 2]
        u = np.cross([0, 1.0, 0], way)
        spread = lambda t: m + big * 0.822 * (-way * np.cos(t) + (up * np.sin(a) + u * np.cos(a)) * np.sin(t))  # noqa: B023, E731
        parts.append(cord([spread(x) for x in np.linspace(0.05, 1.15, 7)], 0.00022, 0.00010, tone, 5))
    return {"eye_inside": ("Inside of the eye", "Cornea, iris, lens, vitreous body, retina", "organs", merged(*parts), "ours pair hidden turn=78")}


def inner_ear(b: Man) -> dict:
    """Hammer, anvil and stirrup, larger and with their true forms, behind the eardrum."""
    m = ears(b)["ears"]
    kind = np.abs(m.c - tint("drum")).sum(1) < 0.01
    drum = m.v[kind & (m.v[:, 0] > 0)].mean(0)
    x, y, z = np.array([-1.0, 0, 0]), np.array([0, 1.0, 0]), np.array([0, 0, 1.0])
    at = lambda i, u, w: drum + x * i / 1000 + y * u / 1000 + z * w / 1000  # noqa: E731
    bone = "bone"
    t = np.linspace(0, np.pi / 2, 9)
    out = [turned(np.c_[0.0046 * np.sin(t), 0.0013 * (1 - np.cos(t))][::-1], at(1.0, 0, 0), -x * 0.95 + y * 0.30, y, "drum", many=40), turned(np.c_[np.r_[0.0046, 0.0051, 0.0050, 0.0044], np.r_[0.0013, 0.0014, 0.0008, 0.0010]], at(1.0, 0, 0), -x * 0.95 + y * 0.30, y, "tendon", many=40)]
    for m in out:  # higher than wide: 9.5 to 8.0 mm in 20 ears (Talas 2021, doi 10.28920/dhm51.1.10-17)
        m.v[:] = drum + (m.v - drum) * [1.0, 0.94, 0.79]
    out.append(lumps([(at(0.9, -0.6, 0), at(1.9, 3.2, 0.1), 0.00035, 0.00050, bone), (at(1.9, 3.2, 0.1), at(2.3, 4.9, 0.0), 0.0005, 0.00045, bone), (at(2.3, 5.6, 0.0), at(2.5, 6.1, 0.0), 0.0011, 0.0010, bone), (at(1.9, 3.2, 0.1), at(1.1, 3.6, 0.5), 0.0004, 0.0002, bone)], 0.0005, 0.00012, 1400))
    out.append(lumps([(at(3.2, 5.8, -1.2), at(3.5, 5.3, -1.6), 0.0011, 0.0010, bone), (at(3.4, 5.4, -1.7), at(3.3, 5.6, -4.6), 0.0007, 0.0003, bone), (at(3.6, 5.0, -1.7), at(4.0, 0.9, -1.4), 0.0006, 0.00035, bone), (at(4.0, 0.9, -1.4), at(4.8, 0.6, -1.3), 0.00035, 0.00035, bone)], 0.0005, 0.00012, 1400))
    ring = [(at(5.2, 0.6, -1.3), at(6.0, 0.7, -0.5), 0.00035, 0.00028, bone), (at(6.0, 0.7, -0.5), at(7.6, 0.7, 0.0), 0.00028, 0.00028, bone), (at(5.2, 0.6, -1.3), at(6.0, 0.7, -2.1), 0.00035, 0.00028, bone), (at(6.0, 0.7, -2.1), at(7.6, 0.7, -2.6), 0.00028, 0.00028, bone), (at(7.8, 0.7, 0.1), at(7.8, 0.7, -2.7), 0.00045, 0.00045, bone)]
    out.append(lumps(ring, 0.0002, 0.00010, 1400))
    return {"hearing": ("Hearing bones and eardrum", "Hammer, anvil, stirrup, tympanic membrane", "organs", merged(*out), "ours pair hidden turn=-35")}


def ear_tube(b: Man) -> dict:
    """The way from behind the eardrum down to the throat, 37 mm long as in 11 ears (Ishijima 2000, doi 10.1177/000348940010900603):
    one fifth of it in the bone, wide at both ends, narrow where bone goes over into gristle."""
    path, _ = ear_canal(b, 1)
    drum = path[-1]
    a, z = drum + np.array([-2.2, -1.0, 2.5]) / 1000, np.array([0.0125, 1.4905, 0.1130])
    t = np.linspace(0, 1, 34)
    way = spline([a, a * 0.64 + z * 0.36 + [0, 0.0006, 0], a * 0.3 + z * 0.7 + [0, 0.0010, 0], z], t)
    wide = np.interp(t, [0, 0.10, 0.25, 0.65, 1.0], [0.0030, 0.0023, 0.0011, 0.0021, 0.0040])
    tube = pipe(way, wide, "lining", 18, 0.62)
    bone = ramp(0.25, 0.20, t)
    k = np.clip((np.linalg.norm(tube.v[:, None] - way[None], axis=2)).argmin(1), 0, len(t) - 1)
    tube.c = tint("lining") * (1 - bone[k, None]) + tint("bone") * bone[k, None]
    m = ears(b)["ears"]
    mine = (m.v[m.f][..., 0] > 0).all(1)
    used, f = np.unique(m.f[mine], return_inverse=True)
    other = net(m.v[used], f.reshape(-1, 3), tint("resting"), m.n[used])
    return {"ear_tube": ("Ear tube", "Auditory (Eustachian) tube", "organs", merged(tube, other), "ours pair hidden turn=40")}


def tongue(b: Man) -> dict:
    """The measured tongue alone, with the small bumps on its back and the row of large ones before its root."""
    m = merged(simple(b.get("^tongue$"), "tongue", 7000, 0.0007, 0.0003, 1.3, 0.002))
    r = np.random.default_rng(1)
    top = m.v[(m.n[:, 1] > 0.45) & (m.v[:, 2] > 0.128)]
    knob = [(0, 0.0006), (0.0004, 0.0005), (0.0006, 0.0001), (0.0006, -0.0004)]
    ring = [(0, 0.0012), (0.0010, 0.0011), (0.0014, 0.0003), (0.0019, 0.0008), (0.0023, -0.0004)]
    bumps = [turned(knob, p, [0, 1, 0.2], [1, 0, 0], "gum", many=7) for p in top[r.choice(len(top), 130, replace=False)]]
    row = [turned(ring, top_at(m, x, 0.1290 - 0.35 * (0.012 - abs(x))), [0, 0.8, -0.5], [1, 0, 0], "gum", many=14) for x in (-0.012, -0.008, -0.004, 0, 0.004, 0.008, 0.012)]
    return {"tongue": ("Tongue", "Tongue", "organs", merged(m, *bumps, *row), "hidden turn=20 tilt=48")}


def top_at(m: Made, x: float, z: float) -> np.ndarray:
    near = np.hypot(m.v[:, 0] - x, m.v[:, 2] - z) < 0.003
    return m.v[near][m.v[near][:, 1].argmax()]


def tear_drain(b: Man) -> dict:
    """Two fine canals from the lids, the sac, and the duct down into the nose."""
    parts = [
        cord([[0.0175, 1.5215, 0.1625], [0.0165, 1.5245, 0.1630], [0.0125, 1.5215, 0.1610]], 0.0005, 0.0005, "duct"), cord([[0.0175, 1.5160, 0.1625], [0.0165, 1.5135, 0.1630], [0.0125, 1.5190, 0.1610]], 0.0005, 0.0005, "duct"),
        lumps([([0.0110, 1.5240, 0.1605], [0.0110, 1.5150, 0.1600], 0.0021, 0.0025, "lining"), ([0.0110, 1.5150, 0.1600], [0.0125, 1.5020, 0.1560], 0.0020, 0.0017, "duct"), ([0.0125, 1.5020, 0.1560], [0.0130, 1.4920, 0.1530], 0.0017, 0.0019, "duct")], 0.001, 0.0003, 2200),
    ]  # fmt: skip
    gland = simple(b.get("^left lacrimal gland"), "gland", 1500, 0.0004, 0.0002, 0.9)
    ball = simple(b.get("^left sclera$|^left cornea$"), "resting", 1600, 0.0006, 0.0, 1.2, 0.002)
    return {"tear_drain": ("Tear ducts", "Lacrimal canals, sac and nasolacrimal duct", "organs", merged(*parts, gland, ball), "ours pair hidden turn=-15")}


# ---- glands and pelvis ----


def glands(b: Man) -> dict:
    """Four small glands behind the thyroid, shown on it; and the two peas under the prostate."""
    from organs import throat as neck

    thyroid = neck(b)["thyroid"]
    pale = net(thyroid.v, thyroid.f, tint("resting"), thyroid.n)
    four = []
    for s in (1, -1):
        lobe = thyroid.v[thyroid.v[:, 0] * s > 0.012]
        for share in (0.72, 0.30):
            y = lobe[:, 1].min() + share * np.ptp(lobe[:, 1])
            ring = lobe[np.abs(lobe[:, 1] - y) < 0.003]
            p = ring[ring[:, 2].argmin()] + [-0.0010 * s, 0, 0.0002]
            four.append(lumps([(p + [0, 0.0016, 0], p - [0, 0.0014, 0], 0.0019, 0.0022, "gland")], 0.001, 0.0004, 600))
    pro = b.get("^prostate$")[0]
    under = np.array([0.0070, pro[:, 1].min() - 0.0080, pro[:, 2].mean() + 0.004])
    pea = merged(lumps([(under, under + [0.0005, 0.001, 0], 0.0036, 0.0030, "gland"), (under + [0.002, -0.001, 0.001], under - [0.001, 0.002, 0], 0.0026, 0.0026, "gland")], 0.0015, 0.0004, 1400), cord([under, under + [-0.0030, -0.0090, 0.0050], under + [-0.0065, -0.0200, 0.0110]], 0.0007, 0.0005, "duct"))
    way_out = cord([pro.mean(0) * [0, 1, 1], under * [0, 1, 1] + [0, -0.004, 0.003], under * [0, 1, 1] + [0, -0.022, 0.013]], 0.0032, 0.0030, "resting", 14)
    return {
        "parathyroid": ("Four small neck glands", "Parathyroid glands", "organs", merged(pale, *four), "ours hidden turn=180"),
        "peas": ("Pea glands", "Bulbourethral glands", "organs", merged(simple(b.get("^prostate$"), "resting", 1600, 0.0008, 0.0, 1.2, 0.002), way_out, pea, mirrored(pea)), "ours his hidden"),
    }


def outlet(b: Man) -> dict:
    """Hers is short: about four centimetres from the bladder, before the birth canal."""
    bl, va = b.get("^urinary bladder$")[0], her_pelvis(b)(b.atlas("f", "VH_F_vagina$")[0])
    low = va[va[:, 1] < np.percentile(va[:, 1], 12)]
    end = np.array([0, low[:, 1].min() + 0.002, low[:, 2].max() + 0.004])
    neck = bl[bl[:, 1] < bl[:, 1].min() + 0.003].mean(0) * [0, 1, 1]
    length = np.linalg.norm(end - neck)
    end = neck + (end - neck) / length * min(max(length, 0.034), 0.042)
    way = np.array([neck + [0, 0.003, 0], neck * 0.6 + end * 0.4 + [0, 0, -0.0015], end])
    m = lumps([(way[0], way[1], 0.0052, 0.0036, "bladder"), (way[1], way[2], 0.0036, 0.0036, "bladder")], 0.002, 0.0005, 2400)
    print("    her urine outlet mm", round(1000 * float(np.linalg.norm(end - neck))))
    return {"outlet_f": ("Urine outlet", "Urethra", "organs", merged(m, simple((bl, b.get("^urinary bladder$")[1]), "resting", 2400, 0.0011, 0.0, 1.3, 0.003)), "ours her hidden turn=35")}


def folds(b: Man) -> dict:
    """The fat apron before the bowels is measured. The fold that holds the small bowel is ours: fifteen centimetres at its root, metres at its rim."""
    from pathlib import Path

    from sources import Glb

    g = Glb(Path(b.src) / "hra" / "f-omentum.glb")
    ids = [i for i, n in enumerate(g.nodes) if "mesh" in n]
    v = np.concatenate([g.mesh(i)[0] for i in ids]).astype(float)
    f = np.concatenate([g.mesh(i)[1] + o for i, o in zip(ids, np.cumsum([0, *(len(g.mesh(i)[0]) for i in ids)]))])
    front = b.get("^stomach$|transverse colon|^small intestine|jejunum|ileum")[0]
    size = 0.92
    v = (v - (v.min(0) + v.max(0)) / 2) * size
    v += [front[:, 0].mean() * 0.3, 1.075 - v[:, 1].max(), np.percentile(front[:, 2], 99) + 0.002 - v[:, 2].max() * 0.4]
    apron = raw(v, f, "omentum", 16000)
    n, folds_ = 340, 19  # a fan of short root and long rim, the bowel along its rim
    u, t = np.meshgrid(np.linspace(0, 1, n), np.linspace(0, 1, 22), indexing="ij")
    root = np.array([0.016, 1.020, 0.108]) * (1 - u[..., None]) + np.array([-0.030, 0.940, 0.108]) * u[..., None]
    a = np.radians(118 - 262 * u)
    swing = 2 * np.pi * folds_ * u
    way = np.stack([np.cos(a), np.sin(a), 0.10 + 0 * u], -1)
    side = np.stack([-np.sin(a), np.cos(a), 0 * a], -1)
    long = 0.092 + 0.010 * np.sin(5 * np.pi * u) - 0.012 * np.cos(2 * np.pi * u)
    p = root + way * (long * t)[..., None] + np.array([0, 0, 1.0]) * (0.034 * np.sin(np.pi * t / 2) + t**1.5 * 0.0105 * np.sin(swing))[..., None] + side * (t**2 * 0.0075 * np.cos(swing + 0.6))[..., None]
    fat = ((0.5 + 0.5 * np.cos(2 * swing)) * (1 - 0.8 * t) + 0.25 * (1 - t)).ravel()[:, None].clip(0, 1)
    out = np.array([0, 0, 1.0])
    fan = leaf(p + out * 0.0008, p - out * 0.0008, tint("lining") * (1 - fat) + tint("omentum") * fat)
    twigs = [cord(p[i, 1:21:3] + out * 0.0014, 0.0013, 0.0006, "artery" if j % 2 else "vein", 6) for j, i in enumerate(range(6, n - 4, 10))]
    twigs.append(pipe(p[:, -1] + way[:, -1] * 0.0045, np.full(n, 0.0068), "resting", 10))
    return {
        "apron": ("Fat apron of the belly", "Greater omentum", "organs", apron, "hidden"),
        "mesentery": ("Fold that holds the small bowel", "Mesentery", "organs", merged(fan, *twigs), "ours hidden"),
        "dividers": ("Tough sheets between the brain parts", "Dura mater: falx, tentorium", "organs", dividers(b), "ours hidden turn=55 tilt=10"),
    }


def dividers(b: Man) -> Made:
    """The upright sheet between the two halves of the brain is ours, the roof over the little brain is measured."""
    s, mid = EmbreeScene(), np.array([0, 1.550, 0.080])
    v, f = b.get("^(frontal|occipital) bone$|(parietal|temporal) bone$")
    TriangleMesh(s, v[f].astype("f4"))
    u, t = np.meshgrid(np.linspace(0, 1, 60), np.linspace(0, 1, 12), indexing="ij")
    a = np.radians(-6 + 198 * u)
    d = np.stack([0 * a, np.sin(a), np.cos(a)], -1)
    r = s.run(np.tile(mid, (u.size, 1)).astype("f4"), d.reshape(-1, 3).astype("f4"), query="DISTANCE").reshape(u.shape) - 0.0015
    free = line([[0, 1.541, 0.158], [0, 1.572, 0.136], [0, 1.592, 0.092], [0, 1.580, 0.060], [0, 1.549, 0.040], [0, 1.535, 0.000]], 60)[:, None]
    p = (mid + d * r[..., None]) * (1 - t[..., None]) + free * t[..., None]
    x = np.array([0.0009, 0, 0])
    return merged(leaf(p + x, p - x, tint("tendon")), raw(*b.get("^tentorium cerebelli$"), "tendon", 5000))


# ---- bone, skin, nail ----


def marrow(b: Man) -> dict:
    """His left thigh bone with its front half taken off: hard bone outside, a sponge with red marrow at the ends, yellow marrow in the shaft."""
    v, f = b.get("^left femur$")
    x = solid((v, f), 0.0011, 0.0, 1.0, 0.004)
    ys = np.linspace(v[:, 1].min(), v[:, 1].max(), 90)
    mid = np.array([[np.median(q[:, 0]), np.median(q[:, 2])] if len(q := v[np.abs(v[:, 1] - y) < 0.006]) else [np.nan, np.nan] for y in ys])
    line = np.polynomial.Polynomial.fit(ys, mid[:, 1], 5)
    g = np.stack(np.meshgrid(*(np.arange(n) * x.step + x.low[k] for k, n in enumerate(x.phi.shape)), indexing="ij"), -1)
    room = clay.Form(distance_transform_edt(x.phi < 0) * x.step, x.low, x.step)

    def made_of(p: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
        """Of hard bone, of red marrow, of the fine beams between."""
        y = p[:, 1]
        hard = np.interp(y, [0.36, 0.40, 0.46, 0.62, 0.74, 0.79, 0.84], [0.0018, 0.0022, 0.0042, 0.0060, 0.0050, 0.0026, 0.0018])
        red = np.maximum(ramp(0.755, 0.785, y), 0.75 * (1 - ramp(0.400, 0.440, y)))
        sponge = np.abs(noise(p, 0.0115, 3) * 0.6 + noise(p, 0.0070, 5) * 0.4)
        return 1 - ramp(hard - 0.0008, hard + 0.0008, room.at(p)), red, red * (1 - ramp(0.05, 0.16, sponge))

    q = g.reshape(-1, 3)
    shell, _, web = made_of(q)
    face = (q[:, 2] - line(q[:, 1]) - 0.001 - 0.0013 * np.maximum(shell, 0.6 * web)).reshape(x.phi.shape)
    half = clay.Form(np.maximum(x.phi, face), x.low, x.step)
    p, t = clay.skin(half, 36000)
    n = half.normal(p)
    shell, red, web = (k[:, None] for k in made_of(p))
    c = tint("fat") * (1 - red) + tint("marrow") * red
    c = c * (1 - web * 0.8) + tint("bone") * web * 0.8
    c = c * (1 - shell) + tint("bone") * shell
    outside = (p[:, 2] < line(p[:, 1]) - 0.0012)[:, None]
    c = np.where(outside, tint("bone"), c)
    return {"marrow": ("Bone marrow", "Red and yellow marrow, in the thigh bone", "organs", net(p, t, c, n), "ours hidden 1200")}


def skin(b: Man) -> dict:
    """A small block of skin, forty times as large as life: horny layer, true skin, fat, with hairs, oil glands, a sweat gland, vessels and a nerve."""
    r = np.random.default_rng(5)
    w, h = 0.030, 0.026
    ridge = lambda x, z: 0.0010 * np.sin(x * 620 + 1.2 * np.sin(z * 210)) + 0.0007 * np.sin(z * 480 + 2 * np.sin(x * 160))  # noqa: E731
    top = lambda x, z: h + 0.0007 * np.sin(x * 260 + 1) * np.sin(z * 230) + 0.0005 * np.sin(x * 700 + z * 330)  # noqa: E731
    low = lambda x, z: h - 0.0052 + 1.6 * ridge(x, z)  # noqa: E731
    fat = lambda x, z: 0.0105 + 0.0012 * np.sin(x * 330 + 2) * np.cos(z * 300)  # noqa: E731
    a = 0.8 * w

    def box(p, inset=0.0):
        q = np.abs(p[:, [0, 2]]) - [w, a]
        return np.linalg.norm(np.maximum(q + 0.0015, 0), axis=1) - 0.0015 + inset

    def layer(up, down, colour, many, gap=0.00012):
        def phi(p):
            return np.maximum.reduce([box(p), (p[:, 1] - up(p[:, 0], p[:, 2])) * 0.8 + gap, (down(p[:, 0], p[:, 2]) - p[:, 1]) * 0.8 + gap])

        return blob(phi, lambda p: np.repeat(tint(colour)[None], len(p), 0), [-w, 0, -a], [w, h + 0.002, a], 0.00055, many, True, 0.5)

    parts = [layer(top, low, "skin", 9000), layer(low, fat, "true_skin", 9000)]
    seeds = np.c_[r.uniform(-w, w, 90), r.uniform(0.000, 0.0115, 90), r.uniform(-a, a, 90)]
    tree = cKDTree(seeds)

    def lobes(p):
        d, _ = tree.query(p, k=2)
        groove = 0.0009 * np.exp(-(((d[:, 1] - d[:, 0]) / 0.0013) ** 2))
        return np.maximum.reduce([box(p), (p[:, 1] - fat(p[:, 0], p[:, 2])) * 0.8 + 0.0001, -p[:, 1]]) + groove

    parts.append(blob(lobes, lambda p: np.repeat(tint("fat")[None], len(p), 0), [-w, 0, -a], [w, 0.014, a], 0.0006, 12000, False, 0.9))
    front = a + 0.0002
    for x, lean in ((-0.0170, 0.0045), (0.0120, 0.0050)):  # two hairs, cut open at the front face
        foot, out_ = np.array([x, 0.0075, front]), np.array([x + lean, h + 0.0004, front])
        way = (out_ - foot) / np.linalg.norm(out_ - foot)
        parts += [lumps([(foot, foot + way * 0.017, 0.0014, 0.0011, "skin"), (foot - way * 0.0006, foot + way * 0.0008, 0.0022, 0.0017, "skin")], 0.001, 0.00035, 1600), cord([foot + [0, 0, 0.0010], foot + way * 0.010 + [0, 0, 0.0010], out_ + [0, 0, 0.0004], out_ + way * 0.010 + [0, 0.001, -0.001], out_ + way * 0.0175 + [0.003, 0, -0.003]], 0.00075, 0.00035, "hair", 8)]
        gland = foot + way * 0.0115 + [0.0026, 0, 0.0002]
        parts.append(lumps([(gland, gland + [0.0004, 0.0008, 0], 0.0013, 0.0009, "omentum"), (gland + [0.0014, -0.0008, 0], gland + [0.0004, 0, 0], 0.0011, 0.0009, "omentum"), (gland + [0.0002, -0.0016, 0], gland, 0.0011, 0.0009, "omentum"), (gland, gland + [-0.0022, 0.0016, 0], 0.0008, 0.0005, "omentum")], 0.0007, 0.0003, 1400))
        parts.append(cord([foot + way * 0.0045 + [-0.0010, 0, 0.0002], foot + way * 0.0100 + [-0.0045, 0.0010, 0.0002], [x - 0.0050, 0.0195, front]], 0.0006, 0.0003, "eye_muscle", 7, belly=0.0003))
    t = np.linspace(0, 1, 70)
    coil = np.stack([-0.0025 + 0.0019 * np.sin(t * 31) * (0.6 + 0.4 * np.sin(t * 9)), 0.0095 + 0.0017 * np.cos(t * 23), front + 0.0003 + 0.0011 * np.sin(t * 17)], 1)
    parts.append(pipe(coil, np.full(70, 0.00062), "sweat", 7))
    rise = np.linspace(0, 1, 40)
    parts.append(pipe(np.stack([-0.0025 + 0.0006 * np.sin(rise * 26) * ramp(0.62, 0.75, rise) + 0.0010 * rise, 0.0108 + (h - 0.0103) * rise, front + 0.0001 + 0 * rise], 1), np.full(40, 0.00045), "sweat", 7))
    for tone, y0, dz in (("artery", 0.0118, 0.0002), ("vein", 0.0104, 0.0004)):
        parts.append(cord([[-w, y0, front + dz], [-0.012, y0 + 0.0006, front + dz], [0.006, y0 - 0.0004, front + dz], [w, y0 + 0.0004, front + dz]], 0.00075, 0.00075, tone, 8))
        for x in (-0.024, -0.0095, 0.0045, 0.0235):
            s = 0.0012 if tone == "artery" else -0.0012
            parts.append(cord([[x + s, y0, front + dz], [x + s * 1.3, 0.0160, front + dz], [x + s * 0.8, 0.0188, front + dz], [x, 0.0196, front + dz]], 0.00045, 0.00028, tone, 6))
    parts.append(cord([[w, 0.0088, front + 0.0003], [0.022, 0.0092, front + 0.0003], [0.0195, 0.0130, front + 0.0003], [0.0190, 0.0176, front + 0.0003]], 0.0006, 0.0004, "nerve", 7))
    parts.append(lumps([([0.0190, 0.0178, front], [0.0188, 0.0192, front], 0.0008, 0.0010, "nerve")], 0.0005, 0.0003, 500))
    m = merged(*parts)
    v, f_ = b.get("^skin$")
    arm = v[(v[:, 0] > 0.20) & (v[:, 0] < 0.25) & (np.abs(v[:, 1] - 0.930) < 0.02)]
    spot = arm[arm[:, 2].argmax()]
    del f_
    m.v = m.v * 0.62 + spot - [0, 0.008, 0.012]
    return {"skin": ("Skin", "Skin with hair, oil and sweat glands, fat below", "organs", m, "ours hidden turn=-32 tilt=24 1500")}


def nail(b: Man) -> dict:
    """The tip of his left ring finger with the nail: plate, half moon, skin fold."""
    v, _ = b.get("^distal phalanx of left ring finger$")
    long, wide, thick = 0.027, 0.0078, 0.0064

    def body(p):  # a finger's end: round, a little flat, closing like a thimble
        t = np.clip((p[:, 1] - 0.0130) / (long - 0.0130), 0, 1.2)
        close = np.sqrt(np.clip(1 - t**2.3, 0.0004, 1))
        q = np.hypot(p[:, 0] / (wide * close), p[:, 2] / (thick * close * (1 - 0.06 * t)))
        return np.maximum.reduce([(q - 1) * thick * close, -p[:, 1], p[:, 1] - long])

    def phi(p):
        d = body(p)
        fold = rod(p, [-0.0050, 0.0118, thick * 0.74], [0.0050, 0.0118, thick * 0.74], 0.0011, 0.0011)
        middle_ = rod(p, [-0.0030, 0.0114, thick * 0.98], [0.0030, 0.0114, thick * 0.98], 0.0009, 0.0009)
        d = melt(melt(d, fold, 0.0015), middle_, 0.0012)
        for s in (1, -1):
            d = melt(d, rod(p, [0.0062 * s, 0.0120, thick * 0.60], [0.0056 * s, 0.0215, thick * 0.46], 0.0011, 0.0005), 0.0012)
        return d

    tip = blob(phi, lambda p: np.repeat(tint("skin")[None], len(p), 0), [-0.010, 0, -0.008], [0.010, 0.030, 0.009], 0.00030, 9000, soft=0.6)
    u, w = np.meshgrid(np.linspace(-1, 1, 41), np.linspace(0, 1, 70), indexing="ij")
    x = 0.0058 * u
    y = (0.0112 - 14 * x**2) * (1 - w) + (0.0274 - 40 * x**2) * w
    top = np.stack([x, y, thick * 1.02 * np.sqrt(1 - (x / (wide * 1.04)) ** 2) - 0.50 * np.maximum(y - 0.0190, 0) ** 1.18], -1)  # curved across, a little beyond the tip
    moon, free = 1 - ramp(0.0150, 0.0156, y + 60 * x**2), ramp(0.0248, 0.0252, y + 34 * x**2)
    c = tint("nail") * (1 - moon.ravel()[:, None]) + linear("#FFF6F0") * moon.ravel()[:, None]
    c = c * (1 - free.ravel()[:, None]) + tint("tooth") * free.ravel()[:, None]
    m = merged(tip, leaf(top + [0, 0, 0.0004], top - [0, 0, 0.0005], c))
    m.v[:, 1] *= -1  # the finger points down, its back is to the front of the page
    m.f = m.f[:, ::-1]
    m.n = m.n * [1, -1, 1]
    turn = np.diag([-1.0, 1, -1])
    m.v, m.n = m.v @ turn, m.n @ turn
    m.v += (v.min(0) + v.max(0)) / 2 - (m.v.min(0) + m.v.max(0)) / 2
    return {"nail": ("Nail", "Nail plate, lunula, nail fold", "organs", m, "ours hidden turn=155 tilt=-10")}


__all__ = ["cut", "eye_inside", "folds", "glands", "inner_ear", "marrow", "nail", "outlet", "skin", "tear_drain", "tongue"]
