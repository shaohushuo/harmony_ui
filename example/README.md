# harmony_ui 组件画廊示例

展示 `harmony_ui` 全部组件的画廊应用，可在 HarmonyOS 模拟器 / 真机、桌面和 Web 上运行。

[在线体验](https://harmonyui.shaohushuo.com/lab.html) · [组件库首页](../README.md) · [使用指南](../doc/GUIDE.md) · [截图与复拍](../doc/screenshots/README.md)

![harmony_ui 八个可交互场景](../doc/visual/scenes-preview.jpg)

## 多设备体验馆

[打开体验馆](https://harmonyui.shaohushuo.com/lab.html)后默认进入[体验桌面](lib/desktop/desktop_page.dart)。返回桌面后可以从最近任务继续编辑，关闭任务才会释放页面。

| 设备 | 桌面操作 |
| --- | --- |
| [手机](https://harmonyui.shaohushuo.com/lab.html?device=phone)与[折叠屏](https://harmonyui.shaohushuo.com/lab.html?device=fold) | 四列图标，向左滑到八个场景。下拉或点蓝色地球搜索，点翻页指示旁的网格打开全部功能，点月亮切换外观。 |
| [平板](https://harmonyui.shaohushuo.com/lab.html?device=tablet) | 点击常用场景、日历和相册卡片进入示例。双段 Dock 提供固定应用与最近任务，竖屏自动换行。 |
| [智慧屏](https://harmonyui.shaohushuo.com/lab.html?device=tv) | 用方向键移动焦点，确认键进入海岸放映室、最近使用的应用或应用网格。 |
| [鸿蒙电脑](https://harmonyui.shaohushuo.com/lab.html?device=pc)与[折叠电脑](https://harmonyui.shaohushuo.com/lab.html?device=foldpc) | 只保留设备底部 Dock。右上角桌面菜单提供全部功能、全局搜索、应用文件夹、最近任务和切换外观。窗口可以拖动、最小化和还原。 |
| [车机](https://harmonyui.shaohushuo.com/lab.html?device=car) | 行驶时仅可打开智能座舱，可调模拟温度与电台。点顶部切换至驻车后，下拉状态栏进入控制中心，长按空白处或底部工具栏编辑，点时钟进入屏保。 |

从「场景演示」的分段栏可直接打开「动效与转场」或「完整画廊」。点「动效目录」可定位手势、转场、控件反馈、列表和帧耗时等演示，详见[动效与转场](../doc/harmony-design/MOTION.md)。

在体验馆点「全部功能」或按 Ctrl / ⌘ + K 可按名称和 API 查找示例。在左侧画面中操作开关、滑动条等控件，右侧切换到对应的代码与参数。用「单独体验」查看该组件的独立示例。小屏时文档位于设备下方。

### 示例画廊

打开[示例画廊](https://harmonyui.shaohushuo.com/lab.html?browse=demos)，或在设备内的「选择演示」菜单点「示例画廊」。搜索「点光源」「安全区」或 `OhosSideBar` 可以找到对应页面。右侧下拉菜单可切换本页用到的组件，查看实际调用、参数和源码。

| 分组 | 可直接打开的页面 |
| --- | --- |
| 体验入口 | [桌面](https://harmonyui.shaohushuo.com/lab.html?item=gallery-desktop)、[场景演示](https://harmonyui.shaohushuo.com/lab.html?item=gallery-scenes)、[沉浸光感](https://harmonyui.shaohushuo.com/lab.html?item=gallery-light)、[主题中心](https://harmonyui.shaohushuo.com/lab.html?item=gallery-themes)、[体验设置](https://harmonyui.shaohushuo.com/lab.html?item=gallery-settings) |
| 互动演示 | [动效与转场](https://harmonyui.shaohushuo.com/lab.html?item=gallery-motion)、[完整画廊](https://harmonyui.shaohushuo.com/lab.html?item=gallery-home) |
| 沉浸光感 | [探索](https://harmonyui.shaohushuo.com/lab.html?item=gallery-explore)、[游戏](https://harmonyui.shaohushuo.com/lab.html?item=gallery-game) |
| 专题演示 | [布局与动效](https://harmonyui.shaohushuo.com/lab.html?item=gallery-layout)、[UI Design Kit](https://harmonyui.shaohushuo.com/lab.html?item=gallery-kit)、[标题栏展示](https://harmonyui.shaohushuo.com/lab.html?item=gallery-app-bar-title)、[安全区对照](https://harmonyui.shaohushuo.com/lab.html?item=gallery-safe-area)、[图标库](https://harmonyui.shaohushuo.com/lab.html?item=gallery-icons) |
| 分类演示 | [导航](https://harmonyui.shaohushuo.com/lab.html?item=gallery-navigation)、[展示](https://harmonyui.shaohushuo.com/lab.html?item=gallery-display)、[操作](https://harmonyui.shaohushuo.com/lab.html?item=gallery-action)、[输入](https://harmonyui.shaohushuo.com/lab.html?item=gallery-input)、[选择](https://harmonyui.shaohushuo.com/lab.html?item=gallery-selection)、[容器](https://harmonyui.shaohushuo.com/lab.html?item=gallery-container) |
| 经典示例 | [经典组件](https://harmonyui.shaohushuo.com/lab.html?item=gallery-classic-widgets)、[经典表单](https://harmonyui.shaohushuo.com/lab.html?item=gallery-classic-form)、[经典反馈](https://harmonyui.shaohushuo.com/lab.html?item=gallery-classic-feedback)、[关于与色板](https://harmonyui.shaohushuo.com/lab.html?item=gallery-classic-about) |

经典示例沿用早期画廊的四个主题，按当前 API 重写。试试拖动进度滑块、输入邮箱查看校验提示，或在「关于与色板」里切换主题对比颜色值。

![体验馆内的 UI Design Kit 和点光源调用](../doc/screenshots/gallery-kit-web.jpg)

## 场景演示

从首页打开「场景演示」，在顶部切换三个分区。切换分区保留编辑内容和滚动位置，退出场景页后重置。

- **应用场景** 将库的 41 个控件和仅在示例工程中用 `qr` 实现的[二维码](lib/example_qr_code.dart)放进路线、设置、通讯录、相册、播放、手记、船票和存储管理 8 个页面。
- **动效与转场** 可直接点照片、搜索框和手记标题。向下滚动，试试小船回弹、曲线对比、照片切换、分组进出场和弹层。首页也有同名入口。[查看操作步骤与规范对应表](../doc/harmony-design/MOTION.md)
- **完整画廊** 复用首页分类，省去当前的「场景演示」入口。打开案例再返回即可继续浏览目录。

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
