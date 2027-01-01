"""Joints, linings and the smallest vessels. No free model holds them (only the knee was measured), so we draw them round the measured bones and organs:
a joint is wrapped as tightly as its capsule lies, with the bands that hold it.
"""

import clay3d as clay
import numpy as np
from clay3d import ramp
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from inner import raw
from organs import Made, Man, merged, solid
from scipy.ndimage import distance_transform_edt, gaussian_filter
from shapes import blob, cord, leaf, line, lumps, tint
from things import noise


def ball(v: np.ndarray, near, reach: float) -> tuple[np.ndarray, float]:
    """Middle and size of the round head of a bone."""
    m, r = np.array(near, float), reach
    for _ in range(12):
        p = v[np.linalg.norm(v - m, axis=1) < r * 1.12]
        m, one = np.split(np.linalg.lstsq(np.c_[2 * p, np.ones(len(p))], (p**2).sum(1), rcond=None)[0], [3])
        r = float(np.sqrt(one[0] + m @ m))
    return m, r


def turning(path) -> tuple[np.ndarray, ...]:
    """The way through a joint, with its directions at 0 and at 90 degrees. For an arm or a wrist: 0 to the body, 90 to the back, 270 to the front."""
    p = line(path, 46)
    way = np.gradient(p, axis=0)
    way /= np.linalg.norm(way, axis=1, keepdims=True)
    u = np.cross(way, [0, 0, 1.0])
    u /= np.linalg.norm(u, axis=1, keepdims=True)
    return p, way, u, np.cross(way, u)


def wrap(b: Man, words: str, path, cap: float, bands=(), many: int = 9000) -> Made:
    """A sleeve round the bones along a way. `bands`: (degrees round the way, half their width), there it is thick and shines."""
    bones = b.get(words)
    p, way, u, w = turning(path)
    low, high, step = p.min(0) - cap - 0.02, p.max(0) + cap + 0.02, 0.0010
    x = clay.form(*bones, step, 0.0, 0.8, (low, tuple(np.ceil((high - low) / step).astype(int) + 1)), 0.002)
    a = np.radians(np.arange(0, 360, 5))
    d = np.cos(a)[None, :, None] * u[:, None] + np.sin(a)[None, :, None] * w[:, None]
    r = np.arange(0, cap, 0.0005)
    inside = x.at((p[:, None, None] + d[:, :, None] * r[:, None]).reshape(-1, 3)).reshape(len(p), len(a), len(r)) < 0.0002
    far = np.where(inside.any(2), r[len(r) - 1 - inside[:, :, ::-1].argmax(2)], 0.006)
    tight = far.copy()
    for _ in range(30):  # like a wet cloth: over the hollows it spans, on the bone it lies
        tight = np.maximum(far, gaussian_filter(tight, (1.6, 2.4), mode=("nearest", "wrap")))
    t = np.linspace(0, 1, len(p))[:, None]
    ends = ramp(0, 0.22, t) * ramp(0, 0.22, 1 - t)  # at both ends it holds on to the bone
    tight = np.where(tight - far < 0.012, far * (1 - ends) + tight * ends, tight)
    strong = np.zeros_like(tight)
    for at, half in bands:
        gap = np.abs((np.degrees(a) - at + 180) % 360 - 180)[None]
        strong = np.maximum(strong, 1 - ramp(half * 0.75, half, gap + 0 * t))
    strong *= ramp(0.0, 0.06, t) * ramp(0.0, 0.06, 1 - t)
    strand = 0.00022 * np.sin(np.degrees(a) * 0.9)[None] * strong
    out = np.maximum(gaussian_filter(tight, (0.8, 0.8), mode=("nearest", "wrap")), far - 0.0002) + 0.0008 + 0.0011 * strong + strand
    c = tint("lining") * 0.35 + tint("tendon") * 0.65
    c = c * (1 - strong[..., None]) + tint("ligament") * strong[..., None]
    sleeve = leaf(p[:, None] + d * out[..., None], p[:, None] + d * (out - 0.0014)[..., None], c.reshape(-1, 3), ring=True)
    return merged(sleeve, pale(bones, p.min(0)[1] - cap * 1.5, p.max(0)[1] + cap * 1.5, many))


def pale(bones, cut_low: float, cut_high: float, many: int) -> Made:
    """The bones that are not asked for, cut off below and above."""
    form = solid(bones, 0.0013, 0.0006, 0.8, 0.002)
    y = form.low[1] + np.arange(form.phi.shape[1]) * form.step
    form.phi[:] = np.maximum(form.phi, np.maximum(cut_low - y, y - cut_high)[None, :, None])
    m = Made.__new__(Made)
    m.v, m.f = clay.skin(form, many)
    m.n, m.c = form.normal(m.v), np.repeat(tint("resting")[None], len(m.v), 0)
    return m


def ankle(b: Man) -> Made:
    """A thin bag round the joint, before and behind the fork of the two shin bones, and the bands that go down from both ankle bumps: three outside, a fan inside."""
    from bands import fan, sleeve

    get = lambda w: b.get(w)[0]  # noqa: E731
    shin, thin, dome, heel, boat = get("^left tibia$"), get("^left fibula$"), get("^left talus$"), get("^left calcaneus$"), get("^navicular bone of left foot$")
    near = lambda q, *at: q[np.linalg.norm(q - np.array(at) / 1000, axis=1).argmin()]  # noqa: E731
    parts = sleeve(shin[shin[:, 1] < 0.030], dome, np.array([1.0, 0, 0]), 0.0100, 0.0008, axis=[0, -1.0, 0.12])[:1]
    band = lambda a, z, ra, rz, out=(0, 0, 0): cord([a, (a + z) / 2 + np.array(out) / 1000, z], ra, rz, "ligament", 14, 14, 0.36)  # noqa: E731
    parts += [
        band(near(thin, 98, -10, 74) + [0.0006, 0, 0], near(dome, 82, -12, 91) + [0.0012, 0.0008, 0.0008], 0.0046, 0.0058, (2.6, 0, 1.6)),  # to the front
        band(near(thin, 100, -20, 60) + [0.0006, 0, 0], near(heel, 97, -47, 52) + [0.0012, 0, 0], 0.0038, 0.0046, (3.0, 0, 0)),  # to the heel
        band(near(thin, 95, -16, 49) + [0, 0, -0.0008], near(dome, 72, -19, 49) + [0, 0.0006, -0.0014], 0.0040, 0.0044, (0, 0, -2.4)),  # to the back
        band(near(shin, 84, 11, 90) + [0, 0, 0.0026], near(thin, 96, 1, 76) + [0.0004, 0, 0.0020], 0.0050, 0.0044, (0, 0, 3.0)),  # these two hold the fork
        band(near(shin, 82, 10, 54) + [0, 0, -0.0012], near(thin, 94, 0, 49) + [0, 0, -0.0012], 0.0050, 0.0044, (0, 0, -1.8)),
        fan([near(shin, 53, 3, 93), near(shin, 54, -4, 88), near(shin, 57, -3, 76), near(shin, 60, 2, 66)], [near(boat, 60, -16, 106), near(boat, 58, -26, 98), near(heel, 54, -32, 78), near(dome, 54, -22, 58)], (-1, 0, 0), 0.0020, (-0.0050, 0, 0)),
    ]  # fmt: skip
    return merged(*parts, pale(b.get("^left (tibia|fibula|talus|calcaneus|cuboid bone)$|^navicular bone of left foot$|^left (medial|intermediate|lateral) cuneiform bone$"), -0.09, 0.085, 13000))


def wrapped(b: Man) -> dict:
    """The four joints with a wide bag: the bones, the way through, the reach, the bands (degrees round the way, half their width) after Gray's Anatomy."""
    hum, fem = b.get("^left humerus$")[0], b.get("^left femur$")[0]
    top = hum[hum[:, 1] > hum[:, 1].max() - 0.030]
    h, _ = ball(hum, [top[:, 0].mean() - 0.004, top[:, 1].min(), top[:, 2].mean()], 0.022)
    top = fem[(fem[:, 1] > 0.77) & (fem[:, 0] < 0.085)]
    f, _ = ball(fem, (top.min(0) + top.max(0)) / 2, 0.022)
    out, neck = np.array([0.80, -0.58, 0.02]), np.array([0.80, -0.58, -0.12])
    front = lambda y, words: np.append(np.mean(b.get(words)[0][np.abs(b.get(words)[0][:, 1] - y) < 0.006], axis=0)[[0, 2]], y)[[0, 2, 1]]  # noqa: E731
    hand = "^left (radius|ulna|scaphoid|lunate|capitate|hamate|trapezium|trapezoid|triquetral|pisiform)$|left .*metacarpal bone$"
    return {
        "Shoulder joint bands": ("^left (humerus|scapula|clavicle)$", [h - out * 0.026, h, h + out * 0.020], 0.031, {"front": (282, 36), "top": (205, 20)}),
        "Elbow joint bands": ("^left (humerus|radius|ulna)$", [front(y, "^left (humerus|radius|ulna)$") for y in (1.068, 1.045, 1.028, 1.008)], 0.040, {"inner": (0, 34), "outer": (180, 34)}),
        "Wrist joint bands": (hand, [front(y, hand) for y in (0.824, 0.810, 0.797, 0.784)], 0.036, {"palm": (270, 42), "back": (90, 36), "inner": (0, 14), "outer": (180, 14)}),
        "Hip joint bands": ("^left (femur|hip bone)$", [f - neck * 0.008, f + neck * 0.016, f + neck * 0.040], 0.033, {"front": (242, 34), "low": (312, 20), "back": (95, 32)}),
    }  # fmt: skip


def joints(b: Man) -> dict:
    how, layer = "ours pair hidden 900", "bones"
    form = {k: wrap(b, words, path, cap, bands.values()) for k, (words, path, cap, bands) in wrapped(b).items()}
    return {
        "shoulder_joint": ("Shoulder joint bands", "Capsule and ligaments of the shoulder joint", layer, form["Shoulder joint bands"], how + " turn=20"),
        "elbow_joint": ("Elbow joint bands", "Capsule and ligaments of the elbow joint", layer, form["Elbow joint bands"], how),
        "wrist_joint": ("Wrist joint bands", "Capsule and ligaments of the wrist", layer, form["Wrist joint bands"], how),
        "hip_joint": ("Hip joint bands", "Capsule and ligaments of the hip joint", layer, form["Hip joint bands"], how + " turn=25"),
        "ankle_joint": ("Ankle joint bands", "Capsule and ligaments of the ankle", layer, ankle(b), how + " turn=70"),
        "spine_band": ("Long band of the spine", "Anterior longitudinal ligament", layer, spine_band(b), "ours hidden 900 turn=25"),
    }


def spine_band(b: Man) -> Made:
    v, f = b.get("(thoracic|lumbar|cervical) vertebra$|intervertebral disk|^atlas$|^axis$|^sacrum$")
    s = EmbreeScene()
    TriangleMesh(s, v[f].astype("f4"))
    y, u = np.meshgrid(np.linspace(0.900, 1.470, 220), np.linspace(-1, 1, 17), indexing="ij")
    x = u * np.interp(y, [0.90, 1.0, 1.2, 1.40, 1.47], [0.015, 0.014, 0.010, 0.008, 0.005])
    p = np.stack([x, y, 0 * y + 0.4], -1)
    hit = s.run(p.reshape(-1, 3).astype("f4"), np.tile([0, 0, -1.0], (p.size // 3, 1)).astype("f4"), query="DISTANCE").reshape(y.shape)
    z = np.where(hit < 0.40, 0.4 - hit, np.nan)
    rows = np.nanmax(z, 1)
    z = np.where(np.isnan(z) | (z < rows[:, None] - 0.012), rows[:, None] - 0.006, z)
    soft = z.copy()
    for _ in range(10):
        soft = np.maximum(z, gaussian_filter(soft, (2.2, 1.2), mode="nearest"))
    edge = np.sqrt(np.clip(1 - np.abs(u) ** 3, 0, 1))
    outer = np.stack([x, y, soft + 0.0004 + 0.0016 * edge + 0.00025 * np.sin(u * 16)], -1)
    band = leaf(outer, outer - [0, 0, 0.0014], tint("ligament"))
    return merged(band, raw(v, f, "resting", 16000))


def linings(b: Man) -> dict:
    """Thin bags round heart, lungs and belly, open in front, with what lies in them pale."""
    z = np.load(b.work / "organs.npz")

    def made(*keys: str) -> tuple[np.ndarray, np.ndarray]:
        far = np.cumsum([0, *(len(z[f"{k}_v"]) for k in keys)])
        return np.concatenate([z[f"{k}_v"] for k in keys]).astype(float), np.concatenate([z[f"{k}_f"] + o for k, o in zip(keys, far)])

    return {
        "heart_sac": ("Heart sac", "Pericardium", "organs", bag(made("heart"), 0.0035, 0.0010, 0.010, lambda p, m: (p[:, 2] - m[2] - 0.004) * 0.8 + (p[:, 0] - m[0]) * 0.35), "ours hidden turn=-15"),
        "lung_lining": ("Lining of the lungs", "Pleura", "organs", bag(made("lungs"), 0.0040, 0.0012, 0.012, lambda p, m: p[:, 2] - m[2] - 0.030 + 0.18 * np.abs(p[:, 1] - m[1])), "ours hidden"),
        "belly_lining": ("Lining of the belly", "Peritoneum", "organs", bag(made("liver", "stomach", "small_bowel", "large_bowel", "spleen"), 0.0060, 0.0014, 0.030, lambda p, m: p[:, 2] - m[2] - 0.025 + 0.12 * np.abs(p[:, 1] - m[1])), "ours hidden"),
    }  # fmt: skip


def bag(what: tuple, away: float, thick: float, close: float, open_) -> Made:
    v, _ = what
    step = max(0.0012, float((np.prod(np.ptp(v, axis=0) + 0.05) / 5e6) ** (1 / 3)))
    low, high = v.min(0) - 0.022, v.max(0) + 0.022
    space = (low, tuple(np.ceil((high - low) / step).astype(int) + 1))
    x = clay.form(*what, step, 0.0, 1.0, space, close)
    way = (distance_transform_edt(x.phi > 0) - distance_transform_edt(x.phi <= 0)) * step
    soft = clay.Form(gaussian_filter(way, 0.004 / step), low, step)
    mid = (v.min(0) + v.max(0)) / 2

    def phi(p):
        rim = 0.004 * noise(p, 0.05, 2)
        return np.maximum(np.abs(soft.at(p) - away) - thick, open_(p, mid) + rim)

    skin_ = blob(phi, lambda p: np.where((soft.at(p) > away)[:, None], tint("lining"), tint("tendon")), low + step, high - step, step, 20000, False, 0.6)
    pale = clay.form(*what, step, 0.0, 1.0, space, 0.002)
    m = Made.__new__(Made)
    m.v, m.f = clay.skin(pale, 12000)
    m.n, m.c = pale.normal(m.v), np.repeat(tint("resting")[None], len(m.v), 0)
    return merged(skin_, m)


def capillaries(b: Man) -> dict:
    """Where an artery ends and a vein begins: a net so fine that blood cells pass one by one. Two hundred times as large as life."""
    r = np.random.default_rng(8)
    n, m = 9, 5
    q = np.stack(np.meshgrid(np.linspace(-1, 1, n), np.linspace(-1, 1, m), indexing="ij"), -1) * [0.012, 0.0075]
    q += r.normal(size=q.shape) * 0.0007
    p = np.concatenate([q, (0.0022 * np.sin(q[..., :1] * 420) + r.normal(size=(n, m, 1)) * 0.0011)], -1)
    red = 1 - ramp(-0.55, 0.55, np.linspace(-1, 1, n))
    tone = lambda i: tint("artery") * red[int(i)] + tint("vein") * (1 - red[int(i)])  # noqa: E731
    parts = []

    def tube(points, ra, rz, i, j):
        c = cord(points, ra, rz, "artery", 9, 12)
        k = np.clip((c.v[:, 0] - points[0][0]) / (points[-1][0] - points[0][0] + 1e-9), 0, 1)[:, None] if abs(points[-1][0] - points[0][0]) > 1e-4 else 0 * c.v[:, :1]
        c.c = tone(i) * (1 - k) + tone(j) * k
        parts.append(c)

    for i in range(n):
        for j in range(m):
            for di, dj in ((1, 0), (0, 1), (1, 1)):
                if i + di < n and j + dj < m and r.random() < (0.92 if di and not dj else 0.45):
                    a, z = p[i, j], p[i + di, j + dj]
                    tube([a, (a + z) / 2 + r.normal(size=3) * 0.0006, z], 0.00052, 0.00052, i, i + di)
    for end, colour, s in ((0, "artery", -1), (n - 1, "vein", 1)):
        stem = np.array([s * 0.0250, 0.0015 * s, 0])
        fork = np.array([s * 0.0175, 0, 0])
        parts.append(lumps([(stem, fork, 0.0027, 0.0022, colour)], 0.001, 0.0003, 900))
        for j in range(m):
            parts.append(cord([fork, fork * 0.6 + p[end, j] * 0.4 + [0, 0.25 * p[end, j][1], 0], p[end, j]], 0.0014, 0.0006, colour, 10))
    net_ = merged(*parts)
    pad = b.get("^distal phalanx of left index finger$")[0]
    net_.v = net_.v * 0.7 + (pad.min(0) + pad.max(0)) / 2
    return {"capillaries": ("Smallest blood vessels", "Capillaries", "vessels", net_, "ours hidden 1200")}


__all__ = ["capillaries", "joints", "linings"]
