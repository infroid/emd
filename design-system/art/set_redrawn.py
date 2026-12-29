"""Pictures of the set that were redrawn after Aman's review of 29 Dec 2026, other than the organs (set_anatomy.py)."""
from kit import *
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


@art("phone")
def phone():
    """A call: a receiver as everyone knows it, ear and mouth piece turned to us, and the ring of the bell."""
    def handset():
        c = Clay(1.15, 0.6, 0.75)
        c.chain([(-0.80, 0.04, 0.02, 0.20), (-0.44, 0.04, 0.24, 0.185), (0, 0.04, 0.32, 0.175), (0.44, 0.04, 0.24, 0.185), (0.80, 0.04, 0.02, 0.20)], "violet", 0.05, flat=(1, 1.25, 1))
        for s in (-1, 1):
            c.chain([(s * 0.72, 0.02, 0.06, 0.25), (s * 0.66, -0.02, -0.16, 0.27)], "violet", 0.12, flat=(1.12, 1.15, 0.9))
            c.ball((s * 0.64, -0.04, -0.34), (0.30, 0.31, 0.10), "violet_deep", 0.03, (0, s * 14, 0), tint=0.015)
        c.done("matte", depth=0.7)
    turn(225, handset, (-0.16, 0, -0.16))
    for r in (0.30, 0.60):
        tube([(0.20 + r * math.cos(math.radians(a)), 0, 0.20 + r * math.sin(math.radians(a))) for a in range(2, 89, 14)], 0.085, "violet_soft")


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
