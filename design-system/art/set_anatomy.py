"""The body, after the anatomy: every organ in its own shape and its own colour, one solid of clay (sculpt.py).

What each one has to show stands above it. The shapes follow the plates of Gray's Anatomy (1918, free of rights), proportions
and sides as in a person who faces us: their right is our left. Violet stays the colour of veins, red that of arteries.
Good to look at first, true to the body within that: few large parts, no texture (../BOOK.md, "Icons and objects").
For a clinician to confirm.
"""
from kit import *
from sculpt import Clay, curve
import numpy as np


@art("heart")
def heart_organ():
    """From the front: the right chambers face us, the left one forms the edge and the tip. One vessel stands for those that feed it.
    Plates 490, 492."""
    c = Clay(1.05, 0.85, 1.25)
    # behind: the arch of the aorta with its three branches, the great vein from above
    for x, z, dx in ((-0.12, 0.84, -0.08), (0.10, 0.90, 0.0), (0.32, 0.82, 0.08)):
        c.chain([(x, 0.10, z - 0.1, 0.095), (x + dx, 0.10, z + 0.24, 0.095)], "artery", 0.06)
    c.chain([(-0.06, 0.0, 0.26, 0.22), (-0.15, -0.02, 0.50, 0.22), (-0.02, 0.06, 0.74, 0.21), (0.26, 0.20, 0.76, 0.20), (0.42, 0.32, 0.56, 0.18), (0.44, 0.36, 0.30, 0.16)], "artery", 0.06)
    c.chain([(-0.50, 0.10, 0.20, 0.175), (-0.51, 0.08, 0.56, 0.170), (-0.50, 0.08, 0.86, 0.170)], "vein", 0.04)
    # the chambers
    c.chain([(0.10, 0.06, 0.06, 0.52), (0.27, 0.04, -0.24, 0.49), (0.44, 0.00, -0.54, 0.34), (0.56, -0.02, -0.80, 0.19)], "heart", 0.12)
    c.ball((-0.13, -0.16, -0.16), (0.54, 0.43, 0.47), "heart", 0.18, (0, 28, 0))
    c.chain([(-0.32, -0.18, -0.32, 0.31), (0.00, -0.16, -0.54, 0.31), (0.36, -0.12, -0.68, 0.24)], "heart", 0.18)
    c.ball((-0.54, -0.02, 0.08), (0.28, 0.37, 0.38), "heart_dark", 0.10, (0, -8, 0), tint=0.03)
    c.chain([(0.60, 0.06, 0.24, 0.18), (0.48, -0.12, 0.30, 0.15)], "heart_dark", 0.08, tint=0.03)
    # the lung artery rises in front of the aorta and turns to their left
    c.chain([(0.08, -0.26, 0.08, 0.22), (0.15, -0.27, 0.32, 0.20), (0.28, -0.14, 0.54, 0.185), (0.52, 0.00, 0.62, 0.165), (0.80, 0.06, 0.62, 0.160)], "vein", 0.05, tint=0.03)
    c.vessel([(0.32, 0.12, 0.050), (0.26, -0.10, 0.050), (0.32, -0.34, 0.046), (0.44, -0.62, 0.038)], "artery_soft", 0.2, 0.03)
    c.vessel([(0.27, -0.16, 0.042), (0.10, -0.30, 0.040), (0.02, -0.48, 0.034)], "artery_soft", 0.2, 0.03)
    c.done(depth=0.45)


# The left side of the brain, traced over plate 726 in the pixels of the tracing: its edge, and its nine longest folds.
OUTLINE = [(1141, 210), (1165, 140), (1215, 85), (1300, 40), (1400, 12), (1500, 3), (1600, 8), (1690, 25), (1780, 60), (1860,
           120), (1930, 200), (1968, 290), (1966, 350), (1935, 392), (1880, 412), (1780, 428), (1700, 462), (1600, 487), (1500,
           494), (1420, 486), (1362, 458), (1338, 420), (1346, 388), (1330, 372), (1260, 380), (1200, 360), (1155, 290)]
FOLDS = [
    [(1352, 380), (1420, 350), (1500, 325), (1580, 310), (1650, 300), (1698, 282), (1712, 240), (1700, 212)],
    [(1395, 445), (1425, 402), (1500, 390), (1600, 370), (1680, 360), (1742, 310), (1766, 250)],
    [(1440, 468), (1520, 456), (1600, 440), (1665, 424), (1742, 396), (1790, 340), (1802, 268)],
    [(1645, 4), (1632, 75), (1600, 110), (1588, 160), (1570, 215), (1540, 290)],
    [(1535, 66), (1545, 130), (1530, 185), (1510, 240), (1482, 284)],
    [(1170, 196), (1230, 160), (1290, 120), (1370, 85), (1450, 68), (1535, 62), (1580, 40), (1584, 6)],
    [(1200, 262), (1270, 272), (1340, 262), (1400, 235), (1470, 225), (1522, 196)],
    [(1655, 146), (1740, 156), (1800, 182), (1832, 218), (1890, 238), (1950, 226)],
    [(1846, 300), (1890, 318), (1925, 356)],
]


def _plate_726(points):
    """From the numbers of a tracing over plate 726 to ours."""
    return [((x - 1557) / 417, (250 - y) / 417 + 0.24) for x, y in points]


@art("brain")
def brain():
    """The left side, forehead to the left. Nine of the real folds, traced from plate 726: enough to know it, few enough to rest the eye."""
    c = Clay(1.15, 1.0, 1.1)
    c.chain([(0.20, 0.06, -0.18, 0.22), (0.26, 0.04, -0.44, 0.215), (0.34, 0.06, -0.68, 0.165), (0.38, 0.08, -0.94, 0.150)], "stem", 0.06)
    c.ball((0.62, 0.05, -0.39), (0.41, 0.44, 0.28), "cerebellum", 0.03, (0, -8, 0), tint=0.02)
    c.crease([[(0.24, -0.34), (0.60, -0.36), (1.02, -0.30)], [(0.28, -0.50), (0.62, -0.53), (0.96, -0.46)]], 0.08, 0.035, "brain_dark", 0.4)
    c.plate(_plate_726(OUTLINE), 0.0, 1.08, "brain", 0.50, 0.0, tint=0.02)
    c.ball((-0.06, -0.24, 0.32), (0.74, 0.46, 0.38), "brain", 0.34)
    c.chain([(-0.42, -0.36, -0.20, 0.17), (-0.10, -0.46, -0.14, 0.20), (0.26, -0.44, -0.04, 0.20)], "brain", 0.22)
    c.crease([_plate_726(f) for f in FOLDS], 0.17, 0.070, through=True)
    c.crease([_plate_726(f) for f in FOLDS], 0.070, 0.045, "brain_dark", 0.95, through=True)
    c.done("moist", soften=1.0, depth=0.6)


@art("lungs")
def lungs():
    """Three lobes on their right, two on their left with room for the heart. Windpipe that parts in two. Plates 965, 970."""
    c = Clay(1.1, 0.6, 1.2)
    right = [(-0.38, 0.72), (-0.62, 0.60), (-0.85, 0.22), (-0.97, -0.28), (-0.98, -0.68), (-0.84, -0.86), (-0.56, -0.80), (-0.30, -0.78), (-0.14, -0.78), (-0.12, -0.42), (-0.15, 0.00), (-0.18, 0.36), (-0.23, 0.60)]
    left = [(0.38, 0.72), (0.60, 0.60), (0.83, 0.22), (0.95, -0.28), (0.96, -0.70), (0.82, -0.88), (0.56, -0.82), (0.34, -0.79), (0.19, -0.78), (0.20, -0.62), (0.34, -0.44), (0.37, -0.24), (0.26, -0.06), (0.17, 0.08), (0.18, 0.36), (0.23, 0.60)]
    for o in (right, left):
        c.plate(o, 0.0, 0.88, "lung", 0.38, 0.0)
    c.crease([[(-0.04, -0.02), (-0.44, -0.04), (-0.74, -0.08)], [(-1.1, 0.16), (-0.80, -0.12), (-0.58, -0.44), (-0.42, -0.90)], [(1.1, 0.22), (0.80, -0.06), (0.60, -0.42), (0.46, -0.92)]], 0.13, 0.12, "lung_dark", 0.6)
    c.chain([(0, -0.10, 1.02, 0.145), (0, -0.10, 0.44, 0.145)], "airway", 0.02, tint=0.01)
    for s, e in ((-1, 0.02), (1, 0.08)):
        c.chain([(0, -0.12, 0.44, 0.135), (s * 0.14, -0.18, 0.26, 0.120), (s * 0.34, -0.30, e, 0.100)], "airway", 0.05, tint=0.015)
    for z in (0.56, 0.75, 0.94):
        c.chain([(0.145 * np.sin(a), -0.10 - 0.145 * np.cos(a), z, 0.055) for a in np.radians(range(-110, 111, 20))], "cartilage", 0.02, tint=0.01)
    c.done(soften=1.0, depth=0.4)


@art("liver")
def liver():
    """The large right lobe, the thin left one, the seam between them, the gallbladder under the edge."""
    c = Clay(1.15, 0.7, 0.9)
    c.chain([(-0.30, -0.02, -0.10, 0.10), (-0.24, -0.14, -0.40, 0.175), (-0.20, -0.18, -0.58, 0.19)], "bile", 0.03)
    edge = [(-1.02, -0.06), (-0.98, 0.30), (-0.74, 0.58), (-0.34, 0.66), (0.02, 0.58), (0.20, 0.54), (0.50, 0.54), (0.84, 0.48), (1.04, 0.32), (0.94, 0.14), (0.68, 0.02), (0.38, -0.10), (0.16, -0.20), (0.02, -0.24), (-0.14, -0.38), (-0.44, -0.56), (-0.78, -0.62), (-0.96, -0.42)]
    c.plate(edge, 0.0, 0.64, "liver", 0.30, 0.02, tint=0.015)
    c.ball((-0.46, -0.06, 0.10), (0.54, 0.50, 0.50), "liver", 0.22)
    c.ball((0.42, -0.06, 0.24), (0.46, 0.34, 0.24), "liver", 0.20, (0, 8, 0))
    c.crease([[(0.10, 0.84), (0.13, 0.42), (0.11, 0.08), (0.03, -0.36)]], 0.15, 0.09, "liver_dark", 0.6)
    c.done(soften=1.0, depth=0.4)


@art("kidney")
def kidney():
    """Their right kidney, cut open: bark, five pyramids, the basin that drains them. Artery and vein go in where the ureter comes out."""
    c = Clay(1.05, 0.7, 1.15)
    bean = [(-0.10, 0.96), (-0.48, 0.80), (-0.74, 0.40), (-0.80, -0.06), (-0.68, -0.52), (-0.38, -0.86), (-0.02, -0.92), (0.24, -0.72), (0.28, -0.42), (0.12, -0.18), (0.08, 0.06), (0.16, 0.28), (0.34, 0.50), (0.28, 0.80)]
    c.plate(bean, 0.10, 0.90, "kidney", 0.36, 0.0)
    c._take(c._box((-2, -2, -2), (2, 2, 2)), c.ax[1][None, :, None] + 0.14 + 0 * c.d, "cortex", 0.10, 0.02)
    mid = np.array([-0.06, 0.02])
    c.plate([tuple(mid + (np.array(p) - mid) * 0.84) for p in bean], -0.14, 0.05, "cortex", 0.02, 0.02, tint=0.01)
    for a, far in ((76, 0.66), (122, 0.62), (180, 0.57), (238, 0.62), (284, 0.66)):
        r = np.radians(a)
        d = np.array([np.cos(r), np.sin(r) * 1.08])
        base, tip = mid + d * (far - 0.10), mid + d * 0.34
        c.chain([(tip[0] - 0.05, -0.16, tip[1], 0.085), (base[0] - 0.05, -0.16, base[1], 0.185)], "pyramid", 0.03, flat=(1, 0.75, 1), tint=0.01)
    c.chain([(0.34, 0.06, 0.18, 0.12), (0.62, 0.04, 0.24, 0.12), (0.90, 0.02, 0.25, 0.12)], "artery", 0.03, tint=0.01)
    c.chain([(0.26, 0.10, -0.08, 0.13), (0.62, 0.12, -0.06, 0.13), (0.90, 0.12, -0.06, 0.13)], "vein", 0.03, tint=0.01)
    c.chain([(-0.16, -0.16, 0.24, 0.10), (-0.14, -0.17, 0.02, 0.17), (-0.14, -0.16, -0.20, 0.10)], "pelvis", 0.10, tint=0.015)
    c.chain([(-0.12, -0.17, 0.02, 0.17), (0.12, -0.16, -0.10, 0.16), (0.36, -0.12, -0.32, 0.125), (0.46, -0.06, -0.64, 0.110), (0.45, -0.02, -0.94, 0.110)], "pelvis", 0.10, tint=0.015)
    c.done(soften=1.0, depth=0.4)


@art("stomach")
def stomach():
    """The dome stands higher than the way in. It narrows to the gate, then the first bend of the gut. Plates 1046, 1050."""
    c = Clay(1.1, 0.65, 1.2)
    c.chain([(-0.12, 0.06, 1.02, 0.145), (-0.11, 0.05, 0.80, 0.140), (-0.02, 0.03, 0.58, 0.150), (0.18, 0.02, 0.42, 0.18)], "gut", 0.06, tint=0.10)
    c.chain([(0.44, 0.02, 0.64, 0.34), (0.50, 0.0, 0.34, 0.41), (0.47, -0.02, 0.00, 0.42), (0.32, -0.04, -0.32, 0.39), (0.04, -0.06, -0.54, 0.32), (-0.26, -0.04, -0.56, 0.245), (-0.50, 0.0, -0.44, 0.17)], "stomach", 0.06, tint=0.05)
    c.chain([(-0.52, 0.0, -0.42, 0.15), (-0.68, 0.0, -0.34, 0.195), (-0.85, 0.02, -0.42, 0.185), (-0.90, 0.04, -0.66, 0.180), (-0.86, 0.04, -0.90, 0.175)], "gut", 0.04, tint=0.05)
    c.crease([[(0.60, 0.66), (0.68, 0.30), (0.60, -0.08), (0.36, -0.42), (0.02, -0.62)], [(0.36, 0.40), (0.38, 0.10), (0.26, -0.18), (0.02, -0.38)]], 0.15, 0.055, "stomach_dark", 0.45)
    c.done(soften=1.0, depth=0.4)


@art("gut")
def gut():
    """The large bowel frames the small one: blind end with the appendix low on their right, the left bend higher."""
    c = Clay(1.15, 0.6, 1.2)
    loop = [(-0.40, 0.10), (-0.10, 0.14), (0.24, 0.10), (0.46, 0.06), (0.44, -0.14), (0.16, -0.14), (-0.16, -0.12), (-0.42, -0.18), (-0.42, -0.38), (-0.14, -0.40), (0.18, -0.38), (0.44, -0.40)]
    c.chain([(x, -0.04, z, 0.135) for x, z in loop], "small_gut", 0.012, n=8, tint=0.01)
    path = curve([(-0.72, -0.62), (-0.77, -0.30), (-0.76, 0.10), (-0.70, 0.46), (-0.40, 0.50), (0.02, 0.42), (0.44, 0.50), (0.74, 0.64), (0.85, 0.36), (0.82, 0.02), (0.80, -0.36), (0.62, -0.66), (0.34, -0.68), (0.12, -0.78), (0.06, -0.98)], 40)
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]
    at = np.linspace(0, s[-1], 230)
    swell = 0.165 + 0.055 * np.abs(np.sin(np.pi * at / 0.36)) ** 0.8
    swell[at > s[-1] - 0.45] = np.minimum(swell[at > s[-1] - 0.45], 0.175)
    c.chain([(np.interp(a, s, path[:, 0]), -0.02 + 0.10 * (a > s[-1] - 0.4), np.interp(a, s, path[:, 1]), r) for a, r in zip(at, swell)], "gut", 0.02, straight=True, tint=0.01)
    c.ball((-0.72, -0.02, -0.64), 0.21, "gut", 0.05)
    c.chain([(-0.66, -0.06, -0.80, 0.085), (-0.54, -0.10, -0.96, 0.075), (-0.38, -0.10, -0.94, 0.070)], "gut", 0.05)
    c.done(soften=1.2, depth=0.45)


@art("muscle")
def muscle():
    """A bent arm without its skin, as slim as an arm is: shoulder cap, biceps, triceps below, forearm. Plates 410, 411, 414."""
    c = Clay(1.3, 0.55, 1.2)
    c.chain([(0.74, 0.10, -0.26, 0.16), (0.34, 0.10, -0.40, 0.20), (-0.08, 0.08, -0.44, 0.175), (-0.50, 0.06, -0.45, 0.115)], "muscle", 0.03)
    c.chain([(-0.58, 0.06, -0.38, 0.150), (-0.74, 0.06, -0.06, 0.185), (-0.72, 0.06, 0.24, 0.150), (-0.60, 0.04, 0.62, 0.095)], "muscle", 0.03)
    c.chain([(0.66, -0.10, -0.02, 0.09), (0.36, -0.13, 0.00, 0.195), (0.04, -0.15, -0.04, 0.225), (-0.24, -0.15, -0.13, 0.175), (-0.46, -0.13, -0.18, 0.09)], "muscle", 0.03)
    c.chain([(-0.26, -0.11, -0.26, 0.09), (-0.50, -0.15, -0.10, 0.145), (-0.58, -0.14, 0.16, 0.135), (-0.54, -0.09, 0.46, 0.075), (-0.53, -0.05, 0.66, 0.06)], "muscle", 0.02)
    c.chain([(0.56, 0.06, -0.18, 0.15), (0.10, 0.06, -0.22, 0.17), (-0.40, 0.06, -0.28, 0.13)], "muscle", 0.02)                                  # brachialis, between the two
    c.ball((0.88, 0.04, -0.06), (0.31, 0.33, 0.30), "muscle", 0.05, (0, 20, 0))
    c.crease([[(0.44, 0.04), (0.12, 0.04), (-0.22, -0.06)], [(0.60, -0.34), (0.30, -0.44), (-0.16, -0.48)], [(1.08, 0.02), (0.84, -0.06), (0.62, -0.10)]], 0.10, 0.030, "muscle_dark", 0.45)
    c.paint(lambda x, y, z: np.clip((z - 0.44) / 0.10, 0, 1) * (x < -0.2), "tendon")
    c.chain([(-0.56, -0.01, 0.62, 0.125), (-0.53, -0.01, 0.74, 0.145)], "skin", 0.02, tint=0.012)                                                # a fist, its palm to us
    c.ball((-0.49, 0.04, 0.88), (0.25, 0.17, 0.21), "skin", 0.05, tint=0.012)
    for i, x in enumerate((-0.70, -0.56, -0.42, -0.28)):
        top = (1.02, 1.07, 1.08, 1.05)[i]
        c.chain([(x, 0.10, top - 0.08, 0.070), (x, -0.02, top, 0.076), (x, -0.13, top - 0.05, 0.076), (x + 0.01, -0.17, top - 0.17, 0.072), (x + 0.02, -0.12, top - 0.25, 0.062)], "skin", 0.012, tint=0.01)
    c.chain([(-0.32, -0.02, 0.70, 0.100), (-0.24, -0.16, 0.78, 0.092), (-0.32, -0.26, 0.84, 0.082), (-0.47, -0.27, 0.86, 0.072)], "skin", 0.015, tint=0.01)
    c.done(soften=0.9, depth=0.45)


@art("bone")
def bone():
    """The thigh bone: ball and neck, the knob beside it, the shaft, two rounded ends with a groove. Plate 244."""
    def shape():
        c = Clay(0.72, 0.50, 1.35)
        c.chain([(-0.09, 0, 0.72, 0.21), (-0.06, 0, 0.40, 0.175), (0.00, 0, -0.10, 0.165), (0.02, 0, -0.55, 0.19), (0.02, 0, -0.84, 0.28)], "bone", 0.05)
        c.chain([(-0.06, 0, 0.72, 0.19), (0.12, 0, 0.86, 0.155), (0.26, 0, 0.96, 0.155)], "bone", 0.08)
        c.ball((0.33, -0.02, 0.98), 0.265, "cartilage", 0.05, tint=0.02)
        c.ball((-0.23, 0.02, 0.84), (0.18, 0.20, 0.23), "bone", 0.10, (0, -14, 0))
        c.ball((0.27, 0.0, -0.98), (0.24, 0.30, 0.25), "bone", 0.10)
        c.ball((-0.23, 0.0, -0.96), (0.24, 0.30, 0.24), "bone", 0.10)
        c.paint(lambda x, y, z: np.clip((-z - 1.00 + 0.10 * np.cos(x * 7.5)) / 0.04, 0, 1), "cartilage")
        c.crease([[(0.02, -0.84), (0.02, -1.00), (0.02, -1.25)]], 0.15, 0.07, "bone_dark", 0.35)
        c.done("matte", depth=0.5)
    turn(38, shape)


@art("skeleton")
def skeleton():
    """The rib cage: breastbone, six ribs on each side that reach it through cartilage, the lowest hangs lower. Plates 112, 965."""
    c = Clay(1.1, 0.75, 1.2)
    for i in range(7):
        c.chain([(-0.10, 0.34, 0.86 - i * 0.29, 0.12), (0.10, 0.34, 0.86 - i * 0.29, 0.12)], "bone_dark", 0.01, straight=True)
    wide, out, inn = (0.50, 0.72, 0.84, 0.90, 0.92), (0.50, 0.24, -0.02, -0.28, -0.56), (0.62, 0.42, 0.22, 0.04, -0.12)
    for i, w in enumerate(wide):
        back = 0.94 - i * 0.24
        for s in (-1, 1):
            c.chain([(s * 0.10, 0.36, back, 0.07), (s * w * 0.72, 0.36, back + 0.0, 0.078), (s * w, 0.04, back - 0.20, 0.082), (s * w * 0.72, -0.28, out[i], 0.082), (s * w * 0.50, -0.35, (out[i] * 1.2 + inn[i] * 0.8) / 2, 0.082)], "bone", 0.012, tint=0.01)
            c.chain([(s * w * 0.50, -0.35, (out[i] * 1.2 + inn[i] * 0.8) / 2, 0.082), (s * (0.05 + w * 0.22), -0.38, (out[i] * 0.4 + inn[i] * 1.6) / 2, 0.076), (s * 0.08, -0.38, inn[i], 0.070)], "violet_pale", 0.012, tint=0.01)
    c.plate([(-0.19, 0.84), (0, 0.80), (0.19, 0.84), (0.20, 0.66), (0.11, 0.50), (0.13, 0.12), (0.09, -0.18), (0, -0.34), (-0.09, -0.18), (-0.13, 0.12), (-0.11, 0.50), (-0.20, 0.66)], -0.40, 0.20, "bone", 0.08, 0.02)
    c.done("matte", depth=0.5)


@art("joint")
def joint():
    """A knee from the front: thigh bone with its two rounded ends, kneecap, the cushion between, shin bone. Plate 348."""
    c = Clay(0.95, 0.65, 1.2)
    c.chain([(0, 0.05, 1.20, 0.27), (0, 0.05, 0.86, 0.27), (0, 0.04, 0.56, 0.36)], "bone", 0.10)
    for s in (-1, 1):
        c.ball((s * 0.32, 0.0, 0.36), (0.33, 0.40, 0.32), "bone", 0.14)
    c.chain([(-0.46, 0.0, -0.36, 0.25), (0.46, 0.0, -0.36, 0.25)], "bone", 0.10, flat=(1, 1.4, 0.75))
    c.chain([(0, 0.02, -0.44, 0.40), (0, 0.02, -0.76, 0.27), (0, 0.02, -1.25, 0.25)], "bone", 0.12)
    c.take_below(-1.02); c.take_above(1.02)
    c.chain([(-0.56, -0.02, -0.02, 0.115), (0, -0.12, -0.02, 0.105), (0.56, -0.02, -0.02, 0.115)], "violet", 0.01, flat=(1, 3.1, 1), tint=0.01)
    c.ball((0, -0.44, 0.50), (0.25, 0.17, 0.29), "bone", 0.02)
    c.done("matte", soften=1.2, depth=0.5)


@art("gallbladder")
def gallbladder():
    """Under the edge of the liver: a green pear, its neck, and the duct that carries bile to the gut."""
    c = Clay(1.1, 0.7, 1.15)
    c.plate([(-0.78, 0.88), (-0.2, 1.02), (0.46, 0.98), (1.00, 0.78), (0.94, 0.58), (0.50, 0.40), (0.04, 0.24), (-0.44, 0.06), (-0.88, -0.08), (-1.02, 0.34)], 0.26, 0.58, "liver", 0.27, 0.0)
    c.chain([(0.50, 0.02, 0.62, 0.115), (0.48, -0.06, 0.20, 0.125), (0.47, -0.06, -0.20, 0.125), (0.42, -0.04, -0.60, 0.125), (0.32, 0.0, -0.94, 0.120)], "bile", 0.03, tint=0.012)
    c.chain([(-0.50, -0.20, -0.52, 0.38), (-0.42, -0.20, -0.20, 0.35), (-0.30, -0.18, 0.10, 0.25), (-0.14, -0.16, 0.30, 0.16), (0.04, -0.14, 0.32, 0.115), (0.20, -0.13, 0.16, 0.105), (0.42, -0.08, -0.02, 0.105)], "bile", 0.05, tint=0.012)
    c.done(soften=1.0, depth=0.4)


@art("ear")
def ear():
    """Rim, inner fold that forks at the top, the bowl, the flap in front of the canal, the lobe. Plate 904."""
    c = Clay(0.85, 0.6, 1.2)
    c.plate([(-0.34, 0.30), (-0.42, 0.66), (-0.16, 0.98), (0.26, 0.98), (0.58, 0.62), (0.60, 0.14), (0.44, -0.34), (0.26, -0.64), (0.12, -0.96), (-0.14, -1.02), (-0.32, -0.76), (-0.32, -0.36), (-0.30, 0.0)], 0.16, 0.30, "skin", 0.12, 0.0)
    c.crease([[(-0.16, 0.66), (0.10, 0.74), (0.34, 0.52), (0.40, 0.12), (0.30, -0.28)], [(-0.02, 0.60), (0.06, 0.48)]], 0.14, 0.09, "skin_dark", 0.5)
    c.chain([(0.02, -0.14, 0.04, 0.045), (-0.18, -0.16, 0.10, 0.075), (-0.33, -0.12, 0.36, 0.095), (-0.34, -0.08, 0.64, 0.105), (-0.10, -0.08, 0.91, 0.11), (0.24, -0.08, 0.90, 0.115), (0.51, -0.08, 0.58, 0.115), (0.53, -0.08, 0.14, 0.11), (0.39, -0.06, -0.32, 0.10), (0.24, -0.02, -0.60, 0.10)], "skin", 0.05)
    c.chain([(0.06, -0.02, 0.70, 0.05), (0.18, -0.08, 0.50, 0.075), (0.26, -0.13, 0.26, 0.09), (0.28, -0.15, 0.0, 0.095), (0.20, -0.16, -0.26, 0.095), (0.06, -0.17, -0.40, 0.10)], "skin", 0.05)
    c.chain([(-0.14, -0.02, 0.44, 0.045), (0.06, -0.08, 0.40, 0.065), (0.22, -0.12, 0.30, 0.075)], "skin", 0.05)
    c.ball((-0.04, 0.02, -0.78), (0.25, 0.17, 0.25), "skin", 0.10)
    c.ball((0.02, -0.20, -0.10), (0.19, 0.30, 0.25), "skin_dark", 0.08, (0, 14, 0), tint=0.10, cut=True)
    c.ball((-0.12, -0.02, -0.14), (0.11, 0.20, 0.13), "mouth", 0.05, tint=0.06, cut=True)
    c.ball((-0.27, -0.14, -0.15), (0.10, 0.12, 0.15), "skin", 0.06, (0, 12, 0))
    c.done("matte", depth=0.8)


@art("nose")
def nose():
    """Bridge, tip, wings and the two nostrils, seen a little from the side."""
    c = Clay(0.8, 1.0, 1.2)
    c.chain([(0, 0.22, 0.98, 0.13), (0, 0.10, 0.72, 0.14), (0, -0.04, 0.42, 0.17), (0, -0.20, 0.08, 0.185), (0, -0.36, -0.20, 0.205)], "skin", 0.24)
    c.ball((0, -0.43, -0.32), (0.215, 0.20, 0.195), "skin", 0.16)
    c.chain([(0, -0.44, -0.44, 0.080), (0, -0.18, -0.54, 0.090), (0, 0.16, -0.60, 0.12)], "skin", 0.10)
    for s in (-1, 1):
        c.chain([(s * 0.13, 0.30, 0.98, 0.14), (s * 0.13, 0.22, 0.66, 0.16), (s * 0.20, 0.16, 0.24, 0.20), (s * 0.28, 0.12, -0.14, 0.21), (s * 0.30, 0.16, -0.40, 0.20)], "skin", 0.26)
        c.chain([(s * 0.12, -0.36, -0.38, 0.085), (s * 0.25, -0.26, -0.36, 0.120), (s * 0.345, -0.06, -0.38, 0.130), (s * 0.345, 0.14, -0.48, 0.105)], "skin", 0.08)
        c.ball((s * 0.165, -0.14, -0.55), (0.080, 0.19, 0.12), "mouth", 0.05, (0, s * 14, s * -20), tint=0.05, cut=True)
    c.take_behind(0.32)
    group([c.done("matte", depth=0.8)], rot=(-16, 0, 26))


@art("cell")
def cell():
    """A body cell cut open: its skin, the core with its kernel, two power plants."""
    c = Clay(1.15, 0.6, 1.15)
    k = [1 + 0.018 * np.sin(3 * a + 0.6) + 0.02 * np.sin(5 * a + 0.4) for a in np.linspace(0, 2 * np.pi, 24, endpoint=False)]
    rim = [(r * np.cos(a), r * np.sin(a)) for r, a in zip(k, np.linspace(0, 2 * np.pi, 24, endpoint=False))]
    c.plate(rim, 0.05, 0.60, "violet_soft", 0.27, 0.0)
    c.plate([(x * 0.80, z * 0.80) for x, z in rim], -0.26, 0.30, "violet_pale", 0.10, 0.08, tint=0.02, cut=True)
    c.ball((0.12, -0.12, 0.14), (0.42, 0.34, 0.42), "violet", 0.02, tint=0.01)
    c.ball((0.02, -0.42, 0.26), (0.14, 0.09, 0.14), "violet_soft", 0.02, tint=0.01)
    for x, z, a in ((-0.46, -0.24, 62), (0.22, -0.52, 10)):
        d = np.array([np.cos(np.radians(a)), np.sin(np.radians(a))]) * 0.13
        c.chain([(x - d[0], -0.14, z - d[1], 0.135), (x + d[0], -0.14, z + d[1], 0.135)], "gut", 0.01, tint=0.01)
        c.crease([[(x + d[0] * t - d[1] * 0.7, z + d[1] * t + d[0] * 0.7), (x + d[0] * t + d[1] * 0.2, z + d[1] * t - d[0] * 0.2)] for t in (-0.6, 0.6)], 0.06, 0.035, "small_gut", 0.9)
    c.done("moist", soften=1.0, depth=0.35)


@art("lymph")
def lymph():
    """An antibody, the tool of the immune system: a Y of two long and two short chains, a germ held in one tip."""
    c = Clay(1.2, 0.5, 1.2)
    for s in (-1, 1):
        c.chain([(s * 0.13 + 0.06, 0, -0.98, 0.135), (s * 0.13 + 0.06, 0, -0.38, 0.135), (s * 0.23 + 0.06, 0, -0.15, 0.135), (s * 0.66 + 0.06, 0, 0.32, 0.140)], "violet", 0.03, n=8, tint=0.012)
        c.chain([(s * 0.51 + 0.06, 0, -0.22, 0.125), (s * 0.86 + 0.06, 0, 0.16, 0.125)], "violet_soft", 0.012, straight=True, tint=0.012)
    c.ball((-0.66, -0.02, 0.68), (0.29, 0.28, 0.29), "bile", 0.02, tint=0.012)
    for a in range(-20, 240, 52):
        r = np.radians(a)
        c.chain([(-0.66 + 0.22 * np.cos(r), 0, 0.68 + 0.22 * np.sin(r), 0.070), (-0.66 + 0.38 * np.cos(r), 0, 0.68 + 0.38 * np.sin(r), 0.078)], "bile", 0.04, tint=0.012)
    c.done("moist", depth=0.35)


@art("thyroid")
def thyroid():
    """The gland that sets the pace of the body: two wings and a bridge, in front of the windpipe, below the voice box. Plate 1174."""
    c = Clay(0.95, 0.7, 1.2)
    c.chain([(0, 0.10, 0.60, 0.26), (0, 0.10, -1.15, 0.26)], "airway", 0.02)
    for z in (-0.90, -0.64, 0.10, 0.36):
        c.chain([(0.27 * np.sin(a), 0.10 - 0.27 * np.cos(a), z, 0.085) for a in np.radians(range(-110, 111, 20))], "cartilage", 0.03, tint=0.012)
    c.plate([(0, 0.76), (0.18, 0.92), (0.36, 0.88), (0.38, 0.66), (0.22, 0.50), (0, 0.46), (-0.22, 0.50), (-0.38, 0.66), (-0.36, 0.88), (-0.18, 0.92)], 0.0, 0.46, "cartilage", 0.15, 0.06, tint=0.012)
    for s in (-1, 1):
        c.chain([(s * 0.44, 0.0, 0.60, 0.12), (s * 0.50, -0.08, 0.36, 0.20), (s * 0.54, -0.14, 0.02, 0.265), (s * 0.48, -0.15, -0.30, 0.25), (s * 0.38, -0.12, -0.50, 0.17)], "gland", 0.03, tint=0.012)
    c.chain([(-0.42, -0.22, -0.20, 0.17), (0, -0.30, -0.24, 0.155), (0.42, -0.22, -0.20, 0.17)], "gland", 0.14, tint=0.02)
    c.take_below(-1.00)
    c.done(soften=1.0, depth=0.4)


@art("neuron")
def neuron():
    """A nerve cell: branching arms, core, the long cable in its wrapping with gaps, the ends that pass the signal on."""
    c = Clay(1.2, 0.5, 1.2)
    c.ball((-0.42, 0, 0.42), (0.33, 0.28, 0.33), "violet", 0.05)
    for a, b, t in (((-0.78, 0.60), (-1.00, 0.84), None), ((-0.42, 0.84), (-0.46, 1.08), None), ((-0.06, 0.66), (0.20, 0.86), None), ((-0.80, 0.26), (-1.06, 0.12), None)):
        c.chain([(-0.42, 0, 0.42, 0.20), (a[0], 0, a[1], 0.105), (b[0], 0, b[1], 0.080)], "violet", 0.12)
    way = curve([(-0.42, 0.42), (-0.16, 0.10), (0.10, -0.06), (0.30, -0.36), (0.60, -0.60)], 20)
    c.chain([(x, 0, z, 0.13 - 0.05 * min(1, i / 16)) for i, (x, z) in enumerate(way)], "violet", 0.10, straight=True)
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(way, axis=0), axis=1))]
    for a, b in ((0.50, 0.70), (0.98, 1.18)):
        c.chain([(np.interp(t, d, way[:, 0]), -0.01, np.interp(t, d, way[:, 1]), 0.155) for t in np.linspace(a, b, 5)], "nerve", 0.01, tint=0.01)
    for e in ((1.00, -0.52), (0.66, -1.00)):
        c.chain([(0.60, 0, -0.60, 0.075), (*e[:1], 0, e[1], 0.075)], "violet", 0.08)
        c.ball((e[0], 0, e[1]), 0.125, "violet", 0.05)
    c.ball((-0.42, -0.24, 0.42), (0.16, 0.11, 0.16), "violet_pale", 0.02, tint=0.015)
    c.done("moist", depth=0.35)


@art("eye")
def eye():
    """The eyeball: a brown iris under its clear window, the nerve behind. Who looked at a record is `seen`. Plate 869."""
    c = Clay(0.95, 1.35, 0.95)                                  # it looks along -y, and is turned at the end
    c.chain([(0, 0.55, 0, 0.24), (0, 0.90, -0.02, 0.19), (0.02, 1.15, -0.06, 0.19)], "gut", 0.12, tint=0.03)
    c.ball((0, 0, 0), 0.72, "sclera", 0.03, tint=0.02)
    c.ball((0, -0.36, 0), (0.41, 0.42, 0.41), "sclera", 0.05, tint=0.02)
    r = lambda x, z: np.hypot(x, z)
    for size, colour in ((0.385, "iris_dark"), (0.335, "iris"), (0.185, "pupil")):
        c.paint(lambda x, y, z, size=size: (y < 0) * np.clip((size - r(x, z)) / 0.02, 0, 1), colour)
    glint = kit_ball(0.085, (-0.15, -0.765, 0.15))
    group([c.done("moist", depth=0.2), glint], rot=(6, 0, 34))


def kit_ball(r, at):
    """The spark of light in an eye or on a tooth."""
    return ball(r, at, "white", (1, 0.35, 1), finish="glow")


@art("tongue")
def tongue():
    """An open mouth: bowed lips, the upper teeth, the tongue with its middle furrow. Plate 1014."""
    c = Clay(1.2, 0.6, 1.1)
    lip = [(-1.0, 0.28), (-0.62, 0.52), (-0.22, 0.68), (0, 0.60), (0.22, 0.68), (0.62, 0.52), (1.0, 0.28), (0.80, -0.20), (0.44, -0.50), (0, -0.60), (-0.44, -0.50), (-0.80, -0.20)]
    c.plate([(x * 0.90, z * 0.86) for x, z in lip], 0.22, 0.24, "mouth", 0.05, 0.0)
    ring = curve(lip, 8, True)
    thick = 0.145 + 0.045 * np.clip(-ring[:, 1] / 0.5, 0, 1) + 0.02 * np.cos(ring[:, 0] * 3) - 0.05 * np.clip((np.abs(ring[:, 0]) - 0.75) / 0.25, 0, 1)
    c.chain([(x, -0.02 - 0.10 * np.cos(x * 1.4), z, r) for (x, z), r in zip(np.vstack([ring, ring[:1]]), np.r_[thick, thick[0]])], "lip", 0.02, straight=True)
    for x, w, h in ((0.15, 0.150, 0.28), (0.43, 0.135, 0.26)):
        for s in (-1, 1):
            top = 0.50 - 0.42 * x * x
            c.plate([(s * (x - w), top), (s * (x + w), top), (s * (x + w), top - h * 0.7), (s * (x + w * 0.6), top - h), (s * (x - w * 0.6), top - h), (s * (x - w), top - h * 0.7)], 0.03 + 0.18 * x * x, 0.18, "tooth", 0.07, 0.02, tint=0.008)
    c.chain([(0, 0.10, -0.06, 0.34), (0, -0.10, -0.26, 0.37), (0, -0.24, -0.56, 0.35), (0, -0.27, -0.74, 0.27)], "tongue", 0.02, flat=(1.12, 0.62, 1), tint=0.012)
    c.crease([[(0, 0.10), (0, -0.30), (0, -0.70)]], 0.14, 0.045, "lip", 0.55)
    c.done("moist", depth=0.4)


@art("jaw")
def jaw():
    """A molar and its gum: a crown with rounded cusps, two roots that stand in the gum. Bone and pores would only be noise. Plates 1002, 1003."""
    c = Clay(1.15, 0.75, 1.15)
    c.plate([(-0.92, -0.16), (-0.62, -0.02), (-0.30, 0.02), (0.30, 0.02), (0.62, -0.02), (0.92, -0.16), (0.98, -0.52), (0.80, -0.92), (0, -0.98), (-0.80, -0.92), (-0.98, -0.52)], 0.20, 0.66, "gum", 0.30, 0.0)
    half = [(0, 0.78), (0.20, 0.90), (0.42, 0.92), (0.60, 0.76), (0.63, 0.46), (0.52, 0.12), (0.46, -0.16), (0.44, -0.46), (0.33, -0.76), (0.20, -0.76), (0.14, -0.48), (0, -0.24)]
    c.plate(half + [(-x, z) for x, z in half[-2:0:-1]], -0.16, 0.74, "tooth", 0.24, 0.02, tint=0.012)
    for s in (-1, 1):
        c.ball((s * 0.31, -0.20, 0.62), (0.29, 0.34, 0.27), "tooth", 0.14)
    c.paint(lambda x, y, z: 0.75 * np.clip((0.06 - z) / 0.22, 0, 1) * np.clip((-0.15 - y) / 0.05, 0, 1), "tendon")
    c.done("wet", soften=1.2, depth=0.35)


@art("larynx")
def larynx():
    """The voice box: its lid, the shield with the notch, the ring below, the windpipe. Plates 950, 951."""
    c = Clay(0.85, 0.7, 1.25)
    c.plate([(0, 1.10), (-0.19, 1.00), (-0.25, 0.80), (-0.20, 0.42), (0.20, 0.42), (0.25, 0.80), (0.19, 1.00)], 0.06, 0.24, "gum", 0.11, 0.0)
    c.chain([(0, 0.14, 0.42, 0.34), (0, 0.12, -0.45, 0.30), (0, 0.10, -1.3, 0.28)], "gum", 0.02)
    shield = [(0, 0.30), (0.10, 0.44), (0.26, 0.51), (0.50, 0.52), (0.60, 0.40), (0.58, 0.04), (0.46, -0.24), (0.22, -0.30), (0, -0.32)]
    c.plate(shield + [(-x, z) for x, z in shield[-2:0:-1]], -0.26, 0.26, "violet_pale", 0.12, 0.03, tint=0.012, lean=0.62)
    c.chain([(0, -0.36, 0.14, 0.09), (0, -0.33, -0.12, 0.07)], "violet_pale", 0.14, tint=0.012)
    for z, r, w in ((-0.52, 0.32, 0.120), (-0.80, 0.29, 0.095), (-1.03, 0.29, 0.095)):
        c.chain([(r * 1.05 * np.sin(a), 0.10 - r * np.cos(a), z, w) for a in np.radians(range(-120, 121, 15))], "violet_pale", 0.015, tint=0.012)
    c.take_below(-1.14)
    c.done("moist", soften=1.0, depth=0.4)


def _along(c, d, rings, start, end, k=0.012):
    """Coats of a vessel around the line through the middle in direction d: rings = [(outer radius, thickness, colour), ...], all cut straight."""
    s = c._box((-3, -3, -3), (3, 3, 3))
    g = c._at(s)
    along = sum(q * v for q, v in zip(g, d))
    off = np.sqrt(np.maximum(sum(q * q for q in g) - along**2, 0))
    for r, wall, colour in rings:
        pipe = np.maximum(np.abs(off - r + wall / 2) - wall / 2, np.maximum(along - end, start - along))
        c._add(s, (pipe - 0.012).astype(np.float32), colour, k, 0.008)


@art("artery")
def artery():
    """An artery cut across: a thick wall, and red cells in it, dented on both sides."""
    c = Clay(1.15, 1.2, 1.05)
    d = np.array([0.56, -0.74, 0.30]); d = d / np.linalg.norm(d)
    _along(c, d, ((0.60, 0.62, "gum"),), -1.05, 0.10)
    _along(c, d, ((0.60, 0.21, "gum"),), -0.4, 0.32)
    c.paint(lambda x, y, z: (np.sqrt(np.maximum(x * x + y * y + z * z - (x * d[0] + y * d[1] + z * d[2]) ** 2, 0)) < 0.385) * 1.0, "artery_dark")
    c.done("moist", soften=2.2, depth=0.35)
    across, up = np.array([0.80, 0.60, 0.0]), np.array([-0.18, 0.24, 0.95])
    for t, a, b, spin in ((0.34, -0.12, 0.10, (64, 12, 0)), (0.80, 0.12, -0.10, (56, 24, 0))):
        k = Clay(0.40, 0.40, 0.22, 0.014)
        k.ball((0, 0, 0), (0.27, 0.27, 0.110), "artery", 0.0)
        for z in (-1, 1):
            k.ball((0, 0, z * 0.175), (0.18, 0.18, 0.12), "heart", 0.06, cut=True)
        group([k.done("moist", depth=0.5)], tuple(d * t + across * a + up * b), spin)


@art("mannequin")
def mannequin():
    """The body as a teaching model with its front open: lungs, heart to their left, liver under their right ribs, stomach, bowels.
    Six organs, each large enough to be told apart at the size of a key."""
    c = Clay(0.95, 0.42, 1.2, 0.0115)
    half = [(0.0, 0.42), (0.15, 0.41), (0.36, 0.34), (0.50, 0.24), (0.49, 0.02), (0.455, -0.18), (0.41, -0.46), (0.405, -0.62), (0.44, -0.80), (0.47, -0.98), (0.47, -1.25)]
    c.plate([(-x, z) for x, z in half[:0:-1]] + half, 0.02, 0.48, "figure", 0.20, 0.0)
    c.chain([(0, 0.06, 0.32, 0.18), (0, 0.04, 0.48, 0.145), (0, 0.02, 0.64, 0.14)], "figure", 0.10)
    c.ball((0, -0.02, 0.86), (0.215, 0.235, 0.255), "figure", 0.05)
    c.ball((0, -0.08, 0.72), (0.150, 0.150, 0.150), "figure", 0.09)
    for s in (-1, 1):
        c.chain([(0, 0.08, 0.42, 0.13), (s * 0.26, 0.08, 0.33, 0.14), (s * 0.48, 0.05, 0.22, 0.14)], "figure", 0.10)
        c.chain([(s * 0.56, 0.04, 0.15, 0.150), (s * 0.63, 0.05, -0.10, 0.130), (s * 0.675, 0.05, -0.38, 0.112), (s * 0.71, 0.03, -0.60, 0.108), (s * 0.745, -0.01, -0.92, 0.086), (s * 0.76, -0.03, -1.25, 0.082)], "figure", 0.03)
    c.take_below(-1.08)
    hole = [(0.0, 0.33), (0.14, 0.32), (0.285, 0.22), (0.355, 0.02), (0.370, -0.20), (0.345, -0.44), (0.340, -0.66), (0.305, -0.86), (0.17, -0.975), (0.0, -0.995)]
    c.plate([(-x, z) for x, z in hole[-2:0:-1]] + hole, -0.20, 0.40, "violet_pale", 0.05, 0.03, tint=0.006, cut=True)
    c.chain([(0, -0.13, 0.32, 0.050), (0, -0.13, 0.06, 0.050)], "airway", 0.01, tint=0.006)
    lobe = [(0.065, 0.24), (0.165, 0.25), (0.265, 0.13), (0.325, -0.06), (0.335, -0.25), (0.20, -0.23), (0.055, -0.25), (0.045, -0.05)]
    for s in (-1, 1):
        c.plate([(s * x, z) for x, z in lobe], -0.12, 0.19, "lung", 0.08, 0.0, tint=0.006)
    c.chain([(-0.005, -0.21, -0.060, 0.092), (0.045, -0.215, -0.120, 0.100), (0.105, -0.22, -0.185, 0.062)], "heart", 0.03, tint=0.006)
    c.chain([(0.13, -0.16, -0.335, 0.070), (0.225, -0.17, -0.355, 0.090), (0.205, -0.17, -0.455, 0.088), (0.075, -0.17, -0.520, 0.062)], "stomach", 0.02, tint=0.006)
    c.plate([(-0.330, -0.31), (-0.20, -0.285), (-0.02, -0.295), (0.13, -0.33), (0.05, -0.40), (-0.08, -0.47), (-0.22, -0.535), (-0.310, -0.52), (-0.340, -0.42)], -0.17, 0.21, "liver", 0.085, 0.01, tint=0.006)
    c.chain([(0.11, -0.15, -0.745, 0.062), (-0.11, -0.15, -0.745, 0.062), (-0.11, -0.15, -0.865, 0.062), (0.08, -0.15, -0.870, 0.062)], "small_gut", 0.008, tint=0.006)
    c.chain([(-0.235, -0.15, -0.865, 0.066), (-0.250, -0.16, -0.740, 0.068), (-0.225, -0.18, -0.630, 0.066), (0.0, -0.19, -0.625, 0.062), (0.235, -0.17, -0.615, 0.066), (0.250, -0.16, -0.745, 0.066), (0.205, -0.15, -0.880, 0.062)], "gut", 0.015, tint=0.006)
    c.done("moist", soften=0.8, depth=0.35)


@art("xray")
def xray():
    """A chest picture on its film: collar bones, five ribs on each side, the spine, the shadow of the heart to their left."""
    tile(1.80, 2.0, colour="white", r=0.26)
    c = Clay(0.90, 0.42, 1.0)
    c.plate(round2d(1.50, 1.70, 0.18), -0.16, 0.12, "ink", 0.04, 0.0, smooth=False)
    inside = lambda x, z, cx, cz, rx, rz: np.clip((1 - ((x - cx) / rx) ** 2 - ((z - cz) / rz) ** 2) / 0.30, 0, 1)
    c.paint(lambda x, y, z: (y < -0.18) * 0.55 * np.maximum(inside(x, z, 0.16, -0.24, 0.25, 0.27), inside(x, z, 0.06, 0.02, 0.14, 0.30)), "violet_deep")
    for i in range(5):
        z, w = 0.46 - i * 0.235, (0.40, 0.52, 0.58, 0.60, 0.58)[i]
        for s in (-1, 1):
            c.chain([(s * 0.08, -0.21, z + 0.06, 0.044), (s * w * 0.62, -0.215, z + 0.07, 0.048), (s * w, -0.21, z - 0.05, 0.048), (s * w * 0.90, -0.21, z - 0.15, 0.044)], "violet_pale", 0.015, tint=0.01)
    for i in range(6):
        c.chain([(-0.055, -0.215, 0.64 - i * 0.255, 0.092), (0.055, -0.215, 0.64 - i * 0.255, 0.092)], "white", 0.015, straight=True, tint=0.01)
    for s in (-1, 1):
        c.chain([(s * 0.12, -0.22, 0.60, 0.052), (s * 0.34, -0.22, 0.66, 0.048), (s * 0.60, -0.22, 0.70, 0.052)], "white", 0.02, tint=0.01)
    c.done("matte", depth=0.3)


@art("mind")
def mind():
    """Mood and thoughts: a head from the side with the brain where it lies. The brain alone stands for the nerves."""
    c = Clay(1.0, 0.6, 1.2)
    face = [(-0.10, 1.04), (-0.46, 0.94), (-0.66, 0.66), (-0.70, 0.36), (-0.70, 0.20), (-0.80, -0.02), (-0.86, -0.14), (-0.74, -0.22), (-0.76, -0.32), (-0.70, -0.38), (-0.74, -0.48), (-0.66, -0.66), (-0.44, -0.72), (-0.22, -0.70), (-0.16, -0.86), (-0.20, -1.10), (0.56, -1.10), (0.50, -0.80), (0.56, -0.40), (0.76, 0.02), (0.80, 0.44), (0.62, 0.82), (0.28, 1.02)]
    c.plate(face, 0.0, 0.56, "figure", 0.20, 0.0)
    small = lambda q: [(x * 0.60 + 0.06, (z - 0.24) * 0.66 + 0.46) for x, z in _plate_726(q)]
    k = Clay(0.8, 0.6, 1.0, 0.0125)
    k.plate(small(OUTLINE), -0.25, 0.36, "brain", 0.17, 0.0, tint=0.012)
    k.crease([small(f) for f in FOLDS], 0.09, 0.040, through=True)
    k.crease([small(f) for f in FOLDS], 0.050, 0.035, "brain_dark", 0.85, through=True)
    c.done("matte", depth=0.4)
    k.done("moist", depth=0.4)


@art("skin")
def skin():
    """A block of skin: the thin upper layer, the thick one below, fat, a hair in its root."""
    c = Clay(1.1, 0.8, 1.2)
    wave = lambda x, z0, a: z0 + a * np.sin(x * 5.2)
    c.plate(round2d(1.70, 1.56, 0.26, 0, -0.24), 0.0, 1.0, "gum", 0.20, 0.0, smooth=False)
    c.paint(lambda x, y, z: np.clip((z - wave(x, 0.20, 0.05)) / 0.02, 0, 1), "skin")
    c.paint(lambda x, y, z: np.clip((wave(x + 0.5, -0.52, 0.07) - z) / 0.02, 0, 1), "fat")
    c.chain([(0.24, -0.48, -0.24, 0.16), (0.20, -0.48, -0.06, 0.13), (0.10, -0.46, 0.36, 0.105)], "skin", 0.04, tint=0.012)
    c.chain([(0.24, -0.58, -0.22, 0.080), (0.12, -0.58, 0.28, 0.072), (0.0, -0.46, 0.64, 0.070), (-0.10, -0.38, 1.06, 0.060)], "ink", 0.01, tint=0.01)
    group([c.done("moist", soften=1.0, depth=0.35)], rot=(16, 0, -16))


@art("ribbon")
def ribbon():
    """Cancer care: the lavender ribbon stands for every kind of cancer."""
    c = Clay(0.95, 0.5, 1.2, 0.0145)
    f = (1, 0.34, 1)
    c.chain([(0.58, 0.10, -1.02, 0.19), (0.24, 0.08, -0.34, 0.19), (-0.20, 0.06, 0.32, 0.185), (-0.37, 0.03, 0.72, 0.175), (-0.26, 0.01, 0.92, 0.165), (0.0, -0.01, 1.02, 0.155)], "violet_soft", 0.0, flat=f)
    c.chain([(-0.58, -0.12, -1.02, 0.19), (-0.24, -0.11, -0.34, 0.19), (0.20, -0.08, 0.32, 0.185), (0.37, -0.04, 0.72, 0.175), (0.26, -0.02, 0.92, 0.165), (0.0, -0.01, 1.02, 0.155)], "violet_soft", 0.0, flat=f)
    c.done("matte", depth=0.9)
