"""The outer sex organs. The app never shows them on the figure, only on a page of their own, for whoever searches for them by name ("quiet").

His are measured. Hers are drawn by us after the textbook, with the mean sizes of two studies: Lloyd and others, BJOG 2005, doi 10.1111/j.1471-0528.2004.00517.x,
and Kreklau and others, BJOG 2018, doi 10.1111/1471-0528.15387. Plain clay, no skin tones, no hair, no pose.
"""

import clay3d as clay
import numpy as np
from clay3d import ramp
from joints import bag
from organs import Made, Man, her_pelvis, merged, simple
from shapes import blob, lumps, melt, net, rod, spline, tint


def beside_box(b: Man, words: str, low, size, many: int = 9000, step: float = 0.0011) -> Made:
    """The bones within a box, pale, closed where the box cuts them."""
    x = clay.form(*b.get(words), step, 0.0, 0.8, (np.array(low, float), tuple(int(s / step) for s in size)), 0.002)
    v, f = clay.skin(x, many, 0.0, True)
    return net(v, f, tint("resting"), x.normal(v))


def his(b: Man) -> dict:
    fine = lambda words, colour, many, step=0.0006, pad=0.0003, soft=1.0: simple(b.get(words), colour, many, step, pad, soft, 0.002, islands=True)  # noqa: E731
    m = merged(
        fine("corpus cavernosum of penis", "womb", 9000), fine("corpus spongiosum of penis", "lobe", 5000), fine("glans penis", "gum", 5000), fine("dorsal artery of penis", "artery", 4000, 0.0004, 0.0002, 0.6),
        fine("dorsal vein of penis", "vein", 5000, 0.0004, 0.0002, 0.6), beside_box(b, "hip bone$", (-0.046, 0.744, 0.060), (0.092, 0.066, 0.084)),
    )  # fmt: skip
    pair = b.get("(testis|epididymis)$")
    return {
        "his_outer": ("Penis", "Penis", "organs", m, "his hidden quiet 900 turn=52 tilt=4"),
        "his_bag": ("Scrotum", "Scrotum", "organs", bag(pair, 0.0042, 0.0014, 0.030, lambda p, m: p[:, 2] - m[2] - 0.001 + 0.10 * np.abs(p[:, 1] - m[1])), "ours his hidden quiet 700 turn=0 tilt=8"),
    }


def hers(b: Man) -> dict:
    va = her_pelvis(b)(b.atlas("f", "VH_F_vagina$")[0])
    low = va[va[:, 1] < np.percentile(va[:, 1], 12)]
    gate = low.mean(0) * [0, 1, 1]
    out = gate - va[va[:, 1] > np.percentile(va[:, 1], 88)].mean(0) * [0, 1, 1]
    out /= np.linalg.norm(out)  # away from the body
    front = np.cross([1.0, 0, 0], out)
    front *= np.sign(front[2])
    print("    hers: gate mm", np.round(1000 * gate), "out", np.round(out, 2), "front", np.round(front, 2))
    at = lambda x, s, h: gate + np.array([x, 0, 0]) / 1000 + front * s / 1000 + out * h / 1000  # noqa: E731  millimetres to her left, to the front, outwards

    def local(p: np.ndarray) -> np.ndarray:
        q = p - gate
        return np.stack([q[:, 0], q @ front, q @ out], 1) * 1000

    bent = lambda way, n: list(spline(np.array(way, float), np.linspace(0, 1, n)))  # noqa: E731
    outer = [bent([(7 * s, -43, -2), (18 * s, -31, 0), (22.5 * s, -8, 2), (20 * s, 18, 3), (8 * s, 43, 1.5)], 11) for s in (1, -1)]
    inner = [bent([(4.0 * s, -20, -1), (7.0 * s, -8, 4.0), (6.6 * s, 6, 5.5), (4.4 * s, 18, 5.0), (1.4 * s, 28.5, 3.8)], 13) for s in (1, -1)]

    def folds(q: np.ndarray, ways: list, thick: list) -> np.ndarray:
        d = np.full(len(q), 99.0)
        for way in ways:
            size = np.interp(np.linspace(0, 1, len(way)), np.linspace(0, 1, len(thick)), thick)
            for a, z, ra, rz in zip(way[:-1], way[1:], size[:-1], size[1:]):
                d = np.minimum(d, rod(q, a, z, ra, rz))
        return d

    def parts(q: np.ndarray) -> list[np.ndarray]:
        floor = np.maximum(np.maximum(q[:, 2] + 2.5, -8.0 - q[:, 2]), (np.hypot(q[:, 0] / 36, (q[:, 1] - 3) / 52) - 1) * 30)
        big = folds(q, outer, [5.0, 8.5, 9.5, 9.5, 7.5])
        leaf_ = np.minimum(folds(q, inner, [1.2, 1.6, 1.7, 1.6, 1.6]), folds(q - [0, 0, -4.0], inner, [1.6, 2.0, 2.1, 2.0, 1.8]))
        knob = np.linalg.norm((q - [0, 25.0, 3.6]) / [1.0, 1.15, 1.0], axis=1) - 2.9
        hood = np.maximum(rod(q, (0, 28.0, 2.6), (0, 39.0, 1.0), 4.2, 4.0), -(np.linalg.norm(q - [0, 24.5, 4.6], axis=1) - 3.9))
        return [floor, big, leaf_, knob, hood]

    def phi(p: np.ndarray) -> np.ndarray:
        q = local(p)
        floor, big, leaf_, knob, hood = parts(q)
        d = melt(melt(melt(melt(floor, big, 6.0), leaf_, 1.4), hood, 2.0), knob, 0.4)
        d = np.maximum(d, np.minimum(-(np.hypot(q[:, 0] / 0.85, q[:, 1] + 9.5) - 6.2 + 0.35 * -(q[:, 2] + 2)), q[:, 2] + 6.2))  # the way in
        d = np.maximum(d, np.minimum(-(np.hypot(q[:, 0], (q[:, 1] - 5.0) / 1.3) - 1.5), q[:, 2] + 5.5))  # the urine outlet
        return np.maximum(d, -7.5 - q[:, 2]) / 1000

    def paint(p: np.ndarray) -> np.ndarray:
        q = local(p)
        floor, big, leaf_, knob, hood = parts(q)
        c = np.repeat(tint("lining")[None], len(q), 0)
        far = ramp(0.6, -0.2, big)[:, None]
        rim = np.maximum(far, ramp(24, 30, np.hypot(q[:, 0], q[:, 1] * 0.6))[:, None])
        c = c * (1 - rim) + tint("brain") * rim
        for d, name in ((np.minimum(leaf_, hood), "gum"), (knob, "cervix")):
            w = ramp(0.5, -0.1, d)[:, None]
            c = c * (1 - w) + tint(name) * w
        return c

    ends = np.stack([at(x, s, h) for x in (-38, 38) for s in (-52, 58) for h in (-9, 16)])
    plate = blob(phi, paint, ends.min(0), ends.max(0), 0.0006, 26000, soft=0.7)

    crus = b.get("corpus cavernosum of penis")[0]
    crus = crus[(crus[:, 0] > 0.004) & (crus[:, 2] < 0.108)]
    path = np.array([crus[np.abs(crus[:, 2] - z) < 0.006].mean(0) for z in (0.074, 0.084, 0.094, 0.104)])
    knee = np.array([0, path[-1][1] + 0.003, path[-1][2] + 0.014])
    tip = knee + np.array([0, -0.0205, 0.0040])
    inside = [(knee, tip, 0.0036, 0.0028, "womb"), (tip, tip + [0, -0.0035, -0.0003], 0.0032, 0.0032, "gum")]
    for s in (1, -1):
        way = [q * [s, 1, 1] for q in path[::-1]]
        inside += [(knee, way[0], 0.0036, 0.0036, "womb")] + [(a, z, ra, rz, "womb") for a, z, ra, rz in zip(way[:-1], way[1:], (0.0036, 0.0036, 0.0030), (0.0036, 0.0030, 0.0016))]
    root = lumps(inside, 0.0020, 0.0005, 9000)
    bulbs = [lumps([(tip * 0.3 + knee * 0.7 + [0.004 * s, -0.004, -0.004], gate + [0.0115 * s, 0.010, 0.012], 0.0032, 0.0058, "vein"), (gate + [0.0115 * s, 0.010, 0.012], gate + [0.0140 * s, 0.008, -0.006], 0.0052, 0.0044, "vein")], 0.0025, 0.0005, 3500) for s in (1, -1)]
    tube = simple((va, b.atlas("f", "VH_F_vagina$")[1]), "resting", 3000, 0.0010, 0.0006, 1.2, 0.003)
    return {
        "her_outer": ("Vulva", "Vulva", "organs", plate, f"ours her hidden quiet 900 turn=0 tilt={-np.degrees(np.arcsin(-out[1])):.0f}"),
        "her_root": ("Clitoris", "Clitoris", "organs", merged(root, *bulbs, tube, beside_box(b, "hip bone$", (-0.050, 0.744, 0.050), (0.100, 0.066, 0.094))), "ours her hidden quiet 700 turn=28 tilt=-6"),
    }


QUIET = (his, hers)
