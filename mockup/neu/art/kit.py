"""Modelling kit for the EaseMyDisease object set.

Every picture in the app is a small 3D object made from this kit, so all of them
share one material, one light (top left, the same as the CSS shadows) and one palette.

Axes: x = right, z = up, the camera looks along +y (so -y is towards the viewer).
Model inside roughly a 2 x 2 x 2 box around the origin; the camera frames it for you.
"""
from __future__ import annotations

import math
import os
from collections.abc import Callable, Sequence

import bpy  # first: it provides bmesh and mathutils
import bmesh
from mathutils import Matrix, Vector

# One palette, shared with app/tokens.css. Values are sRGB hex.
PALETTE: dict[str, str] = {
    "porcelain": "#F1EFF8",  # the ground material, slightly lifted: default body colour
    "stone": "#CFCBE0",      # ground in shade: secondary parts, backs, handles
    "slate": "#6F6A8C",      # small technical details
    "ink": "#322D4A",        # darkest detail, use sparingly
    "violet": "#6D3FE6",     # brand action colour
    "violet_soft": "#A78BF5",
    "violet_pale": "#D6C9FB",
    "violet_deep": "#4A22B0",
    "rose": "#E5405A",       # emergency, blood, heart
    "rose_soft": "#F48A99",
    "rose_pale": "#FBCDD4",
    "honey": "#F2A93B",      # watch, sun
    "honey_soft": "#F9D08C",
    "mint": "#2FA37A",       # fine, growth
    "mint_soft": "#8AD3B6",
    "skin": "#D79E7A",       # people only
    "skin_deep": "#9C6446",  # people only
}

ARTS: dict[str, Callable[[], None]] = {}
VIEWS: dict[str, tuple[float, float]] = {}
Vec = Sequence[float]


def art(name: str, view: tuple[float, float] = (-24, 18)):
    """Register a model. view = (azimuth, elevation) in degrees; keep the default unless the
    object is unreadable from it."""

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


def mat(colour: str = "porcelain", finish: str = "clay") -> bpy.types.Material:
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
    b.inputs["Roughness"].default_value = {"clay": 0.52, "gloss": 0.18, "glass": 0.12, "glow": 0.5}[finish]
    b.inputs["Specular IOR Level"].default_value = 0.45
    b.inputs["Coat Weight"].default_value = {"clay": 0.12, "gloss": 0.6, "glass": 0.3, "glow": 0.0}[finish]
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
def ball(r: float = 1, loc: Vec = (0, 0, 0), colour="porcelain", scale=(1, 1, 1), rot=(0, 0, 0), finish="clay"):
    """Sphere or, with scale, an egg."""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=40, radius=r)
    return _finish(_mesh("ball", bm), colour, finish, loc, rot, scale)


def box(size: Vec = (1, 1, 1), r: float = 0.12, loc: Vec = (0, 0, 0), colour="porcelain", rot=(0, 0, 0), finish="clay"):
    """Rounded box, size (x, y, z), r = corner radius (keep it generous, 15 to 45% of the thin side)."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    o = _finish(_mesh("box", bm), colour, finish, loc, rot)
    _mod(o, "BEVEL", width=min(r, min(size) * 0.499), segments=10, limit_method="NONE")
    return o


def cyl(r: float = 0.5, h: float = 1, loc: Vec = (0, 0, 0), colour="porcelain", rot=(0, 0, 0), bevel=0.06, r2: float | None = None, finish="clay"):
    """Upright cylinder (axis z) with soft rims. r2 = top radius for a cone or cup."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=96, radius1=r, radius2=r if r2 is None else max(r2, 0.001), depth=h)
    o = _finish(_mesh("cyl", bm), colour, finish, loc, rot)
    if bevel:
        _mod(o, "BEVEL", width=min(bevel, h * 0.49, r * 0.9), segments=8, limit_method="ANGLE", angle_limit=math.radians(40))
    return o


def pill(r: float = 0.3, h: float = 1.2, loc: Vec = (0, 0, 0), colour="porcelain", rot=(0, 0, 0), finish="clay"):
    """Capsule (axis z), h = full length."""
    s = max(h / 2 - r, 0)
    prof = [(0, -s - r)] + [(r * math.sin(a), -s - r * math.cos(a)) for a in _arc(0, 90)] + [(r * math.cos(a), s + r * math.sin(a)) for a in _arc(0, 90)] + [(0, s + r)]
    return lathe(prof, loc, colour, rot, finish)


def _arc(a: float, b: float, n: int = 14) -> list[float]:
    return [math.radians(a + (b - a) * i / n) for i in range(n + 1)]


def torus(R: float = 0.8, r: float = 0.15, loc: Vec = (0, 0, 0), colour="porcelain", rot=(0, 0, 0), scale=(1, 1, 1), finish="clay"):
    """Ring lying flat (axis z). rot=(90, 0, 0) makes it face the viewer."""
    bm = bmesh.new()
    U, V = 96, 28
    grid = [[bm.verts.new(((R + r * math.cos(2 * math.pi * v / V)) * math.cos(2 * math.pi * u / U), (R + r * math.cos(2 * math.pi * v / V)) * math.sin(2 * math.pi * u / U), r * math.sin(2 * math.pi * v / V))) for v in range(V)] for u in range(U)]
    for u in range(U):
        for v in range(V):
            bm.faces.new((grid[u][v], grid[(u + 1) % U][v], grid[(u + 1) % U][(v + 1) % V], grid[u][(v + 1) % V]))
    return _finish(_mesh("torus", bm), colour, finish, loc, rot, scale)


def lathe(profile: Sequence[Vec], loc: Vec = (0, 0, 0), colour="porcelain", rot=(0, 0, 0), finish="clay", scale=(1, 1, 1), smooth_profile=False):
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


def tube(points: Sequence[Vec], r: float | Sequence[float] = 0.08, colour="porcelain", closed=False, loc=(0, 0, 0), rot=(0, 0, 0), finish="clay", scale=(1, 1, 1)):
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


def slab(outline: Sequence[Vec], depth: float = 0.3, bevel: float = 0.08, loc: Vec = (0, 0, 0), colour="porcelain", rot=(0, 0, 0), smooth=False, holes: Sequence[Sequence[Vec]] = (), finish="clay", scale=(1, 1, 1)):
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


def blob(parts: Sequence[tuple], colour="porcelain", loc: Vec = (0, 0, 0), rot=(0, 0, 0), finish="clay", scale=(1, 1, 1), smooth: int = 6, detail: float = 0.035):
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


def new_objects(fn: Callable[[], None]) -> list:
    """Run fn and return everything it created: new_objects(lambda: heart()) then group(...) it."""
    before = set(bpy.data.objects)
    fn()
    return [o for o in bpy.data.objects if o not in before]


# ---------------------------------------------------------------- shared shapes
def circle2d(r: float, n: int = 12, cx=0.0, cz=0.0) -> list[tuple[float, float]]:
    return [(cx + r * math.cos(2 * math.pi * i / n), cz + r * math.sin(2 * math.pi * i / n)) for i in range(n)]


def plus2d(size: float = 1, arm: float = 0.36, cx=0.0, cz=0.0) -> list[tuple[float, float]]:
    s, a = size / 2, size * arm / 2
    return [(cx + x, cz + z) for x, z in [(-a, -s), (a, -s), (a, -a), (s, -a), (s, a), (a, a), (a, s), (-a, s), (-a, a), (-s, a), (-s, -a), (-a, -a)]]


def heart2d(size: float = 1, cx=0.0, cz=0.0, n: int = 40) -> list[tuple[float, float]]:
    """Heart outline with a rounded tip, so a thick bevel stays clean."""
    raw = []
    for i in range(n):
        t = 2 * math.pi * i / n
        raw.append((16 * math.sin(t) ** 3, 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t) + 2.5))
    for _ in range(5):
        raw = [tuple((raw[i - 1][k] + 2 * raw[i][k] + raw[(i + 1) % n][k]) / 4 for k in (0, 1)) for i in range(n)]
    return [(cx + size * x / 32, cz + size * z / 32) for x, z in raw]


def plus(size=1.0, depth=0.3, loc=(0, 0, 0), colour="violet", rot=(0, 0, 0), arm=0.36):
    """Plus sign. Never rose on white and never white on rose: the Red Cross and Swiss emblems are protected."""
    return slab(plus2d(size, arm), depth, min(depth * 0.35, size * 0.07), loc, colour, rot)


def heart(size=1.0, depth=0.4, loc=(0, 0, 0), colour="rose", rot=(0, 0, 0)):
    """The simple heart symbol, puffed like a cushion; the tip stays clean at any size."""
    steps = [0.1 * i for i in range(11)]
    lobes = [((s * 0.235 * (1 - t) ** 0.8, 0, 0.17 - 0.56 * t), 0.275 - 0.19 * t) for s in (-1, 1) for t in steps]
    parts = [(p, r, (1, 0.75, 1)) for p, r in lobes] + [((0, 0, -0.02), 0.26, (1, 0.8, 1)), ((0, 0, -0.16), 0.20, (1, 0.8, 1))]
    return blob(parts, colour, loc, rot, scale=(size, depth / 0.42, size), smooth=3)


def tick(size=1.0, r=0.09, loc=(0, 0, 0), colour="porcelain"):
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
def reset() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def render(name: str, path: str, px: int = 256, samples: int = 96) -> None:
    """Build ARTS[name] in an empty scene and save a transparent PNG."""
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
    cam_d.ortho_scale = span * 1.08
    cam_d.clip_end = 1000
    cam = bpy.data.objects.new("cam", cam_d)
    bpy.context.collection.objects.link(cam)
    cam.location = centre + back * 20 * k
    cam.rotation_euler = back.to_track_quat("Z", "Y").to_euler()
    sc.camera = cam
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = _linear("#E9E6F6")
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.78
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

    light("key", -3.2, 4.2, 3.6, 3.4, 430, (1.0, 0.985, 0.96))
    light("fill", 4.0, -0.6, 3.4, 4.0, 80, (0.80, 0.74, 1.0))
    light("rim", 2.6, 2.6, -3.6, 2.0, 120, (0.93, 0.90, 1.0))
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
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
