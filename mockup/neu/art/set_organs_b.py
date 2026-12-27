"""Senses, mouth, throat, vessels and nerve. Same clay, light and palette as set_core."""
from kit import *


def _cap(R, deg, colour, finish="gloss"):
    """Round cap of a sphere of radius R, facing the viewer, with a soft rim that sinks into the ball."""
    a = math.radians(deg)
    prof = [((R - 0.06) * math.sin(a), (R - 0.06) * math.cos(a))] + [(R * math.sin(t), R * math.cos(t)) for t in (a * (1 - i / 14) for i in range(15))]
    return lathe(prof, colour=colour, rot=(90, 0, 0), finish=finish)


def _front(o, x, z):
    """y of the surface of o nearest the viewer at (x, z), to lay details exactly on it."""
    o.data.update()
    hit = o.ray_cast((x, -9, z), (0, 1, 0))
    return hit[1].y if hit[0] else 0.0


@art("eye")
def eye():
    parts = new_objects(lambda: (
        ball(0.92, finish="gloss"),
        _cap(0.932, 39, "violet_deep"),
        _cap(0.944, 35, "violet"),
        _cap(0.956, 24, "violet_soft"),
        _cap(0.968, 18, "ink"),
        ball(0.15, (-0.21, -0.90, 0.27), "porcelain", (1, 0.4, 1), (-14, 0, -14), "gloss"),
        ball(0.07, (0.17, -0.94, -0.20), "violet_pale", (1, 0.4, 1), finish="gloss"),
        tube([(0, 0.75, 0), (0.10, 1.05, -0.04), (0.36, 1.42, -0.16)], [0.36, 0.25, 0.27], "rose_soft"),
    ))
    group(parts, rot=(0, 0, -48))


@art("ear")
def ear():
    fuse(new_objects(lambda: (
        slab([(-0.36, -0.05), (-0.42, 0.5), (-0.1, 0.92), (0.35, 0.92), (0.66, 0.52), (0.62, 0.0), (0.46, -0.42), (0.28, -0.80), (-0.06, -0.98), (-0.34, -0.78), (-0.38, -0.4)], 0.34, 0.14, colour="skin", smooth=True),
        tube([(0.04, -0.14, 0.10), (-0.34, -0.22, 0.24), (-0.44, -0.22, 0.58), (-0.12, -0.24, 0.94), (0.32, -0.24, 0.94), (0.66, -0.24, 0.54), (0.64, -0.22, 0.04), (0.46, -0.18, -0.40), (0.24, -0.14, -0.72)], [0.08, 0.14, 0.17, 0.18, 0.18, 0.18, 0.17, 0.16, 0.18], "skin"),
        tube([(0.12, -0.16, 0.58), (0.32, -0.18, 0.28), (0.28, -0.20, -0.10), (0.04, -0.20, -0.36), (-0.20, -0.16, -0.42)], [0.09, 0.11, 0.12, 0.12, 0.10], "skin"),
        ball(0.17, (-0.35, -0.16, -0.12), "skin", (0.95, 1, 1.5)),
        ball(0.33, (-0.03, -0.08, -0.72), "skin", (1.05, 0.8, 1)),
    )), smooth=5, detail=0.03)
    ball(0.27, (-0.04, -0.12, -0.10), "skin_deep", (0.85, 0.45, 1.0))


@art("nose")
def nose():
    chain = [(0.96, 0.16, 0.19), (0.62, 0.04, 0.22), (0.28, -0.10, 0.27), (0.02, -0.24, 0.32), (-0.20, -0.36, 0.37)]  # z, y, r from bridge to tip
    ridge = [((0, a[1] + (b[1] - a[1]) * t / 4, a[0] + (b[0] - a[0]) * t / 4), a[2] + (b[2] - a[2]) * t / 4) for a, b in zip(chain, chain[1:]) for t in range(5)]
    flank = [((0, 0.24, 0.94 - 0.13 * i), 0.24, (1.0 + 0.10 * i, 0.9, 1)) for i in range(10)]
    wings = [((s * 0.42, -0.02, -0.28), 0.28, (1, 1.15, 1)) for s in (-1, 1)]
    parts = [blob(ridge + flank + wings, "skin", smooth=9)]
    parts += [ball(0.15, (s * 0.25, -0.16, -0.455), "skin_deep", (0.95, 1.35, 0.6), (0, s * 14, s * -14)) for s in (-1, 1)]
    group(parts, rot=(-32, 0, 14))


@art("tongue")
def tongue():
    def build():
        lip = [(-1.02, 0.48), (-0.62, 0.44), (-0.24, 0.42), (0, 0.32), (0.24, 0.42), (0.62, 0.44), (1.02, 0.48), (0.88, -0.06), (0.52, -0.50), (0, -0.66), (-0.52, -0.50), (-0.88, -0.06)]
        slab(lip, 0.20, 0.06, (0, 0.10, 0), "ink", smooth=True)
        tube([(x, 0, z) for x, z in lip], 0.17, "rose", closed=True, finish="gloss")
        slab([(-0.86, 0.38), (0, 0.22), (0.86, 0.38), (0.70, 0.02), (0, -0.10), (-0.70, 0.02)], 0.18, 0.06, (0, -0.03, 0), "porcelain", smooth=True, finish="gloss")
        t = blob([((0, 0.04 - 0.30 * math.sin(i * 0.2), -0.28 - 0.10 * i), 0.44, (0.95 + 0.025 * i - 0.004 * max(i - 6, 0) ** 3, 0.5, 0.85)) for i in range(10)], "rose_soft", smooth=9)
        tube([(0, _front(t, 0, z) + 0.01, z) for z in (-0.16, -0.42, -0.70, -0.98)], [0.05, 0.05, 0.045, 0.035], "rose")
    group(new_objects(build), rot=(0, 0, -12))


@art("jaw")
def jaw():
    fuse([box((1.76, 0.66, 1.0), 0.30, (0, 0.12, -0.60), "rose_soft"), box((0.5, 0.60, 0.5), 0.24, (-0.62, 0.12, -0.18), "rose_soft"), box((0.5, 0.60, 0.5), 0.24, (0.62, 0.12, -0.18), "rose_soft")], smooth=12)
    crown = [(-0.34, 0.92), (0, 0.76), (0.34, 0.92), (0.66, 0.74), (0.70, 0.34), (0.54, -0.06), (0.50, -0.46), (0.36, -0.82), (0.20, -0.66), (0.12, -0.34), (0, -0.20), (-0.12, -0.34), (-0.20, -0.66), (-0.36, -0.82), (-0.50, -0.46), (-0.54, -0.06), (-0.70, 0.34), (-0.66, 0.74)]
    cusps = [ball(0.30, (x, y, 0.66), finish="gloss") for x in (-0.34, 0.34) for y in (-0.28, 0.16)]
    fuse([slab(crown, 0.62, 0.17, (0, -0.10, 0), smooth=True, finish="gloss"), ball(0.55, (0, -0.06, 0.34), scale=(1.15, 0.92, 0.8)), *cusps], smooth=10)


@art("larynx")
def larynx():
    lamina = [(-0.04, 0.02), (-0.04, 0.26), (0.16, 0.60), (0.40, 0.88), (0.82, 0.92), (0.96, 0.48), (0.82, 0.06), (0.40, -0.12)]
    leaf = [(-0.20, -0.5), (-0.40, 0.10), (-0.27, 0.42), (0, 0.60), (0.27, 0.42), (0.40, 0.10), (0.20, -0.5)]

    def shield():
        for s in (-1, 1):
            slab([(s * x, z) for x, z in lamina], 0.24, 0.10, (0, -0.68, 0), "violet_soft", (0, 0, s * 36), smooth=True)
            tube([(s * 0.70, -0.16, 0.76), (s * 0.76, -0.06, 1.04), (s * 0.70, 0.02, 1.26)], [0.15, 0.13, 0.12], "violet_soft")

    def build():
        cyl(0.44, 1.9, (0, 0, -0.26), "rose_soft", bevel=0.16)
        for z in (-0.54, -0.84, -1.14):
            torus(0.46, 0.115, (0, 0, z), "violet_pale")
        torus(0.50, 0.16, (0, 0, -0.20), "violet")
        fuse(new_objects(shield), smooth=3)
        slab(leaf, 0.24, 0.11, (0, -0.10, 0.92), "rose_soft", (-14, 0, 0), smooth=True)
    group(new_objects(build), rot=(0, 0, -10))


@art("artery")
def artery():
    def end(R, r, z=0.0):
        """Cut face of a vessel: pale wall around a dark opening, facing +z."""
        lathe([(r, z - 0.06), (r, z), (r + 0.05, z + 0.06), (R - 0.09, z + 0.06), (R - 0.02, z), (R - 0.03, z - 0.08)], colour="rose_pale")
        lathe([(0, z - 0.32), (r + 0.01, z - 0.32), (r + 0.01, z - 0.03)], colour="violet_deep")

    def cell(loc, rot):
        lathe([(0, -0.05), (0.09, -0.06), (0.17, -0.10), (0.235, -0.07), (0.255, 0), (0.235, 0.07), (0.17, 0.10), (0.09, 0.06), (0, 0.05)], loc, "rose", rot, "gloss")

    def build():
        body = fuse([cyl(0.66, 2.0, colour="rose", bevel=0.10), cyl(0.38, 1.5, (0, 0.72, -0.05), "rose", (-68, 0, 0), 0.05)], smooth=5)
        cut(body, cyl(0.50, 0.8, (0, 0, 0.95), bevel=0), cyl(0.27, 0.9, (0, 1.40, 0.22), rot=(-68, 0, 0), bevel=0), soften=0)
        group(new_objects(lambda: end(0.66, 0.45)), loc=(0, 0, 0.98))
        group(new_objects(lambda: end(0.38, 0.22)), loc=(0, 1.40, 0.22), rot=(-68, 0, 0))
        cell((-0.14, 0.16, 1.00), (24, 18, 0))
        cell((0.17, -0.02, 1.08), (-20, -34, 0))
        cell((-0.12, -0.20, 1.12), (38, 10, 0))
    group(new_objects(build), rot=(90, 0, -62))


@art("blood")
def blood():
    def width(z):
        return next(a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) for a, b in zip(prof, prof[1:]) if a[1] <= z <= b[1])
    prof = [(0, -0.94), (0.44, -0.88), (0.76, -0.58), (0.80, -0.20), (0.62, 0.20), (0.37, 0.54), (0.22, 0.84), (0.13, 1.02), (0, 1.04)]
    drop = lathe(prof, colour="rose", finish="gloss", smooth_profile=True)
    line = [(width(z) * 0.97 * math.sin(math.radians(a)), -width(z) * 0.97 * math.cos(math.radians(a)), z) for z, a in ((0.12, -70), (-0.10, -67), (-0.32, -60), (-0.50, -47))]
    cut(drop, *new_objects(lambda: tube(line, [0.10, 0.12, 0.12, 0.10])), soften=0.02)
    tube([(x * 0.96, y * 0.96, z) for x, y, z in line], [0.095, 0.115, 0.115, 0.095], "rose_pale", finish="gloss")


@art("neuron")
def neuron():
    s = (-0.42, 0, 0.42)
    limbs = [
        ([s, (-0.90, -0.05, 0.58), (-1.20, 0, 0.88)], [0.26, 0.13, 0.09]), ([(-0.84, -0.04, 0.55), (-1.12, -0.06, 0.42), (-1.30, 0, 0.24)], [0.13, 0.11, 0.09]),
        ([s, (-0.40, 0, 0.98), (-0.62, 0, 1.26)], [0.26, 0.13, 0.09]), ([(-0.41, 0, 0.90), (-0.20, 0, 1.12), (-0.10, 0, 1.30)], [0.13, 0.11, 0.09]),
        ([s, (0.06, 0, 0.72), (0.46, 0, 0.84)], [0.26, 0.12, 0.09]), ([s, (-0.68, 0, -0.06), (-0.98, 0, -0.26)], [0.26, 0.13, 0.09]),
        ([s, (0.0, 0, -0.02), (0.36, 0, -0.38), (0.86, 0, -0.84)], [0.28, 0.12, 0.11, 0.11]),
        ([(0.78, 0, -0.76), (1.06, 0, -0.84), (1.28, 0, -0.74)], [0.11, 0.10, 0.09]), ([(0.78, 0, -0.76), (0.86, 0, -1.06), (0.76, 0, -1.26)], [0.11, 0.10, 0.09]),
    ]
    fuse(new_objects(lambda: [ball(0.46, s, "violet")] + [tube(p, r, "violet") for p, r in limbs]), smooth=4)
    ball(0.19, (-0.50, -0.36, 0.48), "violet_pale", (1, 0.6, 1))
    for x, z in ((0.08, -0.10), (0.37, -0.39), (0.66, -0.67)):
        lathe([(0, -0.19), (0.13, -0.18), (0.205, -0.11), (0.215, 0), (0.205, 0.11), (0.13, 0.18), (0, 0.19)], (x, 0, z), "honey", (0, 135, 0), smooth_profile=True)
