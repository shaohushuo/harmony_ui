# harmony_ui 的 Harmony Design 五端实施计划

**手机与鸿蒙 PC 已接入自动适配。** [42 项控件自动化验收](DEVICE-COVERAGE.md)提供适用范围和复测方法。 见[接入方式与验证记录](IMPLEMENTATION.md)和[手机与鸿蒙 PC 适配方案](PHONE-PC.md)。在示例画廊打开「手机与电脑」，点右上角的设备名切换配置。缩放窗口、打开资料、重命名或撤销即可检查页面是否保持状态。

规划阶段的资料、代码基线和实施拆分以 2026-12-26 的 `b238634`、[harmony_ui 0.6.3](../../pubspec.yaml) 与华为[设计首页](https://developer.huawei.com/consumer/cn/design)为基准。以下 S0–S8 是建议工作顺序，均不代表产品已适配。目标为手机、折叠屏手机、鸿蒙电脑（含折叠电脑）、智慧屏和智能座舱。已有平板能力继续做兼容回归，不新增平板或其他终端专项。

| 要解决的问题 | 直接使用的材料 |
| --- | --- |
| 规范来自哪一页，怎么取 Markdown 和设计资源 | [资料索引](SOURCES.md)，160 个网页及 MD 直链、官方资源包、开发实践和 13 类行业案例 |
| 页面转场、手势和动效如何接入与复验 | [动效与转场](MOTION.md)，含通用 UX 十项场景和示例截图采集 |
| 哪些能力已经有源码或测试 | [当前基线](BASELINE.md)，按固定提交定位实现、测试和缺证据项 |
| 每个控件上五端具体改什么 | [42 个控件 × 5 类设备](CONTROLS.md)，210 个待验证的任务点和现有公开入口 |
| 怎样验收，哪些是官方必须项 | [UX 条款清单](UX.md)，95 条应用标准、9 条元服务特有项、8 组座舱专项检查 |

## 先做的四个决定

1. **保留一个组件库。** 同一业务动作共用控件、数据和语义，页面结构、交互规则与尺寸按环境变化。已识别的鸿蒙手机和 PC 自动选用设备默认值，未识别设备保留旧默认值。
2. **分开判断设备、窗口、输入和偏好。** 360 vp 的电脑分栏仍能右键，接了鼠标的手机仍要支持触屏。智慧屏和车机即使分辨率相同，热区、焦点和允许的任务也不同。
3. **平台接入从第一阶段就做可行性验证。** 目前[示例宿主](../../example/ohos/entry/src/main/module.json5)仅声明 `phone`、`tablet`、`2in1`。五类设备都是设计目标。能否安装、获得输入事件、使用窗口和语音能力，要按具体设备、引擎、SDK 和宿主权限逐一证明。
4. **分开交付组件、示例和宿主能力。** 组件库负责样式、布局、反馈、语义和可组合的操作。示例负责完整任务和示范数据。窗口、系统条、流转、通知、授权、支付、语音和车况由宿主接入。缺少系统能力时提供明确降级，并在支持表里保留缺口。

## 从设计理念到可观测结果

依据华为[设计理念](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-concepts-0000001795698445)及[通用设计基础](SOURCES.md#通用设计基础)。左列是设计方向，右两列是项目方案。

| 方向 | 在库中落实 | 如何证明 |
| --- | --- | --- |
| One，以人为本 | 字级、图标、对比度、命中区和操作优先级随使用距离与输入变化。支持放大、读屏、减动、单手及替代输入 | 同一任务用触摸、键盘、遥控独立完成。比较目标尺寸、焦点可见性、可读名称、错误恢复和操作次数 |
| Harmonious，物理体验与界面一致 | 以光、材质、边界和运动表达层级。按下、移动、离手与取消可连续响应。装饰受视觉策略约束 | 用同一触点轨迹比较背景复杂度、明暗主题、减动与墨屏。关闭特效后层次、焦点和结果仍可辨 |
| Universe，跨设备连续 | 任务状态独立于布局。手机单栏、折叠分区、电脑多窗、智慧屏远距和车内低干扰各有适合的路径 | 旋转、开合、缩窗、换输入及经宿主授权的跨端接续前后，对比任务标识、位置、草稿、选择和播放进度 |
| 全球化、无障碍、数字健康与隐私 | 默认文案可替换，处理 RTL、长文、多语数字与日期。通知可收敛，避免无意义动效，敏感信息不随意跨端 | 检查镜像例外、文本放大、读屏顺序、拒绝权限后的操作、无敏感数据日志和非必要打断 |

## 实施顺序和交付物

每行可拆成独立合并请求。S0 的真机与宿主验证尽早并行，S4–S7 在公共方案稳定后可分支开发。S8 的系统能力按各设备进度接入，最后汇总证据。

| 阶段 | 前置 | 改动与交付 | 完成条件 |
| --- | --- | --- | --- |
| S0 范围与宿主 | 本轮资料 | 锁定 SDK、设备型号、可用引擎与团队能拿到的测试设备。做最小页面安装、返回、事件、窗口、状态订阅探针。为每项指定库、示例或宿主责任方 | 五端各有一份可用、缺失、未知能力表及证据。未知项有模拟输入和真机复测方法 |
| S1 环境与布局 | S0 协议草案 | 扩展响应式模块和页面容器，加入窗口比例、分区、避让、可用输入、设备规则及可注入测试数据。保留原三档栅格 | 同宽异端、同端异窗、嵌套窄栏、姿态变化和无宿主回退均有测试 |
| S2 设计基础与交互 | S1 | 补齐语义令牌、字体和图标、光感动效、输入归一、焦点可见性、语义和弹层定位，完成首个跨端列表案例 | 四种外观下，点击、键盘、遥控与取消均不重复回调，弹层关闭可恢复，物理尺寸不可得时明确标记 |
| S3 手机基线 | S1、S2 | 按[控件表](CONTROLS.md)分三批完成导航与容器、操作与输入、选择与展示。补横竖屏、手势、键盘和系统区域 | 42 行均有执行记录，关联的公开变体逐个标记。适用的通用必须项有测试或宿主证据 |
| S4 折叠屏 | S1、S2 及手机主流程 | 折痕分区、悬停、开合恢复、双折叠、三折叠、阔折叠示例。与宿主平行视界互斥处理 | 实测开合连续性、任务状态和上下屏弹层去向，覆盖 4.1、4.2 与适用大屏条目 |
| S5 鸿蒙电脑 | S1、S2 | 适配窗口、标题区、密度、分栏、菜单、选区和快捷键。宿主接多窗、状态栏和折叠电脑 | 不用鼠标可完成主流程，鼠标与触控板能选取和拖放，窗口改变不失焦，覆盖 3.4、5.1 |
| S6 智慧屏 | S1、S2 | 远距排版、双遥控交互、焦点分区、三种页面框架、播放器与设置案例 | 方向遥控与指向遥控各自走通，安全区和物理命中实测，覆盖 6.1–6.4 |
| S7 智能座舱 | S0 车端能力与 S1、S2 | 分别设计车载应用和 HiCar，接入屏位、可用区域、车况、语音与日夜模式。提供受限模式模拟器 | C01–C08 逐项有结果，缺车端证据只标模拟，不能宣称行车可用 |
| S8 系统与发布 | 各端分别达到条件 | 宿主协议、13 类案例、对照报告、迁移说明、支持版本表与公共 API 文档 | 分设备公布已验证能力、未决项、限制及证据，任何一端的通过不替其他端背书 |

## 第一批改动可以怎样拆

| 顺序 | 起点 | 实施内容与先写的失败用例 |
| --- | --- | --- |
| 01 | [设备范围约定](../../AGENTS.md)与 [contract.json 的 I9](../ai/contract.json) | 已同步手机和 PC 的自动识别与回退策略。其他端按设备分别验证。 |
| 02 | [ohos_responsive.dart](../../lib/src/widgets/ohos_responsive.dart)、[几何常量](../../lib/src/theme/ohos_geometry.dart) | 新的窗口与分区计算先实现为纯函数。输入同样的 360 vp 宽度，分别模拟手机、电脑和折叠屏单栏，断言栅格相同但输入、菜单和安全区策略可不同 |
| 03 | [按压反馈](../../lib/src/widgets/ohos_press_feedback.dart)、[视觉策略](../../lib/src/theme/ohos_visual_policy.dart)、[单选](../../lib/src/widgets/ohos_radio.dart) | 分开视觉轮廓和可点区域，补墨屏实线焦点。先测小图标边缘命中、相邻项不重叠、禁用不获焦、切换键鼠和触摸不误激活 |
| 04 | [菜单](../../lib/src/widgets/ohos_menu.dart)、[弹框](../../lib/src/widgets/ohos_alert_dialog.dart)、[半模态](../../lib/src/widgets/ohos_bottom_sheet.dart)、[已有用例](../../test/overlay_adaptation_test.dart) | 集中计算锚点、目标分区、键盘避让、可用宽高与焦点归还。打开后再缩窗、开合、弹键盘，检查拖动能力和几何一起变化 |
| 05 | [example](../../example/lib)、[原视觉评审](../visual/README.md) | 新增设备与输入预览，复用原案例和采集路径。用同一列表的选中、撤销与弹框完整验证 01–04，输出每端官方图、改前、改后、差异和测试链接 |

01–05 是工作拆分。首批已覆盖设备配置、窗口分栏、混合输入、基础弹层与资料示例。逐项边界见[实施记录](IMPLEMENTATION.md)。

## 公共层怎么设计

### 环境与状态

- 每个窗口持有独立的设备信息、窗口几何、可用输入与最近输入、像素与物理尺寸标定、字体缩放、方向、明暗和减动偏好。宿主可以附带折痕矩形、姿态、系统保留区、光感偏好和车端允许的动作。未知值单独表达，不能把缺失折痕当作已确认展开。
- 先把屏幕坐标换算到窗口，计算安全分区，再和组件所在容器求交。系统区域、键盘、挖孔和铰链去重。按触发点选分区，再计算栅格、内容和弹层。小容器内用可用宽度减边距与上限取小，文本受约束并处理省略或换行。
- 由应用持有当前任务、导航栈、选中对象、滚动锚点和输入值。布局替换时按稳定标识恢复，避免按列表下标恢复错项。窗口缩放期间不新建控制器，已打开的弹层重新定位。焦点目标消失时回到最近的有效项。跨设备只传宿主许可的最小业务状态。
- 设备信息通过可替换的数据源进入库，核心包不直接依赖特定设备 SDK。宿主能力先在 example 验证，有独立复用需求再拆适配包。保留 [唯一公开入口](../../lib/harmony_ui.dart)，避免每个组件都增加一套设备开关。

### 窗口与视觉

| 主题 | 采用的依据 | 工程动作 |
| --- | --- | --- |
| 窗口 | [布局基础](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-layout-basics-0000001795579413)的图 0000002321861782 和[响应式布局](https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-multi-device-responsive-layout) | 宽度在 320、600、840、1440 vp 分界，高宽比 H/W 在 0.8、1.2 分界，等号进后一档。小于 320 作为极窄容器压力场景。零宽和无限约束不直接相除 |
| 栅格 | [同章窗口栅格图与正文](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-layout-basics-0000001795579413.md) | 保留 `OhosWindowSize.fromWidth` 的 600、840 vp 和 4、8、12 列，最大内容宽 2220 vp。五档窗口与三档列数并存。按场景选疏密，验证大窗 20 vp 沟槽 |
| 视觉令牌 | [色彩](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/color-0000001776857164)、[圆角](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/corner-radius-parameter-0000002556468705)、[间隔](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/interval-parameter-0000002562577161) | 基础值映射到语义角色，再按设备和控件覆盖。分开处理物理屏边、窗口栅格、组件内部留白和关键操作安全区，避免多层重复加边距 |
| 排印与图标 | [黑体](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/font-0000001828772001)、[排版](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/typography-0000002622688363)、[Symbol](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-icons-0000001929854962) | 对照字体角色、字号、行高、字重、语言回退和图标对齐。系统字体无法提供可变轴或分层符号时列替代方案，图标热区与图形尺寸分开 |
| 沉浸光感 | [场景规范](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/immersivelight-0000002612101053) | 保留五档材质，顶部 ultraThin 配渐隐、底部 thin 配蒙层、一般表面 regular、临时浮层 thick、大型弹层 ultraThick。用户强、均衡、弱三档为独立偏好。宿主有信号才联动，缺失时保留现有效果并标为 Flutter 近似 |
| 运动 | [动效属性](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/animation-attributes-0000001797117229)、[手势动效](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/gesture-animation-0000001797038213) | 分开定义按压、手势跟随、转场和状态指示。验证按下、移动、松开、取消与打断。非线性形变独立做原型，对照参考轨迹、回弹和帧耗时，未验收不设默认。空间影音、重建等系统能力仅在宿主示例验证交接 |

组件默认值按 `pattern.json → float_sys.json → float.json → source/*.ets → 对应设备标注图` 核实，使用 [token_lookup.py](../../tool/token_lookup.py)。缺少令牌时留来源和适用范围。`OhosThemeData` 决定颜色，`OhosVisualPolicy` 负责表现。禁止在组件读 `theme.monochrome` 分支。新增主题值对象实现 `==` 和 `hashCode`。墨屏用实色线、内描边和留白，停用装饰性模糊、发光、阴影和长动画，保留必要状态反馈。
## 五端分别怎样验收

手机和电脑按[手机与 PC 适配方案](PHONE-PC.md)实施。这里列出五类设备的共同验收口径与各自例外。设计单位见[华为术语](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001760867048)。Flutter 逻辑像素到 vp 的关系须在目标宿主校准，fp 另受系统字号影响。毫米和厘米需要面板实际尺寸与像素标定，单靠 devicePixelRatio 无法证明物理热区合格。

| 设备 | 输入和热区要求 | 关键验收任务 |
| --- | --- | --- |
| [手机](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/phone-0000001776694632) | 触控至少 40 × 40 vp，主要操作推荐 48 × 48 vp | 单手搜索、横屏编辑、底部提交、系统返回，全程避让键盘和挖孔 |
| [折叠屏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/folding-screen-0000001929865346) | 同手机，按有效分区重排，主操作不跨折痕 | 阅读、会话和视频在开合、旋转、分屏中保持状态 |
| [鸿蒙电脑](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/concept-0000002353669657) | 指针至少 5 mm，触控至少 7 mm，两者都要支持时按各输入实测 | 同一任务分别走键盘、鼠标、触控板与触摸，连续缩放和跨窗返回 |
| [智慧屏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/vision-0000002321377950) | 指向热区最低 2.5 cm，推荐 4 cm | 指向和方向走焦分别完成找片、播控、开关菜单与返回 |
| [智能座舱](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-basic-experience-0000002592646356) | 触控最低 10.7 mm，推荐 15.4 mm，验证可达与遮挡 | 在受控台架注入日夜、驾驶与驻车变化，验证语音和触摸权限一致 |

前三类及智慧屏热区依据[通用 UX 2.1.3.3](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-general-0000001760708152)。各端独立保存实测尺寸和边缘命中结果。

### 折叠屏手机与折叠电脑

[实施与验证记录](FOLD.md)包含现有组件接入方式、原生窗口数据来源、42 项四主题矩阵和真机待验项。

- [双折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-0000002352875141)验证外屏列表进入详情后展开为主从栏，再合回当前详情。记录列表锚点、播放点、输入法、选区与可见焦点。对[三折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/trifold-0000002352915021)提供多个折痕和分区输入，测试单、双、三屏往返，允许按内容选择栏数。
- [阔折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/flip-0000002321233974)先看可用高度。收紧标题、搜索转图标、索引分段、底栏悬浮，弹窗高度按[大屏 3.2.1.3](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-large-screen-0000001807707561)检查，小于扣除系统栏后高度的 90%。
- [悬停 4.1.3、4.1.4](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-foldable-screen-0000001807866557)限适用视频、直播、通话、会议、拍摄等场景。上屏显示，下屏操作，弹框和半模态到下屏，菜单跟触发侧。中线向上 16、向下 40 vp 的避让带与真实不可用区取并集。
- [折叠电脑](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-pc-0000002322600098)遵守电脑的同屏反馈。中轴建议避让 46–64 vp，按硬件区域核对。软键盘和磁吸键盘占用下屏时重新计算可用区。缺少姿态信号时按普通窗口响应，保留“姿态未验证”。

### 智慧屏

[实施与验证记录](VISION.md)列出自动识别、遥控操作、42 个样本的走焦和展示预期、窗口矩阵与物理设备待验项。

- [智慧屏 UX](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-vision-0000002360813381)规定全屏关键目标左右各避让 56 vp，上下各 22 vp。[间隔参数](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/interval-parameter-0000002562577161)中的页面边距为水平 48、垂直 27 vp。内容和可操作目标各算边界，同时受限时取交集，背景可延伸。
- 电视文字和界面图标分别至少 14、22 vp，深色正文对比度推荐 11∶1 至 15.1∶1。弹框宽小于屏宽 36%，高小于屏高 80%。同时测 1.5–4 m 的可读性。选取沉浸影音、分栏设置、通用页签三类页面。
- 依[焦点导航](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-focus-0000001748650376)建立分区和方向邻接。默认焦点、跨区、长按连发、滚动加载、焦点项移除、遮罩与返回均有断言。依[光标交互](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-cursor-0000001795531205)逐项查悬停。指向转走焦只移动焦点，确认才执行。Home、电源、音量等由系统处理。

### 智能座舱

[座舱接入与 42 项验证](COCKPIT.md)记录 S7 组件层实现、模拟验证及实车待验项。

将[车载应用](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-application-architecture-0000002592486434)和 [HiCar](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-hicar-0000002592646358)分开演示。前者覆盖侧栏、窄分屏、卡片与播控，后者覆盖常显系统条和导航分屏。驾驶员、乘员、驻车与行驶是独立输入。未知或失联按项目保守策略限制分心操作，不能从屏幕方向推断坐席。

[座舱概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-overview-0000002592486432)要求考虑驾驶视野、硬件遮挡和可见即可说。实际遮挡由车型与安装位置决定。语音、方向键、触控共用动作权限。主驾切入行驶时撤销受限面板、停止分心内容并妥善保留草稿。详见[座舱专项检查](UX.md#智能座舱专项)。仪表、HUD 和车辆控制由车端系统负责。

## 验证、交付与待确认事项

| 层级 | 怎么验证 | 交付证据 |
| --- | --- | --- |
| 规则 | 每个宽度断点前后各 1 vp 及等值，高宽比临界点两侧和等值，2220 vp 上限，非有限约束、多个铰链和键盘覆盖 | 纯函数输入、预期值、失败反例 |
| 控件 | 42 项逐端建立适用表，展开公开变体。覆盖浅色、深色、浅底墨屏、深底墨屏。跟随系统额外测热切换。交互项测正常、禁用、按下、悬停、聚焦、选中和取消中适用的状态 | 每个控件、主题、视口、状态的测试或明确不适用理由 |
| 组合 | 复用[42 个代表案例](../../example/lib/official/catalog.dart)、[8 个示例场景](../visual/SCENES.md)与[光感案例](../visual/OFFICIAL.md)，补齐 D147–D159 的行业任务。每端至少小窗、典型窗和宽窗，文字 1.0、1.3、2.0 倍作为项目测试值 | 官网参考、改前、改后同项对照，差异、根因、可接受范围和复测链接。参考条件不同不计算还原百分比 |
| 设备 | 记录型号、OS、引擎提交、屏幕物理尺寸、窗口模式和输入设备。测试真实返回、输入法、读屏、焦点、姿态、跨窗和语音。按设备刷新率采 UI 与光栅帧耗时、掉帧、峰值内存及减动对照 | 区分 Flutter 测试、Web 预览、HAP 构建、模拟器与真机。逐端附轨迹、录屏和性能数据 |
| 发布 | 分设备统计适用、通过、失败、待宿主、未测与不适用。先过适用的必须项及条件触发项，推荐项逐条记录差异，当期不做的注明原因 | 支持表只对有证据的型号、输入和版本作承诺。设计稿能打开、截图正常、构建成功均不能单独证明已支持 |

实施阶段每批改库后执行 [AGENTS.md](../../AGENTS.md) 的生成、分析、格式和清代理测试，库与 example 分别跑。根目录 [OHOS Flutter 3.35.7](../../.fvmrc)、[示例 3.47.5](../../example/.fvmrc) 与[上游 stable CI](../../.github/workflows/ci.yml) 分开记结果。变更涉及 SDK 接口时验证最低目标可用和上游弃用情况。构建 HAP 清除 `NODE_OPTIONS`。旧应用保持原构造和默认行为，涉及静默变化先出迁移说明及前后用例。

**下一批**　补齐手机和 PC 的宿主与真机验证，继续按控件表扩展。折叠屏和智慧屏补齐真机验证，座舱接入可信车况、屏位和语音服务，按车型做台架验证。没有宿主信息时保留原设备默认行为，应用可按窗口覆盖。
