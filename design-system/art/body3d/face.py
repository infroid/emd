"""The muscles that move the face, drawn by us under the measured man's skin. No free model has them. Their course, their width and what lies
above what follow the textbook (Gray's Anatomy, 1918, plates 378 to 381); their thickness is a little more than life, so that one sees them.
Each lies on a calm pale head, eyes and mouth closed: a red patch alone says nothing, and a red mask with holes for eyes would frighten.
"""

import clay3d as clay
import numpy as np
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from organs import Made, Man, merged, simple
from scipy.ndimage import distance_transform_edt, gaussian_filter
from shapes import Front, along, flesh, leaf, net, ramp, spline, tint


def strap(face: Front, one, other, thick, deep, ends=(0.12, 0.08), many=(15, 18), bundles: float = 3) -> Made:
    """A flat muscle between two edges, both given as points (x, y) seen from the front, from where it is fixed to what it moves."""
    u, t = np.meshgrid(np.linspace(0, 1, many[0]), np.linspace(0, 1, many[1]), indexing="ij")
    xy = spline(one, t) * (1 - u[..., None]) + spline(other, t) * u[..., None]
    h = along(thick, t) * (0.30 + 0.70 * np.sin(np.pi * u) ** 0.6) * (1 + 0.16 * np.cos(2 * np.pi * bundles * u)) * (0.45 + 0.55 * ramp(0, 0.2, t) * ramp(0, 0.15, 1 - t))
    d = along(deep, t)
    outer, inner = (face.at(xy, (d + x).ravel()).reshape(*u.shape, 3) for x in (0 * h, h))
    return leaf(outer, inner, flesh(ramp(0, max(ends[0], 1e-3), t) * ramp(0, max(ends[1], 1e-3), 1 - t)))


def loop(face: Front, middle, inside, outside, thick: float, deep: float, many=(17, 54), bundles: float = 4) -> Made:
    """A muscle that closes like a purse: a ring of fibres. `inside` and `outside` are (half width, up, down)."""
    u, t = np.meshgrid(np.linspace(0, 1, many[0]), np.linspace(0, 2 * np.pi, many[1], endpoint=False), indexing="ij")
    half = lambda e: np.stack([e[0] * np.cos(t), np.where(np.sin(t) > 0, e[1], e[2]) * np.sin(t)], -1)  # noqa: E731
    xy = np.array(middle) + half(inside) * (1 - u[..., None]) + half(outside) * u[..., None]
    h = thick * (0.35 + 0.65 * np.sin(np.pi * u) ** 0.5) * (1 + 0.15 * np.cos(2 * np.pi * bundles * u))
    outer, inner = (face.at(xy, (deep + x).ravel()).reshape(*u.shape, 3) for x in (0 * h, h))
    return leaf(outer, inner, flesh(np.ones(u.size)), ring=True)


def calm_head(b: Man) -> Made:
    """His head from his own skin, a little smaller, so that the muscles lie on it."""
    v, f = b.get("^skin$")
    scene, mid = EmbreeScene(), np.array([0, 1.512, 0.085])
    TriangleMesh(scene, v[f].astype("f4"))
    a, t = np.meshgrid(np.radians(np.arange(0, 360, 1.5)), np.radians(np.linspace(0.5, 179.5, 150)), indexing="ij")
    d = np.stack([np.sin(t) * np.sin(a), np.cos(t), np.sin(t) * np.cos(a)], -1)
    r = 0.4 - scene.run((mid + d * 0.4).reshape(-1, 3).astype("f4"), -d.reshape(-1, 3).astype("f4"), query="DISTANCE").reshape(a.shape)
    floor = np.where(d[..., 1] < 0, (1.392 - mid[1]) / np.minimum(d[..., 1], -1e-6), 9)
    r = r[tuple(distance_transform_edt((r < 0.05) | (r > 0.35), return_distances=False, return_indices=True))]
    crown = np.degrees(t) < 24  # the measured skin is not whole there
    r[crown] = np.minimum(r[crown], np.median(r[(np.degrees(t) > 24) & (np.degrees(t) < 28)]) + 0.002)
    ear = (np.abs(np.abs(np.sin(a)) - 1) < 0.10) & (np.abs(d[..., 1]) < 0.42)
    neck = np.where(np.degrees(t) > 118, (0.060 - 0.012 * np.cos(a)) / np.sin(t), 9)  # and no shoulders
    r = np.minimum(np.where(ear, np.minimum(r, 0.0755), r), np.where((np.cos(a) < 0.45), np.minimum(neck, floor), floor))
    slit = r < gaussian_filter(r, 4, mode=("wrap", "nearest")) - 0.004  # eyes and mouth close
    near = distance_transform_edt(slit, return_distances=False, return_indices=True)
    r = np.minimum(gaussian_filter(r[tuple(near)], 1.5, mode=("wrap", "nearest")) - 0.0092, floor)
    p = mid + d * r[..., None]
    n, m = a.shape
    i, j = np.meshgrid(np.arange(n), np.arange(m - 1), indexing="ij")
    k = (i + 1) % n
    q = np.stack([i * m + j, k * m + j, k * m + j + 1, i * m + j + 1], -1).reshape(-1, 4)
    p, t = clay.fewer(p.reshape(-1, 3), np.concatenate([q[:, [0, 2, 1]], q[:, [0, 3, 2]]]), 5000)
    ears = simple(b.get("^external ear"), "resting", 1200, 0.0008, 0.0, 1.0)
    return merged(net(p, t, tint("resting")), ears)


def scalp(b: Man) -> Made:
    """One muscle in the forehead and one at the back of the head, with a wide tendon over the crown between them."""
    v, f = b.get("^(frontal|occipital) bone$|(parietal|temporal) bone$")
    s = EmbreeScene()
    TriangleMesh(s, v[f].astype("f4"))
    u, t = np.meshgrid(np.linspace(-1, 1, 37), np.linspace(0, 1, 56), indexing="ij")
    up = np.radians(4 + 186 * t)
    out = np.radians(np.interp(t, [0, 0.2, 0.5, 0.8, 1], [30, 33, 38, 34, 27])) * u
    d = np.stack([np.sin(out), np.cos(out) * np.sin(up), np.cos(out) * np.cos(up)], -1)
    mid = np.array([0, 1.538, 0.082])
    hit = 0.4 - s.run((mid + d * 0.4).reshape(-1, 3).astype("f4"), -d.reshape(-1, 3).astype("f4"), query="DISTANCE").reshape(u.shape)
    front, back = ramp(0, 0.30, 0.30 - t + 0.10 * np.abs(u)), ramp(0.80, 0.86, t)
    front = ramp(0.2, 0.75, 1 - t / 0.33 - 0.12 * (1 - np.abs(u)))
    gap = ramp(0.05, 0.16, np.abs(u))  # the two bellies at the back do not meet
    red = np.maximum(front, back * gap)
    h = 0.0009 + 0.0019 * red * (1 + 0.12 * np.cos(2 * np.pi * 7 * u))
    h = h * (0.5 + 0.5 * ramp(0, 0.05, t) * ramp(0, 0.05, 1 - t)) * (0.6 + 0.4 * ramp(0, 0.1, 1 - np.abs(u)))
    grid = lambda r: mid + d * r[..., None]  # noqa: E731
    return leaf(grid(hit + 0.0008 + h), grid(hit + 0.0008), flesh(red))


def ear_muscles(b: Man) -> Made:
    """Three small fans that pull at the ear: from before, from above, from behind."""
    v, f = b.get("^left (parietal|temporal) bone$|^frontal bone$|^occipital bone$")
    s = EmbreeScene()
    TriangleMesh(s, v[f].astype("f4"))
    out = []
    for one, other, bundles in (  # (z, y) seen from his left
        ([(0.124, 1.532), (0.104, 1.526)], [(0.121, 1.549), (0.102, 1.532)], 2),
        ([(0.118, 1.572), (0.099, 1.536)], [(0.070, 1.576), (0.083, 1.537)], 4),
        ([(0.052, 1.522), (0.074, 1.519)], [(0.052, 1.509), (0.074, 1.511)], 2),
    ):
        u, t = np.meshgrid(np.linspace(0, 1, 15), np.linspace(0, 1, 12), indexing="ij")
        q = spline(one, t) * (1 - u[..., None]) + spline(other, t) * u[..., None]
        p = np.stack([np.full(u.shape, 0.4), q[..., 1], q[..., 0]], -1)
        x = 0.4 - s.run(p.reshape(-1, 3).astype("f4"), np.tile(np.array([-1, 0, 0], "f4"), (u.size, 1)), query="DISTANCE").reshape(u.shape)
        x = np.where(x < 0, np.median(x), x) + 0.0045 + 0.004 * t**2
        h = 0.0016 * (0.35 + 0.65 * np.sin(np.pi * u) ** 0.6) * (1 + 0.15 * np.cos(2 * np.pi * bundles * u))
        at = lambda k: np.stack([k, p[..., 1], p[..., 2]], -1)  # noqa: B023, E731
        out.append(leaf(at(x + h), at(x), flesh(ramp(0, 0.15, t) * ramp(0, 0.12, 1 - t))))
    return merged(*out)


def face_muscles(b: Man) -> dict:
    from drawn import mirrored

    f = Front(b)
    eye = loop(f, (0.0305, 1.5185), (0.0150, 0.0070, 0.0065), (0.0275, 0.0235, 0.0215), 0.0021, 0.0020)
    mouth = loop(f, (0, 1.4610), (0.0225, 0.0016, 0.0016), (0.0330, 0.0150, 0.0135), 0.0044, 0.0024, (17, 64), 4)
    frown = strap(f, [(0.0060, 1.5340), (0.0170, 1.5425), (0.0310, 1.5460)], [(0.0070, 1.5400), (0.0170, 1.5480), (0.0310, 1.5490)], 0.0024, 0.0058)
    nose = merged(
        strap(f, [(0.0016, 1.5160), (0.0014, 1.5300), (0.0022, 1.5480)], [(0.0062, 1.5160), (0.0058, 1.5300), (0.0100, 1.5480)], 0.0015, 0.0022, bundles=2, many=(10, 16)),
        strap(f, [(0.0190, 1.4900), (0.0120, 1.5000), (0.0010, 1.5030)], [(0.0185, 1.4780), (0.0130, 1.4890), (0.0010, 1.4950)], 0.0013, 0.0018, ends=(0.15, 0.25), bundles=3),
    )
    lifters = merged(
        strap(f, [(0.0100, 1.5210), (0.0150, 1.4960), (0.0135, 1.4735)], [(0.0135, 1.5215), (0.0195, 1.4960), (0.0195, 1.4735)], 0.0020, 0.0034, bundles=2, many=(10, 18)),
        strap(f, [(0.0215, 1.5035), (0.0190, 1.4720)], [(0.0360, 1.5005), (0.0255, 1.4710)], 0.0021, 0.0044, bundles=4),
        strap(f, [(0.0235, 1.4930), (0.0245, 1.4650)], [(0.0325, 1.4925), (0.0295, 1.4640)], 0.0022, 0.0072, bundles=2, many=(10, 16)),
    )
    smile = merged(
        strap(f, [(0.0400, 1.4990), (0.0240, 1.4715)], [(0.0445, 1.4970), (0.0275, 1.4700)], 0.0022, 0.0042, bundles=2, many=(10, 18)),
        strap(f, [(0.0500, 1.4960), (0.0395, 1.4800), (0.0280, 1.4650)], [(0.0565, 1.4910), (0.0445, 1.4735), (0.0305, 1.4605)], 0.0031, 0.0040, bundles=3),
        strap(f, [(0.0580, 1.4660), (0.0440, 1.4640), (0.0310, 1.4620)], [(0.0560, 1.4520), (0.0440, 1.4555), (0.0315, 1.4580)], 0.0016, 0.0032, bundles=4),
    )
    cheek = strap(f, [(0.0520, 1.4830), (0.0400, 1.4760), (0.0290, 1.4660)], [(0.0500, 1.4480), (0.0400, 1.4500), (0.0290, 1.4570)], 0.0032, [0.019, 0.013, 0.0070], bundles=6, many=(25, 18))
    chin = merged(
        strap(f, [(0.0230, 1.4270), (0.0250, 1.4420), (0.0275, 1.4590)], [(0.0430, 1.4320), (0.0370, 1.4440), (0.0320, 1.4590)], 0.0024, 0.0030, bundles=4),
        strap(f, [(0.0115, 1.4260), (0.0050, 1.4490)], [(0.0290, 1.4280), (0.0200, 1.4500)], 0.0021, 0.0050, bundles=5),
        strap(f, [(0.0010, 1.4460), (0.0015, 1.4270)], [(0.0075, 1.4460), (0.0115, 1.4275)], 0.0034, 0.0072, bundles=2, many=(10, 14)),
    )
    shown = strap(f, [(0.0520, 1.4830), (0.0400, 1.4760), (0.0290, 1.4660)], [(0.0500, 1.4480), (0.0400, 1.4500), (0.0290, 1.4570)], 0.0032, 0.0045, bundles=6, many=(25, 18))
    brow, ear, head = scalp(b), ear_muscles(b), calm_head(b)
    half = [eye, frown, nose, lifters, smile, cheek, chin, ear]
    both = lambda m: merged(head, m, mirrored(m))  # noqa: E731
    front = brow.f[(brow.v[brow.f].mean(1)[:, 2] > 0.110)]
    used, back = np.unique(front, return_inverse=True)
    forehead = net(brow.v[used], back.reshape(-1, 3), brow.c[used], brow.n[used])
    m = "muscles"
    return {
        "face": ("Face muscles", "Muscles of facial expression", m, merged(head, mouth, forehead, *half, *map(mirrored, half)), "ours turn=24"),
        "scalp": ("Scalp muscle", "Occipitofrontalis", m, merged(head, brow), "ours hidden turn=60"),
        "eye_ring": ("Eye ring muscles", "Orbicularis oculi", m, both(eye), "ours hidden turn=20"),
        "mouth_ring": ("Mouth ring muscle", "Orbicularis oris", m, merged(head, mouth), "ours hidden turn=20"),
        "frown": ("Frown muscles", "Corrugator supercilii", m, both(frown), "ours hidden turn=20"),
        "nose_m": ("Nose muscles", "Nasalis, procerus", m, both(nose), "ours hidden turn=25"),
        "lifters": ("Upper lip muscles", "Levators of the upper lip", m, both(lifters), "ours hidden turn=25"),
        "smile": ("Smile muscles", "Zygomaticus major and minor, risorius", m, both(smile), "ours hidden turn=30"),
        "cheek_m": ("Cheek muscles", "Buccinator", m, both(shown), "ours hidden turn=40"),
        "chin": ("Chin and lower lip muscles", "Mentalis, depressors of the lip", m, both(chin), "ours hidden turn=20"),
        "ear_m": ("Ear muscles", "Auricular muscles", m, both(ear), "ours hidden turn=80"),
    }
