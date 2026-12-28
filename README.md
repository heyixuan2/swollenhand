<img src="design/icon.png" width="128" alt="A red slap mark">

# Swollen Hand

**Slap your desk. Talk to your AI.**

[中文](README.zh-CN.md)

Your MacBook can feel the desk it sits on. Swollen Hand listens for a slap and presses the dictation shortcut of the AI app you chose. Slap once and start talking. Slap again to stop.

- **One gesture.** One slap does one thing, and you pick which.
- **Fitted to you.** Type hard for ten seconds, slap five times, and it suggests how hard a slap has to be. Drag the line if you disagree.
- **Any app with a shortcut.** ChatGPT is the default. Claude, Antigravity and Skydive are ready to pick, or record your own.
- **Sounds.** A reactor starting up, a rubber duck, a gong or a very upset cat. Or your own file, or silence.
- **Calories.** It counts them. Slapping does not burn many: about 285 slaps to a peanut.

| Slap opens | Shortcut | Tried for real |
|---|---|---|
| ChatGPT dictation | ⇧⌘D | Yes |
| Claude dictation | ⌘D | Not yet |
| Antigravity dictation | ⌃M | Not yet |
| Skydive | ⌃Space | Not yet |

## Run it

You need a Mac from the list below, macOS 15 or later, and Xcode 26 or later to build it.

```bash
./build.sh && open "Swollen Hand.app"
```

macOS will ask for Accessibility permission, which is what lets the app press a shortcut for you. The app's own text is in Chinese for now.

The windows are Liquid Glass on macOS 26 and later, and frosted on macOS 15.

## Which Macs can feel a slap

It takes a MacBook with a built-in motion sensor. In short: **MacBook Pro from late 2021, MacBook Air from 2022.** Apple does not document this sensor, so the list comes from our own test and from reports by people who tried it in other projects.

| Mac | Does it work |
|---|---|
| MacBook Pro 14" and 16", M1 Pro or M1 Max (2021) | Reported working |
| MacBook Pro with M2 Pro or M2 Max (2023) | Works: tried on an M2 Max with macOS 27.2 |
| MacBook Pro with M3 Pro or M5 | Reported working |
| MacBook Air, M2 (2022) and M5 | Reported working |
| MacBook Air M3 and M4, MacBook Pro 13" M2, MacBook Pro M4 | Probably, but we found no report |
| MacBook Air M1 and MacBook Pro 13" M1 (2020) | No |
| MacBook Neo | No |
| iMac, Mac mini, Mac Studio, Mac Pro | No |
| Any Mac with an Intel chip | No |

On an M1 Pro or M1 Max, use macOS 27: one project reports that earlier versions only let an administrator read the sensor there, and this app never asks for that.

To check yours, run this. `1` or more means it has the sensor; `0` means it does not.

```bash
ioreg -c AppleSPUHIDDevice -r -d1 | grep -c '"PrimaryUsage" = 3$'
```

Reports: [spank](https://github.com/taigrr/spank), [apple-silicon-accelerometer](https://github.com/olvvier/apple-silicon-accelerometer), [mactap-app](https://github.com/jaskirat1616/mactap-app), [keytremor](https://github.com/ds-kimi/keytremor), [touchmac](https://github.com/SuzalShrestha/touchmac).

## Privacy

Desk vibrations can give away what you type, so raw motion is never saved. The app keeps your settings, the slap and calorie count for each day, a copy of your own sound file if you choose one, and nothing else. It makes no network connections.

## Working on the code

It is written in Swift, with SwiftUI and AppKit and no other dependencies.

```bash
./check.sh --fix
```

That lays out the files, then checks everything below and runs the tests. It needs SwiftLint (`brew install swiftlint`).

| Rule | Limit |
|---|---|
| Line | 120 characters, 4 spaces of indent (`swift format`) |
| File | 400 lines |
| Function | 50 lines, 5 parameters, complexity 10 |
| Warnings | None: a warning fails the check |

The slap mark is one picture. `python3 design/make_assets.py design/hand.png` makes the app icon, the menu bar icon and the mark in the windows from it. `python3 design/make_sounds.py` makes the four sounds.

## Swollen hand?

The name is a joke. This section is not, and neither are the links.

**You are slapping too hard.** The desk does not need to be punished. Click the hand in the menu bar → 调整力度 (adjust force), drag the line to the left, and use your fingertips.

**If it is already sore**

- Stop slapping and rest it. If it is swelling, take your rings off. ([NHS][nhs])
- Put something cold on it, wrapped in a cloth, for up to 20 minutes at a time. ([Mayo Clinic][mayo-bruise], [NHS][nhs], [Kaiser Permanente][kaiser])
- Keep it raised above your heart. ([Mayo Clinic][mayo-bruise], [Kaiser Permanente][kaiser])
- No heat packs or hot baths for the first two to three days. ([NHS][nhs])

**Close this README and get medical care now if**

- you think it might be broken, it is numb, or you have trouble moving your fingers ([Mayo Clinic][mayo-broken])
- you heard a snap, or your hand has changed shape or colour ([NHS][nhs])

**Get it checked if** it still hurts three days after a minor knock ([Mayo Clinic][mayo-bruise]), or if you have diabetes and your hand hurts ([NHS][nhs]).

**The referral list**

| Who | What to read |
|---|---|
| Mayo Clinic | [Bruise: First aid][mayo-bruise] |
| Mayo Clinic | [Broken hand: Symptoms and causes][mayo-broken] |
| NHS | [Pain in the back of the hand][nhs] |
| Cleveland Clinic | [When to get help for hand, wrist or elbow pain][cleveland] |
| Kaiser Permanente | [Hand bruises: Care instructions][kaiser] |

This is a summary of those pages, not medical advice. None of these institutions has anything to do with this project, and none of them has recommended slapping a desk.

[mayo-bruise]: https://www.mayoclinic.org/first-aid/first-aid-bruise/basics/art-20056663
[mayo-broken]: https://www.mayoclinic.org/diseases-conditions/broken-hand/symptoms-causes/syc-20450240
[nhs]: https://www.nhs.uk/symptoms/hand-pain/pain-in-the-back-of-the-hand/
[cleveland]: https://health.clevelandclinic.org/when-to-seek-help-for-your-hand-wrist-or-elbow-pain
[kaiser]: https://healthy.kaiserpermanente.org/health-wellness/health-encyclopedia/he.hand-bruises-care-instructions.abq4797
