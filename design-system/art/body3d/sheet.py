"""The sheet for a person to judge the fit: our two bodies beside the models they were measured from.

    python -I sheet.py <work> <made> <out.png>
"""

import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import look  # noqa: E402
import numpy as np  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

FONT = HERE.parents[2] / "app/packages/emd_ui/assets/fonts"
# The bare measured organs, in plain colours, to compare with.
PLAIN = {
    "lungs": "#E8939A", "heart": "#B92836", "vessels": "#8A7BD0", "liver": "#A44B42", "spleen": "#8C3B52", "pancreas": "#E9B27E", "kidneys": "#A9473F",
    "ureter": "#F0D9B5", "bladder": "#E7B98F", "small": "#F0B8A2", "large": "#D27C6C", "trachea": "#DDE2EC", "larynx": "#E4E8F0", "brain": "#E9B4A6",
}  # fmt: skip
TURNS = (("Front", 0), ("Side", 90), ("Back", 180))
TILE = (430, 760)


def reference(work: Path, sex: str) -> dict[str, dict[str, np.ndarray]]:
    out = {}
    floor = np.load(work / f"{sex}_skin.npz")["v"][:, 1].min()
    for name, colour in PLAIN.items():
        d = np.load(work / f"{sex}_{name}.npz")
        v, f = d["v"] - np.array([0, floor, 0]), d["f"]
        n = np.zeros_like(v)
        flat = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
        for k in range(3):
            np.add.at(n, f[:, k], flat)
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
        c = look.to_linear(np.array([int(colour[i : i + 2], 16) / 255 for i in (1, 3, 5)]))
        out[name] = {"v": v, "n": n, "c": np.c_[np.repeat(c[None], len(v), 0), np.ones(len(v))], "f": f}
    d = np.load(work / f"{sex}_skin.npz")
    v = d["v"] - np.array([0, floor, 0])
    out["figure"] = {"v": v, "n": np.zeros_like(v), "c": np.zeros((len(v), 4)), "f": d["f"]}
    return out


def main(work: Path, made: Path, to: Path) -> None:
    w, h = TILE
    gap, left, top = 24, 40, 150
    big, small = (ImageFont.truetype(str(FONT / f"PlusJakartaSans-{x}.ttf"), s) for x, s in ((700, 40), (600, 24)))
    wide = left * 2 + 6 * w + 5 * gap + 60
    page = Image.new("RGB", (wide, top + 2 * (h + 90) + 70), (0xDC, 0xDB, 0xE1))
    pen = ImageDraw.Draw(page)
    ink, soft = (0x25, 0x22, 0x3A), (0x56, 0x51, 0x6D)
    pen.text((left, 40), "Our body", font=big, fill=ink)
    pen.text((left + 3 * (w + gap) + 60, 40), "Measured model it follows", font=big, fill=ink)
    for row, (sex, who) in enumerate((("f", "Woman"), ("m", "Man"))):
        y = top + row * (h + 90)
        ours, theirs = look.read(str(made / f"body_{sex}.glb")), reference(work, sex)
        for col, (name, turn) in enumerate(TURNS):
            x = left + col * (w + gap)
            page.paste(Image.fromarray(look.draw(ours, turn, 1, zoom=1.9, at=0.745, size=TILE)), (x, y))
            pen.text((x, y - 40), f"{who}, {name.lower()}", font=small, fill=soft)
            page.paste(Image.fromarray(look.draw(theirs, turn, 1, only=[*PLAIN], zoom=1.9, at=0.745, size=TILE)), (x + 3 * (w + gap) + 60, y))
            pen.text((x + 3 * (w + gap) + 60, y - 40), name, font=small, fill=soft)
    last = "Measured: Human Reference Atlas (NIH, CC BY 4.0). Stomach, and the woman's gallbladder: BodyParts3D (CC BY 4.0), not in the measured model. No clinician has checked this yet."
    pen.text((left, page.height - 56), last, font=small, fill=soft)
    page.save(to)


if __name__ == "__main__":
    main(*(Path(x) for x in sys.argv[1:4]))
