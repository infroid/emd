"""Errands: the pharmacy, parcels, paying, time, place and pictures."""
from kit import *
from kit import _arc, _finish, _mesh


def _rect(w, h, r=0.12, cx=0.0, cz=0.0):
    """Rectangle with true round corners."""
    mid = [(cx + sx * (w / 2 - r), cz + sz * (h / 2 - r), a) for sx, sz, a in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270))]
    return [(x + r * math.cos(t), z + r * math.sin(t)) for x, z, a in mid for t in _arc(a, a + 90, 8)]


def _plate(w, h, d, r, loc, colour, bevel=0.05, rot=(0, 0, 0), hole=None, finish="clay"):
    """Standing plate with round corners, facing the viewer. hole = (w, h, r) of an opening in the middle."""
    return slab(_rect(w, h, r), d, bevel, loc, colour, rot, holes=[_rect(*hole)] if hole else (), finish=finish)


def _steps(length, b, n):
    """Positions along a side and how full the sheet is there: a quarter circle at both ends."""
    a = [math.radians(15 * i) for i in range(6)]
    ends = [(b * (1 - math.cos(t)), math.sin(t)) for t in a]
    return ends + [(b + (length - 2 * b) * i / n, 1.0) for i in range(n + 1)] + [(length - p, f) for p, f in ends[::-1]]


def _sheet(at, w, h, t, colour, n=(24, 48)):
    """Thick bent sheet with round rims. at(x, s) gives the middle of the sheet for x in 0..w and s in 0..h."""
    def side(x, s, d):
        e = 1e-3
        du, dv = (Vector(at(x + e, s)) - Vector(at(x - e, s))), (Vector(at(x, s + e)) - Vector(at(x, s - e)))
        return Vector(at(x, s)) + du.cross(dv).normalized() * d

    bm = bmesh.new()
    us, vs = _steps(w, t / 2, n[0]), _steps(h, t / 2, n[1])
    for k in (1, -1):
        g = [[bm.verts.new(side(x, s, k * t / 2 * fx * fs)) for s, fs in vs] for x, fx in us]
        for a, b in zip(g, g[1:]):
            for j in range(len(vs) - 1):
                bm.faces.new((a[j], b[j], b[j + 1], a[j + 1]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _finish(_mesh("sheet", bm), colour)


def _rupee(size, r, colour):
    """The rupee sign in soft tubes: two bars, a bowl and a leg, proud of the face of a coin."""
    k = size
    bowl = [(-0.06 + 0.27 * math.cos(t), 0.18 + 0.27 * math.sin(t)) for t in _arc(90, -90, 8)]
    lines = ([(-0.33, 0.45), (0.33, 0.45)], [(-0.33, 0.18), (0.33, 0.18)], [(-0.30, 0.45), *bowl, (-0.30, -0.09)], [(-0.30, -0.09), (0.17, -0.52)])
    return new_objects(lambda: [tube([(x * k + 0.03, -0.14, z * k + 0.03) for x, z in line], r, colour) for line in lines])


@art("shop")
def shop():
    box((1.84, 0.95, 1.56), 0.12, (0, 0.10, -0.24), "porcelain")
    box((2.10, 1.24, 0.18), 0.08, (0, 0.02, -0.99), "violet_soft")
    box((0.52, 0.12, 0.88), 0.055, (-0.50, -0.37, -0.50), "violet_deep")
    ball(0.05, (-0.34, -0.45, -0.50), "honey")
    box((0.86, 0.10, 0.70), 0.045, (0.38, -0.36, -0.36), "honey_soft", finish="glow")
    box((1.00, 0.30, 0.13), 0.06, (0.38, -0.44, -0.70), "violet")
    cyl(0.12, 0.26, (0.20, -0.47, -0.50), "violet", bevel=0.04)
    cyl(0.085, 0.10, (0.20, -0.47, -0.33), "porcelain", bevel=0.03)
    pill(0.085, 0.32, (0.54, -0.47, -0.55), "rose_soft", (0, 90, 0))
    n, w = 5, 0.41
    for i in range(n):  # the cloth falls in a quarter circle and ends in a scallop
        def at(x, s, i=i):
            a, hang = min(s, 1.0) * math.pi / 2, max(0, s - 1) / 0.1
            lobe = 0.05 + 0.16 * max(0, math.sin(math.pi * min(max(x / w, 0), 1))) ** 0.6
            return ((i - n / 2) * w + x, -0.28 - 0.58 * math.sin(a), 0.62 - 0.42 * (1 - math.cos(a)) - lobe * hang)
        _sheet(at, w, 1.10, 0.13, ("violet", "porcelain")[i % 2], (16, 40))
    box((2.08, 1.06, 0.18), 0.08, (0, 0.10, 0.62), "violet_soft")
    plus(0.72, 0.30, (0, -0.10, 1.02), "violet", arm=0.40)


@art("box", view=(-32, 26))
def parcel():
    cut(box((1.75, 1.50, 1.30), 0.12, colour="honey_soft"), box((3, 0.035, 0.12), 0.01, (0, 0, 0.66)), soften=0)
    box((0.42, 1.56, 0.10), 0.045, (0, 0, 0.635), "violet")
    for s in (-1, 1):
        box((0.42, 0.10, 0.50), 0.045, (0, 0.735 * s, 0.44), "violet")
    heart(0.60, 0.20, (0.40, -0.77, -0.27), "rose")


@art("card")
def card():
    _plate(1.95, 1.26, 0.14, 0.17, (0.14, 0.26, 0.24), "violet_pale", rot=(0, -20, 0))
    chip = [box((0.46, 0.12, 0.36), 0.05, (-0.60, -0.08, -0.08), "honey_soft"), tube([(-0.79, -0.14, -0.08), (-0.41, -0.14, -0.08)], 0.018, "honey"),
            *(tube([(x, -0.14, -0.22), (x, -0.14, 0.06)], 0.018, "honey") for x in (-0.68, -0.52))]
    front = [_plate(1.95, 1.26, 0.16, 0.17, (0, 0, 0), "violet", 0.06), _plate(1.95, 0.24, 0.18, 0.02, (0, 0, 0.32), "violet_pale", 0.02), *chip]
    front += [pill(0.055, w, (x, -0.08, -0.40), "violet_pale", (0, 90, 0)) for x, w in ((-0.60, 0.46), (0.50, 0.62))]
    group(front, (-0.06, -0.16, -0.14), (0, -1, 0))


def _coin(r, loc, rot=(0, 0, 0), extra=()):
    """Fat coin with a raised rim, its face turned to the viewer."""
    rim = [(0, -0.13), (r - 0.05, -0.13), (r, -0.08), (r, 0.10), (r - 0.05, 0.15), (r - 0.11, 0.15), (r - 0.16, 0.09), (0, 0.09)]
    return group([lathe(rim, colour="honey", rot=(90, 0, 0)), cyl(r - 0.15, 0.10, (0, -0.06, 0), "honey_soft", (90, 0, 0), 0.02), *extra], loc, rot)


@art("cash")
def cash():
    for i, x in enumerate((0.74, 0.80, 0.72, 0.78, 0.74)):
        _coin(0.60, (x, 0.44, -0.86 + 0.265 * i), (-90, 0, 0))
    _coin(0.94, (-0.30, -0.46, 0.0), (-12, 0, -14), _rupee(1.08, 0.078, "violet_deep"))


@art("receipt")
def receipt():
    def y(z):
        return 0.10 * math.sin(2.6 * z)

    def at(x, s):  # torn in waves at both ends
        wave = 0.10 * math.cos(2 * math.pi * x / 0.425)
        z = wave - 1.02 + s * (1.04 - wave)
        return (x - 0.85, y(z), z)

    def bar(x, z, w, h, d, colour):
        lean = math.degrees(math.atan((y(z + 0.01) - y(z - 0.01)) / 0.02))
        box((w, d, h), h * 0.3, (x, y(z) - 0.10, z), colour, (-lean, 0, 0))

    _sheet(at, 1.70, 2.0, 0.20, "porcelain", (72, 64))
    bar(0, 0.62, 0.62, 0.24, 0.14, "violet")
    for z, w in ((0.26, 0.62), (-0.05, 0.44)):
        bar(-0.58 + w / 2, z, w, 0.17, 0.12, "violet_soft")
        bar(0.43, z, 0.30, 0.17, 0.12, "violet_soft")
    bar(0, -0.50, 1.20, 0.34, 0.18, "violet")


@art("clock")
def clock():
    lathe([(0, -0.24), (0.84, -0.24), (1.0, -0.12), (1.0, 0.12), (0.92, 0.24), (0.80, 0.24), (0.76, 0.10), (0, 0.10)], colour="violet", rot=(90, 0, 0), smooth_profile=True)
    cyl(0.79, 0.10, (0, -0.13, 0), "porcelain", (90, 0, 0), 0.03)
    for i in range(12):
        a = math.radians(30 * i)
        big = i % 3 == 0
        ball(0.07 if big else 0.038, (0.62 * math.sin(a), -0.18, 0.62 * math.cos(a)), "violet" if big else "violet_soft", (1, 0.6, 1))
    for a, length, r in ((305, 0.38, 0.075), (60, 0.54, 0.06)):
        t = math.radians(a)
        tube([(0, -0.23, 0), (length * math.sin(t), -0.23, length * math.cos(t))], r, "ink")
    ball(0.12, (0, -0.25, 0), "honey", (1, 0.7, 1))


@art("pin")
def pin():
    cyl(0.64, 0.17, (0, 0, -1.04), "violet_pale", bevel=0.08)
    R, top = 0.75, 0.42
    side = [(R * math.cos(t), top + R * math.sin(t)) for t in _arc(-28, 90, 30)]
    x, z = side[0]
    leg = [(0.10 + (x - 0.10) * u ** 0.92, -0.92 + (z + 0.92) * u) for u in (i / 16 for i in range(16))]
    lathe([(0, -0.98), (0.06, -0.97), *leg, *side[:-1], (0, top + R)], colour="violet")
    ball(0.35, (-0.23, -0.54, top + 0.07), "porcelain", (1, 0.75, 1), (0, 0, -24))


@art("camera")
def camera():
    box((2.05, 0.66, 1.24), 0.20, (0, 0, -0.10), "violet")
    slab([(-0.52, 0), (-0.34, 0.36), (0.34, 0.36), (0.52, 0)], 0.56, 0.10, (0.06, 0, 0.40), "violet")
    box((2.07, 0.68, 0.20), 0.06, (0, 0, 0.24), "violet_pale")
    pill(0.13, 0.34, (-0.70, 0, 0.56), "honey")
    cyl(0.60, 0.34, (0.06, -0.40, -0.14), "porcelain", (90, 0, 0), 0.10)
    cyl(0.46, 0.16, (0.06, -0.55, -0.14), "violet_deep", (90, 0, 0), 0.05)
    ball(0.37, (0.06, -0.58, -0.14), "ink", (1, 0.45, 1), finish="gloss")
    ball(0.08, (-0.06, -0.74, 0.0), "porcelain", (1, 0.5, 1))
    box((0.40, 0.10, 0.15), 0.045, (0.06, -0.27, 0.56), "porcelain")


@art("photo")
def photo():
    _plate(2.1, 1.72, 0.30, 0.26, (0, 0, 0), "porcelain", 0.10, hole=(1.62, 1.24, 0.12))
    box((1.80, 0.10, 1.42), 0.04, (0, 0.06, 0), "violet_pale", finish="glow")
    ball(0.22, (0.40, -0.02, 0.24), "honey", (1, 0.5, 1))
    for c, high, wide, y, colour in ((0.50, 0.55, 0.95, 0.0, "violet_soft"), (-0.30, 0.86, 1.10, -0.05, "violet")):
        xs = [-0.80 + 1.60 * i / 40 for i in range(41)]
        top = [(x, -0.56 + high * math.exp(-((x - c) / wide / 0.5) ** 2)) for x in xs]
        slab([(-0.80, -0.66), *top, (0.80, -0.66)], 0.14, 0.04, (0, y, 0), colour)


@art("mobile")
def mobile():
    x, z = 0.44, 0.08
    talk = [_plate(1.08, 0.74, 0.26, 0.31, (x, -0.42, z), "porcelain", 0.10), slab([(x - 0.39, z - 0.15), (x - 0.45, z - 0.60), (x + 0.02, z - 0.26)], 0.26, 0.08, (0, -0.42, 0), "porcelain")]
    dots = [ball(0.10, (x + d, -0.56, z), "violet", (1, 0.6, 1)) for d in (-0.30, 0, 0.30)]
    parts = [_plate(1.30, 2.16, 0.28, 0.30, (0, 0, 0), "porcelain", 0.11), _plate(1.08, 1.94, 0.08, 0.20, (0, -0.13, 0), "violet", 0.03, finish="glow"),
             pill(0.05, 0.34, (0, -0.18, 0.80), "violet_deep", (0, 90, 0)), pill(0.045, 0.46, (0, -0.18, -0.80), "violet_pale", (0, 90, 0))]
    group([*parts, fuse(talk, smooth=2, detail=0.025), *dots], rot=(0, -8, 0))
