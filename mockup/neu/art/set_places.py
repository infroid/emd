"""Places, deliveries, times of day, food."""
from kit import *


@art("home")
def home():
    tile(1.40, 1.16, (0, 0.02, -0.38), "white", 0.20, 0.44, 0.14)
    soft([(-1.12, 0.04), (0, 1.06), (1.12, 0.04), (1.0, -0.14), (-1.0, -0.14)], 0.54, colour="violet")
    tile(0.44, 0.62, (0, -0.22, -0.62), "violet", 0.14, 0.14, 0.05)


@art("hospital")
def hospital():
    for s in (-1, 1):
        tile(0.72, 1.06, (s * 0.64, 0.06, -0.42), "white", 0.12, 0.30, 0.09)
        for z in (-0.18, -0.58):
            tile(0.24, 0.20, (s * 0.72, -0.10, z), "violet_soft", 0.05, 0.08, 0.03)
    tile(0.96, 1.80, (0, -0.02, -0.05), "white", 0.18, 0.44, 0.13)
    tile(0.64, 0.64, (0, -0.24, 0.42), "violet", 0.18, 0.12, 0.05)
    heart(0.42, 0.14, (0, -0.34, 0.42), "white")
    tile(0.36, 0.52, (0, -0.24, -0.70), "violet", 0.12, 0.12, 0.04)


@art("shop")
def shop():
    """A pharmacy: a shop with a capsule on its sign."""
    tile(1.60, 1.24, (0, 0.04, -0.38), "white", 0.14, 0.40, 0.12)
    for i in range(5):
        x, c = -0.76 + i * 0.38, "violet" if i % 2 == 0 else "white"
        slab([(x - 0.19, 0.44), (x + 0.19, 0.44), (x + 0.19, 0.0)] + [(x + 0.19 * math.cos(math.radians(a)), 0.19 * math.sin(math.radians(a))) for a in range(0, -181, -20)], 0.34, 0.07, (0, -0.16, 0), c)
    tile(0.44, 0.70, (-0.38, -0.18, -0.62), "violet", 0.12, 0.12, 0.05)
    tile(0.60, 0.42, (0.34, -0.18, -0.50), "violet_pale", 0.10, 0.12, 0.05)
    turn(0, lambda: (pill(0.20, 0.96, (0, 0, 0), "white", (0, 90, 0)), pill(0.21, 0.48, (0.24, 0, 0), "violet", (0, 90, 0))), (0, -0.10, 0.74))


@art("bank")
def bank():
    soft([(-1.08, 0.34), (0, 1.02), (1.08, 0.34), (1.06, 0.18), (-1.06, 0.18)], 0.50, colour="violet")
    for x in (-0.66, -0.22, 0.22, 0.66):
        pill(0.115, 1.06, (x, 0, -0.26))
    tile(1.76, 0.24, (0, 0, -0.62), "white", 0.08, 0.44, 0.08)
    tile(2.0, 0.24, (0, 0, -0.84), "violet", 0.10, 0.50, 0.10)


@art("pin")
def pin():
    shape = [(0.70 * math.cos(math.radians(a)), 0.30 + 0.70 * math.sin(math.radians(a))) for a in range(-20, 201, 10)]
    soft(shape + [(-0.40, -0.42), (0, -1.04), (0.40, -0.42)], 0.50, colour="violet")
    disc(0.30, (0, -0.24, 0.32), "white", 0.16, 0.06)


@art("ambulance")
def ambulance():
    soft([(-1.0, 0.58), (0.42, 0.58), (0.74, 0.12), (1.04, -0.02), (1.04, -0.54), (-1.0, -0.54)], 0.50)
    slab(soft2d([(0.14, 0.38), (0.36, 0.38), (0.60, 0.04), (0.14, 0.04)], 2, 0.12), 0.10, 0.04, (0, -0.25, 0), "ink")
    tile(1.90, 0.16, (0, -0.21, -0.22), "violet", 0.05, 0.12, 0.05)
    heart(0.42, 0.16, (-0.44, -0.28, 0.20), "violet")
    slab([(0.15 * math.cos(math.radians(a)), 0.17 * math.sin(math.radians(a))) for a in range(0, 181, 15)], 0.26, 0.05, (-0.10, 0, 0.54), "red")
    for x in (-0.54, 0.56):
        disc(0.27, (x, -0.10, -0.54), "violet_soft", 0.44, 0.10)
        disc(0.12, (x, -0.33, -0.54), "white", 0.06, 0.02)


@art("scooter")
def scooter():
    for x in (-0.62, 0.70):
        ring(0.25, 0.12, (x, 0, -0.62), "violet_soft", (1, 1, 1.4))
        disc(0.13, (x, 0, -0.62), "white", 0.24, 0.05)
    tube([(0.70, -0.02, -0.60), (0.60, -0.02, -0.10), (0.42, -0.02, 0.62)], [0.10, 0.14, 0.11], "white")
    tube([(0.22, -0.02, 0.76), (0.42, -0.02, 0.68), (0.56, -0.02, 0.62)], 0.09, "violet")
    soft([(0.44, 0.24), (0.66, 0.24), (0.74, -0.60), (0.36, -0.72), (-0.94, -0.68), (-1.04, -0.04), (-0.20, -0.04), (-0.08, -0.44), (0.36, -0.44)], 0.40, (0, -0.08, 0), smooth=5)
    tile(0.76, 0.18, (-0.56, -0.08, -0.02), "violet_soft", 0.08, 0.44, 0.07)
    tile(0.80, 0.72, (-0.58, -0.08, 0.46), "violet", 0.18, 0.52, 0.14)
    heart(0.38, 0.14, (-0.58, -0.38, 0.46), "white")


@art("box")
def box_():
    """A parcel, taped from top to bottom, with a heart on it."""
    tile(1.76, 1.70, (0, 0, 0), "violet_soft", 0.20, 0.50, 0.14)
    tile(0.50, 1.74, (0, -0.04, 0), "violet", 0.06, 0.50, 0.06)
    disc(0.40, (0, -0.28, 0), depth=0.14, bevel=0.06)
    heart(0.46, 0.14, (0, -0.38, -0.01), "violet")


@art("bag")
def bag():
    """An order."""
    slab(soft2d([(-0.80, 0.50), (0.80, 0.50), (0.88, -0.98), (-0.88, -0.98)], 3, 0.12), 0.44, 0.14, colour="violet")
    tube([(-0.40, -0.24, 0.16), (-0.40, -0.16, 0.56), (-0.30, -0.10, 0.88), (0, -0.08, 1.0), (0.30, -0.10, 0.88), (0.40, -0.16, 0.56), (0.40, -0.24, 0.16)], 0.08, "violet_soft")
    turn(40, lambda: (pill(0.20, 0.90), pill(0.21, 0.45, (0, 0, 0.225), "violet_soft")), (0, -0.28, -0.36))


@art("sun")
def sun():
    disc(0.56, colour="amber", depth=0.44, bevel=0.2)
    for i in range(8):
        a = math.radians(45 * i)
        rod((0.80 * math.cos(a), 0.80 * math.sin(a)), (0.94 * math.cos(a), 0.94 * math.sin(a)), 0.115, "amber")


def _half_sun(z: float, rays: bool):
    disc(0.52, (0, 0.02, z), "amber", 0.40, 0.18)
    if rays:
        for d in (20, 55, 90, 125, 160):
            a = math.radians(d)
            rod((0.78 * math.cos(a), z + 0.78 * math.sin(a)), (0.90 * math.cos(a), z + 0.90 * math.sin(a)), 0.105, "amber")


def _chevron(z: float, up: int):
    tube([(-0.24, -0.26, z - up * 0.10), (0, -0.26, z + up * 0.10), (0.24, -0.26, z - up * 0.10)], 0.075, "violet")


@art("sunrise")
def sunrise():
    _half_sun(-0.18, True)
    tile(1.96, 0.62, (0, -0.02, -0.48), "white", 0.28, 0.44, 0.14)
    _chevron(-0.48, 1)


@art("sunset")
def sunset():
    """Low, without rays, and the arrow goes down."""
    _half_sun(-0.20, False)
    blob([((0.46, -0.16, 0.06), 0.20), ((0.70, -0.16, 0.12), 0.25), ((0.90, -0.16, 0.02), 0.17)], "violet_soft")
    tile(1.96, 0.62, (0, -0.02, -0.48), "white", 0.28, 0.44, 0.14)
    _chevron(-0.48, -1)


@art("moon")
def moon():
    out = [(0.96 * math.cos(math.radians(a)), 0.96 * math.sin(math.radians(a))) for a in range(84, 350, 7)]
    inner = [(0.40 + 0.72 * math.cos(math.radians(a)), 0.30 + 0.72 * math.sin(math.radians(a))) for a in range(294, 139, -7)]
    soft(out + inner, 0.46, colour="violet_soft", smooth=7)
    soft(star2d(0.36, 0.44, 0.34), 0.26, smooth=3)


@art("calorie")
def calorie():
    """Food, a meal plan: a plate, a fork and a knife."""
    disc(0.70, colour="white", depth=0.30, bevel=0.12)
    ring(0.44, 0.05, (0, -0.15, 0), "violet_pale", (1, 1, 0.5))
    rod((-0.94, 0.30), (-0.94, -0.90), 0.09, "violet")
    for x in (-1.10, -0.94, -0.78):
        rod((x, 0.44), (x, 0.90), 0.055, "violet")
    tile(0.42, 0.24, (-0.94, 0, 0.34), "violet", 0.11, 0.16, 0.05)
    rod((0.92, 0.10), (0.92, -0.90), 0.09, "violet")
    slab(soft2d([(0.82, 0.94), (1.06, 0.80), (1.14, 0.0), (0.82, 0.0)], 2, 0.2), 0.18, 0.06, colour="violet")


@art("water")
def water():
    """Drinking water: a glass, more than half full."""
    def cup(top, bottom, z0, z1, r):
        """A glass seen from the front: straight sides, narrower at the foot, round corners there."""
        slope = (top - bottom) / (z1 - z0)
        foot = [(bottom - r * (1 - math.sin(a)) + slope * r * (1 - math.cos(a)), z0 + r * (1 - math.cos(a))) for a in [math.pi / 2 * i / 8 for i in range(9)]]
        right = [*foot, (top, z1)]
        return right + [(-x, z) for x, z in reversed(right)]
    slab(soft2d(cup(0.82, 0.60, -0.98, 0.98, 0.26), 4, 0.12), 0.44, 0.13)
    slab(soft2d(cup(0.64, 0.47, -0.80, 0.84, 0.18), 4, 0.08), 0.12, 0.04, (0, -0.18, 0), "violet_pale")
    full = cup(0.575, 0.47, -0.80, 0.26, 0.18)
    half = len(full) // 2
    wave = [(0.575 - 0.115 * i, 0.26 + 0.07 * math.sin(math.pi * i / 5)) for i in range(1, 10)]
    slab([*full[:half], *wave, *full[half:]], 0.14, 0.04, (0, -0.24, 0), "violet")
    rod((-0.30, -0.02), (-0.25, -0.42), 0.06, "violet_soft", y=-0.32)
