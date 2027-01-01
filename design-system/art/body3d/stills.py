"""Makes the still pictures of the body and the pictures on the keys of its views, clear round the body, so that they fit a light and a dark page.

python -I stills.py <folder with the shots of stills.cjs> <app/packages/emd_body3d/assets>
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

TALL = {"f": 1.711, "m": 1.781}
VIEWS = ("skin", "muscles", "bones", "organs", "vessels", "nerves", "lymph")
HIGH, KEY = 1000, 192


def clear(on_white: np.ndarray, on_black: np.ndarray) -> np.ndarray:
    """What lets white through and black not is clear. Colour and clearness from 0 to 1, the colour as strong as it covers."""
    cover = np.clip(1 - (on_white - on_black).mean(2), 0, 1)
    cover[cover < 0.012] = 0
    return np.dstack([np.minimum(on_black, cover[..., None]), cover])


def smaller(picture: np.ndarray, size: tuple[int, int]) -> Image.Image:
    layers = [np.asarray(Image.fromarray(picture[..., k].astype("f4")).resize(size, Image.LANCZOS)) for k in range(4)]
    cover = np.clip(layers[3], 0, 1)
    colour = np.clip(np.dstack(layers[:3]) / np.maximum(cover, 1e-3)[..., None], 0, 1)
    return Image.fromarray((np.dstack([colour, cover]) * 255).round().astype("u1"), "RGBA")


def main(shots: Path, assets: Path) -> None:
    for figure, tall in TALL.items():
        for view in VIEWS:
            pair = [np.asarray(Image.open(shots / f"{figure}_{view}_{p}.png").convert("RGB")) / 255 for p in ("ffffff", "000000")]
            whole, organs = clear(*pair), view == "organs"
            high, wide = whole.shape[:2]
            # the same area as stillArea in still_places.dart
            half, side = (tall * 0.325, 0.38) if organs else (tall * 0.53, 0.46)
            cut = round(high * side / half / 2) * 2
            left = (wide - cut) // 2
            still = smaller(whole[:, left : left + cut], (cut * HIGH // high, HIGH))
            still.save(assets / "stills" / f"{figure}_{view}.webp", quality=86, alpha_quality=90, method=6)
            # head and chest
            box = int(HIGH * (0.70 if organs else 0.42))
            x, y = (still.width - box) // 2, HIGH // 50
            key = still.crop((x, y, x + box, y + box)).resize((KEY, KEY), Image.LANCZOS)
            key.save(assets / "views" / f"{figure}_{view}.webp", quality=84, alpha_quality=88, method=6)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
