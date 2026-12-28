"""The one scene: someone is with you. It opens the app and stands large on the landing page, so it may show more."""
from kit import *

SIDES = (-1, 1)


def _chair():
    for s in SIDES:
        torus(0.47, 0.062, (0.10, s * 0.40, -0.58), "violet_deep", (90, 0, 0))
        torus(0.36, 0.022, (0.10, s * 0.46, -0.58), "violet_soft", (90, 0, 0))
        for a in (0, 60, 120):
            pill(0.022, 0.88, (0.10, s * 0.40, -0.58), "stone", (0, a, 0))
        ball(0.09, (0.10, s * 0.42, -0.58), "violet_soft")
        torus(0.115, 0.05, (-0.62, s * 0.30, -0.89), "violet", (90, 0, 0))
        tube([(-0.36, s * 0.31, -0.42), (-0.60, s * 0.31, -0.60), (-0.62, s * 0.31, -0.82)], 0.04, "stone")
        tube([(0.40, s * 0.31, -0.40), (0.46, s * 0.31, 0.10), (0.50, s * 0.31, 0.32), (0.76, s * 0.31, 0.37)], 0.045, "stone")
        pill(0.056, 0.20, (0.80, s * 0.31, 0.375), "violet", (0, 100, 0))
        box((0.56, 0.12, 0.09), 0.04, (0.02, s * 0.37, -0.10), "violet_soft")
    box((0.86, 0.66, 0.15), 0.07, (-0.02, 0, -0.42), "violet")
    box((0.16, 0.66, 0.78), 0.075, (0.42, 0, -0.04), "violet", (0, 6, 0))
    box((0.30, 0.62, 0.07), 0.03, (-0.86, 0, -0.90), "stone", (0, -12, 0))


def _sitting():
    fuse([ball(0.30, (0.16, 0, -0.18), scale=(0.95, 1, 0.9)), ball(0.29, (0.18, 0, 0.10), scale=(0.88, 0.98, 1)), ball(0.25, (0.14, 0, 0.30), scale=(0.9, 1.12, 0.8)),
          *[o for s in SIDES for o in _limb([(0.14, s * 0.27, 0.32), (0.02, s * 0.35, 0.06), (-0.26, s * 0.27, 0.00)], [0.115, 0.10, 0.085])]], "violet_soft", smooth=5)
    fuse([o for s in SIDES for o in _limb([(0.12, s * 0.15, -0.26), (-0.44, s * 0.15, -0.24), (-0.62, s * 0.15, -0.76)], [0.15, 0.135, 0.10])], "violet_pale", smooth=4)
    for s in SIDES:
        ball(0.115, (-0.72, s * 0.15, -0.83), "white", (1.5, 0.9, 0.7))
        ball(0.082, (-0.31, s * 0.25, 0.00), "skin")
    pill(0.10, 0.24, (0.10, 0, 0.44), "skin", (0, -8, 0))
    ball(0.25, (0.02, 0, 0.70), "skin", (0.98, 0.94, 1.06))
    ball(0.048, (-0.225, 0, 0.66), "skin")
    blob([((0.10, 0, 0.78), 0.255, (0.96, 1.02, 0.92)), ((-0.05, 0, 0.90), 0.14, (1.1, 1.3, 0.7)), ((0.34, 0, 0.86), 0.12)], "stone", smooth=4, detail=0.025)


def _standing():
    fuse([ball(0.27, (1.10, 0, -0.10), scale=(0.9, 1, 1)), ball(0.27, (1.05, 0, 0.20), scale=(0.88, 1, 1.1)), ball(0.26, (0.97, 0, 0.50), scale=(0.95, 1.16, 0.85)),
          *[o for s in SIDES for o in _limb([(0.97, s * 0.29, 0.52), (0.98, s * 0.38, 0.26)], [0.12, 0.105])]], "violet", smooth=5)
    fuse([o for s in SIDES for o in _limb([(1.10, s * 0.13, -0.16), (1.14, s * 0.14, -0.55), (1.13, s * 0.14, -0.88)], [0.165, 0.135, 0.12])], "violet_pale", smooth=4)
    for s in SIDES:
        fuse(_limb([(0.98, s * 0.38, 0.25), (0.84, s * 0.36, 0.29), (0.70, s * 0.315, 0.38)], [0.08, 0.074, 0.088]), "skin_deep", smooth=3)
        ball(0.12, (1.06, s * 0.14, -0.94), "white", (1.55, 0.95, 0.65))
    pill(0.10, 0.26, (0.90, 0, 0.72), "skin_deep", (0, -14, 0))
    ball(0.255, (0.80, 0, 0.99), "skin_deep", (0.98, 0.94, 1.06))
    ball(0.048, (0.55, 0, 0.95), "skin_deep")
    blob([((0.89, 0, 1.07), 0.262, (0.96, 1.02, 0.92)), ((0.74, 0, 1.19), 0.145, (1.1, 1.3, 0.7)), ((1.12, 0, 0.92), 0.13), ((1.16, 0, 0.76), 0.11)], "ink", smooth=4, detail=0.025)


def _limb(points, r):
    """Tapered arm or leg: a run of balls, close enough to melt into one."""
    out = []
    for (a, ra), (b, rb) in zip(zip(points, r), zip(points[1:], r[1:])):
        a, b = Vector(a), Vector(b)
        n = max(3, int((b - a).length / 0.05))
        out += [ball(ra + (rb - ra) * i / n, tuple(a.lerp(b, i / n))) for i in range(n + 1)]
    return out


@art("care")
def care():
    """Looking after someone."""
    _chair()
    _sitting()
    _standing()
    heart(0.50, 0.22, (-0.52, 0, 1.12), "violet")
