[![harmony_ui 组件画廊](https://api.atomgit.com/api/v5/repos/oh-flutter/harmony_ui/raw/assets/brand/cover.jpg?ref=main)](https://harmonyui.shaohushuo.com/)

# harmony_ui · OpenHarmony 接入指南

[首页](README.md) · [English](README.OpenHarmony.md) · [在线体验](https://harmonyui.shaohushuo.com/lab.html) · [pub.dev](https://pub.dev/packages/harmony_ui) · [API 索引](doc/ai/API-INDEX.md)

## 简介

用 Flutter 实现 HarmonyOS 设计语言，库覆盖 6 类 41 个控件。组件采用纯 Dart / Flutter 实现，运行时只直接依赖 Flutter SDK。示例工程另用 `qr` 实现[二维码](example/lib/example_qr_code.dart)，合计展示 42 项。光感效果由 Flutter 绘制，具体形态和限制见[控件矩阵](doc/CONTROL-MATRIX.md)。

在[折叠屏体验馆](https://harmonyui.shaohushuo.com/lab.html?device=fold)切换内外屏，观察同一组控件如何重新布局。在[场景演示](doc/visual/SCENES.md)中浏览路线、选照片或预订船票。下图是同一页阅读设置在浅色、深色、墨水屏和深色墨水屏下的表现。

![四种外观对照](https://api.atomgit.com/api/v5/repos/oh-flutter/harmony_ui/raw/assets/brand/themes.jpg?ref=main)

- 仓库（AtomGit）：[oh-flutter/harmony_ui](https://atomgit.com/oh-flutter/harmony_ui)
- 仓库（GitHub）：[shaohushuo/harmony_ui](https://github.com/shaohushuo/harmony_ui)
- 配套图标包：[harmony_icons](https://pub.dev/packages/harmony_icons)（HarmonyOS Symbol 字体图标，已发布 pub.dev）。原 `ohos_icons` 已改名为 `harmony_icons`，旧包在 pub.dev 上标记为 discontinued，类名不变（仍是 `OhosIcons`）
- 更新日志：[CHANGELOG.OpenHarmony.md](doc/CHANGELOG.OpenHarmony.md)

## 下载安装

两种方式任选其一。

**方式一：添加 pub 上的包**

```yaml
dependencies:
  harmony_ui: ^0.6.3
  harmony_icons: ^0.1.0   # 可选，配套 HarmonyOS Symbol 字体图标
```

**方式二：通过 Git 引用本仓库**

```yaml
dependencies:
  flutter:
    sdk: flutter
  harmony_ui:
    git:
      url: https://atomgit.com/oh-flutter/harmony_ui.git
      ref: main
  harmony_icons: ^0.1.0   # 可选，配套 HarmonyOS Symbol 字体图标
```

拉取依赖：

```bash
flutter pub get
```

## 约束与限制

### 兼容性

库需要 Dart ^3.9.2。示例工程依赖 `hm_symbol`，需要 Dart ^3.10.7。请在 `example/` 下使用[该目录的 Flutter 版本](example/.fvmrc)（`ohos/oh-3.47.5-release`）。构建 HAP 需要鸿蒙 Flutter 分支、DevEco Studio 和对应 SDK，详见[环境准备](example/README.md)。

### 权限要求

无。本库为纯 UI 组件库，不涉及任何系统权限。

## 使用示例

```dart
import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

void main() {
  final theme = OhosThemeController();
  runApp(
    OhosThemeSwitcher(
      controller: theme,
      builder: (context, materialTheme) => MaterialApp(
        theme: materialTheme,
        home: OhosScaffold(
          body: Center(
            child: OhosButton(
              onPressed: theme.toggle,
              child: const Text('切换彩屏 / 墨水屏'),
            ),
          ),
        ),
      ),
    ),
  );
}
```

```bash
# 结果输出：构建 HAP 并安装到 OpenHarmony 模拟器
cd example
fvm flutter pub get
env -u NODE_OPTIONS fvm flutter build hap --debug --no-codesign
hdc install -r build/ohos/hap/entry-default-unsigned.hap
hdc shell aa start -a EntryAbility -b com.example.ohos_ui_example
```

## 使用说明

1. 将 `OhosThemeSwitcher` 放在 `MaterialApp` 外层，切换主题时保留页面栈。
2. 根据[组件对照](doc/GUIDE.md#组件对照)逐项接入，核对参数和默认值。
3. 打开[官方案例](doc/visual/OFFICIAL.md)，查看光感标题栏、搜索框收起和分类吸顶的实现。

## 接口说明

### 组件

库控件清单（官方 42 项中的 41 项）

| 分类 | 控件 | 实现 |
| --- | --- | --- |
| 导航 | 标题栏 | `OhosAppBar`（光感/动态模糊/状态栏分段着色） |
| 导航 | 子页签 | `OhosTabBar`（下划线/胶囊、分割线跟手） |
| 导航 | 底部页签 | `OhosNavigationBar`（平铺/悬浮、光池、角标） |
| 导航 | 导航点 / 轮播 | `OhosPageIndicator` / `OhosSwiper` |
| 展示 | 文本 / 子标题 | `OhosText`（13 级字阶）/ `OhosSubheader` |
| 展示 | 图片 | `OhosImage`（选中描边/占位图） |
| 展示 | 分隔器 / 进度条 | `OhosDivider` / `OhosProgressIndicator` |
| 展示 | 新事件标记 / 索引条 | `OhosBadge` / `OhosAlphabetIndexer`（等高槽位 / 受控高亮 / 拖动放大镜） |
| 展示 | 滚动条 / 即时反馈 | `OhosScrollbar` / `showOhosToast` |
| 展示 | 气泡提示 / 数据面板 | `showOhosPopup` / `OhosDataPanel` |
| 展示 | 空白 / 文本时钟 | `OhosBlank` / `OhosTextClock` |
| 操作 | 按钮 | `OhosButton`（5 样式 × 3 形状 + 加载态） |
| 操作 | 下拉按钮 / 状态按钮 | `OhosSelect` / `OhosToggleButton` |
| 操作 | 操作块 / 工具栏 | `OhosChip` / `OhosToolbar` |
| 操作 | 核心操作栏 / 菜单 | `OhosActionBar` / `showOhosMenu` |
| 输入 | 文本输入 / 搜索框 | `OhosTextField` / `OhosSearchBar` |
| 输入 | 数字加减 / 图案锁 | `OhosCounter` / `OhosPatternLock` |
| 选择 | 勾选 / 单选 / 开关 | `OhosCheckbox` / `OhosRadio` / `OhosSwitch` |
| 选择 | 评分条 / 滑动条 | `OhosRatingBar` / `OhosSlider` |
| 选择 | 选择器 / 颜色选择器 | `showOhosPicker` / `OhosColorPicker` |
| 选择 | 分段按钮 | `OhosSegmentedButton` |
| 容器 | 列表 / 列表项 | `OhosList` / `OhosListTile` |
| 容器 | 卡片 | `OhosCard` |
| 容器 | 弹出框 | `OhosAlertDialog` / `showOhosDialog` |
| 容器 | 气泡提示 / 半模态面板 | `showOhosPopup` / `showOhosBottomSheet` |

### 属性（主题）

```dart
final OhosThemeData theme = OhosTheme.of(context);
theme.highlightColor;        // 品牌色 #0A59F7
theme.backgroundColor;       // 页面背景
theme.cardColor;             // 卡片背景
theme.multiColors;           // 11 色多彩色板
theme.typography.bodyLarge;  // 文字样式
```

### API（UI Design Kit 增强）

| 能力 | 组件 / API |
| --- | --- |
| 点光源 | `OhosLightSource` + `OhosIlluminated` |
| 按压阴影 | `OhosPressShadow` |
| 侧边栏/侧边菜单 | `OhosSideBar` + `OhosSideMenu` |
| 横滑列表项 | `OhosListItem` |
| 常驻通知 | `showOhosSnackBar(resident: true)` |
| 子页签分割线 | `OhosTabBar(divider:)` |
| 动态模糊标题栏 | `OhosAppBar(scrollEffect:)` |
| 可展开操作栏 | `OhosActionBar(isExpand: true)` |
| 分层图标 / 多窗入口 | `OhosLayeredIcon` / `OhosMultiWindowEntry` |
| 沉浸光感材质 | `OhosLightMaterial`（五档 + `OhosLightEffectTuning` 调参） |
| 响应式布局 | `OhosResponsiveBuilder` / `OhosGrid` / `OhosGridItem` |
| 转场动效 | `OhosGeometry`（spring/easeOut/sharedElement） |
| 放大镜 | `OhosMagnifier` + `OhosMagnifierController`（落点 `OhosMagnifierPosition.resolve`） |

## 版本迁移

从 0.5.x 升级前请检查[迁移表](doc/MIGRATION-0.6.md)的 12 项变更。默认选中首个操作块、圆形勾选框、下拉菜单隐藏选中勾这三项不会触发编译错误。参见[完整更新记录](CHANGELOG.md)。

## 常见问题

- **构建时报 `npm not found`？** 需要把 DevEco Studio 内置工具（node/ohpm/hvigor）加入 PATH，仓库自带 `env.sh` 可直接 `source`。
- **`flutter build hap` 签名报错？** 使用 `--no-codesign` 构建后再 `hdc install`，模拟器免签名运行。
- **能在标准 Flutter（非鸿蒙分叉）上跑吗？** 能，鸿蒙折叠屏信号由随库提供的鸿蒙插件补充。在 OpenHarmony 上构建时请使用鸿蒙 Flutter 分支。

## 目录结构

```
harmony_ui/
├── lib/
│   ├── harmony_ui.dart          # 统一导出
│   └── src/
│       ├── theme/               # 设计令牌：OhosColors / OhosThemeData / OhosGeometry
│       └── widgets/             # 50+ 组件：按钮/列表/导航/选择/弹层/光感/Kit
├── example/                     # gallery 画廊应用
│   └── ohos/                    # flutter create --platforms ohos 生成的平台工程
├── test/                        # 组件测试
├── doc/screenshots/             # 组件截图与复拍方法
├── env.sh                       # DevEco 工具链环境变量
├── README.OpenHarmony.md        # 英文文档
├── README.OpenHarmony_CN.md     # 中文文档（本文件）
└── doc/CHANGELOG.OpenHarmony.md # OpenHarmony 更新日志
```

## 贡献代码

欢迎提交 Issue 与 Pull Request：

- AtomGit 仓库 Issue：[oh-flutter/harmony_ui/issues](https://atomgit.com/oh-flutter/harmony_ui/issues)
- AtomGit 仓库 Pull Request：[oh-flutter/harmony_ui/pulls](https://atomgit.com/oh-flutter/harmony_ui/pulls)
- GitHub 仓库：[shaohushuo/harmony_ui](https://github.com/shaohushuo/harmony_ui)

参与 OpenHarmony 生态建设，可加入开源鸿蒙跨平台社区：<https://openharmonycrossplatform.csdn.net>

## 开源协议

[MIT](./LICENSE)

## 鸿蒙兼容性

示例应用最低兼容版本为 **API 26**，依据是 [example/ohos/build-profile.json5](example/ohos/build-profile.json5) 中的 `compatibleSdkVersion`。
