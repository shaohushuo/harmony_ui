[![harmony_ui · HarmonyOS design for Flutter，岛屿散步与岸边唱片示例](https://api.atomgit.com/api/v5/repos/oh-flutter/harmony_ui/raw/assets/brand/cover.jpg?ref=main)](https://harmonyui.shaohushuo.com/)

[产品首页](https://harmonyui.shaohushuo.com/) · **[在线体验](https://harmonyui.shaohushuo.com/lab.html)** · [指南](doc/GUIDE.md) · [API](doc/ai/API-INDEX.md) · [pub.dev](https://pub.dev/packages/harmony_ui) · [English](README.OpenHarmony.md)

# harmony_ui

用 Flutter 构建鸿蒙风格的界面。从手机上的悬浮页签到电子纸上的阅读设置，同一套组件适应不同的窗口和屏幕。

组件使用纯 Dart / Flutter 实现，运行时只直接依赖 Flutter SDK。库覆盖 HarmonyOS「控件概览」6 类中的 **41 个控件**。[示例画廊](https://harmonyui.shaohushuo.com/lab.html?browse=demos)另用 `qr` 实现[二维码](example/lib/example_qr_code.dart)，共展示 42 项和 8 个应用场景。

## 场景体验

在[多设备体验馆](https://harmonyui.shaohushuo.com/lab.html)切换[手机](https://harmonyui.shaohushuo.com/lab.html?device=phone)、[折叠屏](https://harmonyui.shaohushuo.com/lab.html?device=fold&model=xt&posture=open)、[平板](https://harmonyui.shaohushuo.com/lab.html?device=tablet)、[鸿蒙电脑](https://harmonyui.shaohushuo.com/lab.html?device=pc)、[智慧屏](https://harmonyui.shaohushuo.com/lab.html?device=tv)或[车机](https://harmonyui.shaohushuo.com/lab.html?device=car)视口。在「鸿蒙电脑」下选择[折叠电脑](https://harmonyui.shaohushuo.com/lab.html?device=foldpc)，用下屏切换场景，在上屏操作组件，同步查看代码与参数。

打开[组件画廊](https://harmonyui.shaohushuo.com/demo/)的「场景演示」，在[岛屿散步](example/lib/scenes/discover_scene.dart)里收藏一座灯塔，在[沿岸相册](example/lib/scenes/album_scene.dart)里恢复刚移除的照片，或在[海湾船票](example/lib/scenes/booking_scene.dart)里选择出发日期。

在「阅读显示」里点右上角切换主题，长按可选深色墨水屏。留意下图中卡片的边界和开关的选中态。

[![阅读显示从左至右依次为浅色、深色、墨水屏、深色墨水屏](https://api.atomgit.com/api/v5/repos/oh-flutter/harmony_ui/raw/assets/brand/themes.jpg?ref=main)](https://atomgit.com/oh-flutter/harmony_ui/blob/main/doc/screenshots/README.md)

[布局与动效](https://harmonyui.shaohushuo.com/lab.html?item=gallery-layout) · [UI Design Kit](https://harmonyui.shaohushuo.com/lab.html?item=gallery-kit) · [图标库](https://harmonyui.shaohushuo.com/lab.html?item=gallery-icons) · [全部场景](doc/visual/SCENES.md) · [主题截图](doc/screenshots/README.md) · [案例 · bige-editor](doc/GUIDE.md#应用案例)

## 设计理念

[体验沉浸光感](https://harmonyui.shaohushuo.com/#light)，在日落海崖上移动光源，比较五档材质如何改变背景的清晰度。

- **让状态看得清。** 彩屏用色彩和光影区分层次。墨水屏用实线、留白和形状表达同样的状态，关掉模糊和波纹。
- **让反馈跟着手指。** 在「官方案例」里滑动探索页，搜索框随滚动收起。按住分类按钮，观察高光如何跟随触点。[查看交互对照](doc/visual/OFFICIAL.md)
- **让内容适应窗口。** 在「手机与电脑」预览中，窄窗先显示资料列表，宽窗能把分类、列表和详情并排展开。[查看布局说明](doc/GUIDE.md#手机与电脑)

[![项目资料在手机单栏与电脑三栏下的布局](https://api.atomgit.com/api/v5/repos/oh-flutter/harmony_ui/raw/assets/brand/workspace.jpg?ref=main)](https://atomgit.com/oh-flutter/harmony_ui/blob/main/example/README.md#手机与电脑)

## 快速开始

在 Flutter 项目中添加依赖，库要求 Dart 3.9.2 或更高的 3.x 版本。

```sh
flutter pub add harmony_ui
```

把下面的代码放入 `lib/main.dart`，点按钮即可在彩屏和墨水屏之间切换。将主题放在 `MaterialApp` 外层，新页面和弹窗也能跟随切换。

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

从 0.5.x 升级？[迁移指南](doc/MIGRATION-0.6.md)列出 12 处变更。其中 3 处不会触发编译错误，请检查操作块的默认选中项、勾选框形状和下拉菜单的选中标记。

## 深入了解

| 想做什么 | 从这里开始 |
| --- | --- |
| 查控件、参数和默认值 | [使用示例](doc/GUIDE.md#使用示例) · [API 索引](doc/ai/API-INDEX.md) · [配套图标](https://pub.dev/packages/harmony_icons) |
| 核对设计规格和已知差异 | [控件形态矩阵](doc/CONTROL-MATRIX.md) · [视觉评审](doc/visual/README.md) |
| 本地运行或部署画廊 | [示例工程](example/README.md) · [OpenHarmony 中文指南](README.OpenHarmony_CN.md) · [Web 部署](doc/DEMO-DEPLOYMENT.md) |
| 查看版本和参与贡献 | [更新日志](CHANGELOG.md) · [GitHub](https://github.com/shaohushuo/harmony_ui) · [AtomGit](https://atomgit.com/oh-flutter/harmony_ui) |

欢迎在 [GitHub Issues](https://github.com/shaohushuo/harmony_ui/issues) 或 [AtomGit Issues](https://atomgit.com/oh-flutter/harmony_ui/issues) 分享作品或反馈问题。遇到显示差异时，请附上窗口尺寸、主题和截图。

[MIT 许可](LICENSE)　·　[品牌资源](assets/brand/README.md)
