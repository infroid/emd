"""Places, times of day and daily measures."""
from kit import *


def _round(pts, r=0.12, n=6):
    """Fillet every corner of a polygon, so slabs stay soft in the plane as well as on the edge."""
    out = []
    for i, p in enumerate(pts):
        p, a, b = Vector(p), Vector(pts[i - 1]), Vector(pts[(i + 1) % len(pts)])
        k = min(r, (a - p).length * 0.48, (b - p).length * 0.48)
        s, e = p + (a - p).normalized() * k, p + (b - p).normalized() * k
        out += [tuple(s.lerp(p, t / n).lerp(p.lerp(e, t / n), t / n)) for t in range(n + 1)]
    return out


def _rect(w, h, r=0.12, cx=0.0, cz=0.0):
    return _round([(cx - w / 2, cz - h / 2), (cx + w / 2, cz - h / 2), (cx + w / 2, cz + h / 2), (cx - w / 2, cz + h / 2)], r)


def _plate(w, d, h, r, loc, colour, bevel=0.04, finish="clay"):
    """Lying slab with round corners seen from above: roofs, bands, bases."""
    return slab(_rect(w, d, r), h, bevel, loc, colour, (-90, 0, 0), finish=finish)


def _smooth(pts, k=4):
    for _ in range(k):
        pts = [tuple((pts[i - 1][c] + 2 * pts[i][c] + pts[(i + 1) % len(pts)][c]) / 4 for c in (0, 1)) for i in range(len(pts))]
    return pts


def _star(r, loc, colour="honey"):
    """Puffy five-pointed star, turned towards the viewer."""
    parts = [((0, 0, 0), r * 0.5)]
    for i in range(5):
        a = math.radians(90 + 72 * i)
        parts += [((r * d * math.cos(a), 0, r * d * math.sin(a)), r * w) for d, w in ((0.3, 0.36), (0.52, 0.25), (0.72, 0.18), (0.86, 0.13))]
    return blob(parts, colour, loc, (0, 0, -18), scale=(1, 0.7, 1), smooth=2, detail=0.025)


def _dome(r, loc, colour, low=0.0):
    """The part of a ball above the horizon. low = how far its centre has sunk below loc."""
    a0 = math.asin(low / r)
    a = [a0 + (math.pi / 2 - a0) * i / 24 for i in range(24)]
    prof = [(0, 0)] + [(r * math.cos(t), r * math.sin(t) - low) for t in a] + [(0, r - low)]
    return lathe(prof, loc, colour, scale=(1, 0.75, 1))


def _rays(n, r0, r1, thick, tip, colour, a0=0.0, a1=360.0, ends=False):
    """Fat tapered sun rays with round tips, in the plane that faces the viewer (angles from the x axis)."""
    for i in range(n):
        a = a0 + (a1 - a0) * i / (n - 1 if ends else n)
        cap = [(tip * math.cos(math.radians(b)), r1 - tip + tip * math.sin(math.radians(b))) for b in range(15, 90, 15)]
        lathe([(0, r0), (thick, r0), *cap, (0, r1)], (0, 0, 0), colour, (0, 90 - a, 0))


def _chevron(z, up, colour):
    """Small direction cue on the front of the horizon block."""
    d = 0.08 if up else -0.08
    for side in (-1, 1):
        tube([(0.25 * side, -0.655, z - d), (0, -0.655, z + d)], 0.062, colour)


def _leaf(loc, lean, k):
    n = 14
    half = [(0.30 * math.sin(math.pi * i / n) ** 0.8 * (1.2 - 0.5 * i / n), 1.2 * i / n - 0.55) for i in range(n + 1)]
    edge = _smooth(half + [(-x, z) for x, z in half[-2:0:-1]], 3)

    def parts():
        slab(edge, 0.2, 0.06, colour="mint", smooth=True)
        tube([(0, -0.10, -0.3), (0, -0.10, 0.34)], [0.055, 0.042], "mint_soft")

    group(new_objects(parts), loc, (-10, lean, 0), k)


def _heart(size, depth, loc, colour="rose"):
    """Heart with an extra round tip, so the soft edge stays clean when it is seen large."""
    return slab(_smooth(heart2d(size * 1.06), 5), depth, size * 0.08, loc, colour, smooth=True)


@art("hospital")
def hospital():
    box((2.1, 0.85, 1.02), 0.12, (0, 0.05, -0.42), "porcelain")
    box((0.98, 1.1, 1.75), 0.14, (0, 0, -0.06), "porcelain")
    _plate(2.22, 0.98, 0.2, 0.16, (0, 0.05, 0.12), "violet", 0.07)
    _plate(1.12, 1.24, 0.24, 0.18, (0, 0, 0.86), "violet", 0.08)
    slab(_rect(0.66, 0.66, 0.2), 0.14, 0.05, (0, -0.56, 0.36), "violet")
    _heart(0.46, 0.14, (0, -0.64, 0.36), "porcelain")
    for x in (-0.76, 0.76):
        for z in (-0.20, -0.58):
            box((0.32, 0.1, 0.22), 0.045, (x, -0.38, z), "violet_soft")
    box((0.44, 0.12, 0.56), 0.055, (0, -0.55, -0.66), "violet_deep")
    box((0.66, 0.30, 0.13), 0.06, (0, -0.60, -0.30), "violet_soft")


@art("ambulance")
def ambulance():
    slab(_round([(-1.08, -0.5), (-1.08, 0.0), (-0.80, 0.12), (-0.52, 0.66), (1.05, 0.66), (1.05, -0.5)], 0.18), 1.05, 0.13, colour="porcelain")
    _plate(2.17, 1.09, 0.17, 0.17, (-0.015, 0, -0.16), "rose", 0.03)
    box((0.10, 0.80, 0.46), 0.045, (-0.665, 0, 0.385), "violet", (0, 27.4, 0))
    slab(_round([(-0.56, 0.06), (-0.36, 0.48), (0.0, 0.48), (0.0, 0.06)], 0.07), 0.1, 0.03, (0, -0.52, 0), "violet")
    _heart(0.44, 0.16, (0.52, -0.54, 0.27), "rose")
    for x in (-0.60, 0.60):
        cyl(0.30, 0.24, (x, -0.46, -0.52), "ink", (90, 0, 0), 0.08)
        cyl(0.14, 0.08, (x, -0.59, -0.52), "stone", (90, 0, 0), 0.03)
        cyl(0.30, 0.24, (x, 0.42, -0.52), "ink", (90, 0, 0), 0.08)
    _plate(0.52, 0.62, 0.1, 0.12, (-0.12, 0, 0.68), "stone", 0.04)
    pill(0.17, 0.5, (-0.12, 0, 0.76), "rose", (90, 0, 0), "gloss")
    for y in (-0.34, 0.34):
        ball(0.10, (-1.06, y, -0.34), "honey_soft", (0.6, 1, 1))


@art("sun")
def sun():
    ball(0.62, colour="honey")
    group(new_objects(lambda: _rays(8, 0.45, 1.05, 0.23, 0.115, "honey", 22.5, 382.5)), rot=(0, 0, -20))


@art("sunrise")
def sunrise():
    _dome(0.60, (0, 0, -0.18), "honey")
    group(new_objects(lambda: _rays(5, 0.42, 1.0, 0.22, 0.10, "honey", 14, 166, True)), (0, 0, -0.18))
    _plate(2.1, 1.3, 0.48, 0.34, (0, 0, -0.40), "violet_pale", 0.14)
    _chevron(-0.39, True, "violet")


@art("sunset")
def sunset():
    _dome(0.80, (-0.18, 0.04, -0.22), "honey", -0.10)
    _plate(2.1, 1.3, 0.38, 0.34, (0, 0, -0.39), "violet", 0.14)
    blob([((0.20, -0.40, 0.0), 0.22), ((0.54, -0.40, 0.17), 0.335), ((0.90, -0.40, 0.02), 0.235), ((0.55, -0.40, -0.07), 0.19, (2.6, 1, 0.8))], "violet_pale", smooth=5)
    _chevron(-0.365, False, "violet_pale")


@art("moon")
def moon():
    m = ball(1, colour="violet_soft")  # bend a ball along an arc between two circles: a crescent with round tips
    for v in m.data.vertices:
        u, flat = v.co.z, max(math.hypot(v.co.x, v.co.y), 1e-6)
        a = math.pi - u * 2.25
        w = (1 - 0.5 * math.cos(a) - math.sqrt(0.66**2 - (0.5 * math.sin(a)) ** 2)) / 2
        mid, w = 1 - w, w * math.sqrt(max(0, 1 - (max(0, abs(u) - 0.95) / 0.05) ** 2))
        r, a = mid + w * v.co.x / flat, a + math.radians(24)
        v.co = (r * math.cos(a), 0.85 * w * v.co.y / flat, r * math.sin(a))
    _star(0.38, (0.34, -0.1, 0.12))
    _star(0.27, (0.84, -0.1, 0.62))


@art("scale", view=(-20, 46))
def scale():
    _plate(1.8, 1.8, 0.24, 0.40, (0, 0, -0.18), "violet_soft", 0.08)
    _plate(1.96, 1.96, 0.30, 0.46, (0, 0, 0.04), "porcelain", 0.13)
    arc = [math.radians(a) for a in range(0, 181, 12)]
    slab(_round([(0.58 * math.cos(a), 0.58 * math.sin(a)) for a in arc], 0.10), 0.12, 0.045, (0, 0.26, 0.20), "violet", (-90, 0, 0))
    for a in (24, 50, 122, 152):
        ball(0.05, (0.43 * math.cos(math.radians(a)), 0.26 + 0.43 * math.sin(math.radians(a)), 0.26), "violet_pale", (1, 1, 0.6))
    tube([(0, 0.35, 0.28), (0.12, 0.70, 0.28)], [0.075, 0.05], "honey")
    sole = [(0, -0.44), (0.16, -0.34), (0.13, -0.08), (0.21, 0.14), (0.10, 0.30), (-0.10, 0.27), (-0.19, 0.08), (-0.14, -0.12), (-0.16, -0.34)]
    for s in (-1, 1):
        slab([(-s * x, z) for x, z in sole][::s], 0.12, 0.05, (0.38 * s, -0.42, 0.20), "violet_soft", (-90, 0, 0), smooth=True)
        for x, y, r in ((0.12, 0.40, 0.085), (-0.04, 0.39, 0.065), (-0.17, 0.30, 0.06)):
            ball(r, ((0.38 - x) * s, y - 0.42, 0.22), "violet_soft", (1, 1, 0.6))


@art("calorie")
def calorie():
    lathe([(0, -0.72), (0.42, -0.72), (0.46, -0.62), (0.80, -0.36), (1.0, 0.04), (0.98, 0.10), (0.92, 0.08), (0.8, -0.1), (0, -0.2)], smooth_profile=True)
    ball(0.88, (0, 0, -0.02), "mint_soft", (1, 1, 0.3))
    ball(0.30, (-0.42, -0.30, 0.22), "rose")
    ball(0.27, (0.12, -0.50, 0.20), "honey")
    ball(0.30, (0.52, -0.16, 0.24), "rose")
    for x, y, lean, k in ((-0.58, 0.16, -32, 0.85), (-0.04, 0.10, 0, 1.05), (0.54, 0.22, 32, 0.85)):
        _leaf((x, y, 0.45), lean, k)


@art("watch")
def watch():
    for s in (1, -1):
        slab(_round([(-0.46, 0.3 * s), (-0.36, 1.06 * s), (0.36, 1.06 * s), (0.46, 0.3 * s)], 0.12), 0.24, 0.09, (0, 0.14, 0), "violet", (12 * s, 0, 0))
    slab(_rect(1.42, 1.46, 0.40), 0.44, 0.14, (0, 0, 0), "porcelain")
    slab(_rect(1.18, 1.22, 0.30), 0.1, 0.045, (0, -0.21, 0), "ink", finish="gloss")
    torus(0.38, 0.08, (0, -0.26, 0), "violet_soft", (90, 0, 0), finish="glow")
    _heart(0.36, 0.12, (0, -0.27, 0))
    pill(0.11, 0.38, (0.73, 0, 0.18), "stone")
