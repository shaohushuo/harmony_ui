# 手机与鸿蒙 PC 自动适配和验证记录

[五端路线](README.md) · [手机与电脑方案](PHONE-PC.md) · [控件分工](CONTROLS.md) · [实施前基线](BASELINE.md)

**同一份控件代码可以自动适配。** 鸿蒙设备类型提供默认样式，当前容器决定布局，最近的触摸、键盘或鼠标事件决定交互反馈。旧应用可继续使用原构造器。见[42 项双端核查记录](DEVICE-COVERAGE.md)。

## 在画廊体验

打开 [example](../../example/lib/main.dart) 的「手机与电脑」。点右上角的「手机」或「PC」切换预览，返回画廊后其他页面继续使用宿主默认值。数据只存在于本次示例页面。

1. 在 360 宽的手机中搜索「设计」，长按「设计规范」或点更多，选择「重命名」。试填空名称或「动效设计」，可检查校验。保存新名称，进入详情，再返回并撤销。
2. 切到 PC，将窗口拉至 1200 宽。按 Ctrl+F 搜索，按方向下键聚焦首条结果。用 Shift+F10、菜单键或鼠标右键调出同一组操作。按方向下键和 Enter 选择改名，输入后用完成键提交。
3. 编辑中将 PC 窗口从 1200 缩到 840、480，再拉回 1200，观察草稿、光标和列表位置。切换亮色、暗色、浅墨、深墨可从画廊的主题菜单进入。

## 已有控件无需包裹配置

例如同一个控件在手机预留 48 的点按区，在未标定的 PC 上预留 40，图形本身保持 24。应用继续使用原接口。

```dart
import 'package:harmony_ui/harmony_ui.dart';

OhosCheckbox example(bool checked, void Function(bool) change) =>
    OhosCheckbox(value: checked, onChanged: change);
```

[material_ui 的 ThemeData](https://pub.dev/documentation/material_ui/latest/material_ui/ThemeData/ThemeData.html) 在没有显式值时，按平台选择点击目标和[视觉密度](https://pub.dev/documentation/material_ui/latest/material_ui/VisualDensity/defaultDensityForPlatform.html)。移动端采用标准密度，桌面偏紧凑。项目沿用集中选择默认值的做法。现有鸿蒙 Flutter 的手机与 PC 共用 `TargetPlatform.ohos`，单看平台枚举无法区分二者。因此使用[华为设备类型接口](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-references/capi-deviceinfo-h/)与[设备类型定义](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-references/js-apis-device-info/)，无需安装插件或依赖 material_ui。

1. 局部 [OhosDeviceScope](../../lib/src/widgets/ohos_device_scope.dart) 优先，适合独立窗口、预览和已知设备。设置 `enabled: false` 可让这一子树沿用旧设备默认值。读取当前生效类型用 `OhosDeviceScope.deviceOf(context)`，只查询显式配置用 `maybeOf`。
2. 不传配置时，构建参数 `--dart-define=HARMONY_UI_DEVICE=phone`、`2in1`、`tv` 或 `car` 可在其他平台模拟。设为 `legacy` 禁用原生座舱以外的自动识别，适合分批升级和排查旧行为。默认 `auto`。
3. 自动模式在鸿蒙进程内首次查询时同步调用 [OH_GetDeviceType](../../lib/src/widgets/device_type_io.dart)，识别 `phone`、`2in1`、`tv` 和 `car`。原生 `car` 优先于设备预览配置。智慧屏查询用 `OhosDeviceScope.isVisionOf(context)`，原有 `deviceOf` 只返回手机、PC 或空值。Flutter 鸿蒙引擎 `ohos_window_controller.cpp` 中的 `OHOS_WindowingSupported` 也读取 `2in1`。设备类别按 isolate 缓存，不缓存窗口尺寸和输入状态。Web 使用[空实现](../../lib/src/widgets/device_type_stub.dart)。库或符号不可用、未知返回值及其他系统均保留原设备默认值。
4. [主题入口](../../lib/src/theme/ohos_theme.dart)按设备解析内置字阶，保留字体、配色与自定义字阶。参照[官方文字比例](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/typography-0000002622688363)，正文大号在 PC 为 14，手机保持 16。控件独立处理圆角、密度、热区和浮层。横屏手机仍按手机交互，窄窗 PC 仍按 PC 交互。键鼠动作亦可在手机连接外设时使用。

**升级时需要关注的变化**　已识别设备默认采用新样式。PC 上普通按钮优先使用 40 高，原有胶囊、圆形和圆角矩形选择继续生效。勾选默认圆形。操作块和列表采用紧凑密度，搜索框默认圆角、滚动条交互随设备调整。这些参数在原构造器中有非空默认值，显式传入其原默认值与省略等价。需要固定旧设备样式时可在局部关闭配置。回退只关闭设备默认值，通用缺陷修复和键盘能力仍保留。

## 可选的页面分栏

只从包的公开入口导入。需要主从布局时再引入 `OhosAdaptivePanes`。可用区域由调用方在外层划定，系统标题区、键盘和安全区只扣一次。

```dart
import 'package:flutter/widgets.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget projectWindow({
  required Widget categories,
  required Widget results,
  required Widget editor,
  required bool reading,
  required VoidCallback backToResults,
}) {
  return SafeArea(
    child: OhosAdaptivePanes(
      navigation: categories,
      list: results,
      detail: editor,
      showDetail: reading,
      frameBuilder: (context, layout, panes) {
        final popDetail = layout == OhosPaneLayout.single && reading;
        return PopScope(
          canPop: !popDetail,
          onPopInvokedWithResult: (popped, result) {
            if (!popped && popDetail) backToResults();
          },
          child: panes,
        );
      },
    ),
  );
}
```

- 需要手动覆盖时，在该窗口的 Navigator **上方**放置配置。页面内的局部配置在打开浮层时捕获。未识别设备时省略配置，不使用宽度、横屏或鼠标推断机型。撤除配置会恢复自动识别，应用主动引入的分栏容器仍由应用管理。
- `showDetail` 指示单栏时保留哪一栏。业务层保存当前 ID、搜索词、编辑控制器与提交动作。三栏始终保持同一树位置，隐藏栏暂停 ticker、退出焦点遍历。自定义 `frameBuilder` 时保持 `panes` 的父级位置稳定，并为其提供有界且等宽的内容区。
- 若应用已有多级 Navigator，识别为手机或 PC 后要用触发窗的 Navigator 关闭弹框、选择框、侧边和全屏面板。旧模式继续走原来的根 Navigator。没有独立 Navigator 的子树不能隔离模态区域。
- 详见[示例页面](../../example/lib/pages/adaptive_workspace_page.dart)、[设备配置](../../lib/src/widgets/ohos_device_scope.dart)、[分栏容器](../../lib/src/widgets/ohos_adaptive_panes.dart)和[响应式模型](../../lib/src/widgets/ohos_responsive.dart)。

## 当前规则和边界

| 能力 | 手机 | 鸿蒙 PC |
| --- | --- | --- |
| 窗口 | `OhosWindowMetrics` 以 320、600、840、1440 分五档，高宽比以 0.8、1.2 分档。无有效面积时比例未知 | 同一套计算。保留 `OhosWindowSize` 三档与 4、8、12 列 |
| 资料分栏 | 可用宽至少 600 且放得下列表和详情时双栏。默认实际门槛 641 | 满足双栏后，宽度至少 840、有分类且主区保留至少 60% 时试排三栏。默认实际门槛 882 |
| 菜单 | 224 固定宽，长标签省略。显式 `width`、`minWidth` 仍按原优先级 | 内容定宽，默认最小 224，可调下限 64，圆角 8。锚点菜单重排时关闭已脱离或隐藏的触发项。显式坐标菜单按位置展示 |
| 弹框 | 默认最大宽 400，两侧各留 16，键盘与安全区外可用高度的 90% 为上限。短窗整表可滚 | 默认宽 400、圆角 16。空间允许且未传高度时最小高 240。可用宽不足 360 或限高不足 240 时以可见与可操作为先 |
| 半模态 | 默认贴底，横屏宽不超过 480。键盘升降不改变横竖判断 | 默认居中，保留窗口短边 90% 的高度限制。显式类型优先。指定可选 `anchor` 后按触发位置向下或向上展开，空间不足时居中 |
| 按钮与选择 | 单选 52、复选 48 的最小占位与默认 24 的图形分开。父约束过紧时须由页面留空间 | 普通 `rounded` 按钮默认高 40、圆角 8。单选与复选按标定换算 7 mm 触摸或 5 mm 纯指针热区。无标定暂用 40 逻辑像素 |
| 输入 | 触控接管清除悬停，墨屏用实色焦点，搜索和文本选区使用主题色 | 同时接受触摸、鼠标与键盘。列表可独立注册焦点、上下文菜单与双击。示例以单击更新详情，双击分流另有控件测试 |

默认栏宽 240、280、360 与 1 像素分隔为本项目资料示例的起点，可调整。大字号、长文本或重型编辑器需按业务重新确定最小内容宽。`supportsTouch` 默认开启，只有宿主明确不具备触控时才关闭。`logicalPixelsPerMillimeter` 需随显示器实际标定，不能由 DPR 单独推出。已对单选、复选、复选组和开关高度应用热区换算。

断点和尺寸出处见[设备方案](PHONE-PC.md)与[通用 UX 2.1.3.3](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-general-0000001760708152)。PC 几何参考[官方设计资源](https://developer.huawei.com/consumer/cn/design/resource/)的共用 Sketch 文件中 `Controls/Menu/PC/PopupMenu`、`Controls/Button/PC`、`Container/Dialog/PC/BG` 与 `Container/bindSheet/PC`。本库保持显式尺寸与形状参数的语义。

## 测试证据

2026-12-26 本地工作树相对 `5c91e22` 的校验。原有目录 261 个符号及 200 条构造记录逐条检查，枚举值、入参顺序、类型、必填属性与默认值均保留。新增 8 个公开符号，已有构造器仅 `OhosListTile` 新增可选 `focusNode`、`onContextMenu`、`onDoubleTap`。已有顶层函数仅 `showOhosBottomSheet` 新增可选 `anchor`。目录比较不覆盖所有方法体，原测试一并回归。

| 用例 | 已检查 | 仍需验证 |
| --- | --- | --- |
| MP01、MP02 | [同宽菜单、断点、分栏与光标](../../test/adaptive_window_test.dart)，[改名、选中项与滚动位置](../../example/test/adaptive_workspace_test.dart) | 原生缩窗、拖分隔条与跨屏恢复 |
| MP03、MP04 | [旋转、键盘、侧边安全区、极短窗](../../test/adaptive_overlay_test.dart)，相邻项、禁用、鼠标转触控、标定输入 | 实体遮挡、物理尺寸和输入法组合 |
| MP05 | 四主题键盘搜索、Shift+F10、改名、保存、回焦、Esc 和系统返回模拟 | OHOS 输入法、读屏与实际快捷键冲突 |
| MP06 | 两个 Flutter Navigator 同屏独立打开和关闭弹层，草稿不互相覆盖 | 系统多窗、激活、关闭与跨进程恢复 |
| MP07 | 边界及邻值、嵌入窄窗、360 × 240、RTL、1.3 与 2 倍字、减动、旧 API | [42 项双端模拟已执行](DEVICE-COVERAGE.md)，仍需真机对照 |
| MP08 | 本机 `hdc list targets` 未列出设备 | 手机和鸿蒙电脑安装、窗口控制区、性能与真机验收均待补 |

库使用 `ohos/oh-3.35.7-release`，1030 条通过。示例使用 `ohos/oh-3.47.5-release`，启用场景采集后 518 条通过。两个版本分别分析库的 `lib test` 和示例全目录，格式与分析均通过。用旧 SDK 从根目录联合分析，改动前后均在 `example/lib/pages/icons_page.dart` 第 390、419 行报告 3 条 `RegExp` 弃用提示。

ARM64 Release HAP 在隔离的示例目录中以 `--no-codesign` 构建，清单包含 `phone` 和 `2in1`。设备类型读取代码进入 AOT 包。尚未安装或在真机执行。本机 3.47.5 SDK 的 Web 内核为 130，编译器要求 138。Web 兼容性验证使用临时 SDK 副本和匹配的 Web 内核，去掉该内核缺少的 Web 专用 `OperatingSystem.ohos` 分支后构建。未修改安装目录和应用的 SDK 配置。

[预览采集测试](../../example/test/adaptive_preview_test.dart)覆盖五个设备和窗口组合、四类主题以及列表、菜单、编辑三种状态。下列命令从 `example` 运行，字体路径由本机指定。截图为 Flutter 组件测试渲染，未使用鸿蒙系统字体与真实设备窗口。

```sh
flutter test --no-pub test/adaptive_preview_test.dart \
  --dart-define="ADAPTIVE_OUT=$OUTPUT_DIR" \
  --dart-define="SCENE_FONT=$CJK_FONT" \
  --dart-define="SCENE_ICON_FONT=$MATERIAL_ICON_FONT"
```

折叠姿态与折痕分区复用手机和 PC 两个设备类型，见[折叠屏适配及验证](FOLD.md)。[智慧屏](VISION.md)独立处理远距和遥控交互。[座舱](COCKPIT.md)独立处理驾驶限制与主副驾权限。宿主多窗、跨窗拖放及自由框选仍按[五端路线](README.md)推进。
