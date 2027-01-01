# 折叠屏适配与验证

[五端计划](README.md) · [手机和电脑](IMPLEMENTATION.md) · [42 项控件清单](DEVICE-COVERAGE.md) · [折叠 UX 条目](UX.md#折叠屏)

## 现有应用怎样生效

使用 `OhosScaffold`、`OhosNavigationScaffold` 或整窗的 `OhosResponsiveBuilder` 的页面沿用原调用。折叠改变可用区域，手机仍按手机样式排版，电脑仍按电脑样式排版。按钮、输入框、列表、弹窗等不需要切换构造器或监听姿态。

- 保持 `OhosTheme` 或 `OhosThemeSwitcher` 在 `MaterialApp` 外面。这样 Navigator 上的菜单和浮层也能收到归一化的折痕。只在页面内部装主题，无法改变已经存在的上层 Navigator。
- 使用自建的全屏容器时，可在页面外层放一次 `OhosFoldLayout(child: page)`。它必须拿到整窗或扣除已知系统边距的约束。不要给每个按钮单独包一层。单个叶子控件不能移动外部固定坐标的父布局。
- 已有 `OhosAdaptivePanes` 继续传入 `list`、`detail`、`showDetail`。可直接用作没有其他导航栏、抽屉或悬浮按钮的 `OhosScaffold.body`。若使用自定义 `frameBuilder` 或页面上还有其他公共栏位，优先把整个框架放在同一可操作区域，避免任意工具栏跨折痕。
- Flutter OHOS 正常构建会从 [pubspec.yaml](../../pubspec.yaml) 注册随库发布的 [HarmonyFoldPlugin](../../ohos/src/main/ets/HarmonyFoldPlugin.ets)。升级后重新构建宿主以包含原生代码。没有第三方插件依赖。非鸿蒙平台仍可使用 Flutter 提供的窗口特征。

## 信号与布局

1. [窗口信号](../../lib/src/widgets/fold_source.dart)优先读取 Flutter [MediaQueryData.displayFeatures](https://api.flutter.dev/flutter/widgets/MediaQueryData/displayFeatures.html)。有效的折叠特征优先于原生补偿，包括明确的展平状态。挖孔不会被解释成折痕。
2. 部分 Flutter OHOS 引擎只上报挖孔。此时桥接层读取[鸿蒙 display](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-references/js-apis-display) 的折叠状态、折痕矩形和当前 Ability 主窗口，监听姿态、显示模式和窗口位置变化。比较屏幕 ID，扣除窗口原点，再由 [Dart 端](../../lib/src/widgets/fold_channel.dart)检查物理宽高并按设备像素比转换。仅接受贯穿本窗的有效折痕。异步请求只采用最后一次响应。
3. 状态未知、窗口尺寸失配、桥接不可用或没有可靠折痕时，沿用普通响应式布局。宽度只影响栅格和栏数。外屏、内屏、单屏、双屏、三屏的展平状态共用这套逻辑。三折叠的半折状态按系统报告的轴顺序解析。设备的实际轴序和旋转坐标仍需真机核对。
4. [页面容器](../../lib/src/widgets/ohos_fold_layout.dart)同步缩减约束和 `MediaQuery`，重算安全区、键盘、系统栏并移除已消费的折痕。保持控件挂载，避免复制编辑器、重新导航或按姿态重建控制器。

| 情况 | 行为 |
| --- | --- |
| [双折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-0000002352875141)与[阔折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/flip-0000002321233974) | 展平使用整个窗口。书本模式普通页面取较大一侧，等宽按阅读方向选择。宽度够时主从栏分别放在两侧。短窗复用现有标题、滚动、弹层限高和控件尺寸策略。 |
| [悬停](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-foldable-screen-0000001807866557) | 中线上方 16、下方 40 vp 与实际遮挡取并集。主从布局上方展示详情，下方放置列表操作。普通单页优先下屏。手机弹窗及半模态优先下屏，菜单与气泡跟随触发侧。键盘完全遮住下屏时移到上屏。 |
| [三折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/trifold-0000002352915021) | [主从栏](../../lib/src/widgets/ohos_adaptive_panes.dart)保留两个独立折痕。双折痕同时生效时，普通页面和路由浮层保守使用外侧分区。Flutter 3.35 处理第二条平行折痕时可能扩大第一个分区，直接使用会导致菜单跨缝。 |
| [折叠电脑](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-pc-0000002322600098) | 半折按建议范围上限在中轴两侧各避让 32 vp，真实遮挡更宽时以硬件为准。对话框优先触发侧。三块区域满足宽度条件时可排分类、列表和详情。 |

竖向书本式半折每边 16 逻辑像素、悬停时下屏优先所需的 180 逻辑像素高度是本库策略。真实不可用的铰链即使在展平时也会避让。库不根据控件名称推断媒体、相机或通话业务。单页不会自动复制内容填充另一侧。搜索入口的展开方式、浮动底栏和媒体播放点由应用组织。

## 复核记录

| 项目 | 测量范围 | 结果 |
| --- | --- | --- |
| [渲染与边界](../../example/test/visual_review_test.dart) | 42 个控件 × 浅色、深色、浅墨、深墨 × 20 个窗口与姿态组合 | 3,360 组通过，含 2,688 组手机和 672 组 PC |
| 挂载连续性 | 42 个样本 × 4 主题 × 2 设备，原位切换悬停、展平、书本、展平、悬停 | 336 组。校验宿主和样本持续挂载，弹层另在切换后打开 |
| 独立复核 | 3,360 张再次渲染、1,680 张含避让带的图、80 张二维码 | PNG 字节一致，折痕中线未检出高对比内容，二维码均解出 `harmony_ui` |
| [示例操作](../../example/test/official_cases_test.dart) | 42 个示例 × 4 主题 × 书本和悬停 × 手机和 PC | 672 组通过，检查各示例定义的操作及结果 |
| [连续性与路由](../../test/fold_layout_test.dart) | 编辑框、选区、焦点、滚动、主从栏、系统栏、键盘、弹窗和实体铰链 | 同窗切换及开合往返通过 |
| [原生消息模拟](../../test/fold_channel_test.dart) | 物理坐标、两条轴、过期和畸形输入、Flutter 信号优先级 | 使用真实 MethodChannel 编解码注入数据 |
| 兼容性 | 实施前公开目录的 269 个符号和 203 个构造器 | 原签名、参数顺序、默认值与破坏性变更记录保持，新增 `OhosFoldLayout` |

[20 组测试输入](../../test/fixtures/fold_windows.json)写明窗口宽高、轴、独立预期区域、文字倍率和方向。手机的七组机型比例沿用画廊换算，另测相同尺寸不同姿态、双折痕、实体铰链、悬停长短窗、横屏、窄窗和 RTL 大字。PC 覆盖展开、书本、悬停和偏轴分窗。尺寸为测试逻辑像素，并非设备实测。

在仓库根目录使用库的 Flutter SDK 运行以下命令。截图工具依赖 Pillow、可读取的中文字体和 Flutter Material 图标字体。使用 `--example-flutter` 指向示例工程的 Flutter 可执行文件，以运行包含二维码在内的 42 项渲染检查。

```bash
python3 tool/device_review.py /tmp/harmony-fold --folds --font "/System/Library/Fonts/STHeiti Light.ttc" --example-flutter "$HOME/fvm/versions/ohos/oh-3.47.5-release/bin/flutter"
python3 tool/device_review.py /tmp/harmony-fold --folds --audit-only
env -u HTTP_PROXY -u HTTPS_PROXY -u http_proxy -u https_proxy flutter test --no-pub --dart-define=HARMONY_UI_FOLD_TEST=true test/fold_channel_test.dart test/fold_layout_test.dart
```

安装 `zxing-cpp` 后，可在复核命令中加 `--qr` 检查二维码内容。脚本会读取每条生效折痕中间两个像素的 RGB 变化，任一颜色通道极差超过 8 时报告异常。该阈值只适用于这里的纯色样本背景与蒙层。

输出 `index.html` 可按控件、主题、姿态浏览原图与官方参考，`checks.json` 保存每张图的目标边界和 SHA-256。逐张自动检查 PNG 解码、宽高、非空像素和目标所在分区。组合控件测样本外框，浮层测代表性文字。该检查不能证明每个装饰像素都避开折痕，也不能替代真机手势测试。

## 构建与回归

本轮库使用 `ohos/oh-3.35.7-release`，1,036 条通过。示例使用 `ohos/oh-3.47.5-release`，启用场景采集后 518 条通过。分别分析库的 `lib test` 和示例通过，格式及生成目录检查通过。旧版 SDK 从根目录联合分析仍有图标示例中原有的三条 `RegExp` 提示。Web 构建使用[手机与电脑阶段](IMPLEMENTATION.md)记录的兼容内核和临时 SDK 副本。

## 真机待验

已构建 ARM64 Release 未签名 HAP，核对了插件自动注册和通道打包。当前没有连接可用的鸿蒙设备。设备端应继续验证真实开合及旋转时屏幕归属和轴序、软键盘与磁吸键盘、物理热区、帧时间、分窗偏移、媒体播放与输入法组合态。主窗口之外的子窗和外接显示器必须提供可靠的 Flutter 窗口特征。
