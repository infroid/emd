"""Body and people: bones, muscle, joint, cell, body map, mood, movement, surgery."""
from kit import *
from kit import _finish, _mesh


def _lerp(keys, u):
    """Read a value off [(u, value), ...] with soft easing between the keys."""
    for (a, p), (b, q) in zip(keys, keys[1:]):
        if u <= b:
            t = max(0.0, min(1.0, (u - a) / (b - a)))
            return p + (q - p) * t * t * (3 - 2 * t)
    return keys[-1][1]


def _loft(ring, colour, us=48, ts=40):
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


def _limb(points, r, colour="porcelain"):
    """A tube together with its two round ends, ready for fuse() or group()."""
    return new_objects(lambda: tube(points, r, colour))


@art("bone")
def bone():
    shaft = _limb([(0, 0, -0.80), (0, 0, -0.35), (0, 0, 0.35), (0, 0, 0.80)], [0.30, 0.215, 0.215, 0.30])
    knobs = [ball(0.36, (s * 0.29, 0, e * 0.92), scale=(1, 0.95, 1)) for s in (-1, 1) for e in (-1, 1)]
    group([fuse([*shaft, *knobs], "violet_pale", smooth=5)], rot=(0, 45, 0))


def _ribcage():
    pill(0.11, 2.0, (0, 0.24, 0), "violet_pale")
    for i in range(9):
        cyl(0.17, 0.17, (0, 0.24, -0.92 + i * 0.235), "violet_pale", bevel=0.08)
    for i, w in enumerate((0.54, 0.70, 0.78, 0.72)):
        z = 0.50 - i * 0.32
        for s in (-1, 1):
            tube([(s * 0.10, 0.26, z + 0.10), (s * 0.62 * w, 0.34, z + 0.12), (s * 0.99 * w, 0.02, z)], 0.088, "violet_pale")
            tube([(s * 0.99 * w, 0.06, z + 0.02), (s * w, -0.02, z), (s * 0.62 * w, -0.34, z - 0.10), (0, -0.42, z - 0.04)], 0.095)
    pill(0.13, 1.40, (0, -0.42, 0.03), "violet_pale", (-3, 0, 0))
    for s in (-1, 1):
        tube([(s * 0.05, -0.40, 0.70), (s * 0.36, -0.30, 0.78), (s * 0.72, -0.06, 0.74)], [0.10, 0.095, 0.12])
        ball(0.17, (s * 0.76, -0.04, 0.73))


@art("skeleton")
def skeleton():
    group(new_objects(_ribcage), rot=(0, 0, -14))


@art("muscle")
def muscle():
    fuse([
        *_limb([(0.95, 0, -0.38), (0.45, 0, -0.40), (-0.10, 0, -0.52), (-0.55, 0, -0.60)], [0.36, 0.37, 0.32, 0.27], "skin"),
        ball(0.40, (0.16, 0, -0.10), scale=(1.15, 0.92, 0.92)),
        *_limb([(-0.60, 0, -0.60), (-0.66, 0, -0.15), (-0.55, 0, 0.42)], [0.28, 0.30, 0.21], "skin"),
        ball(0.30, (-0.48, 0.02, 0.68), scale=(1.05, 0.9, 1)),
    ], "skin", smooth=6)
    for i in range(4):
        pill(0.105, 0.38, (-0.71 + i * 0.17, -0.22, 0.75 - abs(i - 1.2) * 0.02), "skin")
    tube([(-0.74, -0.12, 0.46), (-0.60, -0.32, 0.51), (-0.42, -0.36, 0.60)], 0.105, "skin")
    cyl(0.48, 0.42, (0.96, 0, -0.38), "violet", (0, 90, 0), 0.12)


def _knee():
    fuse([*_limb([(0, 0, 0.96), (0, 0, 0.6), (0, 0, 0.3)], [0.31, 0.30, 0.36]), ball(0.37, (-0.30, 0, 0.28)), ball(0.37, (0.30, 0, 0.28))], "violet_pale", smooth=6)
    fuse([*_limb([(0, 0, -1.02), (0, 0, -0.7), (0, 0, -0.45)], [0.29, 0.28, 0.36]), ball(0.62, (0, 0, -0.42), scale=(1.06, 0.72, 0.40))], "violet_pale", smooth=6)
    ball(0.60, (0, 0, -0.10), "mint", (1.08, 0.80, 0.27))
    for s in (-1, 1):
        tube([(s * 0.48, -0.20, 0.40), (s * 0.70, -0.20, -0.06), (s * 0.40, -0.17, -0.52)], [0.105, 0.115, 0.105], "violet_soft")


@art("joint")
def joint():
    group(new_objects(_knee), rot=(0, 16, -14))


def _open_cell():
    arc = [(math.cos(math.radians(a)), math.sin(math.radians(a))) for a in range(-90, 1, 6)]
    shell = apply(lathe([(c, s * 0.85) for c, s in arc] + [(0.98, 0.08), (0.90, 0.11), (0.82, 0.05)] + [(0.82 * c, 0.04 + 0.36 * s) for c, s in reversed(arc)][1:], colour="violet_pale"))
    for v in shell.data.vertices:  # a living outline, not a dish
        a = math.atan2(v.co.y, v.co.x)
        k = 1 + 0.035 * math.sin(3 * a + 0.6) + 0.02 * math.sin(5 * a)
        v.co.x, v.co.y = v.co.x * k, v.co.y * k
    ball(0.38, (0.08, 0.12, -0.06), "violet")
    ball(0.16, (0.00, 0.08, 0.23), "violet_deep")

    def floor(x, y):
        return 0.04 - 0.36 * math.sqrt(max(0.0, 1 - (x * x + y * y) / 0.67))

    for (x, y), r in (((-0.50, 0.22), 65), ((0.32, -0.46), 24)):
        group(_limb([(-0.17, -0.03, 0), (0, 0.05, 0), (0.17, -0.03, 0)], 0.13, "honey"), (x, y, floor(x, y) + 0.09), (0, 0, r))
    for r, x, y in ((0.14, -0.42, -0.32), (0.11, -0.15, -0.57), (0.13, 0.58, 0.32)):
        ball(r, (x, y, floor(x, y) + 0.6 * r), "mint")


@art("cell")
def cell():
    group(new_objects(_open_cell), rot=(56, 0, -18))


def _figure():
    fuse([
        ball(0.27, (0, 0, 0.92), scale=(0.94, 0.96, 1.06)),
        *_limb([(0, 0, 0.70), (0, 0, 0.45)], [0.12, 0.17]),
        *[ball(0.27, (s * 0.19, 0, 0.40), scale=(1, 0.80, 0.86)) for s in (-1, 1)],
        ball(0.25, (0, 0, 0.14), scale=(1.12, 0.82, 1.3)), ball(0.26, (0, 0, -0.12), scale=(1.16, 0.82, 1.05)),
        *[o for s in (-1, 1) for o in _limb([(s * 0.40, 0, 0.47), (s * 0.60, 0, 0.18), (s * 0.76, -0.04, -0.16)], [0.145, 0.125, 0.11])],
        *[ball(0.135, (s * 0.80, -0.05, -0.24), scale=(0.95, 0.8, 1.2)) for s in (-1, 1)],
        *[o for s in (-1, 1) for o in _limb([(s * 0.155, 0, -0.30), (s * 0.21, 0, -0.66), (s * 0.25, 0, -1.04)], [0.17, 0.155, 0.135])],
        *[ball(0.145, (s * 0.27, -0.09, -1.12), scale=(1, 1.45, 0.75)) for s in (-1, 1)],
    ], "violet_pale", smooth=6, detail=0.026)
    heart(0.32, 0.14, (0.13, -0.22, 0.40), "rose", (-8, 0, 8))


@art("mannequin")
def mannequin():
    group(new_objects(_figure), rot=(0, 0, -14))


@art("smile")
def smile():
    def on(x, z, lift=0.0):
        return (x, -math.sqrt(max(0.0, 1 - x * x - z * z)) * (1 + lift), z)

    def face():
        ball(1, colour="honey")
        for s in (-1, 1):
            tube([on(s * 0.36 + d, 0.16 - 0.13 * (1 - (d / 0.17) ** 2)) for d in (-0.17, -0.09, 0, 0.09, 0.17)], 0.062, "ink")
            ball(0.15, on(s * 0.60, -0.17), "rose_soft", (1, 0.35, 0.72), (0, 0, s * 38))
        tube([on(d, -0.22 - 0.20 * (1 - (d / 0.34) ** 2)) for d in (-0.34, -0.20, 0, 0.20, 0.34)], 0.066, "ink")

    group(new_objects(face), rot=(-10, 0, -18))


def _upper(u, t, lift=0.0):
    """Point on the shoe upper: u from heel (-1) to toe (1), t = 0 near the ground on one side, 90 on top."""
    w = _lerp([(-1, 0.30), (-0.5, 0.33), (0.45, 0.37), (1, 0.33)], u) * (1 - abs(u) ** (4 if u < 0 else 3.2)) ** (0.25 if u < 0 else 0.36) + lift
    top = _lerp([(-1, 0.42), (-0.55, 0.44), (-0.15, 0.36), (0.5, 0.06), (1, -0.06)], u)
    c, s = math.cos(math.radians(t)), math.sin(math.radians(t))
    h = (top - _lerp([(0.4, -0.45), (1, -0.33)], u)) * (1 - max(0.0, u) ** 6) ** 0.3 * (1 - max(0.0, -u) ** 14) ** 0.3 + lift
    base = _lerp([(-1, -0.45), (0.4, -0.45), (1, -0.33)], u)
    return (u, -w * math.copysign(abs(c) ** 0.8, c), base + (h if s > 0 else 0.05) * math.copysign(abs(s) ** 0.8, s))


def _sole(u, t):
    w = _lerp([(-1, 0.36), (-0.2, 0.34), (0.5, 0.42), (1, 0.36)], u) * (1 - abs(u) ** (5 if u < 0 else 3)) ** (0.2 if u < 0 else 0.36)
    lo = _lerp([(-1, -0.62), (0.1, -0.66), (1, -0.48)], u)
    hi = _lerp([(-1, -0.26), (0.2, -0.38), (1, -0.24)], u)
    c, s = math.cos(math.radians(t)), math.sin(math.radians(t))
    return (u * 1.08, -w * math.copysign(abs(c) ** 0.4, c), (lo + hi) / 2 + (hi - lo) / 2 * math.copysign(abs(s) ** 0.5, s))


@art("running")
def running():
    def shoe():
        fuse([_loft(_upper, "violet"), ball(0.1, (0, 0, -0.2))], smooth=3)
        fuse([_loft(_sole, "porcelain"), ball(0.1, (0, 0, -0.5))], smooth=3)
        ball(0.27, (-0.56, 0, 0.40), "violet_deep", (1.18, 0.9, 0.3), (0, 10, 0))
        torus(0.27, 0.085, (-0.56, 0, 0.42), "violet_soft", (0, 10, 0), (1.25, 0.95, 1))
        ball(0.20, (-0.20, 0, 0.44), "violet_soft", (0.55, 1, 1.15), (0, -28, 0))
        for u in (-0.04, 0.16, 0.36):
            tube([_upper(u, t, 0.02) for t in (50, 70, 90, 110, 130)], 0.055, "porcelain")
        tube([_upper(u, t, 0.0) for u, t in ((-0.50, 8), (-0.42, 22), (-0.32, 38), (-0.24, 52))], 0.085, "honey")

    group(new_objects(shoe), rot=(0, 3, -48))


@art("surgeon")
def surgeon():
    person(1.7, "mint", hair=None)
    k, head = 1.7 / 1.6, 0.40 * 1.7 / 1.6
    slab([(-0.18, 0.02), (0.18, 0.02), (0, -0.36)], 0.10, 0.03, (0, -0.12, -0.03), "skin", (-52, 0, 0))

    def on(x, y):  # a point on the shoulders of person()
        return (x, y, k * _lerp([(0, 0.0), (0.16, -0.02), (0.30, -0.09), (0.52, -0.24), (0.64, -0.46)], math.hypot(x, y / 0.72) / k))

    for s in (-1, 1):
        tube([on(s * (0.20 - 0.185 * t), -0.08 - 0.32 * t) for t in (0, 0.33, 0.66, 1)], 0.038, "mint_soft")
    ball(0.30 * k, (0, -0.09, head - 0.13), "mint_soft", (1, 0.98, 0.72))
    for s in (-1, 1):
        tube([(s * 0.26, -0.18, head - 0.10), (s * 0.35, 0.0, head + 0.02)], 0.036, "mint_soft")
    cap = [lathe([(0.35 * k, 0), (0.385 * k, 0.12), (0.34 * k, 0.28), (0.18 * k, 0.38), (0, 0.40)], colour="mint", smooth_profile=True), torus(0.352 * k, 0.036, colour="mint_soft")]
    group(cap, (0, 0.04, head + 0.08), (-16, 0, 0))
