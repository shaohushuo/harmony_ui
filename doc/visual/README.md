# harmony_ui 视觉评审与执行计划

[官方案例与实拍](OFFICIAL.md) · [打开可筛选的对照页](index.html) · [光感、按压关键帧与模拟器实拍](motion.html) · [示例场景与配图对应表](SCENES.md) · [逐项差异、证据和验收条件](CHECKLIST.md) · [可检索的数据](review.json) · [首轮架构评审](../UI-REVIEW-0.6.3.md)

## 结论和边界

评审覆盖 [华为控件概览](https://developer.huawei.com/consumer/cn/doc/design-guides/general_overview-0000001929599380) 的 42 个设计主题。每项关联一张代表图、一份主要开发参考及其中的示例代码位置、一个实现入口和一个 Flutter 场景。其中 41 项来自库的公开 API，二维码只在示例工程中实现。部分主题有多个相关组件，例如子页签同时涉及 TabBar 和 ChipGroup，列表项也不能代表列表的全部交互。完整图库入口见 [配图索引](../UX-IMAGES-INDEX.md)。

- 官方资料采用仓库 [镜像清单](../reference/manifest.json) 标记的 2026-11-07 快照，已用 upstream.sh verify 校验。部分官网页面需要 JavaScript，正文、示例和配图以本地镜像为准。没有逐页验证线上最新版、运行全部 ArkTS 示例或逐张审核整个图库。
- [逐项清单](CHECKLIST.md) 中的「本次复审」记录四主题检查结果。静态基线为 42 项 × 浅色、深色、墨屏、深纸墨屏，共 168 张 PNG。控件对照页改前列保留最早可用的差异图。原有三主题 126 图及 210 种布局是首轮范围。
- 每个主题都测 320vp 宽配 1.3 倍字、360vp 和 840vp 宽配标准字，共 504 种布局，按 12 组执行。检查可见目标、尺寸、横向边界与渲染异常。360vp 样本按两倍像素比输出，弹层在展开后取样。
- [场景对照](scene-review.html) 保留原有 8 个可操作页面，按 42 个取样动作更新右列，左列是同一组官方代表图。字体、视口、背景和示例数据不同，无法据此换算还原百分比。
- [交互对照](motion.html) 采用相同样本和触点路径，比对 `ff19338` 和加入渐隐背景模糊和按钮居中修复后的 4 主题 × 6 帧，共 48 张。对照原始 RGBA 像素验证回落与墨屏无光斑。下方 10 张截图来自 Mate 90 Pro 模拟器上运行的 HarmonyOS 7.0.0 调试包。实机帧率、光学折射、触感与墨屏残影未验证。

## 沉浸光感和交互复审

| 提交 | 修复和核对项 | 证据 |
| --- | --- | --- |
| `45de516` | 材质渐隐只作用于背景，内缘沿圆角闭合。参照底部页签图 19、21、22 按项数限宽并留出左右边距。按压跟踪首指、保留退场落点，取消和快速点击分别复位 | [材质与按压测试](../../test/light_motion_test.dart) · [华为沉浸光感指南](https://developer.huawei.com/consumer/cn/doc/harmonyOS-guides/arkts-immersive-light-sense-component-adaptation/) · [典型场景](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-immersive-light-sample) |
| `fc29a1d` | 校准滚动标题、变换坐标下的点光源、开关和侧滑取消、分段改选、列表选中轮廓。减少动态效果时缩短装饰动画，保留进度状态 | [交互测试](../../test/interaction_motion_test.dart) · [点光源测试](../../test/point_light_test.dart) · [分段按钮 ETS](../reference/source/segmentbutton.ets) |
| `63550f6` | 复现探索页搜索收起、游戏页分类吸顶和横向滚动，逐项光感使用同一套分类组件 | [实拍和参考来源](OFFICIAL.md) · [交互测试](../../example/test/official_gallery_test.dart) |
| `b238634` | 独立目录按图号挂接 42 项页面，增加官方代表图与实际页面对照，校正宽按钮内容居中 | [逐项对照](index.html?mode=case) · [场景清单](CHECKLIST.md) |
| `0941e65` | 补齐核心操作栏的模拟录音、波形、标记和图案锁的二次确认 | [操作中截图](OFFICIAL.md#同一张图里的第二个状态) |
| 交互补测 | 42 项逐一操作并检查结果。气泡示例在点击空白、离开页面或重新展示时移除旧提示 | [控件交互测试](../../example/test/official_cases_test.dart) |

## 首轮实施记录

基线 `8bf51e7` 合入首轮视觉评审及初始修复。后续从 `6a9689e` 到 `dd18635`，按下表顺序改动 42 项，另有半模态首档高度和子标题尾部对齐两次修复。所有提交均分别推送并核对 AtomGit 和 GitHub 的 main。每个控件的提交、测试和证据见 [分项清单](CHECKLIST.md)。半模态补丁的清单说明在紧随其后的标题栏提交中更新。

| 批次 | 实施范围 | 已执行的新增回归 | 下一轮重点 |
| --- | --- | --- | --- |
| P1 | 19 个控件 | [19 条](../../test/p1_test.dart)，覆盖手势取消、键盘、浮层、多状态和编辑 | 验证混合高度档位、折叠屏、触控容错、气泡退出与设备取色 |
| P2 | 19 个控件 | [20 条](../../test/p2_test.dart)，覆盖导航、滚动、月历、竖向滑条、九宫格及长文 | 校准光感和动画曲线，补农历、动图结束事件与自适应长文本 |
| P3 | 4 个控件 | [4 条](../../test/p3_test.dart)，覆盖角标临界值、无界布局、分数像素比和跨年 | 复拍角标遮挡、细线灰阶与多语言基线 |

**使用变更**　即时操作默认停留 5 秒，非正时长常驻。需要原来 3 秒的页面应显式设置时长。同一 Overlay 的即时反馈会被新提示替换。图案锁收到系统取消时丢弃本笔。粗横向分隔线会申请足够高度。英文文本时钟的 12 小时制使用 AM 和 PM。其他兼容注意事项见下文及[变更日志](../../CHANGELOG.md)。

**可选形态**　例如色彩选择器需配置 `gridColumns` 和 `showEditor`，取色由宿主通过 `onPickColor` 提供。月历为独立的 `OhosCalendarPicker`，对应[图 04](../reference/design/img/picker_04.png)和[日期区间示例](../reference/api/ts-basic-components-calendarpicker.md#L339)。滚动条增宽、等宽子页签跟手、确定进度过渡和跑马灯分别通过 `expandOnInteraction`、`followPage`、`transitionDuration` 和 `marquee` 开启。默认样本未展示这些形态，请结合分项测试复现。

## 初始评审中已落地的修复

| 范围 | 复现与修复 | 核对依据 |
| --- | --- | --- |
| 分段按钮 | 松约束下占满 184vp 高度，胶囊浅底配白字。改为按内容定高，选中用强调色 | [对照](index.html#segmentbutton) · [segmentbutton.ets 第 79 行](../reference/source/segmentbutton.ets#L79) |
| 评分 | 原先裁切整个叠层，半星仍露出整星。现在裁前景，28vp 星的半星实际宽 14vp，并支持横向滑动 | [对照](index.html#rating) · [Rating 第 311 行](../reference/api/ts-basic-components-rating.md#L311) |
| 下拉按钮 | 修复箭头始末位置和嵌套弹层坐标，验证宽度 210vp 时三种对齐 | [对照](index.html#select) · [ArrowPosition](../reference/api/ts-basic-components-select.md#L1086) |
| 弹出框、菜单、半模态、气泡、即时操作 | 短双操作横排，长文回退纵排。补菜单内缩分隔线和关闭键圆底。气泡在 55vp 隐藏箭头、56vp 保留。大窗即时操作限宽 400vp | [双操作测量](../reference/source/dialog.ets#L1672) · [箭头](../reference/api/ts-universal-attributes-popup.md#L77) · [即时操作](../reference/design/component_snackbar-0000002340726169.md#L38) |
| 勾选、单选、开关 | 恢复禁用态强度及已选标记。开关可以拖动，取消手势不会提交 | [透明度令牌](../reference/resources/float.json#L52) · [开关设计](https://developer.huawei.com/consumer/cn/doc/design-guides/toggleswitch-0000001956852745) |
| 文本框、图案锁、二维码 | 同色填充框补边界，深底九宫格改亮点，二维码等比留白。独立使用 macOS Core Image 扫描三主题样本，均读出 harmony_ui | [文本框](index.html#textinput) · [图案锁](index.html#patternlock) · [二维码](index.html#qrcode) |
| 动效与灰阶 | 页签、搜索清空键、操作栏、选择控件、滚动条和导航点接入时长策略。数据面板关闭墨屏投影，状态按钮选中反相 | [数据面板](index.html#datapanel) · [状态按钮](index.html#togglebutton) |

**升级注意**　未新增必填参数。评分条明确传 indicator 为 true 时，即使带回调也只展示。需要小星可点击时请保留 indicator 为 false 并设置 starSize 为 12。评分点击在抬手确认，横拖可连续回调。下拉选项默认宽度跟随触发器且至少 136vp，长项会省略。依赖固定纵排双按钮的页面需复看。旧矩阵中的长按连发、分隔线端帽、滑条有效区间、列表选中及组尾吸底已能在当前代码找到，未重复列为缺失。

## 原计划与后续验收

P1 优先处理影响状态识别、手势正确性或整类常用形态缺失的问题。P2 处理补充形态与视觉细节。P3 补证据和边界用例。优先级由本次评审建议，按控件归组，每项可能含多处差异。下表保留原计划，每行从左至右已执行首轮优化，每个控件的具体验收条件以 [逐项清单](CHECKLIST.md) 为准。

| 批次 | 顺序 | 开发与验收重点 |
| --- | --- | --- |
| P1.1 选择与输入 | 勾选 → 单选框 → 开关 → 分段按钮 → 评分条 → 下拉按钮 → 文本框 | 先做不占布局空间的键盘焦点环和按压层。分离拖动预览与提交，覆盖取消、禁用、反向、焦点迁移和大字回退 |
| P1.2 浮层 | 半模态面板 → 弹出框 → 菜单 → 气泡提示 → 即时操作 → 文本选择菜单 | 复用 Overlay 局部坐标与安全区，先处理档位和滚动仲裁，再做选择与加载模板、子菜单、交互气泡及多操作组合。逐个验证退出、键盘、旋转和锚点消失 |
| P1.3 导航和状态 | 标题栏 → 导航点 → 图案锁 → 数据可视化 → 二维码 → 色彩选择器 | 共享可中断的滚动进度和手势输入，分别实现标题折叠、超长导航点、点亮反馈、圆端、多状态方码与透明度编辑。外部取色单独接入 |
| P2.1 导航和操作 | 底部页签 → 子页签 → 核心操作栏 → 工具栏 → 按钮 → 状态按钮 → 操作块 → 搜索框 → 即时反馈 | 建立悬浮、平铺和滚动背景样例，复用材质与降级逻辑。覆盖操作溢出、弱对比、压下和入退场 |
| P2.2 内容和布局 | 列表 → 索引条 → 滚动条 → 子标题 → 选择器 → 数字加减 → 滑动条 → 进度条 → 图片 → 文本 | 先完成列表、索引、滚动联动，再补图标组、月历、数字编辑、竖滑、进度过渡、图片适配与长文本策略 |
| P3 回归 | 新事件标记 → 空白 → 分隔器 → 文本时钟 | 验证临界数字、无界约束、分数像素比、跨日和国际化。发现可复现异常时提升优先级 |

### 跨组件视觉能力

| 能力 | 当前边界 | 下一步和退出条件 |
| --- | --- | --- |
| 沉浸光感 | OhosLightMaterial、OhosPointLight、OhosPressShadow 已有近似效果，各控件接入程度不同 | 固定同一亮暗背景和触点路径，在悬浮页签、按钮、菜单和提示上对照高光、边缘、阴影与背景模糊。关闭特效后轮廓仍可读 |
| 非线性形变 | 未实现原生同等能力。缩放和颜色插值只能表示部分反馈 | 先给开关、分段按钮建立按下、拖动、取消、松手时间轴。依据实机录帧拟合形变，保持命中区和语义位置不变 |
| 运动与触觉 | 动效时长已部分策略化，加载状态与装饰动效需要分开。无逐帧原生基线 | 每个手势采集起点、25%、50%、75%、终点和打断回退。记录原生时长、位移、过冲和刷新率。减少动画时静态可辨，加载仍有状态信号 |
| 平台能力 | 屏幕取色、系统扩展菜单、HDR、折叠悬停、子窗口需要逐项确认平台可用性。空间计算没有实现 | 通过可选适配层做能力探测、拒绝和取消回退。空间计算单独立项，不计入手机、平板、大屏的 42 项验收 |

每个控件先建立可失败样本，再改实现。录制相同设备、系统、字体、语言、比例与文案的 ArkUI 和 Flutter 版本。记录逻辑尺寸、字重、间距、圆角和状态时间轴。建议几何差超过 1vp 逐个说明，令牌有精确值时按令牌核对。检查灰阶、减弱动画、横屏与分栏。回填验证环境、剩余差异和截图后再关闭该项。真机缺席时保留待验标记。

## 知识库维护

- [review.json](review.json) 是人工维护的判断和计划，每个 slug 一条。设计稿、API、示例关键字、相关 ETS、公开符号分别记录。commits 保存提交哈希，tests 保存测试名称。生成器按测试名定位源码行。示例表示关联用法，不能把示例自定义颜色当默认令牌。
- [生成工具](../../tool/visual_review.py) 从配图索引、API 目录和本地镜像推导行号与链接，校验 42 项键集合、示例、源文件和图片，生成对照页和清单。新机器如缺官方原文，用仓库的 `./tool/upstream.sh` 恢复。镜像不入库。色彩选择器的参考文档按 sources.json 补链。
- 数值依次核对 pattern.json、float_sys.json、float.json、相关 ETS 和对应设备的标注图。不要把穿戴标注用于手机。图标、主题颜色与字号未能从资源解析时单列差异。
- 仅搜索不需要官方镜像。更新时先重新生成 AI 目录，然后运行下列命令。控件名、优先级、动效名都可检索。

```sh
python3 tool/visual_review.py 分段按钮
python3 tool/visual_review.py 形变
python3 tool/token_lookup.py --grep ohos_id_alpha_disabled
./tool/upstream.sh verify
python3 tool/gen_ai_catalog.py --check
python3 tool/visual_review.py
python3 tool/visual_review.py --check
```

### 复现本机基线

本次库测试在 .fvmrc 的 OHOS SDK 运行，996 项通过。example 使用 Flutter 3.47.5，503 项通过，默认跳过的截图用例另行采集 42 个状态。库 lib/test 与 example 分开分析通过，根目录混合依赖分析会额外报告 icons_page.dart 的 3 条 RegExp 弃用提示。GitHub stable 在 `0941e65` 报告 144 条 material.dart 弃用提示，详见 [CI 日志](https://github.com/shaohushuo/harmony_ui/actions/runs/51885079827)，本轮未迁移框架依赖。

默认测试不写图。42 项渲染测试在示例工程中运行。下列命令先采集 168 张 PNG。比较不同提交时，保持 SDK、字体和渲染环境一致，在第二次运行中加入 `--dart-define=VISUAL_CHECK=true` 并复用同一个输出目录。仓库历史截图使用旧版 SDK，跨 SDK 时 PNG 字节可能不同。如需采集动效，请在仓库根目录使用库 SDK，将测试路径替换为 test/light_motion_test.dart，并将 VISUAL_OUT 参数替换为 `--dart-define=MOTION_OUT=/tmp/harmony-motion`，可采集当前版本 24 张交互帧。

```sh
out=$(mktemp -d)
cd example
sdk="$HOME/fvm/versions/ohos/oh-3.47.5-release"
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
  "$sdk/bin/flutter" test --no-pub -r expanded \
  --dart-define=VISUAL_OUT="$out" \
  --dart-define=VISUAL_FONT="/System/Library/Fonts/Hiragino Sans GB.ttc" \
  --dart-define=ICON_FONT="$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf" \
  test/visual_review_test.dart
```

更新基线时移除 VISUAL_CHECK，先把 VISUAL_OUT 指向临时目录。确认变动符合预期后再替换 current 中的对应图并重新生成对照页。before 仅新增此前未保存的差异图，避免丢失历史证据。
