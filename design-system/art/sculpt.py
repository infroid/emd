"""Clay for the body: organs are modelled as one solid, not put together from balls and pipes.

A `Clay` is a block of space in which every point knows how far it is from the surface (a signed distance field). Shapes melt
into it with a soft seam, are carved out of it, and carry their colour along, so a vessel grows out of an organ and does not
lie on it. `done()` turns the block into a mesh for kit.py, which lights and renders it like every other object.

Axes as in kit.py: x = right, z = up, the camera looks along +y, so the front is where y is small. A person faces us, so their
right side is on the left of the picture.
"""
from __future__ import annotations

import os
from collections.abc import Sequence

import bpy  # first, as in kit.py
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.spatial import cKDTree
from skimage.measure import marching_cubes

import kit

Vec = Sequence[float]

# Natural colours of tissue, softened to stand next to the violet and the white of the set. sRGB hex.
TISSUE: dict[str, str] = {
    "heart": "#B92836", "heart_dark": "#96202F", "fat": "#F0C67C",
    "artery": "#D41E32", "vein": "#6554CE", "vein_soft": "#9A90E6", "artery_dark": "#7E1626", "vein_dark": "#352A86",
    "lung": "#E8939A", "lung_dark": "#B85A68", "airway": "#F3E4DC", "cartilage": "#E4E8F0",
    "brain": "#E9B4A6", "brain_dark": "#A8605F", "cerebellum": "#D28F85", "stem": "#F1D3B8",
    "liver": "#A44B42", "liver_dark": "#7E332F", "bile": "#7D9E50", "bile_dark": "#4F6E32", "ligament": "#EFD9CB",
    "kidney": "#A9473F", "cortex": "#D98374", "pyramid": "#A93E47", "pelvis": "#F6E3CC",
    "stomach": "#E58474", "stomach_dark": "#A94C4A", "gut": "#D27C6C", "gut_dark": "#96463F", "small_gut": "#F0B8A2",
    "muscle": "#C74A44", "muscle_dark": "#8F2C30", "tendon": "#F5EBDD",
    "bone": "#F6F1E6", "bone_dark": "#D8CCB6", "tooth": "#FAF8F3",
    "skin": "#D29A74", "skin_dark": "#A8694A", "lip": "#C9686A", "mouth": "#5B2230", "tongue": "#E07F84", "gum": "#E8979A",
    "nerve": "#F2D58E", "gland": "#B0524A", "iris": "#8A5630", "iris_dark": "#4A2A18", "pupil": "#1D1722", "sclera": "#F8F5F2",
    "white": "#F5F5F7", "violet": "#6A3DE0", "violet_soft": "#A38BEE", "violet_pale": "#D8CFF7", "violet_deep": "#4B27B0", "ink": "#2F2B45", "figure": "#EAE5F8",
}


def _linear(name: str) -> np.ndarray:
    h = TISSUE[name]
    c = np.array([int(h[i : i + 2], 16) / 255 for i in (1, 3, 5)])
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    return (lin**1.22).astype(np.float32)  # the lights of the set are bright: this brings the picture back to the hex above


def curve(points: Sequence[Vec], n: int = 8, closed: bool = False) -> np.ndarray:
    """A smooth line (Catmull-Rom) through points of any dimension, n steps from one to the next."""
    p = np.array([points[-1], *points, points[0], points[1]] if closed else [points[0], *points, points[-1]], float)
    t = np.linspace(0, 1, n, endpoint=False)[:, None]
    out = [0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t**2 + (3 * b - a - 3 * c + d) * t**3) for a, b, c, d in zip(p, p[1:], p[2:], p[3:])]
    return np.concatenate(out if closed else [*out, p[-1:]])


def dense(line: np.ndarray, step: float) -> np.ndarray:
    """The same line with a point at least every `step`."""
    seg = np.linalg.norm(np.diff(line[:, :3], axis=0), axis=1)
    s = np.r_[0, np.cumsum(seg)]
    at = np.linspace(0, s[-1], max(2, int(s[-1] / step) + 1))
    return np.stack([np.interp(at, s, line[:, i]) for i in range(line.shape[1])], 1)


class Clay:
    FAR = 9.0

    def __init__(self, x: float = 1.2, y: float = 0.8, z: float = 1.2, step: float = 0.015):
        self.step = step = step * float(os.environ.get("SCULPT_COARSE", 1))
        self.lo = np.array([-x, -y, -z])
        self.n = np.ceil(np.array([2 * x, 2 * y, 2 * z]) / step).astype(int) + 1
        self.ax = [np.float32(self.lo[i] + step * np.arange(self.n[i])) for i in range(3)]
        self.d = np.full(self.n, self.FAR, np.float32)
        self.c = np.zeros((*self.n, 3), np.float32)

    # ------------------------------------------------------------ inside
    def _box(self, lo, hi):
        a = np.clip(np.floor((np.asarray(lo) - self.lo) / self.step).astype(int), 0, self.n)
        b = np.clip(np.ceil((np.asarray(hi) - self.lo) / self.step).astype(int) + 1, 0, self.n)
        return tuple(slice(i, max(i, j)) for i, j in zip(a, b))

    def _at(self, s):
        return self.ax[0][s[0]][:, None, None], self.ax[1][s[1]][None, :, None], self.ax[2][s[2]][None, None, :]

    def _add(self, s, sd, colour, k, tint):
        """Melt sd into the clay: k is the width of the soft seam, tint that of the change of colour."""
        a = self.d[s]
        w = np.clip(0.5 + (a - sd) / (2 * max(tint, 1e-3)), 0, 1)[..., None]
        self.c[s] = self.c[s] * (1 - w) + _linear(colour) * w
        h = np.maximum(k - np.abs(a - sd), 0) / k if k else 0
        self.d[s] = np.minimum(a, sd) - h * h * k / 4

    def _take(self, s, sd, colour, k, tint):
        a, b = self.d[s], -sd
        if colour:
            w = np.clip(0.5 + (b - a) / (2 * max(tint, 1e-3)), 0, 1)[..., None]
            self.c[s] = self.c[s] * (1 - w) + _linear(colour) * w
        h = np.maximum(k - np.abs(a - b), 0) / k if k else 0
        self.d[s] = np.maximum(a, b) + h * h * k / 4

    def _put(self, s, sd, colour, k, tint, cut):
        (self._take if cut else self._add)(s, sd, colour, k, k if tint is None else tint)
        return self

    # ------------------------------------------------------------ shapes
    def ball(self, at: Vec, r: float | Vec, colour: str | None = "white", k: float = 0.1, turn: Vec = (0, 0, 0), tint: float | None = None, cut: bool = False):
        """An egg with three radii, turned by degrees around x, y, z."""
        r = np.broadcast_to(np.asarray(r, np.float32), 3)
        m = np.array(kit.Matrix.Identity(3) if not any(turn) else __import__("mathutils").Euler([np.radians(t) for t in turn]).to_matrix(), np.float32)
        reach = np.sqrt(((m * r) ** 2).sum(1)) + k + 4 * self.step
        s = self._box(np.asarray(at) - reach, np.asarray(at) + reach)
        x, y, z = (g - c for g, c in zip(self._at(s), at))
        q = [(m[0, i] * x + m[1, i] * y + m[2, i] * z) for i in range(3)]
        k0 = np.sqrt(sum((q[i] / r[i]) ** 2 for i in range(3)))
        k1 = np.sqrt(sum((q[i] / r[i] ** 2) ** 2 for i in range(3)))
        return self._put(s, k0 * (k0 - 1) / np.maximum(k1, 1e-6), colour, k, tint, cut)

    def chain(self, points: Sequence[Vec], colour: str | None = "white", k: float = 0.08, flat: Vec = (1, 1, 1), n: int = 6, tint: float | None = None, cut: bool = False, straight: bool = False, r: float | None = None):
        """A soft pipe through points (x, y, z, r). flat squeezes its section along x, y, z."""
        p = np.array([(*q, r) if r is not None else q for q in points], np.float32)
        p = (p if straight else curve(p, n)).astype(np.float32)
        p[:, 3] = np.maximum(p[:, 3], 0.004)
        f = np.asarray(flat, np.float32)
        big = p[:, 3].max() / min(1, f.min()) + k + 4 * self.step
        s = self._box(p[:, :3].min(0) - big, p[:, :3].max(0) + big)
        if any(q.stop <= q.start for q in s):
            return self
        sd = np.full([q.stop - q.start for q in s], self.FAR, np.float32)
        for a, b in zip(p, p[1:]):
            t = self._box(np.minimum(a, b)[:3] - big, np.maximum(a, b)[:3] + big)
            x, y, z = self._at(t)
            pa = [(g - a[i]) / f[i] for i, g in enumerate((x, y, z))]
            ba = [(b[i] - a[i]) / f[i] for i in range(3)]
            h = np.clip(sum(u * v for u, v in zip(pa, ba)) / (sum(v * v for v in ba) + 1e-12), 0, 1)
            e = np.sqrt(sum((u - v * h) ** 2 for u, v in zip(pa, ba))) - (a[3] + (b[3] - a[3]) * h)
            u = tuple(slice(i.start - j.start, i.stop - j.start) for i, j in zip(t, s))
            sd[u] = np.minimum(sd[u], e * min(1, f.min() * 1.3))
        return self._put(s, sd, colour, k, tint, cut)

    def plate(self, outline: Sequence[Vec], y: float, depth: float, colour: str | None = "white", round_: float = 0.06, k: float = 0.04, smooth: bool = True, tint: float | None = None, cut: bool = False, n: int = 8, lean: float = 0.0):
        """A flat shape [(x, z), ...] facing us, its middle at y, with edges worn round. lean folds it back on both sides of x = 0."""
        q = curve(outline, n, True) if smooth else np.asarray(outline, float)
        m = round_ + k + 4 * self.step
        back = abs(lean) * np.abs(q[:, 0]).max()
        s = self._box((q[:, 0].min() - m, y - depth / 2 - m, q[:, 1].min() - m), (q[:, 0].max() + m, y + depth / 2 + m + back, q[:, 1].max() + m))
        x, z = np.meshgrid(self.ax[0][s[0]], self.ax[2][s[2]], indexing="ij")
        far, inside = np.full(x.shape, 1e9, np.float32), np.zeros(x.shape, bool)
        for a, b in zip(q, np.roll(q, -1, 0)):
            dx, dz = b - a
            t = np.clip(((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz + 1e-12), 0, 1)
            far = np.minimum(far, (x - a[0] - t * dx) ** 2 + (z - a[1] - t * dz) ** 2)
            inside ^= ((a[1] > z) != (b[1] > z)) & (x < dx * (z - a[1]) / (dz if abs(dz) > 1e-9 else 1e-9) + a[0])
        flat = np.sqrt(far) * np.where(inside, -1, 1) + round_
        bow = lean * (np.sqrt(self.ax[0][s[0]] ** 2 + 0.004) - 0.063)
        dy = np.abs(self.ax[1][s[1]][None, :] - y - bow[:, None]) - depth / 2 + round_
        u, v = flat[:, None, :], dy[:, :, None]
        sd = np.minimum(np.maximum(u, v), 0) + np.sqrt(np.maximum(u, 0) ** 2 + np.maximum(v, 0) ** 2) - round_
        return self._put(s, sd.astype(np.float32), colour, k, tint, cut)

    def mouth(self, at: Vec, way: Vec, r: float, colour: str, wall: float = 0.30, deep: float = 1.4):
        """Cut a vessel of radius r straight through at `at` and show that it is hollow. way points out of the vessel."""
        w = np.asarray(way, np.float32) / np.linalg.norm(way)
        wall = max(wall, 3 * self.step / r)                         # thinner than three steps it would fray
        reach = 2.6 * r + 0.05
        s = self._box(np.asarray(at) - reach, np.asarray(at) + reach)
        g = [q - c for q, c in zip(self._at(s), at)]
        along = sum(q * v for q, v in zip(g, w))
        off = np.sqrt(np.maximum(sum(q * q for q in g) - along**2, 0))
        self._take(s, np.maximum(off - 1.5 * r, np.maximum(-along, along - 2.4 * r)).astype(np.float32), None, 0.03, 0.01)
        inner = np.asarray(at) - w * r * deep
        return self.chain([(*inner, r * (1 - wall) * 0.9), (*(np.asarray(at) + w * r * 0.6), r * (1 - wall))], colour, 0.03, straight=True, tint=0.02, cut=True)

    def take_above(self, z: float, colour: str | None = None):
        """Cut straight through, everything above z goes."""
        return self._take(self._box(self.lo, -self.lo + 1), (z - self.ax[2])[None, None, :] + 0 * self.d, colour, 0.03, 0.02) or self

    def take_below(self, z: float, colour: str | None = None):
        return self._take(self._box(self.lo, -self.lo + 1), (self.ax[2] - z)[None, None, :] + 0 * self.d, colour, 0.03, 0.02) or self

    def take_behind(self, y: float):
        """Cut straight through, everything behind y goes."""
        return self._take(self._box(self.lo, -self.lo + 1), (y - self.ax[1])[None, :, None] + 0 * self.d, None, 0.03, 0.02) or self

    def take_side(self, x: float):
        """Cut straight through left and right."""
        return self._take(self._box(self.lo, -self.lo + 1), (x - np.abs(self.ax[0]))[:, None, None] + 0 * self.d, None, 0.03, 0.02) or self

    # ------------------------------------------------------------ on the surface
    def front(self, x, z) -> np.ndarray:
        """Where the surface is, seen from the front at (x, z). Beside the object it is the middle of its rim."""
        i = np.clip(((np.asarray(x) - self.lo[0]) / self.step).round().astype(int), 0, self.n[0] - 1)
        j = np.clip(((np.asarray(z) - self.lo[2]) / self.step).round().astype(int), 0, self.n[2] - 1)
        col = self.d[i, :, j]
        hit = col < 0
        first = np.where(hit.any(1), hit.argmax(1), col.argmin(1))
        before = np.maximum(first - 1, 0)
        r = np.arange(len(first))
        a, b = col[r, before], col[r, first]
        t = np.where((a > 0) & (b < 0), a / np.maximum(a - b, 1e-6), 1)
        return self.lo[1] + (before + t) * self.step

    def lay(self, line: Sequence[Vec], n: int = 10, settle: int = 5) -> np.ndarray:
        """A line drawn from the front, (x, z) or (x, z, r), laid onto the surface: gives (x, y, z[, r])."""
        q = dense(curve(np.array(line, float), n), self.step * 1.5)
        y = self.front(q[:, 0], q[:, 1])
        for _ in range(settle):
            y = np.r_[y[0], (y[:-2] + 2 * y[1:-1] + y[2:]) / 4, y[-1]]
        return np.column_stack([q[:, 0], y, q[:, 1], *q.T[2:]])

    def vessel(self, line: Sequence[Vec], colour: str, sink: float = 0.35, k: float = 0.02):
        """A vessel (x, z, r) that runs over the surface, sunk into it by a part of its radius."""
        p = self.lay(line)
        p[:, 1] += p[:, 3] * sink
        return self.chain(p[:: max(1, len(p) // 60)], colour, k, straight=True, tint=0.012)

    def crease(self, lines: Sequence[Sequence[Vec]], width: float = 0.1, depth: float = 0.08, colour: str | None = None, stain: float = 0.5, sharp: float = 2.0, through: bool = False):
        """Folds: the surface sinks towards each line (x, z) and swells between them. colour stains the bottom of the fold.
        through: the folds run on around the edge, for a shape that is all folds."""
        if through:
            pts = np.concatenate([dense(curve(q, 10), self.step) for q in lines])
        else:
            pts = np.concatenate([self.lay([p[:2] for p in q]) for q in lines])
        band = np.argwhere(np.abs(self.d) < depth + 0.12)
        where = tuple(band.T)
        at = self.lo + band * self.step
        far, _ = cKDTree(pts).query(at[:, [0, 2]] if through else at, distance_upper_bound=width)
        t = np.clip(far / width, 0, 1)
        fall = 1 - np.sqrt(1 - (1 - t) ** sharp)
        self.d[where] += np.float32(depth * fall)
        if colour:
            w = np.float32(np.clip(fall * stain * 1.6, 0, stain))[:, None]
            self.c[where] = self.c[where] * (1 - w) + _linear(colour) * w
        return self

    def ripple(self, field, depth: float, colour: str | None = None, stain: float = 0.4):
        """A pattern on the whole surface: field(x, y, z) gives 0 (untouched) to 1 (deepest)."""
        band = np.argwhere(np.abs(self.d) < depth + 0.08)
        where, p = tuple(band.T), self.lo + band * self.step
        f = np.float32(field(p[:, 0], p[:, 1], p[:, 2]))
        self.d[where] += depth * f
        if colour:
            w = (np.clip(f, 0, 1) * stain)[:, None]
            self.c[where] = self.c[where] * (1 - w) + _linear(colour) * w
        return self

    def paint(self, field, colour: str):
        """Colour without shape. field as in ripple()."""
        return self.ripple(field, 0.0, colour, 1.0)

    # ------------------------------------------------------------ out
    def done(self, finish: str = "moist", soften: float = 0.6, depth: float = 0.5, name: str = "clay"):
        """Make the mesh. depth darkens hollows and lights ridges, so that a shape still reads at 40 px."""
        d = np.clip(self.d, -0.5, 0.5)
        if soften:
            d = gaussian_filter(d, soften * 0.021 / self.step)
        v, f, _, _ = marching_cubes(d, 0.0)
        c = np.stack([map_coordinates(self.c[..., i], v.T, order=1) for i in range(3)], 1)
        if depth:
            near = np.clip(d, -0.16, 0.16)
            bend = sum(map_coordinates(gaussian_filter(near, s / self.step), v.T, order=1) / s for s in (0.035, 0.08)) / 2
            hollow, ridge = np.clip(-bend * 3.2, 0, 1), np.clip(bend * 1.6 - 0.12, 0, 1)
            dark = c * np.array([0.42, 0.26, 0.34])
            c = c + (dark - c) * (hollow * depth)[:, None] + (1 - c) * (ridge * depth * 0.22)[:, None]
        me = bpy.data.meshes.new(name)
        me.vertices.add(len(v))
        me.vertices.foreach_set("co", np.float32(self.lo + v * self.step).ravel())
        f = f[:, ::-1] if _inside_out(v, f) else f
        me.loops.add(f.size)
        me.loops.foreach_set("vertex_index", f.ravel().astype(np.int32))
        me.polygons.add(len(f))
        me.polygons.foreach_set("loop_start", np.arange(0, f.size, 3, dtype=np.int32))
        me.polygons.foreach_set("use_smooth", np.ones(len(f), bool))
        me.update(calc_edges=True)
        at = me.color_attributes.new("tissue", "FLOAT_COLOR", "POINT")
        at.data.foreach_set("color", np.column_stack([c, np.ones(len(c))]).astype(np.float32).ravel())
        o = bpy.data.objects.new(name, me)
        bpy.context.collection.objects.link(o)
        me.materials.append(_tissue(finish))
        _gleam()
        return o


def _inside_out(v: np.ndarray, f: np.ndarray) -> bool:
    a, b, c = v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]
    return float(np.einsum("ij,ij->i", a, np.cross(b, c)).sum()) < 0


def _gleam() -> None:
    """A small light that is only seen as a reflection: what makes tissue look wet and round. It comes from the top left too."""
    if "gleam" in bpy.data.objects:
        return
    d = bpy.data.lights.new("gleam", "AREA")
    d.shape, d.size, d.energy, d.diffuse_factor, d.specular_factor = "DISK", 1.1, 260, 0.0, 1.0
    o = bpy.data.objects.new("gleam", d)
    o.location = (-2.6, -4.6, 3.4)
    o.rotation_euler = o.location.to_track_quat("Z", "Y").to_euler()
    bpy.context.collection.objects.link(o)


def _tissue(finish: str) -> bpy.types.Material:
    """moist: an organ. matte: skin, bone and white parts, like the rest of the set. wet: an eye, a tooth, a drop."""
    key = f"tissue-{finish}"
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    a = m.node_tree.nodes.new("ShaderNodeAttribute")
    a.attribute_name = "tissue"
    m.node_tree.links.new(a.outputs["Color"], b.inputs["Base Color"])
    rough, coat = {"moist": (0.44, 0.30), "matte": (0.62, 0.06), "wet": (0.26, 0.60)}[finish]
    b.inputs["Roughness"].default_value = rough
    b.inputs["Specular IOR Level"].default_value = 0.45
    b.inputs["Coat Weight"].default_value = coat
    b.inputs["Coat Roughness"].default_value = 0.22
    b.inputs["Subsurface Weight"].default_value = 0.10
    b.inputs["Subsurface Radius"].default_value = (0.10, 0.05, 0.05)
    b.inputs["Subsurface Scale"].default_value = 0.30
    return m
