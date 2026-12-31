# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=11"]
# ///
"""All objects in one picture, all faces in one, and all small views of the body in one: a canvas with one file for each of them takes half a minute to open.

uv run design-system/pictures.py OUT    # writes OUT/objects.webp, OUT/faces.webp, OUT/views.webp and OUT/pictures.json, where each one lies
"""

import json
import logging
import sys
from pathlib import Path

from PIL import Image

PACKAGES = Path(__file__).parent.parent / "app/packages"
OBJECTS, VIEWS = PACKAGES / "emd_ui/assets/obj", PACKAGES / "emd_body3d/assets/views"
ROOM = 8  # around each one, so that no neighbour shows at its edge
ACROSS = {"objects": 12, "faces": 4, "views": 7}
SIDE = {"objects": 256, "faces": 432, "views": 192}


def lay(files: list[Path], across: int, side: int) -> tuple[Image.Image, dict[str, str]]:
    """One picture with all [files], and for each the place that CSS takes to show it."""
    cell, rows = side + 2 * ROOM, -(-len(files) // across)
    wide, high = across * cell, rows * cell
    sheet, places = Image.new("RGBA", (wide, high)), {}
    for i, file in enumerate(files):
        x, y = i % across * cell + ROOM, i // across * cell + ROOM
        with Image.open(file) as picture:
            sheet.paste(picture.convert("RGBA").resize((side, side), Image.Resampling.LANCZOS), (x, y))
        places[file.stem.replace("_", "-")] = f"{x / (wide - side):.4%} {y / (high - side):.4%}"
    return sheet, places | {"": f"{wide / side:.4%} {high / side:.4%}"}


def main(out: Path) -> None:
    every = sorted(OBJECTS.glob("*.webp"))
    kinds = {"faces": [f for f in every if f.stem.startswith("face-")], "objects": [f for f in every if not f.stem.startswith("face-")],
             "views": sorted(VIEWS.glob("*.webp"))}
    out.mkdir(parents=True, exist_ok=True)
    found = {}
    for kind, files in kinds.items():
        sheet, found[kind] = lay(files, ACROSS[kind], SIDE[kind])
        sheet.save(out / f"{kind}.webp", quality=90, method=6)
        logging.info("%s: %d in one picture of %d x %d", kind, len(files), *sheet.size)
    (out / "pictures.json").write_text(json.dumps(found))


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    main(Path(sys.argv[1]))
