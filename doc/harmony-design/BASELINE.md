# Harmony Design 五类设备能力基线

[主计划](README.md) · [手机与电脑方案](PHONE-PC.md) · [验收清单](UX.md)

最新变化见[首批实施记录](IMPLEMENTATION.md)。以下保留实施前审计结果，审计基准为 `b2386344b83630cd504c29b7ead76bc8080b88e9`（2026-12-26），[包版本 0.6.3](../../pubspec.yaml#L1-L3)。只审查仓库代码、配置、测试和已跟踪产物。行号对应此提交，宽高均指 Flutter 逻辑像素。**已有**表示能定位到实现，**局部**表示只覆盖部分组件、输入或窗口条件，**未见证据**限于下述检索范围。三者均不代表真机验收。

## 五类设备分别能证明什么

| 设备 | 已有或局部证据 | 未见证据或明确限制 |
| --- | --- | --- |
| 手机 | **已有**安全区、触控和窄窗弹层。[页面容器](../../lib/src/widgets/ohos_scaffold.dart#L79-L114)消除重复边距，[气泡](../../lib/src/widgets/ohos_popup.dart#L128-L158)读取系统边距和键盘遮挡。[横屏测试](../../test/overlay_adaptation_test.dart#L158-L174)注入遮挡。 | **局部**触控热区。[单选框](../../lib/src/widgets/ohos_radio.dart#L58-L74)默认边长 24，[命中区域](../../lib/src/widgets/ohos_radio.dart#L134-L152)未另行扩大。未见本提交的整机手势、输入法和读屏联测结果。 |
| 折叠屏 | **局部**。可按宽度切单双栏。[已打开的半模态测试](../../test/overlay_adaptation_test.dart#L175-L202)覆盖 1280 窗内的 360 窄栏，以及 360 → 600 → 840 → 1280 → 599 的连续重排。 | [medium 的折叠屏注释](../../lib/src/widgets/ohos_responsive.dart#L7-L15)只描述宽度档。未见折叠姿态事件、铰链遮挡分区、半折上下布局或内外屏切换后路由、焦点和滚动位置恢复的联测。 |
| 鸿蒙电脑 | **局部**。[侧栏](../../lib/src/widgets/ohos_side_bar.dart#L152-L199)可嵌入或悬浮，支持部分键鼠操作。[菜单](../../lib/src/widgets/ohos_menu.dart#L262-L281)默认固定 224，调用方传 `minWidth` 才按下限与内容定宽。[PC 测试](../../example/test/pc_layout_test.dart#L78-L108)模拟三种窗口。 | [OhosMultiWindowEntry](../../lib/src/widgets/ohos_multi_window_entry.dart#L43-L69)只转发回调，[示例](../../example/lib/pages/kit_page.dart#L1028-L1048)使用空回调。未见系统窗口创建、跨窗焦点恢复或整页快捷键测试。 |
| 智慧屏 | **局部**。有 [1280×720 窗口](../../example/test/layout_matrix.dart#L4-L11)和组内方向键。输入框 [showPasswordIcon 默认开启](../../lib/src/widgets/ohos_text_field.dart#L298-L306)，[源码说明](../../lib/src/widgets/ohos_text_field.dart#L407-L412)明确未按 TV 切换。 | **未见证据**支持远距字号与焦点策略、遥控器跨区寻焦、确认与返回、弹层关闭后焦点回到触发项的完整路径。 |
| 智能座舱 | **已有通用组件**。[播放器示例](../../example/lib/scenes/scene_gallery.dart#L86-L89)组合操作栏与滑杆，[开关](../../lib/src/widgets/ohos_switch.dart#L211-L253)可点按、拖动及取消。 | **未见座舱专项证据**。未找到驾驶状态输入、主副驾分区、旋钮或方向盘按键映射、语音操作及车机宿主测试。播放器只能证明示例组合。 |

## 库内实现与边界

唯一公开入口为 [lib/harmony_ui.dart 第 25–106 行](../../lib/harmony_ui.dart#L25-L106)，下文的实现链接仅供定位。90 个库内 Dart 文件包含入口、82 个直接导出文件和 7 个内部文件。[目录生成器](../../tool/gen_ai_catalog.py#L202-L206)按导出文件扫描，[统计](../../tool/gen_ai_catalog.py#L601-L615)为 261 个符号、200 个构造器。下文的 42 指视觉样本标识数。

### 布局与折叠

- **已有**。[断点及列数](../../lib/src/theme/ohos_geometry.dart#L53-L80)在 600、840 切换 4、8、12 列。[OhosResponsiveBuilder](../../lib/src/widgets/ohos_responsive.dart#L97-L110)读父约束的 `maxWidth`，[OhosGrid](../../lib/src/widgets/ohos_responsive.dart#L173-L205)计算间距并限制内容宽。部分[页签宽度](../../lib/src/widgets/ohos_tabs_width.dart#L121-L148)还看高宽比。
- **局部**。[OhosNavigationScaffold 自动分栏](../../lib/src/widgets/ohos_navigation_scaffold.dart#L298-L330)需要 `splitPlaceholder` 且宽度达到 `navBarMinWidth + minContentWidth`，默认 240 + 360。[无占位的宽窗测试](../../test/ohos_ui_test.dart#L20676-L20699)仍为单栏。[页面栈恢复](../../lib/src/widgets/ohos_navigation_scaffold.dart#L112-L118)不在该组件职责内。
- **局部**。[半模态默认形态](../../lib/src/widgets/ohos_sheet_type.dart#L160-L184)随容器宽度依次为 `bottom`、`center`、`popup`。[路由实现](../../lib/src/widgets/ohos_bottom_sheet.dart#L113-L141)重算几何时保留打开时决定的 `enableDrag`。跨断点测试只断言位置，无法证明拖动行为也随之切换。

### 触控、键鼠与焦点

- **已有**。公开的 [OhosPressFeedback](../../lib/src/widgets/ohos_press_feedback.dart#L273-L344)统一点按、长按、取消、悬停、光标、焦点与 `ActivateIntent`。[列表侧滑](../../lib/src/widgets/ohos_list_item.dart#L210-L224)另接指针取消，[测试](../../test/interaction_motion_test.dart#L116-L182)覆盖开关移出及侧滑取消。
- **局部**。自管手势的开关等复用内部 [OhosInteractionRegion](../../lib/src/widgets/ohos_interaction_region.dart#L114-L135)。排除各自定义文件，`lib/src/widgets` 中直接调用 `OhosPressFeedback`、`OhosInteractionRegion` 的文件分别为 32、4 个，文件可重叠。[鼠标悬停](../../test/ohos_ui_test.dart#L918-L962)、[Enter 激活](../../test/ohos_ui_test.dart#L1006-L1044)、[Tab、空格和方向键](../../test/p1_test.dart#L13-L91)有控件级测试。
- 库内显式匹配 `LogicalKeyboardKey` 的仅有[单选组](../../lib/src/widgets/ohos_radio.dart#L205-L249)与[计数器输入框](../../lib/src/widgets/ohos_counter.dart#L207-L229)。前者按子树顺序循环并跳过禁用项，后者用上下键增减数值。Flutter 默认键位行为另计。
- **声明与实现有差异**。主题按钮[注释提到右键](../../lib/src/widgets/ohos_theme_toggle_button.dart#L12-L13)，实际[只绑定点按和长按](../../lib/src/widgets/ohos_theme_toggle_button.dart#L52-L61)，[图标按钮](../../lib/src/widgets/ohos_icon_button.dart#L69-L73)沿用同一通路。未见显式右键处理或对应测试。

### 主题、动效与光感

- **已有**。[OhosThemeMode](../../lib/src/theme/ohos_theme.dart#L72-L99)提供跟随系统、浅色、深色、墨水屏。[系统模式](../../lib/src/theme/ohos_theme.dart#L405-L421)订阅亮度。深底墨屏通过 [OhosThemeData.ink 的 brightness](../../lib/src/theme/ohos_theme_data.dart#L316-L336)构造。未见按设备类型、观看距离或行车状态自动选择主题。
- **已有**。内部 [ohosMotion](../../lib/src/theme/ohos_motion.dart#L5-L10)同时处理系统减少动态效果与视觉策略。[墨屏策略](../../lib/src/theme/ohos_visual_policy.dart#L258-L302)合成实灰、用描边、关阴影、模糊、波纹和发光，将装饰过渡归零，保留状态动效。[测试](../../test/interaction_motion_test.dart#L224-L257)单独检查加载游标。
- **局部**。[OhosLightMaterial](../../lib/src/widgets/ohos_light_material.dart#L345-L385)以 Flutter 滤镜和绘制模拟材质，[漫射默认关闭](../../lib/src/widgets/ohos_light_material.dart#L56-L69)。[OhosPressShadow](../../lib/src/widgets/ohos_press_shadow.dart#L52-L77)借内部 [PressLight](../../lib/src/widgets/press_light.dart#L45-L88)跟踪首指。点光源公开组合为 [OhosPointLightScope](../../lib/src/widgets/ohos_point_light.dart#L154)、[OhosLightSource](../../lib/src/widgets/ohos_point_light.dart#L214)、[OhosIlluminated](../../lib/src/widgets/ohos_point_light.dart#L428)，按[组件相对坐标](../../lib/src/widgets/ohos_point_light.dart#L459-L485)求光心。未见同名 `OhosPointLight` 类、系统光感桥接、非线性形变或空间计算实现。

### 无障碍

- **局部**。16 个组件目录文件显式构造 `Semantics`，复用包装器及框架语义的控件不会逐一命中，不能据此计算无障碍覆盖率。[评分条](../../lib/src/widgets/ohos_rating_bar.dart#L224-L231)提供语义增减，[测试](../../test/p1_test.dart#L156-L176)直接调用回调并检查 RTL 点选。[图案锁](../../lib/src/widgets/ohos_pattern_lock.dart#L371-L396)使用原始指针，未见逐点语义输入或键盘替代路径。[深色对比度测试](../../test/dark_contrast_audit_test.dart#L34-L71)检查选定色值组合，未覆盖所有渲染背景。
- **焦点可见性有条件**。两种墨屏预设的焦点色均透明（[深底](../../lib/src/theme/ohos_theme_data.dart#L348-L351)、[浅底](../../lib/src/theme/ohos_theme_data.dart#L388-L391)），[默认焦点环](../../lib/src/widgets/ohos_press_feedback.dart#L375-L383)要求颜色非透明。键盘能激活控件，仍可能看不到焦点。[高对比策略](../../test/theme_extension_test.dart#L15-L60)是测试自定义实现，未见接入系统高对比设置。

## 宿主、示例与验证范围

- **平台**。[包描述与依赖](../../pubspec.yaml#L1-L20)写明面向 HarmonyOS 7、Flutter 3.50。实际配置分别为[根目录 OHOS 3.35.7](../../.fvmrc#L2)、[示例 OHOS 3.47.5](../../example/.fvmrc#L2) 和 [CI 上游 stable](../../.github/workflows/ci.yml#L15-L21)。库内 79/90 个 Dart 文件直接导入 `flutter/material.dart`。这些目标和配置不构成构建记录。
- **仅示例宿主**。[module.json5](../../example/ohos/entry/src/main/module.json5#L8-L12)仅列 `phone`、`tablet`、`2in1`，无法从中得出折叠姿态或鸿蒙电脑实测结论。[EntryAbility](../../example/ohos/entry/src/main/ets/entryability/EntryAbility.ets#L5-L9)注册插件，[Index](../../example/ohos/entry/src/main/ets/pages/Index.ets#L14-L23)承载 Flutter 页面并转发返回事件。[原生用例](../../example/ohos/entry/src/ohosTest/ets/test/Ability.test.ets#L25-L33)只断言字符串。
- **已跟踪示例**。[八个场景](../../example/lib/scenes/scene_gallery.dart#L35-L110)与[探索、游戏两个光感案例](../../example/lib/official/immersive_sample.dart#L11-L39)属于 example。场景测试使用[四组窗口、主题、字号配对](../../example/test/scene_gallery_test.dart#L42-L60)，未对三维做全组合。

| 验证层 | 可复核规模 | 证据边界 |
| --- | --- | --- |
| 示例溢出 | [6 个窗口 × 3 档字号](../../example/test/layout_matrix.dart#L3-L17) × [10 个页面](../../example/test/gallery_overflow_test.dart#L47-L75)或 [11 种弹层打开方式](../../example/test/overlay_overflow_test.dart#L17-L89)，分别为 180、[198 组](../../example/test/overlay_overflow_test.dart#L146-L166)。[PC](../../example/test/pc_layout_test.dart#L16-L32)另有 3 × 10 组。 | 浅色 Widget 测试。PC 使用 1024×768、1280×800、1920×1080，靠[拖动扫描页面](../../example/test/pc_layout_test.dart#L63-L75)。 |
| 单控件 | [42 个样本 × 4 种外观 × 3 组宽度和字号](../../example/test/visual_review_test.dart#L330-L383)共 504 次样本渲染，组合为 360/1.0、320/1.3、840/1.0。 | [检查目标和水平边界](../../example/test/visual_review_test.dart#L427-L449)。仅 360 宽且设置 `VISUAL_OUT` 才[写图或按 VISUAL_CHECK 比较字节](../../example/test/visual_review_test.dart#L459-L479)。已跟踪 [current](../visual/current) 168 张、[before](../visual/before) 47 张 PNG。 |
| 场景与动效 | [场景采集](../../example/test/scene_visual_review_test.dart#L229-L259)为 360×780 浅色，[前后各 42 张 WebP](../../tool/scene_review.py#L33-L46)。[光感测试](../../test/light_motion_test.dart#L160-L204)比较触点轨迹和复位像素。 | [动效档案](../../tool/visual_review.py#L143-L154)为 4 外观 × 6 帧 × 前后两版，另有模拟器图片。[hdc 工具](../../tool/shot.sh#L18-L34)能点按、滑动、抓图。存量图片不能证明本提交在五类设备上的帧率、延迟和视觉一致性。 |

[CI](../../.github/workflows/ci.yml#L32-L77)配置了包与示例测试和 Web 构建，未见 HAP 或五端设备任务。本次只执行静态审计与只读校验，未运行 Flutter 测试、构建或设备采集。表内数字为源码展开组合与存量文件数，不作通过数。

## 基线增量与复核

初查提交 `63550f6` 后，仓库更新到 `b238634`。对比两个提交，新基线已纳入 [42 个代表图案例](../../example/lib/official/catalog.dart)、[操作与渲染测试](../../example/test/official_cases_test.dart#L96-L163)和 [42 张案例渲染图](../visual/official/controls)。这套用例把 360 × 780 浅色、320 × 640 深色大字、800 × 360 墨屏、840 × 960 深纸墨屏配成四组。属于配对覆盖，仍须补充同一窗口下的各主题交叉验证。库代码增量是[宽按钮图标与文字整体居中](../../lib/src/widgets/ohos_button.dart#L338-L344)，未引入设备识别。上述实施计划可直接复用这些案例。

已在独立导出的 `b238634` 下使用本地参考镜像复核，AI 目录、控件与场景评审三项校验通过。当前工作区中的未提交文件不作为基线，检索历史请用 `git show b238634:相对路径 | nl -ba`。生成器会扫描工作区中的示例与测试引用，未提交文件也可能引起目录检查结果变化。

在仓库根目录复核。前半段固定提交，后四行检查当前工作区。检索未命中仅代表没有找到显式处理，框架默认行为和外部宿主不在范围内。

```sh
rev=b238634
git ls-tree -r --name-only "$rev" -- lib | grep -c '\.dart$'
git grep -lF "import 'package:flutter/material.dart';" "$rev" -- lib | wc -l
git grep -lF 'OhosPressFeedback(' "$rev" -- lib/src/widgets | grep -vc '/ohos_press_feedback.dart$'
git grep -lF 'OhosInteractionRegion(' "$rev" -- lib/src/widgets | grep -vc '/ohos_interaction_region.dart$'
git grep -lE '(^|[^[:alnum:]_])Semantics\(' "$rev" -- lib/src/widgets | wc -l
git show "$rev:doc/ai/catalog.json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["counts"])'
git grep -nE 'LogicalKeyboardKey\.|FocusTraversal|onSecondaryTap|displayFeatures|DisplayFeature|foldStatus|hinge|MethodChannel|EventChannel|[Dd][Pp]ad([A-Z]|$)|RemoteControl|[Rr]otary|[Cc]ockpit|[Dd]riving|铰链|折叠屏|遥控|智慧屏|座舱|车机' "$rev" -- lib test example/lib example/test example/ohos/entry/src/main
git ls-tree -r --name-only "$rev" -- doc/visual | grep -E '\.(png|webp|jpg)$' | cut -d/ -f3-4 | sort | uniq -c
git status --short --untracked-files=all -- lib test example tool
python3 -B tool/gen_ai_catalog.py --check
python3 -B tool/visual_review.py --check
python3 -B tool/scene_review.py --check
```
