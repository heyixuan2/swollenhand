"""Draws the hospital cards of the README: README_FONTS=<folder> python3 design/make_hospital.py

They show names in our own type, because the hospitals do not lend out their logos. design/hospital has the hands: the
one of the app, treated by an image model.
"""

import base64
import functools
import io

from lettering import letters, save, text
from PIL import Image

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
    "light": {"ink": "#17181a", "soft": "#5d6066", "tile": "#f1f2f4"},
    "dark": {"ink": "#f4f5f6", "soft": "#a3a7ae", "tile": "#161b22"},
}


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


def main():
    for hospital in HOSPITALS:
        for language in WAIT:
            for theme in THEMES:
                card(hospital, language, theme)


if __name__ == "__main__":
    main()
