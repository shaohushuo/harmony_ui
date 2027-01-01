# 42 项视觉差异和验收清单

由 tool/visual_review.py 生成。修改 review.json 后重新生成。 [执行计划](README.md) · [并排对照](index.html) · [交互关键帧和模拟器实拍](motion.html)

P1 至 P3 表示原计划批次。每项已做首轮修改，待办和验收目标仍须逐条核验。图号是本次选取的代表图。单个样本只覆盖注明的状态，示例行号对应本地官方快照。

## P1 · 19 项

### 半模态面板 · bindsheet · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/bindsheet-0000001956852753) · [图 16](../reference/design/img/bindsheet_16.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-attributes-sheet-transition) · [示例 L432](../reference/api/hds-ts-universal-attributes-sheet-transition.md#L432) · [`showOhosBottomSheet`](../../lib/src/widgets/ohos_bottom_sheet.dart#L51)

- **对照**　图 16 有拖条、标题及圆形关闭底板。原关闭图标没有底板。
- **首轮**　补圆底、描边降级和本地化关闭语义。 P1 · 底部面板对可解析的多个高度排序去重，拖条按速度和距离吸附，正文展开后滚动、回顶后收缩。回归检查已区分滚动视口与首档面板高度。
- **本次复审**　面板圆角上的内缘亮线随轮廓闭合，消除过亮的角点。开合及吸附按动效设置过渡，路线详情仍用实色底。
- **[官方案例渲染对照](index.html?mode=case#bindsheet)**　初始大档，拖动切换中档和大档。采用库内标题、关闭键与拖条，内容区用示意色块。 [查看截图](official/controls/bindsheet.webp)
- **首轮提交与回归**　`775890c`、`4d1f750` · [半模态拖标题升档，正文滚动不会收起](../../test/p1_test.dart#L240)
- **待办**　fitContent 混合档位与折叠屏跨形态切换需进一步验证。
- **验收**　实现档位控制器。短内容上下拖切档，长内容先回顶再收起，键盘与旋转后保持有效档位。

[浅色](current/light/bindsheet.png) · [深色](current/dark/bindsheet.png) · [墨屏](current/ink/bindsheet.png) · [深纸墨屏](current/ink-dark/bindsheet.png) · [改前 light](before/light/bindsheet.png) · [改前 dark](before/dark/bindsheet.png) · [改前 ink](before/ink/bindsheet.png)

### 勾选 · checkbox · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/checkbox-0000001957012561) · [图 02](../reference/design/img/checkbox_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-checkbox) · [示例 L381](../reference/api/ts-basic-components-checkbox.md#L381) · [`OhosCheckbox`](../../lib/src/widgets/ohos_checkbox.dart#L87)

- **对照**　图 02 的禁用已选仍保留蓝底白勾，原实现变成灰底灰勾。
- **首轮**　恢复选中底色，彩屏禁用系数 0.4，墨屏降档，动效走策略。 P1 · 按图 02 和 checkbox_focus_paint_padding 将光圈外扩 3vp，加入按压与取消过渡，半选组支持空格。
- **本次复审**　对照未选圆边、选中勾和禁用底。单项及组的状态切换响应减少动态效果，选中结果保持可见。
- **[官方案例渲染对照](index.html?mode=case#checkbox)**　五个位置分别呈现常态、禁用、焦点、悬停和按下。末三项保留示意轮廓，真实操作可切换。 [查看截图](official/controls/checkbox.webp)
- **首轮提交与回归**　`6a9689e` · [勾选聚焦不改尺寸，取消按压和半选激活](../../test/p1_test.dart#L13)
- **待办**　待真机验证焦点环对比度及宫格触控距离。
- **验收**　复用焦点层，键盘遍历圆形、方形和组内半选，焦点环不改选区尺寸，空格只提交一次。

[浅色](current/light/checkbox.png) · [深色](current/dark/checkbox.png) · [墨屏](current/ink/checkbox.png) · [深纸墨屏](current/ink-dark/checkbox.png) · [改前 light](before/light/checkbox.png) · [改前 dark](before/dark/checkbox.png) · [改前 ink](before/ink/checkbox.png)

### 色彩选择器 · color · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/color-picker-0000002574393143) · [图 03](../reference/design/img/color_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ui-design-hdscolorpicker) · [示例 L176](../reference/api/hds-hdscolorpicker.md#L176) · [`OhosColorPicker`](../../lib/src/widgets/ohos_color_picker.dart#L30)

- **对照**　图 03 为连续方格、透明度条、取色和色值输入。样本为独立圆色块及只读色值。
- **首轮**　保留现有网格、光谱、滑块与收藏。 P1 · 按图 03 和 HdsColorPicker 示例补 gridColumns、showEditor 和可选 onPickColor。六位 RGB 保留透明度，八位按 AARRGGBB，取消或拒绝时宿主返回 null，原值不变。
- **本次复审**　对照色块边缘、不透明度滑条和当前色。切换色板时缩短装饰过渡不改变当前选色。
- **[官方案例渲染对照](index.html?mode=case#color)**　12 列色板支持编辑、透明度及四枚快捷色。系统取色、跨页收藏未接入。 [查看截图](official/controls/color.webp)
- **首轮提交与回归**　`2855056` · [连续方格、透明度、色值往返与宿主取色取消](../../test/p1_test.dart#L529)
- **待办**　宿主须接平台取色和权限流程。连续方格需提供色板，系统收藏分页及宽色域转换待补。
- **验收**　先统一颜色状态并支持透明度和十六进制往返，再接可选取色服务。取消或无权限时原色不变。

[浅色](current/light/color.png) · [深色](current/dark/color.png) · [墨屏](current/ink/color.png) · [深纸墨屏](current/ink-dark/color.png)

### 即时操作 · component_snackbar · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/component_snackbar-0000002340726169) · [图 03](../reference/design/img/component_snackbar_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ui-design-hdssnackbar) · [示例 L268](../reference/api/hds-hdssnackbar.md#L268) · [`showOhosSnackBar`](../../lib/src/widgets/ohos_snack_bar.dart#L27)

- **对照**　图 03 同时展示文本操作与关闭键，原浮条在宽屏持续拉伸。
- **首轮**　大窗限宽 400vp，长操作省略并靠尾侧。 P1 · 对照 HDS 示例与图 03 支持同时显示操作和关闭，新增箭头及滚动消隐，动效走策略，默认 5 秒，非正时长常驻。
- **本次复审**　相册移除后的撤销按钮与关闭键保持独立。进退场遵循减少动态效果，驻留计时保持原值。
- **[官方案例渲染对照](index.html?mode=case#component_snackbar)**　先显示操作浮条，可点动作或关闭。用居中按钮重新触发，原图未展示触发器。 [查看截图](official/controls/component_snackbar.webp)
- **首轮提交与回归**　`6290b96` · [即时操作常驻与撤销共存，定时条滚动消失](../../test/p1_test.dart#L342)
- **待办**　常驻通过长时计时模拟。极端大字体的多行高度及光感需真机核验。
- **验收**　拆分按钮组合与停留策略。验证重排、常驻、滚动及手动关闭互斥，默认时长变更写迁移说明。

[浅色](current/light/component_snackbar.png) · [深色](current/dark/component_snackbar.png) · [墨屏](current/ink/component_snackbar.png) · [深纸墨屏](current/ink-dark/component_snackbar.png)

### 数据可视化 · datapanel · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/datapanel-0000001956815481) · [图 03](../reference/design/img/datapanel_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-datapanel) · [示例 L271](../reference/api/ts-basic-components-datapanel.md#L271) · [`OhosDataPanel`](../../lib/src/widgets/ohos_data_panel.dart#L140)

- **对照**　图 03 的环有圆端和分段色，样本外端平切，原墨屏仍会画投影。
- **首轮**　绘制器同时尊重 closeEffect 和允许投影策略。 P1 · 对照图 03 和 DataPanel 分段示例。开放圆环只画首尾圆端，中间共边，满环无端帽，超额在一圈处截断。投影复用几何，极小占比缩为单点。
- **本次复审**　轨道按视觉策略量化，减少动态效果时直接显示目标值。核对圆弧端点与中心百分比，墨屏保留无投影表现。
- **[官方案例渲染对照](index.html?mode=case#datapanel)**　点击在 75% 和 50% 间切换。颜色分段与圆环比例按图示近似，容量按 128GB 计算。 [查看截图](official/controls/datapanel.webp)
- **首轮提交与回归**　`00f3edd` · [数据面板开放环两端圆帽，单点、零值、满环和超额边界](../../test/p1_test.dart#L495)
- **待办**　多色渐变和模糊叠加在不同 GPU 上的接缝仍待实机放大核验。
- **验收**　实现首尾圆端与接缝处理，检查极小占比、总量满环、零段和墨屏无模糊。

[浅色](current/light/datapanel.png) · [深色](current/dark/datapanel.png) · [墨屏](current/ink/datapanel.png) · [深纸墨屏](current/ink-dark/datapanel.png) · [改前 light](before/light/datapanel.png) · [改前 dark](before/dark/datapanel.png) · [改前 ink](before/ink/datapanel.png)

### 弹出框 · dialog · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/dialog-0000001957012569) · [图 03](../reference/design/img/dialog_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-dialog) · [示例 L429](../reference/api/ohos-arkui-advanced-Dialog.md#L429) · [`showOhosDialog`](../../lib/src/widgets/ohos_alert_dialog.dart#L749) · [dialog.ets](../reference/source/dialog.ets)

- **对照**　图 03 双短操作横排，原实现全部纵排。配图的正文含图片，本例为短文。
- **首轮**　按实测字宽及字体倍率横排两项，过长或多项纵排。 P1 · 对照 Dialog 示例 303、483 行新增 showOhosSelectionDialog 与 showOhosLoadingDialog，复用弹窗动效、滚动正文与主题加载器。
- **本次复审**　清理缓存对话框的出现与关闭均读取动效设置。复核遮罩、圆角、图标及两个操作的间距。
- **[官方案例渲染对照](index.html?mode=case#dialog)**　已保留标题、说明、插图和横排双操作。省电手机插图采用简图，确认不更改系统设置。 [查看截图](official/controls/dialog.webp)
- **首轮提交与回归**　`59d15d6` · [选择弹窗返回下标，加载弹窗展示并能主动关闭](../../test/p1_test.dart#L262)
- **待办**　折叠悬停、独立子窗口需平台支持。
- **验收**　先补选择与加载组合。验证长文可滚动、焦点不丢、两项长文回退和关闭回调只执行一次。

[浅色](current/light/dialog.png) · [深色](current/dark/dialog.png) · [墨屏](current/ink/dialog.png) · [深纸墨屏](current/ink-dark/dialog.png) · [改前 light](before/light/dialog.png) · [改前 dark](before/dark/dialog.png) · [改前 ink](before/ink/dialog.png)

### 菜单 · menu · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/menu-0000001957001877) · [图 03](../reference/design/img/menu_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-menu) · [示例 L227](../reference/api/ts-basic-components-menu.md#L227) · [`showOhosMenu`](../../lib/src/widgets/ohos_menu.dart#L85)

- **对照**　图 03 列表项之间有内缩分隔线，原列表菜单未画。
- **首轮**　添加内缩项间线，首尾不加外线，网格保持原样。 P1 · 按多级菜单示例为列表项新增 children。子菜单优先向阅读方向展开，空间不足翻向，返回仅收起当前层，沿用弹出动效。
- **本次复审**　复查相册排序菜单的勾、分组线和圆角。展开与收起读取动效设置，关闭后触点不留按压层。
- **[官方案例渲染对照](index.html?mode=case#menu)**　使用四项星标菜单，点击后返回序号。阴影扩散范围与图中软投影仍有区别。 [查看截图](official/controls/menu.webp)
- **首轮提交与回归**　`6578081` · [右侧子菜单翻向，返回保留父层，选择仅返回叶子](../../test/p1_test.dart#L284)
- **待办**　网格子菜单和长按内容预览尚未接入。
- **验收**　增加级联定位与返回栈。左右边缘自动翻向，键盘可逐级返回，选中后仅回调一次。

[浅色](current/light/menu.png) · [深色](current/dark/menu.png) · [墨屏](current/ink/menu.png) · [深纸墨屏](current/ink-dark/menu.png) · [改前 light](before/light/menu.png) · [改前 dark](before/dark/menu.png) · [改前 ink](before/ink/menu.png)

### 图案锁 · patternlock · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/patternlock-0000001929853902) · [图 02](../reference/design/img/patternlock_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-patternlock) · [示例 L373](../reference/api/ts-basic-components-patternlock.md#L373) · [`OhosPatternLock`](../../lib/src/widgets/ohos_pattern_lock.dart#L31)

- **对照**　图 02 深色底上是亮点，旧实现固定深色且再次降透明度。
- **首轮**　恢复常态点不透明度，根据主题绘制路径和圆点，保留显式颜色。 P1 · 对照图 02 与 onDotConnect 示例。新增零基落点回调，最后一点扩散，墨屏画实线，系统取消清空且不提交。短边受限时命中区和图形同步缩放。
- **本次复审**　点亮过渡响应减少动态效果，连接线保留即时跟手。场景取两点连接中的画面，取消路径由回归测试覆盖。
- **[官方案例渲染对照](index.html?mode=case#patternlock)**　绘制至少四个点后，再次连线确认。图案仅供本次演示核对，未调用系统解锁或紧急呼叫。 [查看截图](official/controls/patternlock.webp)
- **首轮提交与回归**　`4fd506f` · [短边图案锁逐点反馈，取消不提交](../../test/p1_test.dart#L467)
- **待办**　短边缩放后仍需实机评估小触点的容错与快速扫过时的采样密度。
- **验收**　按落点启动可中断动画，错误与复位清空残影，墨屏用实线或静态标记，补短边裁切验证。

[浅色](current/light/patternlock.png) · [深色](current/dark/patternlock.png) · [墨屏](current/ink/patternlock.png) · [深纸墨屏](current/ink-dark/patternlock.png) · [改前 light](before/light/patternlock.png) · [改前 dark](before/dark/patternlock.png) · [改前 ink](before/ink/patternlock.png)

### 气泡提示 · popup · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/popup-0000001956975269) · [图 02](../reference/design/img/popup_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-attributes-popup) · [示例 L362](../reference/api/ts-universal-attributes-popup.md#L362) · [`showOhosPopup`](../../lib/src/widgets/ohos_popup.dart#L101) · [popup.ets](../reference/source/popup.ets)

- **对照**　图 02 箭头指向锚点，原极窄气泡会挤占圆角。
- **首轮**　宽度不足两个 20vp 圆角加 16vp 箭头时隐藏箭头。 P1 · 参照 bindPopup 操作型示例新增 contentBuilder 和幂等关闭回调。支持外部点按关闭、鼠标离开信号及按策略淡入，原文本仍可穿透。
- **本次复审**　路线图上核对锚点、文字底色和投影。进退场尊重减少动态效果，墨屏靠清晰边界分离内容。
- **[官方案例渲染对照](index.html?mode=case#popup)**　右上角更多图标可重复触发单个气泡。点击空白、超时或离开页面会关闭。背景为淡化海岸照片，未复制系统桌面模糊层。 [查看截图](official/controls/popup.webp)
- **首轮提交与回归**　`3b651bc` · [交互气泡可点，重复关闭与超时不会误删下个浮层](../../test/p1_test.dart#L316)
- **待办**　宿主负责悬停触发时机，未覆盖系统子窗口。
- **验收**　分离交互型与提示型气泡。四角定位、键盘弹出、窄至 55vp、锚点卸载时无越界和残留。

[浅色](current/light/popup.png) · [深色](current/dark/popup.png) · [墨屏](current/ink/popup.png) · [深纸墨屏](current/ink-dark/popup.png)

### 二维码 · qrcode · 仅示例

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/qrcode-0000001929816020) · [图 02](../reference/design/img/qrcode_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-qrcode) · [示例 L120](../reference/api/ts-basic-components-qrcode.md#L120) · [`ExampleQrCode`](../../example/lib/example_qr_code.dart#L10)

- **对照**　图 02 为方码加留白，旧实现按请求边长算留白，矩形约束下会拉伸或切边。
- **首轮**　等比缩放整张方码，保留四模块静区，取消模块额外扩边及抗锯齿。 P1 · 按图 02、05 和 QRCode 示例区分就绪、加载、过期和不可用。非就绪态仅显示占位纹理，过期可按压刷新，加载使用彗星动效。
- **本次复审**　对照分享对话框的方码、静区和圆角容器。材质和按压层不覆盖码面，本轮未新增实体扫码结果。
- **[官方案例渲染对照](index.html?mode=case#qrcode)**　点击模拟过期和刷新。二维码载荷指向演示站点，码点与原图不同。 [查看截图](official/controls/qrcode.webp)
- **首轮提交与回归**　`f11fe2a` · [方码非就绪态不编码旧载荷，仅过期能刷新](../../example/test/example_qr_code_test.dart#L14)
- **待办**　真实扫码仍需低亮度与倾斜拍摄复核。图 03、04 的头像遮挡需配合纠错级别另测。
- **验收**　在低亮度与倾斜拍摄下验证内容，再叠加失效与刷新状态并核对恢复。

[浅色](current/light/qrcode.png) · [深色](current/dark/qrcode.png) · [墨屏](current/ink/qrcode.png) · [深纸墨屏](current/ink-dark/qrcode.png) · [改前 light](before/light/qrcode.png) · [改前 dark](before/dark/qrcode.png) · [改前 ink](before/ink/qrcode.png)

### 单选框 · radio · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/radio-0000001929853288) · [图 02](../reference/design/img/radio_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-radio) · [示例 L284](../reference/api/ts-basic-components-radio.md#L284) · [`OhosRadio`](../../lib/src/widgets/ohos_radio.dart#L63)

- **对照**　图 02 禁用选中为淡色，原来只关回调，外观与启用相同。
- **首轮**　底板、空心环和切换时长分别接入禁用和动效策略。 P1 · 复用 3vp 外环与按压过渡，OhosRadioGroup 支持方向键循环、跳过禁用项和反向布局。
- **本次复审**　浅深两张阅读卡片实拍可区分空心和已选标记。动效关闭时选中状态立即更新，保留图形差异。
- **[官方案例渲染对照](index.html?mode=case#radio)**　初始五个已选状态并列，首次点按后变为互斥选择。固定轮廓用于展示焦点和按压样式。 [查看截图](official/controls/radio.webp)
- **首轮提交与回归**　`6f272a3` · [方向键只在组内选择可用项，选中后空格不重复提交](../../test/p1_test.dart#L55)
- **待办**　自定义图形内部的独立焦点、52vp 外部触控区需业务布局配合。
- **验收**　和勾选共享状态层。逐项验证三种内部标记，焦点移动不重复选中，禁用不可触发。

[浅色](current/light/radio.png) · [深色](current/dark/radio.png) · [墨屏](current/ink/radio.png) · [深纸墨屏](current/ink-dark/radio.png) · [改前 light](before/light/radio.png) · [改前 dark](before/dark/radio.png) · [改前 ink](before/ink/radio.png)

### 评分条 · rating · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/rating-0000001929853906) · [图 02](../reference/design/img/rating_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-rating) · [示例 L358](../reference/api/ts-basic-components-rating.md#L358) · [`OhosRatingBar`](../../lib/src/widgets/ohos_rating_bar.dart#L54)

- **对照**　图 02 为黄色实星和浅色未选星，旧 3.5 星看起来像 4 星，未选为描边。
- **首轮**　仅裁切前景，彩屏改浅色实星，补横向跟手评分和只读保护。 P1 · 图 02 的实心星体主色采样为 sRGB F9D500，保留自定义与墨屏覆盖。合并读屏节点并按步长增减，点亮时轻微回弹。
- **本次复审**　检查半星裁切和右侧空星，2.5 分与标注一致。减少动态效果时取消多余过渡，保留横拖更新。
- **[官方案例渲染对照](index.html?mode=case#rating)**　三星与 Good 作为初始态。拖动支持半星和文案更新，原图的编号标注未叠加。 [查看截图](official/controls/rating.webp)
- **首轮提交与回归**　`60eaa14` · [评分 0.1 步进与反向布局](../../test/p1_test.dart#L155)
- **待办**　星形路径和原生动画时长仍为近似，采样色不是官方令牌。
- **验收**　提取有出处的图形和颜色，验证整星、半星、0.1 步长、反向布局及滑出边界。

[浅色](current/light/rating.png) · [深色](current/dark/rating.png) · [墨屏](current/ink/rating.png) · [深纸墨屏](current/ink-dark/rating.png) · [改前 light](before/light/rating.png) · [改前 dark](before/dark/rating.png) · [改前 ink](before/ink/rating.png)

### 分段按钮 · segmentbutton · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/segmentbutton-0000001929853292) · [图 02](../reference/design/img/segmentbutton_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-segmentbutton) · [示例 L764](../reference/api/ohos-arkui-advanced-SegmentButton.md#L764) · [`OhosSegmentedButton`](../../lib/src/widgets/ohos_segmented_button.dart#L87) · [segmentbutton.ets](../reference/source/segmentbutton.ets)

- **对照**　图 02 胶囊应紧凑且为实色，原样本撑满 184vp 高的空间，选中文字对比弱。
- **首轮**　按内容收高，胶囊使用强调色，显式高度保留，动效走策略。 P1 · 对照 SegmentButton 单选示例及 PanGesture，背板跟手预览，松手一次提交，取消恢复，多选保持点选。
- **本次复审**　单选底板沿段间滑动，改选时从当前帧接续。对照 segmentbutton.ets 的曲线选择逻辑，Flutter 使用近似曲线，墨屏直接切换。
- **[官方案例渲染对照](index.html?mode=case#segmentbutton)**　三种分段在手机上纵向排列，切换和多选独立。底板插值近似原生弹性轨迹。 [查看截图](official/controls/segmentbutton.webp)
- **首轮提交与回归**　`06870ae` · [分段拖动只预览，取消不提交](../../test/p1_test.dart#L126)
- **待办**　跨段文字反色和非线性形变仍需逐帧比对。
- **验收**　补可取消滑动，单选背板连续移动，多选保持独立。图文、纯图、纯字均检查 448vp 上限。

[浅色](current/light/segmentbutton.png) · [深色](current/dark/segmentbutton.png) · [墨屏](current/ink/segmentbutton.png) · [深纸墨屏](current/ink-dark/segmentbutton.png) · [改前 light](before/light/segmentbutton.png) · [改前 dark](before/dark/segmentbutton.png) · [改前 ink](before/ink/segmentbutton.png)

### 下拉按钮 · select · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/select-0000001957001873) · [图 03](../reference/design/img/select_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-select) · [示例 L1228](../reference/api/ts-basic-components-select.md#L1228) · [`OhosSelect`](../../lib/src/widgets/ohos_select.dart#L106)

- **对照**　图 03 箭头在文字后，原 END 仍显示在左侧，START 误改为朝上。
- **首轮**　按阅读方向移动箭头，弹层与本地 Overlay 共用坐标，修正三种对齐。 P1 · 增加 compact 浅底胶囊，保留默认样式。菜单重排时重新计算局部锚点，入退场遵守动效策略。
- **本次复审**　下拉层双向过渡接入时长策略。对照订票页箭头、当前项勾选和菜单圆角，分组分隔线不穿过勾。
- **[官方案例渲染对照](index.html?mode=case#select)**　选择范围后在同排输入搜索内容，提交显示当前条件。示意图下方的测量标注不显示。 [查看截图](official/controls/select.webp)
- **首轮提交与回归**　`fd53717` · [紧凑下拉在搜索框旁省空间并可选长项](../../test/p1_test.dart#L179)
- **待办**　菜单宽度取打开时的触发器宽度，仍需验证跨窗口移动及原生弹出轨迹。
- **验收**　增加紧凑组合例，核对嵌套导航、左右阅读方向、超长项、开窗后旋转和菜单动效。

[浅色](current/light/select.png) · [深色](current/dark/select.png) · [墨屏](current/ink/select.png) · [深纸墨屏](current/ink-dark/select.png) · [改前 light](before/light/select.png) · [改前 dark](before/dark/select.png) · [改前 ink](before/ink/select.png)

### 导航点 · swiper · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/swiper-0000001956947629) · [图 02](../reference/design/img/swiper_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-swiper) · [示例 L2282](../reference/api/ts-container-swiper.md#L2282) · [`OhosPageIndicator`](../../lib/src/widgets/ohos_swiper.dart#L49)

- **对照**　图 02 包含按压区与方向控制，本例为五点中第三点激活。已有按压放大。
- **首轮**　点色、点宽动画及程序翻页遵循策略，零时长直接跳页。 P1 · 接入点击和横滑翻页、32vp 操作区、mask、dotBuilder 和 6–9 项折叠，循环初始页与首点对齐。
- **本次复审**　修正墨屏导航点外层半透明底，改用实色和内描边。点位切换与缩放遵循时长设置，保留当前页长点。
- **[官方案例渲染对照](index.html?mode=case#swiper)**　支持滑动封面、箭头和导航点切换。指针热点在实际交互时出现，未复制图中的鼠标和尺寸标注。 [查看截图](official/controls/swiper.webp)
- **首轮提交与回归**　`681ee1d` · [导航点可点击，超长折叠限制为六个且不触发](../../test/p1_test.dart#L443)
- **待办**　折叠态采用早版只读行为，API 26 的超长触摸与历史移动序列待适配。
- **验收**　先绑定翻页控制器，再做超长点组。检查滑动与点选同步、首尾循环和折叠时禁交互。

[浅色](current/light/swiper.png) · [深色](current/dark/swiper.png) · [墨屏](current/ink/swiper.png) · [深纸墨屏](current/ink-dark/swiper.png) · [改前 ink](before/ink/swiper.png)

### 文本框 · textinput · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/textinput-0000001957012557) · [图 02](../reference/design/img/textinput_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-textinput) · [示例 L2286](../reference/api/ts-basic-components-textinput.md#L2286) · [`OhosTextField`](../../lib/src/widgets/ohos_text_field.dart#L286)

- **对照**　图 02 输入框与背景有分层，原浅色填充和页面同为 F1F3F5，边界消失。
- **首轮**　显式同色 Scaffold 背景上补细线，保留原填充色。 P1 · 内联编辑聚焦全选，光标及错误色与主题联动，光标渐变遵守动效策略。识别 ColoredBox、实色装饰与嵌套卡片。
- **本次复审**　新建联系人页检查焦点描边、前缀图标和输入文字。关闭动态效果时光标停止透明度过渡，手柄仍由编辑系统控制。
- **[官方案例渲染对照](index.html?mode=case#textinput)**　联系人表单可输入和确认。未调用通讯录权限，实际键盘由系统打开，测试截图不含系统键盘。 [查看截图](official/controls/textinput.webp)
- **首轮提交与回归**　`8c2c248` · [灰页内白卡不误画同色线，内联首焦全选](../../test/p1_test.dart#L202)
- **待办**　系统拖柄、复杂渐变表面和软键盘避让需真机验证。
- **验收**　在白卡、灰页和深色表面检查聚焦、错误、密码、计数及禁用，键盘弹出后光标仍可见。

[浅色](current/light/textinput.png) · [深色](current/dark/textinput.png) · [墨屏](current/ink/textinput.png) · [深纸墨屏](current/ink-dark/textinput.png) · [改前 light](before/light/textinput.png)

### 文本选择菜单 · textselection · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/textselection-0000001956842049) · [图 03](../reference/design/img/textselection_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-selectionmenu) · [示例 L387](../reference/api/ohos-arkui-advanced-SelectionMenu.md#L387) · [`OhosSelectionToolbar`](../../lib/src/widgets/ohos_selection_toolbar.dart#L117) · [selectionmenu.ets](../reference/source/selectionmenu.ets)

- **对照**　图 03 文本操作与更多入口并存，样本为自定义图标组，锚点上方显示。
- **首轮**　固定锚点并验证工具条边界。 P1 · 图 03 文字样式可用 showLabels 开启，无图标时自动显示标签。二级菜单使用局部坐标，取消且选区未变时恢复原工具条。
- **本次复审**　去掉光感菜单的第二道边框，维持内容内距。无光感主题单独绘制实色底与轮廓，长按状态见手记页。
- **[官方案例渲染对照](index.html?mode=case#textselection)**　长按展示真实选区和文字命令。译文为固定示例，工具栏随宿主语言、剪贴板和选区变化。 [查看截图](official/controls/textselection.webp)
- **首轮提交与回归**　`5df9609` · [选择菜单可显示文字并触发扩展命令](../../test/p1_test.dart#L379)
- **待办**　富文本编辑器及系统翻译、分享服务依赖外部扩展。
- **验收**　复拍真实 TextField 长按、多行选择和拖柄，确认溢出菜单返回、键盘避让和复制结果。

[浅色](current/light/textselection.png) · [深色](current/dark/textselection.png) · [墨屏](current/ink/textselection.png) · [深纸墨屏](current/ink-dark/textselection.png) · [改前 light](before/light/textselection.png) · [改前 dark](before/dark/textselection.png) · [改前 ink](before/ink/textselection.png) · [改前 ink-dark](before/ink-dark/textselection.png)

### 标题栏 · titlebar · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/titlebar-0000001929628982) · [图 02](../reference/design/img/titlebar_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ui-design-hdsnavigation) · [示例 L1481](../reference/api/hds-hdsnavigation.md#L1481) · [`OhosAppBar`](../../lib/src/widgets/ohos_app_bar.dart#L111) · [editabletitlebar.ets](../reference/source/editabletitlebar.ets)

- **对照**　图 02 小标题靠起始侧，样本选用居中布局，插槽支持不等宽。
- **首轮**　保留既有标题排版与滚动模糊，单列默认样本。 P1 · 新增 OhosSliverAppBar 的 free、full、mini、modal 四种模式，按 HdsNavigation 732–735 行处理 56、112、138、64、80vp，主标题收缩、副标题淡出。新增 OhosAppBar.editable。
- **本次复审**　普通、渐变和过渡三种滚动效果均校验操作键命中。渐变背景外延 32vp，前景保持清晰，深色去掉白罩，底线按物理像素绘制。
- **[官方案例渲染对照](index.html?mode=case#titlebar)**　单层标题栏含返回、添加和网格操作，原图的分区尺寸引线不显示。 [查看截图](official/controls/titlebar.webp)
- **首轮提交与回归**　`3986958` · [大标题 138 到 56，回顶恢复，半模态保留 8vp](../../test/p1_test.dart#L403)
- **待办**　大字和折叠屏上的过渡轨迹需真机复测，系统栏由上层 SafeArea 避让。
- **验收**　实现大标题折叠进度与编辑槽，记录展开、中点、收起三帧，返回时标题与操作区不互盖。

[浅色](current/light/titlebar.png) · [深色](current/dark/titlebar.png) · [墨屏](current/ink/titlebar.png) · [深纸墨屏](current/ink-dark/titlebar.png)

### 开关 · toggleswitch · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/toggleswitch-0000001956852745) · [图 02](../reference/design/img/toggleswitch_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-toggle) · [示例 L243](../reference/api/ts-basic-components-toggle.md#L243) · [`OhosSwitch`](../../lib/src/widgets/ohos_switch.dart#L110)

- **对照**　图 02 含禁用、焦点与按压。原关闭禁用色不变且只能点击。
- **首轮**　补双向拖动、取消回退、禁用色和动效降级。 P1 · 按图 02 补外焦点环，拖动时轨道颜色随手柄连续变化，中心段近似形变，关闭动效时不拉伸。
- **本次复审**　头部开关按住显示反馈，移出或取消后恢复，不误提交。拖动时直接跟手，松开后按系统偏好切换。
- **[官方案例渲染对照](index.html?mode=case#toggleswitch)**　五个开关对照初始状态，可点按和拖动。光学形变和硬件振动仍待真机核对。 [查看截图](official/controls/toggleswitch.webp)
- **首轮提交与回归**　`3ad51d6` · [开关中间帧混色，取消后恢复原色](../../test/p1_test.dart#L93)
- **待办**　曲线及光学折射仍需原生录帧标定。
- **验收**　用不同长度的轨道测半程松手、系统取消与快速反向，录制手柄中心和轨道颜色随时间的变化。

[浅色](current/light/toggleswitch.png) · [深色](current/dark/toggleswitch.png) · [墨屏](current/ink/toggleswitch.png) · [深纸墨屏](current/ink-dark/toggleswitch.png) · [改前 light](before/light/toggleswitch.png) · [改前 dark](before/dark/toggleswitch.png)

## P2 · 19 项

### 索引条 · alphabetindexer · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/alphabetindexer-0000001956975265) · [图 02](../reference/design/img/alphabetindexer_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-alphabet-indexer) · [示例 L679](../reference/api/ts-container-alphabet-indexer.md#L679) · [`OhosAlphabetIndexer`](../../lib/src/widgets/ohos_alphabet_indexer.dart#L72)

- **对照**　右侧 D 高亮成立。图 02 还呈现滑动时的浮窗，本图只取静止态。
- **首轮**　保留现有放大镜与气泡。 P2 · 按图 02、AlphabetIndexer autoCollapse 示例提供可选折叠，首尾独立、组内显示当前项，显示与命中使用同一边界。
- **本次复审**　通讯录实拍中，全部和星标分别显示完整与缩短索引。选中字母保留圆底，拖动浮字见场景图，驻留时长需另测。
- **[官方案例渲染对照](index.html?mode=case#alphabetindexer)**　上下拖动右侧索引，联系人与字母联动。头像用首字母，未模拟原图底部通讯录应用页签。 [查看截图](official/controls/alphabetindexer.webp)
- **首轮提交与回归**　`e6d5828` · [字母表短屏折叠仍能遍历 26 个字母](../../test/p2_test.dart#L281)
- **待办**　分组以中间字母代表，弹层的 3 秒驻留及快捷操作仍需补齐。
- **验收**　按可用高度折叠，保留首尾与当前项。26 项短屏往返拖动时逐项核对弹字与落点。

[浅色](current/light/alphabetindexer.png) · [深色](current/dark/alphabetindexer.png) · [墨屏](current/ink/alphabetindexer.png) · [深纸墨屏](current/ink-dark/alphabetindexer.png)

### 底部页签 · bottomtab · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/bottomtab-0000001956787789) · [图 02](../reference/design/img/bottomtab_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ui-design-hdstabs) · [示例 L1252](../reference/api/hds-hdstabs.md#L1252) · [`OhosNavigationBar`](../../lib/src/widgets/ohos_navigation_bar.dart#L99)

- **对照**　图 02 同时展示悬浮与平铺。当前取平铺，底部安全区与悬浮材质需单评。
- **首轮**　保留平铺，悬浮条已有独立实现。 P2 · 按图 02、HdsTabs 示例单独保留手势区，平铺式可绑定滚动源渐显分隔线，悬浮与平铺共用受控选中项。
- **本次复审**　悬浮栏按项数居中限宽，两项手机样本收至 168vp。渐隐区域延到栏外，拖动时亮边跟随触点，取消后按最后位置退场。见关键帧。
- **[官方案例渲染对照](index.html?mode=case#bottomtab)**　两种四项栏上下联动。以照片测试悬浮层透底与亮边，官方并列图改为纵向展示。 [查看截图](official/controls/bottomtab.webp)
- **首轮提交与回归**　`c70f3f0` · [底部页签的手势区不挤占栏体](../../test/p2_test.dart#L14)
- **待办**　光晕、折射和侧栏切换仍需系统同机对照。
- **验收**　为平铺、悬浮、侧栏复用同一选中状态，检查旋转后图标、角标、安全区和光晕中心。

[浅色](current/light/bottomtab.png) · [深色](current/dark/bottomtab.png) · [墨屏](current/ink/bottomtab.png) · [深纸墨屏](current/ink-dark/bottomtab.png)

### 按钮 · button · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/button-0000001929683228) · [图 02](../reference/design/img/button_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-button) · [示例 L507](../reference/api/ts-basic-components-button.md#L507) · [`OhosButton`](../../lib/src/widgets/ohos_button.dart#L115)

- **对照**　图 02 是底部通栏主按钮，样本为内容宽的启用与禁用胶囊，宽差来自父布局。
- **首轮**　保留 normal、small 和 448vp 上限。 P2 · 对照图 02 和 Button stateEffect 示例，保留通栏样式，增加可选 pressShadow。修正光影层在松约束下尺寸归零，禁用、加载及墨屏不挂载。
- **本次复审**　修复图标没有继承按钮前景色、混白和默认压暗叠加、快速点按没有反馈。保存按钮启用混白，固定宽度下文字、图文组合与加载游标整体居中。取消、移出和第二指有回归用例。
- **[官方案例渲染对照](index.html?mode=case#button)**　底部 SAVE 的固定宽度标签修正为居中。按下混白，亮暗预览缩为两块样卡，设置不写入设备。 [查看截图](official/controls/button.webp)
- **首轮提交与回归**　`a1a9909` · [按钮跟手层与按钮同宽，禁用时移除](../../test/p2_test.dart#L131)
- **待办**　光影基于 Flutter 绘制，未模拟系统非线性形变。
- **验收**　补通栏与悬浮两套场景。窄窗不越边、宽窗不超过上限，禁用不触发光影。

[浅色](current/light/button.png) · [深色](current/dark/button.png) · [墨屏](current/ink/button.png) · [深纸墨屏](current/ink-dark/button.png)

### 操作块 · chips · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/chips-0000001929842624) · [图 02](../reference/design/img/chips_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-chip) · [示例 L312](../reference/api/ohos-arkui-advanced-Chip.md#L312) · [`OhosChip`](../../lib/src/widgets/ohos_chip.dart#L27) · [chip.ets](../reference/source/chip.ets)

- **对照**　图 02 有带图标的实底操作块，本例是可关闭的浅底操作块，已有前后缀与颜色配置。
- **首轮**　保留调用方颜色配置。 P2 · 按图 02 和 Chip 示例保留前后缀，增加受控展开回调与旋转箭头，长标签单行省略，主操作和展开回调互斥。
- **本次复审**　保留已选底色和未选轮廓的区别。颜色过渡服从系统设置，取消点击后按压层复位。
- **[官方案例渲染对照](index.html?mode=case#chips)**　可横向滚动，切换橙色选中项会更换封面。实拍风格背景替代图中的抽象图片。 [查看截图](official/controls/chips.webp)
- **首轮提交与回归**　`387887f` · [长标签筛选操作块二次点击收起](../../test/p2_test.dart#L184)
- **待办**　筛选菜单内容与关闭同步由宿主控制，悬浮样式仍需组合。
- **验收**　增加与菜单配套的筛选示例，验证二次点按收起、删除不误触主操作、长标签省略。

[浅色](current/light/chips.png) · [深色](current/dark/chips.png) · [墨屏](current/ink/chips.png) · [深纸墨屏](current/ink-dark/chips.png)

### 子页签 · chipsgroup · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/chipsgroup-0000001929788350) · [图 03](../reference/design/img/chipsgroup_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-chipgroup) · [示例 L314](../reference/api/hds-ohos-arkui-advanced-chipgroup.md#L314) · [`OhosTabBar`](../../lib/src/widgets/ohos_tab_bar.dart#L72) · [chipgroup.ets](../reference/source/chipgroup.ets)

- **对照**　图 03 为可横向滚动的胶囊子页签。样本并列展示下划线与胶囊两种选中标记。
- **首轮**　页签指示线、操作块背景切换接入动效策略。 P2 · 结合图 03 和 ChipGroup 示例保留胶囊多选；下划线等宽页签增加 followPage，跟随 TabController.animation，兼容反向和取消，禁动画取目标索引。
- **本次复审**　等宽页签与操作块组的切换时长接入统一策略。路线页分类切换后同时检查底栏与剩余图卡的位置。
- **[官方案例渲染对照](index.html?mode=case#chipsgroup)**　复现封面下多选操作块和两列时钟卡片。摄影内容与配图不同，卡片展示由已选分类决定。 [查看截图](official/controls/chipsgroup.webp)
- **首轮提交与回归**　`16134a5` · [子页签一条线跟手移动和复位](../../test/p2_test.dart#L44)
- **待办**　可滚动、变宽和胶囊页签仍采用局部状态过渡。
- **验收**　增加可选的页面进度驱动。快速跨三项、反向滑动和取消时指示线连续，墨屏直接到终态。

[浅色](current/light/chipsgroup.png) · [深色](current/dark/chipsgroup.png) · [墨屏](current/ink/chipsgroup.png) · [深纸墨屏](current/ink-dark/chipsgroup.png)

### 核心操作栏 · component_actionbar · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/component_actionbar-0000002306891560) · [图 02](../reference/design/img/component_actionbar_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ui-design-hdsactionbar) · [示例 L254](../reference/api/hds-hdsactionbar.md#L254) · [`OhosActionBar`](../../lib/src/widgets/ohos_action_bar.dart#L270)

- **对照**　图 02 为紧凑悬浮条，样本三键铺满可用宽度。当前主键几何居中。
- **首轮**　展开收起时长接入策略。 P2 · 按图 02 和 HdsActionBar 分组示例保留等宽两翼，末组缩放淡入淡出并支持反向中断，收起首帧屏蔽操作，墨屏直达终态。
- **本次复审**　唱片页操作区降低两端光斑强度，圆角内缘不再叠加矩形亮线。禁用动效时操作键立即到位。
- **[官方案例渲染对照](index.html?mode=case#component_actionbar)**　秒表支持暂停、继续和复位。点击右侧图标进入模拟录音，可标记、暂停或停止。波形由程序绘制，不调用麦克风。 [查看截图](official/controls/component_actionbar.webp)
- **首轮提交与回归**　`3c48be5` · [操作栏收起中末组不可点击，主键仍居中](../../test/p2_test.dart#L72)
- **待办**　缩放幅度为 Flutter 近似值，竖向栏高度过渡和原生投影待录屏对照。
- **验收**　增加紧凑组合和展开录帧，左右数量不等时主键中心不漂移，墨屏关闭过渡。

[浅色](current/light/component_actionbar.png) · [深色](current/dark/component_actionbar.png) · [墨屏](current/ink/component_actionbar.png) · [深纸墨屏](current/ink-dark/component_actionbar.png) · [改前 light](before/light/component_actionbar.png) · [改前 dark](before/dark/component_actionbar.png)

### 数字加减 · counter · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/counter-0000001929853284) · [图 03](../reference/design/img/counter_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-counter) · [示例 L222](../reference/api/ohos-arkui-advanced-Counter.md#L222) · [`OhosCounter`](../../lib/src/widgets/ohos_counter.dart#L28) · [counter.ets](../reference/source/counter.ets)

- **对照**　图 03 是紧凑数字加减。零值时减号置灰符合边界反馈，已有长按连发。
- **首轮**　保留零值及左右键样本。 P2 · 按 CounterType.LIST 示例与紧凑图 03 增加 label、editable。提交夹取上下限，非法输入回滚，方向键复用步长和单侧禁用条件。
- **本次复审**　复核两侧圆形按钮间距、居中数字和减至下限的禁用态。连发计时独立于装饰动画。
- **[官方案例渲染对照](index.html?mode=case#counter)**　初始值 999，支持连按与数字编辑。实际步进器按钮间距按库内令牌。 [查看截图](official/controls/counter.webp)
- **首轮提交与回归**　`239086f` · [列表计数器越界回正并按方向键步进](../../test/p2_test.dart#L412)
- **待办**　仅支持整数，列表型极窄容器和软键盘失焦行为仍需复核。
- **验收**　分离数值模型与布局，输入越界时纠正，长按到上下限停止，方向键与触摸结果一致。

[浅色](current/light/counter.png) · [深色](current/dark/counter.png) · [墨屏](current/ink/counter.png) · [深纸墨屏](current/ink-dark/counter.png)

### 图片 · image · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/image-0000001956975273) · [图 03](../reference/design/img/image_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-image) · [示例 L1212](../reference/api/ts-basic-components-image.md#L1212) · [`OhosImage`](../../lib/src/widgets/ohos_image.dart#L160)

- **对照**　图 03 是照片适配场景，样本用本地标志验证圆角和选中边框，素材不同。
- **首轮**　先解码再取图，避免把未加载状态当成成图。 P2 · 按图 03 与 objectRepeat、resizable 示例增加平铺、九宫格、颜色滤镜与采样质量，切片范围无效时回退，起始边对齐跟随文字方向。
- **本次复审**　相册六图的圆角与选择框位置稳定，选择标记独立绘制。墨屏主题保留照片原色，不做整页灰阶滤镜。
- **[官方案例渲染对照](index.html?mode=case#image)**　用原创柠檬图案还原粉色背景和斜向重复排列。保留选中框，果肉与投影是绘制纹理。 [查看截图](official/controls/image.webp)
- **首轮提交与回归**　`0374258` · [九宫格优先，非法切片回退平铺并应用滤镜](../../test/p2_test.dart#L500)
- **待办**　动图完成事件、HDR 与极小目标九宫格边界仍需实测。
- **验收**　先补同一素材的宽图、竖图、失败占位和九宫格，检查裁切与回调尺寸，再评估解码和 HDR。

[浅色](current/light/image.png) · [深色](current/dark/image.png) · [墨屏](current/ink/image.png) · [深纸墨屏](current/ink-dark/image.png)

### 列表 · list · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/list-0000001929853910) · [图 02](../reference/design/img/list_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-list) · [示例 L1723](../reference/api/ts-container-list.md#L1723) · [`OhosListTile`](../../lib/src/widgets/ohos_list_tile.dart#L57) · [composelistitem.ets](../reference/source/composelistitem.ets)

- **对照**　图 02 展示分组卡片中间行的按下态，样本为普通静态列表项。
- **首轮**　固定三行、分隔与尾图标，选中及组尾吸底已有独立实现。 P2 · 参考图 02 与 ListItem 示例，增加 pressRadius 和 onLongPress。测试用当前行锚定菜单，长按和点按互斥。
- **本次复审**　修复实色行遮住选中底色的问题，墨屏选中轮廓不挤动内容。侧滑越过删除阈值再收到取消事件会回原位。
- **[官方案例渲染对照](index.html?mode=case#list)**　初始第二项浅灰圆底，按行切换，卡片不额外画分隔线。实际列表文字随主题适配。 [查看截图](official/controls/list.webp)
- **首轮提交与回归**　`4bd3342` · [列表长按菜单选择不重复触发行点击](../../test/p2_test.dart#L252)
- **待办**　预览内容和分组浮层需业务组合，横滑删除阈值未细分。
- **验收**　补分组按压、长按预览、横滑回弹三态，检查吸顶吸底共存、取消无删除、无重复点击。

[浅色](current/light/list.png) · [深色](current/dark/list.png) · [墨屏](current/ink/list.png) · [深纸墨屏](current/ink-dark/list.png)

### 选择器 · picker · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/picker-0000001956852749) · [图 03](../reference/design/img/picker_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-ui-picker-component) · [示例 L322](../reference/api/ts-container-ui-picker-component.md#L322) · [`OhosWheelPicker`](../../lib/src/widgets/ohos_picker.dart#L97)

- **对照**　图 03 显示日期标题、三列滚轮、农历和底部操作。样本检查两列滚轮的选中带。
- **首轮**　保留滚轮、日期与时间实现。 P2 · 按图 04 和 ts-basic-components-calendarpicker.md 示例 2、4 增加 OhosCalendarPicker。支持跨年、跨月、周首日、相邻月份补位、范围禁用和选中圆底过渡。
- **本次复审**　减少动态效果时滚轮联动直接跳到目标项，避免零时长驱动滚动。检查选中带对齐、上下渐隐与日期列。
- **[官方案例渲染对照](index.html?mode=case#picker)**　日期初始为 2026 年 5 月 1 日。勾选后显示公历对应农历，滚轮仍使用公历数字列。 [查看截图](official/controls/picker.webp)
- **首轮提交与回归**　`060a81c` · [公历月视图可选闰日，范围外不回调](../../test/p2_test.dart#L387)
- **待办**　入口与确认取消由宿主组合，农历换算、原生滚轮惯性与触感未实现。
- **验收**　先补日期外壳和月历，覆盖闰日、月底及停滚回调，再验证农历数据来源与系统触感。

[浅色](current/light/picker.png) · [深色](current/dark/picker.png) · [墨屏](current/ink/picker.png) · [深纸墨屏](current/ink-dark/picker.png)

### 进度条 · progress · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/progress-0000001929656644) · [图 01](../reference/design/img/progress_01.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-progress) · [示例 L390](../reference/api/ts-basic-components-progress.md#L390) · [`OhosProgressIndicator`](../../lib/src/widgets/ohos_progress_indicator.dart#L238)

- **对照**　图 01 为示意封面，穿戴配图不作手机尺寸依据。样本检查 60% 环形与线性。
- **首轮**　保留多种进度画法和不确定进度循环。 P2 · 按 Progress 示例区分确定值与加载态，各形态可选 transitionDuration。初次直接就位，更新插值可打断，胶囊百分比和填充同步，禁动画跳至目标值。
- **本次复审**　区分数值过渡与加载状态。减少动态效果时确定进度直接到位，仍保留加载中提示，避免误判为卡住。
- **[官方案例渲染对照](index.html?mode=case#progress)**　点击首卡切换加载和完成。保留红底示意内容，未绘制原图设计辅助线。 [查看截图](official/controls/progress.webp)
- **首轮提交与回归**　`2838ae4` · [确定进度平滑过渡并可从中途反向](../../test/p2_test.dart#L466)
- **待办**　不确定态轨迹和速度还需原生录帧校准。
- **验收**　采集 0、60%、100% 和不确定态，比较起点、扫角、结束帧，减少动画时仍能识别正在加载。

[浅色](current/light/progress.png) · [深色](current/dark/progress.png) · [墨屏](current/ink/progress.png) · [深纸墨屏](current/ink-dark/progress.png)

### 滚动条 · scrollbar · 动效

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/scrollbar-0000001956815473) · [图 02](../reference/design/img/scrollbar_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-scrollbar) · [示例 L157](../reference/api/ts-basic-components-scrollbar.md#L157) · [`OhosScrollbar`](../../lib/src/widgets/ohos_scrollbar.dart#L78)

- **对照**　图 02 右侧胶囊滚动条贴近边缘，原墨屏默认拇指依赖透明度。
- **首轮**　默认条色与渐隐时长接入策略。 P2 · 对照图 02、ScrollBar 示例和宽度令牌，expandOnInteraction 通过 RawScrollbarState 判断拇指命中并在 4–8vp 间过渡。松手、取消和移出回落。
- **本次复审**　复查阅读设置列表的轨道与边距。淡出、交互增宽按动效策略处理，滚动位置仍跟随内容。
- **[官方案例渲染对照](index.html?mode=case#scrollbar)**　滚动和拖动可见滑块，设置列表可过滤。头像、网络状态和分组密度为本地数据。 [查看截图](official/controls/scrollbar.webp)
- **首轮提交与回归**　`78b7873` · [滚动条按压增宽，取消后复原](../../test/p2_test.dart#L304)
- **待办**　独立于内容的滚动条仍受 RawScrollbar 限制，触屏热区沿用 Flutter。
- **验收**　在长列表上测显示、拖动、松开和空闲四阶段，拇指位置单调，常驻模式不隐藏。

[浅色](current/light/scrollbar.png) · [深色](current/dark/scrollbar.png) · [墨屏](current/ink/scrollbar.png) · [深纸墨屏](current/ink-dark/scrollbar.png) · [改前 ink](before/ink/scrollbar.png)

### 搜索框 · search · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/search-0000001956852741) · [图 02](../reference/design/img/search_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-search) · [示例 L1642](../reference/api/ts-basic-components-search.md#L1642) · [`OhosSearchBar`](../../lib/src/widgets/ohos_search_bar.dart#L19)

- **对照**　图 02 为胶囊和左侧图标。样本空态成立，未展示有字及取消状态。
- **首轮**　清空键出现消失遵守动效策略。 P2 · 依据入口配图和 Search 示例保留搜索操作，floating 选择光感背板，清空恢复焦点，禁用时不删除内容。
- **本次复审**　通讯录实拍检查搜索框与分段按钮间距。清空键过渡遵循系统动效设置，输入过滤结果保持实时更新。
- **[官方案例渲染对照](index.html?mode=case#search)**　点放大镜进入实际搜索。保留标题、副标题和浅灰占位内容，输入序号可筛选。 [查看截图](official/controls/search.webp)
- **首轮提交与回归**　`48d2496` · [悬浮搜索长查询可清空并保持焦点，禁用不清空](../../test/p2_test.dart#L208)
- **待办**　手柄、输入法候选区与悬浮材质对比度需设备联调。
- **验收**　补聚焦、输入、清空、取消组合，检查长查询不会推走操作区，清空后焦点保留。

[浅色](current/light/search.png) · [深色](current/dark/search.png) · [墨屏](current/ink/search.png) · [深纸墨屏](current/ink-dark/search.png)

### 滑动条 · slider · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/slider-0000001957012565) · [图 02](../reference/design/img/slider_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-slider) · [示例 L968](../reference/api/ts-basic-components-slider.md#L968) · [`OhosSlider`](../../lib/src/widgets/ohos_slider.dart#L47)

- **对照**　图 02 是媒体进度场景，样本为横向连续滑动条。已有步进、气泡与有效区间。
- **首轮**　保留 42% 定位样本。 P2 · 按 Slider reverse 和竖向示例补方向映射，竖向默认从上到下，使用同一有效区间和步进，提示气泡在左侧。
- **本次复审**　唱片页拖动到 2:04 后，浮签对准滑块。核对深色背景上的轨道和操作栏间隙，未改滑动数值映射。
- **[官方案例渲染对照](index.html?mode=case#slider)**　拖动时间轴、切歌和播放计时可操作。封面替换为海岸照片，无音频，次级工具未铺满。 [查看截图](official/controls/slider.webp)
- **首轮提交与回归**　`348cc5d` · [竖向滑条反转与有效区间共用映射](../../test/p2_test.dart#L439)
- **待办**　边缘自动翻转气泡、系统形变手柄及无障碍方向键映射待复核。
- **验收**　增加方向映射，验证竖向两端、反向、禁用、离散刻度和有效区间，数值气泡不遮挡指针。

[浅色](current/light/slider.png) · [深色](current/dark/slider.png) · [墨屏](current/ink/slider.png) · [深纸墨屏](current/ink-dark/slider.png)

### 子标题 · subheader · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/subheader-0000001929816012) · [图 03](../reference/design/img/subheader_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-subheader) · [示例 L146](../reference/api/ohos-arkui-advanced-SubHeader.md#L146) · [`OhosSubheader`](../../lib/src/widgets/ohos_subheader.dart#L110) · [subheader.ets](../reference/source/subheader.ets)

- **对照**　图 03 主标题和更多操作同排，样本有副标题，尾操作与下行对齐。
- **首轮**　保留双行基线样本。 P2 · 按图 03 和 SubHeader 操作示例提供可横滑 actions 槽和 loading 替换，限制长尾文案宽度，短操作仍靠右贴边。
- **本次复审**　路线标题和尾部查看操作保持同一行，右侧热区与下方筛选分开。复核窄屏放大字的边界。
- **[官方案例渲染对照](index.html?mode=case#subheader)**　可左右浏览图标和展开更多，灰色示意区域使用应用图标和卡片代替。 [查看截图](official/controls/subheader.webp)
- **首轮提交与回归**　`acf8668`、`2e507d5` · [子标题窄窗图标组和加载态互斥](../../test/p2_test.dart#L348) · [子标题短操作仍靠右](../../test/p2_test.dart#L375)
- **待办**　下拉内容通过槽位组合，长标题仍以换行省略为主。
- **验收**　提取尾部插槽，验证纯标题、双行、图标组和加载态。320vp 下尾操作保有可点宽度。

[浅色](current/light/subheader.png) · [深色](current/dark/subheader.png) · [墨屏](current/ink/subheader.png) · [深纸墨屏](current/ink-dark/subheader.png)

### 文本 · text · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/text-0000001956975261) · [图 03](../reference/design/img/text_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-text) · [示例 L2117](../reference/api/ts-basic-components-text.md#L2117) · [`OhosText`](../../lib/src/widgets/ohos_text.dart#L57)

- **对照**　图 03 有多级标题和段落，本例为两行正文，未覆盖完整排版。
- **首轮**　保留现有字体层级与截断。 P2 · 按设计文档的 16vp 渐隐带及 Text 对齐示例补 marquee。仅溢出启动，首尾停留，减少动画或墨屏时支持手动横滑。
- **本次复审**　手记正文沿用页面排版。跑马灯服从减少动态效果，静态文本不随外层材质渐隐。
- **[官方案例渲染对照](index.html?mode=case#text)**　标题、段落和行间插图沿用阅读版式，点正文改变字号。采用原创英文段落和本地图片。 [查看截图](official/controls/text.webp)
- **首轮提交与回归**　`e0fe398` · [跑马灯仅在溢出时启动，墨屏可手动滚动](../../test/p2_test.dart#L523)
- **待办**　复杂富文本、混合方向和屏幕阅读器逐字行为仍需验证。
- **验收**　先加中英混排、超长单词、放大字号对照，跑马灯只在溢出时启动，禁动画可读全文。

[浅色](current/light/text.png) · [深色](current/dark/text.png) · [墨屏](current/ink/text.png) · [深纸墨屏](current/ink-dark/text.png)

### 即时反馈 · toast · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/toast-0000001929656648) · [图 02](../reference/design/img/toast_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/arkts-apis-uicontext-promptaction) · [示例 L346](../reference/api/hds-arkts-apis-uicontext-promptaction.md#L346) · [`showOhosToast`](../../lib/src/widgets/ohos_toast.dart#L92)

- **对照**　图 02 浅色悬浮提示，样本为深色短提示，底部留白可见。
- **首轮**　保留现有纯色与灰阶表面。 P2 · 对照图 02 和 showToast systemMaterial 示例增加可选材质，进退场在指定时长内完成，同一 Overlay 只保留最新提示，关闭时回收定时器。
- **本次复审**　保存成功实拍显示厚材质背板、图标与文字。退场计入总驻留时长，极短显示时间跳过淡入淡出。
- **[官方案例渲染对照](index.html?mode=case#toast)**　设置页点击更新可重放轻提示，文字、位置与字体由当前视口和主题决定。 [查看截图](official/controls/toast.webp)
- **首轮提交与回归**　`51f55d2` · [连续提示替换并按总时长摘除](../../test/p2_test.dart#L236)
- **待办**　长文本沿用最多三行省略，逐级缩字与实机高对比度仍待核验。
- **验收**　先做可切换表面与过渡，测连续提示、超长内容及横屏安全区，结束后 Overlay 无残留。

[浅色](current/light/toast.png) · [深色](current/dark/toast.png) · [墨屏](current/ink/toast.png) · [深纸墨屏](current/ink-dark/toast.png)

### 状态按钮 · togglebutton · 视觉

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/togglebutton-0000001956842045) · [图 02](../reference/design/img/togglebutton_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-toggle) · [示例 L277](../reference/api/ts-basic-components-toggle.md#L277) · [`OhosToggleButton`](../../lib/src/widgets/ohos_toggle_button.dart#L13)

- **对照**　图 02 浅底状态按钮有选中差别，原墨屏两态都近似白底描边。
- **首轮**　墨屏选中反相，长标签单行省略。 P2 · 按图 02 和 ToggleType.Button 示例区分已选、未选与禁用，支持 focusNode 和键盘，胶囊过渡受时长策略控制。共用按压组件也支持仅长按的工具栏项。
- **本次复审**　对照相册多选和取消后的状态色、文字边界。状态过渡接入统一时长策略，墨屏保留反相反馈。
- **[官方案例渲染对照](index.html?mode=case#togglebutton)**　点击筛选后可以独立勾选联系人。未使用原图人物照片和桌面壁纸。 [查看截图](official/controls/togglebutton.webp)
- **首轮提交与回归**　`80c913f` · [状态按钮禁用时阻止点击，启用后可键盘切换](../../test/p2_test.dart#L156)
- **待办**　沉浸光感继续由外层按场景配置。
- **验收**　设计可选禁用参数，核对纯字与图文、键盘及墨屏，禁用无回调，长词不挤出图标。

[浅色](current/light/togglebutton.png) · [深色](current/dark/togglebutton.png) · [墨屏](current/ink/togglebutton.png) · [深纸墨屏](current/ink-dark/togglebutton.png) · [改前 light](before/light/togglebutton.png) · [改前 dark](before/dark/togglebutton.png) · [改前 ink](before/ink/togglebutton.png)

### 工具栏 · toolbar · 组件

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/toolbar-0000001929683232) · [图 02](../reference/design/img/toolbar_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ohos-arkui-advanced-toolbar) · [示例 L282](../reference/api/ohos-arkui-advanced-ToolBar.md#L282) · [`OhosToolbar`](../../lib/src/widgets/ohos_toolbar.dart#L85) · [toolbar.ets](../reference/source/toolbar.ets)

- **对照**　图 02 工具栏是图标加文字，样本中间项激活，底部系统手势区未取样。
- **首轮**　保留普通栏、激活态与现有更多入口。 P2 · 对照平铺图 02、悬浮规范与 ToolBar 例，floating 启用安全区和圆角光感，外露项可长按或自定义图标，六项仍收纳为四加一。
- **本次复审**　相册三项工具保持底部平铺，未套用悬浮页签的宽度。核对图文居中和删除后的撤销入口。
- **[官方案例渲染对照](index.html?mode=case#toolbar)**　底部三个操作键可切换蓝色星标。额外在内容区显示大星，便于观察选择结果。 [查看截图](official/controls/toolbar.webp)
- **首轮提交与回归**　`2325cf4` · [悬浮工具栏六项收纳，长按不触发点击](../../test/p2_test.dart#L102)
- **待办**　更多菜单沿用标准图标和点击行为，自定义图标需控制尺寸。
- **验收**　补悬浮组合，检查多于五项进入更多、安全区不挤文字、禁用项按压无反馈及逐项读屏名称。

[浅色](current/light/toolbar.png) · [深色](current/dark/toolbar.png) · [墨屏](current/ink/toolbar.png) · [深纸墨屏](current/ink-dark/toolbar.png)

## P3 · 4 项

### 新事件标记 · badge · 验证

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/badge-0000001929816016) · [图 02](../reference/design/img/badge_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-badge) · [示例 L175](../reference/api/ts-container-badge.md#L175) · [`OhosBadge`](../../lib/src/widgets/ohos_badge.dart#L70)

- **对照**　图 02 的数字角标贴附图标右上。1、15、99+ 能区分，图标与字号环境不同。
- **首轮**　固定三档数字样本。 P3 · 对照图 02 和 Badge 数值与空值示例，附着角标不截获触摸，限制单行。2 倍字验证点、零、99、99+、自定三位数的宿主尺寸和右上点击。
- **本次复审**　收藏数跟随底栏收窄，未盖住书签图标。徽标自身保持静态，不随触点放大。
- **[官方案例渲染对照](index.html?mode=case#badge)**　点击清除 99+ 和 3 两处角标。金色信息卡采用实色，头像和奖品图标与配图有别。 [查看截图](official/controls/badge.webp)
- **首轮提交与回归**　`a956b92` · [两倍字号下点、零、临界数字和三位数不挤动宿主](../../test/p3_test.dart#L12)
- **待办**　放大字与超小图标重叠面积还需实机复拍。
- **验收**　在导航图标和头像上复拍点、零、上限和三位数，检查文字不切边、切换不挤动宿主。

[浅色](current/light/badge.png) · [深色](current/dark/badge.png) · [墨屏](current/ink/badge.png) · [深纸墨屏](current/ink-dark/badge.png)

### 空白 · blank · 验证

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/blank-0000001956815485) · [图 02](../reference/design/img/blank_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-blank) · [示例 L84](../reference/api/ts-basic-components-blank.md#L84) · [`OhosBlank`](../../lib/src/widgets/ohos_blank.dart#L14)

- **对照**　图 02 中间空白撑开首尾。本库在 Row 中由 Expanded 分配剩余宽度。
- **首轮**　固定首尾布局和宽度检查。 P3 · 按图 02 和 Blank 左右分栏示例增加 axis。无界 Row 留出 minSize，长标题优先省略；无界纵向列表保留原高度。
- **本次复审**　复查相册操作行的弹性留白和右端按钮。空白区域不绘制光影，窄屏以按钮可操作为先。
- **[官方案例渲染对照](index.html?mode=case#blank)**　两端文字变化后右侧箭头仍靠边。粉色测量标记只在参考图中出现。 [查看截图](official/controls/blank.webp)
- **首轮提交与回归**　`1f721dd` · [留白在无界 Row 和 ListView 不产生无限尺寸](../../test/p3_test.dart#L45)
- **待办**　有界时仍填满父级分配的空间，最小留白不能突破紧约束。
- **验收**　补横向最小间隔组合示例，验证长文本先省略，无界纵向列表不出现无限高度。

[浅色](current/light/blank.png) · [深色](current/dark/blank.png) · [墨屏](current/ink/blank.png) · [深纸墨屏](current/ink-dark/blank.png)

### 分隔器 · divider · 验证

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/divider-0000001956815469) · [图 03](../reference/design/img/divider_03.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-divider) · [示例 L142](../reference/api/ts-basic-components-divider.md#L142) · [`OhosDivider`](../../lib/src/widgets/ohos_divider.dart#L69)

- **对照**　图 03 是列表内缩分隔线，样本为独立横线，缩进由父布局控制。
- **首轮**　保留现有横竖方向和端帽实现。 P3 · 按图 03 和 Divider.strokeWidth 示例保留默认 1 物理像素，端点内缩半个线宽，粗横线不再只占 1vp。验证 1、1.5、2、3 倍横竖几何。
- **本次复审**　核对浅深底细线和缩进端点。分数像素比仍按物理像素对齐，线条不应用发光。
- **[官方案例渲染对照](index.html?mode=case#divider)**　分组内只画一条缩进线，点击行可查看序号。没有叠加设计标注中的测量线。 [查看截图](official/controls/divider.webp)
- **首轮提交与回归**　`faa43f5` · [横竖线整数和分数倍率均为一个物理像素，圆端粗线有足够高度](../../test/p3_test.dart#L81)
- **待办**　宿主偏移造成的亚像素抗锯齿、墨屏面板残影仍需设备测试。
- **验收**　用 1、1.5、2、3 倍像素比核对横竖分隔线，圆端不切边，灰阶下不断线。

[浅色](current/light/divider.png) · [深色](current/dark/divider.png) · [墨屏](current/ink/divider.png) · [深纸墨屏](current/ink-dark/divider.png)

### 文本时钟 · textclock · 验证

[设计](https://developer.huawei.com/consumer/cn/doc/design-guides/textclock-0000001929656652) · [图 02](../reference/design/img/textclock_02.png) · [开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-textclock) · [示例 L422](../reference/api/ts-basic-components-textclock.md#L422) · [`OhosTextClock`](../../lib/src/widgets/ohos_text_clock.dart#L98)

- **对照**　图 02 含日期和星期，本例固定 10:24:36，差异来自格式串。
- **首轮**　冻结时间源，避免秒跳引起截图漂移。 P3 · 根据图 02 和 TextClock 启停示例，builder 复用同一刷新源。英文 12 小时制使用 AM、PM，测试跨年、暂停、重复恢复和 24 小时中文星期。
- **本次复审**　复核日期、星期、时间的行内基线。计时仍随系统时间更新，复拍时间引起的差异不计为样式改变。
- **[官方案例渲染对照](index.html?mode=case#textclock)**　初始为配图时间，点击切换本地时钟。字体跟随示例宿主。 [查看截图](official/controls/textclock.webp)
- **首轮提交与回归**　`dd18635` · [文本时钟暂停跨年、重复启动和中英格式](../../test/p3_test.dart#L121)
- **待办**　中英以外的本地化、系统字体数字基线仍需复核。
- **验收**　补中英、12/24 小时、跨日与暂停场景。暂停不改变显示，恢复后只注册一个刷新源。

[浅色](current/light/textclock.png) · [深色](current/dark/textclock.png) · [墨屏](current/ink/textclock.png) · [深纸墨屏](current/ink-dark/textclock.png)
