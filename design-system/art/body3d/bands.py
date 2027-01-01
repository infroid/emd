"""What holds the smaller joints: fingers, toes, jaw, collarbone, pelvis, and the band under the sole. Drawn by us after the textbook, on the measured bones."""

import clay3d as clay
import numpy as np
from organs import Made, Man, merged, simple
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree
from shapes import cord, leaf, net, ramp, spline, tint

LINING = tint("lining") * 0.35 + tint("tendon") * 0.65


def pale(b: Man, words: str, many: int, step: float = 0.0009) -> Made:
    return simple(b.get(words), "resting", many, step, 0.0003, 0.8, 0.002)


def meet(a: np.ndarray, z: np.ndarray) -> np.ndarray:
    """The middle of the gap between two bones."""
    near, at = cKDTree(z).query(a)
    k = near < near.min() + 0.0015
    return (a[k].mean(0) + z[at[k]].mean(0)) / 2


def sleeve(a: np.ndarray, z: np.ndarray, side: np.ndarray, long: float, thick: float = 0.0009, wide: tuple = (0, 360), axis=None) -> list[Made]:
    """The capsule of a small joint between two bones and the two bands at its sides."""
    c = meet(a, z)
    way = (z.mean(0) - a.mean(0)) if axis is None else np.array(axis, float)
    way /= np.linalg.norm(way)
    side = side - way * (side @ way)
    side /= np.linalg.norm(side)
    up = np.cross(way, side)
    bones = np.concatenate([a, z]) - c
    t = np.linspace(-1, 1, 11)
    turn = np.radians(np.linspace(wide[0], wide[1], 40, endpoint=wide[1] - wide[0] < 360))
    d = np.cos(turn)[:, None] * side + np.sin(turn)[:, None] * up
    far = np.zeros((len(t), len(turn)))
    for i, s in enumerate(t * long):
        q = bones[np.abs(bones @ way - s) < max(long * 0.18, 0.0012)]
        far[i] = (q @ d.T).max(0) if len(q) else np.nan
    far = np.where(np.isnan(far), np.nanmedian(far), far)
    bone = far
    round_ = ("nearest", "wrap") if wide[1] - wide[0] >= 360 else "nearest"
    for _ in range(4):
        far = np.maximum(far, gaussian_filter(far, (1.5, 2.0), mode=round_))
    ends = (ramp(0, 0.6, 1 - np.abs(t)))[:, None]  # at both ends it goes over into the skin of the bone
    far = gaussian_filter(bone * (1 - ends) + far * ends, (0.7, 1.0), mode=round_) + 0.0002 * ends - 0.0003 * (1 - ends)
    p = c + t[:, None, None] * long * way + far[..., None] * d
    out = [leaf(p + d * thick * (0.35 + 0.65 * ends[..., None]), p, LINING, ring=wide[1] - wide[0] >= 360)]
    for s in (1, -1):
        k = int(np.abs(np.cos(turn) - s).argmin())
        if wide[1] - wide[0] < 360 and abs(np.cos(turn[k]) - s) > 0.1:
            continue
        slant = [p[i, k] + d[k] * thick * 0.6 + up * long * 0.12 * x for i, x in ((0, 1), (3, 0.6), (7, -0.6), (10, -1.2))]
        out.append(cord(slant, long * 0.20, long * 0.26, "ligament", 10, 12, 0.5))
    return out


def fingers(b: Man) -> dict:
    out, side = [], b.get("^left fifth metacarpal bone$")[0].mean(0) - b.get("^left second metacarpal bone$")[0].mean(0)
    names = {"index finger": "second", "middle finger": "third", "ring finger": "fourth", "little finger": "fifth"}
    for f, palm in names.items():
        row = [b.get(w)[0] for w in (f"^left {palm} metacarpal bone$", f"^proximal phalanx of left {f}$", f"^middle phalanx of left {f}$", f"^distal phalanx of left {f}$")]
        for a, z, long in zip(row[:-1], row[1:], (0.0085, 0.0065, 0.0048)):
            out += sleeve(a, z, side, long)
    thumb = [b.get(w)[0] for w in ("^left trapezium$", "^left first metacarpal bone$", "^proximal phalanx of left thumb$", "^distal phalanx of left thumb$")]
    across = np.cross(thumb[2].mean(0) - thumb[1].mean(0), side)
    for a, z, long in zip(thumb[:-1], thumb[1:], (0.0070, 0.0080, 0.0062)):
        out += sleeve(a, z, across, long, axis=thumb[2].mean(0) - thumb[1].mean(0) if long == 0.0070 else None)
    bones = pale(b, "phalanx of left (index|middle|ring|little) finger$|phalanx of left thumb$|^left (first|second|third|fourth|fifth) metacarpal bone$|^left (trapezium|trapezoid|capitate|hamate)$", 16000)
    return {"finger_joints": ("Finger joint bands", "Capsules and ligaments of the finger joints", "bones", merged(*out, bones), "ours pair hidden 1400 turn=8")}


def toes(b: Man) -> dict:
    out, side = [], b.get("^left fifth metatarsal bone$")[0].mean(0) - b.get("^left second metatarsal bone$")[0].mean(0)
    for f, foot in {"big toe": "first", "second toe": "second", "third toe": "third", "fourth toe": "fourth", "little toe": "fifth"}.items():
        row = [b.get(f"^left {foot} metatarsal bone$")[0], *(b.get(f"^{k} phalanx of left {f}$")[0] for k in (("proximal", "distal") if f == "big toe" else ("proximal", "middle", "distal")))]
        for a, z, long in zip(row[:-1], row[1:], (0.0100, 0.0070) if f == "big toe" else (0.0070, 0.0042, 0.0034)):
            out += sleeve(a, z, side, long)
    bones = pale(b, "phalanx of left (big|second|third|fourth|little) toe$|^left (first|second|third|fourth|fifth) metatarsal bone$|left .*cuneiform bone$|^left cuboid bone$", 14000)
    return {"toe_joints": ("Toe joint bands", "Capsules and ligaments of the toe joints", "bones", merged(*out, bones), "ours pair hidden 1200 turn=20 tilt=50")}


def jaw(b: Man) -> dict:
    """The jaw hangs in a small bag before the ear. The bag is open in front, so that one sees the cushion in it."""
    m, skull = b.get("^mandible$")[0], b.get("^left temporal bone$")
    head = m[(m[:, 0] > 0.036) & (m[:, 1] > m[:, 1].max() - 0.007) & (m[:, 2] < 0.105)]
    c, top = head.mean(0), head[:, 1].max()
    u, w = np.meshgrid(np.linspace(-1, 1, 15), np.linspace(-1, 1, 17), indexing="ij")  # the cushion: a cap on the head of the jaw, thin in its middle
    half = np.ptp(head, axis=0) / 2 + 0.0012
    r = np.clip(np.hypot(u, w), 1e-6, None)
    k = np.maximum(np.abs(u), np.abs(w)) / r
    u, w = u * k, w * k
    r2 = u**2 + w**2
    q = np.stack([c[0] + u * half[0], top + 0.0004 - 0.0052 * r2**1.4, c[2] + w * half[2]], -1)
    cushion = leaf(q + np.stack([0 * u, 0.0009 + 0.0014 * r2, 0 * u], -1), q, tint("cartilage"))
    neck = m[(m[:, 0] > 0.036) & (m[:, 1] < m[:, 1].max() - 0.010) & (m[:, 1] > m[:, 1].max() - 0.020) & (m[:, 2] < 0.110)]
    n, t = np.linspace(20, 250, 34), np.linspace(0, 1, 14)
    a, s = np.meshgrid(np.radians(n), t, indexing="ij")
    size = lambda x, z: np.stack([x * np.cos(a), 0 * a, -z * np.sin(a)], -1)  # noqa: E731
    up, down = np.array([c[0], top + 0.0030, c[2]]), np.array([neck[:, 0].mean(), top - 0.0150, neck[:, 2].mean()])
    bow = np.sin(np.pi * s)[..., None]
    bag = (up + size(half[0] + 0.0014, half[2] + 0.0022)) * (1 - s[..., None]) + (down + size(np.ptp(neck[:, 0]) / 2 + 0.0004, np.ptp(neck[:, 2]) / 2 + 0.0004)) * s[..., None] + size(0.0008, 0.0010) * bow
    way = size(1, 1)
    parts = [cushion, leaf(bag + way * 0.0007, bag, LINING)]
    arch = skull[0][(skull[0][:, 0] > c[0] + 0.006) & (np.abs(skull[0][:, 2] - c[2] - 0.010) < 0.004) & (np.abs(skull[0][:, 1] - top) < 0.012)]
    knob = arch[arch[:, 1].argmin()] if len(arch) else up + [0.012, 0.004, 0.010]
    parts.append(cord([knob + [0.0006, 0.0010, 0], (knob + down) / 2 + [0.0052, 0, 0.0010], down + [0.0052, -0.0020, -0.0010]], 0.0030, 0.0022, "ligament", 14, 20, 0.45))
    step = 0.0007
    low = np.array([0.012, 1.462, 0.062])
    x = clay.form(*b.get("^mandible$|^left temporal bone$|^left zygomatic bone$"), step, 0.0, 0.8, (low, tuple(int(q / step) for q in (0.066, 0.062, 0.072))), 0.0015)
    v, f = clay.skin(x, 14000)
    bones = net(v, f, tint("resting"), x.normal(v))
    return {"jaw_joint": ("Jaw joint", "Temporomandibular joint", "bones", merged(*parts, bones), "ours pair hidden 700 turn=62 tilt=4")}


def collarbone(b: Man) -> dict:
    c, s, hand, rib = (b.get(w)[0] for w in ("^left clavicle$", "^left scapula$", "manubrium", "^left first rib$"))
    beak = s[s[:, 2].argmax()]
    roof = s[(s[:, 1] > s[:, 1].max() - 0.030) & (s[:, 0] > 0.13)]
    tip = roof[cKDTree(beak[None]).query(roof)[0].argsort()[:20]].mean(0)
    under = lambda x: (lambda q: q[q[:, 1].argmin()])(c[np.abs(c[:, 0] - x) < 0.003])  # noqa: E731
    root = beak * 0.45 + s[(np.abs(s[:, 0] - beak[0] + 0.012) < 0.004) & (s[:, 2] > beak[2] - 0.030)].mean(0) * 0.55
    end, first = c[c[:, 0].argmax()], c[c[:, 0].argmin()]
    lateral, medial = c[c[:, 0] > end[0] - 0.03], c[c[:, 0] < first[0] + 0.03]
    front = rib[rib[:, 2] > rib[:, 2].max() - 0.014]
    roof = roof[np.linalg.norm(roof - end, axis=1) < 0.022]
    parts = [
        *sleeve(lateral, roof, np.array([0, 0, 1.0]), 0.0075), *sleeve(hand[hand[:, 0] > 0.004], medial, np.array([0, 0, 1.0]), 0.0095, 0.0012, axis=[1, 0.25, -0.1]),
        cord([root + [0.004, 0.001, 0.006], under(end[0] - 0.022)], 0.0034, 0.0042, "ligament", 12, 12, 0.5), cord([root + [-0.002, 0.001, -0.002], under(end[0] - 0.036)], 0.0028, 0.0052, "ligament", 12, 12, 0.5),
        cord([beak + [0.001, 0.003, -0.004], (beak + tip) / 2 + [0, 0.003, 0], tip], 0.0062, 0.0036, "ligament", 14, 18, 0.35),
        cord([front[front[:, 1].argmax()], under(first[0] + 0.024)], 0.0050, 0.0050, "ligament", 12, 10, 0.5),
    ]  # fmt: skip
    return {"collar_joints": ("Collarbone joint bands", "Ligaments of the clavicle", "bones", merged(*parts, pale(b, "^left (clavicle|scapula|first rib)$|manubrium", 14000, 0.0011)), "ours pair hidden 900 turn=-10 tilt=12")}


def fan(a, z, out, thick: float, bow=(0, 0, 0), waist: float = 0.0) -> Made:
    """A flat band from a line on one bone to a line on the other."""
    u, t = np.meshgrid(np.linspace(0, 1, 15), np.linspace(0, 1, 16), indexing="ij")
    near, far = (np.stack([np.interp(u, np.linspace(0, 1, len(q)), np.array(q)[:, k]) for k in range(3)], -1) for q in (a, z))
    p = near * (1 - t[..., None]) + far * t[..., None] + np.sin(np.pi * t)[..., None] * np.array(bow)
    p += (p.mean(0, keepdims=True) - p) * waist * np.sin(np.pi * t)[..., None]
    h = thick * np.sqrt(np.clip(1 - np.abs(2 * u - 1) ** 4, 0.05, 1)) + 0.0002 * np.sin(u * 42)
    way = np.array(out, float) / np.linalg.norm(out)
    return leaf(p + h[..., None] * way, p - 0.0004 * way, tint("ligament"))


def pelvis(b: Man) -> dict:
    hip, sac, five = b.get("^left hip bone$")[0], b.get("^sacrum$")[0], b.get("^fifth lumbar vertebra$")[0]
    edge = lambda y: (lambda q: q[q[:, 0].argmax()])(sac[np.abs(sac[:, 1] - y) < 0.004])  # noqa: E731
    seat = hip[(hip[:, 1] < 0.775) & (hip[:, 2] < 0.050)]
    seat = seat[seat[:, 0].argsort()[: len(seat) // 3]].mean(0)
    spine = np.array([0.046, 0.818, 0.036])
    wing = five[five[:, 0].argmax()]
    crest = hip[np.linalg.norm(hip - wing - [0.030, 0.006, -0.012], axis=1).argmin()]
    band = lambda a, z, ra, rz, bow=(0, 0, 0): cord([a, (np.array(a) + z) / 2 + bow, z], ra, rz, "ligament", 14, 16, 0.32)  # noqa: E731

    row = lambda ys, more=(0, 0, 0): [edge(y) + more for y in ys]  # noqa: E731
    one = [
        fan([spine + [0, -0.002, 0], spine + [0.001, 0.004, 0.001]], row((0.803, 0.812, 0.824, 0.832), (-0.003, 0, 0.002)), (0, 0.2, -1), 0.0022),
        fan([seat + [0.004, -0.003, 0], seat + [-0.004, 0.006, -0.002]], row((0.806, 0.822, 0.840, 0.858, 0.872), (-0.002, 0, -0.004)), (-0.3, 0, -1), 0.0030, (0.004, 0, -0.005), 0.45),
        band(wing, crest, 0.0034, 0.0060), band(wing + [-0.004, -0.004, 0], hip[np.linalg.norm(hip - wing - [0.016, -0.018, 0.002], axis=1).argmin()], 0.0028, 0.0050),
    ]  # fmt: skip
    near, at = cKDTree(hip).query(sac)
    for face, step in ((1, 0.0012), (-1, -0.0018)):  # a sheet over the joint, in front and behind
        a, z = [], []
        for y in np.linspace(0.866, 0.922, 8):
            k = np.where((np.abs(sac[:, 1] - y) < 0.005) & (near < 0.007) & (sac[:, 0] > 0))[0]
            if len(k):
                i = k[(sac[k, 2] * face).argmax()]
                a.append(sac[i] + [-0.009, 0, step]), z.append(hip[at[i]] + [0.010, 0.002, step + (0.004 if face > 0 else -0.004)])
        a, z = gaussian_filter(np.array(a), (1.0, 0)), gaussian_filter(np.array(z), (1.0, 0))
        one.append(fan(a, z, (0, 0, face), 0.0016, (0, 0, 0.0015 * face)))
    front = hip[hip[:, 0] < 0.0065]
    y, z = np.meshgrid(np.linspace(front[:, 1].min(), front[:, 1].max(), 14), np.linspace(front[:, 2].min(), front[:, 2].max(), 9), indexing="ij")
    disk = cord([[0, front[:, 1].min() + 0.003, np.median(front[:, 2]) - 0.004], front.mean(0) * [0, 1, 1], [0, front[:, 1].max() - 0.002, np.median(front[:, 2]) + 0.006]], 0.0085, 0.0085, "cartilage", 18, 18, 0.62)
    from drawn import mirrored

    return {"pelvis_joints": ("Pelvis joint bands", "Pubic symphysis and sacroiliac ligaments", "bones", merged(*one, *(mirrored(m) for m in one), disk, pale(b, "hip bone$|^sacrum$|^fifth lumbar vertebra$", 20000, 0.0015)), "ours hidden 1400 turn=152 tilt=6")}


def sole(b: Man) -> dict:
    """The tight band that keeps the arch of the foot: from the heel it opens into five slips, one for each toe."""
    heel, side = b.get("^left calcaneus$")[0], b.get("^left fifth metatarsal bone$")[0].mean(0) - b.get("^left first metatarsal bone$")[0].mean(0)
    side = side * [1, 0, 1] / np.linalg.norm(side * [1, 0, 1])
    foot = heel[(heel[:, 1] < heel[:, 1].min() + 0.006)]
    start = foot.mean(0) * [1, 0, 1] + [0, heel[:, 1].min() - 0.0002, 0] + [-0.002, 0, 0.004]
    parts = []
    before = np.zeros((0, 3))
    for k, (toe, bone) in enumerate((("big toe", "first"), ("second toe", "second"), ("third toe", "third"), ("fourth toe", "fourth"), ("little toe", "fifth"))):
        ball, root = b.get(f"^left {bone} metatarsal bone$")[0], b.get(f"^proximal phalanx of left {toe}$")[0]
        ball = ball[ball[:, 2] > np.percentile(ball[:, 2], 80)]
        end = root[root[:, 2] < np.percentile(root[:, 2], 25)]
        end = end.mean(0) * [1, 0, 1] + [0, end[:, 1].min() - 0.0008, 0]
        under = ball.mean(0) * [1, 0, 1] + [0, ball[:, 1].min() - 0.0022, 0]
        a = start + side * (k - 2) * 0.0036
        mid = a * 0.45 + under * 0.55 + [0, 0.0035, 0]
        t = np.linspace(0, 1, 40)
        way = spline([a, a * 0.75 + mid * 0.25 + [0, 0.0008, 0], mid, under, end], t)
        wide = np.interp(t, [0, 0.3, 0.6, 0.8, 1.0], [0.0021, 0.0040, 0.0060, 0.0046, 0.0036]) * (1.15 if k == 0 else 1.0)
        thick = np.interp(t, [0, 0.25, 0.7, 1.0], [0.0034, 0.0024, 0.0013, 0.0009])
        u = np.linspace(-1, 1, 13)
        p = way[:, None] + (u[None] * wide[:, None])[..., None] * side
        lift = (thick[:, None] * np.sqrt(np.clip(1 - np.abs(u[None]) ** 3, 0.02, 1)) + 0.00018 * np.cos(u * 20)[None])[..., None] * np.array([0, 1.0, 0])
        c = tint("tendon")[None] * (1 - ramp(0.75, 1.0, t))[:, None] + tint("ligament")[None] * ramp(0.75, 1.0, t)[:, None]
        parts.append(leaf(p - lift * 0.5, p + lift * 0.5, np.repeat(c, len(u), 0)))
        if k:  # threads across, before the toes
            for s in (0.70, 0.76, 0.82):
                i = int(s * 39)
                parts.append(cord([before[i], (before[i] + way[i]) / 2 - [0, 0.0006, 0], way[i]], 0.0011, 0.0011, "tendon", 8, 8, 0.5))
        before = way
    bones = pale(b, "^left (calcaneus|talus|navicular bone|cuboid bone)$|left .*cuneiform bone$|^left (first|second|third|fourth|fifth) metatarsal bone$|phalanx of left (big|second|third|fourth|little) toe$|^sesamoid bone of left foot$", 16000)
    return {"sole_band": ("Sole band", "Plantar aponeurosis", "muscles", merged(*parts, bones), "ours pair hidden 700 turn=25 tilt=-62")}


BANDS = (fingers, toes, jaw, collarbone, pelvis, sole)
