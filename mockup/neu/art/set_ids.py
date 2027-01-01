"""Proving who you are: health ID, licence, tax card, fingerprint, bank. Also the open lock next to "lock" and the "seen" sign."""
from kit import *
from kit import _arc, _finish, _mesh, _mod


def _rect(w, h, r=0.12, cx=0.0, cz=0.0):
    """Rectangle with true round corners."""
    mid = [(cx + sx * (w / 2 - r), cz + sz * (h / 2 - r), a) for sx, sz, a in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270))]
    return [(x + r * math.cos(t), z + r * math.sin(t)) for x, z, a in mid for t in _arc(a, a + 90, 8)]


def _plate(w, h, d, r, loc, colour, bevel=0.05, hole=None):
    """Standing plate with round corners, facing the viewer. hole = (w, h, r) of an opening in the middle."""
    return slab(_rect(w, h, r), d, bevel, loc, colour, holes=[_rect(*hole)] if hole else ())


def _fillet(pts, r=0.12, n=8):
    """Round every corner of an outline. r = one radius or one per point."""
    out, rs = [], r if hasattr(r, "__len__") else [r] * len(pts)
    for i, p in enumerate(pts):
        p, a, b = Vector(p), Vector(pts[i - 1]), Vector(pts[(i + 1) % len(pts)])
        s, e = p + (a - p).normalized() * rs[i], p + (b - p).normalized() * rs[i]
        out += [tuple(s * (1 - t) ** 2 + p * 2 * t * (1 - t) + e * t * t) for t in (k / n for k in range(n + 1))]
    return out


def _bar(x, z, w, y, colour, r=0.06):
    """A line of text as a soft bar that starts at x."""
    return pill(r, w, (x + w / 2, y, z), colour, (0, 90, 0))


@art("abha")
def abha():
    m, x0, z0 = 0.155, 0.36, 0.0  # one QR module, middle of the code

    def at(col, row):
        return x0 + (col - 3) * m, z0 + (3 - row) * m

    def whole():
        _plate(2.14, 1.52, 0.20, 0.22, (0, 0, 0), "violet", 0.07)
        _plate(1.26, 1.26, 0.12, 0.14, (x0, -0.10, z0), "porcelain", 0.04)
        for col, row in ((1, 1), (5, 1), (1, 5)):
            x, z = at(col, row)
            _plate(3 * m, 3 * m, 0.10, 0.09, (x, -0.17, z), "ink", 0.025, hole=(1.25 * m, 1.25 * m, 0.03))
        for col, row in ((3, 3), (4, 4), (6, 4), (5, 5), (4, 6), (6, 6)):
            x, z = at(col, row)
            box((0.95 * m, 0.08, 0.95 * m), 0.03, (x, -0.17, z), "ink")
        heart(0.50, 0.22, (-0.68, -0.14, 0.30), "porcelain")
        _bar(-0.90, -0.20, 0.44, -0.10, "violet_pale")
        _bar(-0.90, -0.44, 0.32, -0.10, "violet_pale")

    group(new_objects(whole), rot=(0, -3, -8))


def _solid(outline, depth, bevel, loc, colour):
    """Extruded sheet for shapes with sharp corners, where a slab would pinch: every edge gets the same soft rim."""
    bm = bmesh.new()
    face = bm.faces.new([bm.verts.new((x, -depth / 2, z)) for x, z in outline])
    top = bmesh.ops.extrude_face_region(bm, geom=[face])["geom"]
    bmesh.ops.translate(bm, vec=(0, depth, 0), verts=[v for v in top if isinstance(v, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = _finish(_mesh("solid", bm), colour, loc=loc)
    _mod(o, "BEVEL", width=bevel, segments=8, limit_method="NONE")
    _mod(o, "WEIGHTED_NORMAL")
    return o


@art("bank")
def bank():
    box((2.24, 1.30, 0.20), 0.08, (0, 0, -0.98), "violet")
    box((1.98, 1.08, 0.18), 0.07, (0, 0, -0.81), "violet_soft")
    box((1.62, 0.60, 1.0), 0.06, (0, 0.16, -0.24), "violet_soft")
    for x in (-0.72, -0.24, 0.24, 0.72):
        cyl(0.14, 0.90, (x, -0.32, -0.24), "porcelain", bevel=0.02, r2=0.125)
        for z in (-0.67, 0.19):
            box((0.37, 0.37, 0.13), 0.05, (x, -0.32, z), "porcelain")
    box((1.98, 1.08, 0.20), 0.07, (0, 0, 0.34), "porcelain")
    _solid([(-1.16, 0.42), (1.16, 0.42), (1.16, 0.60), (0, 1.22), (-1.16, 0.60)], 1.30, 0.08, (0, 0, 0), "violet")
    lathe([(0, 0), (0.24, 0), (0.26, 0.05), (0.24, 0.11), (0.18, 0.11), (0.16, 0.08), (0, 0.08)], (0, -0.63, 0.78), "honey", (90, 0, 0))


def _cushion(r, R=1.05, D=0.30, p=3.0):
    """How far the front of the pad stands out at distance r from its middle."""
    return D * (1 - min(r / R, 1) ** p) ** (1 / p)


@art("fingerprint")
def fingerprint():
    front = [(1.05 * math.sin(a), _cushion(1.05 * math.sin(a))) for a in _arc(90, 0, 40)]
    lathe([(0, -0.16), (0.92, -0.16), (1.02, -0.10)] + front, colour="violet_pale", rot=(90, 0, 0))

    def line(pts):
        tube([(x, -_cushion(math.hypot(x, z)) - 0.02, z) for x, z in pts], 0.08, "violet")

    def ridge(a, start, end, low):
        """Arch of half width a, from one angle to the other over the top; legs reach `low` times as deep."""
        pts = [(a * math.cos(t), 0.02 + a * math.sin(t) * (1.12 if math.sin(t) > 0 else low)) for t in _arc(start, end, 16)]
        line(pts)

    ridge(0.70, 210, -14, 1.2)
    ridge(0.70, -40, -68, 1.2)
    ridge(0.47, 228, -56, 1.45)
    ridge(0.24, 180, -40, 2.0)
    line([(0.0, 0.03), (-0.01, -0.22), (-0.07, -0.47), (-0.20, -0.72)])


@art("licence")
def licence():
    def car():
        body = [(-0.66, -0.22), (0.66, -0.22), (0.66, 0.14), (0.44, 0.18), (0.26, 0.54), (-0.24, 0.54), (-0.46, 0.18), (-0.66, 0.10)]
        slab(_fillet(body, [0.10, 0.10, 0.12, 0.08, 0.16, 0.16, 0.08, 0.10]), 0.36, 0.09, colour="violet")
        slab(_fillet([(-0.34, 0.16), (-0.03, 0.16), (-0.03, 0.42), (-0.19, 0.42)], 0.05), 0.08, 0.025, (0, -0.17, 0), "porcelain")
        slab(_fillet([(0.07, 0.16), (0.34, 0.16), (0.21, 0.42), (0.07, 0.42)], 0.05), 0.08, 0.025, (0, -0.17, 0), "porcelain")
        ball(0.075, (-0.62, -0.13, 0.0), "honey", (0.8, 1, 1))
        for x in (-0.36, 0.37):
            cyl(0.20, 0.18, (x, -0.12, -0.21), "ink", (90, 0, 0), 0.07)
            cyl(0.09, 0.06, (x, -0.21, -0.21), "porcelain", (90, 0, 0), 0.02)

    def whole():
        _plate(2.14, 1.62, 0.20, 0.22, (0, 0, 0), "violet_pale", 0.07)
        group(new_objects(car), (-0.12, -0.20, 0.23), scale=0.98)
        _bar(-0.84, -0.42, 1.68, -0.10, "porcelain", 0.075)
        _bar(-0.84, -0.63, 1.00, -0.10, "porcelain", 0.075)

    group(new_objects(whole), rot=(0, -3, 0))


@art("pan")
def pan():
    def whole():
        _plate(2.14, 1.44, 0.20, 0.22, (0, 0, 0), "honey_soft", 0.07)
        _plate(0.80, 1.00, 0.10, 0.12, (0.56, -0.10, 0.04), "porcelain", 0.035)
        ball(0.20, (0.56, -0.18, 0.22), "violet", (1, 0.7, 1.05))
        lathe([(0, -0.40), (0.32, -0.40), (0.33, -0.30), (0.24, -0.12), (0.10, -0.06), (0, -0.05)], (0.56, -0.13, 0.0), "violet", scale=(1, 0.45, 1), smooth_profile=True)
        _bar(-0.84, 0.42, 0.84, -0.10, "violet", 0.07)
        _bar(-0.84, 0.16, 0.56, -0.10, "violet", 0.07)
        sign = [(-0.86, -0.46), (-0.69, -0.12), (-0.58, -0.50), (-0.41, -0.20), (-0.30, -0.47), (-0.14, -0.32), (0.06, -0.40)]
        tube([(x, -0.12, z) for x, z in sign], 0.055, "violet")

    group(new_objects(whole), rot=(0, 4, 0))


@art("unlock")
def unlock():
    bow = new_objects(lambda: tube([(-0.88, 0, -0.22), (-0.88, 0, 0.0), (-0.75, 0, 0.33), (-0.44, 0, 0.46), (-0.13, 0, 0.33), (0, 0, 0.0), (0, 0, -0.38)], 0.15, "stone"))
    group(bow, (0.44, 0, 0.58), (0, 22, 0))
    box((1.5, 0.80, 1.25), 0.30, (0, 0, -0.40), "honey")
    ball(0.215, (0, -0.39, -0.24), "porcelain", (1, 0.5, 1))
    tube([(0, -0.40, -0.30), (0, -0.40, -0.64)], [0.085, 0.115], "porcelain")


def _almond(w, h, r):
    """Lens outline of half width w and half height h, whose two corners are round with radius r."""
    w, h = w - r, h - r
    R = (w * w + h * h) / (2 * h)
    a = math.degrees(math.asin(w / R))
    top = [((R + r) * math.sin(t), (R + r) * math.cos(t) - R + h) for t in _arc(-a, a, 28)]
    end = [(w + r * math.cos(t), r * math.sin(t)) for t in _arc(90 - a, a - 90, 10)][1:-1]
    return top + end + [(-x, -z) for x, z in top] + [(-x, -z) for x, z in end]


@art("seen")
def seen():
    """Someone looked at it. A sign, not the body part: that one is "eye"."""
    def whole():
        slab(_almond(1.10, 0.84, 0.24), 0.44, 0.16, colour="violet")
        slab(_almond(0.92, 0.67, 0.13), 0.20, 0.06, (0, -0.17, 0), "porcelain")
        lathe([(0, 0), (0.49, 0), (0.50, 0.07), (0.40, 0.18), (0, 0.22)], (0, -0.26, 0), "violet", (90, 0, 0), smooth_profile=True)
        lathe([(0, 0), (0.27, 0), (0.27, 0.05), (0.20, 0.10), (0, 0.12)], (0, -0.43, 0), "ink", (90, 0, 0), smooth_profile=True)
        ball(0.13, (-0.17, -0.51, 0.18), "porcelain", (1, 0.6, 1))

    group(new_objects(whole), rot=(0, 0, -6))
