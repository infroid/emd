"""From measured surfaces to calm clay: one closed skin per organ, soft edges, few triangles, light painted in.

Everything here works on plain arrays. `form` is the shape as distances in a block of space, `skin` its surface.
"""

from dataclasses import dataclass

import bpy  # first: it brings its own libraries
import igl
import numpy as np
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from scipy.ndimage import binary_fill_holes, distance_transform_edt, gaussian_filter, label, map_coordinates
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree
from skimage.measure import marching_cubes

rng = np.random.default_rng(7)


@dataclass
class Form:
    phi: np.ndarray  # metres to the surface, minus inside
    low: np.ndarray
    step: float

    def at(self, p: np.ndarray) -> np.ndarray:
        return map_coordinates(self.phi, ((p - self.low) / self.step).T, order=1, mode="nearest")

    def normal(self, p: np.ndarray, reach: float = 1.2) -> np.ndarray:
        e = np.eye(3) * self.step * reach
        n = np.stack([self.at(p + k) - self.at(p - k) for k in e], 1)
        return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)


def linear(h: str) -> np.ndarray:
    """A colour of the screen as light."""
    c = np.array([int(h[i : i + 2], 16) / 255 for i in (1, 3, 5)])
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def ramp(a: float, z: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - a) / (z - a), 0, 1)
    return t * t * (3 - 2 * t)


def dots(v: np.ndarray, f: np.ndarray, step: float) -> tuple[np.ndarray, np.ndarray]:
    """Points spread evenly over a surface, and the triangle each one came from."""
    a, b, c = v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]
    area = np.linalg.norm(np.cross(b - a, c - a), axis=1) / 2
    n = np.ceil(area / step**2 * 3).astype(int) + 1
    tri = np.repeat(np.arange(len(f)), n)
    r = rng.random((len(tri), 2))
    s = np.sqrt(r[:, :1])
    return a[tri] * (1 - s) + b[tri] * (s * (1 - r[:, 1:])) + c[tri] * (s * r[:, 1:]), tri


def block(v: np.ndarray, step: float, room: float) -> tuple[np.ndarray, tuple[int, ...]]:
    low = v.min(0) - room
    return low, tuple(np.ceil((v.max(0) + room - low) / step).astype(int) + 1)


def outer(v: np.ndarray, f: np.ndarray) -> np.ndarray:
    """Without inner walls. Hollow organs are measured with one: a sheet of its own, turned the other way round, so its volume is negative."""
    _, same = np.unique(np.round(v / 1e-5).astype(np.int64), axis=0, return_inverse=True)
    t = same.ravel()[f]
    n = t.max() + 1
    link = coo_matrix((np.ones(len(t) * 2), (np.r_[t[:, 0], t[:, 1]], np.r_[t[:, 1], t[:, 2]])), shape=(n, n))
    many, sheet = connected_components(link, directed=False)
    sheet = sheet[t[:, 0]]
    middle = np.stack([np.bincount(sheet, v[f].mean(1)[:, k], many) for k in range(3)], 1) / np.maximum(np.bincount(sheet, minlength=many), 1)[:, None]
    p = v[f] - middle[sheet][:, None]
    volume = np.bincount(sheet, np.einsum("ij,ij->i", p[:, 0], np.cross(p[:, 1], p[:, 2])) / 6, many)
    return f[volume[sheet] > -0.5e-6]


def form(v, f, step, pad=0.0, soft=1.2, space=None, close=0.0) -> Form:
    """The solid that a measured surface closes in, `pad` metres fuller, its edges rounded over `soft` steps.

    What is inside follows the winding number, so an open end or a hole in the measured surface is closed flat.
    `close` also fills hollow rooms whose openings are narrower than twice this.
    """
    f = outer(v, f)
    low, shape = space or block(v, step, max(pad, 0) + close + 4 * step)
    p, _ = dots(v, f, step)
    at = np.round((p - low) / step).astype(int)
    ok = ((at >= 0) & (at < np.array(shape))).all(1)
    at, p = at[ok], p[ok]
    free = np.ones(shape, bool)
    free[tuple(at.T)] = False
    here = np.zeros((*shape, 3), np.float32)
    here[tuple(at.T)] = p
    near = distance_transform_edt(free, return_distances=False, return_indices=True)
    grid = np.stack(np.meshgrid(*(np.arange(n) for n in shape), indexing="ij"), -1) * step + low
    far = np.linalg.norm(grid - here[tuple(near)], axis=-1)
    # Near the surface every point is asked for itself, further away every second one speaks for its neighbours.
    rim = far < 1.8 * step
    v, f = v.astype(np.float64), f.astype(np.int64)
    rough = igl.fast_winding_number(v, f, np.ascontiguousarray(grid[::2, ::2, ::2].reshape(-1, 3))) > 0.5
    rough = rough.reshape(grid[::2, ::2, ::2].shape[:3])
    solid = rough.repeat(2, 0).repeat(2, 1).repeat(2, 2)[: shape[0], : shape[1], : shape[2]]
    solid[rim] = igl.fast_winding_number(v, f, grid[rim]) > 0.5
    crumb, many = label(solid)
    if many > 1:  # the winding number is wrong for a single point now and then
        solid &= np.bincount(crumb.ravel())[crumb] > 2
    if close:
        shut = (far < close) | (distance_transform_edt(~solid) * step < close)
        solid |= distance_transform_edt(binary_fill_holes(shut)) * step > close
    solid = binary_fill_holes(solid)
    edge = np.where(solid, distance_transform_edt(solid), distance_transform_edt(~solid)) * step
    phi = np.minimum(far, edge) * np.where(solid, -1, 1)
    return Form(gaussian_filter(phi, soft) - pad, low, step)


def tubes(v, f, l, ids, step, pad, soft, space, close=0.010) -> Form:
    """Wide vessels, each filled for itself up to its open ends, then put into one block."""
    low, shape = space
    phi = np.full(shape, 0.02)
    for i in ids:
        t = f[l[f[:, 0]] == i]
        if not len(t):
            continue
        p = v[t].reshape(-1, 3)
        a = np.maximum(np.floor((p.min(0) - low - close) / step).astype(int) - 4, 0)
        z = np.minimum(np.ceil((p.max(0) - low + close) / step).astype(int) + 5, shape)
        one = form(v, t, step, pad, soft, (low + a * step, tuple(z - a)), close)
        s = tuple(slice(*k) for k in zip(a, z))
        phi[s] = np.minimum(phi[s], one.phi)
    return Form(phi, low, step)


def join(forms: list[Form], groove: float = 0.0, width: float = 0.0015) -> Form:
    """One solid out of several in the same block. `groove` leaves a line where two of them meet, as between the lobes of a lung."""
    all_ = np.sort(np.stack([x.phi for x in forms]), axis=0)
    phi = all_[0]
    if groove:
        phi = phi + groove * np.exp(-(((all_[1] - all_[0]) / width) ** 2))
    return Form(phi, forms[0].low, forms[0].step)


def filled(x: Form, gap: float) -> Form:
    """Fills rooms inside whose openings are narrower than twice `gap`, and nothing between two parts that only stand close."""
    shut = x.phi < gap
    rooms = binary_fill_holes(shut) & ~shut
    if not rooms.any():
        return x
    far = distance_transform_edt(~rooms) * x.step
    return Form(np.minimum(x.phi, far - gap - x.step), x.low, x.step)


def skin(x: Form, triangles: int, level: float = 0.0, islands: bool = False) -> tuple[np.ndarray, np.ndarray]:
    # One layer of nothing all round, so what the block cuts off gets an end.
    v, f, _, _ = marching_cubes(np.pad(x.phi, 1, constant_values=x.step), level, spacing=(x.step,) * 3)
    v, f = v + x.low - x.step, f[:, ::-1].astype(np.int64)
    if np.einsum("ij,ij->", np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), x.normal(v[f].mean(1))) < 0:
        f = f[:, ::-1]
    if not islands:
        v, f = largest(v, f)
    return fewer(v, f, triangles)


def largest(v: np.ndarray, f: np.ndarray, keep: float = 0.02) -> tuple[np.ndarray, np.ndarray]:
    """Drops crumbs: pieces with less than `keep` of all the triangles."""
    n = len(v)
    link = coo_matrix((np.ones(len(f) * 2), (np.r_[f[:, 0], f[:, 1]], np.r_[f[:, 1], f[:, 2]])), shape=(n, n))
    _, piece = connected_components(link, directed=False)
    size = np.bincount(piece[f[:, 0]], minlength=piece.max() + 1)
    f = f[size[piece[f[:, 0]]] > keep * len(f)]
    used, back = np.unique(f, return_inverse=True)
    return v[used], back.reshape(-1, 3)


def fewer(v: np.ndarray, f: np.ndarray, triangles: int) -> tuple[np.ndarray, np.ndarray]:
    if len(f) <= triangles:
        return v, f
    bpy.ops.wm.read_factory_settings(use_empty=True)
    me = bpy.data.meshes.new("m")
    me.vertices.add(len(v))
    me.vertices.foreach_set("co", v.astype(np.float32).ravel() * 100)
    me.loops.add(len(f) * 3)
    me.loops.foreach_set("vertex_index", f.astype(np.int32).ravel())
    me.polygons.add(len(f))
    me.polygons.foreach_set("loop_start", np.arange(0, len(f) * 3, 3, dtype=np.int32))
    me.update(calc_edges=True)
    o = bpy.data.objects.new("m", me)
    bpy.context.collection.objects.link(o)
    d = o.modifiers.new("d", "DECIMATE")
    d.ratio, d.use_collapse_triangulate = triangles / len(f), True
    out = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    out.calc_loop_triangles()
    p, t = np.empty(len(out.vertices) * 3, np.float32), np.empty(len(out.loop_triangles) * 3, np.int32)
    out.vertices.foreach_get("co", p)
    out.loop_triangles.foreach_get("vertices", t)
    return p.reshape(-1, 3).astype(float) / 100, t.reshape(-1, 3).astype(np.int64)


def paint(p: np.ndarray, src: np.ndarray, colour: np.ndarray, soft: float) -> np.ndarray:
    """The colour of the measured surface nearest to each point, melted over `soft` metres."""
    if len(np.unique(colour, axis=0)) == 1:
        return np.repeat(colour[:1], len(p), 0)
    d, i = cKDTree(src).query(p, k=min(24, len(src)), workers=-1)
    w = np.exp(-((d - d[:, :1]) ** 2) / (2 * soft**2))
    return (colour[i] * w[..., None]).sum(1) / w.sum(1, keepdims=True)


def shade(p, n, f_all: list[tuple[np.ndarray, np.ndarray]], reach: float, rays: int = 96) -> np.ndarray:
    """How open each point is to the light of a bright room, 0 to 1. What is nearer than `reach` takes light away."""
    scene = EmbreeScene()
    for v, f in f_all:
        TriangleMesh(scene, v[f].astype(np.float32))
    k = np.arange(rays) + 0.5
    r, a = np.sqrt(k / rays), np.pi * (1 + 5**0.5) * k
    local = np.stack([r * np.cos(a), r * np.sin(a), np.sqrt(1 - r**2)], 1)
    side = np.where(np.abs(n[:, :1]) > 0.8, [[0.0, 1, 0]], [[1.0, 0, 0]])
    t = np.cross(n, side)
    t /= np.linalg.norm(t, axis=1, keepdims=True)
    b = np.cross(n, t)
    out = np.ones(len(p))
    for at in range(0, len(p), 4000):
        s = slice(at, at + 4000)
        ways = local[None, :, :1] * t[s, None] + local[None, :, 1:2] * b[s, None] + local[None, :, 2:] * n[s, None]
        start = np.repeat(p[s] + n[s] * 0.0006, rays, 0)
        d = scene.run(start.astype(np.float32), ways.reshape(-1, 3).astype(np.float32), query="DISTANCE")
        out[s] = np.clip(np.asarray(d).reshape(-1, rays) / reach, 0, 1).mean(1)
    return out


def evened(x: np.ndarray, f: np.ndarray, times: int = 2) -> np.ndarray:
    """Every point takes over half of its neighbours' mean, so nothing painted has a hard spot."""
    n = len(x)
    e = np.r_[f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]
    m = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr()
    m = ((m + m.T) > 0).astype(float)
    many = np.maximum(np.asarray(m.sum(1)).ravel(), 1)
    for _ in range(times):
        x = 0.5 * x + 0.5 * ((m @ x).T / many).T
    return x


__all__ = ["Form", "block", "dots", "evened", "fewer", "filled", "form", "join", "largest", "paint", "shade", "skin", "tubes"]
