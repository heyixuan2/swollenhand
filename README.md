<picture><source media="(prefers-color-scheme: dark)" srcset="docs/hero-dark.svg"><img src="docs/hero-light.svg" width="100%" alt="Swollen Hand. A red hand slaps the desk, the letters jump, and the desk line turns into a voice. Slap your desk. Talk to your AI."></picture>

<details name="lang">
<summary><b>中文</b></summary>
<br>

**拍一下桌子，开始跟 AI 说话。再拍一下，说完了。** 反正快捷键你也记不住。

<table>
<tr>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/panel-zh-dark.webp"><img src="docs/panel-zh-light.webp" width="100%" alt="菜单：拖动长条决定多重才算拍，显示今天拍了几下，选择打开哪个软件"></picture></td>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/guide-zh-dark.webp"><img src="docs/guide-zh-light.webp" width="100%" alt="校准：用力打字直到键盘变红，再拍五下桌子"></picture></td>
</tr>
<tr>
<td align="center"><b>就这一个菜单</b><br>红条决定多重才算动手</td>
<td align="center"><b>20 秒摸清你的手劲</b><br>先带着怒气打字，再给桌子 5 下</td>
</tr>
</table>

## 手肿了去哪看

美国三家，中国三家，都没同意出现在这里。**每张卡点进去都是真的。**

<table>
<tr>
<td width="33%"><a href="https://www.hss.edu/health-library/conditions-and-treatments/list/hand-pain"><img src="docs/card-zh-1.svg" width="100%" alt="HSS 特种外科医院，手痛，英文"></a></td>
<td width="33%"><a href="https://nyulangone.org/care-services/hand-center"><img src="docs/card-zh-2.svg" width="100%" alt="NYU Langone，手外科中心，英文"></a></td>
<td width="33%"><a href="https://www.mayoclinic.org/zh-hans/diseases-conditions/broken-hand/symptoms-causes/syc-20450240"><img src="docs/card-zh-3.svg" width="100%" alt="Mayo Clinic，手部骨折，中文"></a></td>
</tr>
<tr>
<td width="33%"><a href="https://www.jst-hosp.com.cn/Html/Departments/Main/Index_187.html"><img src="docs/card-zh-4.svg" width="100%" alt="北京积水潭医院，手外科"></a></td>
<td width="33%"><a href="https://www.6thhosp.com/Content/Depart/76"><img src="docs/card-zh-5.svg" width="100%" alt="上海市第六人民医院，骨科"></a></td>
<td width="33%"><a href="https://www.huashan.org.cn/info/4861/217391.htm"><img src="docs/card-zh-6.svg" width="100%" alt="复旦大学附属华山医院，手外科"></a></td>
</tr>
</table>

<img src="docs/leave.svg" width="100%" alt="一张请假条。尊敬的老板：本人因跟 AI 说话时用力过猛，右手已肿，特申请休息三天。休息期间，代码由 AI 写，AI 由左手管。申请人：你（左手代签）。老板盖章：已阅，先把需求改完。">

**这段不是玩笑。** 怀疑骨折、手发麻、手指动不利索（[Mayo Clinic][zh-broken]），或者淤伤附近发凉、发白、没力气（[Kaiser][kaiser]），马上去医院。只是疼：别拍了，摘下戒指（[NewYork-Presbyterian][nyp]），隔着布冰敷，每次不超过 20 分钟，把手抬到高过心脏，三天还疼就去看医生（[Mayo Clinic][zh-bruise]）。

<sub>不是医疗建议。这些医院和本项目没有任何关系，也没有哪家建议过你拍桌子。</sub>

## 多重才算动手

在沙发上放个杯子，震动比在石桌上拍一巴掌还大。所有桌子共用一条线，12 次放杯子有 6 次被当成拍桌子；**先花 20 秒认识你的桌子，一次都没有。**

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/force-zh-dark.svg"><img src="docs/force-zh-light.svg" width="100%" alt="四种材质上的力度，单位 g。打字都在 0.13 以下；拍石材是 0.25 到 0.38，拍沙发是 1.6 到 1.9，而在沙发上放杯子就有 0.43 到 0.64。所有材质共用能认出每一拍的 0.25 g，12 次放杯子会有 6 次被当成拍桌子；每种材质用自己的线，一次都没有。实测点周围的浅色点是模拟的。"></picture>

<sub>实心点是实测：一个人，一台 MacBook Pro，线也是用这几下算的。浅色点是模拟的，因为手真的肿了。</sub>

## 怎么用

要一台 2021 年底以后的 MacBook Pro 或 2022 年以后的 MacBook Air，macOS 15，Xcode 26，和一张你不太喜欢的桌子。

```bash
./build.sh && open "Swollen Hand.app"
```

系统要「辅助功能」权限时，点允许，它才能替你按快捷键。ChatGPT 和 Claude 拍过，Antigravity 和 Skydive 还没有，其他软件自己录一个快捷键。它完全不联网。

<details>
<summary>我的 Mac 行不行</summary>
<br>

显示 `1` 或更大就行，`0` 就是心如止水：

```bash
ioreg -c AppleSPUHIDDevice -r -d1 | grep -c '"PrimaryUsage" = 3$'
```

苹果没有公开说明这个传感器，下面来自我们自己的测试，以及别人在其他项目里的实测反馈。

| 机型 | 能不能用 |
|---|---|
| 14、16 寸 MacBook Pro，M1 Pro 或 M1 Max（2021） | 有人实测能用 |
| MacBook Pro，M2 Pro 或 M2 Max（2023） | 能用：在 M2 Max、macOS 27.2 上亲测 |
| MacBook Pro，M3 Pro 或 M5 | 有人实测能用 |
| MacBook Air，M2（2022）和 M5 | 有人实测能用 |
| M3、M4 的 MacBook Air，13 寸 M2 MacBook Pro，M4 的 MacBook Pro | 多半可以，但没找到实测 |
| 2020 年的 M1 MacBook Air、13 寸 M1 MacBook Pro | 不能 |
| MacBook Neo | 不能 |
| iMac、Mac mini、Mac Studio、Mac Pro | 不能 |
| 所有 Intel 芯片的 Mac | 不能 |

M1 Pro 和 M1 Max 建议用 macOS 27：有项目反馈，更早的系统在这两款上只让管理员读传感器，而这个 App 不会去要管理员权限。

实测来源：[spank](https://github.com/taigrr/spank)、[apple-silicon-accelerometer](https://github.com/olvvier/apple-silicon-accelerometer)、[mactap-app](https://github.com/jaskirat1616/mactap-app)、[keytremor](https://github.com/ds-kimi/keytremor)、[touchmac](https://github.com/SuzalShrestha/touchmac)。

</details>

<details>
<summary>它会读什么，存什么</summary>
<br>

桌子的震动能推测出你打了什么字，所以原始震动从不保存。它只存你的设置、每天的次数和卡路里，还有你自己选的音效。它会问系统那个 App 是不是在录音，自己从不打开麦克风。打开「说完自动发送」后，它会读你正在听写的输入框，只为了知道字写完了没有，内容从不保存。

</details>

想改代码，看 [CONTRIBUTING.md](CONTRIBUTING.md)。许可证是 [MIT](LICENSE)，手请自己保管好。

</details>

<details name="lang" open>
<summary><b>English</b></summary>
<br>

**Slap your desk and talk to your AI. Slap it again and you are done.** You never remembered the shortcut anyway.

<table>
<tr>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/panel-en-dark.webp"><img src="docs/panel-en-light.webp" width="100%" alt="The panel: a bar to drag how hard a slap has to be, today's slaps, and what to open"></picture></td>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/guide-en-dark.webp"><img src="docs/guide-en-light.webp" width="100%" alt="The guide: type hard until the keyboard is red, then slap the desk five times"></picture></td>
</tr>
<tr>
<td align="center"><b>One panel.</b><br>The red bar decides what counts as violence.</td>
<td align="center"><b>It studies you for 20 seconds.</b><br>Type like the build is broken. Then hit the desk five times.</td>
</tr>
</table>

## Where to take your hand

Three in America, three in China. None of them agreed to this. **Every card opens a real page.**

<table>
<tr>
<td width="33%"><a href="https://www.hss.edu/health-library/conditions-and-treatments/list/hand-pain"><img src="docs/card-en-1.svg" width="100%" alt="HSS, New York. Hand pain"></a></td>
<td width="33%"><a href="https://nyulangone.org/care-services/hand-center"><img src="docs/card-en-2.svg" width="100%" alt="NYU Langone. Hand Center"></a></td>
<td width="33%"><a href="https://www.mayoclinic.org/diseases-conditions/broken-hand/symptoms-causes/syc-20450240"><img src="docs/card-en-3.svg" width="100%" alt="Mayo Clinic. Broken hand"></a></td>
</tr>
<tr>
<td width="33%"><a href="https://www.jst-hosp.com.cn/Html/Departments/Main/Index_187.html"><img src="docs/card-en-4.svg" width="100%" alt="Jishuitan, Beijing. Hand surgery, in Chinese"></a></td>
<td width="33%"><a href="https://www.6thhosp.com/Content/Depart/76"><img src="docs/card-en-5.svg" width="100%" alt="Shanghai Sixth People's Hospital. Orthopedics, in Chinese"></a></td>
<td width="33%"><a href="https://www.huashan.org.cn/info/4861/217391.htm"><img src="docs/card-en-6.svg" width="100%" alt="Huashan, Shanghai. Hand surgery, in Chinese"></a></td>
</tr>
</table>

<img src="docs/bill.svg" width="100%" alt="An itemized statement for a patient called You. One desk, slapped: $0. Ice in a paper cup: $312. “Have you tried typing?”: $1,450. Looking at your hand: $2,900. You owe $4,662. Stamped: desk not covered.">

**Not a joke.** Get medical care now if it might be broken, is numb, or your fingers have trouble moving ([Mayo Clinic][broken]), or if the area near a bruise is cold, pale or weak ([Kaiser][kaiser]). Just sore? Stop slapping and take your rings off ([NewYork-Presbyterian][nyp]). Ice it through a cloth for up to 20 minutes at a time, keep it above your heart, and see a doctor if it still hurts after three days ([Mayo Clinic][bruise]).

<sub>Not medical advice. These hospitals have nothing to do with this project, and none of them has ever recommended slapping a desk.</sub>

## How hard is too hard

A cup put down on a sofa shakes a Mac harder than a slap on stone. With one setting for every desk, 6 of 12 cups counted as slaps. **Give it 20 seconds to learn your desk, and none did.**

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/force-en-dark.svg"><img src="docs/force-en-light.svg" width="100%" alt="Chart of forces in g on four surfaces. Typing stays below 0.13 g everywhere. Slaps reach 0.25 to 0.38 g on stone and 1.6 to 1.9 g on a sofa, where putting a cup down already gives 0.43 to 0.64 g. One setting low enough for every slap, 0.25 g, would take 6 of 12 cups for slaps. A setting for each surface takes none. Faded points around the measured ones are simulated."></picture>

<sub>Solid points are measured: one person, one MacBook Pro, and the settings come from these same slaps. Faded points are simulated, because the hand was swollen.</sub>

## Run it

You need a MacBook Pro from late 2021 or a MacBook Air from 2022, or newer, macOS 15, Xcode 26, and a desk you do not love.

```bash
./build.sh && open "Swollen Hand.app"
```

Allow Accessibility when macOS asks: that is how it presses the shortcut for you. ChatGPT and Claude have been slapped for real, Antigravity and Skydive not yet, and you can record a shortcut for anything else. It never goes online.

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

To change the code, see [CONTRIBUTING.md](CONTRIBUTING.md). The license is [MIT](LICENSE). The hand is yours to look after.

</details>

[broken]: https://www.mayoclinic.org/diseases-conditions/broken-hand/symptoms-causes/syc-20450240
[bruise]: https://www.mayoclinic.org/first-aid/first-aid-bruise/basics/art-20056663
[zh-broken]: https://www.mayoclinic.org/zh-hans/diseases-conditions/broken-hand/symptoms-causes/syc-20450240
[zh-bruise]: https://www.mayoclinic.org/zh-hans/first-aid/first-aid-bruise/basics/art-20056663
[kaiser]: https://healthy.kaiserpermanente.org/health-wellness/health-encyclopedia/he.hand-bruises-care-instructions.abq4797
[nyp]: https://www.nyp.org/healthlibrary/symptoms/finger-hand-and-wrist-injuries
