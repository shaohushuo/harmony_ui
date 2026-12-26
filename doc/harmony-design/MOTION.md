# 动效与转场

[设计资料索引](SOURCES.md) · [UX 核查表](UX.md) · [沿岸手记源码](../../example/lib/pages/motion_page.dart)

在 example 体验桌面打开「场景演示 → 动效与转场」，或直接点「动效中心 → 动效目录」。「布局与动效 → 打开沿岸手记」也会进入相同示例。Web 体验馆支持[在设备框中打开动效页](https://harmonyui.shaohushuo.com/lab.html?item=gallery-motion)。

先切换照片，再分别点左、右图。左图只共享照片，右图把照片、标题和背景作为一个容器放大。双指缩放或旋转，松手复位。单指短拉会回弹，长拉或向下甩动会返回。点首条手记标题可编辑，点「全部手记」可试滚动、标题联动、侧滑和取消。更换主题后可以重复同一组操作。

继续向下滚动。连续点小船，观察弹簧反向、形变和不同曲线的进度。选择交叉淡变、错时淡变或共享动势，再点照片重播。用「依次退出」和「重新入场」比较分组顺序。底部可以分别触发气泡、轻提示、弹窗和半模态。切换墨屏后，操作直接显示结果。

## 页面接入

```dart
import 'package:flutter/widgets.dart';
import 'package:harmony_ui/harmony_ui.dart';

Future<String?> createNote(BuildContext context, WidgetBuilder editor) {
  return Navigator.of(context).push<String>(
    OhosPageRoute<String>(
      context: context,
      transition: OhosPageTransition.create,
      builder: editor,
    ),
  );
}
```

使用发起操作的 context 和最近的 Navigator。将持续更新的主题、设备配置放在 Navigator 上方。路由在创建时读取入口、设备、方向和动效时长，保留调用处的局部主题。嵌套 Navigator 中的共享元素需要同一导航栈及对应的 HeroController。每个 tag 在每页只出现一次，目标首帧应能布局。带输入焦点或全局键的内容应提供独立的飞行外观。

依据[通用应用 UX 体验标准](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/ux-guidelines-general-0000001760708152)第 2.1.5.1 节。下表列的是 Flutter 对应实现和复现入口，等级及设备范围见[条款表](UX.md#通用)。

| 条款尾号 | 场景 | 入口与预期 |
| --- | --- | --- |
| 1.1 | 手机、折叠屏手机层级 | `hierarchy` 从尾侧进入，返回反向，RTL 镜像。点「全部手记」 |
| 1.2 | PC、大屏层级 | 同一入口按设备淡入淡出。未知设备显式使用此路由时也淡入，窄 PC 窗不改成手机 |
| 2.1 | 搜索框 | `search` 配合两端同 tag 的 `OhosSearchTransition`。框持续移动，飞行期间不创建第二个编辑器 |
| 2.2 | 搜索图标 | 右侧放大镜进入 `search`，省略 tag，只有页面淡变 |
| 3.1 | 手机新建 | `create` 从底部进入，示例通讯录新增联系人也走此路径 |
| 3.2 | 宽屏新建 | 底部入口用 `create`，侧边入口用 `createFromSide` 淡变，父子关系用 `createInHierarchy` 横移。示例并列三个按钮便于比较 |
| 4 | 编辑 | `edit` 错时淡变，确认后将结果返回原页面，取消保留旧值 |
| 5.1 | 共享容器 | `shared` 与 `OhosSharedContainer` 插值边界、圆角和底色。默认交叉淡变内容，`flightBuilder` 可连续绘制标题和图片 |
| 5.2 | 共享元素 | `shared` 与 `OhosSharedElement`，照片单独过渡，背景标题分时切换 |
| 6 | 秩序感元素 | `OhosStaggeredTransition` 共用路由或显式动画，按 index 分组，同一组可用相同 index，返回时倒序 |

单栏的 `OhosAdaptivePanes` 在列表与详情间切换时保留两端状态。退出项立即停止接收点击、焦点和语义事件。分区或栏数改变时按新约束布局，通过裁剪逐步显示新区域。编辑器保持单一实例。宿主可传 `OhosPageRoute.transitionsBuilder` 自定义转场。

## 动效属性和手势

- [动效属性](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/animation-attributes-0000001797117229)给出的时长示例由 `OhosMotion` 提供。颜色 100 ms、小范围 150 ms、局部 200 ms、较复杂动作 300 ms、全屏默认 350 ms。第 2.1.5.2.2 节按物理对角线分档，小于 8.5 英寸取 200 ms，8.5 至 12 英寸取 250 ms，更大或未知取 300 ms 作为下限。宿主可显式传 `diagonalInches`。不会从窗口宽度或 DPR 猜测。
- `OhosSpring` 默认质量 1、刚度 128、阻尼 12。`OhosSpring.motion` 将秒和阻尼比换算为物理参数。`OhosSpringBuilder` 在目标改变时继承速度；跟手时可传 `snap: true`。分段按钮取本地 segmentbutton.ets 的 0.347 和 0.99。页面位移使用归一化的临界阻尼响应，手势回落按模拟自然结束。旧 `OhosGeometry.spring` 仍是兼容用贝塞尔曲线。
- [转场动效](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/transition-animation-0000001750078488)的局部编排使用 `OhosTransitionSwitcher`。给内容不同的 key，选择交叉淡变、错时淡变或共享位移、缩放、旋转。单向淡变用于气泡和 Toast 等叠层。底部导航的图标反馈使用 `OhosSymbolTransition`。
- [手势动效](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/gesture-animation-0000001797038213)通过 `OhosScrollPhysics`、`OhosGestureTransition` 和各控件的手势处理组合。滚动沿用 Flutter 的惯性模拟，定制边缘阻力和弹簧，翻页保留页吸附。手机的滚动列表和轮播自动接入，其他设备可在滚动视图上显式选用。预览组件适合独立图片区域，宿主在 `onDismiss` 决定是否返回。默认下拉 120 逻辑像素，或超过 24 后向下速度超过 900 逻辑像素/秒可触发。多指和取消不触发。
- `OhosElasticTransform` 使用有界的非线性位移和透视投影，只影响绘制，预览示例显式启用。形变幅度、阻尼、回弹参数和手势阈值是 Flutter 侧调校值。没有调用系统形变引擎。
- 墨屏和系统减动时省去装饰动画、共享飞行与自动轮播，保留手动选择、翻页与状态提示。座舱受限时禁用照片操作手势。启动页、跨应用和桌面切换由宿主管理。

## 体验桌面与动效目录

| 核查项 | 操作与观察点 |
| --- | --- |
| 应用启停 | 点图标，从图标位置展开窗口。返回桌面收起，最近任务可恢复。切换场景分段时 `OhosMotionSection` 保留编辑状态并移交焦点。 |
| 页面手势 | 在手机层级页从起始侧边缘拖动，分别测试短拖回弹、继续拖动返回、手势取消和 RTL。返回受页面退出权限约束。 |
| 微动效 | 在「控件微动效」比较勾选、单选与开关，再在「图标动效」试缩放、回弹与旋转。 |
| 列表 | `OhosMotionList` 按稳定标识追踪等高短列表。试插入、重排和删除。退出项停止接收触摸、焦点和语义事件。大量数据仍需虚拟化列表。 |
| 弹层 | 在「弹层与反馈」逐项打开气泡、菜单、对话框、轻提示和半模态。检查进出方向、关闭与减动。 |
| 光感 | 打开「沉浸光感」，拖动触点、切换三种强度和五档材质，检查点光源、粒子与按压阴影。 |
| 设备与偏好 | 「体验设置」可调整动效速度、回弹、减动、字号和设备模拟。系统减动及墨屏策略优先。 |

多窗口嵌套导航时，用 `OhosOverlayScope` 包住任务的导航器，确保对话框、选择框与半模态在当前任务内关闭。

在导航器上方配置 `OhosMotionScope`，可将时长倍率、回弹和光感偏好传到应用内其他页面。示例启动和回到前台时使用 `readOhosMaterialCapabilities()` 查询 [uiMaterial](https://developer.huawei.com/consumer/cn/doc/harmonyOS-references/arkts-apis-uimaterial) 能力、模块配置和流畅优先档位。缺少接口会返回 null。示例的三档强度是应用偏好，不代表读取了系统用户的强度选择。[沉浸光感](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/immersivelight-0000002612101053)和桌面窗口使用 Flutter 绘制，跨应用切换和系统级光学合成由系统负责。

在「帧耗时检测」开始采样后操作动画，可复制刷新率、帧预算、样本数、超预算帧数、P95 和最大耗时。每帧按构建与光栅化两阶段的较大耗时统计。无样本或缺少有效刷新率时不推算帧率。正式验收需在目标设备上记录运行模式和当前刷新率，并与系统帧轨迹交叉核对。

## 复验

库使用根目录 .fvmrc，示例使用 example/.fvmrc。运行测试前清除 HTTP 和 HTTPS 的大小写代理变量。以下命令在各自目录用对应的 Flutter 执行。

```sh
flutter test --no-pub test/motion_system_test.dart test/motion_completion_test.dart test/interaction_motion_test.dart test/light_motion_test.dart
cd example
flutter test --no-pub test/motion_page_test.dart test/embedded_gallery_test.dart test/desktop_test.dart
```

要对照逐帧结果，在示例目录给测试传入本机字体路径。

```sh
flutter test --no-pub test/motion_page_test.dart \
  --dart-define=MOTION_CAPTURE=build/motion-review \
  --dart-define="SCENE_FONT=$CJK_FONT" \
  --dart-define="SCENE_ICON_FONT=$MATERIAL_ICONS"
```

产物包含起始、详情、返回和双向各 70、140、210、280 ms 的截图。测试检查位移、透明度、圆角、速度、中断、手势取消和状态保留。主机截图不能用于证明设备帧率。真机需在 profile 或 release 下记录机型、系统、引擎、刷新率、启动首帧、双向转场帧耗时、滚动与离手轨迹，分别核查减动、读屏和返回焦点。
