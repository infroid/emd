"""The line icons: our own family, for actions and for small signs next to a word.  python line.py OUT_DIR

Writes emd-icons.woff2 (web), emd-icons.ttf (Flutter), icons.css and icons.json (name -> [line, fill] code points).
Needs `pip install fonttools brotli skia-pathops`. Dev tool only, the app ships what it writes.

The rules, so that a new icon looks like it was always there:
- A 24 x 24 sheet, drawn from 2.5 to 21.5. One line, 1.8 thick, round ends, no corner sharper than a radius of 2.
- Two layers. The line is ink. The fill is the body of the thing, shown at 14 %, like a shallow dent in the sheet, and
  stronger when the icon is chosen. A sign without a body (an arrow, a cross) has no fill.
- One drawing, one meaning. Where a screen may ask for it by another name, that name is listed next to it, not drawn again.
- The same shape as the object in assets/obj where both exist: the bell is the bell.
"""
from __future__ import annotations

import json
import logging
import math
import sys
from pathlib import Path

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

log = logging.getLogger("line")
WIDTH = 1.8
UPM, UP, DOWN = 1000, 850, 150
SCALE = 1.12 * UPM / 24   # the sheet is a little larger than the letter, so the drawing fills it


# ---------------------------------------------------------------- shapes
def rect(x: float, y: float, w: float, h: float, r: float) -> str:
    return f"M{x + r} {y}h{w - 2 * r}a{r} {r} 0 0 1 {r} {r}v{h - 2 * r}a{r} {r} 0 0 1 {-r} {r}h{2 * r - w}a{r} {r} 0 0 1 {-r} {-r}v{2 * r - h}a{r} {r} 0 0 1 {r} {-r}z"


def circle(x: float, y: float, r: float) -> str:
    return f"M{x - r} {y}a{r} {r} 0 1 1 {2 * r} 0a{r} {r} 0 1 1 {-2 * r} 0z"


ROUND = circle(12, 12, 9)
BUBBLE = "M7 4h10a4 4 0 0 1 4 4v5a4 4 0 0 1-4 4h-5.600l-3.7 3.200a.7.7 0 0 1-1.2-.5V17A4 4 0 0 1 3 13V8a4 4 0 0 1 4-4z"
FILE = "M7.5 2.800h5.700a2 2 0 0 1 1.4.6l4.3 4.300a2 2 0 0 1 .6 1.400v9.100a3 3 0 0 1-3 3h-9a3 3 0 0 1-3-3V5.800a3 3 0 0 1 3-3z"
FOLD = "M13.6 3v3.500a2 2 0 0 0 2 2h3.7"
BOARD = "M8.3 4.600H8a3 3 0 0 0-3 3v10.600a3 3 0 0 0 3 3h8a3 3 0 0 0 3-3V7.600a3 3 0 0 0-3-3h-.3"
BOARD_FILL = rect(5, 4.6, 14, 16.6, 3)
CLIP = rect(8.3, 2.7, 7.4, 3.8, 1.6)
SHIELD = "M11.3 2.900a2 2 0 0 1 1.4 0l5.9 2.200a2 2 0 0 1 1.3 1.900v4.300c0 4.5-2.7 7.9-7.2 9.900a1.7 1.7 0 0 1-1.4 0c-4.5-2-7.2-5.4-7.2-9.900V7a2 2 0 0 1 1.3-1.900z"
CAL = rect(3.5, 4.7, 17, 16.3, 4)
CAL_LINE = "M3.8 9.800h16.400M8.2 2.800v3.600M15.8 2.800v3.6"
HEART = "M12 20.300c-.4 0-.7-.1-1-.3C6 16.5 3 13.4 3 9.400a4.9 4.9 0 0 1 9-2.7 4.9 4.9 0 0 1 9 2.700c0 4-3 7.1-8 10.6-.3.2-.6.3-1 .300z"
HOUSE = "M4 11.300a3 3 0 0 1 1-2.200l5-4.500a3 3 0 0 1 4 0l5 4.500a3 3 0 0 1 1 2.200V17.500a3.3 3.3 0 0 1-3.3 3.300H7.300A3.3 3.3 0 0 1 4 17.500z"
FOLDER = "M3 7.300a3 3 0 0 1 3-3h2.700a3 3 0 0 1 2.3 1.100l.6.7a2 2 0 0 0 1.5.7H18a3 3 0 0 1 3 3v7.200a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3z"
HEAD, SHOULDERS = circle(12, 7.5, 4.1), "M4.2 20.800c.3-4 3.5-6.3 7.8-6.300s7.5 2.3 7.8 6.3"
BELL = "M12 3a6.1 6.1 0 0 1 6.1 6.100c0 3 .6 4.7 1.8 6.300a1.3 1.3 0 0 1-1 2.100H5.100a1.3 1.3 0 0 1-1-2.100c1.2-1.6 1.8-3.3 1.8-6.300A6.1 6.1 0 0 1 12 3z"
CLAPPER = "M9.6 20.400a2.7 2.7 0 0 0 4.8 0"
CALL = "M7 3.300h1.700a2 2 0 0 1 1.9 1.400l.8 2.400a2 2 0 0 1-.5 2l-1.1 1.200a12.6 12.6 0 0 0 3.9 3.900l1.2-1.100a2 2 0 0 1 2-.5l2.4.8a2 2 0 0 1 1.4 1.900V17a3.3 3.3 0 0 1-3.6 3.300C10.3 19.6 4.4 13.7 3.7 6.900A3.3 3.3 0 0 1 7 3.300z"
CLOUD = "M7 19.200a4.5 4.5 0 0 1-.8-8.9 6.1 6.1 0 0 1 11.7 1 4 4 0 0 1-.4 7.900z"
EYE = "M2.9 13a2 2 0 0 1 0-2C5 7.6 8.3 5.6 12 5.600s7 2 9.1 5.400a2 2 0 0 1 0 2c-2.1 3.4-5.4 5.4-9.1 5.400S5 16.4 2.9 13z"
LOCK, SHACKLE = rect(4.5, 10.2, 15, 10.8, 3.5), "M7.9 10.200V7.100a4.1 4.1 0 0 1 8.2 0v3.1"
DROP = "M12 2.900c.4 0 .8.2 1.1.5 3.7 4 6 7 6 10.400a7.1 7.1 0 0 1-14.2 0c0-3.4 2.3-6.4 6-10.4.3-.3.7-.5 1.1-.5z"
MOON = "M20.3 14.600A8.9 8.9 0 0 1 9.4 3.700a.6.6 0 0 0-.8-.7 9.3 9.3 0 1 0 12.4 12.4.6.6 0 0 0-.7-.8z"
MIC, MIC_ARM = rect(8.6, 2.7, 6.8, 11.6, 3.4), "M5.2 11.500a6.8 6.8 0 0 0 13.6 0M12 18.300v3"
CAM = "M3 9.800a3 3 0 0 1 3-3h1.200a1.5 1.5 0 0 0 1.3-.7l.6-1a2 2 0 0 1 1.7-1h2.400a2 2 0 0 1 1.7 1l.6 1a1.5 1.5 0 0 0 1.3.7H18a3 3 0 0 1 3 3v7.200a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3z"
FILM, LENS = rect(2.7, 5.7, 12.8, 12.6, 3.5), "M15.5 10.500l3.7-2.500a1.2 1.2 0 0 1 1.9 1v6a1.2 1.2 0 0 1-1.9 1l-3.7-2.5"
STAR = "M12 3.100a1.2 1.2 0 0 1 1.1.7l2 4.2 4.6.7a1.2 1.2 0 0 1 .7 2.100l-3.4 3.2.9 4.600a1.2 1.2 0 0 1-1.8 1.300L12 17.700l-4.1 2.200a1.2 1.2 0 0 1-1.8-1.300l.9-4.6-3.4-3.200a1.2 1.2 0 0 1 .7-2.100L8.9 8l2-4.200a1.2 1.2 0 0 1 1.1-.7z"
MARK = "M7.5 3h9a2.5 2.5 0 0 1 2.5 2.500v14.300a.8.8 0 0 1-1.3.6L12 16.200l-5.7 4.200a.8.8 0 0 1-1.3-.6V5.500A2.5 2.5 0 0 1 7.5 3z"
BAG = "M6.7 7.800h10.600a2.5 2.5 0 0 1 2.5 2.300l.7 7.800a3 3 0 0 1-3 3.200h-11a3 3 0 0 1-3-3.200l.7-7.800a2.5 2.5 0 0 1 2.5-2.300z"
HANDLE = "M8.5 10.500V6.600a3.5 3.5 0 0 1 7 0v3.9"
BOX = rect(3.5, 3.5, 17, 17, 4)
CARD = rect(2.7, 5, 18.6, 14, 3.5)
PIN = "M12 2.800a7.4 7.4 0 0 1 7.4 7.400c0 4-2.7 7.3-6 10.500a2 2 0 0 1-2.8 0c-3.3-3.2-6-6.5-6-10.500A7.4 7.4 0 0 1 12 2.800z"
BIN = "M6 7.200l.7 11.300A2.7 2.7 0 0 0 9.4 21h5.200a2.7 2.7 0 0 0 2.7-2.500L18 7.200z"
TRIANGLE = "M10 4.300a2.3 2.3 0 0 1 4 0l7 12.200a2.3 2.3 0 0 1-2 3.500H5a2.3 2.3 0 0 1-2-3.500z"
SUN_RAYS = "M12 2.600v1.600M12 19.800v1.600M2.6 12h1.600M19.8 12h1.600M5.4 5.400l1.1 1.100M17.5 17.500l1.1 1.100M5.4 18.600l1.1-1.100M17.5 6.500l1.1-1.1"
LOW_SUN = "M7.4 16.500a4.6 4.6 0 0 1 9.2 0"
SHOP_SIGN = "M5.3 3.500h13.400l2 5a2.9 2.9 0 0 1-5.8.6 2.9 2.9 0 0 1-5.8 0 2.9 2.9 0 0 1-5.8-.6z"
TICK_IN, CROSS_IN = "M8.3 12.400l2.6 2.6 4.9-5.4", "M9.2 9.200l5.6 5.600M14.8 9.200l-5.6 5.6"
PULSE = "h2.700l2-4.3 3 8 2-3.700h2.8"
SLASH = "M3.8 3.800l16.4 16.4"
CORNERS = "M3 8V6a3 3 0 0 1 3-3h2M16 3h2a3 3 0 0 1 3 3v2M21 16v2a3 3 0 0 1-3 3h-2M8 21H6a3 3 0 0 1-3-3v-2"
PILL = "M13.4 4.300a4.460 4.460 0 0 1 6.3 6.300l-9.1 9.100a4.460 4.460 0 0 1-6.3-6.300z"
BRAIN = "M12 5.400a2.9 2.9 0 0 0-5.5-.7 3 3 0 0 0-2.3 4.2 3.5 3.5 0 0 0-.2 5.7 3.3 3.3 0 0 0 3.3 4.500A2.7 2.7 0 0 0 12 18.500a2.7 2.7 0 0 0 4.7.6 3.3 3.3 0 0 0 3.3-4.5 3.5 3.5 0 0 0-.2-5.7 3 3 0 0 0-2.3-4.2 2.9 2.9 0 0 0-5.5.700z"
FACE_EYES = "M8.8 9.700v.6M15.2 9.700v.6"


TICK_SIDE, PLUS_SIDE, CROSS_SIDE = "M15.8 17.600l2 2 3.7-4.1", "M18.3 14.800v6M15.3 17.800h6", "M16.2 15.700l4.4 4.400M20.6 15.700l-4.4 4.4"

# name: (line, fill, other names for the same drawing). `/` in front of a line: the drawing is crossed out.
# `side:` in front: the drawing makes room for the sign after the bar.
ICONS: dict[str, tuple[str, str, str]] = {
    # moving about
    "chevron-left": ("M14.8 5.500L8.7 11.300a1 1 0 0 0 0 1.400l6.1 5.8", "", ""),
    "chevron-right": ("M9.2 5.500l6.1 5.800a1 1 0 0 1 0 1.400l-6.1 5.8", "", ""),
    "chevron-down": ("M5.5 9.200l5.8 6.100a1 1 0 0 0 1.4 0l5.8-6.1", "", ""),
    "chevron-up": ("M5.5 14.800l5.8-6.100a1 1 0 0 1 1.4 0l5.8 6.1", "", ""),
    "arrow-left": ("M20 12H4.500M10.5 5.700L4.2 12l6.3 6.3", "", ""),
    "arrow-right": ("M4 12h15.500M13.5 5.700l6.3 6.3-6.3 6.3", "", ""),
    "arrow-up": ("M12 20V4.500M5.7 10.500L12 4.200l6.3 6.3", "", ""),
    "arrow-down": ("M12 4v15.500M5.7 13.500l6.3 6.3 6.3-6.3", "", ""),
    "arrow-up-right": ("M6 18L17.5 6.500M8.7 6h9.300v9.3", "", ""),
    "arrow-down-right": ("M6 6l11.5 11.500M8.7 18h9.300V8.7", "", ""),
    "arrow-clockwise": ("M20 12a8 8 0 1 1-2.5-5.800L20 8.500M20 3.700v4.800h-4.8", "", ""),
    "arrow-counterclockwise": ("M4 12a8 8 0 1 0 2.5-5.800L4 8.500M4 3.700v4.800h4.8", "", ""),
    "arrow-repeat": ("M4 10.800a8.2 8.2 0 0 1 14.3-4.200L20 8.500M20 4v4.500h-4.500M20 13.200a8.2 8.2 0 0 1-14.3 4.200L4 15.500M4 20v-4.500h4.5", "", ""),
    "box-arrow-up-right": ("M10.5 5H7.500a3.5 3.5 0 0 0-3.5 3.500v8A3.5 3.5 0 0 0 7.5 20h8a3.5 3.5 0 0 0 3.5-3.500v-3M14 3.500h6.500V10M20 4l-8.5 8.5", rect(4, 5, 15, 15, 3.5), ""),
    "box-arrow-in-right": ("M10 7.500V7a3.5 3.5 0 0 1 3.5-3.500h3A3.5 3.5 0 0 1 20 7v10a3.5 3.5 0 0 1-3.5 3.500h-3A3.5 3.5 0 0 1 10 17v-.5M3.5 12h10.700M10.8 8.500l3.5 3.5-3.5 3.5", rect(10, 3.5, 10, 17, 3.5), ""),
    "box-arrow-right": ("M14 7.500V7a3.5 3.5 0 0 0-3.5-3.500h-3A3.5 3.5 0 0 0 4 7v10a3.5 3.5 0 0 0 3.5 3.500h3A3.5 3.5 0 0 0 14 17v-.5M9.5 12h10.700M16.8 8.500l3.5 3.5-3.5 3.5", rect(4, 3.5, 10, 17, 3.5), ""),
    "list": ("M4 6.500h16M4 12h16M4 17.500h16", "", ""),
    "grid": (rect(3.5, 3.5, 7, 7, 2.2) + rect(13.5, 3.5, 7, 7, 2.2) + rect(3.5, 13.5, 7, 7, 2.2) + rect(13.5, 13.5, 7, 7, 2.2), "=", ""),
    "three-dots": ("!" + circle(5, 12, .55) + circle(12, 12, .55) + circle(19, 12, .55), "", ""),
    "dot": ("!" + circle(12, 12, 1.2), "", ""),
    "search": (circle(10.5, 10.5, 7) + "M15.7 15.700l5 5", circle(10.5, 10.5, 7), ""),
    "sliders": ("M3.5 7.500h8.200M17.3 7.500h3.200M3.5 16.500h3.200M12.3 16.500h8.2" + circle(14.5, 7.5, 2.7) + circle(9.5, 16.5, 2.7), circle(14.5, 7.5, 2.7) + circle(9.5, 16.5, 2.7), "sliders2"),
    "sort-down": ("M4 6.500h9M4 12h6.500M4 17.500h4M17 5v14M13.5 15.500l3.5 3.7 3.5-3.7", "", ""),
    "sort-alpha-down": ("M3.8 10.500l2.9-7 2.9 7M4.8 8.300h3.800M4 13.500h5.200l-5.2 7h5.400M17 5v14M13.5 15.500l3.5 3.7 3.5-3.7", "", ""),
    "gear": (circle(12, 12, 3) + circle(12, 12, 6.7) + "M12 2.900v2.400M12 18.700v2.400M2.9 12h2.400M18.7 12h2.400M5.5 5.500l1.7 1.700M16.8 16.800l1.7 1.700M5.5 18.500l1.7-1.700M16.8 7.200l1.7-1.7", circle(12, 12, 6.7), ""),
    # doing
    "plus": ("M12 4.500v15M4.5 12h15", "", "plus-lg"),
    "dash": ("M4.5 12h15", "", ""),
    "x": ("M5.8 5.800l12.4 12.400M18.2 5.800L5.8 18.2", "", "x-lg"),
    "check": ("M4.5 12.700l4.6 4.600a.8.8 0 0 0 1.1 0L19.5 7", "", "check-lg check2"),
    "check2-all": ("M2.5 12.900l4.2 4.2 8.6-9.700M12 16.200l.9.9 8.6-9.7", "", ""),
    "check-circle": (ROUND + TICK_IN, ROUND, "check2-circle"),
    "x-circle": (ROUND + CROSS_IN, ROUND, ""),
    "dash-circle": (ROUND + "M8.2 12h7.6", ROUND, ""),
    "slash-circle": (ROUND + "M5.7 5.700l12.6 12.6", ROUND, ""),
    "pencil": ("M15.3 4.700a2.6 2.6 0 0 1 3.7 0l.3.300a2.6 2.6 0 0 1 0 3.700L9 19a3 3 0 0 1-1.5.8l-3 .7a.8.8 0 0 1-1-1l.7-3A3 3 0 0 1 5 15zM13.2 6.800l4 4", "M15.3 4.700a2.6 2.6 0 0 1 3.7 0l.3.300a2.6 2.6 0 0 1 0 3.700L9 19a3 3 0 0 1-1.5.8l-3 .7a.8.8 0 0 1-1-1l.7-3A3 3 0 0 1 5 15z", "pen"),
    "trash": (BIN + "M3.8 7.200h16.400M8.8 7V5.300A2.3 2.3 0 0 1 11.1 3h1.800a2.3 2.3 0 0 1 2.3 2.300V7M10.2 11.300v5.400M13.8 11.300v5.4", BIN, "trash3"),
    "send": ("M20.7 4.900l-5.3 15a1.3 1.3 0 0 1-2.4.1l-2.6-6.400L4 11a1.3 1.3 0 0 1 .1-2.400l15-5.300a1.3 1.3 0 0 1 1.6 1.600zM10.6 13.400l4.2-4.2", "M20.7 4.900l-5.3 15a1.3 1.3 0 0 1-2.4.1l-2.6-6.400L4 11a1.3 1.3 0 0 1 .1-2.400l15-5.300a1.3 1.3 0 0 1 1.6 1.600z", ""),
    "share": (circle(6, 12, 2.9) + circle(17.5, 5.7, 2.9) + circle(17.5, 18.3, 2.9) + "M8.6 10.600l6.3-3.500M8.6 13.400l6.3 3.5", circle(6, 12, 2.9) + circle(17.5, 5.7, 2.9) + circle(17.5, 18.3, 2.9), ""),
    "upload": ("M4 14.500v2.700A3.3 3.3 0 0 0 7.3 20.500h9.400a3.3 3.3 0 0 0 3.3-3.300v-2.700M12 15.500V4M7.2 8.500L12 3.700l4.8 4.8", "", ""),
    "download": ("M4 14.500v2.700A3.3 3.3 0 0 0 7.3 20.500h9.400a3.3 3.3 0 0 0 3.3-3.300v-2.700M12 3.500V15M7.2 10.500l4.8 4.8 4.8-4.8", "", ""),
    "printer": ("M7 8V5.500A2.5 2.5 0 0 1 9.5 3h5A2.5 2.5 0 0 1 17 5.500V8M7 17H6a3 3 0 0 1-3-3v-3a3 3 0 0 1 3-3h12a3 3 0 0 1 3 3v3a3 3 0 0 1-3 3h-1" + rect(7, 14, 10, 7, 2), rect(3, 8, 18, 9, 3), ""),
    "paperclip": ("M19.8 11.300l-7.7 7.700a5 5 0 0 1-7.1-7.100l8-8a3.350 3.350 0 0 1 4.7 4.700l-8 8a1.650 1.650 0 0 1-2.3-2.300l7.3-7.3", "", ""),
    "link": ("M10 13.800a4.3 4.3 0 0 0 6.1.3l3-3a4.3 4.3 0 0 0-6.1-6.100l-1.3 1.300M14 10.200a4.3 4.3 0 0 0-6.1-.3l-3 3a4.3 4.3 0 0 0 6.1 6.100l1.3-1.3", "", "link-45deg"),
    "bookmark": (MARK, "=", ""), "bookmark-fill": ("!" + MARK, "", ""),
    "star": (STAR, "=", ""), "star-fill": ("!" + STAR, "", ""),
    "tag": ("M11.5 3.500H6A2.5 2.5 0 0 0 3.5 6v5.500a3 3 0 0 0 .9 2.100l6.2 6.200a2.8 2.8 0 0 0 4 0l5.2-5.200a2.8 2.8 0 0 0 0-4l-6.2-6.200a3 3 0 0 0-2.1-.9zM8.1 8v.2", "M11.5 3.500H6A2.5 2.5 0 0 0 3.5 6v5.500a3 3 0 0 0 .9 2.100l6.2 6.200a2.8 2.8 0 0 0 4 0l5.2-5.200a2.8 2.8 0 0 0 0-4l-6.2-6.200a3 3 0 0 0-2.1-.9z", ""),
    "flag": ("M5 21V4.200M5 4.800c4.5-2.6 8.5 2.3 13.7.4a.8.8 0 0 1 1.1.8v7.400a1.2 1.2 0 0 1-.8 1.100c-5 1.7-9.4-3-14 -.2", "M5 4.800c4.5-2.6 8.5 2.3 13.7.4a.8.8 0 0 1 1.1.8v7.400a1.2 1.2 0 0 1-.8 1.100c-5 1.7-9.4-3-14 -.2z", ""),
    # telling
    "info-circle": (ROUND + "M12 11.300v5M12 7.700v.1", ROUND, "info"),
    "question-circle": (ROUND + "M9.5 9.500a2.5 2.5 0 1 1 3.7 2.200c-.8.5-1.2 1-1.2 1.900M12 16.600v.1", ROUND, "question-lg"),
    "exclamation-circle": (ROUND + "M12 7.500v5M12 16.300v.1", ROUND, "exclamation-lg"),
    "exclamation-triangle": (TRIANGLE + "M12 9v4M12 16.400v.1", TRIANGLE, ""),
    "exclamation-octagon": ("M8.9 3.200h6.200a2 2 0 0 1 1.4.6l3.7 3.700a2 2 0 0 1 .6 1.400v6.200a2 2 0 0 1-.6 1.400l-3.7 3.700a2 2 0 0 1-1.4.6H8.900a2 2 0 0 1-1.4-.6l-3.7-3.700a2 2 0 0 1-.6-1.400V8.900a2 2 0 0 1 .6-1.400l3.7-3.700a2 2 0 0 1 1.4-.6zM12 7.500v5M12 16.300v.1", "M8.9 3.200h6.200a2 2 0 0 1 1.4.6l3.7 3.700a2 2 0 0 1 .6 1.400v6.200a2 2 0 0 1-.6 1.400l-3.7 3.700a2 2 0 0 1-1.4.6H8.900a2 2 0 0 1-1.4-.6l-3.7-3.700a2 2 0 0 1-.6-1.400V8.900a2 2 0 0 1 .6-1.400l3.7-3.700a2 2 0 0 1 1.4-.6z", ""),
    "patch-check": ("@patch" + TICK_IN, "@patch", ""),
    "emoji-smile": (ROUND + FACE_EYES + "M8 14a4.6 4.6 0 0 0 8 0", ROUND, ""),
    "emoji-neutral": (ROUND + FACE_EYES + "M8.5 15.200h7", ROUND, ""),
    "emoji-frown": (ROUND + FACE_EYES + "M8 16.200a4.6 4.6 0 0 1 8 0", ROUND, ""),
    "stars": ("M10 4.500c.7 4.3 2.2 5.8 6.5 6.5-4.3.7-5.8 2.2-6.5 6.5-.7-4.3-2.2-5.8-6.5-6.5 4.3-.7 5.8-2.2 6.5-6.500zM18.5 3v3.600M16.7 4.800h3.600M18.8 16.500v3.600M17 18.300h3.6", "M10 4.500c.7 4.3 2.2 5.8 6.5 6.5-4.3.7-5.8 2.2-6.5 6.5-.7-4.3-2.2-5.8-6.5-6.5 4.3-.7 5.8-2.2 6.5-6.500z", "robot"),
    "wifi": ("M2.8 9.500a13.3 13.3 0 0 1 18.4 0M6 13a8.7 8.7 0 0 1 12 0M9.2 16.400a4 4 0 0 1 5.6 0M12 19.500v.1", "", ""),
    "wifi-off": ("/M2.8 9.500a13.3 13.3 0 0 1 18.4 0M6 13a8.7 8.7 0 0 1 12 0M9.2 16.400a4 4 0 0 1 5.6 0M12 19.500v.1", "", ""),
    "reception-4": ("M4 17v3M9.3 13v7M14.7 8.500V20M20 4v16", "", ""),
    "battery-full": (rect(2.5, 7, 16.5, 10, 3) + "M21.5 10.500v3M6 10.200v3.600M9.2 10.200v3.600M12.4 10.200v3.600M15.5 10.200v3.6", rect(2.5, 7, 16.5, 10, 3), ""),
    "lightning-charge": ("M13.7 2.900L5 13a.9.9 0 0 0 .7 1.500h5l-1 6.100a.6.6 0 0 0 1 .5L19.2 11a.9.9 0 0 0-.7-1.500h-5l1.2-6.100a.6.6 0 0 0-1-.500z", "=", "lightning"),
    "broadcast": (circle(12, 12, 2) + "M8 16a5.7 5.7 0 0 1 0-8M16 8a5.7 5.7 0 0 1 0 8M5 19a9.9 9.9 0 0 1 0-14M19 5a9.9 9.9 0 0 1 0 14", circle(12, 12, 2), "broadcast-pin"),
    "cloud-slash": ("/" + CLOUD, CLOUD, ""),
    "cloud-arrow-up": (CLOUD + "M12 16.500v-5.300M9.6 13.300l2.4-2.4 2.4 2.4", CLOUD, ""),
    # time
    "clock": (ROUND + "M12 7v5.200l3.2 2", ROUND, ""),
    "clock-history": ("M3.7 9.200A8.8 8.8 0 1 1 3.2 13.300M3.3 4.700v4.800h4.800M12 7.500v4.700l3 1.9", circle(12, 12, 8.8), ""),
    "alarm": (circle(12, 13, 7.7) + "M12 9v4.200l2.6 1.700M3 6.700L6.3 3.500M21 6.700l-3.3-3.200M6.5 18.700l-1.5 2M17.5 18.700l1.5 2", circle(12, 13, 7.7), ""),
    "hourglass-split": ("M6 3h12M6 21h12M7.5 3v3.500c0 2.7 4.5 3.7 4.5 5.500s-4.5 2.8-4.5 5.500V21M16.5 3v3.500c0 2.7-4.5 3.7-4.5 5.500s4.5 2.8 4.5 5.500V21", "M7.5 3v3.500c0 2.7 4.5 3.7 4.5 5.500s4.5-2.8 4.5-5.500V3zM7.5 21v-1.500c0-2 2.2-3 4.5-3s4.5 1 4.5 3V21z", ""),
    "calendar": (CAL + CAL_LINE, CAL, "calendar3 calendar4"),
    "calendar-check": (CAL + CAL_LINE + "M8.8 15.200l2.2 2.2 4.2-4.6", CAL, ""),
    "calendar-plus": (CAL + CAL_LINE + "M12 12.500v5.400M9.3 15.200h5.4", CAL, ""),
    "sun": (circle(12, 12, 4.4) + SUN_RAYS, circle(12, 12, 4.4), "brightness-high"),
    "sunrise": (LOW_SUN + "M3 16.500h18M7 20.500h10M12 9V3.300M9.5 5.700L12 3.200l2.5 2.500M4.2 9.700l1.3 1.200M19.8 9.700l-1.3 1.2", LOW_SUN + "z", ""),
    "sunset": (LOW_SUN + "M3 16.500h18M7 20.500h10M12 3.200V9M9.5 6.500L12 9l2.5-2.500M4.2 9.700l1.3 1.200M19.8 9.700l-1.3 1.2", LOW_SUN + "z", ""),
    "moon": (MOON, "=", ""), "moon-stars": (MOON + "M17 3.200v4.200M14.9 5.300h4.2", MOON, ""),
    # you and others
    "house": (HOUSE + "M9.3 20.500v-4a2.7 2.7 0 0 1 5.4 0v4", HOUSE, ""),
    "folder2": (FOLDER + "M3.3 10.800h17.4", FOLDER, "archive"),
    "person": (HEAD + SHOULDERS, HEAD + SHOULDERS + "z", ""),
    "people": (circle(9, 8, 3.7) + "M2.5 19.800c.2-3.5 2.9-5.5 6.5-5.500s6.3 2 6.5 5.500M15.5 4.600a3.7 3.7 0 0 1 0 6.800M18 14.800c2.1.8 3.4 2.5 3.5 5", circle(9, 8, 3.7) + "M2.5 19.800c.2-3.5 2.9-5.5 6.5-5.500s6.3 2 6.5 5.500z", ""),
    "person-check": ("side:" + circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6 1.5 0 2.9.3 4 .8|" + TICK_SIDE, circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6s7.2 2.2 7.5 6z", ""),
    "person-plus": ("side:" + circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6 1.5 0 2.9.3 4 .8|" + PLUS_SIDE, circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6s7.2 2.2 7.5 6z", ""),
    "person-x": ("side:" + circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6 1.5 0 2.9.3 4 .8|" + CROSS_SIDE, circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6s7.2 2.2 7.5 6z", ""),
    "person-heart": ("side:" + circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6 1 0 2 .1 2.9.4|M18 21c-1.9-1.4-3.2-2.5-3.2-4a1.7 1.7 0 0 1 3.2-.9 1.7 1.7 0 0 1 3.2.9c0 1.5-1.3 2.6-3.2 4z", circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6s7.2 2.2 7.5 6z", ""),
    "person-lock": ("side:" + circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6 1 0 1.9.1 2.7.4|" + rect(15, 17, 6.5, 4.5, 1.5) + "M16.6 17v-1a1.650 1.650 0 0 1 3.3 0v1", circle(10.5, 7.5, 4) + "M3 20.500c.3-3.8 3.4-6 7.5-6s7.2 2.2 7.5 6z", ""),
    "person-vcard": (CARD + circle(8.2, 10.3, 1.9) + "M5.2 15.700c.3-1.5 1.5-2.3 3-2.300s2.7.8 3 2.300M14.5 10h3.500M14.5 14h3.5", CARD, "person-badge card-text"),
    "person-arms-up": (circle(12, 5.2, 2.3) + "M4.8 5.500c1.2 3.2 3.3 4.7 7.2 4.700s6-1.5 7.2-4.700M9.3 10v11M14.7 10v11M9.3 15.700h5.4", circle(12, 5.2, 2.3) + "M9.3 10h5.400v7H9.300z", ""),
    "body": (circle(12, 4.9, 2.3) + "M5 10.200c2 .8 4.4 1.2 7 1.200s5-.4 7-1.200M12 11.400v4.300l-2.7 5.500M12 15.700l2.7 5.5", circle(12, 4.9, 2.3), ""),
    "person-walking": (circle(13, 4.7, 2.1) + "M12.5 9.500l-1.2 5.2 3.2 2.5 1 4M11.2 15l-1.3 3-2.9 3M7 12.500l1.6-2.8 3.9-.7 2.3 3 3 .8", circle(13, 4.7, 2.1), ""),
    # talking
    "telephone": (CALL, "=", ""),
    "telephone-x": ("M21 14.700v-1.200C21 10.4 17 8.5 12 8.500s-9 1.9-9 5v1.200a1.8 1.8 0 0 0 2.2 1.800l2.5-.6A1.8 1.8 0 0 0 9 14.200v-1.400a13 13 0 0 1 6 0v1.400a1.8 1.8 0 0 0 1.3 1.700l2.5.6a1.8 1.8 0 0 0 2.2-1.800z", "=", ""),
    "phone": (rect(6, 2.5, 12, 19, 3.3) + "M10.8 18.300h2.4", rect(6, 2.5, 12, 19, 3.3), ""),
    "envelope": (CARD + "M3.6 7.300l6.5 5.200a3 3 0 0 0 3.8 0l6.5-5.2", CARD, ""),
    "envelope-open": ("M3 10.500a3 3 0 0 1 1.3-2.500l6-4.200a3 3 0 0 1 3.4 0l6 4.200A3 3 0 0 1 21 10.500v7a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3zM3.5 10.500l6.7 4.400a3.3 3.3 0 0 0 3.6 0l6.7-4.4", "M3 10.500a3 3 0 0 1 1.3-2.500l6-4.200a3 3 0 0 1 3.4 0l6 4.200A3 3 0 0 1 21 10.500v7a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3z", ""),
    "chat": (BUBBLE, "=", ""),
    "chat-dots": (BUBBLE + "M8 10.500v.1M12 10.500v.1M16 10.500v.1", BUBBLE, "chat-left-dots"),
    "chat-text": (BUBBLE + "M7.8 8.800h8.400M7.8 12.300h5.2", BUBBLE, "chat-left-text chat-square-text"),
    "chat-heart": (BUBBLE + "M12 14c-2.3-1.6-3.6-2.7-3.6-4.300A1.850 1.850 0 0 1 12 8.900a1.850 1.850 0 0 1 3.6.8c0 1.6-1.3 2.7-3.6 4.300z", BUBBLE, ""),
    "bell": (BELL + CLAPPER, BELL, ""), "bell-slash": ("/" + BELL + CLAPPER, BELL, ""),
    "headset": ("M4 14.500V12a8 8 0 0 1 16 0v2.500M20 16.500v.7a3.3 3.3 0 0 1-3.3 3.300H13.5" + rect(3, 12.7, 4.3, 6, 2) + rect(16.7, 12.7, 4.3, 6, 2), rect(3, 12.7, 4.3, 6, 2) + rect(16.7, 12.7, 4.3, 6, 2), ""),
    "translate": ("M3.5 5.700h9.500M8.2 3.500v2.200M11 5.700c-.8 3.7-3.3 6.6-7 8.300M5.7 8.700c1.1 2.3 3 4.1 5.5 5.200M11.5 20.500l4.5-10.3 4.5 10.300M13.2 17h5.6", "", ""),
    "globe2": (ROUND + "M3.3 12h17.400M12 3c2.7 2.5 4 5.5 4 9s-1.3 6.5-4 9c-2.7-2.5-4-5.5-4-9s1.3-6.5 4-9z", ROUND, ""),
    "inbox": ("M3 13.500l2.2-7.200A3 3 0 0 1 8.1 4.200h7.800a3 3 0 0 1 2.9 2.100l2.2 7.200v3.300a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3zM3.3 13.500h4.200l1 1.700a1.5 1.5 0 0 0 1.3.8h4.400a1.5 1.5 0 0 0 1.3-.8l1-1.700h4.2", "M3 13.500l2.2-7.200A3 3 0 0 1 8.1 4.200h7.800a3 3 0 0 1 2.9 2.100l2.2 7.200v3.300a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3z", ""),
    "at": (circle(12, 12, 3.7) + "M15.7 8.300v5a2.650 2.650 0 0 0 5.3 0V12a9 9 0 1 0-3.7 7.3", circle(12, 12, 3.7), ""),
    # camera, sound
    "camera": (CAM + circle(12, 13.2, 3.6), CAM, ""),
    "camera-video": (FILM + LENS, FILM + LENS + "z", "video"),
    "camera-video-off": ("/" + FILM + LENS, FILM + LENS + "z", ""),
    "mic": (MIC + MIC_ARM, MIC, ""), "mic-mute": ("/" + MIC + MIC_ARM, MIC, ""),
    "volume-up": ("M3.5 10.700a1.5 1.5 0 0 1 1.5-1.500h2.200l3.9-3.400a1 1 0 0 1 1.7.8v10.800a1 1 0 0 1-1.7.8l-3.9-3.400H5a1.5 1.5 0 0 1-1.5-1.500zM15.7 9a4.2 4.2 0 0 1 0 6M18.3 6.500a7.7 7.7 0 0 1 0 11", "M3.5 10.700a1.5 1.5 0 0 1 1.5-1.500h2.200l3.9-3.400a1 1 0 0 1 1.7.8v10.800a1 1 0 0 1-1.7.8l-3.9-3.400H5a1.5 1.5 0 0 1-1.5-1.500z", ""),
    "volume-mute": ("M3.5 10.700a1.5 1.5 0 0 1 1.5-1.500h2.200l3.9-3.400a1 1 0 0 1 1.7.8v10.800a1 1 0 0 1-1.7.8l-3.9-3.400H5a1.5 1.5 0 0 1-1.5-1.500zM16 9.700l4.6 4.600M20.6 9.700L16 14.3", "M3.5 10.700a1.5 1.5 0 0 1 1.5-1.500h2.200l3.9-3.400a1 1 0 0 1 1.7.8v10.800a1 1 0 0 1-1.7.8l-3.9-3.400H5a1.5 1.5 0 0 1-1.5-1.500z", ""),
    "badge-cc": (CARD + "M10.8 10.400a2.3 2.3 0 1 0 0 3.200M17.5 10.400a2.3 2.3 0 1 0 0 3.2", CARD, ""),
    "image": (rect(3, 4, 18, 16, 4) + circle(8.5, 9.2, 1.6) + "M3.5 16.800l4-3.500a2 2 0 0 1 2.6 0l2.4 2.1 2.7-2.700a2 2 0 0 1 2.8 0l2.7 2.7", rect(3, 4, 18, 16, 4), "card-image"),
    "play": ("M7 5.300a1.7 1.7 0 0 1 2.6-1.400l9.7 6.700a1.7 1.7 0 0 1 0 2.800l-9.7 6.700A1.7 1.7 0 0 1 7 18.700z", "=", ""),
    "pause": (rect(5.5, 4, 4.5, 16, 1.8) + rect(14, 4, 4.5, 16, 1.8), "=", ""),
    "pause-circle": (ROUND + "M9.7 9v6M14.3 9v6", ROUND, ""),
    "stop": (rect(5, 5, 14, 14, 3.5), "=", ""),
    "record-circle": (ROUND + circle(12, 12, 3.3), ROUND, ""),
    "qr-code": (rect(3.5, 3.5, 6.8, 6.8, 2) + rect(13.7, 3.5, 6.8, 6.8, 2) + rect(3.5, 13.7, 6.8, 6.8, 2) + "M14 14.500h2.500v2.500M20.3 14.200v.1M20.2 17.500v3h-2.700M14 20.300v.1", rect(3.5, 3.5, 6.8, 6.8, 2) + rect(13.7, 3.5, 6.8, 6.8, 2) + rect(3.5, 13.7, 6.8, 6.8, 2), ""),
    "qr-code-scan": (CORNERS + rect(7.5, 7.5, 3.5, 3.5, .9) + "M14.5 7.800h1.700v1.700M7.8 14.500v1.700h1.700M13.5 13.500v.1M16.3 13.500v3h-2.8", rect(7.5, 7.5, 9, 9, 1), ""),
    # safe
    "lock": (LOCK + SHACKLE + "M12 14.400v2.3", LOCK, ""),
    "unlock": (LOCK + "M7.9 10.200V7.100a4.1 4.1 0 0 1 7.9-1.500M12 14.400v2.3", LOCK, ""),
    "key": (circle(8, 15.5, 4.5) + "M11.3 12.300L19.7 3.900M16.3 7.300l3 3M13.7 9.900l2 2", circle(8, 15.5, 4.5), ""),
    "eye": (EYE + circle(12, 12, 3), EYE, "seen"), "eye-slash": ("/" + EYE + circle(12, 12, 3), EYE, ""),
    "shield": (SHIELD, "=", ""), "shield-check": (SHIELD + "M8.5 11.700l2.5 2.5 4.6-5.1", SHIELD, "shield-fill-check"),
    "shield-plus": (SHIELD + "M12 8.300v6.800M8.6 11.700h6.8", SHIELD, "shield-fill-plus"),
    "shield-lock": (SHIELD + rect(8.7, 10.7, 6.6, 5, 1.5) + "M10.2 10.700V9.500a1.8 1.8 0 0 1 3.6 0v1.2", SHIELD, ""),
    "shield-slash": ("/" + SHIELD, SHIELD, ""),
    "fingerprint": ("M5 9.500A7.7 7.7 0 0 1 18.8 8.300M19.7 12c.1 2 0 3.8-.4 5.500M4.5 13.500c.1 1.1 0 2.1-.3 3.200M8.2 19.500c.7-2 1-4.3 1-7a2.8 2.8 0 0 1 5.6 0c0 3-.4 5.7-1.2 8.200M12 12.500c0 3-.4 5.5-1.2 8M17 16.500c-.1 1.5-.4 2.8-.7 4", "", ""),
    # papers
    "file-earmark": (FILE + FOLD, FILE, "file"),
    "file-earmark-text": (FILE + FOLD + "M8.5 12.700h7M8.5 16.500h4.5", FILE, "journal-text"),
    "file-earmark-medical": (FILE + FOLD + "M12 11.500v5.600M9.2 14.300h5.6", FILE, "file-medical journal-medical"),
    "file-earmark-lock": (FILE + FOLD + rect(8.7, 13.2, 6.6, 4.8, 1.5) + "M10.2 13.200V12a1.8 1.8 0 0 1 3.6 0v1.2", FILE, "file-earmark-lock2"),
    "file-earmark-person": (FILE + FOLD + circle(12, 12.3, 1.9) + "M8.7 17.800c.4-1.7 1.7-2.5 3.3-2.500s2.9.8 3.3 2.5", FILE, ""),
    "file-earmark-pdf": (FILE + FOLD + "M12 11.200v6M9.3 14.700l2.7 2.7 2.7-2.7", FILE, ""),
    "file-earmark-arrow-up": (FILE + FOLD + "M12 17.700v-6M9.3 14.200l2.7-2.7 2.7 2.7", FILE, ""),
    "file-earmark-x": (FILE + FOLD + "M9.7 12.200l4.6 4.600M14.3 12.200l-4.6 4.6", FILE, ""),
    "files": (rect(7.5, 3, 13, 14, 3) + "M16.5 17v1a3 3 0 0 1-3 3h-7a3 3 0 0 1-3-3v-8.500a3 3 0 0 1 3-3h1", rect(7.5, 3, 13, 14, 3), ""),
    "clipboard2-pulse": (BOARD + CLIP + "M7.8 13.700h1.900l1.5-3.2 2 5.7 1.3-2.500h1.7", BOARD_FILL, ""),
    "clipboard-check": (BOARD + CLIP + "M8.8 13.300l2.3 2.3 4.3-4.7", BOARD_FILL, ""),
    "receipt": ("M5 4.300a1 1 0 0 1 1.5-.9l1.7 1 1.9-1.200a1 1 0 0 1 1.1 0l1.8 1.2 1.8-1.200a1 1 0 0 1 1.1 0l.7.5 1-.5A1 1 0 0 1 19 4.300v15.400a1 1 0 0 1-1.5.9l-1.7-1-1.9 1.200a1 1 0 0 1-1.1 0L11 19.600l-1.8 1.200a1 1 0 0 1-1.1 0l-.7-.5-1 .5A1 1 0 0 1 5 19.700zM8.7 9h6.600M8.7 13h4", "M5 4.300a1 1 0 0 1 1.5-.9l1.7 1 1.9-1.200a1 1 0 0 1 1.1 0l1.8 1.2 1.8-1.200a1 1 0 0 1 1.1 0l.7.5 1-.5A1 1 0 0 1 19 4.300v15.400a1 1 0 0 1-1.5.9l-1.7-1-1.9 1.200a1 1 0 0 1-1.1 0L11 19.600l-1.8 1.200a1 1 0 0 1-1.1 0l-.7-.5-1 .5A1 1 0 0 1 5 19.700z", ""),
    "diagram-3": (circle(12, 5.5, 2.7) + circle(5.5, 18.3, 2.7) + circle(18.5, 18.3, 2.7) + "M12 8.200v3.600M5.5 15.600v-.8a3 3 0 0 1 3-3h7a3 3 0 0 1 3 3v.8", circle(12, 5.5, 2.7) + circle(5.5, 18.3, 2.7) + circle(18.5, 18.3, 2.7), ""),
    "bar-chart": (rect(3.5, 13, 4.3, 7.5, 1.5) + rect(9.850, 8.5, 4.3, 12, 1.5) + rect(16.2, 3.5, 4.3, 17, 1.5), "=", ""),
    "graph-up": ("M3.5 3.500v13.700a3.3 3.3 0 0 0 3.3 3.300H20.500M7.5 14.500l3.5-4 3 2.5 5.7-6.500M15.5 6h4.500v4.5", "", ""),
    "graph-down": ("M3.5 3.500v13.700a3.3 3.3 0 0 0 3.3 3.300H20.500M7.5 7l3.5 4 3-2.5 5.7 6M15.5 15h4.500v-4.5", "", ""),
    "speedometer2": ("M5.6 19.300a9.3 9.3 0 1 1 12.8 0zM12 14.300l3.7-4.600M6.5 12.700v.1M12 7v.1M17.7 12.700v.1", "M5.6 19.300a9.3 9.3 0 1 1 12.8 0z", ""),
    # health
    "heart": (HEART, "=", ""), "heart-fill": ("!" + HEART, "", ""),
    "heart-pulse": (HEART + "M3.5 12h4.300l1.7-3.2 2.6 6 1.6-2.800h2.8", HEART, ""),
    "activity": ("M2.8 12.500h4l3-8 4.5 15 2.8-7h4.1", "", ""),
    "capsule": (PILL + "M8.8 8.800l6.3 6.3", PILL, "capsule-pill pill"),
    "tablet": (ROUND + "M7.7 16.300l8.6-8.6", ROUND, ""),
    "droplet": (DROP, "=", ""), "droplet-half": (DROP + "M8 14a4 4 0 0 0 3.3 3.9", DROP, "water"),
    "thermometer": ("M9 5.500a3 3 0 0 1 6 0v8.200a4.8 4.8 0 1 1-6 0zM12 9v8.3", "M9 5.500a3 3 0 0 1 6 0v8.200a4.8 4.8 0 1 1-6 0z", "thermometer-half"),
    "stethoscope": ("M6.3 3.300H5.500A1.7 1.7 0 0 0 3.8 5v3.800a5.2 5.2 0 0 0 10.4 0V5a1.7 1.7 0 0 0-1.7-1.700h-.8M9 14v2.300a4.9 4.9 0 0 0 9.8 0v-2" + circle(18.8, 12, 2.3), circle(18.8, 12, 2.3), ""),
    "syringe": ("M17 3l4 4M19 5l-3 3M12.8 5l6.2 6.200M14.3 6.500l-8 8a2 2 0 0 0-.6 1.400v2.400h2.400a2 2 0 0 0 1.4-.6l8-8M5.7 18.300L3 21M11 9.800l2 2M8.3 12.500l2 2", "M14.3 6.500l-8 8a2 2 0 0 0-.6 1.400v2.400h2.400a2 2 0 0 0 1.4-.6l8-8z", "eyedropper"),
    "tooth": ("M12 5.600c-1.5-1.1-3-1.7-4.4-1.7-2.7 0-4.2 2-4 4.7.2 3 1.5 4 1.9 6.6.3 2.2.4 5.1 2 5.1 1.9 0 1.4-5 4.5-5s2.6 5 4.5 5c1.6 0 1.7-2.9 2-5.1.4-2.6 1.7-3.6 1.9-6.6.2-2.7-1.3-4.7-4-4.7-1.4 0-2.9.6-4.4 1.700z", "=", ""),
    "lungs": ("M12 3v7.500M12 10.500l-2.7 2M12 10.500l2.7 2M9.3 7.200c0-1-1.3-1.5-2.2-.7C4.6 8.7 3 12.7 3 17c0 2.7 1.3 3.9 3.3 3.5 2-.4 3-1.5 3-3.500zM14.7 7.200c0-1 1.3-1.5 2.2-.7 2.5 2.2 4.1 6.2 4.1 10.5 0 2.7-1.3 3.9-3.3 3.5-2-.4-3-1.5-3-3.500z", "M9.3 7.200c0-1-1.3-1.5-2.2-.7C4.6 8.7 3 12.7 3 17c0 2.7 1.3 3.9 3.3 3.5 2-.4 3-1.5 3-3.500zM14.7 7.200c0-1 1.3-1.5 2.2-.7 2.5 2.2 4.1 6.2 4.1 10.5 0 2.7-1.3 3.9-3.3 3.5-2-.4-3-1.5-3-3.500z", ""),
    "ear": ("M6 9.500a6.2 6.2 0 0 1 12.4 0c0 4.2-4.2 4.7-4.2 8A3.2 3.2 0 0 1 8 18.300M9 10a3.2 3.2 0 0 1 6.4-.3c0 2-1.9 1.8-2.4 3.5", "M6 9.500a6.2 6.2 0 0 1 12.4 0c0 4.2-4.2 4.7-4.2 8A3.2 3.2 0 0 1 8 18.300z", ""),
    "brain": (BRAIN + "M12 5.400v13.1", BRAIN, "cpu"),
    "virus": (circle(12, 12, 4.8) + "M12 7.200V3.500M12 20.500v-3.700M7.2 12H3.500M20.5 12h-3.700M8.6 8.600L6 6M18 18l-2.6-2.600M8.6 15.400L6 18M18 6l-2.6 2.6", circle(12, 12, 4.8), ""),
    "cell": ("M12 3c4 0 5.2 1.7 7 4s2.7 5.2 1 8.2-4.5 5.8-8.3 5.800S4.5 19 3.5 15.7 3.2 9.3 5 7s3-4 7-4z" + circle(12.7, 11.7, 3), "M12 3c4 0 5.2 1.7 7 4s2.7 5.2 1 8.2-4.5 5.8-8.3 5.800S4.5 19 3.5 15.7 3.2 9.3 5 7s3-4 7-4z", "hexagon"),
    "bone": ("M15.2 11.700l-3.5 3.500c.8 1.5.6 3.3-.6 4.500a2.7 2.7 0 0 1-4.6-2 2.7 2.7 0 0 1-2-4.600c1.2-1.2 3-1.4 4.5-.6l3.3-3.300c-.8-1.5-.6-3.3.6-4.500a2.7 2.7 0 0 1 4.6 2 2.7 2.7 0 0 1 2 4.600c-1.2 1.2-2.9 1.3-4.3.400z", "=", "bezier2"),
    "stomach": ("M9.5 3v4.500c0 2-1.5 2.5-1.5 4M13.5 3v3.200c1-1.2 2.7-1.7 4.2-.9 2.5 1.4 3.3 5 2.3 8.5-1.2 4-4.5 6.7-8.5 6.7-1.8 0-3-.5-4-1.2-.9.4-1.3 1.2-1.5 2.200M13.5 6.200c-1.5 1.8-.8 3.8-1.5 5.8-.6 1.9-2.6 2.5-4.5 2.5-2.3 0-4 1.8-4 4.5", "", "cup-straw egg-fried"),
    "wind": ("M3 9h10.700a2.7 2.7 0 1 0-2.6-3.500M3 13h15.300a2.7 2.7 0 1 1-2.6 3.500M3 17h7.500a2.2 2.2 0 1 1-2.1 2.9", "", ""),
    "scissors": (circle(6, 6.5, 2.7) + circle(6, 17.5, 2.7) + "M8.3 8l12 8.300M8.3 16L20.3 7.7", circle(6, 6.5, 2.7) + circle(6, 17.5, 2.7), ""),
    "eyeglasses": (circle(6.7, 14, 3.7) + circle(17.3, 14, 3.7) + "M10.4 13.300a2.5 2.5 0 0 1 3.2 0M3 13.300l1.7-6a1.8 1.8 0 0 1 2-1.300M21 13.300l-1.7-6a1.8 1.8 0 0 0-2-1.3", circle(6.7, 14, 3.7) + circle(17.3, 14, 3.7), ""),
    "database": ("M4.5 6.300C4.5 4.5 7.9 3 12 3s7.5 1.5 7.5 3.300v11.400c0 1.8-3.4 3.3-7.5 3.300s-7.5-1.5-7.5-3.300zM4.5 6.300c0 1.8 3.4 3.3 7.5 3.300s7.5-1.5 7.5-3.300M4.5 12c0 1.8 3.4 3.3 7.5 3.300s7.5-1.5 7.5-3.3", "M4.5 6.300C4.5 4.5 7.9 3 12 3s7.5 1.5 7.5 3.300v11.400c0 1.8-3.4 3.3-7.5 3.300s-7.5-1.5-7.5-3.300z", ""),
    "watch": (rect(6, 6, 12, 12, 3.8) + "M8.7 6l.5-2.300A1.5 1.5 0 0 1 10.7 2.500h2.600a1.5 1.5 0 0 1 1.5 1.200L15.3 6M8.7 18l.5 2.300a1.5 1.5 0 0 0 1.5 1.200h2.600a1.5 1.5 0 0 0 1.5-1.200l.5-2.300M12 9.700V12l1.7 1.2", rect(6, 6, 12, 12, 3.8), "smartwatch"),
    # places, going, paying
    "geo-alt": (PIN + circle(12, 10.2, 2.7), PIN, "pin"),
    "hospital": ("M7.5 20.800V6a3 3 0 0 1 3-3h3a3 3 0 0 1 3 3v14.800M7.5 10H6a2.5 2.5 0 0 0-2.5 2.500v5.800A2.5 2.5 0 0 0 6 20.800h12a2.5 2.5 0 0 0 2.5-2.500v-5.800A2.5 2.5 0 0 0 18 10h-1.500M12 6.500v4M10 8.500h4M10.3 20.800v-3.600a1.7 1.7 0 0 1 3.4 0v3.6", "M7.5 10V6a3 3 0 0 1 3-3h3a3 3 0 0 1 3 3v4H18a2.5 2.5 0 0 1 2.5 2.500v5.800a2.5 2.5 0 0 1-2.5 2.500H6a2.5 2.5 0 0 1-2.5-2.500v-5.800A2.5 2.5 0 0 1 6 10z", ""),
    "building": (rect(5, 3, 14, 18, 3) + "M9.3 7.500v.1M14.7 7.500v.1M9.3 11.700v.1M14.7 11.700v.1M10.2 21v-3.500a1.8 1.8 0 0 1 3.6 0V21", rect(5, 3, 14, 18, 3), ""),
    "building-check": ("side:" + rect(4, 3, 13, 18, 3) + "M8 7.500v.1M13 7.500v.1M8 11.700v.1M13 11.700v.1|" + TICK_SIDE, rect(4, 3, 13, 18, 3), "building-fill-check"),
    "bank": ("M3.5 9.300a1 1 0 0 1 .5-.9l7-4.600a2 2 0 0 1 2 0l7 4.600a1 1 0 0 1 .5.900zM5.8 12.500v4.700M10 12.500v4.700M14 12.500v4.700M18.2 12.500v4.700M3.5 20.500h17", "M3.5 9.300a1 1 0 0 1 .5-.9l7-4.600a2 2 0 0 1 2 0l7 4.600a1 1 0 0 1 .5.900z", ""),
    "shop": (SHOP_SIGN + "M5 12v6.200A2.5 2.5 0 0 0 7.5 20.700h9a2.5 2.5 0 0 0 2.5-2.500V12M10 20.500v-3.300a2 2 0 0 1 4 0v3.3", SHOP_SIGN, ""),
    "bag": (BAG + HANDLE, BAG, ""), "bag-check": (BAG + "M8.5 7.800V6.600a3.5 3.5 0 0 1 7 0v1.200M8.8 14.400l2.3 2.3 4.3-4.7", BAG, ""),
    "box-seam": ("M11 3.200a2 2 0 0 1 2 0l6.5 3.700a2 2 0 0 1 1 1.700v6.800a2 2 0 0 1-1 1.700L13 20.800a2 2 0 0 1-2 0l-6.5-3.700a2 2 0 0 1-1-1.700V8.600a2 2 0 0 1 1-1.700zM3.9 7.700l8.1 4.5 8.1-4.500M12 12.200V21M7.8 5.100l8.2 4.6", "M11 3.200a2 2 0 0 1 2 0l6.5 3.700a2 2 0 0 1 1 1.700v6.800a2 2 0 0 1-1 1.700L13 20.800a2 2 0 0 1-2 0l-6.5-3.700a2 2 0 0 1-1-1.700V8.600a2 2 0 0 1 1-1.700z", "box"),
    "truck-front": ("M2.7 7.500a2.5 2.5 0 0 1 2.5-2.500h6.300A2.5 2.5 0 0 1 14 7.500V17H9.500M4.5 17a1.8 1.8 0 0 1-1.8-1.800zM14 9.500h2.900a2.5 2.5 0 0 1 2.2 1.300l1.9 3.400a2 2 0 0 1 .3 1V15a2 2 0 0 1-1.8 2" + circle(7, 17.3, 2.2) + circle(17.3, 17.3, 2.2), "M2.7 7.500a2.5 2.5 0 0 1 2.5-2.500h6.300A2.5 2.5 0 0 1 14 7.500V17H2.700z", ""),
    "car-front": ("M4 13l1.7-5.400A3 3 0 0 1 8.6 5.500h6.800a3 3 0 0 1 2.9 2.100L20 13M3.5 14.500A2.5 2.5 0 0 1 6 12h12a2.5 2.5 0 0 1 2.5 2.500v3H3.500zM5.5 17.500v2M18.5 17.500v2M7.2 14.800v.1M16.8 14.800v.1", "M3.5 14.500A2.5 2.5 0 0 1 6 12h12a2.5 2.5 0 0 1 2.5 2.500v3H3.500z", ""),
    "scooter": (circle(6, 17.5, 2.7) + circle(18.3, 17.5, 2.7) + "M13.3 4.500h1.900a1 1 0 0 1 1 .8l1.5 9.500M8.7 17.500h5a2 2 0 0 0 1.9-1.300l.9-2.4" + rect(3, 7.3, 7, 6, 1.7), rect(3, 7.3, 7, 6, 1.7), ""),
    "ambulance": ("M4.8 17H4.500A1.8 1.8 0 0 1 2.7 15.200V9a2.5 2.5 0 0 1 2.5-2.500h6.300A2.5 2.5 0 0 1 14 9v8H9.200M14 10h2.700a2.5 2.5 0 0 1 2.1 1.200l1.9 3.100a2 2 0 0 1 .3 1A1.8 1.8 0 0 1 19.5 17M6.7 6.300V4.200h3.500v2.100M8.3 9v4.200M6.2 11.100h4.2" + circle(7, 17.3, 2.2) + circle(17.3, 17.3, 2.2), "M2.7 9a2.5 2.5 0 0 1 2.5-2.500h6.300A2.5 2.5 0 0 1 14 9v8H2.700z", ""),
    "cash": (rect(2.7, 6, 18.6, 12, 3) + circle(12, 12, 2.6) + "M6.2 12v.1M17.8 12v.1", rect(2.7, 6, 18.6, 12, 3), "cash-coin"),
    "credit-card": (CARD + "M3 9.500h18M6.5 14.800h3.5", CARD, "credit-card-2-front"),
    "umbrella": ("M2.9 12.200a9.2 9.2 0 0 1 18.2 0 .6.6 0 0 1-1 .5 3.3 3.3 0 0 0-4.9.2.7.7 0 0 1-1.1 0 2.7 2.7 0 0 0-4.2 0 .7.7 0 0 1-1.1 0 3.3 3.3 0 0 0-4.9-.2.6.6 0 0 1-1-.5zM12 4.400V3M12 12.500v6a2.4 2.4 0 0 0 4.7.5", "M2.9 12.200a9.2 9.2 0 0 1 18.2 0 .6.6 0 0 1-1 .5 3.3 3.3 0 0 0-4.9.2.7.7 0 0 1-1.1 0 2.7 2.7 0 0 0-4.2 0 .7.7 0 0 1-1.1 0 3.3 3.3 0 0 0-4.9-.2.6.6 0 0 1-1-.500z", ""),
    "cup-hot": ("M4 10h13v5.500a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5zM17 11.500h1.300a2.7 2.7 0 0 1 0 5.400H17M8 3.500c-1 1.3 1 2 0 3.300M13 3.500c-1 1.3 1 2 0 3.3", "M4 10h13v5.500a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5z", ""),
    "upi": ("M9.5 3.500L6 20.500l10.5-8.200zM14 6.500l3.8 5.6-7.5 8", "", ""),
}
# signs of other companies: their own shape, never redrawn. From Bootstrap Icons (MIT), on a 16 x 16 sheet
BRANDS = {
    "apple": "M11.182.008C11.148-.03 9.923.023 8.857 1.18c-1.066 1.156-.902 2.482-.878 2.516s1.52.087 2.475-1.258.762-2.391.728-2.43m3.314 11.733c-.048-.096-2.325-1.234-2.113-3.422s1.675-2.789 1.698-2.854-.597-.79-1.254-1.157a3.7 3.7 0 0 0-1.563-.434c-.108-.003-.483-.095-1.254.116-.508.139-1.653.589-1.968.607-.316.018-1.256-.522-2.267-.665-.647-.125-1.333.131-1.824.328-.49.196-1.422.754-2.074 2.237-.652 1.482-.311 3.83-.067 4.56s.625 1.924 1.273 2.796c.576.984 1.34 1.667 1.659 1.899s1.219.386 1.843.067c.502-.308 1.408-.485 1.766-.472.357.013 1.061.154 1.782.539.571.197 1.111.115 1.652-.105.541-.221 1.324-1.059 2.238-2.758q.52-1.185.473-1.282",
    "google": "M15.545 6.558a9.4 9.4 0 0 1 .139 1.626c0 2.434-.87 4.492-2.384 5.885h.002C11.978 15.292 10.158 16 8 16A8 8 0 1 1 8 0a7.7 7.7 0 0 1 5.352 2.082l-2.284 2.284A4.35 4.35 0 0 0 8 3.166c-2.087 0-3.86 1.408-4.492 3.304a4.8 4.8 0 0 0 0 3.063h.003c.635 1.893 2.405 3.301 4.492 3.301 1.078 0 2.004-.276 2.722-.764h-.003a3.7 3.7 0 0 0 1.599-2.431H8v-3.08z",
}


# ---------------------------------------------------------------- drawing
def path(d: str) -> pathops.Path:
    p = pathops.Path()
    parse_path(d, p.getPen())
    return p


def stroke(d: str, width: float = WIDTH) -> pathops.Path:
    p = path(d)
    p.stroke(width, pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN, 4)
    p.convertConicsToQuads()
    p.simplify(fix_winding=True)
    return p


def join(*parts: pathops.Path) -> pathops.Path:
    out = parts[0]
    for p in parts[1:]:
        out = pathops.op(out, p, pathops.PathOp.UNION)
    return out


def patch(n: int = 8) -> str:
    """A rosette: soft bumps around a tick."""
    pts = [(12 + r * math.cos(math.pi * i / n), 12 + r * math.sin(math.pi * i / n)) for i in range(2 * n) for r in ((9.4 if i % 2 == 0 else 7.7),)]
    mid = [((a[0] + b[0]) / 2, (a[1] + b[1]) / 2) for a, b in zip(pts, pts[1:] + pts[:1])]
    return f"M{mid[-1][0]:.2f} {mid[-1][1]:.2f}" + "".join(f"Q{p[0]:.2f} {p[1]:.2f} {m[0]:.2f} {m[1]:.2f}" for p, m in zip(pts, mid)) + "z"


def layers(line: str, fill: str) -> tuple[pathops.Path, pathops.Path | None]:
    """The two layers of an icon as outlines."""
    line, fill = line.replace("@patch", patch()), fill.replace("@patch", patch())
    if line.startswith("!"):
        return join(stroke(line[1:]), path(line[1:])), None
    crossed, sided = line.startswith("/"), line.startswith("side:")
    body, _, sign = line.removeprefix("/").removeprefix("side:").partition("|")
    ink, soft = stroke(body), path(body if fill == "=" else fill) if fill else None
    if soft:
        soft.simplify(fix_winding=True)
    if crossed or sided:
        sign = sign or SLASH
        room = stroke(sign, WIDTH + 2.8)
        ink = join(pathops.op(ink, room, pathops.PathOp.DIFFERENCE), stroke(sign))
        soft = soft and pathops.op(soft, room, pathops.PathOp.DIFFERENCE)
    return ink, soft


def brand(d: str) -> pathops.Path:
    """A brand mark comes on a 16 x 16 sheet. Here it stands as large as our own drawings."""
    p = pathops.Path()
    parse_path(d, TransformPen(p.getPen(), (19 / 16, 0, 0, 19 / 16, 2.5, 2.5)))
    return p


def glyph(p: pathops.Path | None):
    pen = TTGlyphPen(None)
    if p is not None:
        p.convertConicsToQuads()
        shift = (UPM - SCALE * 24) / 2
        p.draw(TransformPen(Cu2QuPen(pen, 0.6, reverse_direction=False), (SCALE, 0, 0, -SCALE, shift, UP - shift)))
    return pen.glyph()


def main() -> int:
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "assets/icons"
    out.mkdir(parents=True, exist_ok=True)
    glyphs, cmap, names = {".notdef": glyph(None)}, {}, {}
    drawings = [(n, *layers(line, fill), alias.split()) for n, (line, fill, alias) in ICONS.items()]
    drawings += [(n, brand(d), None, []) for n, d in BRANDS.items()]
    for i, (name, ink, soft, alias) in enumerate(drawings):
        codes = [0xE100 + i, 0xF100 + i if soft else 0]
        for code, p, end in ((codes[0], ink, ""), (codes[1], soft, ".fill")):
            if code:
                glyphs[name + end] = glyph(p)
                cmap[code] = name + end
        for n in (name, *alias):
            if n in names:
                raise ValueError(f"two drawings answer to {n}")
            names[n] = codes
    fb = FontBuilder(UPM, isTTF=True)
    fb.setupGlyphOrder(list(glyphs))
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    # The side bearing has to be the glyph's own left edge, or the two layers of an icon drift apart.
    glyf = fb.font['glyf']
    fb.setupHorizontalMetrics({g: (UPM, getattr(glyf[g], 'xMin', 0)) for g in glyphs})
    fb.setupHorizontalHeader(ascent=UP, descent=-DOWN)
    fb.setupNameTable({"familyName": "EMD Icons", "styleName": "Regular"})
    fb.setupOS2(sTypoAscender=UP, sTypoDescender=-DOWN, sTypoLineGap=0, usWinAscent=UP, usWinDescent=DOWN)
    fb.setupPost()
    fb.font["head"].created = fb.font["head"].modified = 0   # the same drawings give the same file
    fb.font.recalcTimestamp = False
    fb.save(out / "emd-icons.ttf")
    fb.font.flavor = "woff2"
    fb.save(out / "emd-icons.woff2")
    names = dict(sorted(names.items()))
    (out / "icons.json").write_text("{\n" + ",\n".join(f'  "{n}": [{a}, {b}]' for n, (a, b) in names.items()) + "\n}\n")
    rows = [f".i-{n}{{--l:'\\{a:x}'" + (f";--f:'\\{b:x}'" if b else "") + "}" for n, (a, b) in names.items()]
    (out / "icons.css").write_text("/* Written by art/line.py. Do not edit. */\n@font-face{font-family:'EMD Icons';src:url(emd-icons.woff2) format('woff2');font-display:block}\n:root{--tick:'\\%x'}\n" % names["check2"][0] + "\n".join(rows) + "\n")
    log.info("%d drawings, %d names, %d bytes", len(drawings), len(names), (out / "emd-icons.woff2").stat().st_size)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
