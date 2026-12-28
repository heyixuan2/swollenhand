"""Turns the slap mark into everything the app shows. Needs Pillow, numpy and scipy.

    python3 design/make_assets.py design/hand.png

Writes to Resources/: AppIcon.icns, Hand.png (cut out, for the windows), MenuHand.png and
MenuHand@2x.png (one colour, for the menu bar). Also writes design/icon.png for the README.
"""
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

OUT = Path(__file__).resolve().parent.parent / "Resources"


def cut_out(art):
    """The red print alone. Pure colour tells it apart: the dent around it is grey, brown or pink."""
    rgb = np.asarray(art.convert("RGB"), float)
    purity = np.ptp(rgb, axis=2) / np.maximum(rgb.max(axis=2), 1)
    # The dent is lit from above, so its lower edge is a paler red than the upper one.
    limit = np.linspace(0.93, 0.66, len(purity))[:, None]
    labels, _ = ndimage.label(ndimage.gaussian_filter(purity, 2) > limit)
    print_ = ndimage.binary_fill_holes(labels == np.bincount(labels.ravel())[1:].argmax() + 1)
    # Blurring and cutting again at half height takes the raggedness out of the outline.
    alpha = np.clip((ndimage.gaussian_filter(print_.astype(float), 5) - 0.5) * 6 + 0.5, 0, 1)
    # Carry the colour just inside the print out to its edge, so no pale rim is left on it.
    inside = ndimage.binary_erosion(print_, iterations=7)
    nearest = ndimage.distance_transform_edt(~inside, return_distances=False, return_indices=True)
    rgb = rgb[nearest[0], nearest[1]]
    cut = Image.fromarray(np.dstack([rgb, alpha * 255]).astype("uint8"), "RGBA")
    cut = cut.crop(cut.getbbox())
    side = max(cut.size)
    square = Image.new("RGBA", (side, side))
    square.paste(cut, ((side - cut.width) // 2, (side - cut.height) // 2))
    return square


def tile(art, size=1024):
    """The design on the rounded square that macOS icons sit on, with the usual margin and shadow."""
    inner, margin, big = 824, 100, 4
    mask = Image.new("L", (inner * big, inner * big))
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, inner * big - 1, inner * big - 1), 186 * big, fill=255)
    mask = mask.resize((inner, inner), Image.LANCZOS)
    icon = Image.new("RGBA", (size, size))
    shadow = Image.new("RGBA", (size, size))
    shadow.paste((0, 0, 0, 77), (margin, margin + 10), mask)
    icon.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(10)))
    icon.paste(art.convert("RGB").resize((inner, inner), Image.LANCZOS), (margin, margin), mask)
    return icon


def main():
    art = Image.open(sys.argv[1])
    OUT.mkdir(exist_ok=True)
    hand = cut_out(art)
    hand.resize((640, 640), Image.LANCZOS).save(OUT / "Hand.png", optimize=True)
    for scale, name in ((1, "MenuHand.png"), (2, "MenuHand@2x.png")):
        shape = hand.getchannel("A").resize((18 * scale, 18 * scale), Image.LANCZOS)
        flat = Image.new("RGBA", shape.size, (0, 0, 0, 0))
        flat.putalpha(shape)
        flat.save(OUT / name)
    with tempfile.TemporaryDirectory() as folder:
        icons = Path(folder) / "AppIcon.iconset"
        icons.mkdir()
        icon = tile(art)
        for size in (16, 32, 128, 256, 512):
            icon.resize((size, size), Image.LANCZOS).save(icons / f"icon_{size}x{size}.png")
            icon.resize((size * 2, size * 2), Image.LANCZOS).save(icons / f"icon_{size}x{size}@2x.png")
        icon.resize((256, 256), Image.LANCZOS).save(Path(__file__).resolve().parent / "icon.png", optimize=True)
        subprocess.run(["iconutil", "-c", "icns", icons, "-o", OUT / "AppIcon.icns"], check=True)


main()
