"""Interface objects: the tab bar, buttons and settings."""
from kit import *


def _soft(pts, r=0.2, n=8):
    """Round every corner of an outline with a true arc, so a thick slab bevel stays clean.
    A point may carry its own radius: (x, z, r). Corners that share a short side split it fairly."""
    c = [Vector(p[:2]) for p in pts]
    m = len(c)
    half = [(c[i - 1] - c[i]).angle(c[(i + 1) % m] - c[i]) / 2 for i in range(m)]
    want = [(p[2] if len(p) > 2 else r) / math.tan(h) for p, h in zip(pts, half)]
    room = [min(1, 0.98 * (c[(i + 1) % m] - c[i]).length / (want[i] + want[(i + 1) % m])) for i in range(m)]
    out = []
    for i in range(m):
        u, v = (c[i - 1] - c[i]).normalized(), (c[(i + 1) % m] - c[i]).normalized()
        t = want[i] * min(room[i - 1], room[i])
        mid = c[i] + (u + v).normalized() * (t / math.cos(half[i]))
        a, b = c[i] + u * t - mid, c[i] + v * t - mid
        turn = a.angle_signed(b)
        out += [tuple(mid + Matrix.Rotation(-turn * k / n, 2) @ a) for k in range(n + 1)]
    return out


def _bubble(w, h, tail, colour, loc, depth=0.42, bevel=0.13, r=0.36):
    """Speech bubble with its tail at the bottom left (tail=-1) or right (1), built in one piece."""
    x, z, s = w / 2, h / 2, tail
    a = s * (x - r - 0.06)  # the tail starts where the corner arc ends
    pts = [(-s * x, -z), (-s * x, z), (s * x, z), (s * x, -z), (a, -z, 0.05), (a + s * 0.10, -z - h * 0.42, bevel * 1.12), (a - s * h * 0.58, -z, 0.12)]
    return slab(_soft(pts, r), depth, bevel, loc, colour)


def _gear(r, teeth, depth, colour, hole, turn=0.0, bevel=0.09):
    """Soft gear facing the viewer."""
    pts, step = [], 2 * math.pi / teeth
    for i in range(teeth):
        for a, k in ((-0.29, 0.77), (-0.20, 1.0), (0.20, 1.0), (0.29, 0.77)):
            t = turn + (i + a) * step
            pts.append((r * k * math.cos(t), r * k * math.sin(t)))
    return slab(_soft(pts, bevel * 1.05, 5), depth, bevel, colour=colour, holes=[circle2d(hole, 48)])


@art("bell")
def bell():
    group([
        lathe([(0, -0.50), (0.80, -0.50), (1.0, -0.50), (1.0, -0.24), (0.76, -0.16), (0.68, 0.14), (0.64, 0.56), (0.42, 0.86), (0, 0.90)], colour="honey", smooth_profile=True),
        ball(0.30, (0, 0, -0.62), "violet"),
        torus(0.19, 0.10, (0, 0, 0.98), "porcelain", (90, 0, 0)),
    ], rot=(0, 14, 0))


@art("chat")
def chat():
    _bubble(1.55, 1.15, 1, "violet_soft", (0.58, 0.28, 0.42))
    _bubble(1.65, 1.15, -1, "violet", (-0.30, -0.25, -0.28))
    for x in (-0.44, 0, 0.44):
        ball(0.14, (-0.30 + x, -0.45, -0.28), "porcelain", (1, 0.6, 1))


@art("desktop-telephone")
def telephone():
    body = box((1.8, 1.25, 1.15), 0.20, (0, 0, -0.42), "porcelain")
    for v in body.data.vertices:  # taper the box into the sloping body
        if v.co.z > 0:
            v.co.x *= 0.62
            v.co.y = v.co.y * 0.5 + 0.16
    dial = [cyl(0.42, 0.16, (0, 0, 0), "violet_pale", (90, 0, 0), 0.05), cyl(0.15, 0.12, (0, -0.08, 0), "violet", (90, 0, 0), 0.04)]
    dial += [ball(0.06, (0.285 * math.cos(math.radians(a)), -0.07, 0.285 * math.sin(math.radians(a))), "porcelain", (1, 0.6, 1)) for a in range(-20, 260, 40)]
    group(dial, loc=(0, -0.42, -0.42), rot=(-22, 0, 0))
    for x in (-0.36, 0.36):
        box((0.22, 0.52, 0.30), 0.09, (x, 0.14, 0.24), "stone")
    fuse([tube([(-0.80, 0.12, 0.34), (-0.46, 0.12, 0.54), (0, 0.12, 0.60), (0.46, 0.12, 0.54), (0.80, 0.12, 0.34)], 0.19, "violet"),
          cyl(0.30, 0.32, (-0.84, 0.12, 0.24), "violet", (0, 16, 0), 0.1), cyl(0.30, 0.32, (0.84, 0.12, 0.24), "violet", (0, -16, 0), 0.1)], smooth=5)


@art("door")
def door():
    slab(_soft([(-0.72, -1.0), (-0.72, 1.0), (0.72, 1.0), (0.72, -1.0)], 0.18), 0.34, 0.09, colour="porcelain",
         holes=[_soft([(-0.48, -0.78), (-0.48, 0.76), (0.48, 0.76), (0.48, -0.78)], 0.1)])
    box((1.1, 0.10, 1.7), 0.04, (0, 0.08, 0), "honey_soft", finish="glow")
    leaf = slab(_soft([(-1.0, -0.80), (-1.0, 0.80), (0, 0.80), (0, -0.80)], 0.15), 0.22, 0.09, colour="violet")
    group([leaf, ball(0.105, (-0.78, 0.14, -0.05), "honey")],
          loc=(0.50, -0.14, 0), rot=(0, 0, 112))
    a = [(-0.44, 0), (0.0, 0.42), (0.0, 0.17), (0.42, 0.17), (0.42, -0.17), (0.0, -0.17), (0.0, -0.42)]
    slab(_soft(a, 0.07), 0.2, 0.06, (-0.14, -0.34, -0.22), "violet_deep")


@art("info")
def info():
    group([
        lathe([(0, -0.30), (0.90, -0.30), (1.0, -0.20), (1.0, 0.02), (0.90, 0.12), (0, 0.12)], colour="porcelain", smooth_profile=True),
        lathe([(0, 0.0), (0.78, 0.0), (0.80, 0.18), (0.70, 0.32), (0, 0.36)], colour="violet", smooth_profile=True),
        ball(0.165, (0, 0.38, 0.36), "porcelain", (1, 1, 0.7)),
        pill(0.15, 0.68, (0, -0.17, 0.34), "porcelain", (90, 0, 0)),
    ], rot=(90, 0, 0))


@art("settings")
def settings():
    group([_gear(1.05, 8, 0.44, "stone", 0.34, 0.2), torus(0.45, 0.15, (0, -0.18, 0), "violet", (90, 0, 0)), cyl(0.40, 0.3, (0, 0, 0), "violet_deep", (90, 0, 0), 0.05)], loc=(-0.2, 0, 0.2))
    group([_gear(0.58, 7, 0.40, "violet_soft", 0.12, 0.1, 0.075), cyl(0.20, 0.46, (0, 0, 0), "porcelain", (90, 0, 0), 0.05)], loc=(0.70, -0.45, -0.60))


@art("translate")
def translate():
    ball(0.92, (0, 0, 0), "violet_soft")
    for turn in (0, 60, 120):
        torus(0.905, 0.05, (0, 0, 0), "porcelain", (90, 0, turn))
    for z in (-0.48, 0, 0.48):
        torus(math.sqrt(0.905 ** 2 - z * z), 0.05, (0, 0, z), "porcelain")
    _bubble(1.0, 0.72, -1, "violet", (0.62, -0.80, 0.70), 0.32, 0.10, 0.25)
    _bubble(1.0, 0.72, 1, "porcelain", (-0.72, -0.95, -0.52), 0.32, 0.10, 0.25)
    for x in (-0.26, 0, 0.26):
        ball(0.085, (0.62 + x, -0.96, 0.70), "porcelain", (1, 0.6, 1))
    for x, w, z in ((0, 0.62, 0.11), (-0.10, 0.42, -0.11)):
        pill(0.055, w, (-0.72 + x, -1.11, -0.52 + z), "violet", (0, 90, 0))


@art("user")
def user():
    person(1.7, "violet", "skin_deep")
    torus(0.165, 0.072, (0, 0, -0.045), "violet_soft", (6, 0, 0), (1, 0.92, 1))


@art("people")
def people():
    person(1.70, "violet", "skin", "ink", (-0.56, 0.25, 0.10))
    person(1.60, "mint", "skin_deep", "ink", (0.60, 0.25, 0.04), long_hair=True)
    person(1.15, "honey", "skin", "skin_deep", (0.0, -0.50, -0.26))


@art("plus")
def add():
    slab(_soft(plus2d(2.0, 0.39), 0.24), 0.66, 0.22, colour="violet")
