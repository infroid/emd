"""Nets and rays: what one sees from where."""

import numpy as np
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene


def normals(v, f):
    each = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    n = np.zeros_like(v)
    for k in range(3):
        np.add.at(n, f[:, k], each)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-20)


def scene(v, f):
    s = EmbreeScene()
    return s, TriangleMesh(s, v[f].astype("f4"))


def cast(s, o, d):
    """Triangle (-1: none), how far, and where on the triangle."""
    r = s.run(o.astype("f4"), d.astype("f4"), output=True)
    return r["primID"], r["tfar"], r["u"], r["v"]


def ortho(turn, w, h, half, mid=(0, 0, 0), far=5.0):
    """Rays straight ahead, one for each dot. Turn 0 looks at the front, `half` is half the height that is seen."""
    a = np.radians(turn)
    right, ahead, up = np.array([np.cos(a), 0, -np.sin(a)]), np.array([-np.sin(a), 0, -np.cos(a)]), np.array([0, 1, 0])
    y, x = np.meshgrid(half - (np.arange(h) + 0.5) / h * 2 * half, ((np.arange(w) + 0.5) / w * 2 - 1) * half * w / h, indexing="ij")
    o = np.asarray(mid)[None] + x.reshape(-1, 1) * right + y.reshape(-1, 1) * up - ahead * far
    return o, np.broadcast_to(ahead, o.shape).copy()


def clay(v, f, turn, w=500, h=900, half=1.05, mid=(0, 0, 0), n=None, s=None, col=None):
    """The net as a figure of clay in the light of the studio, grey or in its colours."""
    n = normals(v, f) if n is None else n
    s = s or scene(v, f)
    o, d = ortho(turn, w * 2, h * 2, half, mid)
    k, _, a, b = cast(s[0], o, d)
    hit, q = k >= 0, f[np.maximum(k, 0)]
    mix = lambda x: x[q[:, 0]] * (1 - a - b)[:, None] + x[q[:, 1]] * a[:, None] + x[q[:, 2]] * b[:, None]  # noqa: E731
    m = mix(n)
    m /= np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-9)
    an = np.radians(turn)
    m = m @ np.array([[np.cos(an), 0, -np.sin(an)], [0, 1, 0], [np.sin(an), 0, np.cos(an)]]).T
    light, edge = np.clip(m @ np.array([-0.45, 0.62, 0.64]) * 0.5 + 0.5, 0, 1) ** 1.5, np.clip(1 - np.abs(m[:, 2]), 0, 1)
    img = (np.array([0.82, 0.78, 0.76]) if col is None else mix(col)) * (0.25 + 0.85 * light)[:, None] + 0.15 * edge[:, None] ** 3
    img[~hit] = 1
    return (np.clip(img, 0, 1).reshape(h, 2, w, 2, 3).mean((1, 3)) * 255).astype("u1")
