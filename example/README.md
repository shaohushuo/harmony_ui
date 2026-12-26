# harmony_ui 组件画廊示例

展示 `harmony_ui` 全部组件的画廊应用，可在 HarmonyOS 模拟器 / 真机、桌面和 Web 上运行。

[在线体验](https://harmonyui.shaohushuo.com/lab.html) · [组件库首页](../README.md) · [使用指南](../doc/GUIDE.md) · [截图与复拍](../doc/screenshots/README.md)

![harmony_ui 八个可交互场景](../doc/visual/scenes-preview.jpg)

## 多设备体验馆

[打开体验馆](https://harmonyui.shaohushuo.com/lab.html)后，点「场景与组件」查找示例。在左侧画面中操作开关、滑动条等控件，右侧切换到对应的代码与参数。用「单独体验」查看该组件的独立示例。小屏时文档位于设备下方。

### 示例画廊

打开[示例画廊](https://harmonyui.shaohushuo.com/lab.html?browse=demos)，或在设备内的「选择演示」菜单点「示例画廊」。搜索「点光源」「安全区」或 `OhosSideBar` 可以找到对应页面。右侧下拉菜单可切换本页用到的组件，查看实际调用、参数和源码。

| 分组 | 可直接打开的页面 |
| --- | --- |
| 沉浸光感 | [探索](https://harmonyui.shaohushuo.com/lab.html?item=gallery-explore)、[游戏](https://harmonyui.shaohushuo.com/lab.html?item=gallery-game) |
| 专题演示 | [布局与动效](https://harmonyui.shaohushuo.com/lab.html?item=gallery-layout)、[UI Design Kit](https://harmonyui.shaohushuo.com/lab.html?item=gallery-kit)、[标题栏展示](https://harmonyui.shaohushuo.com/lab.html?item=gallery-app-bar-title)、[安全区对照](https://harmonyui.shaohushuo.com/lab.html?item=gallery-safe-area)、[图标库](https://harmonyui.shaohushuo.com/lab.html?item=gallery-icons) |
| 分类演示 | [导航](https://harmonyui.shaohushuo.com/lab.html?item=gallery-navigation)、[展示](https://harmonyui.shaohushuo.com/lab.html?item=gallery-display)、[操作](https://harmonyui.shaohushuo.com/lab.html?item=gallery-action)、[输入](https://harmonyui.shaohushuo.com/lab.html?item=gallery-input)、[选择](https://harmonyui.shaohushuo.com/lab.html?item=gallery-selection)、[容器](https://harmonyui.shaohushuo.com/lab.html?item=gallery-container) |
| 经典示例 | [经典组件](https://harmonyui.shaohushuo.com/lab.html?item=gallery-classic-widgets)、[经典表单](https://harmonyui.shaohushuo.com/lab.html?item=gallery-classic-form)、[经典反馈](https://harmonyui.shaohushuo.com/lab.html?item=gallery-classic-feedback)、[关于与色板](https://harmonyui.shaohushuo.com/lab.html?item=gallery-classic-about) |

经典示例沿用早期画廊的四个主题，按当前 API 重写。试试拖动进度滑块、输入邮箱查看校验提示，或在「关于与色板」里切换主题对比颜色值。

![体验馆内的 UI Design Kit 和点光源调用](../doc/screenshots/gallery-kit-web.jpg)

## 场景演示

首页的「场景演示」独立于原有组件分类页。8 个页面把 42 个控件放进路线、设置、通讯录、相册、播放、手记、船票和存储管理中。选择、搜索、滑动、展开和撤销均可操作，演示数据随页面重新进入而重置。

[场景预览、操作路径和官方配图对应表](../doc/visual/SCENES.md) · [42 项场景改前和改后对照](../doc/visual/scene-review.html)

## 官方案例

从「官方案例」可按图号打开 42 项控件示例，或进入「探索」「游戏」观察滚动收起、分类吸顶和光感反馈。[查看交互与模拟器实拍](../doc/visual/OFFICIAL.md)

## 手机与电脑

打开「手机与电脑」，点右上角切换设备类型，再拖动窗口边缘改变宽度。试着选中文件、重命名、缩窄窗口，看看列表与详情如何切换。这个开发示例使用内存数据，预览图来自开发分支。

![手机的资料列表和电脑的分类、列表、详情三栏](../assets/brand/workspace.jpg)

## 控件画廊

| 首页 | 导航 | 布局与动效 | 输入 |
| --- | --- | --- | --- |
| ![首页](../doc/screenshots/gallery_home.png) | ![导航](../doc/screenshots/gallery_navigation.png) | ![栅格与断点](../doc/screenshots/gallery_layout_grid.png) | ![输入](../doc/screenshots/gallery_input.png) |

## 运行（HarmonyOS）

以下命令在 `example/` 目录下执行。

需要鸿蒙社区 Flutter 分叉（CPF-Flutter `oh-3.47.5-release`，推荐用 fvm 管理），
以及 DevEco Studio 的 node / ohpm / hvigor 工具链。

> `example` 依赖 `hm_symbol`，它要求 Dart 3.10.7（Flutter 3.47+），所以示例目录有一份
> 独立的 `.fvmrc`；`harmony_ui` 库本体仍保持 Flutter 3.35.7 兼容。

```bash
export DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk
export JAVA_HOME=/Applications/DevEco-Studio.app/Contents/jbr/Contents/Home
export PATH=/Applications/DevEco-Studio.app/Contents/tools/node/bin:/Applications/DevEco-Studio.app/Contents/tools/ohpm/bin:/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin:$PATH

fvm flutter pub get
env -u NODE_OPTIONS fvm flutter build hap --debug --no-codesign
hdc install -r build/ohos/hap/entry-default-unsigned.hap
hdc shell aa start -a EntryAbility -b com.example.ohos_ui_example
```

## 运行（桌面 / 其他平台）

```bash
fvm flutter run -d macos   # 或 -d chrome 等
```

构建可部署的 Web 版本：

```bash
fvm flutter build web --release --no-tree-shake-icons --base-href /harmony_ui/
```

`--no-tree-shake-icons` 是因为 `harmony_icons` 中存在非 const 的 `IconData`
getter；缺少该参数时 Flutter Web release 构建会失败。发布流程与本地验收见
[`doc/DEMO-DEPLOYMENT.md`](../doc/DEMO-DEPLOYMENT.md)。

> 示例同时依赖 `harmony_icons` 与 `hm_symbol`：前者提供 534 个带中文名、分类和版本元数据的官方推荐图标，后者提供 3,844 个全量 HarmonyOS Symbol 字形。图标库页用「官方 / 全量」两个 tab 分别浏览。原 `ohos_icons` 已改名为 `harmony_icons`。
