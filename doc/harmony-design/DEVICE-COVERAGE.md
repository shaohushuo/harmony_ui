# 42 个控件的手机和鸿蒙 PC 核查记录

[自动适配与回退](IMPLEMENTATION.md) · [五端目标](CONTROLS.md) · [设备信号](../../test/device_detection_test.dart) · [交互回归](../../test/device_controls_test.dart)

2026-12-26 在 Flutter 主机测试中复用同一组控件和页面。通过构建参数分别提供系统可能返回的 `phone` 和 `2in1`，不在样本中切换控件代码。另跑 `legacy`，作为同一版本关闭设备默认值的对照。三组测试均不依赖屏幕宽度猜设备。

## 验证范围

| 层次 | 每个控件 | 合计 | 通过条件 |
| --- | --- | --- | --- |
| 手机与 PC [组件渲染](../../example/test/visual_review_test.dart) | 2 端 × 4 主题 × 10 窗口 | 3,360 组 | 设备与主题、预期子控件、状态或尺寸、布局异常、目标边界、PNG 尺寸与非空 |
| 旧模式对照 | 4 主题 × 10 窗口 | 1,680 组 | 同上，设备类型为空 |
| [示例操作](../../example/test/official_cases_test.dart) | 2 端 × 4 主题 × 2 窗口 | 672 组 | 逐项执行示例动作，核对结果或宿主反馈 |
| 二维码截图独立解码 | 3 配置 × 4 主题 × 10 窗口 | 120 张 | ZXing-C++ 2.3.0 逐张读出 `harmony_ui`，包含深底倒色 |

- 主题为浅色、深色、浅墨、深墨。跟随系统使用系统亮度映射已有颜色主题。采用本机黑体和 SDK 的 MaterialIcons，DPR 为 2，截图以逻辑尺寸输出。
- 窗口依次为 320×568（1.3 倍字）、360×780、480×640、600×720、780×360、840×640、1200×800、1440×900、360×240、360×640（2 倍字、RTL 和减动）。交互在 360×780 和 1200×800 执行，使用默认字号。
- 每张截图保留区域坐标和文件摘要。弹层检查指定文字，组合控件检查样本外框和关键子项。边界检查不能排除所有文字裁切或判断视觉还原度。四组总览另做目视抽查。渲染和交互按组合计数，与 Flutter 的测试条目数分开。
- 表内列出实际行为与专项回归点。键盘、快捷键、缩窗、混合输入等专项另见[控件测试](../../test/device_controls_test.dart)、[分栏测试](../../test/adaptive_window_test.dart)、[浮层测试](../../test/adaptive_overlay_test.dart)和[工作区测试](../../example/test/adaptive_workspace_test.dart)。每个示例覆盖代表形态，组合数量不包含所有可选参数的排列。

## 逐项对照

| 序号 | 华为规范与入口 | 手机或共用行为 | PC 规则与边界 |
| --- | --- | --- | --- |
| 01 | [底部页签](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/bottomtab-0000001956787789) · `OhosNavigationBar` | 点选后同步当前页与选中项，保留安全区 | 工作区在宽窗转侧栏，原控件保留底栏语义 |
| 02 | [子页签](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/chipsgroup-0000001929788350) · `OhosTabBar` | 子页签切换并核对默认首项、选中集合 | 操作块组使用紧凑规格，方向键移焦、回车选中、Delete 关闭 |
| 03 | [标题栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/titlebar-0000001929628982) · `OhosAppBar` | 检查两侧按钮可见、标题和新增项目 | 内置标题字阶 16，系统三键避让区由窗口提供 |
| 04 | [导航点](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/swiper-0000001956947629) · `OhosPageIndicator` | 滑动、点击翻页与页码同步 | 方向键、首尾、RTL 翻页，无回调时保持展示 |
| 05 | [文本](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/text-0000001956975261) · `OhosText` | 检查正文级别、换行与截断 | 正文大号 14，独立正文可选，尊重已有选区和禁选 |
| 06 | [分隔器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/divider-0000001956815469) · `OhosDivider` | 列表点击反馈与分隔线宽度 | 共享像素对齐和墨屏策略，分栏边界独立 |
| 07 | [子标题](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/subheader-0000001929816012) · `OhosSubheader` | 长标题和更多操作 | 尾部动作共用焦点与按键激活 |
| 08 | [进度条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/progress-0000001929656644) · `OhosProgressIndicator` | 点击任务更新到完成，环形与条形同测 | 共用确定和等待态，响应减动 |
| 09 | [索引条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/alphabetindexer-0000001956975265) · `OhosAlphabetIndexer` | 滑选，拖动停留 3 秒隐藏浮层 | 方向键与首尾定位，按原字母回调 |
| 10 | [滚动条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/scrollbar-0000001956815473) · `OhosScrollbar` | 滚动后检查内容位移 | 指针与拖柄交互加宽，支持常驻 |
| 11 | [新事件标记](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/badge-0000001929816016) · `OhosBadge` | 大数压缩为 99+，清零后隐藏 | 读出完整数字，圆点独立读出，标记不拦截宿主操作 |
| 12 | [即时反馈](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toast-0000001929656648) · `showOhosToast` | 单窗替换、限时消失、底部避开键盘 | 沿用触发窗口主题，圆角 8、字号 14 |
| 13 | [即时操作](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_snackbar-0000002340726169) · `showOhosSnackBar` | 撤销和关闭，窄窗留边 | 宽窗上限 400，圆角 8，使用宿主消息队列 |
| 14 | [气泡提示](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/popup-0000001956975269) · `showOhosPopup` | 边缘定位、消失与重复打开 | 交互内容捕获局部配置，Esc 关闭，纯提示不抢焦 |
| 15 | [数据可视化](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/datapanel-0000001956815481) · `OhosDataPanel` | 更新读数，保留内容和分段 | 提供数值语义，图表随约束缩放 |
| 16 | [二维码](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/qrcode-0000001929816020) · `ExampleQrCode`（仅示例） | 四模块静区，过期刷新后恢复 | 保持方形，四主题解码检查见下 |
| 17 | [文本时钟](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textclock-0000001929656652) · `OhosTextClock` | 固定时间和实时源切换 | 跟随内置字阶，计时状态独立于窗口布局 |
| 18 | [图片](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/image-0000001956975273) · `OhosImage` | 检查解码、选中装饰与缩放 | 保留图像比例和显式尺寸，系统拖出另验 |
| 19 | [空白](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/blank-0000001956815485) · `OhosBlank` | 展开和收起时检查弹性留白 | 占用本栏剩余空间，表单最大宽由父容器决定 |
| 20 | [按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/button-0000001929683228) · `OhosButton` | 按下不提交，抬起后仅执行一次 | 普通非圆按钮默认高 40，rounded 圆角 8，保留形状和显式尺寸 |
| 21 | [下拉按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/select-0000001957001873) · `OhosSelect` | 选项回传，保留勾选配置 | 紧凑触发器和菜单小圆角，键盘走菜单路由 |
| 22 | [状态按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/togglebutton-0000001956842045) · `OhosToggleButton` | 校验按下后状态变化 | 圆角 8，悬停与激活分开 |
| 23 | [操作块](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/chips-0000001929842624) · `OhosChip` | 选中与关闭分离 | 28 高、圆角 8，Delete 单独关闭 |
| 24 | [工具栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toolbar-0000001929683232) · `OhosToolbar` | 点击操作更新活动索引 | 共享焦点与图标语义，窗口中的摆放由页面决定 |
| 25 | [核心操作栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_actionbar-0000002306891560) · `OhosActionBar` | 播放、暂停、录音与标记 | 共享键盘激活，保留单一动作回调 |
| 26 | [菜单](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/menu-0000001957001877) · `showOhosMenu` | 默认宽 224，窄窗按可用空间收缩 | 内容定宽，右键和 Shift+F10，定位随锚点重新计算 |
| 27 | [文本选择菜单](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textselection-0000001956842049) · `OhosSelectionToolbar` | 长按选区及内建操作 | 输入框与独立正文复用操作栏和主题选色 |
| 28 | [文本框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textinput-0000001957012557) · `OhosTextField` | 输入值与编辑态、键盘和长文本 | 填充框小圆角，内联与显式胶囊保留原形态 |
| 29 | [搜索框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/search-0000001956852741) · `OhosSearchBar` | 输入过滤、清除与取消 | 工作区 Ctrl+F，Esc 复用取消或失焦，避开输入法组合 |
| 30 | [数字加减](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/counter-0000001929853284) · `OhosCounter` | 点加至边界，长按和取消 | 编辑模式方向键，按钮共用键盘激活 |
| 31 | [图案锁](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/patternlock-0000001929853902) · `OhosPatternLock` | 错误、取消、重绘与提交 | 方向键移动、空格加点、回车提交、Esc 丢弃草稿 |
| 32 | [勾选](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/checkbox-0000001957012561) · `OhosCheckbox` | 默认圆形，48 热区，区分选中与禁用 | 默认热区 40，分组 Shift 连选和 Ctrl+A 跳过禁用项 |
| 33 | [开关](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toggleswitch-0000001956852745) · `OhosSwitch` | 48 最小高度，边缘触摸与拖动取消 | 40 默认高度，Space 单次提交，窄约束保持轨道尺寸 |
| 34 | [单选框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/radio-0000001929853288) · `OhosRadio` | 默认 24 图形与 52 热区独立 | 默认热区 40，方向键跳过禁用项 |
| 35 | [评分条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/rating-0000001929853906) · `OhosRatingBar` | 触点、拖动与半星 | 方向键按步长变化，RTL 水平反向，展示态不响应 |
| 36 | [滑动条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/slider-0000001957012565) · `OhosSlider` | 拖动更新数值 | 复用框架滑动和键盘操作，颜色服从视觉策略 |
| 37 | [选择器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/picker-0000001956852749) · `OhosWheelPicker` | 滚轮和日期切换，修复非循环索引 | 每列单独键盘定位，日历 PageUp 和 PageDown 限界翻月 |
| 38 | [色彩选择器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/color-picker-0000002574393143) · `OhosColorPicker` | 短窗可滚动至编辑器，校验选择结果 | 色块、收藏支持焦点和色值名称，十六进制保持从左向右 |
| 39 | [分段按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/segmentbutton-0000001929853292) · `OhosSegmentedButton` | 单选与多选、选中标记 | 底板和滑块统一小圆角，RTL 首末项圆角镜像 |
| 40 | [列表](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/list-0000001929853910) · `OhosListTile` | 行选中、单击与长按 | 紧凑行，单击、双击、右键和键盘菜单独立 |
| 41 | [弹出框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/dialog-0000001957012569) · `showOhosDialog` | 避让键盘与安全区，短窗整表滚动 | 宽 400、可用时最小高 240，归属最近的 Navigator |
| 42 | [半模态面板](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/bindsheet-0000001956852753) · `showOhosBottomSheet` | 默认贴底，横屏限宽 480 | 默认居中，可传 anchor 靠近触发项，受短边 90% 上限约束 |

## 复现

库 SDK 使用 `ohos/oh-3.35.7-release`，示例 SDK 使用 `ohos/oh-3.47.5-release`。分别准备好依赖，Python 环境需有 Pillow。指定字体、SDK 与独立输出目录后从仓库根执行。省略 `--example-flutter` 时，两个工程共用 `--flutter` 指定的 SDK，需满足示例的 Dart 版本要求，且跳过额外场景交互。

```sh
python3 tool/device_review.py "$OUTPUT_DIR" \
  --flutter "$LIB_FLUTTER/bin/flutter" \
  --example-flutter "$EXAMPLE_FLUTTER/bin/flutter" \
  --font "$CJK_FONT"
python3 tool/device_review.py --audit-only "$OUTPUT_DIR"
```

输出目录的 `index.html` 提供规范链接、主题与窗口切换、原图和手机与 PC 对比。存在本地官方镜像时可展开参考图。检查摘要在 `checks.json`。可额外安装 `zxing-cpp` 后独立检查二维码。

```python
from pathlib import Path
from PIL import Image
import os
import zxingcpp

paths = list(Path(os.environ["OUTPUT_DIR"]).glob("*/*/*/qrcode.png"))
assert len(paths) == 120
for path in paths:
    with Image.open(path) as image:
        result = zxingcpp.read_barcode(image)
        assert result and result.text == "harmony_ui", path
```

## 尚需现场确认

应用自行提供具体命令、列表数据与窗口可用区。勾选组的快捷键限定在同一配置下已挂载、可用的成员。大数据虚拟列表的跨屏框选、跨窗拖放、系统标题栏与子窗协作仍需宿主接入。热区物理尺寸、系统实际设备类型、输入法、真实读屏与相机扫码需在目标设备复核。折叠状态见[折叠屏逐项验证](FOLD.md)。智慧屏见[遥控与指向逐项验证](VISION.md)。智能座舱见[主副驾和低干扰逐项验证](COCKPIT.md)。
