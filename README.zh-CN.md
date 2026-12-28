<img src="design/icon.png" width="128" alt="红色巴掌印">

# Swollen Hand（手肿了）

**拍一下桌子，开始跟 AI 说话。**

[English](README.md)

MacBook 能感觉到它底下的桌子。Swollen Hand 等你拍一下，就替你按下所选 AI 软件的听写快捷键。拍一下开始说，再拍一下结束。

- **只有一个动作**：拍一下做一件事，做什么你来选。
- **按你的手劲来**：用力打字 10 秒，再拍 5 下，它会推荐多重才算拍。不满意就自己拖。
- **有快捷键的软件都能用**：默认是 ChatGPT，也可以选 Claude、Antigravity、Skydive，或者自己录一个。
- **有音效**：科幻启动、橡皮鸭、大锣、猫惨叫，也可以用自己的文件，或者关掉。
- **算卡路里**：真的算，但真的不多，大约拍 285 下才抵一颗花生。

| 拍一下打开 | 快捷键 | 真机试过 |
|---|---|---|
| ChatGPT 听写 | ⇧⌘D | 试过 |
| Claude 听写 | ⌘D | 还没有 |
| Antigravity 听写 | ⌃M | 还没有 |
| Skydive | ⌃空格 | 还没有 |

## 怎么用

需要下面表里能用的 Mac、macOS 15 或更新，编译要 Xcode 26 或更新。

```bash
./build.sh && open "Swollen Hand.app"
```

系统会要「辅助功能」权限，有了它才能替你按快捷键。

窗口在 macOS 26 及以后是 Liquid Glass，在 macOS 15 上是磨砂效果。

## 哪些 Mac 能用

要有内置运动传感器的 MacBook。简单说：**MacBook Pro 从 2021 年底那代开始，MacBook Air 从 2022 年开始。** 苹果没有公开说明这个传感器，下面来自我们自己的测试，以及别人在其他项目里的实测反馈。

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

想知道自己的能不能用，运行这一行。显示 `1` 或更大就有传感器，`0` 就没有。

```bash
ioreg -c AppleSPUHIDDevice -r -d1 | grep -c '"PrimaryUsage" = 3$'
```

实测来源：[spank](https://github.com/taigrr/spank)、[apple-silicon-accelerometer](https://github.com/olvvier/apple-silicon-accelerometer)、[mactap-app](https://github.com/jaskirat1616/mactap-app)、[keytremor](https://github.com/ds-kimi/keytremor)、[touchmac](https://github.com/SuzalShrestha/touchmac)。

## 隐私

桌子的震动能推测出你打了什么字，所以原始震动从不保存。它只记你的设置、每天拍了几下、多少卡路里；如果你选了自己的音效，还会存一份那个文件。它不联网。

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

巴掌印只有一张原图。`python3 design/make_assets.py design/hand.png` 会用它生成 App 图标、菜单栏图标和窗口里的图。四种音效由 `python3 design/make_sounds.py` 合成。

## 手肿了？

名字是玩笑，这一节不是，链接也都是真的。

**你拍太重了。** 桌子没做错什么。点菜单栏的小手 →「调整力度」，把红线往左拖，用指尖敲就行。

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

[mayo-bruise]: https://www.mayoclinic.org/zh-hans/first-aid/first-aid-bruise/basics/art-20056663
[mayo-broken]: https://www.mayoclinic.org/zh-hans/diseases-conditions/broken-hand/symptoms-causes/syc-20450240
[auh]: https://www.auh.org.tw/NewsInfo/HealthEducationInfo?docid=1452
[nhs]: https://www.nhs.uk/symptoms/hand-pain/pain-in-the-back-of-the-hand/
[cleveland]: https://health.clevelandclinic.org/when-to-seek-help-for-your-hand-wrist-or-elbow-pain
