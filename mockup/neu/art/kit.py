"""Modelling kit for the EaseMyDisease object set.

Every picture in the app is a small relief made from this kit, so all of them share one material, one light
(top left, the same as the CSS shadows), one palette and one optical size. The rules:

1. Made of the sheet: matte white, seen straight from the front. Violet is the one part that says what it is.
2. Red only for blood, the heart and an emergency. Amber only for the sun. Organs have one flesh tone, people have skin.
3. Ink only on top of a lighter part, never at the edge: on the dark sheet it would disappear. Hair is the exception.
4. Bold: no part thinner than 0.14 of the 2 x 2 box. If it does not read at 40 px, take something away.

Axes: x = right, z = up, the camera looks along +y (so -y is towards the viewer).
Model inside roughly a 2 x 2 x 2 box around the origin; render() frames it and gives it its size.
"""
from __future__ import annotations

import math
import os
from collections.abc import Callable, Sequence

import bpy  # first: it provides bmesh and mathutils
import bmesh
from mathutils import Matrix, Vector
from PIL import Image, ImageFilter

# The colours of app/tokens.css, and nothing else but flesh and skin. Values are sRGB hex.
PALETTE: dict[str, str] = {
    "white": "#F5F5F7",        # the sheet, a little lifted: the body of every object
    "stone": "#C9C9D3",        # the sheet in shade: lines on paper, metal, second parts
    "ink": "#2F2B45",          # screens, tyres, hair, eyes
    "violet": "#6A3DE0",       # --action: the part that says what it is
    "violet_soft": "#A38BEE",
    "violet_pale": "#D8CFF7",
    "violet_deep": "#4B27B0",
    "red": "#D0243D",          # --red: blood, the heart, an emergency
    "red_soft": "#E98A97",
    "amber": "#E0A03A",        # --amber in the light: the sun
    "amber_soft": "#F0CE93",
    "flesh": "#E3A3A6",        # every organ
    "flesh_pale": "#F3D3D2",
    "flesh_deep": "#C77A81",
    "skin": "#CF9670",         # people only
    "skin_deep": "#94593B",    # people only
}

ARTS: dict[str, Callable[[], None]] = {}
VIEWS: dict[str, tuple[float, float]] = {}
Vec = Sequence[float]


def art(name: str, view: tuple[float, float] = (0, 0)):
    """Register a model. view = (azimuth, elevation) in degrees; the front, unless the object cannot be
    known from there."""

    def wrap(fn: Callable[[], None]) -> Callable[[], None]:
        ARTS[name] = fn
        VIEWS[name] = view
        return fn

    return wrap


# ---------------------------------------------------------------- materials
def _linear(hex_colour: str) -> tuple[float, float, float, float]:
    rgb = [int(hex_colour[i : i + 2], 16) / 255 for i in (1, 3, 5)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    return (*lin, 1.0)


def mat(colour: str = "white", finish: str = "clay") -> bpy.types.Material:
    """finish: clay (default, soft-touch), gloss (wet or enamel), glass (tinted, see-through),
    glow (screens and lights)."""
    key = f"{colour}-{finish}"
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    base = _linear(PALETTE[colour])
    b.inputs["Base Color"].default_value = base
    b.inputs["Roughness"].default_value = {"clay": 0.6, "gloss": 0.34, "glass": 0.2, "glow": 0.5}[finish]
    b.inputs["Specular IOR Level"].default_value = 0.45
    b.inputs["Coat Weight"].default_value = {"clay": 0.08, "gloss": 0.35, "glass": 0.2, "glow": 0.0}[finish]
    b.inputs["Coat Roughness"].default_value = 0.35 if finish == "clay" else 0.1
    if finish in ("clay", "gloss"):
        b.inputs["Subsurface Weight"].default_value = 0.18
        b.inputs["Subsurface Radius"].default_value = (0.12, 0.08, 0.1)
        b.inputs["Subsurface Scale"].default_value = 0.35
    if finish == "glass":
        b.inputs["Transmission Weight"].default_value = 0.72
        b.inputs["IOR"].default_value = 1.25
    if finish == "glow":
        b.inputs["Emission Color"].default_value = base
        b.inputs["Emission Strength"].default_value = 0.55
    return m


# ---------------------------------------------------------------- helpers
def _finish(o, colour, finish="clay", loc=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1), smooth=True):
    o.location = loc
    o.rotation_euler = [math.radians(a) for a in rot]
    o.scale = scale if hasattr(scale, "__len__") else (scale,) * 3
    if o.data and hasattr(o.data, "materials"):
        o.data.materials.clear()
        o.data.materials.append(mat(colour, finish))
    if smooth and o.type == "MESH":
        for p in o.data.polygons:
            p.use_smooth = True
    return o


def _mesh(name, bm):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    return o


def _mod(o, kind, **kw):
    m = o.modifiers.new(kind.title(), kind)
    for k, v in kw.items():
        setattr(m, k, v)
    return m


def apply(o):
    """Bake modifiers and transforms into the mesh (needed before cut() or bend())."""
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    ev = o.evaluated_get(dg)
    me = bpy.data.meshes.new_from_object(ev)
    me.transform(o.matrix_world)
    mats = [s for s in o.data.materials]
    n = bpy.data.objects.new(o.name, me)
    bpy.context.collection.objects.link(n)
    if not me.materials:
        for m in mats:
            me.materials.append(m)
    bpy.data.objects.remove(o)
    for p in n.data.polygons:
        p.use_smooth = True
    return n


# ---------------------------------------------------------------- primitives
def ball(r: float = 1, loc: Vec = (0, 0, 0), colour="white", scale=(1, 1, 1), rot=(0, 0, 0), finish="clay"):
    """Sphere or, with scale, an egg."""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=40, radius=r)
    return _finish(_mesh("ball", bm), colour, finish, loc, rot, scale)


def box(size: Vec = (1, 1, 1), r: float = 0.12, loc: Vec = (0, 0, 0), colour="white", rot=(0, 0, 0), finish="clay"):
    """Rounded box, size (x, y, z), r = corner radius (keep it generous, 15 to 45% of the thin side)."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    o = _finish(_mesh("box", bm), colour, finish, loc, rot)
    _mod(o, "BEVEL", width=min(r, min(size) * 0.499), segments=10, limit_method="NONE")
    return o


def cyl(r: float = 0.5, h: float = 1, loc: Vec = (0, 0, 0), colour="white", rot=(0, 0, 0), bevel=0.06, r2: float | None = None, finish="clay"):
    """Upright cylinder (axis z) with soft rims. r2 = top radius for a cone or cup."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=96, radius1=r, radius2=r if r2 is None else max(r2, 0.001), depth=h)
    o = _finish(_mesh("cyl", bm), colour, finish, loc, rot)
    if bevel:
        _mod(o, "BEVEL", width=min(bevel, h * 0.49, r * 0.9), segments=8, limit_method="ANGLE", angle_limit=math.radians(40))
    return o


def pill(r: float = 0.3, h: float = 1.2, loc: Vec = (0, 0, 0), colour="white", rot=(0, 0, 0), finish="clay"):
    """Capsule (axis z), h = full length."""
    s = max(h / 2 - r, 0)
    prof = [(0, -s - r)] + [(r * math.sin(a), -s - r * math.cos(a)) for a in _arc(0, 90)] + [(r * math.cos(a), s + r * math.sin(a)) for a in _arc(0, 90)] + [(0, s + r)]
    return lathe(prof, loc, colour, rot, finish)


def _arc(a: float, b: float, n: int = 14) -> list[float]:
    return [math.radians(a + (b - a) * i / n) for i in range(n + 1)]


def torus(R: float = 0.8, r: float = 0.15, loc: Vec = (0, 0, 0), colour="white", rot=(0, 0, 0), scale=(1, 1, 1), finish="clay"):
    """Ring lying flat (axis z). rot=(90, 0, 0) makes it face the viewer."""
    bm = bmesh.new()
    U, V = 96, 28
    grid = [[bm.verts.new(((R + r * math.cos(2 * math.pi * v / V)) * math.cos(2 * math.pi * u / U), (R + r * math.cos(2 * math.pi * v / V)) * math.sin(2 * math.pi * u / U), r * math.sin(2 * math.pi * v / V))) for v in range(V)] for u in range(U)]
    for u in range(U):
        for v in range(V):
            bm.faces.new((grid[u][v], grid[(u + 1) % U][v], grid[(u + 1) % U][(v + 1) % V], grid[u][(v + 1) % V]))
    return _finish(_mesh("torus", bm), colour, finish, loc, rot, scale)


def lathe(profile: Sequence[Vec], loc: Vec = (0, 0, 0), colour="white", rot=(0, 0, 0), finish="clay", scale=(1, 1, 1), smooth_profile=False):
    """Spin a profile [(radius, z), ...] from bottom to top around z. Bottles, cups, bulbs.
    smooth_profile=True rounds the corners of a coarse profile."""
    pts = [Vector((max(p[0], 0.0), p[1])) for p in profile]
    if smooth_profile:
        for _ in range(3):
            q = [pts[0]]
            for a, b in zip(pts, pts[1:]):
                q += [a.lerp(b, 0.25), a.lerp(b, 0.75)]
            pts = q + [pts[-1]]
    bm = bmesh.new()
    N = 96
    rings = []
    for p in pts:
        rings.append([bm.verts.new((0, 0, p.y))] if p.x < 1e-5 else [bm.verts.new((p.x * math.cos(2 * math.pi * i / N), p.x * math.sin(2 * math.pi * i / N), p.y)) for i in range(N)])
    for a, b in zip(rings, rings[1:]):
        for i in range(N):
            j = (i + 1) % N
            if len(a) == 1 and len(b) == 1:
                continue
            if len(a) == 1:
                bm.faces.new((a[0], b[j], b[i]))
            elif len(b) == 1:
                bm.faces.new((a[i], a[j], b[0]))
            else:
                bm.faces.new((a[i], a[j], b[j], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _finish(_mesh("lathe", bm), colour, finish, loc, rot, scale)


def tube(points: Sequence[Vec], r: float | Sequence[float] = 0.08, colour="white", closed=False, loc=(0, 0, 0), rot=(0, 0, 0), finish="clay", scale=(1, 1, 1)):
    """Smooth pipe through points [(x, y, z), ...]. r may be one radius or one per point (tapered vessel).
    Ends are rounded."""
    cu = bpy.data.curves.new("tube", "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = 1.0
    cu.bevel_resolution = 8
    cu.resolution_u = 24
    cu.use_fill_caps = True
    sp = cu.splines.new("BEZIER")
    sp.bezier_points.add(len(points) - 1)
    radii = [r] * len(points) if isinstance(r, (int, float)) else list(r)
    for bp, p, rad in zip(sp.bezier_points, points, radii):
        bp.co = p
        bp.radius = rad
        bp.handle_left_type = bp.handle_right_type = "AUTO"
    sp.use_cyclic_u = closed
    o = bpy.data.objects.new("tube", cu)
    bpy.context.collection.objects.link(o)
    _finish(o, colour, finish, loc, rot, scale)
    if not closed:
        m = Matrix.LocRotScale(o.location, o.rotation_euler, o.scale)
        for p, rad in ((points[0], radii[0]), (points[-1], radii[-1])):
            ball(rad * 0.995, m @ Vector(p), colour, finish=finish, scale=o.scale)
    return o


def slab(outline: Sequence[Vec], depth: float = 0.3, bevel: float = 0.08, loc: Vec = (0, 0, 0), colour="white", rot=(0, 0, 0), smooth=False, holes: Sequence[Sequence[Vec]] = (), finish="clay", scale=(1, 1, 1)):
    """Cut a flat shape [(x, z), ...] out of a soft sheet, facing the viewer. smooth=True curves through
    the points (organs, clouds, hearts); False keeps straight sides with soft edges."""
    cu = bpy.data.curves.new("slab", "CURVE")
    cu.dimensions = "2D"
    cu.fill_mode = "BOTH"
    cu.extrude = max(depth / 2 - bevel, 0.001)
    cu.bevel_depth = bevel
    cu.bevel_resolution = 8
    cu.resolution_u = 24
    cu.offset = -bevel
    for ring in (outline, *holes):
        sp = cu.splines.new("BEZIER")
        sp.bezier_points.add(len(ring) - 1)
        for bp, p in zip(sp.bezier_points, ring):
            bp.co = (p[0], p[1], 0)
            bp.handle_left_type = bp.handle_right_type = "AUTO" if smooth else "VECTOR"
        sp.use_cyclic_u = True
    o = bpy.data.objects.new("slab", cu)
    bpy.context.collection.objects.link(o)
    return _finish(o, colour, finish, loc, (90 + rot[0], rot[1], rot[2]), scale)


def blob(parts: Sequence[tuple], colour="white", loc: Vec = (0, 0, 0), rot=(0, 0, 0), finish="clay", scale=(1, 1, 1), smooth: int = 6, detail: float = 0.035):
    """Fuse spheres into one organic lump (organs, bodies, clouds, hair).
    parts = [((x, y, z), r), ...] or [((x, y, z), r, (sx, sy, sz)), ...]. More `smooth` = softer joints."""
    made = []
    for p in parts:
        made.append(ball(p[1], p[0], colour, p[2] if len(p) > 2 else (1, 1, 1)))
    o = join(made)
    o = apply(o)
    _mod(o, "REMESH", mode="VOXEL", voxel_size=detail)
    _mod(o, "SMOOTH", factor=0.5, iterations=smooth * 2)
    _mod(o, "SUBSURF", levels=1, render_levels=1)
    o = apply(o)
    return _finish(o, colour, finish, loc, rot, scale)


def fuse(objs, colour=None, smooth: int = 4, detail: float = 0.03):
    """Melt any kit objects (tubes, slabs, balls) into one soft piece with rounded joints."""
    objs = [apply(o) for o in objs]
    m = objs[0].data.materials[0]
    o = join(objs)
    _mod(o, "REMESH", mode="VOXEL", voxel_size=detail)
    _mod(o, "SMOOTH", factor=0.5, iterations=smooth * 2)
    _mod(o, "SUBSURF", levels=1, render_levels=1)
    o = apply(o)
    o.data.materials.clear()
    o.data.materials.append(mat(colour) if colour else m)
    return o


def soft(outline: Sequence[Vec], depth: float = 0.4, loc: Vec = (0, 0, 0), colour="white", rot=(0, 0, 0), smooth: int = 9, detail: float = 0.028):
    """Like slab(), for outlines with sharp corners: worn round like a pebble, so no edge can fold over."""
    o = fuse([slab(outline, depth, 0.004)], colour, smooth, detail)
    return _finish(o, colour, "clay", loc, rot)


def join(objs):
    """Merge meshes into one object (materials kept)."""
    objs = [apply(o) for o in objs]
    base = objs[0]
    with bpy.context.temp_override(active_object=base, object=base, selected_objects=objs, selected_editable_objects=objs):
        bpy.ops.object.join()
    return base


def cut(target, *tools, soften: float = 0.02):
    """Subtract tools from target (slots, holes, dents). Tools are removed."""
    t = apply(target)
    for tool in tools:
        k = apply(tool)
        m = _mod(t, "BOOLEAN", operation="DIFFERENCE", object=k, solver="EXACT")
        t2 = apply(t)
        bpy.data.objects.remove(k)
        t = t2
    if soften:
        _mod(t, "BEVEL", width=soften, segments=4, limit_method="ANGLE", angle_limit=math.radians(50))
    for p in t.data.polygons:
        p.use_smooth = True
    _mod(t, "WEIGHTED_NORMAL")
    return t


def group(objs, loc: Vec = (0, 0, 0), rot=(0, 0, 0), scale: float | Vec = 1):
    """Move, turn or resize several objects together (about the origin)."""
    e = bpy.data.objects.new("group", None)
    bpy.context.collection.objects.link(e)
    for o in objs:
        if o.parent is None:
            o.parent = e
    e.location = loc
    e.rotation_euler = [math.radians(a) for a in rot]
    e.scale = scale if hasattr(scale, "__len__") else (scale,) * 3
    return e


def turn(deg: float, fn: Callable[[], None], loc: Vec = (0, 0, 0), scale: float = 1):
    """Build fn and lean all of it clockwise by deg."""
    return group(new_objects(fn), loc, (0, deg, 0), scale)


def new_objects(fn: Callable[[], None]) -> list:
    """Run fn and return everything it created: new_objects(lambda: heart()) then group(...) it."""
    before = set(bpy.data.objects)
    fn()
    return [o for o in bpy.data.objects if o not in before]


# ---------------------------------------------------------------- shared shapes, all facing the viewer
def round2d(w: float, h: float, r: float, cx=0.0, cz=0.0) -> list[tuple[float, float]]:
    """Rectangle with round corners."""
    r = min(r, w / 2 - 1e-3, h / 2 - 1e-3)
    corners = ((w / 2 - r, h / 2 - r, 0), (r - w / 2, h / 2 - r, 90), (r - w / 2, r - h / 2, 180), (w / 2 - r, r - h / 2, 270))
    return [(cx + x + r * math.cos(t), cz + z + r * math.sin(t)) for x, z, a in corners for t in _arc(a, a + 90, 8)]


def soft2d(outline: Sequence[Vec], times: int = 3, cut: float = 0.2) -> list[tuple[float, float]]:
    """Round the corners of any outline."""
    pts = [tuple(p) for p in outline]
    for _ in range(times):
        pts = [((1 - t) * a[0] + t * b[0], (1 - t) * a[1] + t * b[1]) for a, b in zip(pts, pts[1:] + pts[:1]) for t in (cut, 1 - cut)]
    return pts


def tile(w: float, h: float, loc: Vec = (0, 0, 0), colour="white", r: float = 0.24, depth: float = 0.34, bevel: float = 0.1, rot=(0, 0, 0), holes=(), finish="clay"):
    """Soft plate w wide and h high with round corners r: cards, papers, screens, walls."""
    return slab(round2d(w, h, r), depth, min(bevel, depth * 0.49, r * 0.9), loc, colour, rot, holes=holes, finish=finish)


def disc(r: float = 0.5, loc: Vec = (0, 0, 0), colour="white", depth: float = 0.3, bevel: float = 0.1, finish="clay"):
    """Round plate."""
    return cyl(r, depth, loc, colour, (90, 0, 0), min(bevel, depth * 0.49), finish=finish)


def ring(R: float = 0.8, r: float = 0.12, loc: Vec = (0, 0, 0), colour="violet", scale=(1, 1, 1)):
    """Ring around the line of sight. scale = (across, up, deep)."""
    return torus(R, r, loc, colour, (90, 0, 0), scale)


def rod(a: Vec, b: Vec, r: float = 0.08, colour="stone", y: float = 0.0):
    """Straight bar with round ends from (x, z) to (x, z)."""
    return tube([(a[0], y, a[1]), (b[0], y, b[1])], r, colour)


def drop(size: float, loc: Vec = (0, 0, 0), colour="violet"):
    """A drop with its point up, `size` high."""
    k = size / 2
    return lathe([(0, -0.94), (0.44, -0.88), (0.76, -0.56), (0.78, -0.18), (0.58, 0.22), (0.32, 0.60), (0.12, 0.96), (0, 1.04)], loc, colour, finish="gloss", scale=(k, k, k), smooth_profile=True)


def lines(rows: Sequence[tuple[float, float, float]], y: float, colour="stone", r: float = 0.065):
    """Writing on a paper: [(x from, x to, z), ...]."""
    for x0, x1, z in rows:
        rod((x0, z), (x1, z), r, colour, y)


def plus2d(size: float = 1, arm: float = 0.36, cx=0.0, cz=0.0) -> list[tuple[float, float]]:
    s, a = size / 2, size * arm / 2
    return [(cx + x, cz + z) for x, z in [(-a, -s), (a, -s), (a, -a), (s, -a), (s, a), (a, a), (a, s), (-a, s), (-a, a), (-s, a), (-s, -a), (-a, -a)]]


def star2d(size: float, cx=0.0, cz=0.0) -> list[tuple[float, float]]:
    """Five points, a little rounded."""
    pts = [(size * k * math.cos(math.radians(90 + 36 * i)), size * k * math.sin(math.radians(90 + 36 * i))) for i, k in enumerate((1, 0.52) * 5)]
    return [(cx + x, cz + z) for x, z in soft2d(pts, 2, 0.14)]


# straight shoulders, a point at the bottom
SHIELD = [(0, 1.04), (0.80, 0.78), (0.90, 0.72), (0.88, 0.02), (0.62, -0.56), (0, -1.02), (-0.62, -0.56), (-0.88, 0.02), (-0.90, 0.72), (-0.80, 0.78)]


def plus(size=1.0, depth=0.3, loc=(0, 0, 0), colour="violet", rot=(0, 0, 0), arm=0.36):
    """Plus sign. Never red on white and never white on red: the Red Cross and Swiss emblems are protected."""
    return slab(plus2d(size, arm), depth, min(depth * 0.35, size * 0.07), loc, colour, rot)


def heart(size=1.0, depth=0.4, loc=(0, 0, 0), colour="red", rot=(0, 0, 0)):
    """The simple heart symbol, puffed like a cushion; the tip stays clean at any size."""
    steps = [0.1 * i for i in range(11)]
    lobes = [((s * 0.235 * (1 - t) ** 0.8, 0, 0.17 - 0.56 * t), 0.275 - 0.19 * t) for s in (-1, 1) for t in steps]
    parts = [(p, r, (1, 0.75, 1)) for p, r in lobes] + [((0, 0, -0.02), 0.26, (1, 0.8, 1)), ((0, 0, -0.16), 0.20, (1, 0.8, 1))]
    return blob(parts, colour, loc, rot, scale=(size, depth / 0.42, size), smooth=3)


def tick(size=1.0, r=0.09, loc=(0, 0, 0), colour="white"):
    s = size
    return tube([(-0.36 * s, 0, 0.02 * s), (-0.1 * s, 0, -0.24 * s), (0.38 * s, 0, 0.28 * s)], r, colour, loc=loc)


def person(h=1.6, body="violet", skin="skin", hair: str | None = "ink", loc=(0, 0, 0), long_hair=False):
    """Bust of a simple faceless figure: sloped shoulders, ball head, ears, cap of hair. Returns the parts."""
    k = h / 1.6
    x, y, z = loc
    head = z + 0.40 * k
    parts = [
        ball(0.34 * k, (x, y, head), skin, (0.96, 0.96, 1.08)),
        cyl(0.13 * k, 0.3 * k, (x, y + 0.02 * k, z + 0.02 * k), skin, bevel=0.02),
        lathe([(0, -0.80), (0.60, -0.80), (0.66, -0.72), (0.64, -0.46), (0.52, -0.22), (0.30, -0.08), (0.16, -0.02), (0, 0.0)],
              (x, y, z), body, scale=(k, 0.72 * k, k), smooth_profile=True),
    ]
    parts += [ball(0.075 * k, (x + s * 0.325 * k, y + 0.02 * k, head - 0.02 * k), skin, (0.6, 1, 1.2)) for s in (-1, 1)]
    if hair:
        cap = [((x, y + 0.07 * k, head + 0.10 * k), 0.345 * k, (1.02, 0.95, 0.92)), ((x - 0.12 * k, y - 0.12 * k, head + 0.25 * k), 0.17 * k, (1.3, 1, 0.8)),
               ((x + 0.16 * k, y - 0.10 * k, head + 0.24 * k), 0.13 * k, (1.2, 1, 0.8))]
        if long_hair:
            cap += [((x + s * 0.27 * k, y + 0.12 * k, head - d * k), 0.15 * k) for s in (-1, 1) for d in (0.05, 0.22, 0.36)] + [((x, y + 0.24 * k, head - 0.2 * k), 0.24 * k)]
        parts.append(blob(cap, hair, smooth=4, detail=0.025 * k))
    return parts


# ---------------------------------------------------------------- scene and render
SHADE, ROOM = (74, 72, 96), 0.90   # colour of the shadow, and how much of the picture an object may fill


def reset() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def finish(raw: str, path: str, px: int, plain: bool = False) -> None:
    """Give a rendered object its size and its shadow. The eye weighs area, not width: a full square is drawn smaller
    than a disc, a disc smaller than a thin key, so they look equally large side by side. The shadow falls to the bottom
    right like every shadow in neu.css. plain: a bust, which fills its frame and stands in a dish."""
    im = Image.open(raw).convert("RGBA")
    if plain:
        im.resize((px, px), Image.LANCZOS).save(path, quality=88, method=6)
        return
    im = im.crop(im.getchannel("A").getbbox())
    ink = sum(i * n for i, n in enumerate(im.getchannel("A").histogram())) / 255
    k = px * min(ROOM / max(im.size), ROOM * 0.86 / math.sqrt(ink))
    im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
    out = Image.new("RGBA", (px, px))
    at = ((px - im.width) // 2, (px - im.height) // 2)
    for off, blur, strength in ((0.022, 0.024, 0.34), (0.006, 0.006, 0.20)):
        a = Image.new("L", (px, px))
        a.paste(im.getchannel("A"), (at[0] + round(px * off), at[1] + round(px * off)))
        a = a.filter(ImageFilter.GaussianBlur(px * blur)).point(lambda v, s=strength: round(v * s))
        dark = Image.new("RGBA", (px, px), (*SHADE, 0))
        dark.putalpha(a)
        out = Image.alpha_composite(out, dark)
    top = Image.new("RGBA", (px, px))
    top.paste(im, at)
    Image.alpha_composite(out, top).save(path, quality=88, method=6)


def render(name: str, path: str, px: int = 256, samples: int = 96) -> None:
    """Build ARTS[name] in an empty scene and save it as a transparent WebP."""
    reset()
    ARTS[name]()
    sc = bpy.context.scene
    bpy.context.view_layer.update()
    az, el = (math.radians(a) for a in VIEWS[name])
    back = Vector((math.sin(az) * math.cos(el), -math.cos(az) * math.cos(el), math.sin(el)))
    right = Vector((math.cos(az), math.sin(az), 0))
    up = right.cross(back) * -1
    # frame the object exactly, from its real vertices
    dg = bpy.context.evaluated_depsgraph_get()
    xs, ys, pts = [], [], []
    for o in bpy.data.objects:
        if o.type not in ("MESH", "CURVE"):
            continue
        ev = o.evaluated_get(dg)
        me = ev.to_mesh()
        for v in me.vertices:
            w = ev.matrix_world @ v.co
            pts.append(w)
            xs.append(w.dot(right))
            ys.append(w.dot(up))
        ev.to_mesh_clear()
    if not xs:
        raise ValueError(f"{name} made nothing visible")
    span = max(max(xs) - min(xs), max(ys) - min(ys))
    centre = right * ((max(xs) + min(xs)) / 2) + up * ((max(ys) + min(ys)) / 2)
    k = span / 2  # lights scale with the object so every picture is lit the same
    cam_d = bpy.data.cameras.new("cam")
    cam_d.type = "ORTHO"
    cam_d.ortho_scale = span * (1.08 if name.startswith("face-") else 1.02)
    cam_d.clip_end = 1000
    cam = bpy.data.objects.new("cam", cam_d)
    bpy.context.collection.objects.link(cam)
    cam.location = centre + back * 20 * k
    cam.rotation_euler = back.to_track_quat("Z", "Y").to_euler()
    sc.camera = cam
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = _linear("#EDEDF2")
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.72
    sc.world = world

    def at(r, u, b):
        return centre + (right * r + up * u + back * b) * k

    def light(n, r, u, b, size, energy, colour=(1, 1, 1)):
        d = bpy.data.lights.new(n, "AREA")
        d.shape, d.size, d.energy, d.color = "DISK", size * k, energy * k * k, colour
        o = bpy.data.objects.new(n, d)
        o.location = at(r, u, b)
        o.rotation_euler = (o.location - centre).to_track_quat("Z", "Y").to_euler()
        bpy.context.collection.objects.link(o)

    light("key", -3.6, 4.2, 3.0, 3.0, 430, (1.0, 0.99, 0.98))
    light("fill", 4.0, -0.6, 3.4, 4.0, 60, (0.94, 0.92, 1.0))
    light("rim", 2.6, 2.6, -3.6, 2.0, 120, (0.97, 0.96, 1.0))
    sc.render.engine = "CYCLES"
    if os.environ.get("ART_THREADS"):
        sc.render.threads_mode = "FIXED"
        sc.render.threads = int(os.environ["ART_THREADS"])
    sc.cycles.device = "CPU"
    sc.cycles.samples = samples
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 6
    sc.cycles.film_exposure = 1.0
    sc.render.resolution_x = sc.render.resolution_y = px
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.view_settings.view_transform = "Khronos PBR Neutral"
    raw = f"{path}.raw.png"
    sc.render.filepath = raw
    bpy.ops.render.render(write_still=True)
    finish(raw, path, px, plain=name.startswith("face-"))
    os.remove(raw)
