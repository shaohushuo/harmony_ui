# 42 个控件的五端实施表

[主计划](README.md) · [证据基线](BASELINE.md) · [UX 验收](UX.md) · [官方控件概览](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/general_overview-0000001929599380) · [现有逐项差异](../visual/CHECKLIST.md)

手机与鸿蒙 PC 各项目的实际进度见[双端核查记录](DEVICE-COVERAGE.md)。

**读法**　每行首列链接到华为原文，第二列链接到 0.6.3 公开入口对应的源码。其余五列共 210 个项目核查点，均为计划。每格先判适用性，再验证或记录替代方案。尤其是座舱限用策略和遥控器替代路径，属于本项目提案。没有官方专用形态或宿主不允许的操作要写明依据，不将空白格当成通过。

**执行**　S2 先跑通用交互。S3 按容器和导航、操作和输入、选择和展示三批完成手机。S4 至 S7 分别负责折叠、电脑、智慧屏和座舱，按列逐组回归。每组先测同组的公共基础，再测每个子形态，记录 `官方文档编号 / 控件 / 变体 / 设备 / 状态 / 主题 / 测试路径`。42 个代表项只用于对齐设计主题，测试还要展开[公开目录](../ai/API-INDEX.md)中相关变体、组合控件和辅助类。

**所有可交互控件共用**　可操作与禁用、按下与取消、选中与焦点、指针悬停、可读名称和状态、非触屏等效操作、单次激活、动态切换输入。纯展示控件查无障碍顺序、不误获焦。所有组件查四种外观、长文本、放大与 RTL、系统减动、窄栏不越界。各设备热区按 [2.1.3.3 及 C01](UX.md) 独立核算。

## 导航类

| 规范 | 现有入口举例 | 手机 | 折叠屏 | 鸿蒙电脑 | 智慧屏 | 智能座舱 |
| --- | --- | --- | --- | --- | --- | --- |
| [底部页签](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/bottomtab-0000001956787789) | [`OhosNavigationBar`](../../lib/src/widgets/ohos_navigation_bar.dart#L96)、[`OhosFloatingTabBar`](../../lib/src/widgets/ohos_floating_tab_bar.dart#L215)、[`OhosMiniBar`](../../lib/src/widgets/ohos_mini_bar.dart#L292) | 底部手势与联动收起 | 阔折叠悬浮，开合保留选中 | 侧栏切换不丢页面 | 评估改顶栏，跨区回焦 | 全屏侧置，窄窗到底部 |
| [子页签](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/chipsgroup-0000001929788350) | [`OhosTabBar`](../../lib/src/widgets/ohos_tab_bar.dart#L71)、[`OhosChipGroup`](../../lib/src/widgets/ohos_chip_group.dart#L81) | 下划线和胶囊，首项默认值回归 | 缩放保持索引与偏移 | 键盘换项不误触 | 方向与确认分离 | 限制层级，语音直达 |
| [标题栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/titlebar-0000001929628982) | [`OhosAppBar`](../../lib/src/widgets/ohos_app_bar.dart#L108)、[`OhosSliverAppBar`](../../lib/src/widgets/ohos_app_bar.dart#L733) | 挖孔、滚动、返回 | 阔折叠收紧并合入搜索 | 紧凑字级，避让窗口三键 | 第一焦点不贴屏边 | 关键操作靠近主驾，避遮挡 |
| [导航点](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/swiper-0000001956947629) | [`OhosPageIndicator`](../../lib/src/widgets/ohos_swiper.dart#L45)、[`OhosSwiper`](../../lib/src/widgets/ohos_swiper.dart#L289) | 滑动和页码同步 | 开合保持当前页 | 指针悬停与翻页 | 左右翻页不陷焦 | 驾驶态停自动轮播 |

## 展示类

| 规范 | 现有入口举例 | 手机 | 折叠屏 | 鸿蒙电脑 | 智慧屏 | 智能座舱 |
| --- | --- | --- | --- | --- | --- | --- |
| [文本](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/text-0000001956975261) | [`OhosText`](../../lib/src/widgets/ohos_text.dart#L51) | 换行、字重、RTL | 正文行长与字号倍率 | 长行和文本选择 | 远距字号及深色上限 | 一级正文与日夜对比度 |
| [分隔器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/divider-0000001956815469) | [`OhosDivider`](../../lib/src/widgets/ohos_divider.dart#L69) | 整数像素，墨屏实线 | 避开铰链边缘 | 分栏边界区别于可拖手柄 | 远距分区仍清楚 | 低干扰且明暗可见 |
| [子标题](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/subheader-0000001929816012) | [`OhosSubheader`](../../lib/src/widgets/ohos_subheader.dart#L109) | 长标题与尾部操作 | 分栏切换保持层级 | 尾部动作键盘可达 | 组入口与焦点互斥检查 | 压缩次要信息 |
| [进度条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/progress-0000001929656644) | [`OhosProgressIndicator`](../../lib/src/widgets/ohos_progress_indicator.dart#L237)、[`OhosLoadingIndicator`](../../lib/src/widgets/ohos_loading_indicator.dart#L24) | 确定与等待态语义 | 开合进度不中断 | 后台任务回前台 | 播放进度不抢焦点 | 行驶时减少循环动画 |
| [索引条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/alphabetindexer-0000001956975265) | [`OhosAlphabetIndexer`](../../lib/src/widgets/ohos_alphabet_indexer.dart#L68) | 滑选与浮层无操作 3 秒 | 阔折叠分段与逐字可达 | 拖移与键盘定位 | 分组跳转替代密集小字 | 驾驶态改语音查找 |
| [滚动条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/scrollbar-0000001956815473) | [`OhosScrollbar`](../../lib/src/widgets/ohos_scrollbar.dart#L73) | 拖动命中和隐藏 | 两栏独立滚动 | 滚轮、悬停、拖柄 | 走焦带动视窗 | 避免依赖精细拖柄 |
| [新事件标记](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/badge-0000001929816016) | [`OhosBadge`](../../lib/src/widgets/ohos_badge.dart#L70) | 大数、圆点、语义去重 | 重排后仍附着原项 | 缩放与定位 | 远距辨认，合并读出 | 聚合非紧急提示 |
| [即时反馈](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toast-0000001929656648) | [`showOhosToast`](../../lib/src/widgets/ohos_toast.dart#L87) | 避开输入法与底栏 | 当前分区可见 | 消息归属正确窗口 | 不改变焦点 | 非阻断，驾驶态降频 |
| [即时操作](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_snackbar-0000002340726169) | [`showOhosSnackBar`](../../lib/src/widgets/ohos_snack_bar.dart#L23) | 撤销、超时、关闭 | 开合保留剩余时间 | 快捷键与撤销一致 | 可达操作且不抢焦点 | 只留必要动作 |
| [气泡提示](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/popup-0000001956975269) | [`showOhosPopup`](../../lib/src/widgets/ohos_popup.dart#L94) | 贴边翻转与箭头 | 跟随触发侧 | 指针与键盘均可关闭 | 安全区内且可退出 | 避开方向盘，提示精简 |
| [数据可视化](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/datapanel-0000001956815481) | [`OhosDataPanel`](../../lib/src/widgets/ohos_data_panel.dart#L139)、[`OhosGauge`](../../lib/src/widgets/ohos_gauge.dart#L103) | 读数语义与颜色之外的标记 | 卡片增列不放大数值 | 缩放后标签无遮挡 | 远距刻度可辨 | 只显示简明摘要，仪表由宿主管 |
| [二维码](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/qrcode-0000001929816020) | [ExampleQrCode（仅示例）](../../example/lib/example_qr_code.dart) | 静区与可扫性，深色回测 | 不得跨折痕 | 缩窗保持方形 | 实际距离扫码 | 主驾行驶不展示扫码任务 |
| [文本时钟](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textclock-0000001929656652) | [`OhosTextClock`](../../lib/src/widgets/ohos_text_clock.dart#L98) | 语言与时间格式 | 切换不重置计时 | 多窗口生命周期 | 远距数字与刷新 | 避免重复系统时钟 |
| [图片](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/image-0000001956975273) | [`OhosImage`](../../lib/src/widgets/ohos_image.dart#L159) | 比例裁切、失败和替代文本 | 图片倍率与折痕 | 缩放与拖拽 | 沉浸大图、清晰度 | 主驾行驶隐藏分心动图 |
| [空白](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/blank-0000001956815485) | [`OhosBlank`](../../lib/src/widgets/ohos_blank.dart#L14) | 窄窗弹性留白 | 按分区重分配 | 极宽内容限宽 | 区分装饰边距和安全区 | 保留系统区与遮挡区 |

## 操作类

| 规范 | 现有入口举例 | 手机 | 折叠屏 | 鸿蒙电脑 | 智慧屏 | 智能座舱 |
| --- | --- | --- | --- | --- | --- | --- |
| [按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/button-0000001929683228) | [`OhosButton`](../../lib/src/widgets/ohos_button.dart#L113)、[`OhosIconButton`](../../lib/src/widgets/ohos_icon_button.dart#L8) | 命中边界与横屏宽度上限 | 多按钮换行顺序 | 小圆角、键鼠和触屏各测 | 悬浮、确认、焦点可辨 | 实测热区，强调按钮置左 |
| [下拉按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/select-0000001957001873) | [`OhosSelect`](../../lib/src/widgets/ohos_select.dart#L103) | 选值、长文案、默认勾选回归 | 菜单原侧重排 | 方向选择、Esc 撤回 | 进入、确认和取消 | 少量选项改为直达 |
| [状态按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/togglebutton-0000001956842045) | [`OhosToggleButton`](../../lib/src/widgets/ohos_toggle_button.dart#L10) | 选中、禁用与语义 | 重排后保留开关值 | 悬停不改变值 | 焦点和选中不同 | 语音与触控状态一致 |
| [操作块](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/chips-0000001929842624) | [`OhosChip`](../../lib/src/widgets/ohos_chip.dart#L23) | 选中与删除热区分离 | 折行不丢项 | 圆角、删除键和焦点 | 删除前后回焦 | 减少串联编辑 |
| [工具栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toolbar-0000001929683232) | [`OhosToolbar`](../../lib/src/widgets/ohos_toolbar.dart#L85) | 更多菜单与单手操作 | 上下分区和横竖屏 | 窗口顶栏与快捷键 | 跨按钮走焦 | 高频操作靠主驾 |
| [核心操作栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_actionbar-0000002306891560) | [`OhosActionBar`](../../lib/src/widgets/ohos_action_bar.dart#L269) | 底部遮挡与多按钮排布 | 悬停时在操作区 | 命令映射，避免双工具栏 | 主动作可直达 | 保留必要功能，实测热区 |
| [菜单](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/menu-0000001957001877) | [`showOhosMenu`](../../lib/src/widgets/ohos_menu.dart#L78) | 224 vp 与窄窗上限 | 菜单跟随触发侧 | 内容定宽、右键、Shift+F10 | 菜单键、返回、回焦 | 减少层级，避免精细多选 |
| [文本选择菜单](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textselection-0000001956842049) | [`OhosSelectionToolbar`](../../lib/src/widgets/ohos_selection_toolbar.dart#L114) | 选区、手柄和键盘避让 | 选区跨折痕时重新锚定 | 右键、快捷键、拖选 | 给遥控器替代动作 | 主驾行驶关闭精细选区操作 |

## 输入类

| 规范 | 现有入口举例 | 手机 | 折叠屏 | 鸿蒙电脑 | 智慧屏 | 智能座舱 |
| --- | --- | --- | --- | --- | --- | --- |
| [文本框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textinput-0000001957012557) | [`OhosTextField`](../../lib/src/widgets/ohos_text_field.dart#L282) | 输入法、错误、清除与计数 | 开合保持组合输入和光标 | 软硬键盘切换与粘贴 | 密码显隐策略与软键盘回焦 | 驾驶态不开放复杂键入 |
| [搜索框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/search-0000001956852741) | [`OhosSearchBar`](../../lib/src/widgets/ohos_search_bar.dart#L13) | 搜索过渡与取消 | 阔折叠图标展开保留词 | 快捷入口与 Esc | 语音或遥控输入 | 可见词与语音动作同义 |
| [数字加减](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/counter-0000001929853284) | [`OhosCounter`](../../lib/src/widgets/ohos_counter.dart#L26)、[`OhosDateCounter`](../../lib/src/widgets/ohos_date_counter.dart#L175) | 加减边界和长按取消 | 重排不重复提交 | 方向键和直接键入 | 按键长按重复可控 | 大热区，限制长序列 |
| [图案锁](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/patternlock-0000001929853902) | [`OhosPatternLock`](../../lib/src/widgets/ohos_pattern_lock.dart#L26) | 路径取消和无障碍替代 | 中断安全复位 | 提供非绘制替代 | 采用宿主替代认证 | 主驾行驶不展示绘制认证 |

## 选择类

| 规范 | 现有入口举例 | 手机 | 折叠屏 | 鸿蒙电脑 | 智慧屏 | 智能座舱 |
| --- | --- | --- | --- | --- | --- | --- |
| [勾选](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/checkbox-0000001957012561) | [`OhosCheckbox`](../../lib/src/widgets/ohos_checkbox.dart#L84)、[`OhosCheckboxGroup`](../../lib/src/widgets/ohos_checkbox_group.dart#L129) | 默认圆形，混合态可读 | 增列后组状态保持 | 全选与范围选择 | 确认切换不跳组 | 简化多选，状态可读 |
| [开关](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toggleswitch-0000001956852745) | [`OhosSwitch`](../../lib/src/widgets/ohos_switch.dart#L108) | 拖出取消、边界点击 | 旋转时取消手势 | Space 与鼠标各触发一次 | OK 与指向一致 | 语音状态回读，防重复提交 |
| [单选框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/radio-0000001929853288) | [`OhosRadio`](../../lib/src/widgets/ohos_radio.dart#L62)、[`OhosRadioGroup`](../../lib/src/widgets/ohos_radio.dart#L207) | 视觉圆与实际命中分测 | 重排后选择唯一 | 方向遍历跳过禁用 | 组内移动与离组 | 减少并列项，防误触 |
| [评分条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/rating-0000001929853906) | [`OhosRatingBar`](../../lib/src/widgets/ohos_rating_bar.dart#L49) | 拖动、RTL 和语义增减 | 开合保留数值 | 键盘步长和指针预览 | 离散步进和退出 | 推迟非必要评价 |
| [滑动条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/slider-0000001957012565) | [`OhosSlider`](../../lib/src/widgets/ohos_slider.dart#L41) | 连续、分段、取消 | 悬停控制区与进度同步 | 细调、拖动与方向键 | 进入调值再退出走焦 | 提供大步进或语音替代 |
| [选择器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/picker-0000001956852749) | [`OhosWheelPicker`](../../lib/src/widgets/ohos_picker.dart#L91)、[`OhosCalendarPicker`](../../lib/src/widgets/ohos_picker.dart#L839) | 日期边界和滚动确定 | 选择值与弹层分区 | 键盘翻月及确认 | 跨列导航与退出 | 复杂选择保留到驻车 |
| [色彩选择器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/color-picker-0000002574393143) | [`OhosColorPicker`](../../lib/src/widgets/ohos_color_picker.dart#L28) | 横屏面板和预览 | 空间变化保留色值 | 指向型弹层与键入 | 色块导航替代精细拖动 | 主驾行驶不提供调色 |
| [分段按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/segmentbutton-0000001929853292) | [`OhosSegmentedButton`](../../lib/src/widgets/ohos_segmented_button.dart#L83) | 单多选、禁用与项数 | 横向限宽与文案 | 焦点和选择独立 | 组内移动不陷焦 | 精简选项并增大间隔 |

## 容器类

| 规范 | 现有入口举例 | 手机 | 折叠屏 | 鸿蒙电脑 | 智慧屏 | 智能座舱 |
| --- | --- | --- | --- | --- | --- | --- |
| [列表](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/list-0000001929853910) | [`OhosList`](../../lib/src/widgets/ohos_list.dart#L152)、[`OhosListItem`](../../lib/src/widgets/ohos_list_item.dart#L46)、[`OhosListTile`](../../lib/src/widgets/ohos_list_tile.dart#L53) | 横滑取消与滚动竞争 | 主从分栏保留可见项 | 框选、连选、点选与打开 | 跨行列、虚拟列表回焦 | 分栏减密度，避免长滚动 |
| [弹出框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/dialog-0000001957012569) | [`showOhosDialog`](../../lib/src/widgets/ohos_alert_dialog.dart#L645)、[`OhosAlertDialog`](../../lib/src/widgets/ohos_alert_dialog.dart#L159) | 限宽、键盘、默认文字样式 | 悬停下屏，阔屏限高 | 定宽、失焦、关闭与同屏子窗 | 比例上限、焦点约束与恢复 | 主操作在左，减少打断 |
| [半模态面板](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/bindsheet-0000001956852753) | [`showOhosBottomSheet`](../../lib/src/widgets/ohos_bottom_sheet.dart#L42)、[`OhosSheetSpec`](../../lib/src/widgets/ohos_sheet_type.dart#L76) | 顶距、拖动档位和取消 | 展开居中与悬停下屏切换 | 跟手面板与 90% 高度上限 | 安全区与返回顺序 | 避免依赖拖动，简化层级 |

## 额外组件与组合路径

- 对照 [visual/review.json](../visual/review.json) 的 `design` 与官方页面标识，保持一一对应。每个代表项下的日期和时间选择、单选组、分组列表、侧滑、卡片、加载与选择弹窗等另列测试对象。每次新增导出项，都要关联设计主题或注明归属基础设施。
- 另外给 `OhosNavigationScaffold`、`OhosSideBar`、`OhosSideMenu`、`OhosGrid`、`OhosMultiWindowEntry` 单设窗口与组合回归，检查父约束、分栏、同屏反馈、真实窗口回调与缺失能力。材质、点光、阴影、纹理和动效测试按叠加层实际使用位置补齐。
- 每个设备列至少走一遍“列表 → 搜索 → 选项 → 菜单 → 确认 → 还原”，在不支持原操作的宿主上走等效或拒绝分支。再从设备专项案例复验。联系上下文的浮层跟锚点，任务级面板跟规则指定的分区，关闭后焦点和业务状态可恢复。
