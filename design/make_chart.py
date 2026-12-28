"""Draws the chart of the README: README_FONTS=<folder> python3 design/make_chart.py

The solid marks were measured. The faded ones are simulated from them, and the chart says so.
"""

import math
import random

from lettering import letters, save, text

RED = "#e23122"
THEMES = {
    "light": {"ink": "#17181a", "soft": "#5d6066", "grid": "#e3e5e8", "paper": "#ffffff"},
    "dark": {"ink": "#f4f5f6", "soft": "#a3a7ae", "grid": "#2c3138", "paper": "#0d1117"},
}
# Measured: the hardest key while typing, a cup or phone put down three times, five ordinary slaps, all in g.
SURFACES = [
    (("Metal desk", "金属桌"), 0.122, (0.080, 0.131, 0.096), (0.830, 0.891, 0.736, 0.800, 0.772)),
    (("Stone", "石材"), 0.067, (0.153, 0.186, 0.166), (0.254, 0.296, 0.378, 0.313, 0.314)),
    (("Wooden desk", "木桌"), 0.072, (0.305, 0.413, 0.481), (1.353, 0.938, 0.674, 0.834, 0.925)),
    (("Sofa", "沙发"), 0.092, (0.425, 0.636, 0.588), (1.889, 1.863, 1.620, 1.697, 1.697)),
]
CHART_WORDS = {
    "en": (
        "hardest key",
        "cup or phone put down",
        "slap",
        "that desk's own setting",
        "One setting for every desk, {:.2f} g: {} of {} measured cups count as slaps",
        "Solid: measured. Faded: {} points simulated from the measured spread, seed {}.",
    ),
    "zh": (
        "打字最重",
        "放下杯子或手机",
        "拍桌子",
        "这张桌子自己的线",
        "所有桌子共用一条线（{0:.2f} g）：实测 {2} 次放杯子，{1} 次被当成拍桌子",
        "实心：实测。浅色：按实测的波动模拟的 {} 个点，seed {}。",
    ),
}
LEFT, RIGHT, TOP, ROW = 236, 1226, 138, 112
BOTTOM = TOP + ROW * len(SURFACES)
SEED, SIMULATED = 2026, 40  # points of each kind on each surface


def middle(values):
    return sum(math.log(g) for g in values) / len(values)


def spread(kind):
    """How much a cup or a slap varies on one surface, in logs. Taken over all four, as 3 or 5 values say too little."""
    groups = [surface[kind] for surface in SURFACES]
    squares = sum((math.log(g) - middle(group)) ** 2 for group in groups for g in group)
    return math.sqrt(squares / sum(len(group) - 1 for group in groups))


CUPS, SLAPS = 2, 3
SPREAD = {CUPS: spread(CUPS), SLAPS: spread(SLAPS)}


def own_setting(typing, slaps):
    """What the app would set, see Strength.swift: three quarters of the way from typing to the lightest slap."""
    return typing + 0.75 * (min(slaps) - typing)


def stacked(values, at, size):
    """Dots that would cover each other are put on top of each other instead."""
    placed = []
    for x in sorted(at(g) for g in values):
        level = 0
        while any(level == other and x - left < size for left, other in placed):
            level = -level if level > 0 else 1 - level
        placed.append((x, level))
    return [(x, level * size) for x, level in placed]


def at(g):
    """Where a force lies from left to right. The scale is even and ends at 2.5 g."""
    return LEFT + (RIGHT - LEFT) * g / 2.5


def grid(c):
    out = []
    for g in (0, 0.5, 1, 1.5, 2, 2.5):
        out.append(f'<path d="M{at(g):.1f} {TOP - 6}V{BOTTOM}" stroke="{c["grid"]}" stroke-width="2"/>')
        out.append(text(f"{g:g} g", 22, 500, at(g), BOTTOM + 34, c["soft"], "middle"))
    return out


def one_for_all(c, words):
    """One setting for all desks has to be low enough for the lightest slap of them all."""
    shared = min(g for surface in SURFACES for g in surface[SLAPS])
    cups = [g for surface in SURFACES for g in surface[CUPS]]
    x, wrong = at(shared), sum(g >= shared for g in cups)
    return [
        f'<path d="M{x:.1f} {TOP - 28}V{BOTTOM}" stroke="{c["ink"]}" stroke-width="3" stroke-dasharray="4 8"/>',
        text(words[4].format(shared, wrong, len(cups)), 23, 600, x + 14, TOP - 18, c["ink"]),
    ]


def simulated(values, kind, y, color, opacity, dice):
    dots = [(dice.lognormvariate(middle(values), SPREAD[kind]), dice.uniform(-36, 36)) for _ in range(SIMULATED)]
    assert all(g < 2.6 for g, _ in dots)
    drawn = "".join(f'<circle cx="{at(g):.1f}" cy="{y + dy:.1f}" r="4.5"/>' for g, dy in dots)
    return f'<g fill="{color}" opacity="{opacity}">{drawn}</g>'


def measured(typing, cups, slaps, y, c):
    soft, paper = c["soft"], c["paper"]
    own = own_setting(typing, slaps)
    assert max(cups) < own
    lifted = 21 if any(abs(at(typing) - at(g)) < 17 for g in cups) else 0
    out = [f'<rect x="{at(typing) - 7:.1f}" y="{y - 7 - lifted}" width="14" height="14" rx="3" fill="{soft}"/>']
    for x, dy in stacked(cups, at, 19):
        out.append(f'<circle cx="{x:.1f}" cy="{y + dy}" r="7.5" fill="{paper}" stroke="{soft}" stroke-width="4"/>')
    for x, dy in stacked(slaps, at, 21):
        out.append(f'<circle cx="{x:.1f}" cy="{y + dy}" r="10" fill="{RED}" stroke="{paper}" stroke-width="2"/>')
    out.append(f'<rect x="{at(own) - 3:.1f}" y="{y - 42}" width="6" height="84" rx="3" fill="{c["ink"]}"/>')
    return out


def legend(c, words):
    out, x = [], LEFT
    for i, word in enumerate(words[:4]):
        mark = (
            f'<rect x="{x}" y="29" width="14" height="14" rx="3" fill="{c["soft"]}"/>',
            f'<circle cx="{x + 9}" cy="36" r="7.5" fill="none" stroke="{c["soft"]}" stroke-width="4"/>',
            f'<circle cx="{x + 10}" cy="36" r="10" fill="{RED}"/>',
            f'<rect x="{x + 6}" y="22" width="6" height="28" rx="3" fill="{c["ink"]}"/>',
        )[i]
        out += [mark, text(word, 23, 600, x + 30, 44, c["ink"])]
        x += letters(word, 23, 600, tracking=-0.01)[1] + 72
    return out


def chart(language, theme):
    c, words, dice = THEMES[theme], CHART_WORDS[language], random.Random(SEED)
    opacity = 0.3 if theme == "light" else 0.5
    out = grid(c) + one_for_all(c, words)
    for i, (names, typing, cups, slaps) in enumerate(SURFACES):
        y = TOP + ROW * i + ROW / 2
        out.append(text(names[language == "zh"], 27, 700, 36, y + 9, c["ink"]))
        out.append(simulated(cups, CUPS, y, c["soft"], opacity, dice))
        out.append(simulated(slaps, SLAPS, y, RED, opacity, dice))
        out += measured(typing, cups, slaps, y, c)
    note = words[5].format(SIMULATED * 2 * len(SURFACES), SEED)
    out += [*legend(c, words), text(note, 21, 500, LEFT, BOTTOM + 78, c["soft"])]
    save(f"force-{language}-{theme}", 1280, BOTTOM + 98, "".join(out))


for language in CHART_WORDS:
    for theme in THEMES:
        chart(language, theme)
