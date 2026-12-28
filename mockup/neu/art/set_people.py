"""Moods and people. A mood is a white face; people wear the app's own colours."""
from kit import *


def _on(x: float, z: float, lift: float = 0.0):
    """A point on the front of a mood."""
    return (x, -0.6 * math.sqrt(max(0.0, 1 - x * x - z * z)) - lift, z)


def _mood(*parts):
    ball(1, colour="white", scale=(1, 0.6, 1))
    for part in parts:
        part()


def _eyes(z: float = 0.18, dx: float = 0.34):
    return lambda: [ball(0.12, _on(s * dx, z), "ink", (0.85, 0.5, 1.2)) for s in (-1, 1)]


def _stroke(points, colour="violet", r: float = 0.075):
    return lambda: tube([_on(x, z) for x, z in points], r, colour)


@art("smile")
def smile():
    _mood(_eyes(), _stroke([(-0.42, -0.18), (-0.24, -0.40), (0, -0.48), (0.24, -0.40), (0.42, -0.18)]))


@art("neutral")
def neutral():
    _mood(_eyes(), _stroke([(-0.34, -0.32), (0, -0.32), (0.34, -0.32)]))


@art("sad")
def sad():
    _mood(_eyes(), _stroke([(-0.38, -0.50), (-0.20, -0.32), (0, -0.26), (0.20, -0.32), (0.38, -0.50)]))


@art("dizzy")
def dizzy():
    def cross(s, d):
        return _stroke([(s * 0.36 - 0.13, 0.20 - d * 0.13), (s * 0.36 + 0.13, 0.20 + d * 0.13)], "ink", 0.06)
    _mood(*[cross(s, d) for s in (-1, 1) for d in (-1, 1)], _stroke([(-0.32, -0.38), (-0.16, -0.28), (0, -0.38), (0.16, -0.48), (0.32, -0.38)]))
    for x, z, k in ((-0.62, 0.86, 0.24), (0, 1.06, 0.28), (0.62, 0.86, 0.24)):
        soft(star2d(k, x, z), 0.24, (0, -0.30, 0), "violet_soft", smooth=2)


@art("sweat")
def sweat():
    """Shaky, sweating."""
    _mood(_eyes(0.12), _stroke([(-0.36, -0.40), (-0.18, -0.32), (0, -0.40), (0.18, -0.48), (0.36, -0.40)]))
    drop(0.56, (0.70, -0.42, 0.52), "violet_soft")
    drop(0.36, (-0.72, -0.42, 0.40), "violet_soft")


@art("queasy")
def queasy():
    """Sick: eyes pressed shut, cheeks full."""
    def shut(s):
        return _stroke([(s * 0.50, 0.32), (s * 0.24, 0.18), (s * 0.50, 0.04)], "ink", 0.06)
    _mood(shut(-1), shut(1), _stroke([(-0.36, -0.36), (-0.24, -0.46), (-0.12, -0.34), (0, -0.46), (0.12, -0.34), (0.24, -0.46), (0.36, -0.36)], r=0.065))
    for s in (-1, 1):
        ball(0.17, _on(s * 0.64, -0.18), "violet_pale", (1, 0.4, 0.8))


@art("teddy")
def teddy():
    """Children."""
    for s in (-1, 1):
        ball(0.32, (s * 0.62, 0.05, 0.74), scale=(1, 0.6, 1))
        ball(0.17, (s * 0.62, -0.14, 0.74), "violet_soft", (1, 0.4, 1))
    ball(0.86, (0, 0, 0.06), scale=(1, 0.65, 0.92))
    ball(0.34, (0, -0.46, -0.14), "violet_pale", (1.1, 0.5, 0.86))
    ball(0.12, (0, -0.64, -0.02), "ink", (1.2, 0.6, 0.85))
    for s in (-1, 1):
        ball(0.095, (s * 0.36, -0.52, 0.20), "ink", (1, 0.5, 1.1))
        soft([(0, -0.84), (s * 0.44, -0.62), (s * 0.44, -1.08)], 0.26, (0, -0.44, 0), "violet", smooth=4)
    ball(0.12, (0, -0.56, -0.85), "violet_deep")


@art("user")
def user():
    person(1.7, "violet")


@art("doctor")
def doctor():
    person(1.7, "white")
    slab([(-0.18, -0.02), (0.18, -0.02), (0, -0.40)], 0.10, 0.03, (0, -0.30, -0.10), "violet", (-24, 0, 0))
    tube([(-0.22, -0.16, 0.0), (-0.34, -0.44, -0.28), (-0.24, -0.54, -0.54), (0.04, -0.56, -0.66), (0.24, -0.54, -0.54)], 0.05, "violet")
    tube([(0.22, -0.16, 0.0), (0.36, -0.42, -0.24), (0.36, -0.50, -0.40)], 0.05, "violet")
    disc(0.13, (0.28, -0.58, -0.48), "violet_soft", 0.10, 0.04)


@art("surgeon")
def surgeon():
    person(1.7, "violet_soft", hair=None)
    k = 1.7 / 1.6
    head = 0.40 * k
    slab([(-0.17, 0.02), (0.17, 0.02), (0, -0.30)], 0.10, 0.03, (0, -0.18, -0.04), "skin", (-40, 0, 0))
    ball(0.31 * k, (0, -0.09, head - 0.14), "white", (1, 0.98, 0.70))
    group([lathe([(0.35 * k, 0), (0.385 * k, 0.12), (0.34 * k, 0.28), (0.18 * k, 0.38), (0, 0.40)], colour="violet", smooth_profile=True)], (0, 0.04, head + 0.06), (-12, 0, 0))


@art("people")
def people():
    """Family, contacts."""
    person(1.36, "violet", hair="ink", loc=(-0.40, 0.10, 0.28))
    person(1.36, "violet_soft", skin="skin_deep", hair="ink", loc=(0.44, 0.14, 0.28), long_hair=True)
    person(0.98, "white", hair="ink", loc=(0.03, -0.62, -0.26))
