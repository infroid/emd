"""Pictures of the set that were redrawn after Aman's review of 29 Dec 2026, other than the organs (set_anatomy.py)."""
from kit import *
from kit import mat
from skimage.measure import find_contours
from sculpt import Clay
import numpy as np


@art("child")
def child():
    """A child: the head is a quarter of the height, arms and legs are short, the hair is a tuft."""
    c = Clay(0.85, 0.6, 1.25)
    c.ball((0, 0, 0.66), (0.37, 0.36, 0.37), "skin", 0.04)
    c.ball((0, -0.05, 0.54), (0.33, 0.30, 0.25), "skin", 0.10)
    for s in (-1, 1):
        c.ball((s * 0.37, 0.03, 0.60), (0.065, 0.06, 0.085), "skin", 0.03)
        c.chain([(s * 0.24, 0, 0.08, 0.135), (s * 0.42, -0.02, -0.06, 0.125), (s * 0.54, -0.04, -0.20, 0.115)], "violet", 0.05, tint=0.012)
        c.chain([(s * 0.54, -0.04, -0.20, 0.090), (s * 0.62, -0.06, -0.32, 0.085)], "skin", 0.01, tint=0.01)
        c.ball((s * 0.64, -0.07, -0.37), 0.105, "skin", 0.02, tint=0.01)
        c.chain([(s * 0.17, 0, -0.42, 0.185), (s * 0.19, 0, -0.74, 0.165)], "violet_pale", 0.03, tint=0.012)
        c.chain([(s * 0.19, 0, -0.80, 0.105), (s * 0.19, 0, -0.95, 0.10)], "skin", 0.01, tint=0.01)
        c.ball((s * 0.21, -0.09, -1.05), (0.155, 0.22, 0.115), "violet_deep", 0.02, tint=0.01)
    c.chain([(0, 0, 0.30, 0.13), (0, 0, 0.16, 0.14)], "skin", 0.04)
    c.plate([(-0.22, 0.20), (0.22, 0.20), (0.32, 0.02), (0.35, -0.36), (0.30, -0.52), (-0.30, -0.52), (-0.35, -0.36), (-0.32, 0.02)], 0, 0.50, "violet", 0.19, 0.05, tint=0.012)
    c.plate([(-0.26, -0.10), (0.26, -0.10), (0.34, -0.40), (0.30, -0.58), (-0.30, -0.58), (-0.34, -0.40)], 0, 0.56, "violet_pale", 0.18, 0.02, tint=0.012)
    for s in (-1, 1):
        c.chain([(s * 0.17, -0.27, -0.14, 0.05), (s * 0.19, -0.22, 0.14, 0.05), (s * 0.17, -0.06, 0.24, 0.05)], "violet_pale", 0.02, tint=0.01)
        c.ball((s * 0.17, -0.29, -0.13), (0.045, 0.03, 0.045), "violet_deep", 0.01, tint=0.01)
    c.ball((0, 0.09, 0.76), (0.385, 0.36, 0.345), "ink", 0.02, tint=0.012)
    c.chain([(-0.24, -0.20, 0.88, 0.12), (0.02, -0.25, 0.94, 0.12), (0.24, -0.18, 0.86, 0.11)], "ink", 0.05, tint=0.012)
    c.chain([(0.02, -0.02, 1.06, 0.10), (0.10, -0.04, 1.17, 0.07), (0.20, -0.05, 1.17, 0.04)], "ink", 0.05, tint=0.012)
    c.done("matte", depth=0.6)


def _receiver(R=1.02, half=50, t=0.185, w=0.46, h=0.66, corner=0.15, lean=14, k=0.16):
    """Outline of a telephone receiver, back up: one even bow and two square feet that flow into it."""
    x, z = np.meshgrid(np.linspace(-1.5, 1.5, 601), np.linspace(-1.2, 1.2, 481), indexing="ij")
    along, off = np.degrees(np.arctan2(x, z + R)), np.abs(np.hypot(x, z + R) - R)
    d = np.maximum(off - t, (np.abs(along) - half) * 0.02)
    e = math.radians(half - 4)
    for s in (-1, 1):
        dx, dz, g = x - s * R * math.sin(e), z - R * math.cos(e) + R, math.radians(s * lean)
        u, v = dx * math.cos(g) - dz * math.sin(g), dx * math.sin(g) + dz * math.cos(g) + h / 2 - t * 0.9
        qx, qz = np.abs(u) - w / 2 + corner, np.abs(v) - h / 2 + corner
        foot = np.hypot(np.maximum(qx, 0), np.maximum(qz, 0)) + np.minimum(np.maximum(qx, qz), 0) - corner
        blend = np.maximum(k - np.abs(d - foot), 0) / k
        d = np.minimum(d, foot) - blend * blend * k / 4
    edge = max(find_contours(d, 0.0), key=len)
    return [(-1.5 + p * 3 / 600, -1.2 + q * 2.4 / 480) for p, q in edge[::3]]


@art("phone")
def phone():
    """A call: the receiver that everyone knows, two colours, no small parts, and two waves of the ring."""
    def handset():
        c = Clay(1.35, 0.5, 1.0, 0.014)
        c.plate(_receiver(), 0, 0.56, "violet", 0.21, 0.0, smooth=False)
        body = c.done("matte", soften=0.5, depth=0.0)
        body.data.materials[0] = mat("violet", "clay")
    turn(225, handset, (-0.10, 0, -0.10))
    for r in (0.30, 0.62):
        tube([(0.22 + r * math.cos(math.radians(a)), 0, 0.22 + r * math.sin(math.radians(a))) for a in range(4, 87, 14)], 0.09, "violet_soft")


@art("heartmonitor")
def heartmonitor():
    """The line is a real heartbeat: a small hill, the sharp peak between two dips, a rounder hill."""
    tile(1.9, 1.5, colour="white", r=0.34)
    tile(1.56, 1.0, (0, -0.16, 0.12), "ink", 0.20, 0.10, 0.04)
    beat = [(-0.68, 0.02), (-0.52, 0.02), (-0.44, 0.10), (-0.36, 0.02), (-0.27, 0.02), (-0.22, -0.05), (-0.12, 0.46), (-0.02, -0.20), (0.05, 0.02), (0.18, 0.02), (0.31, 0.17), (0.44, 0.02), (0.68, 0.02)]
    for a, b in zip(beat, beat[1:]):
        rod(a, b, 0.045, "violet_soft", -0.24)
    disc(0.075, (0.60, -0.18, -0.55), "violet", 0.12, 0.04)
    rod((-0.60, -0.55), (-0.20, -0.55), 0.06, y=-0.16)
