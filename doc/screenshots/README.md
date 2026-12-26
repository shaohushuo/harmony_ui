# 画廊截图

[返回首页](../../README.md) · [在线体验](https://harmonyui.shaohushuo.com/lab.html) · [八个场景](../visual/SCENES.md) · [交互截图索引](../GUIDE.md#截图)

这里展示 Flutter Widget 测试渲染的页面。手机视口为 390 × 844 逻辑像素，按两倍分辨率采集。截图使用 Hiragino Sans GB，设备字体、系统栏和电子纸实际刷新效果会有差异。此前的模拟器弹层、滚动和手势截图保留在使用指南内。

## 一页四种外观

![从左至右为浅色、深色、墨水屏、深色墨水屏](../../assets/brand/themes.jpg)

点画廊右上角的主题按钮可循环切换浅色、深色和墨水屏。长按可选深色墨水屏或跟随系统。对照下方的勾选框、开关和输入框，观察墨屏如何用轮廓标出边界。

| 页面 | 浅色 | 深色 | 墨水屏 |
| --- | --- | --- | --- |
| 首页 | ![浅色首页](gallery_home.png) | ![深色首页](dark_01_home.png) | ![墨屏首页](ink_01_home.png) |
| 操作 | ![浅色操作](gallery_action.png) | ![深色操作](dark_02_action.png) | ![墨屏操作](ink_02_action.png) |
| 选择 | ![浅色选择](gallery_selection.png) | ![深色选择](dark_03_selection.png) | ![墨屏选择](ink_03_selection.png) |
| 输入 | ![浅色输入](gallery_input.png) | ![深色输入](dark_04_input.png) | ![墨屏输入](ink_07_input.png) |
| 容器 | ![浅色容器](gallery_container.png) | ![深色容器](dark_05_container.png) | ![墨屏容器](ink_08_container.png) |

| 导航 | 展示 | 布局与动效 | 深色墨水屏首页 |
| --- | --- | --- | --- |
| ![标题栏](gallery_navigation.png) | ![文字层级](gallery_display.png) | ![栅格](gallery_layout_grid.png) | ![深色墨水屏](dark_07_ink_dark.png) |

## 手机与电脑

同一份资料在手机和电脑两种预览模式下分别使用 390 × 844 和 1200 × 764 的逻辑尺寸。右侧的分类、文件列表与详情同时可见。这里的设备类型由示例页切换，截图来自 Flutter 测试环境。

![手机单栏与电脑三栏](../../assets/brand/workspace.jpg)

## 沉浸光感

在「官方案例」中打开「探索」或「游戏」。上滑后，左侧搜索框收起，右侧分类栏移入标题区。[查看模拟器上的滚动前后对照](../visual/OFFICIAL.md)

![探索和游戏的初始界面](immersive.jpg)

封面照片为 Dini Rosyadah Tridya 的 [Wonderfull Nusa Penida](../../example/assets/official/NOTICE.md)，按页面横幅裁切展示，照片沿用 [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) 许可。

## 复拍与导出

在仓库根目录执行。将 `FLUTTER_ROOT` 指向 [example 所用的 SDK](../../example/.fvmrc)，并按本机环境修改中文字体和 Chromium 可执行文件路径。采集阶段仅写入 `example/build/readme`。

```sh
export FLUTTER_ROOT="$HOME/fvm/versions/ohos/oh-3.47.5-release"
export PATH="$FLUTTER_ROOT/bin:$PATH"
(
  cd example &&
  flutter pub get &&
  env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
    flutter test --no-pub tool/readme_screenshots.dart \
    --dart-define="OUTPUT=$PWD/build/readme" \
    --dart-define="FONT=/System/Library/Fonts/Hiragino Sans GB.ttc" \
    --dart-define="ICONS=$FLUTTER_ROOT/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf"
)
```

检查 PNG 后再执行导出。以下命令使用临时目录安装 Node.js 依赖，更新本页画廊截图、光感拼图、八场景预览、首页图片和 Web 图标。不会覆盖历史交互截图或视觉评审的前后基线。

```sh
deps="$(mktemp -d)"
npm install --prefix "$deps" playwright-core@1.66.1
export CHROMIUM="/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"
NODE_PATH="$deps/node_modules" node tool/render_readme.cjs
```
