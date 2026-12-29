# 产品站与多设备体验馆

[产品首页](https://harmonyui.shaohushuo.com/) · [多设备体验馆](https://harmonyui.shaohushuo.com/lab.html) · [完整画廊](https://harmonyui.shaohushuo.com/demo/)

## 页面分工

| 入口 | 内容 | 源码 |
| --- | --- | --- |
| `/` | 产品展示、场景入口、安装命令。首屏无需下载 Flutter 引擎 | [首页](../site/index.html) |
| `/lab.html` | 设备外框、主题选择、交互预览与文档 | [体验馆](../site/lab.js) |
| `/demo/` | 完整 Flutter 组件画廊 | [应用](../example/lib/main.dart) |
| `/demo/?embed=1` | 供同源体验馆嵌入的 Flutter 视图 | [Web 入口](../example/web_preview/main.dart) |

在体验馆选择场景、画廊页面或组件后，页面将选择、设备、主题、文档焦点和标签写入 URL。点右上角的链接按钮可复制地址，例如[在鸿蒙电脑查看按钮参数](https://harmonyui.shaohushuo.com/lab.html?device=pc&item=button&tab=api)。示例内的表单内容、收藏和播放位置不会写入链接。

手机、鸿蒙电脑、智慧屏和车机主屏分别使用 390 × 844、1320 × 800、1536 × 864、1280 × 720 逻辑视口。折叠手机另提供七种开合状态，平板支持横竖屏，折叠电脑提供四种形态。外层设备框按可用空间缩放，也可展开为沉浸预览。预览用于比较 Flutter 布局与交互，不能代替真机的系统栏、遥控器、车载接口、触控精度或性能测试。

首页的[沉浸光感示例](https://harmonyui.shaohushuo.com/#light)参考华为[沉浸光感设计规范](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/immersivelight-0000002612101053)。可以拖动光源、切换五档材质和三档光感，也可聚焦卡片后按方向键和空格操作。模糊半径、色彩和按压效果由网页实现，仅作设计示意。设备环境图的制作方式见[美术资源说明](../assets/brand/ARTWORK.md)。

| [手机](https://harmonyui.shaohushuo.com/lab.html?device=phone) | [折叠屏](https://harmonyui.shaohushuo.com/lab.html?device=fold) | [平板](https://harmonyui.shaohushuo.com/lab.html?device=tablet) | [鸿蒙电脑](https://harmonyui.shaohushuo.com/lab.html?device=pc) | [折叠电脑](https://harmonyui.shaohushuo.com/lab.html?device=foldpc&posture=half) | [智慧屏](https://harmonyui.shaohushuo.com/lab.html?device=tv) | [车机](https://harmonyui.shaohushuo.com/lab.html?device=car) |
| --- | --- | --- | --- | --- | --- | --- |
| ![手机](../site/media/shot-phone.jpg) | ![折叠屏](../site/media/shot-fold.jpg) | ![平板](../site/media/shot-tablet.jpg) | ![鸿蒙电脑](../site/media/shot-pc.jpg) | ![折叠电脑](../site/media/shot-foldpc.jpg) | ![智慧屏](../site/media/shot-tv.jpg) | ![车机](../site/media/shot-car.jpg) |

## 在设备内选择演示

未指定入口时加载 `gallery-desktop`。桌面内的应用使用独立导航栈。切换分段、推入已登记的页面或返回时，同步标题、示例代码、参数和分享地址。点击已映射的控件会切换代码焦点。弹窗不会改变所属页面。通过桌面键最小化应用后能在最近任务恢复状态。直接从站点目录切换到其他入口或重置预览会建立新的导航栈。独立链接只还原对应页面。

在顶部点「动效与转场」或「完整画廊」，可直接在当前设备框中切换页面。窄屏可从「全部功能」的场景或示例画廊分区进入。两页的链接分别使用 `item=gallery-motion` 和 `item=gallery-home`。独立画廊仍可从 `/demo/` 访问。两页在手机、折叠手机和电脑预览中按所选设备应用对应的转场规则。

点「全部功能」、按 Ctrl / ⌘ + K 或在直达示例的首页点返回，即可在设备屏幕内打开「选择演示」。手机上从底部展开，电脑上随应用窗口缩放。搜索场景、画廊章节、组件名或 API 后选中一项，右侧文档和代码会同步切换。点关闭按钮或菜单外的暗色区域可回到当前示例。沉浸预览中按一次 Esc 关闭菜单，再按一次退出沉浸预览。

| [手机上的示例画廊](https://harmonyui.shaohushuo.com/lab.html?device=phone&browse=demos) | [折叠电脑下屏菜单](https://harmonyui.shaohushuo.com/lab.html?device=foldpc) |
| --- | --- |
| ![选择演示在手机屏幕底部展开，右侧示例代码保持可见](screenshots/catalog-phone.jpg) | ![下屏显示可搜索的组件列表，上屏继续展示岛屿散步](screenshots/catalog-foldpc.jpg) |

在「选择演示」中切到[示例画廊](https://harmonyui.shaohushuo.com/lab.html?browse=demos)，可以直接打开原有分类、专题、沉浸光感和经典示例。[页面索引](../example/README.md#示例画廊)列出各页直达链接。选中页面后，通过代码上方的下拉菜单查看不同组件的调用和参数，例如 [UI Design Kit 中的侧边栏](https://harmonyui.shaohushuo.com/lab.html?item=gallery-kit&focus=OhosSideBar)。沉浸预览时，工具栏的网格按钮也能打开目录。

## 网站主题

首页右上角的外观选择器和体验馆的「外观」共享浏览器偏好。默认跟随系统明暗，手动选择后在本机保存。分享链接可以指定[浅色](https://harmonyui.shaohushuo.com/?theme=light)、[深色](https://harmonyui.shaohushuo.com/?theme=dark)、[墨水屏](https://harmonyui.shaohushuo.com/?theme=ink)或[深色墨水屏](https://harmonyui.shaohushuo.com/?theme=ink_dark)。链接中的主题优先于本机偏好。

构建时从 [OhosColors](../lib/src/theme/ohos_colors.dart) 提取品牌色、文字色、背景和交互色，将 ARGB 转成 CSS 使用的 RGBA，生成 `palette.css`。深色首页使用夜景背景，墨水屏模式隐藏光感交互，移除阴影和模糊，以实线标记边界。独立画廊保留原有应用内主题控制。

## 平板与鸿蒙电脑

在「鸿蒙电脑」标签下选择「鸿蒙电脑」或「折叠电脑」。折叠电脑默认纵向折叠，屏幕沿水平中轴向前弯折。切到其他设备再返回时，体验馆保留本次选择的电脑类型和开合状态。已有的 `device=pc` 与 `device=foldpc` 链接仍可直达对应机型。

![折叠电脑上屏运行岛屿散步，下屏显示八个场景和 Dock，右侧显示组件代码](screenshots/computer-switch.jpg)

体验馆参考华为[折叠电脑设计指南](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/foldable-pc-0000002322600098)的上下分区布局。上屏运行 Flutter 示例，原本放键盘的位置是可操作的下屏。点选下屏的「沿岸相册」，上屏会打开相册，右侧同步显示对应代码。点「全部组件」可在下屏打开目录，组件排在场景前面。Dock 始终位于下屏底部。

折叠态将指南建议的 46 至 64 vp 中轴避让范围按上限模拟，上下各预留 32 个逻辑像素。竖展态和横展态使用一整块连续视口。切换到便携态，实体键盘覆盖下屏，Dock 移回上屏。下屏场景切换和机身透视由网页实现，不模拟系统级多窗口或真实铰链事件。

平板按 [MatePad Pro 13.2 英寸](https://consumer.huawei.com/sg/tablets/matepad-pro-13-2/specs/) 的屏幕比例展示。折叠电脑按 [MateBook Fold 非凡大师](https://consumer.huawei.com/cn/harmonyos-computer/matebook-fold-ultimate-design/specs/) 的屏幕比例展示。下表使用逻辑像素，Flutter 内容区域已扣除模拟系统栏和折叠态中轴留白。切换形态时保留 Flutter 视图和当前示例，分享链接可恢复横竖屏或开合状态。

| 形态 | 屏幕 | Flutter 内容 |
| --- | --- | --- |
| [平板横屏](https://harmonyui.shaohushuo.com/lab.html?device=tablet&orientation=landscape) | 1200 × 800 | 1200 × 748 |
| [平板竖屏](https://harmonyui.shaohushuo.com/lab.html?device=tablet&orientation=portrait) | 800 × 1200 | 800 × 1148 |
| [鸿蒙电脑](https://harmonyui.shaohushuo.com/lab.html?device=pc) | 1320 × 880 | 1320 × 800 |
| [折叠态，上下双屏](https://harmonyui.shaohushuo.com/lab.html?device=foldpc&posture=half) | 上下各 1236 × 824 | 上屏 1236 × 762 |
| [竖展态，18 英寸](https://harmonyui.shaohushuo.com/lab.html?device=foldpc&posture=portrait) | 1236 × 1648 | 1236 × 1568 |
| [横展态，18 英寸](https://harmonyui.shaohushuo.com/lab.html?device=foldpc&posture=open) | 1648 × 1236 | 1648 × 1156 |
| [便携态，13 英寸](https://harmonyui.shaohushuo.com/lab.html?device=foldpc&posture=portable) | 1236 × 824 | 1236 × 744 |

两种电脑都可以操作标题栏。点还原可缩小窗口，再点一次可最大化。最小化后，点 Dock 中的 harmony_ui 图标返回。关闭窗口会打开示例目录。Dock 左侧可搜索，中间的文件、图库、备忘录和设置等图标可打开相关示例。

![鸿蒙电脑预览中的标题栏和 Dock](screenshots/desktop-preview.jpg)

窗口样式参考华为[应用窗口与 Dock](https://consumer.huawei.com/content/dam/huawei-cbg-site/cn/mkt/harmonyos-computer/harmonyos-5/imgs/harmony-os-5-compatibility-phones.webp)，[本地图标](../site/media/desktop.svg)按[系统应用图标参考图](https://consumer.huawei.com/content/dam/huawei-cbg-site/cn/mkt/harmonyos-computer/harmonyos-5/imgs/harmony-os-5-premium-apps2.webp)用 SVG 绘制。应用名与活动图标使用 harmony_ui 标识，快捷方式只操作体验馆。

[手机桌面布局参考](https://consumer.huawei.com/content/dam/huawei-cbg-site/cn/mkt/harmonyos-6/1024/images/safe/safe-section2-img1-1-2x.webp)中的大时钟、双栏卡片、四列图标和底部常驻区由 Flutter 布局。蓝色光环由画布绘制。体验桌面按需从华为[系统应用图标图集](https://consumer.huawei.com/content/dam/huawei-cbg-site/cn/mkt/harmonyos-computer/harmonyos-5/imgs/harmony-os-5-premium-apps2.webp)选取图标。原始图集保存在 `example/assets/desktop/`，共 16 列，单图宽 300 像素，步长 384 像素。素材仅用于示例，权利归原权利人，组件库不导出图标素材。墨屏及加载失败时回退到线框图标。

折叠屏沿用手机的服务卡片、图标和底栏，内屏按高度限制内容宽度。[MatePad Pro 参考图](https://consumer.huawei.com/content/dam/huawei-cbg-site/cn/mkt/pdp/tablets/matepad-pro-12/assets/images/huawei-matepad-pro-12-pen-management.jpg)用于平板的时钟、常用场景、日历和双段 Dock 布局。[Mate TV 参考图](https://consumer.huawei.com/content/dam/huawei-cbg-site/cn/mkt/pdp/visions/mate-tv/images/kv/huawei-mate-tv-highlights-1-2x.webp)用于智慧屏的横向内容卡片、应用组与操作区。两种壁纸由 Flutter 绘制，内容卡片使用示例内的场景照片。电脑与折叠电脑由外框提供唯一的 Dock，桌面菜单保留快捷操作。

车机预览聚焦主驾侧主屏，沿用[智能座舱系统架构](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/smart-cockpit-system-architecture-0000002623086005.md)的状态栏、桌面卡片与工具栏分区。左上角显示转向提示，时钟下方依次是智能座舱、驾驶模式、随行电台、出行天气和快捷入口。桌面底栏可分别调节主副驾温度，外框的装饰空调栏此时隐藏。

左上角可切换模拟行驶与驻车。驻车后可打开完整画廊、下拉状态栏进入控制中心，或长按桌面切换[壁纸](../assets/brand/ARTWORK.md#车机主屏)。导航、天气和车辆数据均为演示内容，操作只修改示例状态。实际车机使用宿主提供的车况和限制。

## 折叠屏与设备参考

在 [Mate XT 单屏](https://harmonyui.shaohushuo.com/lab.html?device=fold&model=xt&posture=cover&item=settings)里打开「定时调整」，再点双屏、三屏。外框切换时会改变同一个 Flutter 视图的宽高，保留当前演示的状态。分享链接包含机型与开合状态。重置按钮会重建当前演示。

| 预览 | 开合状态 | 参考分辨率，按展示方向列出宽 × 高 |
| --- | --- | --- |
| [Mate X6](https://harmonyui.shaohushuo.com/lab.html?device=fold&model=x6) | 外屏、内屏 | [1080 × 2440、2240 × 2440](https://consumer.huawei.com/cn/phones/mate-x6/specs/) |
| [Pura X Max](https://harmonyui.shaohushuo.com/lab.html?device=fold&model=pura) | 外屏、横向内屏 | [1264 × 1848、2584 × 1828](https://consumer.huawei.com/cn/phones/pura-x-max/specs/) |
| [Mate XT](https://harmonyui.shaohushuo.com/lab.html?device=fold&model=xt) | 单屏、双屏、三屏 | [1008 × 2232、2048 × 2232、3184 × 2232](https://consumer.huawei.com/cn/phones/mate-xt-ultimate-design/specs/) |

[视口换算](../site/lab.js)将外屏宽统一为 360 个逻辑像素，同机型沿用相同的缩放系数，高度扣除模拟状态栏和手势区的 60 个逻辑像素。这里仅比较布局，未复现系统显示密度、铰链事件或原生折叠窗口管理。折痕只叠加在屏幕上，不拦截手势。

机框用 CSS 绘制，造型参考[华为产品机框](https://developer.huawei.com/consumer/cn/design/resource/#f0093452-6f52-4b90-951d-636016b70008)和[手机产品页](https://consumer.huawei.com/cn/phones/)。窗口栏和任务栏参考[鸿蒙电脑](https://consumer.huawei.com/cn/harmonyos-computer/harmonyos-5/)，窄边框参考[智慧屏 MateTV 2](https://consumer.huawei.com/cn/visions/mate-tv-2/)，中控布局参考[鸿蒙座舱](https://auto.huawei.com/cn/harmonyspace/#cockpit-vision)与[问界 M7](https://aito.auto/model/m7-new/)。托盘时间、信号和电量为静态示意。

## 本地构建

从仓库根目录运行。使用支持示例工程的上游 Flutter stable、Python 3.10 或更高版本。Web SDK 的内核与 Dart 版本需匹配。构建 HAP 的步骤见[示例说明](../example/README.md)。

```sh
(
  cd example &&
  flutter pub get &&
  flutter build web --release --target web_preview/main.dart \
    --no-web-resources-cdn --no-source-maps --no-tree-shake-icons \
    --base-href /demo/
) &&
python3 tool/build_pages.py &&
python3 -m http.server 8080 --directory example/build/pages
```

访问 [localhost:8080](http://localhost:8080/)。前端文件在 [site/](../site/)，修改样式或文案后可直接重新运行组装脚本。修改 Flutter 页面后需先重新编译。示例含动态选择的字体图标，保留 `--no-tree-shake-icons`。CanvasKit 由站点本地提供。

[组装脚本](../tool/build_pages.py) 从 [组件目录](../doc/ai/catalog.json)、[评审映射](visual/review.json)、[交互案例](../example/lib/official/catalog.dart) 和[场景](../example/lib/scenes/scene_gallery.dart)生成参数表、代码节选与源码行号。场景间接使用的组件回退到独立案例代码。新增控件时同步修改脚本中的分类和源码映射，脚本会检查场景与全部案例的对应关系。修改组件契约后先运行 `python3 tool/gen_ai_catalog.py`。

画廊入口读取 [HomePage.categories](../example/lib/main.dart) 中的页面构造器。新增分类时，使用直接返回页面的 builder，并在 `pages/` 下提供对应的页面类。探索、游戏和安全区对照属于嵌套页面，另在 [Web 入口](../example/web_preview/main.dart) 与组装脚本中登记。场景和官方控件已有独立目录。

## 浏览器回归检查

保持本地站点运行，在能加载 `playwright-core` 的环境里运行[检查脚本](../tool/check_pages.cjs)。将 `CHROMIUM` 设为本地 Chromium、Chrome 或 Edge 可执行文件的路径。

```sh
node tool/check_pages.cjs http://localhost:8080/
node tool/desktop_review.cjs http://localhost:8080/
```

第二条命令生成 `example/build/desktop-review/index.html`。可查看七种设备、四种手机外观和四个应用入口的 Web 截图。

第一条命令检查桌面图标启动、文档联动、回到桌面、键盘搜索、首页布局、光感卡片、电脑类型切换、Dock 对齐与图标引用、折叠状态直达、中轴避让、下屏场景切换、菜单边界与滚动、组件搜索、文档和参数联动，并对 17 种视口逐一加载 8 个场景、42 个组件和画廊目录中的全部页面。渲染完成检查不覆盖每一种手势或像素级视觉对比。

## 部署与验收

[Pages 工作流](../.github/workflows/pages.yml) 从 `main` 构建，也可以手动触发。仓库 Settings → Pages 的来源选择 GitHub Actions。工作流根据 `actions/configure-pages` 计算 Flutter 的 `base-href`，自定义域名下为 `/demo/`，项目站下为 `/<repo>/demo/`。上传内容为 `example/build/pages`，构建产物不提交到分支。

部署后检查首页、直达分享链接及独立画廊。用「阅读显示」里的开关验证右侧切换到 `OhosSwitch`，再切换外框、切换主题、复制片段并重置示例。检查窄屏下设备和文档是否上下排列。
