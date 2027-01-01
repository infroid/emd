"""The inner ear: hall, snail and three balance rings. No free model has it, so it is ours, laid out by published measurements.

Millimetres from the middle of the hall, in the left ear: x to the left, y up, z to the front. README.md and docs/findings/body-accuracy.md
name the papers. How the three rings stand and lie to each other: 44 ears (Della Santina 2005). Their radii: 34 ears (Bradshaw 2010). The snail: 73 casts
(Erixon 2009) and 108 casts (Pietsch 2022). Where its axis points is from the textbook.
"""

import numpy as np
from organs import Made
from scipy.spatial import cKDTree
from shapes import blob, melt, tint

FRONT = np.array([0.6, 4.6, -0.4])  # the middle of the front ring; those of the others lie as far from it as measured
RINGS = {  # middle, the way its plane looks, radius of its middle line, the way to the end that is swollen
    "front": (FRONT, (0.784, -0.175, -0.586), 3.4, (0.4, 0, 1)),
    "back": (FRONT + [0.4, -4.6, -3.5], (-0.663, -0.269, -0.690), 3.3, (0, -1, 0)),
    "level": (FRONT + [2.5, -3.7, -0.2], (-0.038, 0.940, -0.321), 2.7, (0, 0, 1)),
}
HALL = np.array([1.7, 2.5, 2.3])  # half its size
TUBE, SWOLLEN = 0.52, 0.98
AXIS = np.array([0.62, -0.22, 0.75]) / np.linalg.norm([0.62, -0.22, 0.75])  # of the snail, from its foot to its tip
TURNS, WIDE, HIGH = 2.6, 4.35, 3.4  # radius of the first turn and rise of the middle line
START = np.array([-0.3, -2.0, 1.3])


def circle(name: str, many: int = 240) -> np.ndarray:
    middle, n, r, _ = RINGS[name]
    n = np.array(n) / np.linalg.norm(n)
    a = np.cross(n, [0.3, 0.5, 0.8])
    a /= np.linalg.norm(a)
    t = np.linspace(0, 2 * np.pi, many, endpoint=False)[:, None]
    return middle + r * (np.cos(t) * a + np.sin(t) * np.cross(n, a))


def hall(p: np.ndarray) -> np.ndarray:
    k = np.linalg.norm(p / HALL, axis=1)
    return (k - 1) * np.minimum(HALL.min(), np.linalg.norm(p, axis=1) / np.maximum(k, 1e-6))


def swelling(name: str) -> np.ndarray:
    """Just outside the hall, at the end of the ring that points this way."""
    c = circle(name)
    near = c[np.abs(hall(c) - 0.9) < 0.12]
    return near[(near @ np.array(RINGS[name][3])).argmax()]


def snail() -> tuple[np.ndarray, np.ndarray]:
    """The middle line of the snail and how thick it is there. In the left ear, seen from the tip, it first runs forward below, then up."""
    back = np.array([0, 0, -1.0]) - AXIS * -AXIS[2]
    back /= np.linalg.norm(back)
    down = np.cross(AXIS, back)
    down *= -np.sign(down[1])
    t = np.linspace(0, 1, 260)
    a, r = 2 * np.pi * TURNS * t, WIDE * np.exp(-1.95 * t)
    way = START - WIDE * back + (np.cos(a) * r)[:, None] * back + (np.sin(a) * r)[:, None] * down + (HIGH * t)[:, None] * AXIS
    return way, 1.08 - 0.52 * t


def fields(p: np.ndarray) -> np.ndarray:
    """How far each place is from the skin of: snail, hall, front, back and level ring. Below 0 it lies inside."""
    way, thick = snail()
    d, i = cKDTree(way).query(p)
    out = [d - thick[i], hall(p)]
    for name in RINGS:
        ring = cKDTree(circle(name)).query(p)[0] - TUBE
        out.append(melt(ring, np.linalg.norm(p - swelling(name), axis=1) - SWOLLEN, 0.5))
    return np.stack(out, 1)


def labyrinth(at: np.ndarray, side: int, many: int, step: float = 0.13) -> Made:
    """`at` is the middle of the hall in the man, in metres. `side` is 1 for the left ear."""

    def phi(p: np.ndarray) -> np.ndarray:
        f = fields(p)
        d = f[:, 1]
        for k in (2, 3, 4, 0):
            d = melt(d, f[:, k], 0.45)
        return d

    def paint(p: np.ndarray) -> np.ndarray:
        f = fields(p)
        w = np.clip(0.5 + (f[:, 1:].min(1) - f[:, 0]) / 0.3, 0, 1)[:, None]
        return tint("cochlea") * w + tint("canal") * (1 - w)

    m = blob(phi, paint, (-11, -9, -8), (9, 11, 13), step, many, soft=0.5)
    m.v = m.v / 1000 * [side, 1, 1] + at
    m.n = m.n * [side, 1, 1]
    m.f = m.f[:, ::side]
    return m
