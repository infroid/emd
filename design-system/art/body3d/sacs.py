"""What was still missing between bones: the gliding sacs, the lips of the two deep sockets, and the bands at the back of the spine.

Drawn by us after the textbook, on the measured bones. Healthy sacs are almost flat. Ours are a little fuller, so that one sees them.
"""

import numpy as np
from bands import fan
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from joints import ball
from organs import Made, Man, merged
from scipy.ndimage import gaussian_filter, gaussian_filter1d
from shapes import cord, leaf, tint

SAC = tint("lining") * 0.55 + tint("canal") * 0.45
YELLOW = tint("ligament") * 0.45 + tint("fat") * 0.55


def sac(b: Man, words: str, at, out, up, wide: float, high: float, thick: float, drop: float = 0.012) -> Made:
    """A flat bag that lies on what it is asked to lie on. `at`: near its middle, `out`: away from the bone, `wide` and `high`: half its size,
    `drop`: how far down it may bend."""
    v, f = b.get(words)
    scene = EmbreeScene()
    TriangleMesh(scene, v[f].astype("f4"))
    out = np.array(out, float) / np.linalg.norm(out)
    up = np.array(up, float) - out * (np.array(up, float) @ out)
    up /= np.linalg.norm(up)
    side = np.cross(up, out)
    far = 0.060
    r, a = np.meshgrid(np.linspace(0.001, 1, 14), np.radians(np.arange(0, 360, 9)), indexing="ij")
    flat = np.array(at, float) + (r * np.cos(a) * wide)[..., None] * side + (r * np.sin(a) * high)[..., None] * up
    hit = scene.run((flat + out * far).reshape(-1, 3).astype("f4"), np.tile(-out, (r.size, 1)).astype("f4"), query="DISTANCE").reshape(r.shape)
    lies = np.where(hit < 2 * far, far - hit, np.nan)
    top = np.nanmax(lies)
    lies = np.where(np.isnan(lies) | (lies < top - drop), top - drop, lies)
    for _ in range(12):
        lies = np.maximum(lies, gaussian_filter(lies, (1.6, 2.2), mode=("nearest", "wrap")))
    lies = gaussian_filter(lies, (2.4, 3.0), mode=("nearest", "wrap"))
    full = thick * np.sqrt(np.clip(1 - r**2, 0, 1)) + 0.0002
    return leaf(flat + (lies + 0.0004 + full)[..., None] * out, flat + (lies + 0.0002)[..., None] * out, SAC, ring=True)


def gliding(b: Man) -> dict:
    get = lambda w: b.get(w)[0]  # noqa: E731
    arm, elbow, thigh, cap, shin, heel, hip = (get(f"^left {w}$") for w in ("humerus", "ulna", "femur", "patella", "tibia", "calcaneus", "hip bone"))
    x, y, z = np.eye(3)
    knob = arm[(arm[:, 1] > arm[:, 1].max() - 0.022)]
    knob = knob[knob[:, 0].argmax()]
    tip = elbow[elbow[:, 1] > elbow[:, 1].max() - 0.016]
    tip = tip[tip[:, 2].argmin()]
    bump = thigh[thigh[:, 1] > 0.760]
    bump = bump[bump[:, 0].argmax()]
    head, size = ball(thigh, [0.082, 0.812, 0.078], 0.022)
    seat = hip[(hip[:, 1] < 0.790) & (hip[:, 2] < 0.050)]
    seat = seat[seat[:, 1].argmin()]
    disc = (cap.min(0) + cap.max(0)) / 2
    knot = shin[(shin[:, 1] < shin[:, 1].max() - 0.022) & (shin[:, 1] > shin[:, 1].max() - 0.050)]
    knot = knot[knot[:, 2].argmax()]
    inner = shin[np.abs(shin[:, 1] - (shin[:, 1].max() - 0.045)) < 0.006]
    inner = inner[(inner[:, 2] - inner[:, 0]).argmax()]
    back = heel[heel[:, 2] < heel[:, 2].min() + 0.022]
    back = back[back[:, 1].argmax()]
    one = "^left "
    return {
        "sac_shoulder": ("Gliding sac of the shoulder", "Subacromial bursa", merged(sac(b, one + "(humerus|supraspinatus)$", knob + [-0.008, 0.004, 0], x * 0.75 + y, z, 0.019, 0.016, 0.0026, 0.024)), 20),
        "sac_elbow": ("Gliding sac of the elbow", "Olecranon bursa", merged(sac(b, one + "ulna$", tip + [0, -0.001, 0], -z + y * 0.25, y, 0.009, 0.013, 0.0030)), 140),
        "sac_hip": (
            "Gliding sacs of the hip",
            "Trochanteric, iliopsoas and ischial bursae",
            merged(
                sac(b, one + "femur$", bump + [0, -0.004, 0], x, y, 0.013, 0.022, 0.0030),
                sac(b, one + "(femur|hip bone)$", head + [-0.004, 0.006, size], z - x * 0.15, y, 0.013, 0.026, 0.0028),
                sac(b, one + "hip bone$", seat + [0, 0, 0.004], -y - z * 0.5, z, 0.013, 0.017, 0.0028),
            ),
            35,
        ),
        "sac_knee": (
            "Gliding sacs of the knee",
            "Bursae of the knee",
            merged(
                sac(b, one + "patella$", disc + [0, -0.002, 0], z, y, 0.016, 0.018, 0.0028),
                sac(b, one + "tibia$", knot + [0, -0.002, 0], z, y, 0.011, 0.012, 0.0026),
                sac(b, one + "femur$", [disc[0], cap[:, 1].max() + 0.026, disc[2] - 0.016], z, y, 0.019, 0.026, 0.0036),
                sac(b, one + "tibia$", inner, z - x * 0.9, y, 0.010, 0.014, 0.0024),
            ),
            20,
        ),
        "sac_heel": ("Gliding sac of the heel", "Retrocalcaneal bursa", merged(sac(b, one + "calcaneus$", back + [0, -0.002, -0.003], y * 0.55 - z, x, 0.007, 0.008, 0.0026)), 75),
    }  # fmt: skip


def dense(v: np.ndarray, f: np.ndarray, many: int = 60000, to=None) -> np.ndarray:
    """Points all over a net, close together. `to`: only those whose skin looks at this place."""
    a, u, w = v[f[:, 0]], v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]
    size = np.linalg.norm(np.cross(u, w), axis=1)
    rng = np.random.default_rng(7)
    k, r = rng.choice(len(f), many, p=size / size.sum()), rng.random((many, 2))
    r[r.sum(1) > 1] = 1 - r[r.sum(1) > 1]
    p = a[k] + r[:, :1] * u[k] + r[:, 1:] * w[k]
    if to is None:
        return p
    n, way = np.cross(u, w)[k] / size[k, None], to - p
    return p[(n * way).sum(1) > 0.70 * np.linalg.norm(way, axis=1)]


def lip(bone: np.ndarray, middle: np.ndarray, size: float, out, thick: float, deep: float = 9.0) -> Made:
    """A ring of gristle on the rim of a socket: in each direction round its axis the last piece of bone beside the round head.
    Where the rim has a gap, the ring goes straight on. `deep`: only bone that lies so far round the head, as the cosine of the angle."""
    out = np.array(out, float) / np.linalg.norm(out)
    u = np.cross(out, [0, 1.0, 0])
    u /= np.linalg.norm(u)
    w = np.cross(out, u)
    p = bone - middle
    near = (np.linalg.norm(p, axis=1) < size * 1.32) & (p @ out < deep * np.linalg.norm(p, axis=1))
    p = p[near]
    s, turn = p @ out, np.degrees(np.arctan2(p @ w, p @ u))
    rim, round_ = [], np.arange(0, 360, 8)
    for a in round_:
        mine = np.abs((turn - a + 180) % 360 - 180) < 9
        rim.append(p[mine][s[mine].argmax()] if mine.any() else np.full(3, np.nan))
    rim = np.array(rim)
    wide, high = np.hypot(rim @ u, rim @ w), rim @ out
    t = np.radians(round_)
    waves = np.stack([np.ones_like(t), np.cos(t), np.sin(t), np.cos(2 * t), np.sin(2 * t)], 1)
    good = ~np.isnan(high)
    for _ in range(6):
        plan = waves @ np.linalg.lstsq(waves[good], high[good], rcond=None)[0]
        good = ~np.isnan(high) & (high > plan - 0.0025)
    sizes = waves @ np.linalg.lstsq(waves[good], wide[good], rcond=None)[0]
    high, wide = (gaussian_filter1d(np.where(good, q, p), 1.2, mode="wrap") for q, p in ((high, plan), (wide, sizes)))
    rim = (wide * 0.985 * np.cos(t))[:, None] * u + (wide * 0.985 * np.sin(t))[:, None] * w + (high + thick * 0.4)[:, None] * out
    return cord(middle + np.concatenate([rim, rim[:1]]), thick, thick, "cartilage", 14, 90, 0.8)


def lips(b: Man) -> dict:
    get = lambda w: b.get(w)[0]  # noqa: E731
    arm, thigh = get("^left humerus$"), get("^left femur$")
    top = arm[arm[:, 1] > arm[:, 1].max() - 0.030]
    a, ra = ball(arm, [top[:, 0].mean() - 0.004, top[:, 1].min(), top[:, 2].mean()], 0.022)
    c, rc = ball(thigh, [0.082, 0.812, 0.078], 0.022)
    return {
        "lip_shoulder": ("Socket lip of the shoulder", "Glenoid labrum", lip(dense(*b.get("^left scapula$"), 200000, a), a, ra, [0.88, 0.23, 0.41], 0.0022, -0.68), 60),
        "lip_hip": ("Socket lip of the hip", "Acetabular labrum", lip(get("^left hip bone$"), c, rc, [0.80, -0.52, 0.30], 0.0026), 65),
    }


def spine_back(b: Man) -> Made:
    """One long cord over the tips, thin sheets between them, yellow bands between the arches, and the sheet at the back of the neck."""
    bones = [dense(*b.take([i])) for i in b.ids(r"^\w+ (thoracic|lumbar|cervical) vertebra$|^atlas$|^axis$")]
    bones.sort(key=lambda v: -v[:, 1].mean())
    at = [v[np.abs(v[:, 0]) < 0.0025] for v in bones]  # what lies in the middle
    arch = []
    for v, whole in zip(at, bones):
        gap = np.sort(v[:, 2])
        k = np.diff(gap).argmax()  # the canal of the cord: nothing lies in the middle there
        arch.append((v[v[:, 2] <= gap[k] + 1e-6], float(gap[k])))
    tips = [v[v[:, 2].argmin()] * [0, 1, 1] for v, _ in arch]
    out = []
    for i in range(6, len(bones) - 1):
        (one, near), (two, close) = arch[i], arch[i + 1]
        low = max(one[:, 2].min(), two[:, 2].min()) + 0.0003
        rows = np.linspace(min(near, close) - 0.002, low, 6)
        edge = lambda q, z, way: q[np.abs(q[:, 2] - z) < 0.004][:, 1].min() if way < 0 else q[np.abs(q[:, 2] - z) < 0.004][:, 1].max()  # noqa: E731
        try:
            a, c = [[0, edge(one, z, -1) + 0.0015, z] for z in rows], [[0, edge(two, z, 1) - 0.0015, z] for z in rows]
        except ValueError:
            continue
        sheet = [fan(a, c, [s, 0, 0], 0.0012) for s in (1, -1)]
        yellow = []
        for s in (1, -1):
            lamina = lambda v, x, z, way: (lambda q: q[(way * q[:, 1]).argmax()])(v[(np.abs(v[:, 0] - x) < 0.0015) & (np.abs(v[:, 2] - z + 0.002) < 0.005)])  # noqa: E731
            upper = [lamina(bones[i], s * x, near, -1) + [0, 0.0015, 0.0010] for x in (0.0015, 0.0035, 0.0055, 0.0075)]
            lower = [lamina(bones[i + 1], s * x, close, 1) + [0, -0.0015, 0.0010] for x in (0.0015, 0.0035, 0.0055, 0.0075)]
            lower = [q - [0, max(0.0, q[1] - p[1] + 0.002), 0] for p, q in zip(upper, lower)]
            band = fan(upper, lower, [0, 0, 1], 0.0014)
            band.c[:] = YELLOW
            yellow.append(band)
        out.append((sheet, yellow))
    long = cord([t + [0, 0, 0.0010] for t in tips[6:]], 0.0026, 0.0022, "ligament", 12, 140, 0.55)
    skull = b.get("^occipital bone$")[0]
    knob = skull[(np.abs(skull[:, 0]) < 0.006) & (skull[:, 1] < np.percentile(skull[:, 1], 60))]
    knob = knob[knob[:, 2].argmin()] * [0, 1, 1]
    neck = fan([knob, (knob + tips[6]) / 2 + [0, 0, 0.004], tips[6]], [tips[1] + [0, 0.004, 0.003], tips[2], tips[3], tips[4], tips[5], tips[6]], [1, 0, 0], 0.0012)
    return merged(long, neck, *(m for sheet, _ in out for m in sheet), *(m for _, yellow in out for m in yellow))


def sacs(b: Man) -> dict:
    how = "ours pair hidden 500"
    return {
        **{k: (plain, medical, "bones", m, f"{how} turn={turn}") for k, (plain, medical, m, turn) in (gliding(b) | lips(b)).items()},
        "spine_back": ("Back bands of the spine", "Supraspinous, interspinous, yellow and nuchal ligaments", "bones", spine_back(b), "ours hidden 1400 turn=130"),
    }


__all__ = ["sacs"]
