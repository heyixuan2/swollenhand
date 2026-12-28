<picture><source media="(prefers-color-scheme: dark)" srcset="docs/hero-zh-dark.svg"><img src="docs/hero-zh-light.svg" width="100%" alt="Swollen Hand。一只红色的手拍在桌上，字母被震飞，桌面线变成了声波。拍一下桌子，开始跟 AI 说话。"></picture>

<p align="center">
  <a href="#怎么用">怎么用</a> &nbsp;·&nbsp;
  <a href="#你的-mac-感觉得到吗">你的 Mac 感觉得到吗</a> &nbsp;·&nbsp;
  <a href="#你拍得重它回得轻">音效</a> &nbsp;·&nbsp;
  <a href="#手肿了">手还好吗</a> &nbsp;·&nbsp;
  <a href="README.md">English</a>
</p>

MacBook 能感觉到它底下的桌子。Swollen Hand 等你拍一下，就替你按下所选 AI 软件的听写快捷键。**拍一下开始说，再拍一下结束。** 不用找快捷键，不用点窗口，手也不用放在键盘上。

<table>
<tr>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/panel-zh-dark.webp"><img src="docs/panel-zh-light.webp" width="100%" alt="菜单：拖动长条决定多重才算拍，显示今天拍了几下，选择打开哪个软件"></picture></td>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/guide-zh-dark.webp"><img src="docs/guide-zh-light.webp" width="100%" alt="校准：用力打字直到键盘变红，再拍五下桌子"></picture></td>
</tr>
<tr>
<td align="center"><b>只有一个菜单，没有设置迷宫</b><br>多重才算拍，拖一下红条就行</td>
<td align="center"><b>20 秒认识你的手劲</b><br>先带着怒气打字，再拍 5 下</td>
</tr>
</table>

<sub>画面是真实的 App，拍击是模拟的。界面有中文和英文，默认跟随系统，菜单里点一下就能切换。</sub>

## 每张桌子都不一样

在沙发上放个杯子，震动比在石桌上拍一巴掌还大。没有一个数字到处都管用，所以它先花 20 秒认识你的手劲。换了桌子，拖一下红条就行。

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/force-zh-dark.svg"><img src="docs/force-zh-light.svg" width="100%" alt="四种材质上的力度，单位 g。打字都在 0.13 以下；拍石材是 0.25 到 0.38，拍沙发是 1.6 到 1.9，而在沙发上放杯子就有 0.43 到 0.64。"></picture>

<sub>一个人、一台 MacBook Pro，每种材质拍 5 下。横轴是对数刻度。</sub>

## 拍一下打开什么

| | 替你按的快捷键 | 真机试过 |
|---|---|---|
| **ChatGPT** 听写 | ⇧⌘D | 试过 |
| **Claude** 听写 | ⌘D | 还没有 |
| **Antigravity** 听写 | ⌃M | 还没有 |
| **Skydive** | ⌃空格 | 还没有 |
| **其他软件** | 自己录一个 | |

## 拍一下，说，再拍一下，发走

打开**「说完自动发送」**，第二下会顺便替你按回车。它会等你的话写进输入框、不再变化才发，免得只发出半句。没等到新的字，或者你在它等的时候又拍了一下，就不发。这个开关默认是关的，刚做好，上面的软件还没有逐个试过。

## 你拍得重，它回得轻

软毡敲在木头上，一拍就响，后面跟着一层慢慢散开的回声。**往上是开始说，往下是说完了**，不用看屏幕。一串快速往上跑的音，就是已经发送。

| <img src="docs/sound-touch.svg" width="150" alt="「轻点」的波形：开始音和结束音"> | <img src="docs/sound-open.svg" width="150" alt="「开阔」的波形：开始音和结束音"> | <img src="docs/sound-night.svg" width="150" alt="「夜色」的波形：开始音和结束音"> | <img src="docs/sound-quick.svg" width="150" alt="「快两声」的波形：开始音和结束音"> | <img src="docs/sound-far.svg" width="150" alt="「远方」的波形：开始音和结束音"> |
|:---:|:---:|:---:|:---:|:---:|
| **轻点**<br>一碰就走<br>[开始](Resources/Sounds/touch-start.wav) · [结束](Resources/Sounds/touch-end.wav) · [发送](Resources/Sounds/touch-send.wav) | **开阔**<br>留一口气<br>[开始](Resources/Sounds/open-start.wav) · [结束](Resources/Sounds/open-end.wav) · [发送](Resources/Sounds/open-send.wav) | **夜色**<br>有点忧伤<br>[开始](Resources/Sounds/night-start.wav) · [结束](Resources/Sounds/night-end.wav) · [发送](Resources/Sounds/night-send.wav) | **快两声**<br>干净利落<br>[开始](Resources/Sounds/quick-start.wav) · [结束](Resources/Sounds/quick-end.wav) · [发送](Resources/Sounds/quick-send.wav) | **远方**<br>几乎全是回声<br>[开始](Resources/Sounds/far-start.wav) · [结束](Resources/Sounds/far-end.wav) · [发送](Resources/Sounds/far-send.wav) |

也可以用自己的声音：开始、结束、发送各选一个文件，或者全部关掉。

它还会算卡路里：大约拍 285 下，抵一颗花生。

## 怎么用

需要一台[感觉得到拍桌子](#你的-mac-感觉得到吗)的 Mac、macOS 15 或更新，编译要 Xcode 26 或更新。

```bash
./build.sh && open "Swollen Hand.app"
```

系统会要「辅助功能」权限，有了它才能替你按快捷键。

玻璃在 macOS 26 及以后是 Liquid Glass，在 macOS 15 上是磨砂效果。

## 你的 Mac 感觉得到吗

**MacBook Pro 从 2021 年底那代开始，MacBook Air 从 2022 年开始。** 靠的是它们内置的运动传感器。想知道自己的行不行，运行这一行：显示 `1` 或更大就行，`0` 就不行。

```bash
ioreg -c AppleSPUHIDDevice -r -d1 | grep -c '"PrimaryUsage" = 3$'
```

<details>
<summary><b>完整机型表</b></summary>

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

## 隐私

桌子的震动能推测出你打了什么字，所以原始震动从不保存。它只记你的设置、每天拍了几下、多少卡路里；如果你选了自己的音效，还会存一份那些文件。为了分清是开始还是结束，它会问系统那个 App 是不是正在录音，自己从不打开麦克风。打开「说完自动发送」后，它会读你正在听写的那个输入框，只为了知道字写完了没有，内容从不保存。它不联网。

## 手肿了？

<img src="docs/wristband-zh.svg" width="100%" alt="一条住院手环。姓名：你。主诉：手肿了。病因：跟电脑说话。">

名字是玩笑，这一节不是，链接也都是真的。

**你拍太重了。** 桌子没做错什么。点菜单栏的小手，把红条往左拖，用指尖敲就行。

**已经疼了的话**

- 先别拍了，让手休息。肿了就把戒指摘下来。（[NHS][nhs]）
- 用布包着冰袋冷敷，每次不超过 20 分钟。（[妙佑医疗国际][mayo-bruise]、[NHS][nhs]）
- 把手抬到高于心脏的位置。（[妙佑医疗国际][mayo-bruise]）
- 头两三天不要热敷，也不要泡热水澡。（[NHS][nhs]）

**出现下面的情况，别看 README 了，马上去医院**

- 怀疑骨折、手发麻，或者手指动起来困难（[妙佑医疗国际][mayo-broken]）
- 受伤时听到「咔」的一声，或者手变形、变色（[NHS][nhs]）
- 肿胀的同时，指尖发冷、发麻（[亞洲大學附屬醫院][auh]）

**找医生看看**：轻轻磕碰后过了三天还疼（[妙佑医疗国际][mayo-bruise]），或者你有糖尿病又手疼（[NHS][nhs]）。

**转诊名单**

| 机构 | 看什么 |
|---|---|
| 妙佑医疗国际（Mayo Clinic） | [淤伤：急救][mayo-bruise] |
| 妙佑医疗国际（Mayo Clinic） | [手部骨折：症状与病因][mayo-broken] |
| 亞洲大學附屬醫院（台中） | [急診：一般挫傷、扭傷、瘀傷之注意事項][auh] |
| 英国 NHS | [手背疼痛（英文）][nhs] |
| 克利夫兰诊所（Cleveland Clinic） | [手、手腕、手肘疼，什么时候该就医（英文）][cleveland] |

以上是对这些页面的概括，不是医疗建议。这些机构和本项目没有任何关系，也没有哪一家建议你拍桌子。

## 改代码

用 Swift 写的，界面是 SwiftUI 和 AppKit，没有其他依赖。

```bash
./check.sh --fix
```

它会先统一格式，再检查下面这些规则并跑测试。需要 SwiftLint（`brew install swiftlint`）。

| 规则 | 上限 |
|---|---|
| 每行 | 120 个字符，缩进 4 个空格（`swift format`） |
| 每个文件 | 400 行 |
| 每个函数 | 50 行、5 个参数、复杂度 10 |
| 警告 | 0 个，有警告就不通过 |

代码里的文字写英文，中文放在 `Resources/zh-Hans.lproj`。两边缺了哪一句，测试都会报错。

<details>
<summary><b>图片是怎么来的</b></summary>

| 命令 | 生成什么 |
|---|---|
| `python3 design/make_assets.py design/hand.png` | 用一张原图生成 App 图标、菜单栏图标和窗口里的图 |
| `python3 design/make_hero.py` | 这一页会动的标题 |
| `python3 design/make_pictures.py` | 力度图、音效波形和手环 |

后两个需要 Inter 和 Noto Sans SC 两种开源字体，放在哪里见 `design/lettering.py`。

</details>

## 许可证

[MIT](LICENSE)。随便用、随便改、拿去卖都行，保留版权声明就可以。

[mayo-bruise]: https://www.mayoclinic.org/zh-hans/first-aid/first-aid-bruise/basics/art-20056663
[mayo-broken]: https://www.mayoclinic.org/zh-hans/diseases-conditions/broken-hand/symptoms-causes/syc-20450240
[auh]: https://www.auh.org.tw/NewsInfo/HealthEducationInfo?docid=1452
[nhs]: https://www.nhs.uk/symptoms/hand-pain/pain-in-the-back-of-the-hand/
[cleveland]: https://health.clevelandclinic.org/when-to-seek-help-for-your-hand-wrist-or-elbow-pain
