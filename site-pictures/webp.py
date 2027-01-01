"""Turns the drawn screens into the small pictures of the page: python3 webp.py <drawn> <site/assets/screens> <heart.webp>

The app shows the heart in living 3D. A test cannot draw that and shows a simple heart, so the picture of the true one, made from
the same model for the design canvases, goes in its place.
"""
import pathlib, sys
from PIL import Image, ImageChops, ImageDraw

drawn, out, heart = map(pathlib.Path, sys.argv[1:])
WIDE = 585


def with_true_heart(page: Image.Image) -> Image.Image:
    w, h = page.size
    box = (0, int(h * .15), w, int(h * .61))
    sheet = page.getpixel((w // 2, box[1]))
    small = ImageChops.difference(page.crop(box), Image.new("RGB", (w, box[3] - box[1]), sheet)).convert("L").point(lambda v: 255 * (v > 12)).getbbox()
    assert small and small[2] - small[0] < w * .6, "the simple heart is not where it was: look at the heart page"
    ImageDraw.Draw(page).rectangle((box[0], box[1], box[2], box[3]), fill=sheet)
    true = Image.open(heart).convert("RGBA")
    true = true.crop(true.getbbox())
    true = true.resize((round(true.width * h * .36 / true.height), round(h * .36)), Image.LANCZOS)
    page.paste(true, ((w - true.width) // 2, box[1] + (box[3] - box[1] - true.height) // 2), true)
    return page


files = sorted(drawn.glob("*.png"))
assert files, "nothing was drawn"
out.mkdir(parents=True, exist_ok=True)
for old in out.glob("*.webp"):
    old.unlink()
for f in files:
    page = Image.open(f).convert("RGB")
    if f.stem.startswith("heart-"):
        page = with_true_heart(page)
    page.resize((WIDE, round(WIDE * page.height / page.width)), Image.LANCZOS).save(out / f"{f.stem}.webp", quality=84, method=6)
print(len(files), "pictures,", sum(p.stat().st_size for p in out.glob("*.webp")) // 1024, "KB")
