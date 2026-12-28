"""Draws the language switch of the README: README_FONTS=<folder> python3 Artwork/make_switch.py"""

from lettering import save, text

# The chosen half and its text, the other text, and the track they lie on.
THEMES = {"light": ("#17181a", "#fff", "#5d6066", "#eceef1"), "dark": ("#f4f5f6", "#17181a", "#a5abb3", "#22272e")}
HALVES = {"en": ("English", 85), "zh": ("中文", 235)}


def draw(language, theme):
    chosen, on, off, track = THEMES[theme]
    left = 6 if language == "en" else 160
    out = [
        f'<rect width="320" height="72" rx="36" fill="{track}"/>',
        f'<rect x="{left}" y="6" width="154" height="60" rx="30" fill="{chosen}"/>',
    ]
    for name, (word, x) in HALVES.items():
        out.append(text(word, 30, 700, x, 47, on if name == language else off, "middle"))
    save(f"switch-{language}-{theme}", 320, 72, "".join(out))


def main():
    for language in HALVES:
        for theme in THEMES:
            draw(language, theme)


if __name__ == "__main__":
    main()
