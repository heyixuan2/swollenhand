"""Draws the moving title of the README: README_FONTS=<folder> python3 design/make_hero.py

The title stands on a desk. A slap makes the letters jump and swell, and the desk line turns into a voice.
Everything repeats after LOOP seconds. Without motion, the picture shows the moment after the slaps.
"""

import base64
import io
import math
import random
import re

from lettering import letters, line
from PIL import Image

LOOP, SLAPS = 9.0, (0.8, 5.2)
WIDTH, HEIGHT, DESK = 1280, 462, 366
HAND = (1048, 196, 292)  # middle and size
RAISED = 1.3  # how much bigger the hand is before it comes down; it has to stay inside the picture
RED = "#e23122"
THEMES = {"light": {"ink": "#17181a", "soft": "#6a6d73"}, "dark": {"ink": "#f4f5f6", "soft": "#9a9ea6"}}
WORDS = {
    "en": ("Slap your desk.", "Talk to your AI.", "Fix the login bug. No, the other one."),
    "zh": ("拍一下桌子，", "开始跟 AI 说话。", "修一下登录的 bug。不对，另一个。"),
}
OUT, IN, BOTH, EVEN = ".2 .7 .4 1", ".6 0 .9 .5", ".4 0 .4 1", "0 0 1 1"


def number(v):
    return f"{v:.3f}".rstrip("0").rstrip(".") if isinstance(v, float) else str(v)


def timing(steps):
    """From (second, value, easing towards it), which has to start at 0 and end at LOOP."""
    assert steps[0][0] == 0 and steps[-1][0] == LOOP, steps
    values = ";".join(number(s[1]) for s in steps)
    times = ";".join(number(round(s[0] / LOOP, 4)) for s in steps)
    splines = ";".join(s[2] if len(s) > 2 else EVEN for s in steps[1:])
    return (
        f'dur="{LOOP:g}s" repeatCount="indefinite" calcMode="spline" '
        f'values="{values}" keyTimes="{times}" keySplines="{splines}"'
    )


def animate(attribute, steps):
    return f'<animate attributeName="{attribute}" {timing(steps)}/>'


def move(kind, steps, add=False):
    more = ' additive="sum"' if add else ""
    return f'<animateTransform attributeName="transform" type="{kind}"{more} {timing(steps)}/>'


def title():
    """Two lines whose letters get heavier with every slap and jump the higher the closer they are to it."""
    dice, out = random.Random(4), []
    for text, y, size in (("Swollen", 198, 168), ("Hand", DESK - 3, 168)):
        weights = [letters(text, size, w, x=36 - 0.05 * size, y=y, tracking=-0.045)[0] for w in (420, 680, 900)]
        for thin, thick, swollen in zip(*weights):
            a, b = SLAPS
            shapes = [
                (0, thin[0]), (a, thin[0]), (a + 0.5, thick[0], OUT), (b, thick[0]),
                (b + 0.5, swollen[0], OUT), (LOOP - 1.1, swollen[0]), (LOOP - 0.2, thin[0], BOTH), (LOOP, thin[0]),
            ]  # fmt: skip
            middle = (swollen[1] + swollen[2]) / 2
            far = math.hypot(middle - HAND[0], y - 60 - HAND[1])
            jumps, turns = [(0, "0 0")], [(0, f"0 {middle:.0f} {y}")]
            for slap in SLAPS:
                start, up = slap + far / 5200, 78 * math.exp(-far / 620) + 12
                air, lean = 0.062 * math.sqrt(up), dice.uniform(-9, 9) * math.exp(-far / 900)
                jumps += [
                    (start, "0 0"), (start + air / 2, f"0 {-up:.1f}", OUT), (start + air, "0 0", IN),
                    (start + air * 1.25, f"0 {-up / 7:.1f}", OUT), (start + air * 1.5, "0 0", IN),
                ]  # fmt: skip
                turns += [
                    (start, f"0 {middle:.0f} {y}"), (start + air / 2, f"{lean:.1f} {middle:.0f} {y}", OUT),
                    (start + air, f"0 {middle:.0f} {y}", IN),
                ]  # fmt: skip
            jumps.append((LOOP, "0 0"))
            turns.append((LOOP, f"0 {middle:.0f} {y}"))
            out.append(
                f'<g>{move("translate", jumps)}<g>{move("rotate", turns)}'
                f'<path d="{swollen[0]}">{animate("d", shapes)}</path></g></g>'
            )
    return "".join(out)


def desk():
    """Flat at rest. A slap sends a wave along it, and between the slaps it is a voice."""
    dice = random.Random(11)
    step, count = 10, WIDTH // 10
    rough = [[dice.uniform(0.25, 1) for _ in range(count + 1)] for _ in range(12)]

    def height(i, t):
        x, y = i * step, 0.0
        away = abs(x - HAND[0])
        for slap in SLAPS:
            since = t - slap
            if since > 0 and away < since * 2600:
                y += 46 * math.exp(-since * 4.2 - away / 1100) * math.sin(away / 26 - since * 46)
        talking = min(max((t - SLAPS[0] - 0.75) / 0.3, 0), 1) * min(max((SLAPS[1] - t) / 0.12, 0), 1)
        if talking:
            syllable = abs(math.sin(t * 5.3) * math.sin(t * 2.1 + 1)) * 0.85 + 0.15
            beat = t * 9
            a, b = rough[int(beat) % 12][i], rough[(int(beat) + 1) % 12][i]
            size = (a + (b - a) * (beat % 1)) * math.exp(-(((x - 668) / 165) ** 2))
            y += talking * 62 * syllable * size * (1 if i % 2 else -1)
        return y

    def shape(t):
        ys = [round(height(i, t)) for i in range(count + 1)]
        return f"M0 {DESK + ys[0]}l" + " ".join(f"{step} {b - a}" for a, b in zip(ys, ys[1:]))

    flat = shape(0)
    steps = [(0, flat)]
    for slap, until in ((SLAPS[0], SLAPS[1]), (SLAPS[1], SLAPS[1] + 1.1)):
        frames = round((until - slap) * 15)
        steps += [(slap + (until - slap) * i / frames, shape(slap + (until - slap) * i / frames)) for i in range(frames)]
    steps += [(SLAPS[1] + 1.1, flat), (LOOP, flat)]
    still = shape(SLAPS[0] + 2.1)
    return (
        f'<path d="{still}" fill="none" stroke="{RED}" stroke-width="5" stroke-linejoin="round" '
        f'stroke-linecap="round">{animate("d", steps)}</path>'
    )


def burst():
    """Short strokes flying off around the hand, as in a comic."""
    x, y, size = HAND
    strokes = "".join(
        f'<path d="M{x + math.cos(a) * size * r:.0f} {y + math.sin(a) * size * r:.0f}'
        f'L{x + math.cos(a) * size * (r + long):.0f} {y + math.sin(a) * size * (r + long):.0f}"/>'
        for i in range(18)
        for a, r, long in [(math.tau * (i + 0.5) / 18, 0.46, 0.09 if i % 2 else 0.05)]
    )
    seen, big = [(0, 0)], [(0, "0.8")]
    for slap in SLAPS:
        seen += [(slap - 0.01, 0), (slap, 1), (slap + 0.12, 1), (slap + 0.42, 0, OUT)]
        big += [(slap, "0.8"), (slap + 0.42, "1.16", OUT), (slap + 0.45, "0.8")]
    seen.append((LOOP, 0))
    big.append((LOOP, "0.8"))
    return (
        f'<g transform="translate({x} {y})"><g>{move("scale", big)}<g transform="translate({-x} {-y})" opacity="0" '
        f'stroke="{RED}" stroke-width="6" stroke-linecap="round">{animate("opacity", seen)}{strokes}</g></g></g>'
    )


def picture_of_the_hand():
    size = HAND[2]
    picture = Image.open("Resources/Hand.png").convert("RGBA").resize((600, 600), Image.LANCZOS)
    file = io.BytesIO()
    picture.save(file, "WEBP", quality=88, method=6)
    data = base64.b64encode(file.getvalue()).decode()
    return (
        f'<image id="hand" x="{-size / 2:g}" y="{-size / 2:g}" width="{size}" height="{size}" '
        f'href="data:image/webp;base64,{data}"/>'
    )


def hand():
    """Comes down twice, throbs in between, and has healed when it all starts again."""
    x, y, size = HAND
    a, b = SLAPS
    seen = [(0, 0), (a - 0.16, 0), (a - 0.05, 1), (LOOP - 1.1, 1), (LOOP - 0.3, 0, BOTH), (LOOP, 0)]
    big = [(0, f"{RAISED}"), (a - 0.16, f"{RAISED}"), (a, "0.96", IN), (a + 0.12, "1", OUT)]
    beat = a + 0.55
    while beat < b - 0.9:
        big += [(beat, "1"), (beat + 0.14, "1.035", OUT), (beat + 0.6, "1", BOTH)]
        beat += 0.85
    big += [(b - 0.42, "1"), (b - 0.16, f"{RAISED}", OUT), (b, "1.02", IN), (b + 0.14, "1.08", OUT)]
    beat = b + 0.5
    while beat < LOOP - 1.8:
        big += [(beat, "1.08"), (beat + 0.14, "1.13", OUT), (beat + 0.6, "1.08", BOTH)]
        beat += 0.72
    big += [(LOOP - 0.3, "1.08"), (LOOP - 0.29, f"{RAISED}"), (LOOP, f"{RAISED}")]
    lean = [
        (0, "-12"), (a - 0.16, "-12"), (a, "0", IN), (b - 0.42, "0"), (b - 0.16, "-12", OUT), (b, "0", IN),
        (LOOP - 0.3, "0"), (LOOP - 0.29, "-12"), (LOOP, "-12"),
    ]  # fmt: skip
    glow = [(0, 0), (a, 0), (a + 0.3, 0.55, OUT), (b, 0.55), (b + 0.3, 1, OUT), (LOOP - 1.1, 1), (LOOP - 0.3, 0), (LOOP, 0)]
    return (
        f'<circle cx="{x}" cy="{y}" r="{size * 0.66:.0f}" fill="url(#sore)">{animate("opacity", glow)}</circle>'
        f'<g transform="translate({x} {y})"><g transform="scale(1.08)">{move("scale", big)}'
        f'<g>{move("rotate", lean)}<use href="#hand">{animate("opacity", seen)}</use></g></g></g>'
    )


def words(language, theme):
    """The promise on the left lights up as it happens; what is said appears on the right and is sent off."""
    first, second, said = WORDS[language]
    a, b = SLAPS
    size, y = 32, DESK + 60
    ends = letters(first + " ", size, 800, x=36, tracking=-0.015)[1]
    if language == "zh":
        ends = letters(first, size, 800, x=36, tracking=-0.015)[1]
    lit = [(0, 1), (a, 1), (a + 0.9, 1), (a + 1.2, 0.3), (b, 0.3), (b + 0.1, 1), (LOOP, 1)]
    also = [(0, 1), (a - 0.1, 1), (a, 0.3), (a + 0.9, 0.3), (a + 1.2, 1), (LOOP, 1)]
    out = [
        f'<path d="{line(first, size, 800, 36, y, tracking=-0.015)}">{animate("opacity", lit)}</path>',
        f'<path d="{line(second, size, 800, ends, y, tracking=-0.015)}">{animate("opacity", also)}</path>',
    ]
    start = 1244 - letters(said, 24, 500)[1]
    typed = letters(said, 24, 500, x=start, y=y)[0]
    for i, (path, _, _) in enumerate(typed):
        at = a + 1.1 + (b - a - 1.6) * i / len(typed)
        shown = [(0, 0), (at, 0), (at + 0.05, 1), (b + 0.05, 1), (b + 0.3, 0, OUT), (LOOP, 0)]
        out.append(f'<path d="{path}" fill="{theme["soft"]}">{animate("opacity", shown)}</path>')
    return "".join(out)


def draw(language, theme):
    still = "@media (prefers-reduced-motion:reduce){.moving{display:none}.still{display:inline}}"
    colours = THEMES[theme]
    moving = f"{hand()}{burst()}<g>{title()}</g>{desk()}{words(language, colours)}"
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {WIDTH} {HEIGHT}" fill="{colours["ink"]}">'
        f'<defs><radialGradient id="sore"><stop offset=".35" stop-color="{RED}" stop-opacity=".34"/>'
        f'<stop offset="1" stop-color="{RED}" stop-opacity="0"/></radialGradient>{picture_of_the_hand()}</defs>'
        f'<style>.still{{display:none}}{still}</style><g class="moving">{moving}</g>'
        f'<g class="still">{without_motion(moving)}</g></svg>\n'
    )


def without_motion(picture):
    return re.sub(r"<animate(Transform)? [^>]*/>", "", picture)


for language in WORDS:
    for theme in THEMES:
        path = f"docs/hero-{language}-{theme}.svg"
        with open(path, "w", encoding="utf-8") as file:
            file.write(draw(language, theme))
        print(path, f"{len(open(path).read()) // 1000} kB")
