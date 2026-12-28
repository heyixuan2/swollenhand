"""Draws the waiting room of the README: README_FONTS=<folder> python3 design/make_hospital.py

English readers also get a bill and Chinese readers a note asking for sick leave. The cards show names in our own type,
because the hospitals do not lend out their logos.
"""

import base64
import io

from lettering import letters, save, text
from PIL import Image

RED = "#e23122"
INK, SOFT = "#17181a", "#5d6066"
# Three American and three Chinese hospitals: name, what the page is about, and what is being done to the hand.
CARDS = {
    "en": (
        ("HSS, New York", "Hand pain", "ice"),
        ("NYU Langone", "Hand Center", "plaster"),
        ("Mayo Clinic", "Broken hand", "cast"),
        ("Jishuitan, Beijing", "Hand surgery (in Chinese)", "xray"),
        ("Shanghai Sixth", "Orthopedics (in Chinese)", "raise"),
        ("Huashan, Shanghai", "Hand surgery (in Chinese)", "bed"),
    ),
    "zh": (
        ("HSS 特种外科医院", "手痛（英文）", "ice"),
        ("NYU Langone", "手外科中心（英文）", "plaster"),
        ("Mayo Clinic", "手部骨折（中文）", "cast"),
        ("北京积水潭医院", "手外科", "xray"),
        ("上海市第六人民医院", "骨科", "raise"),
        ("复旦大学附属华山医院", "手外科", "bed"),
    ),
}
# What keeps you waiting in America, and in China.
WAIT = {"en": ("OUT OF NETWORK", "999 AHEAD OF YOU"), "zh": ("保险不赔", "前面 999 人")}
BILL = (
    ("1 × desk, slapped", 0),
    ("1 × ice, in a paper cup", 312),
    ("1 × “have you tried typing?”", 1450),
    ("1 × looking at your hand", 2900),
)


def red_hand(tint=None):
    """The hand of the app, or its shadow in another color."""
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
        '<g transform="translate(6 30) rotate(-9)"><rect x="-76" y="-46" width="152" height="92" rx="24" '
        'fill="#8fd0f2" fill-opacity=".82" stroke="#fff" stroke-width="6"/>'
        '<path d="M0-28V28M-24-14L24 14M-24 14L24-14" '
        'stroke="#fff" '
        'stroke-width="8" stroke-linecap="round"/></g>',
    ),
    "xray": (
        '<rect x="-128" y="-128" width="256" height="256" rx="34" fill="#0f2233"/>'
        '<path d="M-128-64H128M-128 0H128M-128 64H128" stroke="#1c3b55" stroke-width="3"/>',
        '<path d="M-49-83L-12 30M0-103L6 28M47-83L24 34M94-37L40 46M-103 8L-20 66" stroke="#fff" stroke-width="9" '
        'stroke-dasharray="33 6" opacity=".9"/>'
        '<path d="M-104-104h30M-104-104v30M104-104h-30M104-104v30M-104 104h30M-104 104v-30M104 104h-30M104 104v-30" '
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
        '<g transform="translate(4 34) rotate(-32)"><rect x="-88" y="-27" width="176" height="54" rx="27" '
        'fill="#f0c08d" stroke="#fff" stroke-width="5"/><rect x="-28" y="-27" width="56" height="54" fill="#f9dcb8"/>'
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
    corner = WAIT[language][number // 3]
    behind, over = TREATMENTS[treatment]
    picture, wide, high = red_hand("#a9dcfb" if treatment == "xray" else None)
    if treatment == "xray":
        wide, high = wide * 0.88, high * 0.88
    size = min(44, 44 * 470 / letters(name, 44, 800, tracking=-0.01)[1])
    out = [
        '<rect x="3" y="3" width="534" height="474" rx="40" fill="#fff" stroke="#d3d7dc" stroke-width="3"/>',
        f'<path d="M43 3H497A40 40 0 0 1 537 43V84H3V43A40 40 0 0 1 43 3Z" fill="{RED}"/>',
        text(f"A0{number + 1}", 34, 800, 34, 55, "#fff"),
        text(corner, 22 if language == "en" else 28, 700, 506, 54, "#ffd9d5", "end"),
        f'<g transform="translate(270 234)">{behind}<g><animateTransform attributeName="transform" type="scale" '
        f'values="1;1.09;1;1.06;1;1" keyTimes="0;.12;.26;.38;.52;1" dur="1.6s" begin="{number * -0.23:.2f}s" '
        f'repeatCount="indefinite"/><image x="{-wide / 2}" y="{-high / 2}" width="{wide}" height="{high}" '
        f'href="data:image/png;base64,{picture}"/>{over if treatment in ("ice", "plaster", "cast") else ""}</g>'
        f"{over if treatment not in ('ice', 'plaster', 'cast') else ''}</g>",
        text(name, size, 800, 270, 415, "#17181a", "middle"),
        text(about, 25, 500, 270, 452, "#5d6066", "middle"),
    ]
    save(f"card-{language}-{number + 1}", 540, 480, "".join(out))


def stamp(words, x, y, turn, size):
    wide = letters(words, size, 800, tracking=-0.01)[1] + 44
    return (
        f'<g transform="translate({x} {y}) rotate({turn})" opacity=".85"><rect x="{-wide / 2:.0f}" y="{-size}" '
        f'width="{wide:.0f}" height="{size * 1.9:.0f}" rx="10" fill="none" stroke="{RED}" stroke-width="6"/>'
        f"{text(words, size, 800, 0, size * 0.32, RED, 'middle')}</g>"
    )


def paper(height):
    return (
        f'<rect x="3" y="3" width="1274" height="{height - 6}" rx="26" fill="#fff" stroke="#d3d7dc" stroke-width="3"/>'
    )


def bill():
    out = [
        paper(470),
        text("ITEMIZED STATEMENT", 34, 800, 56, 76, INK),
        text("PATIENT: YOU", 28, 600, 1224, 75, SOFT, "end"),
    ]
    out.append(f'<path d="M56 104H1224" stroke="{INK}" stroke-width="4"/>')
    for i, (what, price) in enumerate(BILL):
        y = 156 + i * 52
        out.append(text(what, 30, 500, 56, y, INK) + text(f"${price:,}.00", 30, 600, 1224, y, INK, "end"))
        end = 56 + letters(what, 30, 500, tracking=-0.01)[1] + 16
        begin = 1224 - letters(f"${price:,}.00", 30, 600, tracking=-0.01)[1] - 16
        out.append(
            f'<path d="M{end:.0f} {y - 3}H{begin:.0f}" stroke="#b9bec5" stroke-width="3" stroke-dasharray="3 9"/>'
        )
    out.append(f'<path d="M56 344H1224" stroke="{INK}" stroke-width="4"/>')
    out.append(
        text("YOU OWE", 48, 800, 56, 414, RED)
        + text(f"${sum(p for _, p in BILL):,}.00", 48, 800, 1224, 414, RED, "end")
    )
    out.append(stamp("DESK NOT COVERED", 640, 408, -4, 30))
    save("bill", 1280, 470, "".join(out))


def leave():
    out = [paper(500), text("请假条", 50, 800, 640, 84, INK, "middle")]
    out += [f'<path d="M64 {y}H1216" stroke="#f3c9c5" stroke-width="2"/>' for y in range(162, 460, 62)]
    for i, words in enumerate(
        (
            "尊敬的老板：",
            "本人因跟 AI 说话时用力过猛，右手已肿，特申请休息三天。",
            "休息期间，代码由 AI 写，AI 由左手管。望批准。",
        )
    ):
        out.append(text(words, 34, 500, 64 if i == 0 else 132, 148 + i * 62, INK))
    out.append(text("申请人：你（左手代签）", 34, 500, 1216, 396, INK, "end"))
    out.append(stamp("已阅，先把需求改完", 330, 404, -6, 40))
    save("leave", 1280, 500, "".join(out))


for language in CARDS:
    for number in range(len(CARDS[language])):
        card(language, number)
bill()
leave()
