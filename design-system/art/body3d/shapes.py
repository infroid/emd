"""Tools for drawing parts by hand in the measured man's space: soft lumps, flat sheets between two faces, bodies of revolution, and maps of a surface."""

from collections.abc import Callable

import clay3d as clay
import numpy as np
from clay3d import linear, ramp
from layers import ways
from organs import TISSUE, Made, Man, pipe, round_
from scipy.interpolate import CubicSpline
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates

PALE, RED = linear("#FBEFE2"), linear("#F4AC9E")  # a muscle where it becomes its tendon, and in its middle


def tint(name: str) -> np.ndarray:
    return linear(TISSUE[name])


def flesh(t: np.ndarray) -> np.ndarray:
    return PALE + (RED - PALE) * np.clip(t, 0, 1).reshape(-1, 1)


def net(v: np.ndarray, f: np.ndarray, c: np.ndarray, n: np.ndarray | None = None) -> Made:
    m = Made.__new__(Made)
    m.v, m.f, m.c = v, f, np.broadcast_to(c, v.shape).copy()
    m.n = ways(v, f) if n is None else n
    return m


def leaf(outer: np.ndarray, inner: np.ndarray, c: np.ndarray, ring: bool = False) -> Made:
    """A sheet between two grids of points. With `ring` its second direction runs round and closes."""
    n, m = outer.shape[:2]
    v = np.concatenate([outer.reshape(-1, 3), inner.reshape(-1, 3)])
    i, j = np.meshgrid(np.arange(n - 1), np.arange(m if ring else m - 1), indexing="ij")
    k = (j + 1) % m
    q = np.stack([i * m + j, (i + 1) * m + j, (i + 1) * m + k, i * m + k], -1).reshape(-1, 4)
    if ring:
        a = np.arange(m)
        side = [np.stack([a, (a + 1) % m, (a + 1) % m + n * m, a + n * m], 1), np.stack([a + (n - 1) * m, (a + 1) % m + (n - 1) * m, (a + 1) % m + (2 * n - 1) * m, a + (2 * n - 1) * m], 1)[:, ::-1]]
    else:
        rim = np.r_[np.arange(m), np.arange(1, n) * m + m - 1, (n - 1) * m + np.arange(m - 2, -1, -1), np.arange(n - 2, 0, -1) * m]
        side = [np.stack([rim, np.roll(rim, -1), np.roll(rim, -1) + n * m, rim + n * m], 1)]
    q = np.concatenate([q, q[:, ::-1] + n * m, *side])
    f = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    p = v - v.mean(0)
    if np.einsum("ij,ij->", p[f[:, 0]], np.cross(p[f[:, 1]], p[f[:, 2]])) < 0:
        f = f[:, ::-1]
    c = np.broadcast_to(c, (n * m, 3))
    return net(v, f, np.concatenate([c, c]))


def blob(phi: Callable, paint: Callable, low, high, step: float, many: int, islands: bool = False, soft: float = 0.6) -> Made:
    """The solid where phi(points) < 0, coloured by paint(points)."""
    low, high = np.array(low) - 4 * step, np.array(high) + 4 * step
    shape = tuple(np.ceil((high - low) / step).astype(int) + 1)
    p = np.stack(np.meshgrid(*(np.arange(n) * step + low[k] for k, n in enumerate(shape)), indexing="ij"), -1)
    x = clay.Form(gaussian_filter(phi(p.reshape(-1, 3)).reshape(shape), soft), low, step)
    v, f = clay.skin(x, many, 0.0, islands)
    return net(v, f, paint(v), x.normal(v))


def melt(a: np.ndarray, b: np.ndarray, r: float) -> np.ndarray:
    h = np.clip(0.5 + 0.5 * (b - a) / r, 0, 1)
    return b * (1 - h) + a * h - r * h * (1 - h)


def rod(p: np.ndarray, a, z, ra: float, rz: float) -> np.ndarray:
    """How far points are from a rod with round ends."""
    a, z = np.array(a, float), np.array(z, float)
    t = np.clip((p - a) @ (z - a) / max((z - a) @ (z - a), 1e-12), 0, 1)
    return np.linalg.norm(p - a - t[:, None] * (z - a), axis=1) - (ra + (rz - ra) * t)


def lumps(rods: list, round_by: float, step: float, many: int, islands: bool = False) -> Made:
    """Rods and balls melted into one. Each is (from, to, radius there, radius here, colour name)."""
    ends = np.array([[*a, r] for a, _, r, _, _ in rods] + [[*z, r] for _, z, _, r, _ in rods])
    low, high = (ends[:, :3] - ends[:, 3:]).min(0) - round_by, (ends[:, :3] + ends[:, 3:]).max(0) + round_by

    def phi(p):
        d = rod(p, *rods[0][:4])
        for r in rods[1:]:
            d = melt(d, rod(p, *r[:4]), round_by)
        return d

    def paint(p):
        d = np.stack([rod(p, *r[:4]) for r in rods], 1)
        w = np.exp(-(d - d.min(1, keepdims=True)) / max(step, 1e-6))
        return (w / w.sum(1, keepdims=True)) @ np.array([tint(r[4]) for r in rods])

    return blob(phi, paint, low, high, step, many, islands)


def line(points, many: int) -> np.ndarray:
    return round_(np.array(points, float), many)


def cord(points, thick0: float, thick1: float, colour: str = "nerve", sides: int = 8, many: int = 0, flat: float = 1.0, belly: float = 0.0) -> Made:
    """A round cord along points. `belly` makes its middle thicker by so much."""
    p = np.array(points, float)
    n = many or int(np.clip(np.linalg.norm(np.diff(p, axis=0), axis=1).sum() / 0.0035, 10, 60))
    t = np.linspace(0, 1, n)
    return pipe(round_(p, n), thick0 + (thick1 - thick0) * t + belly * np.sin(np.pi * t) ** 0.8, colour, sides, flat)


def spindle(points, thick: float, end: float = 0.3, flat: float = 0.55, sides: int = 20, many: int = 30) -> Made:
    """A muscle with a full belly and pale ends."""
    t = np.linspace(0, 1, many)
    r = thick * (end + (1 - end) * np.sin(np.pi * t) ** 0.7)
    m = pipe(round_(np.array(points, float), many), r, "tendon", sides, flat)
    along = np.r_[np.repeat(t, sides), 0, 1] if len(m.v) == many * sides + 2 else np.repeat(t, len(m.v) // many + 1)[: len(m.v)]
    m.c = flesh(ramp(0.02, 0.2, along) * ramp(0.02, 0.2, 1 - along))
    return m


def turned(profile, middle, axis, zero, colour, start: float = 0.0, end: float = 360.0, many: int = 48) -> Made:
    """A body of revolution: profile points (away from the axis, along it), turned from `start` to `end` degrees, counted from the way `zero`."""
    q = np.array(profile, float)
    axis = np.array(axis, float) / np.linalg.norm(axis)
    u = np.array(zero, float) - axis * (np.array(zero, float) @ axis)
    u /= np.linalg.norm(u)
    w = np.cross(axis, u)
    full = end - start >= 359.9
    a = np.radians(np.linspace(start, end, many, endpoint=not full))
    v = np.array(middle, float) + q[:, 1][:, None, None] * axis + q[:, 0][:, None, None] * (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w)[None]
    n, m = v.shape[:2]
    i, j = np.meshgrid(np.arange(n - 1), np.arange(m if full else m - 1), indexing="ij")
    k = (j + 1) % m
    s = np.stack([i * m + j, (i + 1) * m + j, (i + 1) * m + k, i * m + k], -1).reshape(-1, 4)
    f = np.concatenate([s[:, [0, 1, 2]], s[:, [0, 2, 3]]])
    f = f[(np.ptp(v.reshape(-1, 3)[f], axis=1) > 0).any(1)]
    c = tint(colour) if isinstance(colour, str) else np.repeat(np.array(colour), m, 0)
    return net(v.reshape(-1, 3), f, c)


class Front:
    """The face seen from the front: how far forward the skin lies at each x and y, without mouth, nostrils and eye slits."""

    def __init__(self, b: Man, words: str = "^skin$", box=(-0.082, 0.082, 1.38, 1.635), melted: float = 0.0022) -> None:
        from embreex.mesh_construction import TriangleMesh
        from embreex.rtcore_scene import EmbreeScene

        v, f = b.get(words)
        s, self.step, self.low = EmbreeScene(), 0.001, np.array([box[0], box[2]])
        TriangleMesh(s, v[f].astype("f4"))
        x, y = np.meshgrid(np.arange(box[0], box[1], self.step), np.arange(box[2], box[3], self.step), indexing="ij")
        o = np.stack([x, y, np.full_like(x, 0.4)], -1).reshape(-1, 3)
        z = 0.4 - s.run(o.astype("f4"), np.tile(np.array([0, 0, -1], "f4"), (len(o), 1)), query="DISTANCE").reshape(x.shape)
        bad = (z < 0.075) | (z < gaussian_filter(np.where(z < 0, 0, z), 5) - 0.012)
        near = distance_transform_edt(bad, return_distances=False, return_indices=True)
        self.z = gaussian_filter(z[tuple(near)], melted / self.step)

    def at(self, xy: np.ndarray, deep=0.0) -> np.ndarray:
        """Points `deep` metres under the skin."""
        q = ((np.asarray(xy, float) - self.low) / self.step).reshape(-1, 2).T
        get = lambda dx, dy: map_coordinates(self.z, q + np.array([[dx], [dy]]), order=1, mode="nearest")
        n = np.stack([-(get(1.5, 0) - get(-1.5, 0)) / 3 / self.step, -(get(0, 1.5) - get(0, -1.5)) / 3 / self.step, np.ones(q.shape[1])], 1)
        n /= np.linalg.norm(n, axis=1, keepdims=True)
        xy = np.asarray(xy, float).reshape(-1, 2)
        return np.c_[xy, get(0, 0)] - n * np.broadcast_to(deep, xy.shape[:-1] if np.ndim(deep) == 0 else np.shape(deep)).reshape(-1, 1)


class Drum:
    """The trunk seen from its axis: how far out something lies at each angle (0 in front, 90 at his left) and height."""

    def __init__(self, b: Man, words: str, low: float, high: float, middle: float = 0.075, melted=(3, 3)) -> None:
        from embreex.mesh_construction import TriangleMesh
        from embreex.rtcore_scene import EmbreeScene

        v, f = b.get(words)
        s, self.low, self.mid = EmbreeScene(), low, middle
        TriangleMesh(s, v[f].astype("f4"))
        a, y = np.meshgrid(np.radians(np.arange(-180, 181, 2.0)), np.arange(low, high, 0.003), indexing="ij")
        d = np.stack([np.sin(a), 0 * a, np.cos(a)], -1).reshape(-1, 3)
        o = np.c_[0 * a.ravel(), y.ravel(), 0 * a.ravel() + middle] + d * 0.5
        r = 0.5 - s.run(o.astype("f4"), -d.astype("f4"), query="DISTANCE").reshape(a.shape)
        near = distance_transform_edt(r < 0.02, return_distances=False, return_indices=True)
        self.r = gaussian_filter(r[tuple(near)], melted)

    def at(self, a: np.ndarray, y: np.ndarray, out=0.0) -> np.ndarray:
        q = np.stack([(np.asarray(a) + 180) / 2.0, (np.asarray(y) - self.low) / 0.003]).reshape(2, -1)
        r = map_coordinates(self.r, q, order=1, mode="nearest").reshape(np.shape(a)) + out
        t = np.radians(a)
        return np.stack([r * np.sin(t), np.broadcast_to(y, np.shape(a)), self.mid + r * np.cos(t)], -1)


def along(values, t: np.ndarray) -> np.ndarray:
    """A number, or a row of numbers spread over 0..1, read at t."""
    v = np.atleast_1d(np.array(values, float))
    return np.interp(t, np.linspace(0, 1, len(v)), v)


def spline(points, t: np.ndarray) -> np.ndarray:
    p = np.array(points, float)
    if len(p) == 2:
        return p[0] + (p[1] - p[0]) * t[..., None]
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
    return CubicSpline(s / s[-1], p)(t)


__all__ = ["along", "ramp", "spline"]
