"""Draws the waiting room of the README: README_FONTS=<folder> python3 design/make_hospital.py

English readers also get a bill and Chinese readers a note asking for sick leave. The cards show names in our own type,
because the hospitals do not lend out their logos.
"""

import base64
import io

from lettering import letters, save, text
from PIL import Image

RED, INK, SOFT = "#e23122", "#17181a", "#5d6066"
# Three American and three Chinese hospitals: what is done to the hand there, and the name in both languages.
HOSPITALS = {
    "hss": ("ice", {"en": "HSS, New York", "zh": "HSS 特种外科医院"}),
    "nyu": ("plaster", {"en": "NYU Langone", "zh": "NYU Langone"}),
    "mayo": ("cast", {"en": "Mayo Clinic", "zh": "Mayo Clinic"}),
    "jishuitan": ("xray", {"en": "Jishuitan, Beijing", "zh": "北京积水潭医院"}),
    "shanghai-sixth": ("raise", {"en": "Shanghai Sixth", "zh": "上海市第六人民医院"}),
    "huashan": ("bed", {"en": "Huashan, Shanghai", "zh": "复旦大学附属华山医院"}),
}
# What keeps you waiting in America, and in China.
WAIT = {"en": ("Out of network", "999 ahead of you"), "zh": ("保险不赔", "前面 999 人")}
THEMES = {
    "light": {"ink": INK, "soft": SOFT, "tile": "#eef0f2", "white": "#ffffff", "edge": "#cfd3d8"},
    "dark": {"ink": "#f4f5f6", "soft": "#a3a7ae", "tile": "#161b22", "white": "#f4f5f6", "edge": "#8f959d"},
}
BILL = (
    ("1 × desk, slapped", 0),
    ("1 × ice, in a paper cup", 312),
    ("1 × “have you tried typing?”", 1450),
    ("1 × looking at your hand", 2900),
)


def red_hand():
    """The hand of the app as a small picture, and its size."""
    hand = Image.open("Resources/Hand.png").convert("RGBA")
    hand = hand.crop(hand.getbbox())
    hand.thumbnail((250, 250), Image.LANCZOS)
    file = io.BytesIO()
    hand.quantize(128, method=Image.Quantize.FASTOCTREE).save(file, "PNG", optimize=True)
    return base64.b64encode(file.getvalue()).decode(), *hand.size


def treatment(kind, c):
    """What lies on the hand, which is 250 high around 0, 0. White and gray only: the hand is the one thing in red."""
    white, edge = c["white"], c["edge"]
    if kind == "ice":
        flake = (
            f'<path d="M0-26V26M-22-13L22 13M-22 13L22-13" stroke="{edge}" stroke-width="7" stroke-linecap="round"/>'
        )
        bag = f'<rect x="-74" y="-46" width="148" height="92" rx="26" fill="{white}"/>'
        return f'<g transform="translate(6 34) rotate(-9)">{bag}{flake}</g>'
    if kind == "plaster":
        dots = "".join(f'<circle cx="{x}" cy="{y}" r="4" fill="{edge}"/>' for x in (-13, 0, 13) for y in (-11, 0, 11))
        strip = f'<rect x="-92" y="-27" width="184" height="54" rx="27" fill="{white}"/>'
        return f'<g transform="translate(4 34) rotate(-32)">{strip}{dots}</g>'
    if kind == "cast":
        return "".join(
            f'<rect x="-86" y="{y}" width="172" height="32" rx="16" fill="{white}" stroke="{edge}" stroke-width="3" '
            f'transform="rotate({turn} 0 {y})"/>'
            for y, turn in ((14, -7), (40, 6), (66, -5), (92, 4))
        )
    if kind == "xray":
        bones = "M-49-83L-12 30M0-103L6 28M47-83L24 34M94-37L40 46M-103 8L-20 66"
        return f'<path d="{bones}" stroke="{white}" stroke-width="9" stroke-linecap="round" stroke-dasharray="26 15"/>'
    if kind == "raise":
        arrow = "M0 92V-4M-36 32L0-4L36 32"
        return (
            f'<path d="{arrow}" fill="none" stroke="{white}" stroke-width="16" '
            'stroke-linecap="round" stroke-linejoin="round"/>'
        )
    blanket = "M-122 30q61-24 122 0t122 0V106a24 24 0 0 1-24 24H-98a24 24 0 0 1-24-24Z"
    fold = f'<path d="M-122 62q61-24 122 0t122 0" fill="none" stroke="{edge}" stroke-width="4"/>'
    return f'<path d="{blanket}" fill="{white}"/>{fold}'


def card(hospital, language, theme):
    kind, names = HOSPITALS[hospital]
    c, name = THEMES[theme], names[language]
    wait = WAIT[language][list(HOSPITALS).index(hospital) // 3]
    picture, wide, high = red_hand()
    size = min(40, 40 * 480 / letters(name, 40, 700, tracking=-0.01)[1])
    out = [
        f'<rect width="540" height="400" rx="36" fill="{c["tile"]}"/>',
        f'<g transform="translate(270 152) scale(.82)"><image x="{-wide / 2}" y="{-high / 2}" width="{wide}" '
        f'height="{high}" href="data:image/png;base64,{picture}"/>{treatment(kind, c)}</g>',
        text(name, size, 700, 270, 322, c["ink"], "middle"),
        text(wait, 26, 500, 270, 364, c["soft"], "middle"),
    ]
    save(f"hospital-{hospital}-{language}-{theme}", 540, 400, "".join(out))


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
    save("bill-en", 1280, 470, "".join(out))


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
    save("leave-zh", 1280, 500, "".join(out))


def main():
    for hospital in HOSPITALS:
        for language in WAIT:
            for theme in THEMES:
                card(hospital, language, theme)
    bill()
    leave()


if __name__ == "__main__":
    main()
