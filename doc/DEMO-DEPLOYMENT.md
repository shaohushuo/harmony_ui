# 产品站与多设备体验馆

[产品首页](https://harmonyui.shaohushuo.com/) · [多设备体验馆](https://harmonyui.shaohushuo.com/lab.html) · [完整画廊](https://harmonyui.shaohushuo.com/demo/)

## 页面分工

| 入口 | 内容 | 源码 |
| --- | --- | --- |
| `/` | 产品展示、场景入口、安装命令。首屏无需下载 Flutter 引擎 | [首页](../site/index.html) |
| `/lab.html` | 设备外框、主题选择、交互预览与文档 | [体验馆](../site/lab.js) |
| `/demo/` | 完整 Flutter 组件画廊 | [应用](../example/lib/main.dart) |
| `/demo/?embed=1` | 供同源体验馆嵌入的 Flutter 视图 | [Web 入口](../example/web_preview/main.dart) |

在体验馆选择场景或组件后，页面将选择、设备、主题、文档焦点和标签写入 URL。点右上角的链接按钮可复制地址，例如[在鸿蒙 PC 查看按钮参数](https://harmonyui.shaohushuo.com/lab.html?device=pc&item=button&tab=api)。示例内的表单内容、收藏和播放位置不会写入链接。

设备预览使用 390 × 844、1280 × 800、1536 × 864、1280 × 640 四个逻辑视口，外层按可用空间缩放。可切换手机、鸿蒙 PC、智慧屏和车机外框，也可展开为沉浸预览。预览用于比较 Flutter 布局与交互，不能代替真机的系统栏、遥控器、车载接口、触控精度或性能测试。

首页的[沉浸光感示例](https://harmonyui.shaohushuo.com/#light)参考华为[沉浸光感设计规范](https://developer.huawei.com/consumer/cn/doc/doccenter-ux-design/immersivelight-0000002612101053)。可以拖动光源、切换五档材质和三档光感，也可聚焦卡片后按方向键和空格操作。模糊半径、色彩和按压效果由网页实现，仅作设计示意。设备环境图的制作方式见[美术资源说明](../assets/brand/ARTWORK.md)。

| [手机](https://harmonyui.shaohushuo.com/lab.html?device=phone) | [鸿蒙 PC](https://harmonyui.shaohushuo.com/lab.html?device=pc) | [智慧屏](https://harmonyui.shaohushuo.com/lab.html?device=tv) | [车机](https://harmonyui.shaohushuo.com/lab.html?device=car) |
| --- | --- | --- | --- |
| ![手机](../site/media/shot-phone.jpg) | ![鸿蒙 PC](../site/media/shot-pc.jpg) | ![智慧屏](../site/media/shot-tv.jpg) | ![车机](../site/media/shot-car.jpg) |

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

## 部署与验收

[Pages 工作流](../.github/workflows/pages.yml) 从 `main` 构建，也可以手动触发。仓库 Settings → Pages 的来源选择 GitHub Actions。工作流根据 `actions/configure-pages` 计算 Flutter 的 `base-href`，自定义域名下为 `/demo/`，项目站下为 `/<repo>/demo/`。上传内容为 `example/build/pages`，构建产物不提交到分支。

部署后检查首页、直达分享链接及独立画廊。用「阅读显示」里的开关验证右侧切换到 `OhosSwitch`，再切换外框、切换主题、复制片段并重置示例。检查窄屏下设备和文档是否上下排列。
