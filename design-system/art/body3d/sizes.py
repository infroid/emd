"""Lays the sizes of the parts beside what others have measured in many people. Prints the table of docs/findings/body-accuracy.md.

    python -I sizes.py work

A part outside the range is not wrong by that alone: one body was measured, and bodies differ. It has to be told there, though.
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np

# file, its detail, what is measured (an axis, or 0 for the longest way through, 1 for the next), what it is called, lowest, highest, from where
ROWS = [
    ("organs_inside_of_the_eye_left", "White of the eye", "z", "Eye, front to back", 22.0, 24.8, "Bekerman 2014, 250 adults", "10.1155/2014/503645"),
    ("organs_inside_of_the_eye_left", "White of the eye", "y", "Eye, height", 21.0, 27.0, "the same, widest range", "10.1155/2014/503645"),
    ("organs_inside_of_the_eye_left", "Clear window of the eye", "y", "Clear window of the eye, across", 11.0, 12.5, "Rüfer 2005, 242 men", "10.1097/01.ico.0000148312.01805.53"),
    ("organs_hearing_bones_and_eardrum_left", "Eardrum", 0, "Eardrum, height", 8.3, 10.8, "Talas 2021, 20 ears", "10.28920/dhm51.1.10-17"),
    ("organs_hearing_bones_and_eardrum_left", "Eardrum", 1, "Eardrum, width", 6.9, 9.1, "the same", "10.28920/dhm51.1.10-17"),
    ("organs_ear_tube_left", "Soft part|Part in the bone", 0, "Tube from ear to throat", 32.8, 41.2, "Ishijima 2000, 11 ears", "10.1177/000348940010900603"),
    ("organs_air_rooms_of_the_face", "Air rooms of the cheeks", "y", "Air room of the cheek, height", 30.0, 34.0, "CT of 60 people, 2011", "10.1186/1471-2342-11-8"),
    ("organs_air_rooms_of_the_face", "Air rooms of the cheeks", "x", "Air room of the cheek, width", 23.0, 25.0, "the same", "10.1186/1471-2342-11-8"),
    ("organs_air_rooms_of_the_face", "Air rooms of the cheeks", "z", "Air room of the cheek, depth", 34.0, 36.0, "the same", "10.1186/1471-2342-11-8"),
    ("organs_air_rooms_of_the_face", "Air rooms of the forehead", "z", "Air room of the forehead, depth", 9.0, 11.0, "the same", "10.1186/1471-2342-11-8"),
    ("organs_air_rooms_of_the_face", "Air room behind the nose", "y", "Air room behind the nose, height", 18.5, 27.5, "Wiebracht 2014, 90 people", "10.1055/s-0034-1376195"),
    ("organs_wiring_of_the_heartbeat", "Starter of the heartbeat", 0, "Starter of the heartbeat, length", 11.0, 16.0, "Sánchez-Quintana 2005, 47 hearts", "10.1136/hrt.2003.031542"),
    ("organs_kidneys", "left", 0, "Left kidney, length", 100.0, 125.0, "Emamian 1993, 665 adults, middle 112", "10.2214/ajr.160.1.8416654"),
    ("organs_kidneys", "right", 0, "Right kidney, length", 97.0, 122.0, "the same, middle 109", "10.2214/ajr.160.1.8416654"),
]
FULL = ("10.1186/1471-2342-11-8", "10.1055/s-0034-1376195", "10.1136/hrt.2003.031542")  # read beyond the abstract


def extent(points: np.ndarray, way: str | int) -> float:
    """In millimetres, along an axis of the body or along the part's own longest way."""
    if isinstance(way, str):
        return 1000 * float(np.ptp(points[:, "xyz".index(way)]))
    flat = points - points.mean(0)
    axes = np.linalg.svd(flat[:: max(1, len(flat) // 4000)], full_matrices=False)[2]
    return 1000 * float(np.sort(np.ptp(flat @ axes.T, axis=0))[::-1][way])


def points_of(work: Path, file: str, detail: str) -> np.ndarray:
    true = np.load(work / "true" / f"{file}.npz")
    if detail in ("left", "right"):
        return true["v"][(true["v"][:, 0] > 0) == (detail == "left")]
    known = np.load(work / "details" / f"{file}.npz")
    wanted = [k for k, name in enumerate(json.loads(str(known["names"]))) if any(name[0].startswith(d) for d in detail.split("|"))]
    return true["v"][np.unique(true["f"][np.isin(known["who"], wanted)])]


def main() -> None:
    work = Path(sys.argv[1])
    print("| Size | Ours, mm | Measured by others, mm | | By whom |\n|---|---|---|---|---|")
    for file, detail, way, called, low, high, who, doi in ROWS:
        ours = extent(points_of(work, file, detail), way)
        fits = "fits" if low - 0.05 <= ours <= high + 0.05 else "**small**" if ours < low else "**large**"
        print(f"| {called} | {ours:.1f} | {low:g} to {high:g} | {fits} | [{who}](https://doi.org/{doi}){"" if doi in FULL else " (not read in full)"} |")


if __name__ == "__main__":
    main()
