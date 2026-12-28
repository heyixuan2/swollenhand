<picture><source media="(prefers-color-scheme: dark)" srcset="docs/hero-en-dark.svg"><img src="docs/hero-en-light.svg" width="100%" alt="Swollen Hand. A red hand slaps the desk, the letters jump, and the desk line turns into a voice. Slap your desk. Talk to your AI."></picture>

<p align="center">
  <a href="#run-it">Run it</a> &nbsp;·&nbsp;
  <a href="#can-your-mac-feel-it">Can your Mac feel it?</a> &nbsp;·&nbsp;
  <a href="#you-slap-it-whispers">Sounds</a> &nbsp;·&nbsp;
  <a href="#swollen-hand">Is your hand OK?</a> &nbsp;·&nbsp;
  <a href="README.zh-CN.md">中文</a>
</p>

Your MacBook can feel the desk it sits on. Swollen Hand waits for a slap and presses the dictation shortcut of the AI app you chose. **Slap once and start talking. Slap again to stop.** No key to find, no window to click, no hands on the keyboard.

<table>
<tr>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/panel-en-dark.webp"><img src="docs/panel-en-light.webp" width="100%" alt="The panel: a bar to drag how hard a slap has to be, today's slaps, and what to open"></picture></td>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/guide-en-dark.webp"><img src="docs/guide-en-light.webp" width="100%" alt="The guide: type hard until the keyboard is red, then slap the desk five times"></picture></td>
</tr>
<tr>
<td align="center"><b>One panel, no settings maze.</b><br>Drag the red bar to say how hard is hard enough.</td>
<td align="center"><b>It learns your slap in 20 seconds.</b><br>Type like you are angry, then slap five times.</td>
</tr>
</table>

<sub>The real app, fed with made-up slaps. It speaks English and Chinese: it follows your Mac, and one button in the panel switches.</sub>

## Every desk is different

Put a cup down on a sofa and the Mac shakes harder than when you slap a stone table. No single number works everywhere, so you calibrate once for each place and pick the place from the menu.

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/force-en-dark.svg"><img src="docs/force-en-light.svg" width="100%" alt="Chart of forces in g on four surfaces. Typing stays below 0.13 g everywhere. Slaps reach 0.25 to 0.38 g on stone and 1.6 to 1.9 g on a sofa, where putting a cup down already gives 0.43 to 0.64 g."></picture>

<sub>One person, one MacBook Pro, five slaps on each surface. The scale is logarithmic.</sub>

## What a slap opens

| | Shortcut it presses | Tried for real |
|---|---|---|
| **ChatGPT** dictation | ⇧⌘D | Yes |
| **Claude** dictation | ⌘D | Not yet |
| **Antigravity** dictation | ⌃M | Not yet |
| **Skydive** | ⌃Space | Not yet |
| **Anything else** | Record your own | |

## Slap, talk, slap, sent

Turn on **Send when I stop** and the second slap also presses ↩. It waits until your words are in the text box and have settled, so as not to cut you short. If no new words turn up, or you slap again while it waits, it sends nothing. It is off until you turn it on, and new: not yet tried with every app above.

## You slap, it whispers

Soft felt on wood, there the moment you slap, and an echo that opens behind it. **Up means talk, down means done,** so you never have to look. A quick run upwards means it is sent.

| <img src="docs/sound-touch.svg" width="150" alt="Waveforms of Light touch: the start and the end"> | <img src="docs/sound-open.svg" width="150" alt="Waveforms of Open air: the start and the end"> | <img src="docs/sound-night.svg" width="150" alt="Waveforms of Night: the start and the end"> | <img src="docs/sound-quick.svg" width="150" alt="Waveforms of Quick two: the start and the end"> | <img src="docs/sound-far.svg" width="150" alt="Waveforms of Far away: the start and the end"> |
|:---:|:---:|:---:|:---:|:---:|
| **Light touch**<br>Here and gone<br>[start](Resources/Sounds/touch-start.wav) · [end](Resources/Sounds/touch-end.wav) · [sent](Resources/Sounds/touch-send.wav) | **Open air**<br>Room to breathe<br>[start](Resources/Sounds/open-start.wav) · [end](Resources/Sounds/open-end.wav) · [sent](Resources/Sounds/open-send.wav) | **Night**<br>A little wistful<br>[start](Resources/Sounds/night-start.wav) · [end](Resources/Sounds/night-end.wav) · [sent](Resources/Sounds/night-send.wav) | **Quick two**<br>Crisp, then quiet<br>[start](Resources/Sounds/quick-start.wav) · [end](Resources/Sounds/quick-end.wav) · [sent](Resources/Sounds/quick-send.wav) | **Far away**<br>Mostly echo<br>[start](Resources/Sounds/far-start.wav) · [end](Resources/Sounds/far-end.wav) · [sent](Resources/Sounds/far-send.wav) |

Or bring your own: one file each for the start, the end and the sending, or silence.

It counts calories, too. About 285 slaps burn off one peanut.

## Run it

You need a Mac that [can feel a slap](#can-your-mac-feel-it), macOS 15 or later, and Xcode 26 or later to build it.

```bash
./build.sh && open "Swollen Hand.app"
```

macOS will ask for Accessibility permission. That is what lets the app press a shortcut for you.

The glass is Liquid Glass on macOS 26 and later, and frosted on macOS 15.

## Can your Mac feel it?

**MacBook Pro from late 2021, MacBook Air from 2022.** It takes the motion sensor built into those. To check yours, run this: `1` or more means yes, `0` means no.

```bash
ioreg -c AppleSPUHIDDevice -r -d1 | grep -c '"PrimaryUsage" = 3$'
```

<details>
<summary><b>The full list of Macs</b></summary>

Apple does not document this sensor, so the list comes from our own test and from reports by people who tried it in other projects.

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

Reports: [spank](https://github.com/taigrr/spank), [apple-silicon-accelerometer](https://github.com/olvvier/apple-silicon-accelerometer), [mactap-app](https://github.com/jaskirat1616/mactap-app), [keytremor](https://github.com/ds-kimi/keytremor), [touchmac](https://github.com/SuzalShrestha/touchmac).

</details>

## Privacy

Desk vibrations can give away what you type, so raw motion is never saved. The app keeps your settings, the slap and calorie count for each day, copies of your own sound files if you choose any, and nothing else. To tell a start from an end, it asks macOS whether the app is recording; it never opens the microphone itself. With **Send when I stop** on, it reads the text box you dictate into, only to see when your words have arrived; the text is never saved. It makes no network connections.

## Swollen hand?

<img src="docs/wristband-en.svg" width="100%" alt="A hospital wristband. Name: you. Complaint: swollen hand. Cause: talking to computers.">

The name is a joke. This section is not, and neither are the links.

**You are slapping too hard.** The desk does not need to be punished. Click the hand in the menu bar, drag the red bar to the left, and use your fingertips.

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

## Working on the code

Swift, with SwiftUI and AppKit and no other dependencies.

```bash
./check.sh --fix
```

That lays out the files, checks everything below and runs the tests. It needs SwiftLint (`brew install swiftlint`).

| Rule | Limit |
|---|---|
| Line | 120 characters, 4 spaces of indent (`swift format`) |
| File | 400 lines |
| Function | 50 lines, 5 parameters, complexity 10 |
| Warnings | None: a warning fails the check |

Text is written in English in the code, and `Resources/zh-Hans.lproj` holds the Chinese. A test fails if either is missing.

<details>
<summary><b>Where the pictures come from</b></summary>

| Command | Makes |
|---|---|
| `python3 design/make_assets.py design/hand.png` | The app icon, the menu bar icon and the mark in the windows, from one picture |
| `python3 design/make_hero.py` | The moving title of this page |
| `python3 design/make_pictures.py` | The chart, the sound pictures and the wristband |

The last two need two open fonts, Inter and Noto Sans SC; `design/lettering.py` says where to put them.

</details>

## License

[MIT](LICENSE). Use it, change it, sell it; just keep the copyright notice.

[mayo-bruise]: https://www.mayoclinic.org/first-aid/first-aid-bruise/basics/art-20056663
[mayo-broken]: https://www.mayoclinic.org/diseases-conditions/broken-hand/symptoms-causes/syc-20450240
[nhs]: https://www.nhs.uk/symptoms/hand-pain/pain-in-the-back-of-the-hand/
[cleveland]: https://health.clevelandclinic.org/when-to-seek-help-for-your-hand-wrist-or-elbow-pain
[kaiser]: https://healthy.kaiserpermanente.org/health-wellness/health-encyclopedia/he.hand-bruises-care-instructions.abq4797
