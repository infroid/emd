"""Records and documents: folders, papers, cards, cover, sharing."""
from kit import *


def _round(pts, r=0.12, n=6):
    """Round every corner of an outline so a thick bevel stays clean. r = one radius or one per point."""
    out = []
    rs = r if hasattr(r, "__len__") else [r] * len(pts)
    for i, p in enumerate(pts):
        p, a, b = Vector(p), Vector(pts[i - 1]), Vector(pts[(i + 1) % len(pts)])
        s, e = p + (a - p).normalized() * rs[i], p + (b - p).normalized() * rs[i]
        for k in range(n + 1):
            t = k / n
            out.append(tuple(s * (1 - t) ** 2 + p * 2 * t * (1 - t) + e * t * t))
    return out


def _plate(outline, depth=0.2, bevel=0.06, loc=(0, 0, 0), colour="porcelain", rot=(0, 0, 0)):
    """Like slab() for small or concave outlines: a solid extruded sheet with soft rims, facing the viewer."""
    bm = bmesh.new()
    face = bm.faces.new([bm.verts.new((x, -depth / 2, z)) for x, z in outline])
    top = bmesh.ops.extrude_face_region(bm, geom=[face])["geom"]
    bmesh.ops.translate(bm, vec=(0, depth, 0), verts=[v for v in top if isinstance(v, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = _obj(bm)
    m = o.modifiers.new("Bevel", "BEVEL")
    m.width, m.segments, m.limit_method, m.angle_limit = bevel, 8, "ANGLE", math.radians(50)
    o.modifiers.new("Normals", "WEIGHTED_NORMAL")
    return _paint(o, colour, loc, rot)


def _obj(bm):
    me = bpy.data.meshes.new("part")
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("part", me)
    bpy.context.collection.objects.link(o)
    return o


def _paint(o, colour, loc=(0, 0, 0), rot=(0, 0, 0)):
    o.data.materials.append(mat(colour))
    o.location, o.rotation_euler = loc, [math.radians(a) for a in rot]
    for f in o.data.polygons:
        f.use_smooth = True
    return o


def _puff(size=0.5, loc=(0, 0, 0), colour="rose", rot=(0, 0, 0), depth=0.6):
    """Heart as a soft pillow with a clean tip at any size."""
    parts = [((s * 0.235 * (1 - t) ** 0.8, 0, 0.17 - 0.56 * t), 0.275 - 0.19 * t, (1, depth, 1)) for s in (-1, 1) for t in (0, 0.2, 0.4, 0.6, 0.8, 1)] + [((0, 0, -0.02), 0.26, (1, depth * 1.05, 1)), ((0, 0, -0.16), 0.20, (1, depth * 1.1, 1))]
    return blob(parts, colour, loc, rot, scale=(size, size, size), smooth=3)


def _lines(rows, y, colour="stone", h=0.11, d=0.10):
    """Lines of text as soft bars: rows = [(x_left, z, width), ...]."""
    for x, z, w in rows:
        box((w, d, h), 0.045, (x + w / 2, y, z), colour)


@art("records")
def records():
    back = [(-0.98, -0.72), (0.98, -0.72), (0.98, 0.62), (-0.10, 0.62), (-0.24, 0.84), (-0.98, 0.84)]
    _plate(_round(back, 0.13), 0.18, 0.07, (0, 0.24, 0), "violet_deep")
    box((1.66, 0.09, 1.34), 0.04, (0.04, 0.08, 0.10), "stone", (3, 3, 0))
    box((1.66, 0.09, 1.34), 0.04, (-0.02, -0.06, 0.02), "porcelain", (8, 0, 0))
    box((1.96, 0.52, 0.20), 0.09, (0, 0.05, -0.68), "violet_deep")
    group([box((2.0, 0.18, 1.18), 0.085, (0, 0, 0.59), "violet"), cyl(0.41, 0.12, (0, -0.11, 0.58), "porcelain", (90, 0, 0), 0.05),
           _puff(0.56, (0, -0.19, 0.60), "rose", depth=0.5)], (0, -0.20, -0.78), (17, 0, 0))


@art("report")
def report():
    box((1.66, 0.22, 1.96), 0.10, (0, 0, 0), "violet")
    box((1.38, 0.10, 1.62), 0.045, (0, -0.14, -0.07), "porcelain")
    box((0.42, 0.20, 0.42), 0.09, (0, -0.10, 0.96), "violet_soft")
    box((0.86, 0.30, 0.26), 0.11, (0, -0.15, 0.82), "violet_soft")
    _lines([(-0.50, 0.42, 1.0), (-0.50, 0.20, 0.66)], -0.20, h=0.12)
    for x, h, c in ((-0.34, 0.34, "violet"), (0.0, 0.52, "violet_soft"), (0.34, 0.72, "honey")):
        box((0.25, 0.16, h), 0.07, (x, -0.21, -0.74 + h / 2), c)


@art("pdf")
def pdf():
    f = 0.56
    page = [(-0.80, -1.0), (0.80, -1.0), (0.80, 1.0 - f), (0.80 - f, 1.0), (-0.80, 1.0)]
    _plate(_round(page, [0.16, 0.16, 0.10, 0.10, 0.16]), 0.32, 0.08, (0, 0, 0), "porcelain")
    _plate(_round([(0.80, 1.0 - f), (0.80 - f, 1.0), (0.80 - f, 1.0 - f)], [0.12, 0.12, 0.16]), 0.16, 0.05, (0, -0.17, 0), "violet_soft")
    _lines([(-0.52, 0.54, 0.50), (-0.52, 0.27, 1.04), (-0.52, 0.0, 1.04)], -0.16, "stone", 0.13)
    box((1.74, 0.44, 0.46), 0.10, (0, 0, -0.56), "rose")


@art("file-cabinet")
def file_cabinet():
    cut(box((1.62, 1.1, 2.0), 0.15, (0, 0.2, 0), "violet_pale"), box((1.34, 1.0, 0.74), 0.05, (0, -0.10, 0.46), "slate"))
    box((1.42, 0.12, 0.82), 0.05, (0, -0.34, -0.47), "violet_soft")
    box((1.34, 0.16, 0.74), 0.07, (0, -0.40, -0.47), "violet_pale")
    pill(0.10, 0.62, (0, -0.52, -0.42), "violet", (0, 90, 0))
    box((1.24, 1.1, 0.42), 0.05, (0, -0.52, 0.32), "violet_soft")
    box((1.42, 0.18, 0.68), 0.08, (0, -1.08, 0.38), "violet_pale")
    pill(0.10, 0.62, (0, -1.21, 0.42), "violet", (0, 90, 0))
    for i, c in enumerate(("violet", "violet_soft", "violet")):
        box((1.10, 0.14, 0.70), 0.06, (0, -0.86 + i * 0.22, 0.62 + 0.03 * i), c, (-6, 0, 0))


@art("idcard")
def idcard():
    box((2.1, 0.22, 1.46), 0.10, (0, 0, -0.16), "porcelain")
    box((0.90, 0.10, 1.04), 0.045, (-0.47, -0.11, -0.18), "violet_pale")
    group(person(1.0, "violet"), (-0.47, -0.15, -0.19), scale=(1, 0.5, 1))
    _lines([(0.14, 0.14, 0.70)], -0.12, "violet", 0.17, 0.12)
    _lines([(0.14, -0.17, 0.70), (0.14, -0.45, 0.46)], -0.12, "stone", 0.14, 0.12)
    box((0.52, 0.34, 0.28), 0.08, (0, 0, 0.60), "stone")
    tube([(-0.10, 0, 0.66), (-0.30, 0, 0.96), (0, 0, 1.24), (0.30, 0, 0.96), (0.10, 0, 0.66)], 0.075, "violet")


def _canopy(R=1.05, H=0.80, ribs=8):
    """Umbrella skin: puffed panels, scalloped hem, two violets."""
    bm = bmesh.new()
    U, V = ribs * 12, 24
    top = bm.verts.new((0, 0, H))
    rings = []
    for v in range(1, V + 1):
        a = math.radians(86) * v / V
        ring = []
        for u in range(U):
            t = math.sin(math.pi * (u % 12) / 12) ** 0.8
            f = v / V
            r = R * math.sin(a) * (1 - 0.05 * t * f)
            th = 2 * math.pi * (u / U) + math.radians(12)
            ring.append(bm.verts.new((r * math.cos(th), r * math.sin(th), H * math.cos(a) + 0.17 * t * f ** 5)))
        rings.append(ring)
    for u in range(U):
        w = (u + 1) % U
        m = (u // 12) % 2
        bm.faces.new((top, rings[0][u], rings[0][w])).material_index = m
        for a, b in zip(rings, rings[1:]):
            bm.faces.new((a[u], b[u], b[w], a[w])).material_index = m
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = _obj(bm)
    o.data.materials.append(mat("violet"))
    o.data.materials.append(mat("violet_soft"))
    for p in o.data.polygons:
        p.use_smooth = True
    m = o.modifiers.new("Solid", "SOLIDIFY")
    m.thickness, m.offset = 0.09, -1
    b = o.modifiers.new("Bevel", "BEVEL")
    b.width, b.segments, b.limit_method, b.angle_limit = 0.035, 4, "ANGLE", math.radians(50)
    return o


@art("insurance")
def insurance():
    at = (0.10, 0, 0.15)
    _canopy().location = at
    ball(0.10, (0.10, 0, 0.99), "violet_deep")
    tube([(0, 0, 0.7), (0, 0, 0.0), (0, 0, -0.70), (0.065, 0, -0.87), (0.22, 0, -0.94), (0.375, 0, -0.87), (0.44, 0, -0.70)], 0.09, "honey", loc=at)
    _puff(0.92, (-0.42, -0.30, -0.42), "porcelain", (0, -6, 0))


@art("upload")
def upload():
    blob([((-0.62, 0, -0.18), 0.42), ((0.66, 0, -0.20), 0.40), ((-0.18, 0, 0.22), 0.56), ((0.36, 0, 0.10), 0.46), ((0, 0, -0.26), 0.40, (1.6, 1, 0.85))], "violet_pale", smooth=5)
    arrow = [(0, 0.62), (0.60, 0.0), (0.22, 0.0), (0.22, -0.84), (-0.22, -0.84), (-0.22, 0.0), (-0.60, 0.0)]
    _plate(_round(arrow, [0.17, 0.15, 0.05, 0.12, 0.12, 0.05, 0.15]), 0.34, 0.09, (0, -0.56, -0.18), "violet", (0, 0, -13))


@art("share")
def share():
    a, b, c = (-0.62, 0, 0), (0.56, 0, 0.66), (0.56, 0, -0.66)
    tube([a, b], 0.14, "violet_soft")
    tube([a, c], 0.14, "violet_soft")
    ball(0.48, a, "violet")
    ball(0.42, b, "porcelain")
    ball(0.42, c, "porcelain")


@art("key")
def key():
    k = fuse([torus(0.42, 0.17, (0, 0, 0.66), rot=(90, 0, 0)), pill(0.18, 1.6, (0, 0, -0.38)), box((0.38, 0.32, 0.27), 0.09, (0.26, 0, -0.98)),
              box((0.32, 0.32, 0.25), 0.09, (0.22, 0, -0.58))], "honey")
    group([k], rot=(0, -45, 0))
    torus(0.27, 0.055, (-0.50, 0, 0.0), "stone", (90, 0, 58))
    tag = [(-0.30, -0.92), (0.30, -0.92), (0.30, -0.18), (0.12, 0.02), (-0.12, 0.02), (-0.30, -0.18)]
    group([_plate(_round(tag, 0.10), 0.18, 0.06, colour="violet_soft"), torus(0.10, 0.035, (0, -0.09, -0.14), "porcelain", (90, 0, 0))], (-0.50, 0, -0.16), (0, 8, 0))
