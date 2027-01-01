"""Trust and moods: safety, support, law, letters, children, reports, and the faces next to "smile"."""
from kit import *
from kit import _finish, _mesh


def _round(pts, n=3):
    """Round the corners of a closed outline before it is puffed."""
    for _ in range(n):
        pts = [q for a, b in zip(pts, pts[1:] + pts[:1]) for q in ((a[0] * 0.75 + b[0] * 0.25, a[1] * 0.75 + b[1] * 0.25), (a[0] * 0.25 + b[0] * 0.75, a[1] * 0.25 + b[1] * 0.75))]
    return pts


def _dense(pts, step=0.05):
    """Add points along the sides of a rounded outline, so it can be bent after it is puffed."""
    out = []
    for a, b in zip(pts, pts[1:] + pts[:1]):
        n = max(1, round(math.dist(a, b) / step))
        out += [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n)]
    return out


def _puff(outline, depth=0.4, colour="violet", loc=(0, 0, 0), rot=(0, 0, 0), full=3.0, warp=None):
    """Inflate an outline [(x, z), ...] into a cushion facing the viewer. Higher `full` = flatter face, rounder
    edge. warp(x, y, z) moves every point afterwards (a flag in the wind)."""
    bm = bmesh.new()
    n, steps = len(outline), 26
    cx, cz = (sum(p[k] for p in outline) / n for k in (0, 1))
    warp = warp or (lambda x, y, z: (x, y, z))

    def ring(i, side):
        s = math.sin(math.radians(90 * i / steps))
        y = side * depth / 2 * (1 - s**full) ** (1 / full)
        return [bm.verts.new(warp(cx + (x - cx) * s, y, cz + (z - cz) * s)) for x, z in outline]

    rings = [ring(i, -1) for i in range(1, steps)] + [ring(steps, 0)] + [ring(i, 1) for i in range(steps - 1, 0, -1)]
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    for r, side in ((rings[0], -1), (rings[-1], 1)):
        c = bm.verts.new(warp(cx, side * depth / 2, cz))
        for i in range(n):
            bm.faces.new((r[i], r[(i + 1) % n], c))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _finish(_mesh("puff", bm), colour, "clay", loc, rot)


def _star(r, loc, colour="violet", rot=(0, 0, 0)):
    pts = [((r if i % 2 == 0 else r * 0.56) * math.sin(math.pi * i / 5), (r if i % 2 == 0 else r * 0.56) * math.cos(math.pi * i / 5)) for i in range(10)]
    return _puff(_round(pts, 2), r * 0.8, colour, loc, rot, 2.4)


def _drop(r, loc, colour="violet_soft", rot=(0, 0, 0)):
    """Water drop, tip up, r = widest radius."""
    prof = [(1.35 * r * math.sin(a) * math.sin(a / 2) ** 1.2, 1.3 * r * math.cos(a)) for a in (math.radians(180 - 6 * i) for i in range(31))]
    return lathe(prof, loc, colour, rot, "gloss")


@art("shield")
def shield():
    half = [(0.40, 0.90), (0.94, 0.80), (0.97, 0.05), (0.74, -0.54), (0.28, -0.98)]
    out = _round([(0, 1.08)] + half + [(0, -1.14)] + [(-x, z) for x, z in reversed(half)])
    group([_puff(out, 0.84, "violet_soft", full=3.4), _puff([(x * 0.80, z * 0.80) for x, z in out], 0.60, "violet", (0, -0.18, 0), full=4),
           *new_objects(lambda: tick(1.12, 0.155, (-0.01, -0.48, 0.0)))], rot=(0, 0, -10))


@art("headset")
def headset():
    def cup(s):
        lathe([(0, 0), (0.42, 0), (0.46, 0.10), (0.44, 0.24), (0.30, 0.30), (0, 0.30)], (s * 0.80, 0, -0.28), "porcelain", (0, -s * 90, 0), scale=(1.12, 0.95, 1), smooth_profile=True)
        lathe([(0, 0), (0.44, 0), (0.46, 0.14), (0.36, 0.30), (0, 0.34)], (s * 0.76, 0, -0.28), "violet", (0, s * 90, 0), scale=(1.12, 0.95, 1), smooth_profile=True)

    def whole():
        tube([(-0.90, 0, -0.10), (-0.90, 0, 0.22), (-0.62, 0, 0.80), (0, 0, 1.04), (0.62, 0, 0.80), (0.90, 0, 0.22), (0.90, 0, -0.10)], 0.13, "violet")
        for s in (-1, 1):
            cup(s)
        tube([(-0.98, -0.12, -0.50), (-0.90, -0.42, -0.86), (-0.56, -0.70, -1.00), (-0.16, -0.80, -0.98)], 0.09, "violet_soft")
        pill(0.19, 0.48, (-0.02, -0.82, -0.97), "violet_deep", (0, 84, 0))

    group(new_objects(whole), rot=(0, 0, 2))


@art("phone")
def phone():
    def handset():
        ends = [box((0.66, 0.62, 0.52), 0.20, (0.16, 0, s * 0.86), rot=(0, s * 14, 0)) for s in (-1, 1)]
        grip = new_objects(lambda: tube([(-0.06, 0, 0.90), (-0.27, 0, 0.45), (-0.34, 0, 0), (-0.27, 0, -0.45), (-0.06, 0, -0.90)], [0.25, 0.23, 0.22, 0.23, 0.25]))
        fuse([*grip, *ends], "violet", smooth=5)
        for s in (-1, 1):
            cyl(0.21, 0.12, (0.47, 0, s * 0.93), "violet_pale", (0, 90 + s * 14, 0), 0.05)

    group([group(new_objects(handset), rot=(0, 0, -30))], rot=(0, -45, 0))
    for r in (0.42, 0.78):
        tube([(0.12 + r * math.cos(a), -0.1, 0.12 + r * math.sin(a)) for a in (math.radians(d) for d in (8, 27, 45, 63, 82))], 0.085, "violet_soft")


@art("letter")
def letter():
    def envelope():
        box((2.1, 0.34, 1.50), 0.16, (0, 0, 0), "porcelain")
        for s in (-1, 1):
            tube([(s * 0.90, -0.155, -0.60), (s * 0.50, -0.165, -0.28), (s * 0.12, -0.165, 0.02)], 0.042, "stone")
        _puff(_round([(-1.10, 0.80), (1.10, 0.80), (1.08, 0.52), (0.14, -0.24), (-0.14, -0.24), (-1.08, 0.52)]), 0.42, "violet", (0, -0.08, 0), full=6)
        lathe([(0, 0), (0.25, 0), (0.28, 0.09), (0.21, 0.16), (0, 0.16)], (0, -0.26, -0.14), "honey", (90, 0, 0), smooth_profile=True)

    group(new_objects(envelope), rot=(0, 0, -3))


@art("scales")
def scales():
    def balance():
        lathe([(0, -1.05), (0.54, -1.05), (0.56, -0.92), (0.30, -0.82), (0.14, -0.70), (0, -0.70)], colour="violet", smooth_profile=True)
        cyl(0.13, 1.7, (0, 0, -0.02), "violet", bevel=0.02, r2=0.10)
        tube([(-0.76, 0, 0.60), (-0.38, 0, 0.75), (0, 0, 0.72), (0.38, 0, 0.75), (0.76, 0, 0.60)], 0.11, "violet")
        ball(0.20, (0, 0, 0.92), "honey")
        bowl = [(0.45 * math.sin(a), -0.28 - 0.34 * math.cos(a)) for a in (math.radians(9 * i) for i in range(11))]
        for x in (-0.76, 0.76):
            for d in (-1, 1):
                tube([(x, 0, 0.58), (x + d * 0.20, 0, 0.14), (x + d * 0.39, 0, -0.30)], 0.055, "violet_soft")
            lathe(bowl + [(0.41, -0.23), (0.35, -0.29), (0.22, -0.42), (0, -0.46)], (x, 0, 0), "honey")

    group(new_objects(balance), rot=(0, 0, -18))


@art("bin")
def waste_bin():
    lathe([(0, -1.0), (0.54, -1.0), (0.61, -0.93), (0.76, 0.36), (0.74, 0.42), (0.68, 0.40), (0.64, 0.0), (0, 0.0)], colour="violet_pale")
    cyl(0.655, 0.06, (0, 0, 0.18), "ink")
    for d in range(0, 360, 30):
        a = math.radians(d + 6)
        tube([(r * math.sin(a), -r * math.cos(a), z) for r, z in ((0.625, -0.78), (0.685, -0.26), (0.74, 0.18))], 0.055, "violet_soft")
    lid = [lathe([(0, -0.10), (0.84, -0.10), (0.88, 0.02), (0.76, 0.14), (0.40, 0.24), (0, 0.26)], colour="violet", smooth_profile=True),
           *new_objects(lambda: tube([(-0.24, 0, 0.18), (-0.18, 0, 0.38), (0.18, 0, 0.38), (0.24, 0, 0.18)], 0.09, "violet"))]
    group(lid, (0.06, 0.04, 0.70), (0, 16, 0))


@art("teddy")
def teddy():
    def bear():
        ball(0.78, (0, 0, 0.32), "honey", (1.08, 0.94, 0.95))
        for s in (-1, 1):
            ball(0.30, (s * 0.62, 0.04, 0.90), "honey", (1, 0.7, 1))
            ball(0.18, (s * 0.63, -0.13, 0.90), "honey_soft", (1, 0.5, 1))
            ball(0.105, (s * 0.31, -0.655, 0.44), "ink", finish="gloss")
        ball(0.32, (0, -0.60, 0.14), "honey_soft", (1.12, 0.8, 0.88))
        ball(0.14, (0, -0.85, 0.24), "ink", (1.25, 0.7, 0.85), finish="gloss")
        lathe([(0, -1.05), (0.70, -1.05), (0.80, -0.92), (0.74, -0.58), (0.50, -0.30), (0, -0.20)], colour="honey", scale=(1, 0.75, 1), smooth_profile=True)
        for s in (-1, 1):
            _puff(_round([(s * 0.02, 0.10), (s * 0.50, 0.32), (s * 0.58, 0), (s * 0.50, -0.32), (s * 0.02, -0.10)]), 0.32, "violet", (0, -0.62, -0.42), full=2.4)
        ball(0.155, (0, -0.70, -0.42), "violet_deep", (0.9, 0.9, 1.1))

    group(new_objects(bear), rot=(0, 0, -16))


@art("flag")
def flag():
    lathe([(0, -1.10), (0.50, -1.10), (0.54, -0.98), (0.44, -0.84), (0, -0.82)], (-0.62, 0, 0), "violet", smooth_profile=True)
    pill(0.11, 2.2, (-0.62, 0, 0.04), "porcelain")
    x0, x1, z0, z1, r = -0.64, 1.05, -0.14, 1.0, 0.2
    cloth = _dense(_round([(x0 + r, z1), (x1 - r, z1), (x1, z1 - r), (x1, z0 + r), (x1 - r, z0), (x0 + r, z0), (x0, z0 + r), (x0, z1 - r)], 4), 0.03)

    def wind(x, y, z):
        w = math.sin((x - x0) * 4.4)
        return (x, y - 0.15 * w, z + 0.07 * w)

    _puff(cloth, 0.24, "rose", full=6, warp=wind)


# ---------------------------------------------------------------- moods: the ball of "smile", other features
def _on(x, z, lift=0.0):
    """Point on the face at (x, z)."""
    return (x, -math.sqrt(max(0.0, 1 - x * x - z * z)) * (1 + lift), z)


def _line(pts, r=0.066):
    tube([_on(*p) for p in pts], r, "ink")


def _eyes(r=0.13, z=0.10, x=0.34):
    for s in (-1, 1):
        ball(r, _on(s * x, z), "ink", (1, 0.55, 1.2), finish="gloss")
        ball(r * 0.30, _on(s * x - r * 0.32, z + r * 0.48, 0.09), "porcelain", (1, 0.6, 1))


def _brows(z=0.42, tilt=0.10):
    """Worried brows: the inner ends are the high ones."""
    for s in (-1, 1):
        _line([(s * 0.20, z + tilt), (s * 0.36, z + tilt * 0.55), (s * 0.52, z - tilt)], 0.05)


def _mood(features, colour="honey", cheeks="rose_soft"):
    def face():
        ball(1, colour=colour)
        for s in (-1, 1):
            ball(0.15, _on(s * 0.62, -0.17), cheeks, (1, 0.35, 0.72), (0, 0, s * 38))
        features()

    group(new_objects(face), rot=(-10, 0, -18))


@art("neutral")
def neutral():
    def features():
        _eyes(0.135, 0.12)
        _line([(-0.28, -0.34), (0, -0.34), (0.28, -0.34)])

    _mood(features)


@art("sad")
def sad():
    def features():
        _eyes(0.125, 0.04)
        _brows(0.36, 0.11)
        _line([(d, -0.36 - 0.20 * (d / 0.32) ** 2) for d in (-0.32, -0.19, 0, 0.19, 0.32)])

    _mood(features)


@art("dizzy")
def dizzy():
    def features():
        for s in (-1, 1):
            turn = [(0.03 + 0.19 * t / 600, math.radians(t)) for t in range(0, 601, 60)]
            _line([(s * 0.35 + r * math.cos(a), 0.10 + r * math.sin(a)) for r, a in turn], 0.046)
        _line([(-0.26, -0.40), (-0.13, -0.34), (0, -0.42), (0.13, -0.48), (0.26, -0.40)])

    _mood(features)
    back, right = Vector((-0.387, -0.869, 0.309)), Vector((0.914, -0.407, 0))  # towards the viewer, to the right
    for r, u, v, b, turn in ((0.27, -0.72, 0.66, 0.6, -16), (0.19, 0.04, 0.80, 0.9, 4), (0.24, 0.75, 0.69, 0.6, 14)):
        _star(r, right * u + back.cross(right) * v + back * b, "violet", (-18, turn, -24))


@art("sweat")
def sweat():
    def features():
        _eyes(0.125, 0.06)
        _brows(0.38, 0.09)
        ball(0.155, _on(0, -0.42), "ink", (1.2, 0.4, 0.72))
        for x, z, r in ((0.72, 0.38, 0.22), (-0.70, 0.46, 0.17)):
            _drop(r, _on(x, z, 0.12), rot=(0, 14 * x, 0))

    _mood(features)


@art("queasy")
def queasy():
    def features():
        for s in (-1, 1):  # eyes squeezed shut
            for d in (-1, 1):
                _line([(s * 0.50, 0.10 + d * 0.13), (s * 0.37, 0.10 + d * 0.07), (s * 0.23, 0.10 + d * 0.012)], 0.062)
        _line([(d / 100, -0.40 + 0.075 * math.cos(math.radians(d * 9))) for d in range(-40, 41, 5)])

    _mood(features, "mint_soft", "mint")