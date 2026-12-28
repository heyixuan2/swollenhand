"""Turns text into outlines, so that the README pictures look the same on every machine.

Needs `pip install fonttools brotli` and a folder with two open fonts (SIL Open Font License), as they
come in the npm packages @fontsource-variable/inter and @fontsource-variable/noto-sans-sc.
"""

import functools
import glob
import os

from fontTools.pens.basePen import decomposeQuadraticSegment
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

FOLDER = os.environ.get("README_FONTS", "fonts")


@functools.cache
def characters(path):
    return frozenset(TTFont(path, lazy=True).getBestCmap())


@functools.cache
def font(path, weight):
    return instantiateVariableFont(TTFont(path), {"wght": weight})


def font_for(char, weight):
    noto = sorted(glob.glob(f"{FOLDER}/noto-sans-sc-*.woff2"))
    for path in [f"{FOLDER}/inter.woff2", *noto]:
        if ord(char) in characters(path):
            return font(path, weight)
    raise SystemExit(f"no font has {char!r}")


def outline(glyphs, name, place):
    """Always the same commands for the same glyph, whatever its weight, so that weights can be blended."""
    pen = DecomposingRecordingPen(glyphs)
    glyphs[name].draw(pen)
    out = []
    for command, points in pen.value:
        if command == "qCurveTo":
            if points[-1] is None:
                start = tuple((a + b) / 2 for a, b in zip(points[-2], points[0]))
                out.append("M" + place(start))
                points = (*points[:-1], start)
            out += [f"Q{place(a)} {place(b)}" for a, b in decomposeQuadraticSegment(points)]
        elif command == "closePath":
            out.append("Z")
        else:
            out.append({"moveTo": "M", "lineTo": "L"}[command] + place(points[0]))
    return "".join(out)


def letters(text, size, weight, x=0.0, y=0.0, tracking=0.0):
    """One (outline, left, right) for each character, and where the text ends."""
    out = []
    for char in text:
        face = font_for(char, weight)
        scale = size / face["head"].unitsPerEm
        glyphs, name = face.getGlyphSet(), face.getBestCmap()[ord(char)]
        left = x
        path = outline(glyphs, name, lambda p, x=x, scale=scale: f"{x + p[0] * scale:.1f} {y - p[1] * scale:.1f}")
        x += glyphs[name].width * scale
        out.append((path, left, x))
        x += tracking * size
    return out, x - tracking * size


def line(text, size, weight, x, y, anchor="start", tracking=-0.01):
    """A whole text as a single outline."""
    end = letters(text, size, weight, tracking=tracking)[1]
    start = x - {"start": 0, "middle": end / 2, "end": end}[anchor]
    return "".join(p for p, _, _ in letters(text, size, weight, start, y, tracking)[0])


def save(name, width, height, body):
    """Writes a picture of the README."""
    with open(f"docs/{name}.svg", "w", encoding="utf-8") as file:
        file.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}">{body}</svg>\n')


def text(words, size, weight, x, y, color, anchor="start"):
    """Words as a shape, so that they look the same without the font."""
    return f'<path d="{line(words, size, weight, x, y, anchor)}" fill="{color}"/>'
