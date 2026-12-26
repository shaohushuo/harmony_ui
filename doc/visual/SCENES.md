# 示例场景与官方配图对照

[42 项官方图、改前与改后三栏](scene-review.html) · [差异和剩余限制](SCENE-REVIEW.md)

打开 example 的组件画廊首页，进入「场景演示」。分类组件页仍从首页各分类进入。场景中的交互通过 `harmony_ui` 公开组件实现，播放进度、资料缓存和分享码使用演示数据。

![八个场景的 Flutter 渲染预览](scenes-preview.jpg)

每个控件链接跳转到视觉对照页对应卡片。左侧是本轮使用的官方代表图，卡片内另有设计规范、示例代码和原有组件截图。场景结合对应图的控件位置、页面层次和状态，采用原创内容与摄影素材。

| 场景 | 操作路径 | 对应控件和官方图 |
| --- | --- | --- |
| [岛屿散步](../../example/lib/scenes/discover_scene.dart) | 横滑封面，切换子页签，收藏地点并查看收藏角标。点「查看封面地点」打开半模态面板。 | [底部页签 图 02](index.html#bottomtab) · [子页签 图 03](index.html#chipsgroup) · [操作块 图 02](index.html#chips) · [导航点 图 02](index.html#swiper) · [子标题 图 03](index.html#subheader) · [新事件标记 图 02](index.html#badge) · [气泡提示 图 02](index.html#popup) · [半模态面板 图 16](index.html#bindsheet) |
| [沿岸相册](../../example/lib/scenes/album_scene.dart) | 点选或全选照片，通过底部工具栏打开分享面板和分享码。移除后可用即时操作撤销。 | [图片 图 03](index.html#image) · [空白 图 02](index.html#blank) · [状态按钮 图 02](index.html#togglebutton) · [工具栏 图 02](index.html#toolbar) · [菜单 图 03](index.html#menu) · [即时操作 图 03](index.html#component_snackbar) · [二维码 图 02](index.html#qrcode) |
| [阅读显示](../../example/lib/scenes/settings_scene.dart) | 切换外观、打开定时设置，绘制图案。点清理缓存查看确认弹窗，保存后查看即时反馈。 | [标题栏 图 02](index.html#titlebar) · [列表 图 02](index.html#list) · [滚动条 图 02](index.html#scrollbar) · [按钮 图 02](index.html#button) · [单选框 图 02](index.html#radio) · [勾选 图 02](index.html#checkbox) · [开关 图 02](index.html#toggleswitch) · [弹出框 图 03](index.html#dialog) · [即时反馈 图 02](index.html#toast) · [图案锁 图 02](index.html#patternlock) |
| [岛上通讯录](../../example/lib/scenes/contacts_scene.dart) | 搜索和清空查询，切换星标分段，拖动索引条定位。点右上角加号输入新联系人。 | [索引条 图 02](index.html#alphabetindexer) · [分段按钮 图 02](index.html#segmentbutton) · [搜索框 图 02](index.html#search) · [文本框 图 02](index.html#textinput) |
| [岸边唱片](../../example/lib/scenes/player_scene.dart) | 切换曲目，拖动滑动条，使用底部操作栏播放和暂停演示计时。 | [核心操作栏 图 02](index.html#component_actionbar) · [滑动条 图 02](index.html#slider) |
| [潮汐手记](../../example/lib/scenes/journal_scene.dart) | 阅读图文手记。点编辑并长按文字唤出选区菜单，点调色入口调整标题色。 | [文本 图 03](index.html#text) · [分隔器 图 03](index.html#divider) · [文本选择菜单 图 03](index.html#textselection) · [文本时钟 图 02](index.html#textclock) · [色彩选择器 图 03](index.html#color) |
| [海湾船票](../../example/lib/scenes/booking_scene.dart) | 在同一行切换或搜索航线，打开三列日期滚轮，编辑人数、调整评分并核对确认弹窗。 | [下拉按钮 图 03](index.html#select) · [数字加减 图 03](index.html#counter) · [评分条 图 02](index.html#rating) · [选择器 图 03](index.html#picker) |
| [离线资料](../../example/lib/scenes/storage_scene.dart) | 逐个缓存区域，观察圆环构成、存储数字和确定进度的过渡。 | [数据可视化 图 03](index.html#datapanel) · [进度条 图 01](index.html#progress) |

主控件按场景归属只列一次，例如半模态面板在路线、相册和调色中都可体验。版面参考图号，实际字体、系统栏和主题随运行环境。上方拼图使用 390 × 844 逻辑像素的 Flutter Widget 截图，见[复拍方法](../screenshots/README.md)。逐项对照保留原来的 360 × 780 视口。

## 素材

六张 [海岸照片](../../example/assets/scenes/) 使用内置 ImageGen 生成，再从同一张拼版提取。提示包含东海岸灯塔、日落海崖、渔村、渔船、石阶和茶山，采用六格纪实旅行摄影，无文字、标志和界面元素。

## 复审与复拍

[差异数据](scene_review.json) 记录每项取样动作、改前差异、已调整项与剩余限制。运行 `python3 tool/scene_review.py --check` 校验 42 个条目、采集用例和 84 张前后截图。

在 example 目录执行下列命令可重新采集当前场景。字体路径按当前主机配置填写，省略环境定义时测试只验证状态，不写文件。

```sh
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
  fvm flutter test --no-pub test/scene_visual_review_test.dart \
  --dart-define=SCENE_CAPTURE=/tmp/harmony-ui-scene-review \
  --dart-define="SCENE_FONT=/System/Library/Fonts/Hiragino Sans GB.ttc" \
  --dart-define="SCENE_ICON_FONT=/path/to/MaterialIcons-Regular.otf"
```

先复核采集结果，再把 PNG 等比转为最长边 1170 像素的 WebP，更新 `scene-shots/after`，并运行 `python3 tool/scene_review.py`。改前截图保留 `23af372` 基线。
