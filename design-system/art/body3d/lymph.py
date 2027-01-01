"""The lymph system. No free model holds it: nodes and vessels are drawn by us along the measured veins, as the textbook has it.
Only the node that is cut open was measured (Human Reference Atlas).
"""

import clay3d as clay
import numpy as np
from clay3d import ramp
from drawn import Guide
from organs import Made, Man, merged, pipe, simple
from shapes import blob, cord, line, lumps, tint


def bean(p, way, size: float) -> tuple:
    """A node as a short thick rod."""
    p, way = np.array(p, float), np.array(way, float)
    way = way / np.linalg.norm(way) * size * 0.55
    return (p - way, p + way, size * 0.78, size * 0.70, "node")


def nodes(places: list, step: float = 0.0006, many: int = 0) -> Made:
    """Places: (point, way it points, half its length in metres)."""
    return lumps([bean(*p) for p in places], 0.0008, step, many or 260 * len(places), True)


def vessel(points, thick: float = 0.0011, thin: float = 0.0009, seed: int = 0) -> Made:
    """A thin vessel with the beads that its valves make."""
    p = np.array(points, float)
    long = np.linalg.norm(np.diff(p, axis=0), axis=1).sum()
    n = int(np.clip(long / 0.0032, 12, 220))
    t = np.linspace(0, 1, n)
    bead = 1 + 0.42 * np.sin(2 * np.pi * (long / 0.0145) * t + seed) ** 2
    return pipe(line(p, n), (thick + (thin - thick) * t) * bead * 0.86, "lymph", 6)


def beside(g: Guide, name: str, ys, dx: float = 0.0, dz: float = 0.0) -> list[np.ndarray]:
    return [g.at(name, y, 0.008)[0] + [dx, 0, dz] for y in ys]


def chain(points, many: int, size: float, seed: int, out: float = 0.004) -> list:
    """Nodes in a loose row along a way."""
    r = np.random.default_rng(seed)
    p = line(points, 60)
    t = np.linspace(2, 57, many).astype(int)
    way = np.gradient(p, axis=0)
    return [(p[i] + r.normal(size=3) * [out, 0.001, out], way[i] + r.normal(size=3) * 0.004, size * r.uniform(0.75, 1.2)) for i in t]


def ends(places: list) -> list:
    return [np.array(p[0], float) for p in places]


def lymph(b: Man) -> dict:
    g = Guide(b)
    m = lambda *p: np.array(p, float) / 1000 + [0, 1, 0]  # noqa: E731  millimetres, height above 1 m
    layer, pair = "lymph", "ours pair"
    angle = m(27, 347, 119)  # where the vein of the neck meets that of the arm

    deep = [m(41, 482, 96), m(38, 455, 101), m(35, 428, 107), m(33, 402, 113), m(32, 376, 117)]
    neck = chain(deep, 8, 0.0044, 1, 0.0030)
    under = [(m(16, 422, 151), [1, 0, -0.6], 0.0034), (m(30, 431, 140), [1, 0.2, -1], 0.0040), (m(40, 441, 126), [0.6, 0.3, -1], 0.0040), (m(5, 418, 154), [1, 0, 0], 0.0030)]
    ear = [(m(64, 503, 98), [0, 1, 0], 0.0034), (m(66, 486, 98), [0.1, 1, 0], 0.0034), (m(60, 498, 60), [0, 1, 0.2], 0.0034), (m(37, 487, 22), [0.4, 1, 0], 0.0034)]
    base = [(m(48, 366, 104), [1, -0.1, -0.2], 0.0042), (m(62, 362, 97), [1, -0.1, -0.2], 0.0040), (m(76, 358, 88), [1, -0.1, -0.2], 0.0036)]
    ways = [
        vessel([*deep, m(30, 358, 118), angle]), vessel([m(5, 418, 154), m(16, 421, 150), m(30, 430, 139), m(40, 440, 126), m(40, 450, 105)]),
        vessel([m(64, 510, 98), m(66, 486, 98), m(56, 468, 98), m(40, 452, 101)]), vessel([m(60, 505, 60), m(60, 488, 63), m(52, 462, 80), m(38, 440, 102)]),
        vessel([m(37, 492, 22), m(42, 468, 34), m(48, 430, 62), m(62, 366, 95)]), vessel([m(80, 357, 86), m(62, 363, 97), m(46, 365, 105), m(33, 358, 116)]),
    ]  # fmt: skip
    neck_part = merged(nodes(neck + under + ear + base), *ways)

    av = "left axillary vein"
    pit = [g.at(av, y, 0.008)[0] for y in (1.245, 1.265, 1.285, 1.305, 1.325)]
    r = np.random.default_rng(4)
    arm_pit = [(p + d, r.normal(size=3), 0.0052 * r.uniform(0.8, 1.15)) for p, d in zip([pit[0], pit[1], pit[1], pit[2], pit[2], pit[3], pit[3], pit[4], pit[4]], np.array([[-8, -4, -6], [-10, 0, 6], [6, -2, -10], [-12, 0, -8], [2, 0, 10], [-10, 2, 6], [0, 4, -11], [-6, 6, 8], [-14, 4, -2]]) / 1000)]
    chest_side = [(m(112, y, z), [0, 1, 0.2], 0.0036) for y, z in ((232, 98), (212, 100))]
    under_key = [m(118, 330, 108), m(92, 345, 114), m(62, 349, 117), m(38, 349, 118), angle]
    armpit = merged(nodes(arm_pit + chest_side + [(under_key[0], [1, -0.3, 0], 0.0042), (under_key[1], [1, 0, 0], 0.0038)]), vessel([*pit[1:4], *under_key], 0.0014, 0.0014), vessel([m(112, 200, 101), m(112, 222, 99), m(116, 248, 94), pit[1] - [0.008, 0, 0]]))

    ba, ce, mv = "left basilic vein", "left cephalic vein", "left median antebrachial vein"
    high = beside(g, ba, (1.10, 1.14, 1.18, 1.215), -0.002, 0.003)
    elbow_at = g.at(ba, 1.075)[0]
    arm = merged(
        vessel([*beside(g, ba, (0.80, 0.84, 0.89, 0.94, 0.99, 1.04, 1.07), 0.003, 0.004), *high, pit[0]]),
        vessel([*beside(g, mv, (0.83, 0.88, 0.93, 0.98), 0.003, 0.002), *beside(g, ba, (1.045,), 0.006, 0.006), *beside(g, ba, (1.12, 1.17), 0.005, 0.004), pit[0] + [0.003, 0, 0.003]], seed=1),
        vessel([*beside(g, ce, (0.79, 0.84, 0.90, 0.96, 1.02, 1.08, 1.14, 1.20, 1.26, 1.31), 0.003, 0.003), under_key[0]], seed=2),
        *[vessel([p, p * 0.5 + q * 0.5 + [0, 0.004, 0.003], q], 0.0007, 0.0007, i) for i, (p, q) in enumerate(((g.at(mv, 0.86)[0], g.at(ba, 0.90)[0]), (g.at(ce, 0.92)[0], g.at(mv, 0.96)[0]), (g.at(ce, 1.00)[0], g.at(ba, 1.05)[0])))],
    )  # fmt: skip
    elbow = merged(nodes([(elbow_at + [-0.004, 0, 0.004], [0, 1, 0.1], 0.0040), (elbow_at + [-0.002, 0.018, 0.003], [0.1, 1, 0], 0.0034)], 0.0005, 900), vessel([elbow_at + [0.001, -0.022, 0.004], elbow_at + [-0.004, 0, 0.004], elbow_at + [-0.002, 0.018, 0.003], elbow_at + [0.002, 0.040, 0.002]]))

    sa, fv, po = "left great saphenous vein", "left femoral vein", "left popliteal vein"
    groin_low = beside(g, sa, (0.755, 0.775, 0.792), 0.002, 0.004)
    top = g.at(fv, 0.80)[0]
    row = [top + np.array(d) / 1000 for d in ((-16, 6, 14), (-4, 12, 14), (9, 19, 12), (23, 27, 8), (38, 36, 2))]
    groin = [(p, [0.1, 1, 0], 0.0056) for p in groin_low] + [(p, [1, 0.5, -0.2], 0.0054) for p in row] + [(top + [-0.008, 0.012, 0.002], [0, 1, 0.2], 0.0044)]
    inguinal = merged(nodes(groin), vessel([*groin_low, row[1], top + [-0.006, 0.030, 0.004]], 0.0014, 0.0014), vessel([row[4], row[3], row[2], row[1], row[0]], 0.0011, 0.0011))
    leg = merged(
        vessel([*beside(g, sa, (-0.015, 0.03, 0.09, 0.16, 0.23, 0.30, 0.37, 0.44, 0.51, 0.58, 0.65, 0.71), 0.004, 0.003), groin_low[0]], 0.0012, 0.0012),
        vessel([*beside(g, sa, (-0.015, 0.05, 0.12, 0.20, 0.28, 0.36, 0.43, 0.50, 0.57, 0.64, 0.70), -0.004, 0.005), groin_low[1] - [0.004, 0, 0]], 0.0012, 0.0012, 1),
        vessel([*[g.at("left fibula", y)[0] + [0.004, 0, -0.022] for y in (0.05, 0.10, 0.17, 0.24, 0.31)], g.at(po, 0.37)[0], g.at(po, 0.43)[0], *beside(g, fv, (0.52, 0.60, 0.68, 0.76), -0.004, -0.004), top + [-0.006, 0, 0]], 0.0012, 0.0012, 2),
        *[vessel([p, p * 0.45 + q * 0.55 + [0, 0.01, 0], q], 0.0008, 0.0008, i) for i, (p, q) in enumerate(((g.at("left fibula", 0.15)[0] + [0.012, 0, 0.008], g.at(sa, 0.24)[0]), (g.at("left fibula", 0.25)[0] + [0.012, 0, 0.006], g.at(sa, 0.35)[0])))],
    )  # fmt: skip
    knee_at = [g.at(po, y)[0] for y in (0.385, 0.405, 0.425)]
    knee = nodes([(knee_at[0] + [0.004, 0, -0.006], [0, 1, 0], 0.0044), (knee_at[1] + [-0.006, 0, -0.004], [0.2, 1, 0], 0.0040), (knee_at[2] + [0.003, 0, -0.005], [0, 1, 0], 0.0040)], 0.0005, 1200)
    knee = merged(knee, vessel([knee_at[0] + [0.002, -0.022, -0.004], knee_at[0] + [0.004, 0, -0.006], knee_at[1] + [-0.006, 0, -0.004], knee_at[2] + [0.003, 0, -0.005], knee_at[2] + [0.001, 0.024, -0.002]]))

    ea, ca = "left external iliac artery", "left common iliac artery"
    out_way = [top + [-0.004, 0.026, 0.002], *beside(g, ea, (0.835, 0.86, 0.885, 0.905), 0.007, -0.004), *beside(g, ca, (0.925, 0.945), 0.008, 0.0)]
    in_way = [m(30, -150, 45), m(30, -125, 60), m(29, -105, 82), m(29, -88, 98)]
    pelvis = merged(nodes(chain(out_way[1:], 6, 0.0052, 7, 0.0020) + chain(in_way, 4, 0.0044, 8, 0.0020)), vessel([*out_way, m(20, -38, 108)], 0.0015, 0.0016), vessel([*in_way, out_way[-2]], 0.0012, 0.0012))

    beside_aorta = [m(26, -30, 104), m(28, 0, 104), m(29, 30, 100), m(28, 60, 96), m(26, 90, 90)]
    between = [m(-3, -25, 118), m(-2, 5, 119), m(-2, 35, 117), m(-1, 62, 112)]
    fold = [(m(x, y, z), [1, 0.4, 0], 0.0040) for x, y, z in ((-4, 18, 142), (-16, -2, 146), (-28, -22, 143), (6, 0, 146), (-8, -24, 150), (14, 30, 138), (-20, 14, 139))]
    source = m(-3, 95, 99)
    belly = merged(
        nodes(chain(beside_aorta, 7, 0.0052, 9, 0.0020) + chain(between, 5, 0.0046, 10, 0.0015) + fold),
        vessel([*beside_aorta, m(12, 93, 92), source], 0.0015, 0.0016), vessel([*between, m(-2, 80, 108), source + [0, -0.006, 0.003]], 0.0014, 0.0014),
        *[vessel([p[0], p[0] * 0.5 + m(4, 40, 128) * 0.5, m(5, 58, 118)], 0.0009, 0.0009, i) for i, p in enumerate(fold)],
    )  # fmt: skip

    sternum = [m(20, 168, 158), m(20, 200, 156), m(19, 232, 150), m(18, 262, 142), m(18, 292, 133)]
    fork_ = [(m(x, y, z), [1, w, 0], s) for x, y, z, w, s in ((12, 262, 92, 0.6, 0.0052), (-12, 262, 92, -0.6, 0.0052), (0, 246, 88, 0, 0.0062), (26, 246, 92, 0.8, 0.0048), (-26, 246, 92, -0.8, 0.0048), (15, 284, 92, 1.4, 0.0046), (-15, 286, 92, 1.4, 0.0050), (14, 306, 94, 1.4, 0.0044), (-14, 308, 94, 1.4, 0.0044), (40, 238, 92, 0.8, 0.0044), (-40, 238, 92, -0.8, 0.0044))]
    both = [vessel([p * [s, 1, 1] for p in (*sternum, m(24, 326, 124), angle)], 0.0010, 0.0010) for s in (1, -1)]
    sides = [vessel([m(40 * s, 238, 92), m(26 * s, 246, 92), m(13 * s, 262, 93), m(15 * s, 285, 93), m(15 * s, 307, 95), m(22 * s, 332, 110), angle * [s, 1, 1]], 0.0012, 0.0012) for s in (1, -1)]
    chest = merged(nodes(fork_ + [(p * [s, 1, 1] + [0, 0.004, 0], [0, 1, 0], 0.0032) for p in sternum for s in (1, -1)]), *both, *sides)

    duct = [source, m(-3, 120, 91), m(-3, 135, 87), m(-3, 150, 82), m(-3, 180, 76), m(-3, 210, 72), m(-3, 240, 68.5), m(-2, 256, 68), m(2, 272, 68), m(8, 288, 68), m(14, 303, 70), m(18, 318, 75), m(21, 332, 81), m(24, 346, 90), m(29, 357, 102), m(29, 353, 114), angle]  # up between the odd vein and the main artery, then over to the left
    cistern = lumps([(m(-3, 70, 107), source + [0, 0.004, -0.001], 0.0032, 0.0032, "lymph"), (m(-3, 70, 107), m(6, 46, 108), 0.0024, 0.0016, "lymph"), (m(-3, 70, 107), m(-12, 46, 107), 0.0024, 0.0016, "lymph")], 0.003, 0.0007, 1500)
    main = merged(cistern, vessel(duct, 0.0022, 0.0021), cord([m(31, 385, 116), m(29, 362, 119), m(24, 345, 120), m(6, 333, 122), m(-8, 322, 122)], 0.0048, 0.0058, "resting", 14), cord([m(70, 345, 110), m(45, 349, 115), m(27, 347, 119)], 0.0046, 0.0048, "resting", 14))
    right = merged(vessel([m(-26, 366, 108), m(-28, 357, 113), angle * [-1, 1, 1]], 0.0020, 0.0020), vessel([m(-50, 357, 108), m(-36, 356, 112), m(-28, 357, 113)], 0.0014, 0.0014), vessel([m(-30, 384, 112), m(-29, 370, 111), m(-28, 357, 113)], 0.0014, 0.0014), vessel([m(-20, 334, 104), m(-24, 348, 109), m(-28, 357, 113)], 0.0014, 0.0014), cord([m(-31, 385, 116), m(-29, 362, 119), m(-26, 345, 121), m(-20, 325, 121)], 0.0048, 0.0058, "resting", 14), cord([m(-70, 345, 110), m(-45, 349, 115), m(-27, 347, 119)], 0.0046, 0.0048, "resting", 14))  # fmt: skip

    return {
        "lymph_neck": ("Neck lymph nodes", "Cervical lymph nodes", layer, neck_part, pair),
        "lymph_armpit": ("Armpit lymph nodes", "Axillary lymph nodes", layer, armpit, pair),
        "lymph_elbow": ("Elbow lymph nodes", "Cubital lymph nodes", layer, elbow, pair),
        "lymph_arm": ("Lymph vessels of the arm", "Lymphatic vessels of the upper limb", layer, arm, pair),
        "lymph_chest": ("Chest lymph nodes", "Mediastinal and parasternal lymph nodes", layer, chest, "ours"),
        "lymph_belly": ("Belly lymph nodes", "Para-aortic and mesenteric lymph nodes", layer, belly, "ours"),
        "lymph_pelvis": ("Pelvis lymph nodes", "Iliac lymph nodes", layer, pelvis, pair),
        "lymph_groin": ("Groin lymph nodes", "Inguinal lymph nodes", layer, inguinal, pair),
        "lymph_knee": ("Lymph nodes behind the knee", "Popliteal lymph nodes", layer, knee, pair + " turn=165"),
        "lymph_leg": ("Lymph vessels of the leg", "Lymphatic vessels of the lower limb", layer, leg, pair),
        "lymph_main": ("Main lymph duct", "Thoracic duct, cisterna chyli", layer, main, "ours"),
        "lymph_right": ("Right lymph duct", "Right lymphatic duct", layer, right, "ours"),
        "lymph_open": ("Inside of a lymph node", "Capsule, follicles, medulla of a lymph node", layer, opened(b, row[2]), "hidden turn=-20 tilt=12"),
    }


def opened(b: Man, at: np.ndarray) -> Made:
    """A node cut in half: the round follicles under the capsule, the zone below them, the core with its vessels."""
    get = lambda word: b.atlas("f", f"Yao_{word}$")  # noqa: E731
    shell = get("capsule_of_lymph_node")
    low, high = shell[0].min(0), shell[0].max(0)
    mid, step = (low + high) / 2, 0.00016
    space = (low - 6 * step, tuple(np.ceil((high - low) / step).astype(int) + 13))
    whole = clay.form(*shell, step, 0.0001, 1.0, space, 0.0010)
    zones = [(clay.form(*get(word), step, 0.0, 0.8, space, 0.0), up, colour) for word, up, colour in (("medulla_of_lymph_node", 0.0002, "lining"), ("paracortex", 0.0004, "omentum"), ("follicles", 0.0007, "node"))]

    def flat(p: np.ndarray) -> np.ndarray:
        return np.stack([p[:, 0], p[:, 1], 0 * p[:, 0] + mid[2]], 1)

    def phi(p: np.ndarray) -> np.ndarray:
        up = np.zeros(len(p))
        for x, h, _ in zones:
            up = np.maximum(up, h * ramp(0.0001, -0.0001, x.at(flat(p))))
        return np.maximum(whole.at(p), p[:, 2] - mid[2] - up)

    def paint(p: np.ndarray) -> np.ndarray:
        c = np.repeat(tint("lymph")[None], len(p), 0)
        front = (p[:, 2] > mid[2] - 0.0001) & (whole.at(flat(p)) < -0.0004)
        for x, _, colour in zones:
            c[front & (x.at(flat(p)) < 0.00005)] = tint(colour)
        return c

    half = blob(phi, paint, low, [high[0], high[1], mid[2] + 0.001], step, 24000, False, 0.6)
    pipes = [simple(get(word), "lymph", 2500, 0.00016, 0.00012, 0.9, 0.0006, False) for word in ("afferent_lymphatic_vessel", "efferent_lymph_node")]
    m = merged(half, *pipes)
    m.v = m.v - mid + at
    return m


__all__ = ["lymph"]
