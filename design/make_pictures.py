"""Draws the other pictures of the README: README_FONTS=<folder> python3 design/make_pictures.py

The sound pictures are made from the sounds themselves, and the chart from one person's slaps on four surfaces.
"""

import array
import base64
import io
import math
import random
import wave

from lettering import line
from PIL import Image

RED = "#e23122"
THEMES = {
    "light": {"ink": "#17181a", "soft": "#5d6066", "grid": "#e3e5e8", "paper": "#ffffff"},
    "dark": {"ink": "#f4f5f6", "soft": "#a3a7ae", "grid": "#2c3138", "paper": "#0d1117"},
}
# The hardest key while typing, a cup or phone put down three times, and five ordinary slaps, all in g.
SURFACES = [
    (("Metal desk", "金属桌"), 0.122, (0.080, 0.131, 0.096), (0.830, 0.891, 0.736, 0.800, 0.772)),
    (("Stone", "石材"), 0.067, (0.153, 0.186, 0.166), (0.254, 0.296, 0.378, 0.313, 0.314)),
    (("Wooden desk", "木桌"), 0.072, (0.305, 0.413, 0.481), (1.353, 0.938, 0.674, 0.834, 0.925)),
    (("Sofa", "沙发"), 0.092, (0.425, 0.636, 0.588), (1.889, 1.863, 1.620, 1.697, 1.697)),
]
CHART_WORDS = {"en": ("typing, hardest key", "putting a cup down", "slapping"), "zh": ("打字最重", "放下杯子", "拍桌子")}
BAND = {
    "en": (("NAME", "You"), ("COMPLAINT", "Swollen hand"), ("CAUSE", "Talking to computers")),
    "zh": (("姓名", "你"), ("主诉", "手肿了"), ("病因", "跟电脑说话")),
}


def save(name, width, height, body):
    with open(f"docs/{name}.svg", "w", encoding="utf-8") as file:
        file.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}">{body}</svg>\n')


def text(words, size, weight, x, y, colour, anchor="start"):
    return f'<path d="{line(words, size, weight, x, y, anchor)}" fill="{colour}"/>'


def sound(name, bars=46, width=300, height=96):
    """The loudness of the sound as bars, with the red running through them as long as it lasts."""
    with wave.open(f"Resources/Sounds/{name}.wav") as file:
        rate, samples = file.getframerate(), array.array("h", file.readframes(file.getnframes()))
    size = len(samples) / bars
    parts = [samples[int(i * size) : int((i + 1) * size)] for i in range(bars)]
    loud = [math.sqrt(sum(v * v for v in part) / len(part)) for part in parts]
    top, step = max(loud), width / bars
    drawn = "".join(
        f'<rect x="{i * step + 1:.1f}" y="{(height - h) / 2:.1f}" width="{step - 2.4:.1f}" height="{h:.1f}" rx="2"/>'
        for i, v in enumerate(loud)
        for h in [max((v / top) ** 0.7 * (height - 6), 4)]
    )
    lasts, loop = len(samples) / rate, 3.2
    times = f"0;{lasts / loop:.3f};{(lasts + 0.7) / loop:.3f};{(lasts + 1.1) / loop:.3f};1"
    save(
        f"sound-{name}", width, height,
        f'<defs><clipPath id="played"><rect width="{width}" height="{height}">'
        f'<animate attributeName="width" dur="{loop}s" repeatCount="indefinite" values="0;{width};{width};0;0" '
        f'keyTimes="{times}"/></rect></clipPath></defs>'
        f'<g fill="#8b9099" opacity=".55">{drawn}</g><g fill="{RED}" clip-path="url(#played)">{drawn}</g>',
    )  # fmt: skip


def chart(language, theme):
    """Force on a scale where every step is a multiple, because that is how a hand and a desk differ."""
    c, words = THEMES[theme], CHART_WORDS[language]
    left, right, top, row = 236, 1236, 96, 74
    low, high = math.log(0.05), math.log(2.4)

    def at(g):
        return left + (right - left) * (math.log(g) - low) / (high - low)

    bottom, out = top + row * len(SURFACES), []
    for g in (0.05, 0.1, 0.2, 0.5, 1, 2):
        out.append(f'<path d="M{at(g):.1f} {top - 14}V{bottom}" stroke="{c["grid"]}" stroke-width="2"/>')
        out.append(text(f"{g:g} g", 21, 500, at(g), bottom + 32, c["soft"], "middle"))
    for i, (names, typing, cups, slaps) in enumerate(SURFACES):
        y = top + row * i + row / 2 - 8
        out.append(text(names[language == "zh"], 27, 700, 36, y + 9, c["ink"]))
        out.append(f'<rect x="{at(typing) - 8:.1f}" y="{y - 8}" width="16" height="16" rx="3" fill="{c["soft"]}"/>')
        out += [
            f'<circle cx="{at(g):.1f}" cy="{y}" r="8" fill="{c["paper"]}" stroke="{c["soft"]}" stroke-width="4"/>'
            for g in cups
        ]
        out += [
            f'<circle cx="{at(g):.1f}" cy="{y}" r="11" fill="{RED}" stroke="{c["paper"]}" stroke-width="2"/>'
            for g in slaps
        ]
    x = left
    for i, word in enumerate(words):
        mark = (
            f'<rect x="{x}" y="28" width="16" height="16" rx="3" fill="{c["soft"]}"/>',
            f'<circle cx="{x + 9}" cy="36" r="8" fill="none" stroke="{c["soft"]}" stroke-width="4"/>',
            f'<circle cx="{x + 10}" cy="36" r="11" fill="{RED}"/>',
        )[i]
        out += [mark, text(word, 23, 600, x + 32, 44, c["ink"])]
        x += (300, 310, 0)[i] if language == "en" else (210, 210, 0)[i]
    save(f"force-{language}-{theme}", 1280, bottom + 52, "".join(out))


def white_hand():
    shape = Image.open("Resources/MenuHand@2x.png").convert("RGBA").getchannel("A")
    white = Image.new("RGBA", shape.size, "white")
    white.putalpha(shape)
    file = io.BytesIO()
    white.save(file, "PNG", optimize=True)
    return base64.b64encode(file.getvalue()).decode()


def wristband(language):
    """What a hospital would put around the wrist above the hand."""
    dice, out = random.Random(3), []
    out.append(
        '<defs><linearGradient id="band" x2="0" y2="1"><stop stop-color="#fff"/><stop offset=".55" stop-color="#f6f7f8"/>'
        '<stop offset="1" stop-color="#dfe2e6"/></linearGradient></defs>'
        '<rect x="3" y="3" width="1274" height="144" rx="34" fill="url(#band)" stroke="#c3c7cd" stroke-width="3"/>'
        f'<path d="M37 3H96V147H37A34 34 0 0 1 3 113V37A34 34 0 0 1 37 3Z" fill="{RED}"/>'
        f'<image x="22" y="46" width="58" height="58" href="data:image/png;base64,{white_hand()}"/>'
    )
    x = 130
    for (label, value), wide in zip(BAND[language], (150, 300, 380) if language == "en" else (150, 220, 300)):
        out.append(text(label, 17, 700, x, 55, "#6a6d73"))
        out.append(text(value, 32, 800, x, 101, "#17181a"))
        x += wide
    x = 958
    while x < 1120:
        wide = dice.choice((2, 2, 4, 6))
        out.append(f'<rect x="{x}" y="38" width="{wide}" height="74" fill="#17181a"/>')
        x += wide + dice.choice((3, 4, 6))
    out += [f'<circle cx="{x}" cy="75" r="9" fill="#fff" stroke="#b4b9c0" stroke-width="3"/>' for x in (1168, 1204, 1240)]
    save(f"wristband-{language}", 1280, 150, "".join(out))


for each in ("scifi", "duck", "gong", "cat"):
    sound(each)
for language in CHART_WORDS:
    wristband(language)
    for theme in THEMES:
        chart(language, theme)
