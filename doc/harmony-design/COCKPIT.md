# 智能座舱适配与验证

基于华为[智能座舱概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-overview-0000002592486432)、[基础体验](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-basic-experience-0000002592646356)、[HiCar](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-hicar-0000002592646358)和[项目 C01–C08 检查表](UX.md#智能座舱专项)。下列受限项、布局阈值与模拟数据是本库的实现选择。验证范围为 Flutter 模拟与未签名 HAP 构建，仍需车型台架和整车验收。

## 无需改动已有控件

- 鸿蒙原生进程通过 `OH_GetDeviceType()` 读到 `car` 即启用座舱。车况或屏位未知时自动采用受限策略。手机、电脑、智慧屏或 `legacy` 预览配置不能覆盖真车标识。开发机用 `--dart-define=HARMONY_UI_DEVICE=car` 验证。读取不到设备类型时保留原有默认行为，已知车载宿主应主动安装座舱作用域。
- `OhosDeviceScope.isCockpitOf(context)` 查询座舱能力。`deviceOf` 此时返回空值，原有 `OhosDeviceType` 仍只有手机和电脑。屏宽、RTL、鼠标、地理位置和车速为零均不能推断驾驶权限。
- 将已有 `OhosTheme` 保持在 `MaterialApp` 外层。车端如需开放驻车操作、提供主副驾信息或在手机上启动 HiCar 投屏，在**每个对应窗口**的导航器和主题上方订阅可信宿主状态。控件和弹层共享同一份实时状态。局部放在某个页面内部的状态不能保护外层导航器。
- 宿主负责信号有效期、来源鉴别和窗口绑定。断连、过期或切换座席时，立即发布 `disconnected` 或未知快照、清空授权并取消进行中的敏感任务。不要缓存上次驻车权限。库无法发现宿主停止更新的陈旧值。HiCar 在投屏仍存在时保留受限作用域，避免回退到手机交互。

```dart
import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

Widget cockpitWindow(
  ValueNotifier<OhosCockpitData> vehicle,
  OhosThemeData theme,
  Widget home,
) => ValueListenableBuilder<OhosCockpitData>(
  valueListenable: vehicle,
  child: MaterialApp(home: home),
  builder: (_, snapshot, app) => OhosCockpitScope(
    data: snapshot,
    child: OhosTheme(data: theme, child: app!),
  ),
);
```

初始值用 `OhosCockpitData()`。日夜信号由宿主映射到现有主题。车端需要分别给出行车状态 `travel`、屏位 `seat`、副驾屏隔离确认 `passengerIsolated`、右舵 `rightHandDrive`、窗口几何和允许的动作。右舵仅影响布局。

| 车端状态 | 内建复杂控件 | 已登记的业务动作 |
| --- | --- | --- |
| 已知屏位、明确驻车 | 可用 | 按许可集合检查 |
| 行驶中的主驾、共享屏、未隔离副驾 | 受限 | 仅许可的简短操作 |
| 行驶中的独立副驾，宿主确认隔离 | 可用 | 按许可集合检查 |
| 车况未知、座席未知或断连 | 受限 | 全部拒绝 |

普通按钮无法从任意回调推断业务风险。用 `OhosCockpitGate(action: 'library', complex: true, child: ...)` 管理复杂入口，并在执行点用 `OhosCockpitScope.invoke(context, 'library', openLibrary, complex: true)` 复核。触摸、快捷键、深链和语音共用动作 ID、复杂度和 `approvedActions`，语音另需 `voice: true` 与 `voiceAvailable`。异步操作在提交前重新检查权限和窗口归属。自定义路由、原生视频、第三方控件和车端服务由宿主独立管控。组件层无法替代业务授权。仪表、HUD、车辆控制及行车安全判定不在本库范围内。

## 布局与交互

- **C01–C03**　通用热区按宿主标定的每毫米逻辑像素数乘 15.4 计算，未知时暂用 56 逻辑像素。硬约束和显式尺寸仍可能压缩目标。默认正文 18，保持用户字号缩放。四主题测试在页面底、卡片底上合成正文和强调色，检查浅底正文至少 7∶1，深底 10∶1 至 17∶1，强调色至少 3∶1。仍需实测 10.7 mm 最低热区、图标轮廓、相邻间距、光照与各车型可达性。
- **C04、C06**　`OhosScaffold` 的 `bottomNavigationBar` 直接为 `OhosNavigationBar` 且可用窗口至少 840 × 360 时，改用 104 宽的驾驶侧导航，窄窗保留底栏。横排弹窗按钮通过可选 `OhosDialogAction.primary` 将强调项置于驾驶侧，默认沿用传入优先级。方向与 RTL 分开。业务自行安排驾驶关键信息。
- **C05、C08**　进入限制状态撤销库内复杂弹层、编辑和易分心内容，简化手势、动画和反馈。恢复后由用户重新打开面板。画廊的[随行电台](../../example/lib/pages/cockpit_page.dart)演示播放状态、搜索草稿、主副驾切换、媒体键与模拟语音。只有非座舱预览可手动切换场景，真车默认等待授权。演示不采集声音、不播放音频。
- **C07**　按窗口本地逻辑坐标取平台内边距、`systemInsets` 和无遮挡可达矩形 `usableArea` 的交集。已扣除系统栏的宿主显式传零。`hiCar: true` 且未提供系统栏时，预览按高宽比大于 1/2 留左侧 64，小于 1/2 留底部 64，相等时两侧均留。正式集成传入实际区域，复杂遮挡由宿主先转换为可达矩形。

## 逐项核查

每行对应[控件清单](../visual/review.json)的一个标识。展示控件检查布局，交互控件另在驻车态回放官方案例。以下为主驾行驶和失联时的检查重点，通用按钮的业务许可由宿主登记。

| 标识 | 核查要点 |
| --- | --- |
| alphabetindexer | 索引条收起，避免密集字母拖选。 |
| badge | 新事件标记随内容布局，核对数字与锚点。 |
| bindsheet | 半模态面板关闭，禁止再次打开，保留底层页面。 |
| blank | 空白按可用区分配，不占用系统栏。 |
| bottomtab | 页签保留选择，宽窗在页面导航插槽内改用驾驶侧导航。 |
| button | 按钮采用座舱热区，短按动作由业务判断许可。 |
| checkbox | 勾选保留短按与选中反馈。 |
| chips | 操作块检查标签、触控范围与窄窗裁切。 |
| chipsgroup | 子页签检查选中项和横向空间。 |
| color | 色彩选择器收起，不提供连续取色。 |
| component_actionbar | 核心操作栏检查图标、按钮与文案空间。 |
| component_snackbar | 撤销即时操作条，避免滞留的附加操作。 |
| counter | 数字加减保留单步，停止长按连发和直接编辑。 |
| datapanel | 数据可视化在可用区内展示。 |
| dialog | 关闭弹出框，禁止重新打开。驻车时验证强调项与驾驶侧。 |
| divider | 分隔器核对实线和主题可见性。 |
| image | 图片收起并停止监听图像流，避免动态图持续播放。 |
| list | 列表检查行高、标签和尾部内容，关闭滑动操作并撤销未完成的滑删。 |
| menu | 菜单退出并阻止新菜单。 |
| patternlock | 图案锁收起，取消当前手势。 |
| picker | 选择器收起，关闭选择弹层。 |
| popup | 气泡提示撤销，锚点仍在可用区内。 |
| progress | 进度保留静态呈现，减少循环动画。 |
| qrcode | 二维码收起，检查主驾截图不可解码，驻车及独立副驾可解码。 |
| radio | 单选框保留短按与选中状态。 |
| rating | 评分条收起，避免精细拖动。 |
| scrollbar | 滚动条取消直接拖动。 |
| search | 搜索框移出编辑树，关闭输入法。 |
| segmentbutton | 分段按钮保留点选，关闭拖选，核对选中反馈与大字空间。 |
| select | 下拉按钮收起，阻止打开选项。 |
| slider | 滑动条改用加减按钮，按范围和步长调整。 |
| subheader | 子标题检查附加文字与操作区。 |
| swiper | 静态页码保留。交互导航点和轮播内容收起，停止自动翻页和拖选。 |
| text | 文本取消跑马灯，保留静态内容。 |
| textclock | 文本时钟检查读数与可用宽度。 |
| textinput | 文本框移出编辑树，恢复驻车后保留同一页面内的草稿。 |
| textselection | 文本选择菜单收起，移除操作语义。 |
| titlebar | 标题栏检查标题、返回与尾部按钮。 |
| toast | 即时反馈撤销，防止后续提示遮挡。 |
| togglebutton | 状态按钮保留点击和切换反馈。 |
| toggleswitch | 开关保留短按，取消拖动。 |
| toolbar | 工具栏检查图标、标签和大字号排列。 |

## 复现

[窗口数据](../../test/fixtures/cockpit_windows.json)含 400×480、520×600、864×480、720×960、960×540、1280×640、1440×900、1920×720。包括窄窗、竖屏、右舵 RTL 大字、遮挡、HiCar 分屏和系统栏临界比例。

```sh
python3 tool/device_review.py "$OUTPUT_DIR" --cockpit --qr \
  --flutter "$FLUTTER" --example-flutter "$EXAMPLE_FLUTTER" --font "$CJK_FONT"
```

两个工程先分别准备 Flutter 依赖。Python 需要 Pillow，解码需要 zxing-cpp。打开输出目录的 `index.html` 查看对照，`checks.json` 保存图片摘要及驻车样例边界。`--audit-only` 仅复核已有截图。

- 42 × 四主题（浅、深、墨水浅、墨水深）× 八窗口，共 1,344 组。同一页面连续验证驻车、主驾行驶、隔离副驾行驶、失联，共 5,376 个状态样本。前三态保留 4,032 张渲染图，失联执行断言。
- 示例使用相同矩阵回放驻车交互，另存四主题六场景共 24 张图。自动化检查覆盖边界、异常、敏感语义、弹层撤销、键盘、状态与截图。二维码预期 64 张解出原文，32 张主驾截图无可解码内容。
- 真实设备标识、车况时效、屏位隔离、驾驶侧遮挡、系统栏、触达、日夜传感器、语音服务和车辆准入需另行验证。
