# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=11"]
# ///
"""The icon of each staff app: its own 3D object on the ground of the app, so that they can be told apart on one phone.

uv run tool/app_icons.py        # writes the files for Android and for the web
"""

import logging
from pathlib import Path

from PIL import Image

APP = Path(__file__).parent.parent
OBJECTS = APP / "packages/emd_ui/assets/obj"
RES = APP / "apps/provider/android/app/src/main/res"
WEB = APP / "apps/provider/web_apps"
GROUND = (0xF1, 0xF1, 0xF3, 255)
# the same objects as `StaffApp` in apps/provider/lib/shared/staff_app.dart
ICONS = {"owner": "hospital", "reception": "bell", "doctor": "doctor", "nurse": "injection"}
DENSITIES = {"mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2.0, "xxhdpi": 3.0, "xxxhdpi": 4.0}
ADAPTIVE = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/icon_staff" />
    <foreground android:drawable="@mipmap/ic_{app}_front" />
</adaptive-icon>
"""


def tile(art: Image.Image, size: int, share: float, ground: tuple[int, int, int, int]) -> Image.Image:
    """The object in the middle of a square, [share] of its side."""
    side = round(size * share)
    shape = art.resize((side, side), Image.Resampling.LANCZOS)
    out = Image.new("RGBA", (size, size), ground)
    out.alpha_composite(shape, ((size - side) // 2, (size - side) // 2))
    return out


def save(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, optimize=True)


def main() -> None:
    for app, name in ICONS.items():
        art = Image.open(OBJECTS / f"{name}.webp").convert("RGBA")
        for density, times in DENSITIES.items():
            folder = RES / f"mipmap-{density}"
            save(tile(art, round(48 * times), 0.76, GROUND), folder / f"ic_{app}.png")
            # the launcher cuts the front to a shape: only the middle 61% is always seen
            save(tile(art, round(108 * times), 0.52, (0, 0, 0, 0)), folder / f"ic_{app}_front.png")
        (RES / "mipmap-anydpi-v26" / f"ic_{app}.xml").write_text(ADAPTIVE.format(app=app))
        for size in (192, 512):
            save(tile(art, size, 0.76, GROUND), WEB / app / f"icons/Icon-{size}.png")
            save(tile(art, size, 0.6, GROUND), WEB / app / f"icons/Icon-maskable-{size}.png")
        save(tile(art, 32, 0.94, (0, 0, 0, 0)), WEB / app / "favicon.png")
        logging.info("%s: %s", app, name)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    main()
