"""The nerves and vessels that no free model holds, drawn by us along the bones, muscles and arteries that the textbooks name as their neighbours.
They show the way, not every branch. What was measured (the nerves behind the eye, his testicular vessels down to the pelvis) is used as it is.
"""

import numpy as np
from drawn import Guide, canal, exits, mirrored
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from face import calm_head
from labyrinth import AXIS, labyrinth, snail
from organs import Made, Man, ear_canal, her_pelvis, merged, simple
from shapes import Drum, cord, line, lumps


class Head:
    """The calm pale head, and points laid on it."""

    def __init__(self, b: Man) -> None:
        self.net, self.s, self.mid = calm_head(b), EmbreeScene(), np.array([0, 1.500, 0.085])
        TriangleMesh(self.s, self.net.v[self.net.f].astype("f4"))

    def on(self, points, lift: float = 0.0010) -> np.ndarray:
        p = line(points, max(8, 6 * len(points)))
        d = p - np.stack([0 * p[:, 0], np.clip(p[:, 1], 1.400, 1.560), 0 * p[:, 0] + self.mid[2]], 1)
        d /= np.linalg.norm(d, axis=1, keepdims=True)
        far = p + d * 0.12
        hit = self.s.run(far.astype("f4"), -d.astype("f4"), query="DISTANCE")
        return far - d * (np.where(hit < 1, hit, 0.12) - lift)[:, None]


def fork(stem, ends: list, thick: float, thin: float, colour: str = "nerve") -> list[Made]:
    """A cord that splits at its end into some thinner ones."""
    stem = np.array(stem, float)
    last = stem[-1] - stem[-2]
    out = [cord(stem, thick, (thick + thin) / 2, colour)] if len(stem) > 1 else []
    for e in ends:
        e = np.array(e, float).reshape(-1, 3)
        out.append(cord([stem[-1], stem[-1] + last / max(np.linalg.norm(last), 1e-9) * min(0.006, np.linalg.norm(e[0] - stem[-1]) * 0.3), *e], (thick + thin) / 2, thin, colour, 6))
    return out


def rest(b: Man, words: str, many: int = 2500, step: float = 0.001) -> Made:
    """A measured neighbour, pale."""
    return simple(b.get(words), "resting", many, step, 0.0, 1.2, 0.002)


# ---- head and neck ----


def face_nerves(b: Man) -> dict:
    h = Head(b)
    ear = [0.066, 1.482, 0.098]
    on = lambda *p: h.on(p)  # noqa: E731
    seven = [cord(on([0.060, 1.474, 0.082], ear), 0.0017, 0.0017)]
    for path, ends in (
        ([ear, [0.066, 1.505, 0.112], [0.064, 1.528, 0.128]], ([[0.052, 1.550, 0.150], [0.040, 1.562, 0.168]], [[0.052, 1.537, 0.152], [0.043, 1.541, 0.165]], [[0.062, 1.555, 0.130], [0.056, 1.575, 0.140]])),
        ([ear, [0.064, 1.494, 0.116], [0.058, 1.502, 0.136]], ([[0.050, 1.512, 0.152], [0.044, 1.522, 0.160]], [[0.047, 1.503, 0.156], [0.038, 1.503, 0.170]])),
        ([ear, [0.062, 1.481, 0.120], [0.052, 1.480, 0.145]], ([[0.038, 1.487, 0.168], [0.022, 1.490, 0.182]], [[0.040, 1.474, 0.166], [0.027, 1.470, 0.182]])),
        ([ear, [0.061, 1.468, 0.112], [0.050, 1.458, 0.138]], ([[0.040, 1.460, 0.158], [0.029, 1.460, 0.176]],)),
        ([ear, [0.060, 1.458, 0.104], [0.050, 1.440, 0.128]], ([[0.036, 1.436, 0.155], [0.022, 1.444, 0.172]], [[0.034, 1.430, 0.156], [0.016, 1.430, 0.172]])),
        ([ear, [0.058, 1.450, 0.096], [0.050, 1.430, 0.100]], ([[0.046, 1.412, 0.104], [0.040, 1.396, 0.108]], [[0.040, 1.412, 0.118], [0.028, 1.402, 0.124]])),
    ):
        seven.append(cord(h.on(path), 0.0013, 0.0010))
        seven += [cord(h.on([path[-1], *e]), 0.0010, 0.0005, sides=6) for e in ends]
    back = [cord(h.on([[0.020, 1.462, 0.030], [0.022, 1.490, 0.000], [0.028, 1.520, -0.012]]), 0.0014, 0.0012)]
    for e in ([[0.040, 1.550, -0.010], [0.052, 1.585, 0.015]], [[0.026, 1.555, -0.016], [0.030, 1.600, 0.010], [0.030, 1.620, 0.045]], [[0.014, 1.550, -0.018], [0.012, 1.595, -0.004], [0.012, 1.622, 0.035]]):
        back.append(cord(h.on([[0.028, 1.520, -0.012], *e]), 0.0010, 0.0005, sides=6))
    tube = lambda *p: line(h.on(p), 40)  # noqa: E731
    way = ([0.047, 1.428, 0.118], [0.041, 1.440, 0.152], [0.031, 1.462, 0.176], [0.019, 1.484, 0.182], [0.012, 1.503, 0.180], [0.010, 1.520, 0.174])
    red = cord(tube(*way), 0.0013, 0.0007, "artery")
    lips = [cord(h.on([[0.031, 1.462, 0.176], e, [0.003, e[1], 0.190]]), 0.0008, 0.0006, "artery", 6) for e in ([0.018, 1.4685, 0.186], [0.018, 1.4530, 0.180])]
    blue = cord(tube([0.053, 1.430, 0.112], [0.047, 1.444, 0.144], [0.037, 1.466, 0.170], [0.024, 1.487, 0.178], [0.016, 1.505, 0.176], [0.013, 1.522, 0.172]), 0.0016, 0.0010, "vein")
    return {
        "facial": ("Face moving nerve", "Facial nerve", "nerves", merged(h.net, *seven), "ours pair hidden turn=62"),
        "occipital_n": ("Back of the head nerve", "Greater occipital nerve", "nerves", merged(h.net, *back), "ours pair hidden turn=145"),
        "face_vessels": ("Face artery and vein", "Facial artery and vein", "vessels", merged(h.net, red, blue, *lips), "ours pair hidden turn=45"),
    }


def head_nerves(b: Man) -> dict:
    from shapes import Front

    f, eye = Front(b), rest(b, "^left sclera$|^left cornea$", 1800, 0.0006)
    skin = lambda x, y, deep=0.004: f.at([[x, y]], deep)[0]  # noqa: E731
    knot = np.array([0.021, 1.512, 0.098])
    out_top, out_mid, jaw = [0.0255, 1.5395, 0.170], skin(0.027, 1.500, 0.006), np.array([0.0315, 1.482, 0.1055])
    five = [
        cord([[0.016, 1.514, 0.086], knot], 0.0024, 0.0030), lumps([(knot + [-0.002, 0.004, -0.002], knot + [0.002, -0.005, 0.003], 0.0034, 0.0038, "nerve")], 0.001, 0.0004, 500),
        cord([knot, [0.0195, 1.526, 0.116], [0.0225, 1.539, 0.142], out_top], 0.0016, 0.0011), *fork([out_top, skin(0.0255, 1.548)], [[skin(0.031, 1.566), skin(0.034, 1.588)], [skin(0.023, 1.568), skin(0.022, 1.596)], [skin(0.015, 1.560), skin(0.012, 1.585)]], 0.0010, 0.0005),
        cord([[0.0195, 1.526, 0.116], [0.012, 1.528, 0.138], [0.009, 1.527, 0.158], skin(0.009, 1.512), skin(0.007, 1.493)], 0.0009, 0.0005, sides=6),
        cord([[0.0195, 1.528, 0.116], [0.033, 1.538, 0.138], [0.041, 1.532, 0.150]], 0.0008, 0.0005, sides=6),
        cord([knot, [0.0195, 1.506, 0.116], [0.0250, 1.5040, 0.144], out_mid], 0.0018, 0.0013),
        *fork([[0.0265, 1.501, 0.155], out_mid], [[skin(0.034, 1.507)], [skin(0.016, 1.492), skin(0.012, 1.484)], [skin(0.024, 1.482), skin(0.017, 1.471)], [skin(0.034, 1.485), skin(0.032, 1.472)]], 0.0010, 0.0005),
        *(cord([a, z], 0.0007, 0.0005, sides=6) for a, z in (([0.0225, 1.505, 0.130], [0.030, 1.484, 0.136]), ([0.0245, 1.504, 0.140], [0.029, 1.483, 0.150]), ([0.0258, 1.502, 0.150], [0.020, 1.483, 0.166]), ([0.0260, 1.501, 0.153], [0.008, 1.484, 0.175]))),
        cord([knot, [0.0240, 1.497, 0.103], jaw], 0.0024, 0.0020),
        cord([jaw, [0.0430, 1.464, 0.1080], [0.0425, 1.443, 0.1200], [0.0365, 1.436, 0.1400], [0.0255, 1.4365, 0.1590]], 0.0013, 0.0010), *fork([[0.0265, 1.4365, 0.1580], skin(0.0245, 1.4370)], [[skin(0.022, 1.452)], [skin(0.012, 1.449)], [skin(0.012, 1.434)]], 0.0009, 0.0005),
        *(cord([a, z], 0.0006, 0.0004, sides=6) for a, z in (([0.0425, 1.443, 0.1200], [0.034, 1.449, 0.124]), ([0.0400, 1.439, 0.1320], [0.032, 1.448, 0.138]), ([0.0330, 1.436, 0.1470], [0.026, 1.446, 0.152]), ([0.0255, 1.4365, 0.1590], [0.010, 1.446, 0.167]))),
        cord([jaw, [0.0320, 1.458, 0.1160], [0.0190, 1.4500, 0.1360], [0.0090, 1.4560, 0.1560]], 0.0012, 0.0007),
        cord([[0.0265, 1.494, 0.104], [0.0480, 1.494, 0.0930], [0.0660, 1.506, 0.0990], [0.0700, 1.530, 0.1010], [0.0680, 1.562, 0.1000]], 0.0010, 0.0005),
        cord([jaw, [0.0460, 1.474, 0.1220], [0.0440, 1.466, 0.1460], [0.0360, 1.464, 0.1580]], 0.0009, 0.0005), eye,
    ]  # fmt: skip
    see = merged(simple(b.get("optic nerve$|optic chiasm|optic tract"), "nerve", 7000, 0.0005, 0.0004, 0.9), rest(b, "sclera$|cornea$", 3600, 0.0006))
    move = merged(
        simple(b.take([i for i in b.ids("branch of left oculomotor nerve|^left trochlear nerve|^left ciliary ganglion|^short ciliary nerve") if b.take([i])[0][:, 0].mean() > 0]), "nerve", 4500, 0.0003, 0.0004, 0.8), eye,
        cord([[0.004, 1.531, 0.094], [0.012, 1.531, 0.106], [0.019, 1.529, 0.121]], 0.0013, 0.0011),
        cord([[0.005, 1.503, 0.092], [0.009, 1.514, 0.093], [0.015, 1.5235, 0.106], [0.022, 1.523, 0.122], [0.036, 1.520, 0.136]], 0.0008, 0.0006),
        *(simple(b.get(f"^left {w}$"), "resting", 900, 0.0006, 0.0, 1.0) for w in ("superior rectus", "lateral rectus", "inferior oblique")),
    )  # fmt: skip
    smell = []
    for s in (1, -1):
        bulb, r = np.array([0.0052 * s, 1.5335, 0.1500]), np.random.default_rng(4)
        smell += [lumps([(bulb - [0, 0, 0.006], bulb + [0, 0, 0.006], 0.0021, 0.0026, "nerve")], 0.001, 0.0003, 700), cord([bulb - [0, 0, 0.005], [0.0085 * s, 1.5365, 0.1320], [0.0130 * s, 1.5400, 0.1130]], 0.0013, 0.0015)]
        for k in range(11):
            z, way = -0.008 + 0.0016 * k, (0.0006 if k % 2 else 0.0062)
            a = bulb + [0.0008 * s * (k % 3 - 1), -0.0015, z]
            smell.append(cord([a, a + [0, -0.004, 0], [s * way + s * 0.0008, 1.5230 - 0.004 * r.random(), 0.1500 + z * 1.35], [s * way + s * 0.0008, 1.5130 - 0.006 * r.random(), 0.1500 + z * 1.7]], 0.0005, 0.0003, sides=6))
    room = ear_canal(b, 1)[1]
    inside = labyrinth(room, 1, 5000)
    goal = room + (snail()[0].mean(0) - AXIS * 1.5) / 1000  # the foot of the snail
    hear = merged(inside, cord([[0.013, 1.5030, 0.0800], [0.020, 1.5050, 0.0790], goal], 0.0013, 0.0012), cord([[0.012, 1.5045, 0.0785], [0.020, 1.5075, 0.0770], room], 0.0013, 0.0009))
    n = "nerves"
    return {
        "trigeminal": ("Face feeling nerve", "Trigeminal nerve", n, merged(*five), "ours pair hidden turn=48"),
        "optic": ("Seeing nerves", "Optic nerves, chiasm, optic tracts", n, see, "hidden turn=30 tilt=42"),
        "eye_nerves": ("Eye moving nerves", "Oculomotor, trochlear, abducens nerve", n, move, "ours pair hidden turn=55"),
        "smell": ("Smelling nerves", "Olfactory nerves", n, merged(*smell), "ours hidden turn=40"),
        "hear": ("Hearing and balance nerve", "Vestibulocochlear nerve", n, hear, "ours pair hidden"),
    }


def kind_of(m: Made, name: str) -> np.ndarray:
    from shapes import tint

    return np.abs(m.c - tint(name)).sum(1) < 0.01


def neck_nerves(b: Man) -> dict:
    h, g = exits(b, canal(b)), Guide(b)
    tongue = rest(b, "^tongue$", 1800)
    nine = [cord([[0.008, 1.492, 0.080], [0.022, 1.485, 0.078], [0.031, 1.468, 0.088], [0.028, 1.454, 0.104]], 0.0011, 0.0010), *fork([[0.0295, 1.460, 0.096], [0.028, 1.454, 0.104]], [[[0.018, 1.455, 0.116], [0.010, 1.458, 0.124]], [[0.018, 1.448, 0.112], [0.010, 1.446, 0.117]], [[0.022, 1.462, 0.104], [0.018, 1.468, 0.106]]], 0.0009, 0.0005), tongue]
    twelve = [cord([[0.006, 1.482, 0.081], [0.013, 1.479, 0.076], [0.031, 1.466, 0.083], [0.037, 1.446, 0.098], [0.029, 1.436, 0.117], [0.021, 1.437, 0.130]], 0.0014, 0.0012), *fork([[0.026, 1.436, 0.121], [0.021, 1.437, 0.130]], [[[0.012, 1.445, 0.136], [0.008, 1.452, 0.140]], [[0.012, 1.442, 0.148], [0.007, 1.450, 0.156]], [[0.016, 1.438, 0.144], [0.007, 1.440, 0.160]]], 0.0010, 0.0005), tongue]
    eleven = [cord([[0.0060, 1.420, 0.062], [0.0065, 1.445, 0.063], [0.0075, 1.470, 0.067], [0.014, 1.487, 0.075], [0.026, 1.481, 0.077], [0.040, 1.458, 0.075], [0.050, 1.428, 0.066], [0.055, 1.395, 0.050], [0.058, 1.362, 0.030], [0.055, 1.325, 0.010], [0.045, 1.285, -0.004]], 0.0011, 0.0009), *(cord([[0.0060, y, 0.062], [0.0045, y - 0.006, 0.060]], 0.0006, 0.0005, sides=6) for y in (1.468, 1.456, 1.444, 1.432, 1.421)), *(cord([a, z], 0.0008, 0.0004, sides=6) for a, z in (([0.042, 1.453, 0.074], [0.046, 1.438, 0.084]), ([0.058, 1.362, 0.030], [0.085, 1.345, 0.028]), ([0.055, 1.325, 0.010], [0.080, 1.310, 0.004])))]
    point = np.array([0.051, 1.418, 0.074])
    skin_ = [cord([h[k] + [0.004, -0.002, 0.003], (h[k] + point) / 2 + [0.004, 0.002, 0.004], point], 0.0014, 0.0014) for k in (1, 2, 3)]
    for path in ([[0.056, 1.444, 0.082], [0.063, 1.466, 0.087], [0.068, 1.486, 0.086]], [[0.056, 1.440, 0.066], [0.058, 1.470, 0.045], [0.056, 1.505, 0.024], [0.056, 1.535, 0.012]], [[0.055, 1.413, 0.092], [0.042, 1.408, 0.114], [0.018, 1.412, 0.126]], [[0.050, 1.392, 0.086], [0.046, 1.365, 0.110], [0.042, 1.330, 0.146]], [[0.055, 1.392, 0.080], [0.072, 1.366, 0.096], [0.085, 1.326, 0.126]], [[0.058, 1.392, 0.072], [0.090, 1.366, 0.074], [0.130, 1.350, 0.078]]):
        skin_ += [cord([point, *path], 0.0012, 0.0006)]
    pipe_ = rest(b, "^trachea$|^cricoid cartilage$|^thyroid cartilage$", 4500, 0.0010)
    voice = merged(
        cord([[0.026, 1.335, 0.103], [0.025, 1.300, 0.098], [0.018, 1.280, 0.090], [0.010, 1.282, 0.078], [0.011, 1.310, 0.080], [0.012, 1.350, 0.086], [0.012, 1.388, 0.092], [0.010, 1.402, 0.099]], 0.0010, 0.0007),
        cord([[-0.027, 1.375, 0.102], [-0.027, 1.345, 0.102], [-0.024, 1.330, 0.094], [-0.016, 1.336, 0.086], [-0.013, 1.360, 0.086], [-0.012, 1.388, 0.092], [-0.010, 1.402, 0.099]], 0.0010, 0.0007), pipe_,
    )  # fmt: skip
    del g
    n = "nerves"
    return {
        "nine": ("Throat and taste nerve", "Glossopharyngeal nerve", n, merged(*nine), "ours pair hidden turn=60"),
        "twelve": ("Tongue nerve", "Hypoglossal nerve", n, merged(*twelve), "ours pair hidden turn=60"),
        "eleven": ("Shoulder lifting nerve", "Accessory nerve", n, merged(*eleven), "ours pair 700"),
        "neck_skin": ("Neck skin nerves", "Cervical plexus", n, merged(*skin_), "ours pair 900"),
        "voice": ("Voice nerves", "Recurrent laryngeal nerves", n, voice, "ours hidden turn=145"),
    }


# ---- arm, trunk, leg ----


def arm_nerves(b: Man) -> dict:
    h, g = exits(b, canal(b)), Guide(b)
    hu, br = "left humerus", "left brachial artery"
    pit, high = g.at("left axillary artery", 1.275)[0], g.at("left axillary artery", 1.293)[0]
    # it goes round the neck of the bone, about 50 mm under its top, between the small and the large round muscle
    round_neck = [high + [0.003, 0.002, -0.006], *g.by(hu, (1.286,), 0, -0.008, (-0.9, -0.9)), *g.by(hu, (1.284,), 0, -0.008, (0.2, -1.0)), *g.by(hu, (1.284,), 0.008, -0.002, (1.0, -0.4))]
    end = np.array(round_neck[-1])
    shoulder = [cord(round_neck, 0.0019, 0.0014), *fork([np.array(round_neck[-2]) * 0.3 + end * 0.7, end], [[*g.by(hu, (1.287,), 0.010, 0.003, (1.0, 0.7)), *g.by(hu, (1.288,), 0.004, 0.010, (0.4, 1.0))], [*g.by(hu, (1.306,), 0.009, 0.0, (1.0, 0.1))], [*g.by(hu, (1.250,), 0.012, 0.0, (1.0, 0.1)), *g.by(hu, (1.215,), 0.012, 0.002, (1.0, 0.2))], [*g.by(hu, (1.258,), 0.012, -0.006, (0.8, -0.9)), *g.by(hu, (1.222,), 0.014, -0.006, (0.9, -0.8))]], 0.0012, 0.0006)]
    inner_ = [pit + [-0.005, 0, 0.004], *g.by(br, (1.20, 1.15, 1.10), -0.010, 0.003)]
    split = np.array(inner_[-1])
    skin_ = [cord(inner_, 0.0015, 0.0012), *fork([np.array(inner_[-2]), split], [[[0.193, 1.040, 0.086], [0.203, 0.980, 0.090], [0.214, 0.900, 0.106], [0.222, 0.830, 0.120]], [[0.182, 1.045, 0.070], [0.188, 0.980, 0.060], [0.202, 0.900, 0.070], [0.216, 0.835, 0.088]]], 0.0010, 0.0006), cord([pit + [-0.008, -0.004, 0], *g.by(br, (1.19, 1.13), -0.016, -0.006), [0.172, 1.080, 0.056]], 0.0009, 0.0005)]
    d = Drum(b, "rib$|serratus anterior", 1.09, 1.33)
    chest = lambda a, y, out=0.004: d.at(np.array([a], float), np.array([y], float), out)[0]  # noqa: E731
    trunk = np.array([0.055, 1.352, 0.083])
    blade = [
        cord([h[4] + [0.004, -0.003, 0.002], trunk + [0, 0.006, -0.002], [0.085, 1.346, 0.062], [0.104, 1.334, 0.044], [0.112, 1.326, 0.028], [0.122, 1.316, 0.018], [0.118, 1.296, 0.008], [0.104, 1.272, 0.000]], 0.0014, 0.0007),
        cord([[0.112, 1.326, 0.028], [0.098, 1.330, 0.022], [0.084, 1.332, 0.016]], 0.0008, 0.0005), cord([[0.118, 1.296, 0.008], [0.126, 1.278, 0.008], [0.124, 1.254, 0.008]], 0.0007, 0.0005),
        cord([h[5] + [0.004, -0.003, 0.0], [0.050, 1.360, 0.070], [0.082, 1.330, 0.070], chest(86, 1.285), chest(86, 1.240), chest(84, 1.195), chest(80, 1.150), chest(76, 1.115)], 0.0012, 0.0006),
        *(cord([chest(86 - k * 1.5, 1.262 - 0.028 * k), chest(76 - k * 1.5, 1.250 - 0.028 * k)], 0.0005, 0.0004, sides=6) for k in range(5)),
        cord([pit + [-0.003, 0, -0.008], pit + [-0.004, -0.030, -0.018], [0.146, 1.215, 0.054], [0.143, 1.185, 0.046], [0.136, 1.150, 0.040]], 0.0014, 0.0007), cord([[0.146, 1.215, 0.054], [0.136, 1.195, 0.034], [0.124, 1.172, 0.022]], 0.0008, 0.0005),
        cord([h[4] + [0.004, -0.003, 0.0], [0.040, 1.385, 0.050], [0.052, 1.352, 0.024], [0.060, 1.318, 0.010], [0.060, 1.270, 0.000], [0.060, 1.225, -0.002]], 0.0009, 0.0005),
    ]  # fmt: skip
    n = "nerves"
    return {
        "axillary": ("Shoulder nerve", "Axillary nerve", n, merged(*shoulder), "ours pair"),
        "arm_skin": ("Inner arm skin nerves", "Medial cutaneous nerves of arm and forearm", n, merged(*skin_), "ours pair"),
        "blade_n": ("Shoulder blade nerves", "Upper branches of the brachial plexus", n, merged(*blade), "ours pair turn=170 1100"),
    }


def trunk_nerves(b: Man) -> dict:
    c, g = canal(b), Guide(b)
    h, d = exits(b, c), Drum(b, "external oblique$|rib$|costal cartilage|hip bone$", 0.86, 1.10)
    body = np.interp(np.arange(23), [0, 5, 6, 17, 18, 22], [0.012, 0.013, 0.012, 0.020, 0.024, 0.026])
    wide = np.interp(np.arange(23), [0, 5, 6, 17, 18, 22], [0.019, 0.022, 0.023, 0.021, 0.024, 0.024])
    way = [np.array([w, p[1], p[2] + z]) for p, z, w in zip(c, body, wide)]
    way = [way[0] + [0.002, 0.022, 0.004], *way, *map(np.array, ([0.024, 0.888, 0.030], [0.017, 0.850, 0.012], [0.008, 0.812, 0.010], [0.0012, 0.796, 0.016]))]
    chain = [cord(way, 0.0010, 0.0007)]
    for i, p in enumerate(way[1:-2], 1):
        long, thick = (0.0125, 0.0030) if i == 1 else (0.0050, 0.0030) if i == 6 else (0.0030, 0.0019)
        if 2 <= i <= 4:
            continue
        chain.append(lumps([(p + [0, long, 0], p - [0, long, 0], thick * 0.8, thick, "nerve")], 0.001, 0.0006, 260))
        if 6 <= i <= 23:
            chain.append(cord([p, (p + h[i + 1]) / 2 + [0.002, 0, 0], h[i + 1] + [0.004, 0, 0.002]], 0.0006, 0.0006, sides=5))
    both = [*chain, *map(mirrored, chain)]
    r, ao = np.random.default_rng(7), lambda y: g.at("abdominal aorta", y)  # noqa: E731
    trunk = np.array([0.006, 1.084, 0.116])
    knots = [np.array([0.021, 1.080, 0.112]), np.array([-0.012, 1.079, 0.114])]
    web = [lumps([(k + [0, 0.007, 0], k - [0, 0.006, 0], 0.0030, 0.0036, "nerve"), (k + [0.004 * s, 0, 0], k - [0.003 * s, 0.004, 0], 0.0024, 0.0020, "nerve")], 0.002, 0.0005, 600) for k, s in zip(knots, (1, -1))]
    for s, k in zip((1, -1), knots):  # from the chain beside the chest down through the breathing muscle
        for i in (12, 13, 14, 15):
            p = way[i] * [s, 1, 1]
            web.append(cord([p, p * [1, 1, 1] + [-0.004 * s, -0.030, 0.014], [0.015 * s, 1.125, 0.094], k], 0.0009, 0.0010, sides=6))
    for i in range(30):
        s, turn = knots[i % 2], r.uniform(-0.9, 0.9)
        path, size = [s], r.uniform(0.0035, 0.0055)
        for q, y in enumerate(np.linspace(1.070, r.choice([0.985, 0.955, 1.030]), 8)):
            m, w = ao(y)
            f = turn + (1.1 if i % 2 == 0 else -1.1) * np.cos(q * 0.8 + i)
            path.append(m + [np.sin(f) * (w[0] + size), 0, np.cos(f) * (w[0] + size)])
        web.append(cord(path, 0.0006, 0.0004, sides=5))
    for i in range(12):
        f = 2 * np.pi * i / 12
        web.append(cord([knots[i % 2], trunk + [0.006 * np.cos(f), 0.006 * np.sin(f), 0.004], trunk + [0.005 * np.cos(f + 0.6), 0.005 * np.sin(f + 0.6), 0.016]], 0.0006, 0.0004, sides=5))
    for s in (1, -1):
        for i in range(4):
            web.append(cord([knots[0 if s > 0 else 1], [0.026 * s, 1.056 - 0.003 * i, 0.108 - 0.003 * i], [0.050 * s, 1.045 - 0.004 * i, 0.090 - 0.002 * i]], 0.0006, 0.0004, sides=5))
    side_ = lambda a, y, deep: d.at(np.array([a], float), np.array([y], float), -deep)[0]  # noqa: E731
    first = h[20]
    groin = [
        cord([first + [0.006, -0.004, 0.0], [0.050, 1.030, 0.056], side_(118, 1.000, 0.012), side_(96, 0.978, 0.010), side_(70, 0.952, 0.009), side_(48, 0.925, 0.007), side_(30, 0.905, 0.005), [0.030, 0.890, 0.170]], 0.0013, 0.0007),
        cord([first + [0.006, -0.008, 0.0], [0.050, 1.018, 0.058], side_(112, 0.982, 0.014), side_(90, 0.962, 0.012), side_(66, 0.930, 0.011), side_(46, 0.898, 0.009), [0.050, 0.862, 0.156], [0.026, 0.832, 0.142], [0.022, 0.800, 0.130]], 0.0011, 0.0006),
        *fork([h[21] + [0.006, -0.006, 0.002], [0.040, 0.985, 0.092], [0.050, 0.930, 0.110], [0.054, 0.895, 0.120]], [[[0.050, 0.860, 0.140], [0.032, 0.832, 0.140], [0.024, 0.806, 0.126]], [[0.062, 0.855, 0.138], [0.066, 0.810, 0.146], [0.068, 0.770, 0.144]]], 0.0011, 0.0006),
    ]  # fmt: skip
    n = "nerves"
    return {
        "chain": ("Automatic nerve chain", "Sympathetic trunk", n, merged(*both), "ours 1800"),
        "web": ("Belly nerve network", "Coeliac and aortic plexus, splanchnic nerves", n, merged(*web), "ours 1800"),
        "groin": ("Groin nerves", "Iliohypogastric, ilioinguinal, genitofemoral nerve", n, merged(*groin), "ours pair"),
    }


def leg_nerves(b: Man) -> dict:
    h, g = exits(b, canal(b)), Guide(b)
    fe, gate = "left femur", np.array([0.058, 0.866, 0.030])
    from_ = lambda ks, to: [cord([h[k] + [0.004, -0.006, 0.001], (h[k] + to) / 2 + [0.004, 0, 0.010], to], 0.0012, 0.0013, sides=6) for k in ks]  # noqa: E731
    up, down = gate + [0.0, 0.014, -0.002], gate + [0.006, -0.012, -0.008]
    buttock = [
        *from_((23, 24, 25), up), *fork([gate + [-0.006, 0.010, 0.004], up, [0.078, 0.896, 0.026]], [[[0.104, 0.908, 0.036], [0.124, 0.906, 0.056]], [[0.104, 0.890, 0.038], [0.126, 0.884, 0.062], [0.136, 0.876, 0.090]], [[0.100, 0.922, 0.032]]], 0.0016, 0.0007),
        *from_((24, 25, 26), down), *fork([gate + [0, 0, -0.002], down, [0.072, 0.836, 0.006]], [[[0.074, 0.806, 0.000], [0.070, 0.770, -0.002]], [[0.094, 0.812, 0.004], [0.112, 0.780, 0.014]], [[0.060, 0.846, -0.004], [0.048, 0.856, -0.006]]], 0.0016, 0.0007),
    ]  # fmt: skip
    spine = np.array([0.056, 0.843, 0.036])
    floor = [*from_((26, 27), gate + [-0.004, -0.004, 0]), cord([gate + [-0.004, -0.004, 0], spine + [0.004, 0, -0.006], [0.050, 0.822, 0.042], [0.046, 0.800, 0.054]], 0.0014, 0.0011), *fork([[0.050, 0.822, 0.042], [0.046, 0.800, 0.054]], [[[0.028, 0.794, 0.044], [0.014, 0.796, 0.036]], [[0.036, 0.782, 0.074], [0.020, 0.776, 0.086]], [[0.034, 0.784, 0.086], [0.018, 0.782, 0.104], [0.008, 0.790, 0.118]]], 0.0010, 0.0006)]
    outer_ = [cord([h[21] + [0.006, -0.008, 0.002], [0.058, 0.975, 0.074], [0.092, 0.935, 0.100], [0.122, 0.902, 0.134], [0.128, 0.868, 0.146], *g.by(fe, (0.780,), 0.030, 0.056)], 0.0012, 0.0010), *fork([[0.128, 0.868, 0.146], *g.by(fe, (0.780,), 0.030, 0.056)], [[*g.by(fe, (0.680,), 0.038, 0.046), *g.by(fe, (0.560,), 0.040, 0.036), *g.by(fe, (0.460,), 0.044, 0.026)], [*g.by(fe, (0.700,), 0.044, 0.020), *g.by(fe, (0.600,), 0.050, 0.006)]], 0.0010, 0.0005)]
    behind = [*from_((25, 26, 27), down), cord([down, [0.078, 0.812, 0.000], [0.080, 0.760, -0.008], [0.082, 0.700, -0.004], [0.082, 0.620, 0.004], [0.082, 0.540, 0.014], [0.082, 0.450, 0.026], [0.084, 0.390, 0.020]], 0.0013, 0.0006), *(cord([[0.080, y + 0.03, 0.000 + 0.1 * (0.76 - y) * 0.6], [0.080 + s * 0.022, y - 0.02, 0.002 + 0.1 * (0.76 - y) * 0.6]], 0.0006, 0.0004, sides=6) for y, s in ((0.70, 1), (0.64, -1), (0.58, 1), (0.52, -1)))]
    sv = "left small saphenous vein"
    calf = [cord([[0.080, 0.440, 0.050], [0.086, 0.400, 0.040], *g.by(sv, (0.340, 0.260, 0.180, 0.100, 0.040), 0.005, 0.001), [0.094, 0.004, 0.052], [0.102, -0.022, 0.078], [0.108, -0.040, 0.112], [0.116, -0.052, 0.160]], 0.0012, 0.0006), cord([[0.106, 0.360, 0.052], [0.100, 0.300, 0.036], *g.by(sv, (0.240,), 0.008, 0.001)], 0.0008, 0.0007), *(cord([a, z], 0.0006, 0.0004, sides=6) for a, z in (([0.098, -0.012, 0.062], [0.086, -0.040, 0.040]), ([0.108, -0.040, 0.112], [0.108, -0.056, 0.140])))]
    # the network in which the roots of the lower back join: L1 to L4 on the front, L4 to S3 on the way to the sciatic nerve
    front_, inner_, sit = np.array([0.060, 0.938, 0.074]), np.array([0.044, 0.938, 0.061]), np.array([0.060, 0.862, 0.032])
    root = lambda k, *way: cord([h[k] + [0.002, -0.002, 0.001], h[k] + [0.010, -0.010, 0.001], *way], 0.0019, 0.0019, sides=10)  # noqa: E731
    web = [
        *(root(k, front_ + [-0.003 + 0.0015 * i, 0.016 - 0.005 * i, -0.001], front_) for i, k in enumerate((21, 22, 23))), cord([front_, [0.068, 0.905, 0.082], [0.072, 0.872, 0.102]], 0.0031, 0.0029, sides=14),
        *(cord([h[k] + [0.008, -0.009, 0.0], inner_ + [-0.002, 0.014 - 0.004 * i, -0.001], inner_], 0.0011, 0.0011) for i, k in enumerate((21, 22, 23))), cord([inner_, [0.052, 0.900, 0.063], [0.055, 0.872, 0.076]], 0.0017, 0.0016),
        cord([h[23] + [0.008, -0.009, 0.0], [0.034, 0.915, 0.055], [0.040, 0.902, 0.051]], 0.0014, 0.0016), root(24, [0.036, 0.896, 0.053], [0.046, 0.886, 0.045], sit),
        *(cord([h[k] + [0.003, -0.002, 0.000], (h[k] + sit) / 2 + [0.004, 0, 0.010], sit + [0, 0.002, 0.001]], 0.0021, 0.0023, sides=10) for k in (25, 26, 27)), cord([sit + [-0.002, 0.004, 0.002], sit, [0.072, 0.836, 0.027], [0.084, 0.812, 0.022]], 0.0050, 0.0046, sides=16, flat=0.7),
        cord([h[20] + [0.002, -0.002, 0.001], h[20] + [0.014, -0.010, -0.003], [0.052, 1.014, 0.056]], 0.0014, 0.0012), cord([h[20] + [0.006, -0.006, 0.0], h[21] + [0.008, 0.004, 0.0], h[21] + [0.009, -0.007, 0.0]], 0.0009, 0.0009),
    ]  # fmt: skip
    n = "nerves"
    return {
        "leg_web": ("Leg nerve network", "Lumbar and sacral plexus", n, merged(*web), "ours pair turn=20"),
        "gluteal": ("Buttock nerves", "Superior and inferior gluteal nerve", n, merged(*buttock), "ours pair turn=165"),
        "pudendal": ("Pelvic floor nerve", "Pudendal nerve", n, merged(*floor), "ours pair turn=150"),
        "thigh_skin": ("Outer thigh skin nerve", "Lateral cutaneous nerve of thigh", n, merged(*outer_), "ours pair"),
        "back_skin": ("Back thigh skin nerve", "Posterior cutaneous nerve of thigh", n, merged(*behind), "ours pair turn=170"),
        "sural": ("Calf skin nerve", "Sural nerve", n, merged(*calf), "ours pair turn=170"),
    }


# ---- vessels ----


def head_veins(b: Man) -> dict:
    """The wide veins that lie between the skull and the brain, and the outer vein of the neck."""
    s, mid = EmbreeScene(), np.array([0, 1.550, 0.080])
    v, f = b.get("^(frontal|occipital) bone$|(parietal|temporal) bone$")
    TriangleMesh(s, v[f].astype("f4"))

    def wall(up: float, aside: float, lift: float = 0.0032) -> np.ndarray:
        """On the inside of the skull: `up` degrees from the front over the crown, `aside` degrees to his left."""
        a, z = np.radians(up), np.radians(aside)
        d = np.array([np.sin(z), np.cos(z) * np.sin(a), np.cos(z) * np.cos(a)])
        return mid + d * (s.run(mid[None].astype("f4"), d[None].astype("f4"), query="DISTANCE")[0] - lift)

    top = [wall(a, 0.4) for a in range(-2, 190, 8)]
    meet = np.array([0, 1.528, top[-1][2] + 0.002])
    veins = [cord([*top, meet], 0.0016, 0.0042, "vein", 10, 90)]
    centre = np.array([0, 1.549, 0.050])
    veins += [cord([centre, (centre + meet) / 2 + [0, 0.001, 0], meet], 0.0024, 0.0030, "vein", 10), cord([[0, 1.578, 0.122], [0, 1.590, 0.100], [0, 1.586, 0.072], centre], 0.0011, 0.0018, "vein"), cord([[0, 1.558, 0.074], [0, 1.556, 0.058], centre], 0.0022, 0.0022, "vein")]
    edge = b.get("^tentorium cerebelli$")[0]
    for side in (1, -1):
        rim = []
        for a in np.linspace(172, 108, 8):
            q = edge[edge[:, 0] * side > 0]
            w = np.degrees(np.arctan2(np.abs(q[:, 0]), q[:, 2] - 0.045))
            near = q[np.abs(w - a) < 7]
            far = near[np.argsort(-np.linalg.norm(near[:, [0, 2]] - [0, 0.045], axis=1))[:12]].mean(0) if len(near) else None
            if far is not None:
                rim.append(far)
        veins.append(cord([meet, *rim, [0.0530 * side, 1.508, 0.058], [0.0440 * side, 1.494, 0.062], [0.0340 * side, 1.486, 0.070], [0.0280 * side, 1.480, 0.077]], 0.0036, 0.0040, "vein", 10))
        cave = np.array([0.0110 * side, 1.5270, 0.1060])
        veins += [cord([cave + [0.002 * side, 0, 0.010], cave, cave - [0.001 * side, 0.003, 0.010]], 0.0026, 0.0024, "vein", 8), cord([cave - [0, 0, 0.008], [0.030 * side, 1.518, 0.080], [0.0500 * side, 1.512, 0.062]], 0.0013, 0.0015, "vein"), cord([cave - [0, 0.002, 0.008], [0.018 * side, 1.502, 0.085], [0.0280 * side, 1.484, 0.077]], 0.0014, 0.0016, "vein")]
        for a, z in ((36, 30), (56, 36), (76, 44), (96, 46), (116, 42), (136, 36), (156, 30)):  # over the brain up to the crown
            veins.append(cord([wall(a + 4, side * z, 0.006), wall(a + 2, side * z * 0.65, 0.0055), wall(a, side * z * 0.3, 0.005), wall(a - 3, 0)], 0.0009, 0.0014, "vein", 7))
            veins.append(cord([wall(a + 14, side * (z + 8), 0.007), wall(a + 7, side * z * 0.8, 0.006), wall(a + 2, side * z * 0.55, 0.0055)], 0.0006, 0.0010, "vein", 6))
    neck = [cord([[0.0530, 1.492, 0.0920], [0.0540, 1.466, 0.0900], [0.0560, 1.436, 0.0900], [0.0540, 1.405, 0.0940], [0.0500, 1.376, 0.1000], [0.0470, 1.352, 0.1080], [0.0460, 1.340, 0.1130]], 0.0018, 0.0026, "vein", 10), cord([[0.0480, 1.446, 0.1140], [0.0520, 1.438, 0.1020], [0.0560, 1.430, 0.0905]], 0.0014, 0.0016, "vein"), cord([[0.0600, 1.480, 0.0660], [0.0590, 1.462, 0.0740], [0.0560, 1.440, 0.0890]], 0.0011, 0.0014, "vein")]
    return {
        "sinuses": ("Brain veins", "Dural venous sinuses and cerebral veins", "vessels", merged(*veins), "ours turn=50 1500"),
        "outer_neck": ("Outer neck vein", "External jugular vein", "vessels", merged(*neck), "ours pair"),
    }


def ovary_vessels(b: Man) -> dict:
    """Behind the belly they run as in the man, so that far they are his measured ones. Over the brim of the pelvis they are ours."""
    g, to, out = Guide(b), her_pelvis(b), {}
    for s in ("left", "right"):
        ovary = to(b.atlas("f", f"VH_F_{s}_ovary")[0])
        goal, sign = (ovary.min(0) + ovary.max(0)) / 2, 1 if s == "left" else -1
        for kind, thick, off in (("artery", 0.0012, 0.0), ("vein", 0.0019, 0.0035)):
            v = b.get(f"^{s} testicular {kind}$")[0]
            top = v[v[:, 1] > v[:, 1].max() - 0.004].mean(0)
            way = [top, *(g.at(f"{s} testicular {kind}", y)[0] for y in (1.005, 0.985, 0.965, 0.945))]
            brim = np.array([0.052 * sign + off * sign, 0.915, 0.098])
            path = [*way, brim, np.array([goal[0] + 0.008 * sign, goal[1] + 0.022, goal[2] + 0.004]), goal + [0.003 * sign, 0.004, 0]]
            twigs = [cord([path[-2], goal + d], thick * 0.6, thick * 0.4, kind, 6) for d in ([0, 0.010, 0.004], [-0.002 * sign, -0.008, 0.002], [0, 0.002, -0.005])]
            out[f"ovary_{kind}_{s[0]}"] = (f"Ovary {kind}", f"Ovarian {kind}", "vessels", merged(cord(path, thick, thick * 0.8, kind, 10), *twigs), f"ours her {s} 500")
    return out
