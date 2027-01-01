# 华为设计资料索引

[主计划](README.md) · [现状](BASELINE.md) · [控件五端表](CONTROLS.md) · [UX 条款](UX.md)

**2026-12-26 核对。** 从[设计首页](https://developer.huawei.com/consumer/cn/design)、[设计入门](https://developer.huawei.com/consumer/cn/design/devstart/)、[设计资源](https://developer.huawei.com/consumer/cn/design/resource/)进入。以[设计理念](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-concepts-0000001795698445)渲染后的“应用设计”侧栏为目录，合并正文内链并按文档标识去重。首页突出沉浸光感、组件、智感握姿、闪控球和闪控窗、可变字体、碰一碰，详见下表 D008、D024、D105、D089、D004、D103。

| 目录 | 本轮收录 | 使用方法 |
| --- | ---: | --- |
| [通用设计基础](#通用设计基础) | 23 | 理念、视觉、布局、动效、文案、全球化与隐私 |
| [控件](#控件) | 49 | 概览 1、分类 6、控件 42 |
| [人机交互](#人机交互) | 11 | 输入事件、光标、焦点、拖拽与框选 |
| [系统特性与能力](#系统特性与能力) | 23 | 划分组件、应用与系统职责 |
| [元服务设计](#元服务设计) | 13 | 接入时启用的宿主体验 |
| [针对多设备设计](#针对多设备设计) | 20 | 手机 1、折叠 5、电脑 6、座舱 7、智慧屏 1 |
| [应用设计最佳实践](#应用设计最佳实践) | 14 | 概述和 13 类应用，含首页 12 类的 36 个场景链接 |
| [应用 UX 体验标准](#应用-ux-体验标准) | 7 | 概述与 6 张标准表 |
| **合计** | **160** | 含有链接的目录页，不能作为已实现项数 |

侧栏有 167 个带链接的节点。D126 为平板独立页，D140–144 与 D167 为穿戴专题和标准，均不纳入新增设备任务。序号只供本次定位，后续按 URL 尾部文档标识跟踪。每行的页名链接网页，MD 链接官方 Markdown，图数按正文 Markdown 图片引用次数计数。**2,396 次引用包含重复图和混合设备章节**，其中 42 篇控件正文有 608 次。核读了断点、栅格、座舱视野和应用框架等关键配图，其他图仍需按设备逐张归档。各行最后一列为项目建议。

## 访问与复核

这 160 个网页均返回 HTTP 200，页面头的 `link[rel="alternate"][type="text/markdown"]` 指向同一网址加 `.md`。逐一 GET 的 Markdown 均为 200，首级标题与侧栏相符。正文常指向 `design-guides/<slug>`，先把标识与目录匹配，再读 `doccenter-ux-design/<slug>.md`。先移除查询、尾斜线及锚点，网页锚点单独保存用于找例子。目录页正文可能少列同级页面，例如只顺着视觉风格页会漏掉部分基础项。

```sh
page='https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/phone-0000001776694632'
curl -fsSL "$page" | grep 'type="text/markdown"'
curl -fsSL "$page.md" | head -n 3
```

设计首页和资源首页去掉尾斜线后直接加 `.md` 实测为 404。应用设计以外，正文链接中的 `best-practices` 和 `harmonyos-guides` 两类共定位到 45 个去锚点 URL，本次取回的 HTML 未声明 Markdown。其网页能加载外壳不等于读到正文。下文另列打开核读的 8 篇开发实践。API 引用、培训、社区、下载包与非目标平台不计入 160 页。

复核时重新展开网页侧栏并核对网页标题、Markdown 首行和标识集合，再按设备解析图注、表格和规则编号。资料漂移时先查看新增、撤下、改名及条文等级变化。不要把带签名的 CDN 图链写成永久来源。本页保存链接和分析，不提交官网正文或设计源文件。`doc/reference/` 保持现有镜像职责，更新只通过 [upstream.sh](../../tool/upstream.sh)。原有 `ux` 流程聚焦控件，不会自动更新本页。

## 设计资源与实查结果

| 官方资源 | 本轮发现 | 使用边界 |
| --- | --- | --- |
| [设计组件](https://developer.huawei.com/consumer/cn/design/resource/#60272c45-248c-4367-9e5c-88bd3057d7f1) | 共用包与智慧屏包各有 Sketch、PIX。本轮检查了四个 ZIP 的目录和两份 Sketch 的内部页与图层名 | 见下表，未见单列的座舱设计组件包，先用 D133–139 及车型资料 |
| [系统能力特征](https://developer.huawei.com/consumer/cn/design/resource/#d0ef2aba-6edf-4b93-a8fe-bb7da429c8a7) | 通知、实况窗、闪控、服务卡片、播控、分享、启动页、碰一碰、靠近发现 | 为每个宿主用例核对官方模板，不能用自绘样张证明系统已接入 |
| [产品机框](https://developer.huawei.com/consumer/cn/design/resource/#f0093452-6f52-4b90-951d-636016b70008) | 设备展示素材 | 仅用于展示和标注，实际避让读窗口数据 |
| [品牌与产品](https://developer.huawei.com/consumer/cn/design/resource/#012589f7-4906-4ffc-ac39-eb7957fb4d76) | 品牌、分享、账号、支付、元服务头像、应用市场 | 由应用按品牌规范选用，复用前核对许可 |
| [字体与图标](https://developer.huawei.com/consumer/cn/design/resource/#aca70492-8edf-4ae8-b789-74ed7daa2796) | 下载项响应头确认 HarmonyOS Sans、AppIcon Design 两个包 | 字体回退、应用图标、界面符号分别处理，未将字体打入包 |
| [工具](https://developer.huawei.com/consumer/cn/design/resource/#16196472-ba8e-46ab-9027-f668c66239f2) | HMOS 代码工坊、[HarmonyOS Symbol](https://developer.huawei.com/consumer/cn/design/harmonyos-symbol/) | 查图形含义、分层和动效。Flutter 侧核对 `harmony_icons` 的 `OhosIcons`，缺失项另列 |

| 组件包 | ZIP 字节 | SHA-256 前 12 位 | 可复查线索 |
| --- | ---: | --- | --- |
| 共用 Sketch | 34,608,327 | `a090af9bfc23` | `HarmonyOS Component Library.sketch` 有控件、color-light、color-dark、font 四页 |
| 共用 PIX | 13,762,854 | `8b465039aeb4` | `HarmonyOS Component Library.pix`，仅检查文件结构 |
| 智慧屏 Sketch | 1,899,360 | `c93b0e8ea653` | 按导航、操作、展示、输入、选择、容器分六页，可检索 Menu、Search、Slider、Dialog 等 |
| 智慧屏 PIX | 2,153,215 | `97019b57903d` | 内层有 `HMOS TV Library 5.1.pix`，不能仅凭入口推定为 7.0 规格 |

共用包的 ZIP 外名只写手机、折叠屏、平板，但 Sketch 控件页 844 个顶层图层名中，402 个含 `/Phone/`、8 个含 `/Foldable/`、238 个含 `/PC/`，后者包括 40 个设计尺寸模板。电脑样本可从 `Controls/Menu/PC/`、`Controls/Button/PC/`、`Navigation/TitleBar/PC/`、`Container/Dialog/PC/` 开始。计数包括状态和模板，不能据此推算组件种数。图层用于比对，仍须核对设计指南、实际组件令牌和宿主版本。

## 开发实践补充

| 官方页面 | 可以交叉检查的行为 |
| --- | --- |
| [响应式布局](https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-multi-device-responsive-layout) | 宽度五档与高宽比三档，结合 D012 断点图 |
| [多设备交互](https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-multi-interaction) | 同一意图通过不同输入触发 |
| [阔折叠与阔直板](https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-purax-guide) | 短高窗口中的空间利用和沉浸浏览 |
| [多设备长视频](https://developer.huawei.com/consumer/cn/doc/best-practices/multi-video-app) · [多设备即时通讯](https://developer.huawei.com/consumer/cn/doc/best-practices/multi-communication-app) | 悬停播放、评论和聊天分栏的可操作样例 |
| [窗口沉浸式](https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-multi-device-window-immersive) · [窗口模式](https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-multi-device-window-mode) | 标题区、窗口模式与宿主职责 |
| [折叠电脑应用开发](https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-mate-book-fold) | 折痕区域、上下屏、软键盘或磁吸键盘占用下屏 |

以上是 ArkUI 或系统侧行为参照，逐项验证 Flutter 引擎能否收到同等信息。不能把 ArkTS 接口名作为已有 Dart API。

## 通用设计基础

| ID | 官方网页 | 原文 | 图 | 阶段 | 项目落点 |
| --- | --- | --- | ---: | --- | --- |
| D001 | [设计理念](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-concepts-0000001795698445) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-concepts-0000001795698445.md) | 0 | S1–S8 | 将人因、物理感知和跨端连续性分别落实为可测任务 |
| D002 | [视觉风格](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/visual_design-0000001823497081) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/visual_design-0000001823497081.md) | 0 | S2 | 建立视觉基础项清单，按侧栏补齐排版、圆角和间隔 |
| D003 | [视觉风格 / 色彩](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/color-0000001776857164) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/color-0000001776857164.md) | 179 | S2 | 分离基础色与文本、图标、容器、背景等语义角色，核对深浅表 |
| D004 | [视觉风格 / 鸿蒙黑体](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/font-0000001828772001) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/font-0000001828772001.md) | 16 | S2 | 系统字体优先，验证可变字重、数字、多语混排和缺字回退 |
| D005 | [视觉风格 / 文本排版](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/typography-0000002622688363) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/typography-0000002622688363.md) | 30 | S2 | 字级、行距、段落、标点避头尾与放大重排 |
| D006 | [视觉风格 / 应用图标](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/application-icon-0000001953444009) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/application-icon-0000001953444009.md) | 12 | S8 | 宿主核对桌面前景背景分层、掩模和各端图标资源 |
| D007 | [视觉风格 / HarmonyOS Symbol](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-icons-0000001929854962) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-icons-0000001929854962.md) | 15 | S2 | 系统符号与可用图标映射，核对分层着色、字重和减动替代 |
| D008 | [视觉风格 / 沉浸光感](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/immersivelight-0000002612101053) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/immersivelight-0000002612101053.md) | 8 | S2 | 区分材质厚度、用户强度与降级策略，建立叠层用例 |
| D009 | [视觉风格 / 圆角参数](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/corner-radius-parameter-0000002556468705) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/corner-radius-parameter-0000002556468705.md) | 15 | S2 | 按同层、父子层和组件覆盖值核对圆角，保留胶囊语义 |
| D010 | [视觉风格 / 间隔参数](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/interval-parameter-0000002562577161) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/interval-parameter-0000002562577161.md) | 16 | S1 | 分开记录设备边距、控件间距、栅格间距与安全区 |
| D011 | [布局](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-layout-0000001748539680) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-layout-0000001748539680.md) | 0 | S1 | 汇总布局规则，分别对窗口、分区、容器求值 |
| D012 | [布局 / 布局基础](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-layout-basics-0000001795579413) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-layout-basics-0000001795579413.md) | 14 | S1 | 断点图、栅格、单位、避让区与内容宽上限 |
| D013 | [布局 / 响应式应用架构](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-responsive-layout-structure-0000001748539684) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-responsive-layout-structure-0000001748539684.md) | 7 | S1 | 比较底部转侧边、侧导航和主从分栏，保留导航状态 |
| D014 | [布局 / 响应式布局方法](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-responsive-layout-method-0000001795698449) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-responsive-layout-method-0000001795698449.md) | 11 | S1 | 用同组数据对照拉伸、缩放、延伸、折行、缩进、挪移、重复与分栏 |
| D015 | [动效](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-animation-0000001750078484) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-animation-0000001750078484.md) | 0 | S2 | 将页面转场和控件反馈拆开验收 |
| D016 | [动效 / 概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-animation-overview-0000001750985338) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-animation-overview-0000001750985338.md) | 0 | S2 | 引力动效体系，串联操作起点、运动过程和最终落点 |
| D017 | [动效 / 设计原则](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/animation-design-principles-0000001750237392) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/animation-design-principles-0000001750237392.md) | 0 | S2 | 检查自然、简洁、及时、一致、等待反馈与品牌动效边界 |
| D018 | [动效 / 动效属性](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/animation-attributes-0000001797117229) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/animation-attributes-0000001797117229.md) | 12 | S2 | 时长、贝塞尔和弹性曲线、帧率随动作类型建档 |
| D019 | [动效 / 转场动效](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/transition-animation-0000001750078488) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/transition-animation-0000001750078488.md) | 0 | S2 | 层级、同层、共享元素或容器、淡入淡出与中断恢复 |
| D020 | [动效 / 手势动效](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/gesture-animation-0000001797038213) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/gesture-animation-0000001797038213.md) | 0 | S2 | 点击、拖动、滑动、夹捏、标题联动与取消轨迹 |
| D021 | [界面用语](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-ui-language-0000001795698453) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-ui-language-0000001795698453.md) | 5 | S3 | 删除、授权、失败与加载反馈写可翻译的短句，统一标点 |
| D022 | [全球化](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-globalization-0000001748539688) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-globalization-0000001748539688.md) | 10 | S2 | RTL、数字日期、图标镜像例外、文字扩张、文化与音效差异 |
| D023 | [隐私](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/privacy-0000001929972682) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/privacy-0000001929972682.md) | 4 | S8 | 宿主授权、选择器、权限理由及拒绝后可继续使用的路径 |

## 控件

控件行只列一个公开入口和手机检查示例，各端任务见[完整表](CONTROLS.md)。

| ID | 官方网页 | 原文 | 图 | 阶段 | 项目落点 |
| --- | --- | --- | ---: | --- | --- |
| D024 | [概览](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/general_overview-0000001929599380) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/general_overview-0000001929599380.md) | 42 | S3 | 核对六类控件与 42 个主题清单 |
| D025 | [导航类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_navigation-0000001929763488) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_navigation-0000001929763488.md) | 0 | S3 | 先测路由和选中，再核对导航外观 |
| D026 | [导航类 / 底部页签](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/bottomtab-0000001956787789) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/bottomtab-0000001956787789.md) | 35 | S3–S7 | `OhosNavigationBar` · 底部手势与联动收起 |
| D027 | [导航类 / 子页签](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/chipsgroup-0000001929788350) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/chipsgroup-0000001929788350.md) | 12 | S3–S7 | `OhosTabBar` · 下划线和胶囊，首项默认值回归 |
| D028 | [导航类 / 标题栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/titlebar-0000001929628982) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/titlebar-0000001929628982.md) | 39 | S3–S7 | `OhosAppBar` · 挖孔、滚动、返回 |
| D029 | [导航类 / 导航点](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/swiper-0000001956947629) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/swiper-0000001956947629.md) | 8 | S3–S7 | `OhosPageIndicator` · 滑动和页码同步 |
| D030 | [展示类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_view-0000001929604116) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_view-0000001929604116.md) | 0 | S3 | 先测阅读与信息层级，再核对状态反馈 |
| D031 | [展示类 / 文本](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/text-0000001956975261) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/text-0000001956975261.md) | 5 | S3–S7 | `OhosText` · 换行、字重、RTL |
| D032 | [展示类 / 分隔器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/divider-0000001956815469) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/divider-0000001956815469.md) | 6 | S3–S7 | `OhosDivider` · 整数像素，墨屏实线 |
| D033 | [展示类 / 子标题](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/subheader-0000001929816012) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/subheader-0000001929816012.md) | 12 | S3–S7 | `OhosSubheader` · 长标题与尾部操作 |
| D034 | [展示类 / 进度条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/progress-0000001929656644) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/progress-0000001929656644.md) | 5 | S3–S7 | `OhosProgressIndicator` · 确定与等待态语义 |
| D035 | [展示类 / 索引条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/alphabetindexer-0000001956975265) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/alphabetindexer-0000001956975265.md) | 13 | S3–S7 | `OhosAlphabetIndexer` · 滑选与浮层无操作 3 秒 |
| D036 | [展示类 / 滚动条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/scrollbar-0000001956815473) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/scrollbar-0000001956815473.md) | 10 | S3–S7 | `OhosScrollbar` · 拖动命中和隐藏 |
| D037 | [展示类 / 新事件标记](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/badge-0000001929816016) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/badge-0000001929816016.md) | 6 | S3–S7 | `OhosBadge` · 大数、圆点、语义去重 |
| D038 | [展示类 / 即时反馈](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toast-0000001929656648) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toast-0000001929656648.md) | 17 | S3–S7 | `showOhosToast` · 避开输入法与底栏 |
| D039 | [展示类 / 即时操作](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_snackbar-0000002340726169) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_snackbar-0000002340726169.md) | 12 | S3–S7 | `showOhosSnackBar` · 撤销、超时、关闭 |
| D040 | [展示类 / 气泡提示](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/popup-0000001956975269) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/popup-0000001956975269.md) | 19 | S3–S7 | `showOhosPopup` · 贴边翻转与箭头 |
| D041 | [展示类 / 数据可视化](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/datapanel-0000001956815481) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/datapanel-0000001956815481.md) | 14 | S3–S7 | `OhosDataPanel` · 读数语义与颜色之外的标记 |
| D042 | [展示类 / 二维码](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/qrcode-0000001929816020) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/qrcode-0000001929816020.md) | 10 | S3–S7 | `ExampleQrCode`（仅示例） · 静区与可扫性，深色回测 |
| D043 | [展示类 / 文本时钟](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textclock-0000001929656652) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textclock-0000001929656652.md) | 6 | S3–S7 | `OhosTextClock` · 语言与时间格式 |
| D044 | [展示类 / 图片](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/image-0000001956975273) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/image-0000001956975273.md) | 31 | S3–S7 | `OhosImage` · 比例裁切、失败和替代文本 |
| D045 | [展示类 / 空白](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/blank-0000001956815485) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/blank-0000001956815485.md) | 5 | S3–S7 | `OhosBlank` · 窄窗弹性留白 |
| D046 | [操作类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_controls-0000001956922769) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_controls-0000001956922769.md) | 0 | S3 | 核对命令、反馈、溢出和快捷键 |
| D047 | [操作类 / 按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/button-0000001929683228) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/button-0000001929683228.md) | 45 | S3–S7 | `OhosButton` · 命中边界与横屏宽度上限 |
| D048 | [操作类 / 下拉按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/select-0000001957001873) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/select-0000001957001873.md) | 11 | S3–S7 | `OhosSelect` · 选值、长文案、默认勾选回归 |
| D049 | [操作类 / 状态按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/togglebutton-0000001956842045) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/togglebutton-0000001956842045.md) | 6 | S3–S7 | `OhosToggleButton` · 选中、禁用与语义 |
| D050 | [操作类 / 操作块](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/chips-0000001929842624) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/chips-0000001929842624.md) | 9 | S3–S7 | `OhosChip` · 选中与删除热区分离 |
| D051 | [操作类 / 工具栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toolbar-0000001929683232) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toolbar-0000001929683232.md) | 9 | S3–S7 | `OhosToolbar` · 更多菜单与单手操作 |
| D052 | [操作类 / 核心操作栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_actionbar-0000002306891560) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_actionbar-0000002306891560.md) | 7 | S3–S7 | `OhosActionBar` · 底部遮挡与多按钮排布 |
| D053 | [操作类 / 菜单](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/menu-0000001957001877) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/menu-0000001957001877.md) | 12 | S3–S7 | `showOhosMenu` · 224 vp 与窄窗上限 |
| D054 | [操作类 / 文本选择菜单](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textselection-0000001956842049) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textselection-0000001956842049.md) | 8 | S3–S7 | `OhosSelectionToolbar` · 选区、手柄和键盘避让 |
| D055 | [输入类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_input-0000001956762929) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_input-0000001956762929.md) | 0 | S3 | 核对输入法、校验、替代输入和隐私 |
| D056 | [输入类 / 文本框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textinput-0000001957012557) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/textinput-0000001957012557.md) | 18 | S3–S7 | `OhosTextField` · 输入法、错误、清除与计数 |
| D057 | [输入类 / 搜索框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/search-0000001956852741) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/search-0000001956852741.md) | 21 | S3–S7 | `OhosSearchBar` · 搜索过渡与取消 |
| D058 | [输入类 / 数字加减](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/counter-0000001929853284) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/counter-0000001929853284.md) | 5 | S3–S7 | `OhosCounter` · 加减边界和长按取消 |
| D059 | [输入类 / 图案锁](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/patternlock-0000001929853902) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/patternlock-0000001929853902.md) | 4 | S3–S7 | `OhosPatternLock` · 路径取消和无障碍替代 |
| D060 | [选择类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_selection-0000001929763496) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_selection-0000001929763496.md) | 0 | S3 | 核对单选、多选、连续值和组语义 |
| D061 | [选择类 / 勾选](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/checkbox-0000001957012561) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/checkbox-0000001957012561.md) | 8 | S3–S7 | `OhosCheckbox` · 默认圆形，混合态可读 |
| D062 | [选择类 / 开关](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toggleswitch-0000001956852745) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/toggleswitch-0000001956852745.md) | 9 | S3–S7 | `OhosSwitch` · 拖出取消、边界点击 |
| D063 | [选择类 / 单选框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/radio-0000001929853288) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/radio-0000001929853288.md) | 5 | S3–S7 | `OhosRadio` · 视觉圆与实际命中分测 |
| D064 | [选择类 / 评分条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/rating-0000001929853906) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/rating-0000001929853906.md) | 3 | S3–S7 | `OhosRatingBar` · 拖动、RTL 和语义增减 |
| D065 | [选择类 / 滑动条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/slider-0000001957012565) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/slider-0000001957012565.md) | 14 | S3–S7 | `OhosSlider` · 连续、分段、取消 |
| D066 | [选择类 / 选择器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/picker-0000001956852749) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/picker-0000001956852749.md) | 22 | S3–S7 | `OhosWheelPicker` · 日期边界和滚动确定 |
| D067 | [选择类 / 色彩选择器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/color-picker-0000002574393143) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/color-picker-0000002574393143.md) | 11 | S3–S7 | `OhosColorPicker` · 横屏面板和预览 |
| D068 | [选择类 / 分段按钮](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/segmentbutton-0000001929853292) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/segmentbutton-0000001929853292.md) | 15 | S3–S7 | `OhosSegmentedButton` · 单多选、禁用与项数 |
| D069 | [容器类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_container-0000001929604124) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/component_container-0000001929604124.md) | 0 | S3 | 核对滚动、弹层和状态恢复 |
| D070 | [容器类 / 列表](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/list-0000001929853910) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/list-0000001929853910.md) | 51 | S3–S7 | `OhosList` · 横滑取消与滚动竞争 |
| D071 | [容器类 / 弹出框](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/dialog-0000001957012569) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/dialog-0000001957012569.md) | 26 | S3–S7 | `showOhosDialog` · 限宽、键盘、默认文字样式 |
| D072 | [容器类 / 半模态面板](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/bindsheet-0000001956852753) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/bindsheet-0000001956852753.md) | 24 | S3–S7 | `showOhosBottomSheet` · 顶距、拖动档位和取消 |

## 人机交互

| ID | 官方网页 | 原文 | 图 | 阶段 | 项目落点 |
| --- | --- | --- | ---: | --- | --- |
| D073 | [概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-overview-0000001795410269) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-overview-0000001795410269.md) | 1 | S2 | 定义输入能力与事件来源，允许同窗混用 |
| D074 | [手势](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-touchscreen-0000001928273206) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-touchscreen-0000001928273206.md) | 28 | S2 | 触摸手势仲裁、系统边缘优先，隔空手势由宿主提供 |
| D075 | [光标交互](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-cursor-0000001795531205) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-cursor-0000001795531205.md) | 23 | S5 | 选择、拖放、调整尺寸和悬浮的光标形态，S6 复用 |
| D076 | [焦点导航](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-focus-0000001748650376) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-focus-0000001748650376.md) | 11 | S5–S6 | 初始焦点、遍历、区域、记忆、显示时机和焦点样式 |
| D077 | [鼠标](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-mouse-0000001930021626) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-mouse-0000001930021626.md) | 0 | S5 | 单击、双击、次键、滚轮与触屏切换 |
| D078 | [键盘](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-keyboard-0000001928070488) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-keyboard-0000001928070488.md) | 0 | S5 | 焦点、常见命令、文本编辑、冲突与自定义快捷键 |
| D079 | [触控板](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-touchpad-0000002464444730) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-touchpad-0000002464444730.md) | 18 | S5 | 触控板双指操作，避免占用系统多指和边缘手势 |
| D080 | [常用交互](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-scenes-0000001748650380) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-scenes-0000001748650380.md) | 0 | S5 | 组合操作单独建用例 |
| D081 | [常用交互 / 拖拽](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-scenes-drag-0000001795410277) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-scenes-drag-0000001795410277.md) | 16 | S5 | 发起、悬停、可落点、释放和取消，跨窗交接给宿主 |
| D082 | [常用交互 / 框选](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-scenes-selection-0000001957005521) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-scenes-selection-0000001957005521.md) | 7 | S5 | 框选底板与加减选、连续选、焦点选 |
| D083 | [交互事件归一](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-interaction-events-0000001795531217) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/hmi-interaction-events-0000001795531217.md) | 9 | S2 | 复用业务动作，分别保留指针、触摸、遥控的反馈 |

## 系统特性与能力

| ID | 官方网页 | 原文 | 图 | 阶段 | 项目落点 |
| --- | --- | --- | ---: | --- | --- |
| D084 | [系统特性](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-0000001826860773) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-0000001826860773.md) | 0 | S8 | 列出系统所有权与降级行为，补查侧栏新增项 |
| D085 | [系统特性 / 导航条](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/navigation-0000001957075737) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/navigation-0000001957075737.md) | 36 | S3 | 底部手势避让与沉浸背景，系统条交给宿主 |
| D086 | [系统特性 / 通知](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-notification-0000001793074217) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-notification-0000001793074217.md) | 19 | S8 | 通知模板与跳转目标，检查敏感信息展示 |
| D087 | [系统特性 / 实况窗](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-live-view-0000001955186861) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-live-view-0000001955186861.md) | 35 | S8 | 宿主状态更新、模板、结束和回到原任务 |
| D088 | [系统特性 / 多窗口交互](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-multi-window-interaction-0000001795392917) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-multi-window-interaction-0000001795392917.md) | 9 | S4–S5 | 分屏、悬浮与自由窗口调整，逐窗保持状态 |
| D089 | [系统特性 / 闪控球和闪控窗](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/floatview-0000002624640357) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/floatview-0000002624640357.md) | 17 | S8 | 轻量跨应用操作和回到应用，由宿主控制生命周期 |
| D090 | [系统特性 / 服务卡片](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-service-widget-0000002087671904) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-features-service-widget-0000002087671904.md) | 75 | S8 | 系统卡片模板、内容约束与刷新示例 |
| D091 | [系统特性 / 画中画](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/pip-0000001927422624) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/pip-0000001927422624.md) | 12 | S8 | 播放前后台和画中画交接，恢复时间点 |
| D092 | [系统特性 / 深色模式](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/dark-mode-0000001823255497) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/dark-mode-0000001823255497.md) | 30 | S2 | 实时跟随系统亮度，检查品牌色、图像、叠层与对比度 |
| D093 | [系统特性 / 状态栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/status-bar-0000001776775568) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/status-bar-0000001776775568.md) | 5 | S3 | 沉浸背景与系统前景明暗、挖孔避让 |
| D094 | [系统特性 / 播控中心](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/broadcasting-control-0000001957017133) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/broadcasting-control-0000001957017133.md) | 13 | S8 | 系统播控与应用内播放信息和命令同步 |
| D095 | [系统特性 / 桌面快捷方式](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/shortcat-0000002550987962) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/shortcat-0000002550987962.md) | 6 | S8 | 宿主快捷方式的可发现性和深层路由恢复 |
| D096 | [系统特性 / 鸿蒙卡片](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/harmonyos-widget2-0000002731312633) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/harmonyos-widget2-0000002731312633.md) | 24 | S8 | 区分状态机、服务卡片、小艺建议和应用内卡片 |
| D097 | [系统能力](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-capabilities-0000001780261034) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-capabilities-0000001780261034.md) | 0 | S8 | 建立宿主协议与示例，区分平台操作和库内 UI |
| D098 | [系统能力 / 分享](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/share-0000001957076313) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/share-0000001957076313.md) | 10 | S8 | 使用系统分享面板，成功、取消和失败后回焦 |
| D099 | [系统能力 / 华为账号开放登录](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/id-0000001880001344) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/id-0000001880001344.md) | 50 | S8 | 官方品牌入口、登录取消与替代路径 |
| D100 | [系统能力 / 华为支付](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/huaweipay-0000002054558905) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/huaweipay-0000002054558905.md) | 4 | S8 | 使用宿主支付入口，演示状态反馈，不处理真实支付 |
| D101 | [系统能力 / 预览](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/preview-0000001957112409) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/preview-0000001957112409.md) | 4 | S8 | 文件预览开启、返回及不支持格式 |
| D102 | [系统能力 / 启动页](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-capabilities-launch-page-0000002311335748) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/system-capabilities-launch-page-0000002311335748.md) | 23 | S8 | 启动首帧与主题衔接，记录空白和有效内容时长 |
| D103 | [系统能力 / 碰一碰](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/onehop-0000002354602581) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/onehop-0000002354602581.md) | 13 | S8 | 碰一碰传递任务标识，显示确认、拒绝与失败状态 |
| D104 | [系统能力 / 靠近发现](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/i-connect-0000002354482789) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/i-connect-0000002354482789.md) | 12 | S8 | 靠近发现入口、授权和离开后的清理 |
| D105 | [系统能力 / 智感握姿](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-reachability-0000002556657823) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-reachability-0000002556657823.md) | 6 | S3 | 仅高频远端操作跟手，按压中禁止搬移 |
| D106 | [系统能力 / 平行视界](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/parallel_view-0000002588655180) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/parallel_view-0000002588655180.md) | 0 | S4 | 区分宿主平行视界与应用内分栏，避免重复分屏 |

## 元服务设计

| ID | 官方网页 | 原文 | 图 | 阶段 | 项目落点 |
| --- | --- | --- | ---: | --- | --- |
| D107 | [概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001938867005) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001938867005.md) | 0 | S8 | 明确元服务容器与普通应用差异 |
| D108 | [元服务基本要素](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001939135629) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001939135629.md) | 0 | S8 | 元服务基础信息和卡片核对表 |
| D109 | [元服务基本要素 / 基础信息](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900384976) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900384976.md) | 11 | S8 | 名称、描述、图标和入口一致 |
| D110 | [元服务基本要素 / 服务卡片](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001939144821) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001939144821.md) | 1 | S8 | 轻量卡片与目标页一致 |
| D111 | [元服务基本要素 / 状态机卡片](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/status-widgets-0000002728068241) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/status-widgets-0000002728068241.md) | 16 | S8 | 状态机卡片与持续任务变化同步 |
| D112 | [元服务体验场景](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900218352) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900218352.md) | 7 | S8 | 验证从不同入口直达任务并退出 |
| D113 | [设计原则](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900378248) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900378248.md) | 0 | S8 | 元服务四项原则映射至 7.1 系列 |
| D114 | [设计原则 / 通用友好](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900422910) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900422910.md) | 9 | S8 | 清晰引导、可理解的状态及可退出路径 |
| D115 | [设计原则 / 轻量高效](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001939183197) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001939183197.md) | 19 | S8 | 减少启动、退出及中间等待 |
| D116 | [设计原则 / 简洁高级](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900424082) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900424082.md) | 8 | S8 | 控制层级和装饰，核对标题及沉浸背景 |
| D117 | [设计原则 / 安全可靠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900584166) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001900584166.md) | 7 | S8 | 最少授权、信息保护与拒绝路径 |
| D118 | [最佳设计实践](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/best-practices-0000002004044485) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/best-practices-0000002004044485.md) | 0 | S8 | 以账号场景核查集成流程 |
| D119 | [最佳设计实践 / 账号](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/accounts-0000001967444380) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/accounts-0000001967444380.md) | 9 | S8 | 登录、授权、自动填充及取消后的状态 |

## 针对多设备设计

| ID | 官方网页 | 原文 | 图 | 阶段 | 项目落点 |
| --- | --- | --- | ---: | --- | --- |
| D120 | [手机](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/phone-0000001776694632) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/phone-0000001776694632.md) | 0 | S3 | 单手、横屏、挖孔、系统手势与明暗跟随 |
| D121 | [折叠屏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/folding-screen-0000001929865346) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/folding-screen-0000001929865346.md) | 0 | S4 | 折叠入口，按各形态查子页 |
| D122 | [折叠屏 / 设计原则](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-principles-0000001957023989) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/design-principles-0000001957023989.md) | 1 | S4 | 先保证连续，再验证增加信息、沉浸或并行任务 |
| D123 | [折叠屏 / 双折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-0000002352875141) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-0000002352875141.md) | 159 | S4 | 双折叠的内外屏、折痕、悬停、临时双窗与跨屏拖拽 |
| D124 | [折叠屏 / 三折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/trifold-0000002352915021) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/trifold-0000002352915021.md) | 19 | S4 | 三折叠的单、双、三屏与分栏重排 |
| D125 | [折叠屏 / 阔折叠](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/flip-0000002321233974) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/flip-0000002321233974.md) | 32 | S4 | 阔折叠短高条件下标题、搜索、索引和浮层 |
| D127 | [电脑](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/2in1-0000001777531700) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/2in1-0000001777531700.md) | 0 | S5 | 电脑入口，保留窗口与设备两个维度 |
| D128 | [电脑 / 设计概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/concept-0000002353669657) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/concept-0000002353669657.md) | 1 | S5 | 优先键鼠和触控板，保留触摸能力 |
| D129 | [电脑 / 窗口框架](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/window-0000002321868010) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/window-0000002321868010.md) | 21 | S5 | 窗口框架、三键、通栏、分屏准入与尺寸 |
| D130 | [电脑 / 应用设计](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/app-design-0000002353509845) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/app-design-0000002353509845.md) | 18 | S5 | 通栏、双栏、三栏、布局转换与多窗口 |
| D131 | [电脑 / 应用接入状态栏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/statusbar-0000002319710910) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/statusbar-0000002319710910.md) | 16 | S5 | 状态栏入口、图标和详情面板，宿主注册 |
| D132 | [电脑 / 折叠电脑](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-pc-0000002322600098) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-pc-0000002322600098.md) | 31 | S5 | 双屏独立响应、中轴避让、软键盘和形变连续 |
| D133 | [智能座舱](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-0000002045925712) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-0000002045925712.md) | 0 | S7 | 车载应用、系统桌面及 HiCar 分开核查 |
| D134 | [智能座舱 / 概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-overview-0000002592486432) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-overview-0000002592486432.md) | 0 | S7 | 主驾低干扰、关键功能语音和遮挡 |
| D135 | [智能座舱 / 基础体验要求](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-basic-experience-0000002592646356) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-basic-experience-0000002592646356.md) | 4 | S7 | 物理热区、文本与图标、人因、按钮位置及日夜阈值 |
| D136 | [智能座舱 / 设计基础](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-ux-basic-0000002622965869) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-ux-basic-0000002622965869.md) | 1 | S7 | 全屏和分屏导航切换，受宿主安全区约束 |
| D137 | [智能座舱 / 系统架构](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-system-architecture-0000002623086005) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-system-architecture-0000002623086005.md) | 31 | S7 | 桌面卡片、数据概览、播控和分屏，仅映射应用交接点 |
| D138 | [智能座舱 / 应用架构](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-application-architecture-0000002592486434) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-application-architecture-0000002592486434.md) | 14 | S7 | 侧栏、内容区、窄窗底栏与主驾操作优先 |
| D139 | [智能座舱 / HUAWEI HiCar](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-hicar-0000002592646358) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-hicar-0000002592646358.md) | 2 | S7 | HiCar 系统条位置、分屏比例和不分屏机型 |
| D145 | [智慧屏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/vision-0000002321377950) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/vision-0000002321377950.md) | 4 | S6 | 沉浸、智慧、无缝，三种布局与指向和走焦两套遥控路径 |

## 应用设计最佳实践

| ID | 官方网页 | 原文 | 图 | 阶段 | 项目落点 |
| --- | --- | --- | ---: | --- | --- |
| D146 | [概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/practices-overview-0000001746498066) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/practices-overview-0000001746498066.md) | 31 | S8 | 用以下 13 个行业场景检验组合效果，首页另列 36 个锚点 |
| D147 | [影音娱乐类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples1-0000001957369849) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples1-0000001957369849.md) | 32 | S4/S6 | 播放 → 悬停 → 评论 → 画中画返回，记录进度。[沉浸全屏播放](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples1-0000001957369849#section158304434416) · [画中画体验](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples1-0000001957369849#section824073104715) · [左右布局播放](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples1-0000001957369849#section1417104614234) |
| D148 | [社交通讯类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples2-0000001793536901) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples2-0000001793536901.md) | 36 | S4/S5 | 会话与会议分栏，切换时草稿和会话对象不变。[应用内分屏](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples2-0000001793536901#section14349104415221) · [会议自适应布局](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples2-0000001793536901#section915511214437) · [动态的卡片布局](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples2-0000001793536901#section891812255520) |
| D149 | [拍摄美化类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples3-0000001746498074) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples3-0000001746498074.md) | 5 | S4 | 取景、选图与编辑在悬停和旋转后保持选区。[沉浸式拍照](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples3-0000001746498074#section1151592131517) · [图片选择器](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples3-0000001746498074#section6366513185814) · [图片编辑](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples3-0000001746498074#section1745095341813) |
| D150 | [新闻阅读类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples4-0000001746657290) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples4-0000001746657290.md) | 26 | S4 | 阅读和评论并排，返回定位原段落。[新闻边看边评](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples4-0000001746657290#section116893518465) · [书架重复布局](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples4-0000001746657290#section666033925212) · [阅读搜索](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples4-0000001746657290#section163051912161318) |
| D151 | [电商购物类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples5-0000001930419478) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples5-0000001930419478.md) | 27 | S4 | 两商品比价与规格面板并行，互不覆盖选择。[商品搜索](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples5-0000001930419478#section6477647113018) · [分屏购物比价](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples5-0000001930419478#section89251526102513) · [直播边看边买](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples5-0000001930419478#section1137931562711) |
| D152 | [金融理财类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples6-0000001793536905) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples6-0000001793536905.md) | 18 | S4 | 同一组模拟数据在列表、瀑布和分栏之间切换。[首页自适应布局](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples6-0000001793536905#section86939299344) · [瀑布流分栏布局](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples6-0000001793536905#section8630131343811) · [卡片的灵活布局](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/responsive-design-examples6-0000001793536905#section677410566431) |
| D153 | [便捷生活类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/convenient-life-0000001957252465) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/convenient-life-0000001957252465.md) | 40 | S3 | 店铺规格面板、图文笔记和撤销反馈。[美食页面店铺页](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/convenient-life-0000001957252465#section7378182813619) · [美食页面选规格](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/convenient-life-0000001957252465#section19933833434) · [图文笔记](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/convenient-life-0000001957252465#section6857103020714) |
| D154 | [旅游住宿类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/tourist-accommodation-0000001957241545) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/tourist-accommodation-0000001957241545.md) | 13 | S3 | 日期范围、订单与榜单，输入法不挡确认。[时间选择](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/tourist-accommodation-0000001957241545#section4842124215446) · [查看订单](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/tourist-accommodation-0000001957241545#section423618544452) · [酒店排行榜](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/tourist-accommodation-0000001957241545#section67112564710) |
| D155 | [出行导航类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/travel-and-navigation-0000001957391017) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/travel-and-navigation-0000001957391017.md) | 26 | S4 | 地图上调节多档面板，路线与已选车型保留。[面板多档位调节](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/travel-and-navigation-0000001957391017#section447415551955) · [路线导航](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/travel-and-navigation-0000001957391017#section459118815126) · [选择车型](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/travel-and-navigation-0000001957391017#section85389241126) |
| D156 | [移动支付类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/mobile-payment-0000001957421613) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/mobile-payment-0000001957421613.md) | 10 | S3 | 模拟账单和收款码，检查隐私与扫码尺寸。[收付款](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/mobile-payment-0000001957421613#section260715566280) · [余额页](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/mobile-payment-0000001957421613#section15599184519293) · [账单页](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/mobile-payment-0000001957421613#section20706439302) |
| D157 | [游戏类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/games-0000001930189974) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/games-0000001930189974.md) | 34 | S3 | 避让挖孔和系统手势，临时任务结束恢复主视图。[游戏战绩浅层化](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/games-0000001930189974#section34674133487) · [任务并行](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/games-0000001930189974#section2060204134912) · [挖孔避让](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/games-0000001930189974#section208411495493) |
| D158 | [汽车类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/cars-0000001930233436) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/cars-0000001930233436.md) | 13 | S4 | 看车、评分与询价面板，属于消费类应用，另验座舱。[全屏 3D 看车](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/cars-0000001930233436#section149931025135418) · [汽车评分](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/cars-0000001930233436#section1257843095519) · [视频购车](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/cars-0000001930233436#section191891117175618) |
| D159 | [办公类](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/office-0000002315825496) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/office-0000002315825496.md) | 13 | S5 | 文档多开、分栏与键盘切换，独立保存焦点 |

## 应用 UX 体验标准

每条标准的等级、设备与动作见[验收清单](UX.md)。

| ID | 官方网页 | 原文 | 图 | 阶段 | 项目落点 |
| --- | --- | --- | ---: | --- | --- |
| D160 | [概述](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001760867048) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-overview-0000001760867048.md) | 0 | S0 | 统一 vp、fp、系统手势、热区和文字方向术语 |
| D161 | [通用应用 UX 体验标准](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-general-0000001760708152) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-general-0000001760708152.md) | 19 | S2/S3 | 通用标准 39 条，其他设备按适用行复验 |
| D162 | [大屏应用 UX 体验标准](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-large-screen-0000001807707561) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-large-screen-0000001807707561.md) | 35 | S4–S6 | 大屏标准 39 条，按适用设备过滤 |
| D163 | [折叠屏应用 UX 体验标准](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-foldable-screen-0000001807866557) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-foldable-screen-0000001807866557.md) | 7 | S4 | 开合、悬停与阔折叠共 8 条 |
| D164 | [电脑应用 UX 体验标准](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-2in1-0000001777895636) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-2in1-0000001777895636.md) | 0 | S5 | 窗口和折叠电脑共 5 条 |
| D165 | [智慧屏应用 UX 体验标准](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-vision-0000002360813381) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-vision-0000002360813381.md) | 3 | S6 | 安全边距、沉浸、创新与悬停共 4 条 |
| D166 | [元服务 UX 体验标准](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-standard-overview-0000002019655177) | [MD](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-standard-overview-0000002019655177.md) | 47 | S8 | 另列元服务特征 9 条，复用条目不重复计数 |
