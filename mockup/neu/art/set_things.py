"""Things people use: phone, camera, money, cards, papers that say who you are."""
from kit import *

# a rupee sign as strokes on a 1 x 1 square
RUPEE = [[(-0.34, 0.42), (0.34, 0.42)], [(-0.34, 0.16), (0.34, 0.16)], [(-0.30, 0.42), (0.02, 0.40), (0.16, 0.16), (0.02, -0.08), (-0.30, -0.10), (0.18, -0.50)]]


def rupee(size: float, loc: Vec, colour="white", r: float = 0.075):
    x, y, z = loc
    for i, line in enumerate(RUPEE):
        pts = [(x + size * a, y, z + size * b) for a, b in line]
        if i == 2:
            tube(pts[:5], r, colour)
            tube([pts[4], pts[5]], r, colour)
        else:
            tube(pts, r, colour)


@art("clock")
def clock():
    disc(1.0, colour="white", depth=0.40, bevel=0.17)
    for i in range(4):
        a = math.radians(90 * i)
        ball(0.075, (0.70 * math.cos(a), -0.20, 0.70 * math.sin(a)), "stone")
    tube([(0, -0.28, 0.50), (0, -0.28, 0), (0.34, -0.28, -0.22)][:2], 0.085, "violet")
    tube([(0, -0.28, 0), (0.36, -0.28, -0.20)], 0.085, "violet")


@art("camera")
def camera():
    tile(0.90, 0.60, (0, 0.02, 0.50), "white", 0.20, 0.36, 0.12)
    tile(1.96, 1.36, (0, 0, -0.10), "white", 0.36, 0.44, 0.15)
    disc(0.52, (0, -0.20, -0.12), "violet", 0.30, 0.10)
    disc(0.33, (0, -0.36, -0.12), "ink", 0.14, 0.05)
    ball(0.085, (-0.12, -0.43, 0.02), "white", (1, 0.5, 1))
    disc(0.10, (0.70, -0.20, 0.30), "violet_soft", 0.12, 0.05)


@art("video")
def video():
    tile(1.40, 1.26, (-0.28, 0, 0), "violet", 0.36, 0.44, 0.16)
    soft([(0.48, 0.22), (1.06, 0.62), (1.06, -0.62), (0.48, -0.22)], 0.40, smooth=6)
    disc(0.12, (-0.64, -0.20, 0.30), "white", 0.12, 0.05)


@art("photo")
def photo():
    tile(1.96, 1.60, colour="white", r=0.30)
    tile(1.62, 1.26, (0, -0.14, 0), "violet_pale", 0.18, 0.10, 0.04)
    disc(0.16, (0.44, -0.20, 0.32), "amber", 0.10, 0.04)
    slab(soft2d([(-0.76, -0.56), (-0.26, 0.24), (0.06, -0.20), (0.26, 0.0), (0.76, -0.56)], 2, 0.14), 0.12, 0.05, (0, -0.20, 0), "violet")


@art("mobile")
def mobile():
    tile(1.12, 2.0, colour="white", r=0.32, depth=0.36, bevel=0.13)
    tile(0.88, 1.56, (0, -0.16, 0.04), "violet", 0.20, 0.10, 0.04)
    rod((-0.12, 0.66), (0.12, 0.66), 0.05, "violet_deep", -0.22)
    rod((-0.14, -0.86), (0.14, -0.86), 0.045, y=-0.17)
    tick(0.62, 0.075, (0, -0.24, 0.02))


@art("phone")
def phone():
    """A call."""
    def handset():
        tube([(-0.62, 0, 0.10), (-0.34, 0, -0.16), (0, 0, -0.24), (0.34, 0, -0.16), (0.62, 0, 0.10)], [0.20, 0.19, 0.18, 0.19, 0.20], "violet")
        for s in (-1, 1):
            tile(0.52, 0.54, (s * 0.72, 0, 0.16), "violet", 0.20, 0.42, 0.15, (0, s * 18, 0))
    turn(45, handset, (-0.14, 0, -0.14))
    for r in (0.34, 0.66):
        tube([(0.16 + r * math.cos(math.radians(a)), 0, 0.16 + r * math.sin(math.radians(a))) for a in (4, 45, 86)], 0.085, "stone")


@art("headset")
def headset():
    tube([(-0.76, 0, -0.10), (-0.72, 0, 0.42), (-0.40, 0, 0.84), (0, 0, 0.94), (0.40, 0, 0.84), (0.72, 0, 0.42), (0.76, 0, -0.10)], 0.11, "white")
    tube([(0.76, 0, -0.40), (0.68, 0, -0.76), (0.40, 0, -0.90), (0.14, 0, -0.90)], 0.075, "stone")
    for s in (-1, 1):
        tile(0.44, 0.84, (s * 0.72, -0.06, -0.14), "violet", 0.20, 0.44, 0.16)
    pill(0.13, 0.42, (0.04, 0, -0.90), "violet", (0, 90, 0))


@art("mic")
def mic():
    pill(0.40, 1.24, (0, -0.06, 0.36), "violet")
    for z in (0.52, 0.28):
        rod((-0.16, z), (0.16, z), 0.05, "violet_soft", -0.46)
    tube([(-0.66, 0, 0.18), (-0.58, 0, -0.22), (0, 0, -0.52), (0.58, 0, -0.22), (0.66, 0, 0.18)], 0.09, "stone")
    rod((0, -0.50), (0, -0.86), 0.09)
    tile(0.86, 0.22, (0, 0, -0.90), "white", 0.10, 0.36, 0.09)


def bubble(w: float, h: float, loc: Vec, colour="white", tail: int = -1):
    """A speech bubble with its tail at the bottom left (-1) or right (1)."""
    x, z = tail * w * 0.28, -h / 2
    o = fuse([tile(w, h, (0, 0, 0), colour, min(w, h) * 0.3, 0.36, 0.12), slab([(x - 0.17, z + 0.12), (x + 0.17, z + 0.12), (x + tail * 0.20, z - 0.30)], 0.24, 0.03)], colour, 4)
    o.location = loc
    return o


@art("chat")
def chat():
    bubble(1.14, 0.94, (0.46, 0.18, 0.46), "violet_soft", 1)
    bubble(1.56, 1.14, (-0.24, -0.10, -0.06), "white", -1)
    for x in (-0.60, -0.24, 0.12):
        ball(0.095, (x, -0.28, 0), "violet")


@art("translate")
def translate():
    disc(0.96, colour="white", depth=0.40, bevel=0.18)
    for sx in (0.42, 1):
        ring(0.86, 0.05, (0, -0.19, 0), "violet_soft", (sx, 1, 1))
    for z in (-0.40, 0, 0.40):
        w = math.sqrt(0.84 ** 2 - z * z)
        rod((-w, z), (w, z), 0.05, "violet_soft", -0.20)
    bubble(1.06, 0.76, (0.54, -0.36, -0.36), "violet", 1)
    for x in (0.34, 0.58, 0.82):
        ball(0.075, (x - 0.04, -0.54, -0.36), "white")


@art("info")
def info():
    disc(1.0, colour="white", depth=0.40, bevel=0.17)
    ball(0.15, (0, -0.22, 0.44), "violet", (1, 0.7, 1))
    pill(0.135, 0.80, (0, -0.22, -0.22), "violet")


@art("plus")
def plus_():
    slab(soft2d(plus2d(2.0, 0.40), 2, 0.12), 0.44, 0.15, colour="violet")


@art("tick")
def tick_():
    """Done."""
    disc(1.0, colour="white", depth=0.40, bevel=0.17)
    disc(0.74, (0, -0.18, 0), "violet", 0.14, 0.06)
    tick(0.98, 0.12, (0, -0.30, 0))


@art("sos")
def sos():
    disc(1.0, colour="white", depth=0.36, bevel=0.16)
    disc(0.74, (0, -0.20, 0), "red", 0.36, 0.16)
    heart(0.76, 0.22, (0, -0.42, 0), "white")


@art("cash")
def cash():
    for i in range(3):
        tile(1.10, 0.27, (0.44, 0.10, -0.70 + i * 0.29), "stone" if i % 2 else "white", 0.12, 0.44, 0.10)
    disc(0.80, (-0.22, -0.10, 0.14), "white", 0.34, 0.13)
    disc(0.60, (-0.22, -0.26, 0.14), "violet", 0.10, 0.04)
    rupee(0.72, (-0.22, -0.34, 0.17), "white", 0.065)


@art("card")
def card():
    tile(1.60, 1.0, (0.14, 0.14, 0.34), "white", 0.20, 0.20, 0.08, (0, -10, 0))
    tile(1.96, 1.28, (0, -0.10, -0.14), "violet", 0.24, 0.26, 0.10)
    tile(1.97, 0.24, (0, -0.12, 0.16), "ink", 0.02, 0.26, 0.02)
    tile(0.36, 0.26, (-0.62, -0.24, -0.42), "violet_pale", 0.07, 0.06, 0.025)
    lines([(0.40, 0.68, -0.42)], -0.24, "violet_soft", 0.06)


def _bust(x: float, z: float, k: float, y: float, coat="violet"):
    """A person on a card."""
    ball(0.20 * k, (x, y, z + 0.20 * k), coat, (1, 0.4, 1))
    slab([(x + 0.32 * k * math.cos(math.radians(a)), z - 0.36 * k + 0.34 * k * math.sin(math.radians(a))) for a in range(0, 181, 12)], 0.10, 0.04, (0, y, 0), coat)


@art("idcard")
def idcard():
    """Your details, Medical ID: a badge with a clip."""
    tile(1.96, 1.40, (0, 0, -0.16), "white", 0.28)
    tile(0.60, 0.40, (0, -0.10, 0.60), "violet", 0.14, 0.34, 0.10)
    rod((-0.10, 0.60), (0.10, 0.60), 0.05, "white", -0.28)
    _bust(-0.50, -0.12, 1.15, -0.18)
    lines([(0.10, 0.64, 0.12), (0.10, 0.64, -0.18), (0.10, 0.40, -0.48)], -0.17)


@art("abha")
def abha():
    """The health account card: violet, a heart and a code."""
    tile(1.98, 1.34, colour="violet", r=0.26)
    heart(0.46, 0.16, (-0.56, -0.22, 0.20), "white")
    lines([(-0.76, -0.34, -0.22), (-0.76, -0.50, -0.44)], -0.17, "violet_soft", 0.06)
    tile(0.90, 0.90, (0.40, -0.17, 0), "white", 0.14, 0.12, 0.05)
    for x, z in ((0.18, 0.22), (0.62, 0.22), (0.18, -0.22)):
        tile(0.30, 0.30, (x, -0.24, z), "ink", 0.08, 0.08, 0.03)
        tile(0.11, 0.11, (x, -0.29, z), "white", 0.03, 0.04, 0.015)
    for x, z in ((0.52, -0.12), (0.72, -0.12), (0.62, -0.23), (0.52, -0.34), (0.72, -0.34)):
        tile(0.10, 0.10, (x, -0.24, z), "ink", 0.02, 0.08, 0.02)


@art("licence")
def licence():
    """Proof of who you are: a driving licence."""
    tile(1.98, 1.40, colour="white", r=0.28)
    slab(soft2d([(-0.62, 0.02), (-0.50, 0.08), (-0.34, 0.38), (0.30, 0.38), (0.48, 0.08), (0.64, 0.02), (0.64, -0.24), (-0.62, -0.24)], 2, 0.14), 0.20, 0.08, (0, -0.22, 0.10), "violet")
    slab(soft2d([(-0.32, 0.10), (-0.22, 0.27), (0.18, 0.27), (0.30, 0.10)], 1, 0.12), 0.06, 0.02, (0, -0.33, 0.10), "violet_pale")
    for x in (-0.34, 0.36):
        disc(0.14, (x, -0.30, -0.14), "ink", 0.14, 0.05)
    lines([(-0.60, 0.60, -0.48)], -0.17)


@art("pan")
def pan():
    """Proof of who you are: the tax card, with a signature."""
    tile(1.98, 1.40, colour="white", r=0.28)
    tile(0.60, 0.70, (0.52, -0.16, 0.12), "violet_pale", 0.14, 0.10, 0.04)
    _bust(0.52, 0.10, 0.78, -0.24)
    lines([(-0.68, 0.0, 0.36), (-0.68, -0.24, 0.10)], -0.17)
    tube([(-0.70, -0.20, -0.40), (-0.54, -0.20, -0.20), (-0.44, -0.20, -0.48), (-0.28, -0.20, -0.24), (-0.16, -0.20, -0.46), (0.04, -0.20, -0.34)], 0.055, "violet")


@art("fingerprint")
def fingerprint():
    disc(1.0, colour="white", depth=0.36, bevel=0.15)
    y = -0.22
    for r, a, b, leg in ((0.62, 8, 172, 0.36), (0.40, 0, 180, 0.52), (0.18, 0, 180, 0.50)):
        arc = [(r * math.cos(math.radians(a + (b - a) * i / 6)), y, 0.10 + r * math.sin(math.radians(a + (b - a) * i / 6))) for i in range(7)]
        tube([(arc[0][0], y, 0.10 - leg * 0.7)] + arc + [(arc[-1][0], y, 0.10 - leg)], 0.062, "violet")
    tube([(0, y, 0.08), (0, y, -0.30), (-0.05, y, -0.62)], 0.062, "violet")
