"""Medicines by their form. Violet is the medicine, or the part you press."""
from kit import *


@art("capsule")
def capsule():
    dome = [(0.44 * math.cos(math.radians(a)), 0.56 + 0.44 * math.sin(math.radians(a))) for a in range(0, 91, 6)]
    turn(42, lambda: (pill(0.42, 2.0), lathe([(0.44, 0.0), (0.44, 0.56)] + dome, colour="violet"), torus(0.43, 0.03, colour="violet_deep")))


@art("tablet")
def tablet():
    disc(0.70, (-0.26, 0.06, 0.22), "white", 0.36, 0.16)
    turn(-45, lambda: rod((0, -0.44), (0, 0.44), 0.04, y=-0.12), (-0.26, 0, 0.22))
    disc(0.44, (0.52, -0.16, -0.46), "violet", 0.32, 0.14)
    turn(45, lambda: rod((0, -0.24), (0, 0.24), 0.035, "violet_deep", -0.32), (0.52, 0, -0.46))


@art("syrup")
def syrup():
    tile(0.70, 0.40, (0, 0, 0.80), "violet", 0.12, 0.60, 0.12)
    tile(1.24, 1.56, (0, 0, -0.20), "white", 0.40, 0.56, 0.18)
    tile(1.25, 0.76, (0, -0.02, -0.30), "violet_pale", 0.04, 0.58, 0.03)
    drop(0.60, (0, -0.32, -0.30))


@art("pillbottle")
def pillbottle():
    tile(1.20, 0.44, (0, 0, 0.78), "violet", 0.14, 0.70, 0.12)
    tile(1.40, 1.50, (0, 0, -0.24), "white", 0.30, 0.60, 0.18)
    tile(1.42, 0.76, (0, -0.04, -0.28), "violet_pale", 0.06, 0.60, 0.05)
    turn(62, lambda: (pill(0.18, 0.80), pill(0.19, 0.40, (0, 0, 0.20), "violet")), (0, -0.42, -0.28))


@art("lozenge")
def lozenge():
    for s in (-1, 1):
        soft([(s * 0.44, 0.10), (s * 1.02, 0.46), (s * 0.90, 0), (s * 1.02, -0.46), (s * 0.44, -0.10)], 0.26, smooth=4)
    disc(0.62, colour="violet", depth=0.50, bevel=0.22)
    ring(0.36, 0.055, (0, -0.24, 0), "violet_pale")


@art("suppository")
def suppository():
    bullet = [(0, -0.90), (0.34, -0.90), (0.42, -0.82), (0.42, 0.10), (0.36, 0.46), (0.22, 0.78), (0.08, 0.92), (0, 0.94)]
    turn(30, lambda: (lathe(bullet, colour="white", smooth_profile=True), tile(1.02, 1.06, (0, -0.10, -0.50), "violet", 0.26, 0.76, 0.18)))


@art("eyedrop")
def eyedrop():
    tile(1.10, 0.96, (0, 0, 0.52), "white", 0.30, 0.52, 0.17)
    tile(0.74, 0.30, (0, 0, -0.08), "violet", 0.10, 0.48, 0.10)
    lathe([(0, -0.24), (0.10, -0.22), (0.18, 0.06), (0.18, 0.12), (0, 0.12)], (0, 0, -0.32), "violet")
    slab([(-0.36, 0.52), (-0.20, 0.70), (0, 0.76), (0.20, 0.70), (0.36, 0.52), (0.20, 0.34), (0, 0.28), (-0.20, 0.34)], 0.10, 0.04, (0, -0.28, 0), "violet_pale", smooth=True)
    disc(0.13, (0, -0.35, 0.52), "violet", 0.06, 0.025)
    drop(0.46, (0, 0, -0.90))


@art("cream")
def cream():
    blob([((0, 0, 0.10), 0.62, (1.1, 0.8, 0.5)), ((0.02, 0, 0.40), 0.44, (1.1, 0.8, 0.55)), ((-0.02, 0, 0.64), 0.25), ((0.10, 0, 0.84), 0.11)], smooth=3)
    tile(1.80, 0.86, (0, -0.02, -0.46), "violet", 0.26, 0.90, 0.20)
    tile(1.81, 0.24, (0, -0.04, -0.46), "violet_pale", 0.04, 0.90, 0.04)


def _tube(label):
    """A tube standing on its cap; label() draws on its front."""
    soft([(-0.62, 1.0), (0.62, 1.0), (0.46, -0.50), (-0.46, -0.50)], 0.46, smooth=10)
    tile(1.26, 0.22, (0, 0, 0.92), "stone", 0.07, 0.24, 0.07)
    tile(0.80, 0.44, (0, 0, -0.74), "violet", 0.13, 0.54, 0.13)
    label()


@art("ointment")
def ointment():
    _tube(lambda: plus(0.56, 0.14, (0, -0.28, 0.22), "violet", arm=0.40))


@art("gel")
def gel():
    _tube(lambda: drop(0.64, (0, -0.24, 0.22)))


@art("patch")
def patch():
    def strip():
        tile(2.10, 0.82, colour="violet_soft", r=0.40, depth=0.30, bevel=0.12)
        tile(0.76, 0.66, (0, -0.10, 0), "white", 0.16, 0.24, 0.09)
        for s in (-1, 1):
            for x, z in ((0.60, 0.16), (0.60, -0.16), (0.82, 0)):
                ball(0.055, (s * x, -0.15, z), "violet")
    turn(-38, strip)


@art("inhaler")
def inhaler():
    tile(0.66, 0.90, (0.20, 0.02, 0.62), "white", 0.18, 0.44, 0.15)
    soft([(-0.18, 0.44), (0.62, 0.44), (0.62, -0.94), (-0.86, -0.94), (-0.86, -0.38), (-0.18, -0.26)], 0.60, colour="violet", smooth=16)
    tile(0.26, 0.52, (-0.90, -0.02, -0.66), "violet_soft", 0.10, 0.56, 0.10)


@art("nebulizer")
def nebulizer():
    """A mask over nose and mouth, the cup with the medicine under it, and its tube."""
    for s in (-1, 1):
        rod((s * 0.60, 0.16), (s * 0.98, 0.26), 0.07)
    soft([(-0.16, 1.02), (0.16, 1.02), (0.36, 0.60), (0.82, 0.04), (0.74, -0.34), (0.40, -0.48), (-0.40, -0.48), (-0.74, -0.34), (-0.82, 0.04), (-0.36, 0.60)], 0.56, smooth=16)
    ring(0.20, 0.065, (0, -0.27, 0.10), "stone")
    tile(0.56, 0.56, (0, -0.14, -0.56), "violet", 0.16, 0.50, 0.14)
    tube([(0, -0.10, -0.80), (0.10, -0.10, -1.0), (0.46, -0.10, -1.04), (0.80, -0.10, -0.92)], 0.08, "violet_soft")


@art("injection")
def injection():
    def syringe():
        rod((0, -0.60), (0, -1.12), 0.045)
        tile(0.26, 0.22, (0, 0, -0.58), "stone", 0.07, 0.26, 0.06)
        tile(0.62, 1.10, (0, 0, 0.04), "white", 0.16, 0.44, 0.15)
        tile(0.40, 0.60, (0, -0.18, -0.14), "violet", 0.10, 0.14, 0.05)
        for z in (0.36, 0.22):
            rod((0.08, z), (0.20, z), 0.04, y=-0.22)
        tile(0.94, 0.20, (0, 0, 0.62), "violet", 0.09, 0.40, 0.09)
        rod((0, 0.66), (0, 0.98), 0.09)
        tile(0.64, 0.20, (0, 0, 1.04), "violet", 0.09, 0.40, 0.09)
    turn(42, syringe)


@art("iv")
def iv():
    tube([(-0.14, 0, 0.88), (-0.10, 0, 1.02), (0.10, 0, 1.02), (0.14, 0, 0.88)], 0.06, "stone")
    tile(1.24, 1.24, (0, 0, 0.26), "white", 0.34, 0.44, 0.16)
    tile(0.96, 0.60, (0, -0.18, 0.04), "violet", 0.20, 0.14, 0.05)
    tile(0.26, 0.34, (0, 0, -0.50), "violet_soft", 0.09, 0.26, 0.08)
    tube([(0, 0, -0.66), (0, 0, -0.84), (0.16, 0, -0.98), (0.44, 0, -0.96), (0.56, 0, -0.76)], 0.06, "stone")
