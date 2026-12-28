# Contributing

Issues and pull requests are welcome in English or Chinese. 中文提 issue 和 PR 都可以。

**The most useful thing you can send** is whether your Mac feels a slap: open an issue with the model, the chip and the
macOS version. For anything bigger than a fix, please open an issue first. The app does one thing, and should stay small.

## Check your change

```bash
brew install swiftlint ruff  # the tests need the whole of Xcode as well
Scripts/check.sh --fix
```

This lays out the files, checks the rules below and runs the tests. It has to end with `All checks passed`.
After every push, GitHub also installs the app from scratch on macOS 15 and 26.

| Rule | Limit |
|---|---|
| Line | 120 characters, 4 spaces of indent |
| File | 400 lines, named after a type in it |
| Name | At least two letters, except `x`, `y`, `i` and a few more in `.swiftlint.yml` |
| Function | 50 lines or statements, complexity 10, 5 parameters (7 in Python) |
| Type | One `///` line that says what it is for |
| Comments | Only for what the code cannot say: why, not what |
| Spelling | American, as in Apple's own names |
| Warnings | None: a warning fails the check |

Every fix or feature comes with a test. The app has no dependencies and makes no network connections, and must never
save raw motion, because that can give away what is typed.

## Where things are

`Sources` and `Tests` are where Swift looks for code, with a capital as Apple's tools write them. The other folders follow
suit, except `docs`, a name that GitHub knows.

| Folder | Holds |
|---|---|
| `Sources/SwollenHand/App` | Start, the menu bar icon, windows, languages |
| `Sources/SwollenHand/Sensing` | The motion sensor, what counts as a slap, how hard, how many |
| `Sources/SwollenHand/Dictation` | Which app and shortcut, pressing it, sending, sounds |
| `Sources/SwollenHand/Calibration` | The guide that learns a desk |
| `Sources/SwollenHand/Panel` | The panel under the menu bar icon |
| `Sources/SwollenHand/Design` | Colors, glass, buttons, the hand |
| `Tests/SwollenHandTests` | One file of tests for each part, and what they share in `Helpers` |
| `Resources` | Icons, sounds, the Chinese text |
| `Artwork` | Scripts that draw the pictures, and what they start from |
| `Scripts` | Build the app, check a change, publish both languages |
| `docs` | The pictures of the README |

## Text

The code has the English text, `Resources/zh-Hans.lproj` the Chinese. A test fails if either is missing.

`README.md` and `README.zh-CN.md` say the same, so change both. GitHub can show only one of them on the home page, which is
why the branch `zh` exists: `Scripts/publish.sh` pushes `main` and makes `zh` from it. Never commit to `zh`.

## Pictures

Run these from the top folder.

| Command | Makes |
|---|---|
| `python3 Artwork/make_assets.py` | The app icon, the menu bar icon and the hand in the windows |
| `python3 Artwork/make_hero.py` | The moving titles |
| `python3 Artwork/make_switch.py` | The language switch |
| `python3 Artwork/make_chart.py` | The chart of forces |
| `python3 Artwork/make_hospital.py` | The hospital cards |

The last four need the open fonts Inter and Noto Sans SC; `Artwork/lettering.py` says where to put them.
