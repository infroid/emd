"""Medicines and devices, part b: creams, tubes, injections, drips and home devices."""
from kit import *


# ---------------------------------------------------------------- private helpers
def _chaikin(keys, n=3):
    pts = [Vector(k) for k in keys]
    for _ in range(n):
        q = [pts[0]]
        for a, b in zip(pts, pts[1:]):
            q += [a.lerp(b, 0.25), a.lerp(b, 0.75)]
        pts = q + [pts[-1]]
    return pts


def _skin(keys, z0, z1, colour, loc=(0, 0, 0), rot=(0, 0, 0), grow=0.0, bevel=0.05, finish="clay", sq=2.0, steps=28):
    """Soft-sided tube or bag: keys [(z, half width, half depth), ...] from bottom to top, taken between z0 and z1.
    grow lifts a second skin off the first (labels, bands). sq > 2 makes the section boxier."""
    ks = _chaikin(keys)
    bm, N, rings = bmesh.new(), 80, []
    for i in range(steps + 1):
        z = z0 + (z1 - z0) * i / steps
        a, b = next((p, q) for p, q in zip(ks, ks[1:]) if z <= q.x + 1e-6 or q is ks[-1])
        k = a.lerp(b, min(max((z - a.x) / max(b.x - a.x, 1e-6), 0), 1))
        ring = []
        for j in range(N):
            t = 2 * math.pi * j / N
            c, s = math.cos(t), math.sin(t)
            ring.append(bm.verts.new(((k.y + grow) * math.copysign(abs(c) ** (2 / sq), c), (k.z + grow) * math.copysign(abs(s) ** (2 / sq), s), z)))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for j in range(N):
            bm.faces.new((a[j], a[(j + 1) % N], b[(j + 1) % N], b[j]))
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[-1])
    o = _finish_skin(bm, colour, finish, loc, rot)
    if bevel:
        m = o.modifiers.new("Bevel", "BEVEL")
        m.width, m.segments, m.limit_method, m.angle_limit = bevel, 6, "ANGLE", math.radians(50)
    return o


def _finish_skin(bm, colour, finish, loc, rot):
    me = bpy.data.meshes.new("skin")
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("skin", me)
    bpy.context.collection.objects.link(o)
    o.location, o.rotation_euler = loc, [math.radians(a) for a in rot]
    me.materials.append(mat(colour, finish))
    for p in me.polygons:
        p.use_smooth = True
    return o


def _dome(outline, depth, colour, loc=(0, 0, 0), rot=(0, 0, 0), finish="clay", tip=(0, 0), steps=16):
    """Puffed cup standing on a flat outline [(x, z), ...], bulging towards the viewer. tip shifts the highest point."""
    bm, rings, n = bmesh.new(), [], len(outline)
    for i in range(steps):
        a = math.pi / 2 * i / steps
        s, d = math.cos(a) ** 0.75, math.sin(a)
        rings.append([bm.verts.new((x * s + tip[0] * (1 - s), -depth * d, z * s + tip[1] * (1 - s))) for x, z in outline])
    for p, q in zip(rings, rings[1:]):
        for j in range(n):
            bm.faces.new((p[j], p[(j + 1) % n], q[(j + 1) % n], q[j]))
    top = bm.verts.new((tip[0], -depth, tip[1]))
    for j in range(n):
        bm.faces.new((rings[-1][j], rings[-1][(j + 1) % n], top))
    bm.faces.new(rings[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _finish_skin(bm, colour, finish, loc, rot)


def _drop(r, loc, colour, finish="gloss", rot=(0, 0, 0), scale=(1, 1, 1), tall=2.5):
    """Teardrop with a soft tip, standing on its round end; loc = centre of the round part."""
    prof = [(r * math.sin(math.radians(a)), -r * math.cos(math.radians(a))) for a in range(0, 106, 7)]
    x, z = prof[-1]
    top = r * (tall - 1)
    prof += [(x * (1 - t) ** 0.95 * (1 - 0.30 * t), z + (top - z) * t) for t in (0.15, 0.3, 0.45, 0.6, 0.75, 0.87)]
    prof += [(prof[-1][0] * 0.72, top * 0.955), (prof[-1][0] * 0.35, top * 0.99), (0, top)]
    return lathe(prof, loc, colour, rot, finish, scale)


# ---------------------------------------------------------------- creams and tubes
@art("cream")
def cream():
    lathe([(0, -0.78), (0.70, -0.78), (0.88, -0.76), (0.91, -0.56), (0.91, -0.18), (0.90, 0.0), (0.72, 0.02)], colour="violet", smooth_profile=True)
    lathe([(0.60, -0.10), (0.78, -0.10), (0.80, 0.0), (0.80, 0.10), (0.75, 0.15), (0.69, 0.13), (0.66, 0.04), (0, 0.04)], colour="violet_pale")
    pts, rad = [], []
    for i in range(27):
        t = i / 26
        a = t * 2 * math.pi * 2.6 - 1.2
        R = 0.42 * (1 - t) ** 0.8
        pts.append((R * math.cos(a), R * math.sin(a), 0.12 + 0.80 * t ** 0.9))
        rad.append(0.25 * (1 - t) ** 0.6 + 0.05)
    tube(pts, rad, "porcelain")
    ball(0.5, (0, 0, 0.1), "porcelain", (1.2, 1.2, 0.5))
    lid = [cyl(0.66, 0.26, (0, 0, 0), "violet_soft", bevel=0.09), torus(0.50, 0.03, (0, 0, 0.12), "violet_pale")]
    group(lid, loc=(0.98, -0.52, -0.22), rot=(62, 0, 38))


_OINT = [(-0.72, 0.28, 0.28), (-0.62, 0.42, 0.38), (-0.25, 0.47, 0.40), (0.35, 0.40, 0.26), (0.8, 0.53, 0.08), (1.05, 0.50, 0.07)]


@art("ointment")
def ointment():
    parts = [
        _skin(_OINT, -0.70, 1.02, "porcelain", bevel=0.05),
        _skin(_OINT, -0.30, 0.40, "violet", grow=0.014, bevel=0.012),
        box((1.10, 0.22, 0.24), 0.10, (0, 0, 1.0), "violet_soft"),
        cyl(0.22, 0.30, (0, 0, -0.80), "violet_deep", bevel=0.05),
        plus(0.36, 0.10, (0, -0.40, 0.05), "porcelain", (-9, 0, 0)),
    ]
    group(parts, rot=(0, 50, 0), loc=(0.05, 0, 0.20))
    tube([(-0.58, 0, -0.32), (-0.80, 0, -0.56), (-0.76, -0.06, -0.86), (-0.46, -0.10, -0.90), (-0.20, -0.10, -0.74), (0.06, -0.10, -0.82), (0.36, -0.10, -0.96), (0.68, -0.10, -0.84), (0.72, -0.10, -0.54), (0.50, -0.10, -0.46), (0.42, -0.10, -0.62)],
         [0.16, 0.18, 0.19, 0.185, 0.175, 0.175, 0.17, 0.15, 0.12, 0.09, 0.05], "honey_soft", finish="gloss")


_GEL = [(-0.52, 0.38, 0.36), (-0.2, 0.42, 0.38), (0.4, 0.50, 0.28), (0.85, 0.56, 0.08), (1.1, 0.56, 0.07)]


@art("gel")
def gel():
    _skin(_GEL, -0.52, 1.08, "violet", bevel=0.05)
    box((1.18, 0.20, 0.20), 0.08, (0, 0, 1.06), "violet_soft")
    _skin(_GEL, -0.22, 0.52, "porcelain", grow=0.014, bevel=0.012)
    plus(0.42, 0.12, (0, -0.33, 0.14), "violet", (-14, 0, 0))
    cyl(0.44, 0.24, (0, 0, -0.60), "porcelain", bevel=0.05)
    cyl(0.46, 0.26, (0, 0, -0.84), "porcelain", bevel=0.09)
    box((0.26, 0.14, 0.10), 0.045, (0, -0.44, -0.72), "violet_soft")
    _drop(0.33, (0.72, -0.42, -0.64), "violet_soft", "gloss")


# ---------------------------------------------------------------- injections and drips
@art("injection")
def injection():
    parts = [
        cyl(0.35, 0.74, (0, 0, -0.16), "violet", bevel=0.10, finish="gloss"),
        cyl(0.345, 0.50, (0, 0, 0.36), "violet_pale", bevel=0.04, finish="glass"),
        cyl(0.30, 0.12, (0, 0, 0.27), "violet_deep", bevel=0.05),
        box((1.16, 0.36, 0.20), 0.095, (0, 0, 0.66), "violet_soft"),
        cyl(0.13, 0.80, (0, 0, 0.72), "porcelain", bevel=0.03),
        cyl(0.38, 0.20, (0, 0, 1.16), "porcelain", bevel=0.09),
        cyl(0.13, 0.26, (0, 0, -0.62), "violet_soft", bevel=0.05, r2=0.24),
        cyl(0.045, 0.50, (0, 0, -0.95), "slate", bevel=0.01, r2=0.055),
    ]
    parts += [box((w, 0.06, 0.06), 0.028, (-0.02 - w / 2 + 0.16, -0.335, z), "porcelain") for w, z in ((0.32, 0.06), (0.22, -0.12), (0.32, -0.30))]
    group(parts, rot=(0, 44, 0))


_BAG = [(-0.42, 0.44, 0.14), (-0.30, 0.70, 0.25), (0.1, 0.72, 0.28), (0.7, 0.70, 0.20), (0.95, 0.62, 0.11)]


@art("iv")
def iv():
    _skin(_BAG, 0.24, 0.92, "violet_pale", finish="glass", bevel=0.05, sq=3.2)
    _skin(_BAG, -0.40, 0.30, "violet", finish="gloss", grow=0.004, bevel=0.03, sq=3.2)
    plus(0.46, 0.12, (0, -0.27, -0.03), "porcelain", (-2, 0, 0))
    box((1.10, 0.22, 0.22), 0.10, (0, 0, 0.94), "porcelain")
    torus(0.15, 0.06, (0, 0, 1.13), "porcelain", (90, 0, 0))
    tube([(-0.17, -0.02, 1.40), (-0.06, -0.02, 1.24), (0.14, 0, 1.24), (0.42, 0.03, 1.36), (0.74, 0.05, 1.40), (0.96, 0.05, 1.28), (1.03, 0.05, 1.02), (1.03, 0.05, 0.0), (1.03, 0.05, -1.10)], 0.09, "stone")
    cyl(0.36, 0.17, (1.03, 0.05, -1.14), "stone", bevel=0.07)
    cyl(0.12, 0.20, (0, 0, -0.48), "porcelain", bevel=0.03)
    cyl(0.21, 0.40, (0, 0, -0.72), "violet_soft", bevel=0.08, finish="gloss")
    tube([(0, 0, -0.88), (-0.04, 0, -1.06), (-0.30, 0, -1.16), (-0.62, 0, -1.02), (-0.80, 0, -0.70)], 0.075, "violet_soft")


@art("nebulizer")
def nebulizer():
    box((1.20, 0.80, 0.80), 0.20, (0.92, 0.20, -0.66), "violet")
    box((1.23, 0.83, 0.22), 0.10, (0.92, 0.20, -0.97), "violet_deep")
    cyl(0.20, 0.14, (1.12, -0.22, -0.54), "porcelain", (90, 0, 0), 0.05)
    face = [(0, 0.76), (0.26, 0.70), (0.34, 0.34), (0.58, 0.04), (0.62, -0.34), (0.38, -0.58), (0, -0.62)]
    rim = _ring(face + [(-x, z) for x, z in face[-2:0:-1]])
    parts = [_dome(rim, 0.66, "violet_pale", tip=(0, -0.16)), tube([(x, 0, z) for x, z in rim[::6]], 0.10, "violet", closed=True),
             cyl(0.19, 0.34, (0, -0.62, -0.20), "violet_soft", (90, 0, 0), 0.06), cyl(0.23, 0.50, (0, -0.74, -0.44), "mint_soft", bevel=0.08, finish="gloss"),
             *new_objects(lambda: tube([(-0.54, 0.02, 0.0), (-0.58, 0.36, 0.08), (-0.10, 0.62, 0.12), (0.20, 0.36, 0.08), (0.20, 0.0, 0.0)], 0.075, "stone"))]
    parts += [ball(0.06, (x * 0.72, -0.47, z * 0.72 - 0.045), "violet") for x, z in ((-0.46, 0.14), (-0.56, -0.12), (-0.54, -0.38))]
    group(parts, loc=(-0.42, -0.20, 0.44), rot=(0, 0, 24), scale=1.12)
    tube([(-0.08, -0.95, -0.20), (-0.08, -0.95, -0.72), (0.12, -0.86, -1.02), (0.42, -0.60, -0.94), (0.60, -0.17, -0.62)], 0.08, "violet_soft")


def _ring(points, n=4):
    """Closed Chaikin smoothing for a 2D outline."""
    for _ in range(n):
        points = [q for a, b in zip(points, points[1:] + points[:1]) for q in ((a[0] * 0.75 + b[0] * 0.25, a[1] * 0.75 + b[1] * 0.25), (a[0] * 0.25 + b[0] * 0.75, a[1] * 0.25 + b[1] * 0.75))]
    return points


# ---------------------------------------------------------------- devices
@art("glucometer")
def glucometer():
    body = _ring([(-0.68, 0.95), (0.68, 0.95), (0.74, 0.2), (0.56, -0.72), (-0.56, -0.72), (-0.74, 0.2)], 3)
    slab(body, 0.44, 0.15, (0, 0, 0.15), "violet")
    box((1.04, 0.12, 0.72), 0.055, (0, -0.21, 0.53), "violet_deep")
    box((0.88, 0.08, 0.56), 0.035, (0, -0.26, 0.53), "violet_pale", finish="glow")
    for x, h in ((-0.25, 0.16), (0, 0.27), (0.25, 0.38)):
        box((0.15, 0.06, h), 0.028, (x, -0.30, 0.34 + h / 2), "violet")
    cyl(0.18, 0.12, (0, -0.24, -0.16), "porcelain", (90, 0, 0), 0.045)
    box((0.42, 0.12, 0.70), 0.05, (0, 0, -0.80), "violet_pale")
    box((0.44, 0.14, 0.12), 0.05, (0, 0, -0.71), "honey")
    _drop(0.165, (0, -0.10, -1.05), "rose")


@art("heartmonitor")
def heartmonitor():
    tube([(-0.44, 0, 0.74), (-0.38, 0, 0.98), (0.38, 0, 0.98), (0.44, 0, 0.74)], 0.09, "violet")
    box((2.05, 0.50, 1.50), 0.20, (0, 0, 0.08), "porcelain")
    box((1.76, 0.12, 0.98), 0.055, (0, -0.24, 0.22), "ink", finish="gloss")
    beat = [(-0.74, 0), (-0.50, 0), (-0.36, 0.01), (-0.27, 0.12), (-0.18, 0.01), (-0.12, -0.04), (-0.03, 0.34), (0.02, 0.34), (0.13, -0.26), (0.18, -0.26), (0.27, -0.01), (0.38, 0), (0.74, 0)]
    tube([(x, -0.32, 0.18 + z) for x, z in beat], 0.05, "mint_soft", finish="glow")
    for i, c in enumerate(("violet", "violet_soft", "violet_pale")):
        cyl(0.09, 0.10, (0.24 + i * 0.27, -0.26, -0.47), c, (90, 0, 0), 0.03)
    heart(0.30, 0.12, (-0.66, -0.27, -0.46), "rose")
    box((1.20, 0.56, 0.18), 0.085, (0, 0, -0.71), "violet")


@art("scan")
def scan():
    box((1.24, 0.16, 1.58), 0.07, (0, 0, 0), "porcelain")
    for z, w in ((0.54, 0.46), (0.29, 0.84), (-0.29, 0.84), (-0.54, 0.62)):
        box((w, 0.07, 0.11), 0.034, (-0.42 + w / 2, -0.09, z), "stone")
    for sx in (-1, 1):
        for sz in (-1, 1):
            tube([(sx * 0.44, -0.10, sz * 0.96), (sx * 0.66, -0.10, sz * 0.96), (sx * 0.77, -0.10, sz * 0.93), (sx * 0.80, -0.10, sz * 0.82), (sx * 0.80, -0.10, sz * 0.60)], 0.09, "violet")
    box((1.90, 0.18, 0.15), 0.07, (0, -0.17, 0.0), "violet", finish="glow")