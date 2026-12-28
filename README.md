<p align="right"><a href="https://github.com/heyixuan2/swollenhand/tree/zh#readme"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/switch-en-dark.svg"><img src="docs/switch-en-light.svg" width="160" alt="切换到中文"></picture></a></p>

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/hero-en-dark.svg"><img src="docs/hero-en-light.svg" width="100%" alt="Swollen Hand. A red hand slaps the desk, the letters jump, and the desk line turns into a voice. Slap your desk. Talk to your AI."></picture>

**Slap your desk and talk to your AI. Slap it again and you are done.** You never remembered the shortcut anyway.

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/panel-en-dark.webp"><img src="docs/panel-en-light.webp" width="49%" alt="The panel: a bar to drag how hard a slap has to be, today's slaps, and what to open"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/guide-en-dark.webp"><img src="docs/guide-en-light.webp" width="49%" alt="The guide: type hard until the keyboard is red, then slap the desk five times"></picture>
</p>

## Run it

Paste this to Codex, Claude Code or whoever writes your code these days:

```text
Install Swollen Hand on my Mac: https://github.com/heyixuan2/swollenhand
Follow AGENTS.md in that repository, and tell me what I have to click myself.
```

Or use your own hands, while they still work:

```bash
git clone https://github.com/heyixuan2/swollenhand && cd swollenhand
./build.sh /Applications && open "/Applications/Swollen Hand.app"
```

It takes a MacBook Pro from late 2021 or a MacBook Air from 2022, or newer, macOS 15, and Apple's free Command Line Tools (`xcode-select --install`). Allow Accessibility when macOS asks: that is how it presses the shortcut for you.

<details>
<summary>Can my Mac feel it?</summary>
<br>

`1` or more means yes, `0` means it is dead inside:

```bash
ioreg -c AppleSPUHIDDevice -r -d1 | grep -c '"PrimaryUsage" = 3$'
```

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

<details>
<summary>What it reads and keeps</summary>
<br>

Desk vibrations can give away what you type, so raw motion is never saved. The app keeps your settings, the slaps and calories of each day, and any sounds you choose. It asks macOS whether the other app is recording and never opens the microphone itself. With **Send when I stop** on, it reads the text box you dictate into, only to see when your words have arrived; the text is never saved.

</details>

## Where to take your hand

Three in America, three in China. None of them agreed to this. **Every card opens a real page.**

<p align="center">
<a href="https://www.hss.edu/health-library/conditions-and-treatments/list/hand-pain"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/hospital-hss-en-dark.svg"><img src="docs/hospital-hss-en-light.svg" width="32%" alt="HSS, New York. Hand pain"></picture></a>
<a href="https://nyulangone.org/care-services/hand-center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/hospital-nyu-en-dark.svg"><img src="docs/hospital-nyu-en-light.svg" width="32%" alt="NYU Langone. Hand Center"></picture></a>
<a href="https://www.mayoclinic.org/diseases-conditions/broken-hand/symptoms-causes/syc-20450240"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/hospital-mayo-en-dark.svg"><img src="docs/hospital-mayo-en-light.svg" width="32%" alt="Mayo Clinic. Broken hand"></picture></a>
<a href="https://www.jst-hosp.com.cn/Html/Departments/Main/Index_187.html"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/hospital-jishuitan-en-dark.svg"><img src="docs/hospital-jishuitan-en-light.svg" width="32%" alt="Jishuitan, Beijing. Hand surgery, in Chinese"></picture></a>
<a href="https://www.6thhosp.com/Content/Depart/76"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/hospital-shanghai-sixth-en-dark.svg"><img src="docs/hospital-shanghai-sixth-en-light.svg" width="32%" alt="Shanghai Sixth People's Hospital. Orthopedics, in Chinese"></picture></a>
<a href="https://www.huashan.org.cn/info/4861/217391.htm"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/hospital-huashan-en-dark.svg"><img src="docs/hospital-huashan-en-light.svg" width="32%" alt="Huashan, Shanghai. Hand surgery, in Chinese"></picture></a>
</p>

<img src="docs/bill-en.svg" width="100%" alt="An itemized statement for a patient called You. One desk, slapped: $0. Ice in a paper cup: $312. “Have you tried typing?”: $1,450. Looking at your hand: $2,900. You owe $4,662. Stamped: desk not covered.">

**Not a joke.** Get medical care now if it might be broken, is numb, or your fingers have trouble moving ([Mayo Clinic][broken]), or if the area near a bruise is cold, pale or weak ([Kaiser][kaiser]). Just sore? Stop slapping and take your rings off ([NewYork-Presbyterian][nyp]). Ice it through a cloth for up to 20 minutes at a time, keep it above your heart, and see a doctor if it still hurts after three days ([Mayo Clinic][bruise]).

## How hard is too hard

Every desk shakes differently: a cup put down on a sofa beats a slap on stone. **So the first time, type hard for 10 seconds and slap 5 times. It draws your trigger line, and only what crosses it counts as a slap.**

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/force-en-dark.svg"><img src="docs/force-en-light.svg" width="100%" alt="Chart of forces in g on four surfaces. Typing stays below 0.13 g everywhere. Slaps reach 0.25 to 0.38 g on stone and 1.6 to 1.9 g on a sofa, where putting a cup down already gives 0.43 to 0.64 g. Each surface has its own trigger line between the two. Faded points around the measured ones are simulated."></picture>

To change the code, see [CONTRIBUTING.md](CONTRIBUTING.md). The hand is yours to look after.

[broken]: https://www.mayoclinic.org/diseases-conditions/broken-hand/symptoms-causes/syc-20450240
[bruise]: https://www.mayoclinic.org/first-aid/first-aid-bruise/basics/art-20056663
[kaiser]: https://healthy.kaiserpermanente.org/health-wellness/health-encyclopedia/he.hand-bruises-care-instructions.abq4797
[nyp]: https://www.nyp.org/healthlibrary/symptoms/finger-hand-and-wrist-injuries
