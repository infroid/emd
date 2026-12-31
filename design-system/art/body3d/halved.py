"""His head cut through the middle, pale, with nose, soft palate and throat in colour. Bones, teeth, tongue and gristle of the cut are measured, the hollow
rooms between them and the shells of the nose are drawn by us.
"""

import clay3d as clay
import numpy as np
from clay3d import ramp
from face import calm_head
from matplotlib.path import Path as Outline
from organs import Made, Man, merged
from scipy.ndimage import map_coordinates
from shapes import blob, lumps, melt, net, rod, tint
from wires import Head

LOW, STEP, MANY = np.array([1.360, 0.055]), 0.0005, (460, 300)  # the plane of the cut: up, to the front
CUT = (  # what is measured there, how far it stands out, its colour
    ("^(frontal|occipital|sphenoid|ethmoid) bone$|vertebra|atlas|^axis$|(nasal|palatine) bone$|maxilla|mandible|hyoid bone", 0.0012, "bone"),
    ("tooth", 0.0016, "tooth"), ("^tongue$|genioglossus", 0.0007, "resting"), ("(thyroid|cricoid|arytenoid|corniculate) cartilage", 0.0012, "cartilage"), ("intervertebral", 0.0006, "cartilage"),
)  # fmt: skip
ROOMS = {  # millimetres to the front, millimetres up from 1.4 m; half its width by height
    "nose": ([(127, 82), (127, 104), (134, 108), (136, 126), (141, 131), (160, 131), (170, 122), (181, 109), (189, 97), (190, 90), (186, 84), (178, 82.5)], [(82, 14.5), (100, 14.0), (112, 10.5), (131, 5.5)]),
    "back": ([(101, 101), (98.5, 92), (99, 82), (99.5, 72), (99, 60), (97, 45), (94, 28), (92, 14), (90.5, 2), (89, -14), (86, -40), (89, -40), (92, -14), (93.5, 2), (94.5, 6), (99, 10), (103, 8), (108, 12), (109.6, 26), (109.0, 38), (110.2, 39.5), (112.4, 31), (113.6, 30), (112, 40), (111.0, 48), (112.6, 55), (113, 58), (109.4, 55.6), (107.0, 56.5), (107.6, 60), (111, 70), (118, 78), (128, 82.5), (128, 103), (116, 101)], [(-40, 5), (0, 9), (12, 15), (40, 17), (60, 16), (75, 14), (90, 13.5), (101, 9)]),
    "mouth": ([(111, 57), (113, 62), (120, 66), (129, 69.6), (140, 70.2), (152, 68.6), (162, 64.6), (170, 58), (171, 52), (165.5, 50), (164, 46), (168, 46.5), (174, 53), (175.5, 61), (168, 68.5), (158, 73.5), (146, 75), (130, 74.6), (119, 69), (113, 62.5)], [(46, 13), (60, 20), (75, 17)]),
    "voice": ([(97, -40), (97, -14), (97.5, 0), (98, 8), (103, 9), (108, 13), (113, 12), (114.6, 6.5), (113, -2), (110, -14), (110, -40)], [(-40, 8), (-2, 7.5), (1, 5), (2.6, 1.2), (3.4, 1.2), (5.2, 5.6), (7.4, 2.8), (13, 7.5)]),
}  # fmt: skip
PALATE = [(129, 83), (129, 74.5), (119, 69.5), (112, 63), (109.6, 56.6), (107.4, 56.6), (107.4, 60), (110, 69.5), (117, 78)]
SHELLS = [([(172, 91), (158, 91.5), (142, 90.5), (131, 91.5)], 4.4), ([(166, 104.5), (153, 104), (141, 102), (131.5, 101.5)], 3.8), ([(154, 118), (146, 116.5), (138, 113.5)], 2.6)]


def outline(points) -> np.ndarray:
    """The way from every point of the cut to the outline, below 0 inside it."""
    q = np.array(points, float)[:, ::-1] / 1000 + [1.4, 0]
    q = np.concatenate([q, q[:1]])
    for _ in range(3):  # round corners
        a, z = q[:-1], q[1:]
        q = np.stack([a * 0.75 + z * 0.25, a * 0.25 + z * 0.75], 1).reshape(-1, 2)
        q = np.concatenate([q, q[:1]])
    p = np.stack(np.meshgrid(*(np.arange(n) * STEP + LOW[k] for k, n in enumerate(MANY)), indexing="ij"), -1).reshape(-1, 2)
    far = np.full(len(p), 1.0)
    for a, z in zip(q[:-1], q[1:]):
        d = z - a
        t = np.clip((p - a) @ d / max(d @ d, 1e-15), 0, 1)
        far = np.minimum(far, np.hypot(*(p - a - t[:, None] * d).T))
    return np.where(Outline(q).contains_points(p), -far, far).reshape(MANY)


def seen(plane: np.ndarray, p: np.ndarray) -> np.ndarray:
    return map_coordinates(plane, ((p[:, 1:] - LOW) / STEP).T, order=1, mode="nearest")


def half_head(b: Man) -> dict:
    space = (np.array([-0.0010, *LOW]), (8, *MANY))
    planes = [(clay.form(*b.get(w), STEP, 0.0, 0.5, space, 0.0).phi[4], h, colour) for w, h, colour in CUT]
    rooms = {k: (outline(points), np.array(wide) / 1000 + [1.4, 0]) for k, (points, wide) in ROOMS.items()}
    soft = outline(PALATE)
    calm = calm_head(b)
    main = calm.v[:, 1] > -9
    whole = clay.form(calm.v[main], calm.f, 0.0016, 0.0, 1.0, (np.array([-0.09, 1.36, -0.03]), (114, 160, 150)), 0.004)

    def hollow(p: np.ndarray) -> dict:
        return {k: -melt(-seen(plane, p), wide_at(p, wide) - np.abs(p[:, 0]), 0.004) for k, (plane, wide) in rooms.items()}

    def wide_at(p, wide):
        return np.interp(p[:, 1], wide[:, 0], wide[:, 1])

    def shells(p: np.ndarray) -> np.ndarray:
        out = np.full(len(p), 1.0)
        for path, hang in SHELLS:
            hang /= 1000
            q = np.array([[0, y / 1000 + 1.4, z / 1000] for z, y in path])
            q[:, 0] = np.interp(q[:, 1], *rooms["nose"][1].T) - hang * 1.15
            t = np.linspace(0, 1, 9) * (len(q) - 1)
            q = np.stack([np.interp(t, np.arange(len(q)), q[:, k]) for k in range(3)], 1)
            thick = hang * (0.55 + 0.45 * np.sin(np.linspace(0.35, np.pi - 0.25, 9)))
            one = np.full(len(p), 1.0)
            for a, z, ra, rz in zip(q[:-1], q[1:], thick[:-1], thick[1:]):
                lip = rod(p, a - [0, hang * 0.55, 0], z - [0, hang * 0.55, 0], ra * 0.78, rz * 0.78)
                root = rod(p, a + [hang * 1.3, hang * 0.5, 0], z + [hang * 1.3, hang * 0.5, 0], ra * 0.55, rz * 0.55)
                mid = rod(p, a + [hang * 0.3, hang * 0.25, 0], z + [hang * 0.3, hang * 0.25, 0], ra * 0.6, rz * 0.6)
                one = np.minimum(one, melt(melt(lip, mid, 0.0025), root, 0.0025))
            out = np.minimum(out, one)
        return out

    def body(p: np.ndarray) -> np.ndarray:
        q = p.copy()
        q[:, 1] = np.maximum(q[:, 1], 1.4135)  # the neck goes on
        d = whole.at(q) - 0.0062
        stand = np.zeros(len(p))
        for plane, h, _ in planes:
            stand = np.maximum(stand, h * ramp(0.0003, -0.0003, seen(plane, p)))
        stand = np.maximum(stand, 0.0014 * ramp(0.0004, -0.0004, seen(soft, p)))
        air = np.minimum.reduce(list(hollow(p).values()))
        air = np.maximum(air, -shells(p))
        air = np.maximum(air, -np.maximum(seen(soft, p), p[:, 0] - 0.0150))
        edge = np.maximum.reduce([1.3705 - p[:, 1], p[:, 1] - 1.5520, 0.0640 - p[:, 2]])
        return np.maximum.reduce([d, 0.0024 - stand - p[:, 0], -air, edge])

    face = blob(body, lambda p: np.repeat(tint("resting")[None], len(p), 0), [0.0005, 1.370, 0.063], [0.078, 1.553, 0.203], 0.00080, 40000, soft=0.55)
    v, wall = face.v, face.n[:, 0] < -0.55
    flat = wall & (v[:, 0] < 0.0027)
    c = face.c
    for plane, _, colour in planes:
        c[flat & (seen(plane, v) < 0.0002)] = tint(colour)
    near = hollow(v)
    name = np.array(list(near))[np.argmin(np.stack(list(near.values())), 0)]
    inside = ~flat & (np.minimum.reduce(list(near.values())) < 0.0016) & (v[:, 0] < 0.026)
    shell, veil = shells(v) < 0.0010, (seen(soft, v) < 0.0008) & (v[:, 0] < 0.0170)
    out = {}
    for key, plain, medical, turn in (("nose_in", "Inside of the nose", "Nasal cavity, conchae", -76), ("throat", "Throat", "Pharynx", -76), ("palate", "Soft palate", "Soft palate and uvula", -76)):
        mine = c.copy()
        if key == "nose_in":
            mine[((inside & (name == "nose")) | (shell & ~flat)) & ~veil] = tint("lining")
        elif key == "throat":
            mine[inside & (name == "back") & ~shell] = tint("lining")
            mine[inside & (name == "back") & (v[:, 0] > 0.0095) & (np.abs(v[:, 1] - 1.4900) < 0.0030) & (np.abs(v[:, 2] - 0.1130) < 0.0030)] = tint("canal")  # the way to the ear
        else:
            mine[veil] = tint("gum")
        out[key] = (plain, medical, "organs", net(face.v, face.f, mine, face.n), f"ours hidden turn={turn}")
    return out


def rooms(b: Man) -> dict:
    """The air rooms, laid on the calm face where they lie behind it: in the brow, beside the root of the nose, in the cheeks."""
    head, parts = Head(b), []
    for s in (1, -1):
        at = lambda x, y, lift=-0.0022: head.on([[x * s / 1000, 1.4 + (y + i) / 1000, 0.17] for i in (0, 0.5, 1)], lift)[0]  # noqa: B023, E731
        parts += [
            lumps([(at(7, 146), at(19, 150), 0.0062, 0.0050, "canal"), (at(8, 157), at(13, 160), 0.0056, 0.0040, "canal")], 0.006, 0.0008, 1500),
            lumps([(at(30, 96), at(28, 86), 0.0105, 0.0075, "canal"), (at(24, 101), at(41, 100), 0.0070, 0.0050, "canal")], 0.008, 0.0009, 2000),
            lumps([(at(12.5 + 3 * (i % 2), 126 - 6.2 * i, -0.0008), at(13.0 + 3 * (i % 2), 125 - 6.2 * i, -0.0008), 0.0034, 0.0034, "sweat") for i in range(4)], 0.0006, 0.0005, 1500),
        ]  # fmt: skip
    return {"rooms": ("Air rooms of the face", "Paranasal sinuses", "organs", merged(head.net, *parts), "ours hidden turn=22")}


__all__ = ["Made", "half_head", "rooms"]
