"""Measures and care: pressure, weight, steps, temperature, sugar, tests, scans, stays, vaccines."""
from kit import *
from kit import _finish, _mesh


# ---------------------------------------------------------------- private helpers
def _round(pts, n=3):
    """Round the corners of a closed outline."""
    for _ in range(n):
        pts = [q for a, b in zip(pts, pts[1:] + pts[:1]) for q in ((a[0] * 0.75 + b[0] * 0.25, a[1] * 0.75 + b[1] * 0.25), (a[0] * 0.25 + b[0] * 0.75, a[1] * 0.25 + b[1] * 0.75))]
    return pts


def _rect(w, h, r):
    """Rectangle outline with round corners."""
    return [(sx * (w / 2 - r) + r * math.cos(a), sz * (h / 2 - r) + r * math.sin(a)) for sx, sz, q in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)) for a in (math.radians(q + 10 * i) for i in range(10))]


def _ease(keys, u):
    """Read a value off [(u, value), ...] with soft easing between the keys."""
    for (a, p), (b, q) in zip(keys, keys[1:]):
        if u <= b:
            t = max(0.0, min(1.0, (u - a) / (b - a)))
            return p + (q - p) * t * t * (3 - 2 * t)
    return keys[-1][1]


def _loft(ring, colour, us=48, ts=48):
    """Closed skin over ring(u, t) -> (x, y, z), u from -1 to 1 along the object, t around it in degrees."""
    bm = bmesh.new()
    rows = [[bm.verts.new(ring(-math.cos(math.pi * (i + 0.5) / us), 360 * j / ts)) for j in range(ts)] for i in range(us)]
    for a, b in zip(rows, rows[1:]):
        for j in range(ts):
            bm.faces.new((a[j], b[j], b[(j + 1) % ts], a[(j + 1) % ts]))
    bm.faces.new(rows[0])
    bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _finish(_mesh("loft", bm), colour)


def _drop(r, loc):
    """Drop of blood; loc = centre of the round part."""
    prof = [(0, -1), (0.62, -0.98), (1.02, -0.5), (1.0, 0.1), (0.66, 0.72), (0.34, 1.24), (0.16, 1.66), (0, 1.74)]
    return lathe([(x * r, z * r) for x, z in prof], loc, "rose", finish="gloss", smooth_profile=True)


def _dial(r, needle=38):
    """Round gauge facing the viewer: rim, face, marks and a needle (degrees from upright, clockwise)."""
    k = r / 0.5
    cyl(r, 0.24 * k, (0, 0, 0), "violet_soft", (90, 0, 0), 0.08 * k)
    cyl(0.40 * k, 0.10 * k, (0, -0.10 * k, 0), "porcelain", (90, 0, 0), 0.03 * k)
    for a in (-100, -50, 0, 50, 100):
        s, c = math.sin(math.radians(a)), math.cos(math.radians(a))
        ball(0.042 * k, (0.30 * k * s, -0.155 * k, 0.30 * k * c), "violet", (1, 0.5, 1))
    s, c = math.sin(math.radians(needle)), math.cos(math.radians(needle))
    tube([(-0.07 * k * s, -0.19 * k, -0.07 * k * c), (0.27 * k * s, -0.19 * k, 0.27 * k * c)], [0.062 * k, 0.04 * k], "rose")
    ball(0.085 * k, (0, -0.19 * k, 0), "rose", (1, 0.7, 1))


# ---------------------------------------------------------------- measuring at home
def _wrap(R, h, colour, a0, a1, thick=0.14):
    """Soft strap rolled around the z axis, its end lying over its start."""
    bm, rows, n, m = bmesh.new(), [], 120, 32
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        end = (1 - abs(2 * i / n - 1) ** 40) ** 0.3
        c = R + thick * 1.05 * max(0.0, min(1.0, (a - 510) / 50))
        rows.append([])
        for k in range(m):
            t = 2 * math.pi * k / m
            x, z = (math.copysign(abs(f(t)) ** 0.35, f(t)) for f in (math.cos, math.sin))
            d = c + thick / 2 * x * max(end, 0.05)
            rows[-1].append(bm.verts.new((d * math.cos(math.radians(a)), d * math.sin(math.radians(a)), h / 2 * z * (0.8 + 0.2 * end))))
    for a, b in zip(rows, rows[1:]):
        for k in range(m):
            bm.faces.new((a[k], b[k], b[(k + 1) % m], a[(k + 1) % m]))
    bm.faces.new(rows[0])
    bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _finish(_mesh("wrap", bm), colour)


@art("cuff")
def cuff():
    group([_wrap(0.70, 0.86, "violet", 215, 610), _wrap(0.70, 0.70, "violet_soft", 578, 616, 0.17)], (-0.14, 0.30, 0.36), (52, 16, 0))
    tube([(0.0, -0.40, -0.10), (-0.40, -0.66, -0.20), (-0.70, -0.62, -0.50)], 0.08, "slate")
    lathe([(0, -0.44), (0.22, -0.42), (0.37, -0.18), (0.33, 0.14), (0.17, 0.34), (0.13, 0.46), (0, 0.46)], (-0.72, -0.56, -0.80), "ink", (0, 14, 0), smooth_profile=True)
    group(new_objects(lambda: _dial(0.64)), (0.42, -0.62, -0.32), (-6, 0, -16))


@art("scale", view=(-18, 50))
def scale():
    slab(_rect(2.0, 2.0, 0.5), 0.30, 0.12, (0, 0, -0.17), "violet_deep", (-90, 0, 0))
    slab(_rect(2.0, 2.0, 0.5), 0.26, 0.11, (0, 0, 0.05), "violet", (-90, 0, 0))
    group(new_objects(lambda: _dial(0.53, 30)), (0, 0.39, 0.18), (-90, 0, 0))
    sole = [(0, -0.44), (0.16, -0.34), (0.13, -0.08), (0.21, 0.14), (0.10, 0.30), (-0.10, 0.27), (-0.19, 0.08), (-0.14, -0.12), (-0.16, -0.34)]
    for s in (-1, 1):
        slab([(-s * x, z) for x, z in sole][::s], 0.14, 0.05, (0.53 * s, -0.50, 0.20), "violet_pale", (-90, 0, 0), smooth=True)
        for x, y, r in ((0.12, 0.40, 0.095), (-0.05, 0.39, 0.075), (-0.18, 0.30, 0.065)):
            ball(r, ((0.53 - x) * s, y - 0.50, 0.22), "violet_pale", (1, 1, 0.7))


def _upper(u, t, lift=0.0):
    """Point on the shoe, u from toe (-1) to heel (1), t = 0 near the ground at the back, 90 on top, 180 at the front."""
    w = _ease([(-1, 0.36), (-0.5, 0.42), (0.4, 0.33), (1, 0.32)], u) * (1 - abs(u) ** (3.4 if u < 0 else 4)) ** 0.36
    lo = _ease([(-1, -0.30), (0.0, -0.40), (1, -0.40)], u)
    top = _ease([(-1, 0.10), (-0.62, 0.14), (0.10, 0.42), (0.5, 0.42), (1, 0.50)], u)
    h = (top - lo) * (1 - max(0.0, -u) ** 7) ** 0.5 * (1 - max(0.0, u) ** 10) ** 0.3
    c, s = math.cos(math.radians(t)), math.sin(math.radians(t))
    return (u, (w + lift) * math.copysign(abs(c) ** 0.75, c), lo + (h + lift if s > 0 else 0.05) * math.copysign(abs(s) ** 0.75, s))


def _sole(u, t):
    """Point on the sole under it, a little longer and wider."""
    w = _ease([(-1, 0.41), (-0.5, 0.47), (0.3, 0.37), (1, 0.40)], u) * (1 - abs(u) ** (3.4 if u < 0 else 4)) ** 0.34
    lo = _ease([(-1, -0.52), (0.0, -0.68), (1, -0.62)], u)
    hi = _ease([(-1, -0.22), (0.0, -0.36), (1, -0.24)], u)
    k = (1 - abs(u) ** 14) ** 0.5
    c, s = math.cos(math.radians(t)), math.sin(math.radians(t))
    return (u * 1.06, w * math.copysign(abs(c) ** 0.5, c), (lo + hi) / 2 + k * (hi - lo) / 2 * math.copysign(abs(s) ** 0.6, s))


def _trainer():
    fuse([_loft(_upper, "violet"), ball(0.1, (0, 0, -0.2))], smooth=3)
    fuse([_loft(_sole, "porcelain"), ball(0.1, (0, 0, -0.5))], smooth=3)
    ball(0.27, (0.50, 0, 0.42), "violet_deep", (1.2, 0.8, 0.3), (0, -8, 0))
    torus(0.28, 0.095, (0.50, 0, 0.44), "violet_soft", (0, -8, 0), (1.26, 0.88, 1))
    ball(0.22, (0.06, 0, 0.44), "violet_soft", (0.55, 1, 1.15), (0, 32, 0))
    for u in (-0.06, -0.26, -0.46):
        tube([_upper(u, t, 0.02) for t in (45, 68, 90, 112, 135, 155)], 0.062, "porcelain")
    tube([_upper(u, t, 0.0) for u, t in ((0.17, 112), (0.24, 132), (0.36, 154), (0.50, 176))], 0.10, "honey")


@art("shoe", view=(-16, 16))
def shoe():
    group(new_objects(_trainer), scale=(0.96, 1, 1))


@art("thermometer")
def thermometer():
    stem = cut(pill(0.44, 2.0, (0, 0, 0.30), "violet"), pill(0.20, 1.42, (0, -0.40, 0.42)), soften=0.03)
    parts = [stem, pill(0.21, 1.42, (0, -0.24, 0.42), "porcelain"),
             ball(0.56, (0, 0, -0.76), "rose", finish="gloss"), torus(0.44, 0.09, (0, 0, -0.32), "violet_soft"),
             pill(0.10, 1.0, (0, -0.40, 0.16), "rose", finish="gloss")]
    a = math.radians(42)
    parts += [pill(0.048, 0.22, (0.43 * math.sin(a), -0.43 * math.cos(a), z), "violet_pale", (0, 90, 42)) for z in (0.12, 0.42, 0.72)]
    group([group(parts, rot=(0, 0, -26))], rot=(0, 38, 0))


@art("glucose")
def glucose():
    body = _round([(-0.62, -1.0), (0.62, -1.0), (0.78, 0.1), (0.68, 0.92), (-0.68, 0.92), (-0.78, 0.1)], 3)
    slab(body, 0.44, 0.17, (-0.22, 0, -0.22), "violet")
    slab([(x * 0.84, z * 0.86) for x, z in body], 0.16, 0.07, (-0.22, -0.20, -0.22), "porcelain")
    slab(_rect(0.98, 0.76, 0.14), 0.12, 0.05, (-0.22, -0.27, 0.06), "ink", finish="gloss")
    for x, h in ((-0.27, 0.20), (0.0, 0.34), (0.27, 0.50)):
        box((0.17, 0.08, h), 0.035, (-0.22 + x, -0.34, -0.20 + h / 2), "mint_soft", finish="glow")
    cyl(0.18, 0.14, (-0.22, -0.28, -0.66), "violet", (90, 0, 0), 0.05)
    group([box((0.38, 0.12, 0.90), 0.05, (0, 0, 0.3), "violet_pale"), box((0.40, 0.14, 0.16), 0.05, (0, 0, 0.36), "honey")], (-0.10, 0, 0.48), (0, 14, 0))
    _drop(0.32, (0.42, -0.24, 0.84))


# ---------------------------------------------------------------- tests and scans
@art("lab")
def lab():
    flask = [(0, -0.92), (0.72, -0.92), (0.84, -0.80), (0.74, -0.50), (0.30, 0.30), (0.25, 0.44), (0.25, 0.92), (0, 0.92)]
    glass = lathe(flask, colour="violet_pale", finish="glass", smooth_profile=True)
    fill = lathe([(0, -0.95), (0.74, -0.95), (0.865, -0.80), (0.76, -0.50), (0.515, -0.05), (0.47, -0.02), (0, -0.02)], colour="violet", finish="gloss", smooth_profile=True)
    bubbles = [ball(r, (x, y, z), "violet_soft") for x, y, z, r in ((-0.22, -0.36, 0.04, 0.13), (0.06, -0.40, 0.02, 0.09), (-0.02, -0.30, 0.20, 0.08))]
    group([glass, fill, torus(0.25, 0.09, (0, 0, 0.92), "porcelain"), *bubbles], (-0.24, 0, 0))
    test = [pill(0.25, 1.5, (0, 0, 0), "violet_pale", finish="glass"),
            lathe([(0.262 * math.sin(math.radians(a)), -0.50 - 0.262 * math.cos(math.radians(a))) for a in range(0, 91, 9)] + [(0.262, 0.20), (0.24, 0.23), (0, 0.23)], colour="mint", finish="gloss"),
            torus(0.25, 0.08, (0, 0, 0.64), "porcelain")]
    group(test, (0.74, -0.50, -0.20), (0, 14, 0))


@art("xray")
def xray():
    slab(_rect(1.90, 2.1, 0.30), 0.26, 0.10, (0, 0, 0), "violet_soft")
    slab(_rect(1.62, 1.82, 0.20), 0.12, 0.05, (0, -0.12, 0), "ink", finish="gloss")
    for i in range(6):
        box((0.20, 0.12, 0.19), 0.05, (0, -0.20, 0.64 - i * 0.255), "violet_pale", finish="glow")
    for s in (-1, 1):
        tube([(s * 0.10, -0.19, 0.64), (s * 0.34, -0.19, 0.74), (s * 0.62, -0.19, 0.64)], 0.062, "violet_pale", finish="glow")
        for i, w in enumerate((0.50, 0.62, 0.64, 0.56)):
            z = 0.42 - i * 0.27
            tube([(s * 0.13, -0.19, z), (s * w * 0.65, -0.21, z + 0.05), (s * w, -0.20, z - 0.10), (s * w * 0.82, -0.19, z - 0.26)], [0.066, 0.066, 0.062, 0.05], "porcelain", finish="glow")


@art("stethoscope")
def stethoscope():
    y = (-0.32, 0, -0.10)
    for s in (-1, 1):
        tube([(-0.32 + s * 0.26, 0, 0.98), (-0.32 + s * 0.46, 0, 0.84), (-0.32 + s * 0.50, 0, 0.42), (-0.32 + s * 0.24, 0, 0.06), y], 0.095, "violet")
        ball(0.15, (-0.32 + s * 0.22, 0, 1.0), "porcelain", (1.25, 1, 1), (0, s * 25, 0))
    tube([y, (-0.32, -0.02, -0.52), (-0.06, -0.05, -0.92), (0.40, -0.05, -0.92), (0.68, 0, -0.52), (0.70, 0, -0.10)], 0.115, "violet")
    group([cyl(0.42, 0.22, (0, 0, 0), "porcelain", (90, 0, 0), 0.09), cyl(0.28, 0.10, (0, -0.10, 0), "violet_soft", (90, 0, 0), 0.04)], (0.70, -0.06, 0.24), (-8, 0, -10))


# ---------------------------------------------------------------- care
@art("bed", view=(-32, 22))
def bed():
    box((1.9, 0.96, 0.18), 0.08, (0, 0, -0.38), "stone")
    for x in (-0.70, 0.70):
        for y in (-0.38, 0.38):
            torus(0.105, 0.085, (x, y, -0.66), "ink", (90, 0, 0))
            ball(0.09, (x, y, -0.66), "stone")
    box((1.30, 1.06, 0.34), 0.14, (-0.30, 0, -0.14), "porcelain")
    box((0.92, 1.06, 0.32), 0.14, (0.56, 0, 0.12), "porcelain", (0, -36, 0))
    box((1.10, 1.18, 0.44), 0.17, (-0.40, 0, -0.09), "violet")
    box((0.26, 1.20, 0.46), 0.12, (0.14, 0, -0.07), "violet_pale")
    box((0.62, 0.86, 0.30), 0.145, (0.62, -0.02, 0.46), "violet_pale", (0, -40, 0))
    box((0.20, 1.22, 1.30), 0.095, (1.04, 0, 0.14), "violet_soft")
    box((0.20, 1.22, 0.86), 0.095, (-1.02, 0, -0.08), "violet_soft")
    heart(0.46, 0.14, (-1.15, 0, -0.04), "porcelain", (0, 0, -90))


@art("vial")
def vial():
    half = [(0.42, 0.92), (0.92, 0.80), (0.95, 0.05), (0.72, -0.52), (0.28, -0.98)]
    shield = _round([(0.29 * x, 0.29 * z) for x, z in [(0, 1.06), *half, (0, -1.12), *[(-x, z) for x, z in reversed(half)]]], 2)
    parts = [
        lathe([(0, -1.0), (0.50, -1.0), (0.60, -0.92), (0.60, 0.20), (0.54, 0.38), (0.29, 0.46), (0.28, 0.62), (0, 0.62)], colour="violet_pale", finish="glass", smooth_profile=True),
        lathe([(0, -1.02), (0.51, -1.02), (0.615, -0.93), (0.615, 0.17), (0.58, 0.21), (0, 0.21)], colour="mint_soft", finish="gloss", smooth_profile=True),
        cyl(0.36, 0.22, (0, 0, 0.64), "stone", bevel=0.05),
        cyl(0.41, 0.30, (0, 0, 0.88), "violet", bevel=0.10),
        cyl(0.635, 0.74, (0, 0, -0.46), "porcelain", bevel=0.03),
        slab(shield, 0.14, 0.05, (0, -0.63, -0.46), "violet"),
    ]
    group([group(parts, rot=(0, 0, -20))], rot=(0, 8, 0))
