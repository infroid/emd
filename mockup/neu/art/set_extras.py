"""Everyday extras: signs, safety, devices, delivery."""
from kit import *
from kit import _finish, _mesh, _mod


def _round(pts, n=3):
    """Round the corners of a closed outline before it is puffed or bevelled."""
    for _ in range(n):
        pts = [q for a, b in zip(pts, pts[1:] + pts[:1]) for q in ((a[0] * 0.75 + b[0] * 0.25, a[1] * 0.75 + b[1] * 0.25), (a[0] * 0.25 + b[0] * 0.75, a[1] * 0.25 + b[1] * 0.75))]
    return pts


def _puff(outline, depth=0.4, colour="violet", loc=(0, 0, 0), rot=(0, 0, 0), full=2.6, finish="clay", scale=(1, 1, 1)):
    """Inflate an outline [(x, z), ...] into a cushion facing the viewer. Higher `full` = flatter face, rounder edge."""
    bm = bmesh.new()
    cx, cz = (sum(p[k] for p in outline) / len(outline) for k in (0, 1))
    rings = []
    for a in [math.radians(-87 + 174 * i / 32) for i in range(33)]:
        s, y = math.cos(a) ** (2 / full), math.copysign(abs(math.sin(a)) ** (2 / full), a) * depth / 2
        rings.append([bm.verts.new((cx + (x - cx) * s, y, cz + (z - cz) * s)) for x, z in outline])
    n = len(outline)
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    for ring, y in ((rings[0], -depth / 2), (rings[-1], depth / 2)):
        c = bm.verts.new((cx, y, cz))
        for i in range(n):
            bm.faces.new((ring[i], ring[(i + 1) % n], c))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _finish(_mesh("puff", bm), colour, finish, loc, rot, scale)


@art("thermometer")
def thermometer():
    stem = cut(pill(0.40, 1.9, (0, 0, 0.27)), pill(0.15, 1.36, (0, -0.40, 0.36)), soften=0.03)
    parts = [
        stem,
        ball(0.56, (0, 0, -0.72), "rose", finish="gloss"),
        torus(0.41, 0.075, (0, 0, -0.27), "stone"),
        pill(0.115, 1.05, (0, -0.32, 0.12), "rose", finish="gloss"),
    ]
    a = math.radians(42)
    parts += [pill(0.045, 0.22, (0.39 * math.sin(a), -0.39 * math.cos(a), z), "violet", (0, 90, 42)) for z in (0.12, 0.42, 0.72)]
    group([group(parts, rot=(0, 0, -26))], rot=(0, 38, 0))


@art("allergy")
def allergy():
    petals = [_puff(_round([(-0.12, 0.12), (0.12, 0.12), (0.40, 0.52), (0.33, 0.94), (-0.33, 0.94), (-0.40, 0.52)]), 0.38, "violet_soft", rot=(0, a, 0)) for a in range(0, 360, 72)]
    seeds = [ball(0.055, (0.17 * math.sin(a), -0.32, 0.17 * math.cos(a)), "honey_soft") for a in (0, 1.257, 2.513, 3.770, 5.027)]
    group(petals + seeds + [ball(0.34, (0, -0.10, 0), "honey", (1, 0.75, 1))], (-0.18, 0, 0.05), (-8, 0, 0))
    tube([(-0.16, 0.10, -0.6), (-0.10, 0.10, -0.95), (0.0, 0.08, -1.26)], 0.10, "mint")
    _puff(_round([(0, 0), (0.22, 0.26), (0.68, 0.32), (0.52, -0.06), (0.2, -0.14)]), 0.2, "mint", (-0.03, 0.02, -1.08))
    for p, r in (((0.49, -0.1, 0.94), 0.21), ((0.90, -0.1, 0.66), 0.14), ((0.86, -0.1, 1.18), 0.15)):
        ball(r, p, "honey")


@art("shield")
def shield():
    half = [(0.42, 0.92), (0.92, 0.80), (0.95, 0.05), (0.72, -0.52), (0.28, -0.98)]
    out = _round([(0, 1.06)] + half + [(0, -1.12)] + [(-x, z) for x, z in reversed(half)])
    _puff(out, 0.66, "violet_soft", full=3)
    _puff([(x * 0.79, z * 0.79) for x, z in out], 0.60, "violet", (-0.04, -0.10, 0.0), full=3)
    tube([(-0.42, -0.40, 0.03), (-0.15, -0.41, -0.25), (0.30, -0.40, 0.32)], 0.13, "porcelain")


@art("lock")
def lock():
    tube([(-0.44, 0, -0.1), (-0.44, 0, 0.55), (-0.31, 0, 0.88), (0, 0, 1.01), (0.31, 0, 0.88), (0.44, 0, 0.55), (0.44, 0, -0.1)], 0.15, "stone")
    box((1.5, 0.80, 1.25), 0.30, (0, 0, -0.40), "violet")
    ball(0.215, (0, -0.39, -0.24), "porcelain", (1, 0.5, 1))
    tube([(0, -0.40, -0.30), (0, -0.40, -0.64)], [0.085, 0.115], "porcelain")


@art("mic")
def mic():
    dome = [(0.56 * math.cos(a), 0.62 + 0.56 * math.sin(a)) for a in (math.radians(d) for d in range(0, 91, 6))]
    lathe([(0, 0.0), (0.56, 0.0)] + dome, colour="stone")
    for z in (0.24, 0.43, 0.62):
        torus(0.545, 0.042, (0, 0, z), "violet_pale")
    lathe([(0, -0.74), (0.34, -0.72), (0.57, -0.48), (0.575, 0.0), (0.55, 0.05), (0, 0.05)], colour="violet", smooth_profile=True)
    torus(0.555, 0.07, (0, 0, 0.04), "violet_deep")
    tube([(-0.76, 0, -0.10), (-0.70, 0, -0.55), (-0.40, 0, -0.90), (0, 0, -1.0), (0.40, 0, -0.90), (0.70, 0, -0.55), (0.76, 0, -0.10)], 0.095, "violet_soft")
    pill(0.14, 1.84, (0, 0, -0.10), "violet_soft", (0, 90, 0))
    cyl(0.13, 0.3, (0, 0, -1.14), "violet_soft", bevel=0)
    lathe([(0, -1.44), (0.64, -1.44), (0.68, -1.30), (0.46, -1.18), (0, -1.16)], colour="violet_soft", smooth_profile=True)


@art("scooter")
def scooter():
    for x in (-0.84, 0.68):
        torus(0.26, 0.15, (x, 0, -0.68), "ink", (90, 0, 0))
        cyl(0.18, 0.26, (x, 0, -0.68), "stone", (90, 0, 0), 0.06)
    arch = [(-0.84 + 0.42 * math.cos(math.radians(a)), 0, -0.68 + 0.42 * math.sin(math.radians(a))) for a in (155, 118, 82, 45)]
    fuse([
        box((0.18, 0.72, 1.12), 0.085, (-0.44, 0, -0.02), rot=(0, 13, 0)),
        box((1.0, 0.58, 0.19), 0.09, (-0.06, 0, -0.55)),
        ball(0.54, (0.60, 0, -0.22), scale=(1.10, 0.62, 0.80)),
        tube(arch, 0.13, scale=(1, 1.7, 1)),
        ball(0.22, (-0.34, 0, 0.56), scale=(1, 1.2, 0.9)),
    ], "porcelain", smooth=8)
    box((0.66, 0.50, 0.20), 0.095, (0.30, 0, 0.17), "violet_deep")
    box((0.84, 0.84, 0.76), 0.15, (0.76, 0, 0.56), "violet")
    _puff(heart2d(0.46), 0.22, "porcelain", (0.76, -0.42, 0.56))
    tube([(-0.14, -0.52, 0.74), (-0.28, -0.28, 0.70), (-0.32, 0, 0.66), (-0.28, 0.28, 0.70), (-0.14, 0.52, 0.74)], 0.075, "slate")
    ball(0.15, (-0.53, -0.02, 0.56), "honey", (0.6, 1, 1))


@art("tick")
def tick_seal():
    n = 10
    out = [((1 + 0.035 * math.cos(n * t)) * math.sin(t), (1 + 0.035 * math.cos(n * t)) * math.cos(t)) for t in (2 * math.pi * i / 160 for i in range(160))]
    _puff(out, 0.66, "violet", full=5)
    torus(0.76, 0.055, (0, -0.31, 0), "violet_soft", (90, 0, 0))
    tick(1.12, 0.15, (-0.03, -0.36, 0))


@art("video")
def video():
    box((1.35, 0.86, 1.06), 0.28, (0.35, 0, 0), "violet")
    lathe([(0, 0), (0.30, 0), (0.31, 0.12), (0.50, 0.40), (0.52, 0.54), (0.42, 0.56), (0.38, 0.48), (0, 0.46)], (-0.27, 0, 0), "porcelain", (0, -90, 0), smooth_profile=True)
    ball(0.37, (-0.73, 0, 0), "ink", (0.36, 1, 1), finish="gloss")
    pill(0.13, 0.80, (0.35, 0, 0.58), "violet_deep", (0, 90, 0))
    ball(0.10, (0.76, -0.41, 0.26), "honey", (1, 0.6, 1))


@art("bag")
def bag():
    def ring(inset, z, w=0.76, d=0.44, g=0.13):
        w, d = w - inset, d - inset
        return [bm.verts.new((x, y, z)) for x, y in ((-w, -d), (w, -d), (w - g, 0), (w, d), (-w, d), (-w + g, 0))]
    bm = bmesh.new()  # one open paper bag: outside wall, rim, inside wall, floor
    rings = [ring(0, -1.0), ring(0, 0.5), ring(0.15, 0.5), ring(0.15, 0.02)]
    for a, b in zip(rings, rings[1:]):
        for i in range(6):
            bm.faces.new((a[i], a[(i + 1) % 6], b[(i + 1) % 6], b[i]))
    bm.faces.new(rings[0])
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    body = _finish(_mesh("bag", bm), "porcelain")
    body.data.materials.append(mat("violet_soft"))
    for i in (12, 13, 14, 15, 16, 17, 19):  # inside walls and floor
        body.data.polygons[i].material_index = 1
    _mod(body, "BEVEL", width=0.07, segments=8, limit_method="ANGLE", angle_limit=math.radians(40))
    _mod(body, "WEIGHTED_NORMAL")
    for y in (-0.42, 0.42):
        tube([(-0.34, y, 0.34), (-0.31, y, 0.82), (0, y, 1.02), (0.31, y, 0.82), (0.34, y, 0.34)], 0.08, "violet")
    parts = [pill(0.20, 0.92, colour="violet_soft"), lathe([(0.212, 0), (0.212, 0.26)] + [(0.212 * math.cos(math.radians(a)), 0.26 + 0.212 * math.sin(math.radians(a))) for a in range(0, 91, 9)], colour="violet")]
    group(parts, (-0.02, -0.48, -0.38), (0, 42, 0))
