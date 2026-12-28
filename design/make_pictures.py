"""Draws the other pictures of the README: README_FONTS=<folder> python3 design/make_pictures.py

The chart is made from one person's slaps on four surfaces. The hospital cards show names only, set in our own type:
Mayo Clinic asks for text links without its logo, and the NHS logo needs permission.
"""

import base64
import io
import random

from lettering import letters, line
from PIL import Image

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
        "One setting for every desk, {:.2f} g: {} of {} cups count as slaps",
    ),
    "zh": ("打字最重", "放下杯子或手机", "拍桌子", "这张桌子自己的线", "所有桌子共用一条线（{0:.2f} g）：{2} 次放杯子，{1} 次被当成拍桌子"),
}
BAND = {
    "en": (("NAME", "You"), ("COMPLAINT", "Swollen hand"), ("CAUSE", "Talking to computers")),
    "zh": (("姓名", "你"), ("主诉", "手肿了"), ("病因", "跟电脑说话")),
}


# Name, what the page is about, and what is being done to the hand.
CARDS = {
    "en": (
        ("Mayo Clinic", "Broken hand", "cast"),
        ("Cleveland Clinic", "When to get help", "xray"),
        ("NHS", "Pain in the back of the hand", "raise"),
        ("HSS", "Hand injuries and conditions", "ice"),
        ("Kaiser Permanente", "Hand bruises: care", "plaster"),
        ("NewYork-Presbyterian", "Check your symptoms", "bed"),
    ),
    "zh": (
        ("北京积水潭医院", "手外科", "ice"),
        ("上海华山医院", "手外科", "xray"),
        ("妙佑医疗国际", "手部骨折", "cast"),
        ("克利夫兰诊所", "什么时候该就医（英文）", "plaster"),
        ("英国 NHS", "手背疼（英文）", "raise"),
        ("纽约特种外科医院", "手部损伤（英文）", "bed"),
    ),
}
QUEUE = {"en": ("NEXT", "ROOM"), "zh": ("请就诊", "诊室")}


def save(name, width, height, body):
    with open(f"docs/{name}.svg", "w", encoding="utf-8") as file:
        file.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}">{body}</svg>\n')


def text(words, size, weight, x, y, colour, anchor="start"):
    return f'<path d="{line(words, size, weight, x, y, anchor)}" fill="{colour}"/>'


def own_setting(typing, slaps):
    """What the app would set, as in Strength.swift: three quarters of the way from the hardest key to the lightest slap."""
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


def chart(language, theme):
    """Every measurement there is, on an even scale."""
    c, words, chinese = THEMES[theme], CHART_WORDS[language], language == "zh"
    left, right, top, row = 236, 1226, 138, 100
    bottom, out = top + row * len(SURFACES), []

    def at(g):
        return left + (right - left) * g / 2

    for g in (0, 0.5, 1, 1.5, 2):
        out.append(f'<path d="M{at(g):.1f} {top - 6}V{bottom}" stroke="{c["grid"]}" stroke-width="2"/>')
        out.append(text(f"{g:g} g", 22, 500, at(g), bottom + 34, c["soft"], "middle"))
    # One setting for all desks has to be low enough for the lightest slap of them all.
    shared = min(g for _, _, _, slaps in SURFACES for g in slaps)
    cups = [g for _, _, cups, _ in SURFACES for g in cups]
    wrong = sum(g >= shared for g in cups)
    assert not any(g >= own_setting(typing, slaps) for _, typing, own, slaps in SURFACES for g in own)
    out.append(f'<path d="M{at(shared):.1f} {top - 28}V{bottom}" stroke="{c["ink"]}" stroke-width="3" stroke-dasharray="4 8"/>')
    out.append(text(words[4].format(shared, wrong, len(cups)), 23, 600, at(shared) + 14, top - 18, c["ink"]))
    for i, (names, typing, cups, slaps) in enumerate(SURFACES):
        y = top + row * i + row / 2
        out.append(text(names[chinese], 27, 700, 36, y + 9, c["ink"]))
        lifted = 21 if any(abs(at(typing) - at(g)) < 17 for g in cups) else 0
        out.append(f'<rect x="{at(typing) - 7:.1f}" y="{y - 7 - lifted}" width="14" height="14" rx="3" fill="{c["soft"]}"/>')
        out += [
            f'<circle cx="{x:.1f}" cy="{y + dy}" r="7.5" fill="{c["paper"]}" stroke="{c["soft"]}" stroke-width="4"/>'
            for x, dy in stacked(cups, at, 19)
        ]
        out += [f'<circle cx="{x:.1f}" cy="{y + dy}" r="10" fill="{RED}"/>' for x, dy in stacked(slaps, at, 21)]
        out.append(f'<rect x="{at(own_setting(typing, slaps)) - 3:.1f}" y="{y - 34}" width="6" height="68" rx="3" fill="{c["ink"]}"/>')
    x = left
    for i, word in enumerate(words[:4]):
        mark = (
            f'<rect x="{x}" y="29" width="14" height="14" rx="3" fill="{c["soft"]}"/>',
            f'<circle cx="{x + 9}" cy="36" r="7.5" fill="none" stroke="{c["soft"]}" stroke-width="4"/>',
            f'<circle cx="{x + 10}" cy="36" r="10" fill="{RED}"/>',
            f'<rect x="{x + 6}" y="22" width="6" height="28" rx="3" fill="{c["ink"]}"/>',
        )[i]
        out += [mark, text(word, 23, 600, x + 30, 44, c["ink"])]
        x += letters(word, 23, 600, tracking=-0.01)[1] + 72
    save(f"force-{language}-{theme}", 1280, bottom + 54, "".join(out))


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


def red_hand(tint=None):
    """The hand of the app, or its shadow in another colour."""
    hand = Image.open("Resources/Hand.png").convert("RGBA")
    hand = hand.crop(hand.getbbox())
    hand.thumbnail((250, 250), Image.LANCZOS)
    if tint:
        flat = Image.new("RGBA", hand.size, tint)
        flat.putalpha(hand.getchannel("A"))
        hand = flat
    file = io.BytesIO()
    hand.quantize(128, method=Image.Quantize.FASTOCTREE).save(file, "PNG", optimize=True)
    return base64.b64encode(file.getvalue()).decode(), *hand.size


# What goes behind and over the hand. The hand is 250 high at most, around 0, 0.
TREATMENTS = {
    "ice": (
        '<circle r="128" fill="#dff1fb"/>',
        '<g transform="translate(6 30) rotate(-9)"><rect x="-76" y="-46" width="152" height="92" rx="24" fill="#8fd0f2" '
        'fill-opacity=".82" stroke="#fff" stroke-width="6"/><path d="M0-28V28M-24-14L24 14M-24 14L24-14" stroke="#fff" '
        'stroke-width="8" stroke-linecap="round"/></g>',
    ),
    "xray": (
        '<rect x="-128" y="-128" width="256" height="256" rx="34" fill="#0f2233"/>'
        '<path d="M-128-64H128M-128 0H128M-128 64H128" stroke="#1c3b55" stroke-width="3"/>',
        '<path d="M-49-83L-12 30M0-103L6 28M47-83L24 34M94-37L40 46M-103 8L-20 66" stroke="#fff" stroke-width="9" '
        'stroke-dasharray="33 6" opacity=".9"/><path d="M-104-104h30M-104-104v30M104-104h-30M104-104v30M-104 104h30M-104 104v-30M104 104h-30M104 104v-30" '
        'fill="none" stroke="#7fc4ee" stroke-width="7" stroke-linecap="round"/>',
    ),
    "raise": (
        '<circle r="128" fill="#fdeceb"/>',
        "".join(
            f'<path d="M{x} 74v-46m-21 21l21-21l21 21" fill="none" stroke="#17181a" stroke-width="11" '
            'stroke-linecap="round" stroke-linejoin="round"/>'
            for x in (-152, 152)
        ),
    ),
    "cast": (
        '<circle r="128" fill="#eceef1"/>',
        "".join(
            f'<rect x="-84" y="{y}" width="168" height="34" rx="15" fill="#fff" stroke="#c9cdd3" stroke-width="4" '
            f'transform="rotate({turn} 0 {y})"/>'
            for y, turn in ((14, -7), (40, 6), (66, -5), (92, 4))
        ),
    ),
    "plaster": (
        '<circle r="128" fill="#fff3dc"/>',
        '<g transform="translate(4 34) rotate(-32)"><rect x="-88" y="-27" width="176" height="54" rx="27" fill="#f0c08d" '
        'stroke="#fff" stroke-width="5"/><rect x="-28" y="-27" width="56" height="54" fill="#f9dcb8"/>'
        + "".join(f'<circle cx="{x}" cy="{y}" r="4" fill="#c98f58"/>' for x in (-13, 0, 13) for y in (-11, 0, 11))
        + "</g>",
    ),
    "bed": (
        '<circle r="128" fill="#e4ebfb"/><rect x="-98" y="-34" width="196" height="92" rx="30" fill="#fff"/>',
        '<path d="M-118 34q59-26 118 0t118 0V104a26 26 0 0 1-26 26H-92a26 26 0 0 1-26-26Z" fill="#5f8df0"/>'
        '<path d="M-118 34q59-26 118 0t118 0v24q-59 26-118 0t-118 0Z" fill="#fff"/>',
    ),
}


def card(language, number):
    """A ticket from the machine in a waiting room, with a hand that throbs."""
    name, about, treatment = CARDS[language][number]
    call, room = QUEUE[language]
    behind, over = TREATMENTS[treatment]
    picture, wide, high = red_hand("#a9dcfb" if treatment == "xray" else None)
    if treatment == "xray":
        wide, high = wide * 0.88, high * 0.88
    size = min(44, 44 * 470 / letters(name, 44, 800, tracking=-0.01)[1])
    out = [
        '<rect x="3" y="3" width="534" height="474" rx="40" fill="#fff" stroke="#d3d7dc" stroke-width="3"/>',
        f'<path d="M43 3H497A40 40 0 0 1 537 43V84H3V43A40 40 0 0 1 43 3Z" fill="{RED}"/>',
        text(f"{call} A0{number + 1}", 30, 800, 34, 55, "#fff"),
        text(f"{room} {number + 1}", 26, 600, 506, 54, "#ffd9d5", "end"),
        f'<g transform="translate(270 234)">{behind}<g><animateTransform attributeName="transform" type="scale" '
        f'values="1;1.09;1;1.06;1;1" keyTimes="0;.12;.26;.38;.52;1" dur="1.6s" begin="{number * -0.23:.2f}s" '
        f'repeatCount="indefinite"/><image x="{-wide / 2}" y="{-high / 2}" width="{wide}" height="{high}" '
        f'href="data:image/png;base64,{picture}"/>{over if treatment in ("ice", "plaster", "cast") else ""}</g>'
        f'{over if treatment not in ("ice", "plaster", "cast") else ""}</g>',
        text(name, size, 800, 270, 415, "#17181a", "middle"),
        text(about, 25, 500, 270, 452, "#5d6066", "middle"),
    ]
    save(f"card-{language}-{number + 1}", 540, 480, "".join(out))


for language in CHART_WORDS:
    wristband(language)
    for number in range(len(CARDS[language])):
        card(language, number)
    for theme in THEMES:
        chart(language, theme)
