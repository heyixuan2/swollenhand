"""Draws the waiting room of the README: README_FONTS=<folder> python3 design/make_hospital.py

English readers also get a bill and Chinese readers a note asking for sick leave. The cards show names in our own type,
because the hospitals do not lend out their logos. design/hospital has the hands: the one of the app, treated by an
image model.
"""

import base64
import functools
import io

from lettering import letters, save, text
from PIL import Image

RED, INK, SOFT = "#e23122", "#17181a", "#5d6066"
# Three American and three Chinese hospitals: which hand they get, and the name in both languages.
HOSPITALS = {
    "hss": ("ice", {"en": "HSS, New York", "zh": "HSS 特种外科医院"}),
    "nyu": ("plaster", {"en": "NYU Langone", "zh": "NYU Langone"}),
    "mayo": ("bandage", {"en": "Mayo Clinic", "zh": "Mayo Clinic"}),
    "jishuitan": ("xray", {"en": "Jishuitan, Beijing", "zh": "北京积水潭医院"}),
    "shanghai-sixth": ("splint", {"en": "Shanghai Sixth", "zh": "上海市第六人民医院"}),
    "huashan": ("bed", {"en": "Huashan, Shanghai", "zh": "复旦大学附属华山医院"}),
}
# What keeps you waiting in America, and in China.
WAIT = {"en": ("Out of network", "999 ahead of you"), "zh": ("保险不赔", "前面 999 人")}
THEMES = {
    "light": {"ink": INK, "soft": SOFT, "tile": "#f1f2f4"},
    "dark": {"ink": "#f4f5f6", "soft": "#a3a7ae", "tile": "#161b22"},
}
BILL = (
    ("1 × desk, slapped", 0),
    ("1 × ice, in a paper cup", 312),
    ("1 × “have you tried typing?”", 1450),
    ("1 × looking at your hand", 2900),
)


@functools.cache
def treated_hand(kind):
    """A picture of the hand as text, and its size."""
    hand = Image.open(f"design/hospital/{kind}.png")
    file = io.BytesIO()
    hand.save(file, "WEBP", quality=86, method=6)
    return base64.b64encode(file.getvalue()).decode(), *hand.size


def card(hospital, language, theme):
    kind, names = HOSPITALS[hospital]
    colors, name = THEMES[theme], names[language]
    wait = WAIT[language][list(HOSPITALS).index(hospital) // 3]
    picture, wide, high = treated_hand(kind)
    scale = 250 / max(wide, high)
    wide, high = wide * scale, high * scale
    size = min(40, 40 * 480 / letters(name, 40, 700, tracking=-0.01)[1])
    out = [
        f'<rect width="540" height="430" rx="36" fill="{colors["tile"]}"/>',
        f'<image x="{270 - wide / 2:.1f}" y="{164 - high / 2:.1f}" width="{wide:.1f}" height="{high:.1f}" '
        f'href="data:image/webp;base64,{picture}"/>',
        text(name, size, 700, 270, 350, colors["ink"], "middle"),
        text(wait, 26, 500, 270, 392, colors["soft"], "middle"),
    ]
    save(f"hospital-{hospital}-{language}-{theme}", 540, 430, "".join(out))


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
