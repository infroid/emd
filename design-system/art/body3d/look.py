"""Draws the body without a phone, with the same sums as the app (clay.fmat, skin.fmat). For judging a model, and for the small pictures of
the views in the app.

    python -I look.py <work> sheet <to.png> [f|m]     all views from the front, the side and the back
    python -I look.py <work> tabs <folder>            the pictures on the keys
"""

import sys
from pathlib import Path

import numpy as np
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from PIL import Image

KEY = np.array([-0.451, 0.621, 0.641])
BACK = np.array([0.838, -0.270, 0.473])
SHEET = np.array([0.941, 0.941, 0.953])
VIEWS = {
    "skin": ((), (0, 0, 0)), "muscles": (("muscles", "bones"), (0, 0, 1)), "bones": (("bones",), (0, 1, 0)), "organs": (("organs",), (1, 0, 0)),
    "vessels": (("vessels",), (0, 1, 0)), "nerves": (("nerves",), (0, 1, 0)),
}  # fmt: skip


def to_screen(x):
    x = np.clip(x, 0, 1)
    return np.where(x <= 0.0031308, x * 12.92, 1.055 * x ** (1 / 2.4) - 0.055)


def to_linear(x):
    x = np.asarray(x, float)
    return np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4)


def light(c, n, w, a):
    """c colour, n way out, w line of sight, a shade. The sums of clay.fmat."""
    ln = np.clip((n @ KEY) * 0.5 + 0.5, 0, 1)[:, None] ** 1.35
    back = np.clip(n @ BACK, 0, 1)[:, None] ** 2
    edge = np.clip(1 + (n * w).sum(1), 0, 1)[:, None]
    h = KEY - w
    h /= np.linalg.norm(h, axis=1, keepdims=True)
    shine = np.clip((n * h).sum(1), 0, 1)[:, None]
    glow = (ln * (1 - ln) * 4) ** 2
    a = a[:, None]
    sums = np.array([0.50, 0.44, 0.50]) * (1 - ln) + np.array([1.12, 1.09, 1.06]) * ln + np.array([0.12, 0.10, 0.17]) * back + np.array([0.10, 0.05, 0.04]) * glow
    dark = a + (1 - a) * (0.30 + 0.40 * c / np.maximum(c.max(1, keepdims=True), 1e-4))
    return c * sums * dark + (0.05 * shine**7 + 0.10 * shine**40 + np.array([0.10, 0.09, 0.11]) * edge**3) * a


def cleared(x, marks, window):
    """How clear the person is at each place `x`: when one looks at the organs, when all but the face is glass, when the muscles show."""
    ramp = lambda a, b, t: (lambda q: q * q * (3 - 2 * q))(np.clip((t - a) / (b - a), 0, 1))  # noqa: E731
    hip, side, arm, neck, eye, front = window
    stays, _, cloth, no_edge = marks.T
    crown = ramp(eye + 0.018, eye + 0.040, x[:, 1] + 0.10 * np.clip(front - 0.05 - x[:, 2], 0, 0.2))
    glass = np.where(no_edge > 0.5, 1, np.where(stays > 0.5, 0, 1 - ramp(neck - 0.02, neck + 0.02, x[:, 1]) * (1 - crown)))
    trunk = ramp(hip - 0.10, hip, x[:, 1]) * (1 - ramp(0, 0.035, np.abs(x[:, 0]) - side - np.clip(arm - x[:, 1], 0, 1) * 0.05))
    trunk = np.where(no_edge > 0.5, np.minimum(ramp(0.15, 0.55, trunk) * 1.25, 1), trunk)
    bare = np.where(cloth > 0.5, 1, np.where((no_edge > 0.5) | (stays > 0.5), 0, 1 - ramp(neck - 0.040, neck - 0.008, x[:, 1])))
    return np.stack([trunk * glass, glass, bare], 1)


def view(work: Path, sex: str, name: str, turn=0.0, middle=0.9, half=0.95, size=(420, 820), q=2, ground=SHEET, clear=False):
    nets, mask = VIEWS[name]
    w, h = size[0] * q, size[1] * q
    a = np.radians(turn)
    m = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
    far = half / np.tan(np.radians(11))
    y, x = np.meshgrid(np.linspace(half, -half, h), np.linspace(-half, half, w) * w / h, indexing="ij")
    d = np.stack([x.ravel(), y.ravel(), np.full(w * h, -far)], 1)
    d /= np.linalg.norm(d, axis=1, keepdims=True)
    img, full, near = np.repeat(to_linear(ground)[None], w * h, 0), np.zeros(w * h), np.full(w * h, 1e9)

    def cast(o, start):
        t = ((o["v"] - [0, middle, 0.055]) @ m.T).astype("f4")
        s = EmbreeScene()
        TriangleMesh(s, t[o["f"]])
        r = s.run((np.array([0, 0, far]) + d * start[:, None]).astype("f4"), d.astype("f4"), output=True)
        k, u, v = r["primID"], r["u"][:, None], r["v"][:, None]
        hit = k >= 0
        f = o["f"][np.maximum(k, 0)]
        mix = lambda x: x[f[:, 0]] * (1 - u - v) + x[f[:, 1]] * u + x[f[:, 2]] * v  # noqa: E731
        n = mix(o["n"]) @ m.T
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
        n = np.where(((n * d).sum(1) > 0)[:, None], -n, n)
        return hit, r["tfar"] + start, n, mix(o["c"]), mix(o["a"][:, None])[:, 0], (mix(o["m"]), mix(o["v"])) if "m" in o else None

    for k in nets:
        o = dict(np.load(work / f"out_{sex}_{k}.npz"))
        if k == "organs":  # the last part is only shown when asked for
            o["f"] = o["f"][: int(o["shown"])]
        hit, t, n, c, s, _ = cast(o, np.zeros(w * h))
        hit &= t < near
        img[hit], near[hit], full[hit] = light(c, n, d, s)[hit], t[hit], 1
    # The person over it: the sheets of cleared skin and cloth, the nearest first.
    o, start = dict(np.load(work / f"out_{sex}_person.npz")), np.zeros(w * h)
    left, over = np.ones((w * h, 1)), np.zeros((w * h, 3))
    for _ in range(9):
        hit, t, n, c, s, mk = cast(o, start)
        hit &= t < near
        mk, place = mk
        gone = np.clip(cleared(place, mk, o["window"]) @ np.array(mask), 0, 1)
        edge = 1 - np.clip(-(n * d).sum(1), 0, 1)
        rim = (0.09 + 0.80 * edge**2) * (1 - mk[:, 3]) * (1 - np.clip(mk[:, 2] * mask[2], 0, 1))
        al = np.where(hit, 1 - gone * (1 - rim), 0)[:, None]
        col = light(c, n, d, s)
        col = col * (1 - gone[:, None] * 0.45) + np.array([0.93, 0.78, 0.68]) * gone[:, None] * 0.45
        over += left * al * col
        left = left * (1 - al)
        start = np.where(hit, t + 1e-4, start + 1e6)
    img = img * left + over
    full = 1 - (1 - full) * left[:, 0]
    out = to_screen(img).reshape(size[1], q, size[0], q, 3).mean((1, 3))
    if clear:
        out = np.concatenate([out, full.reshape(size[1], q, size[0], q).mean((1, 3))[..., None]], 2)
    return (out * 255 + 0.5).astype("u1")


if __name__ == "__main__":
    work, what, to = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
    if what == "sheet":
        tall = {"f": 1.765, "m": 1.853}
        for sex in sys.argv[4:] or ["f"]:
            rows = [np.concatenate([view(work, sex, k, t, tall[sex] / 2, tall[sex] * 0.53, (300, 620), 2) for k in VIEWS], 1) for t in (0, 50, 180)]
            Image.fromarray(np.concatenate(rows)).save(to.with_name(f"{to.stem}_{sex}.png"))
    else:
        to.mkdir(parents=True, exist_ok=True)
        for sex, tall in (("f", 1.765), ("m", 1.853)):
            for k in VIEWS:
                Image.fromarray(view(work, sex, k, 0, tall * 0.845, tall * 0.165, (168, 168), 3, clear=True)).save(to / f"{sex}_{k}.webp", quality=86, method=6)
