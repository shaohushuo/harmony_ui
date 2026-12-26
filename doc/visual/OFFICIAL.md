# 官方案例

组件画廊首页选择「官方案例」。保留独立的「场景演示」与原分类页。对照 [华为《沉浸光感典型场景》](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-immersive-light-sample) 的两段动图和 ArkTS 代码，使用同一个四页签布局，界面由 Flutter 组件实时绘制。

| 探索 | 探索上滑 | 游戏 | 游戏上滑 |
| --- | --- | --- | --- |
| ![探索](official/explore4.jpg) | ![搜索框收起](official/exploreTop4.jpg) | ![游戏](official/game4.jpg) | ![分类吸顶](official/dock4.jpg) |

以上为 HarmonyOS 7.0.0 Mate 90 Pro 模拟器实拍。示例保留系统返回，也可点「元服务」返回目录或切换主题。

- 探索的标题区初高 110vp，搜索行高 50vp，随滚动位移和淡出。分类行常驻，搜索实际过滤下面的列表。
- 游戏的标题栏高 60vp，180vp 封面与 8vp 顶距之后的分类随内容上移。吸顶前后使用同一组件，保留横向滚动位置、分类选择和独立的搜索入口。
- 分类使用八项带星号的操作块组。设置 `OhosChipGroup.lightMaterial` 可开启逐项光感和按压，默认关闭。墨屏继续使用实色和内描边。页签采用薄材质和 22vp 图标，内容延伸至悬浮栏下方。
- 原例未提供独立的 startIcon 图片、列表数据或应用和元服务两个空页的业务逻辑。封面使用[同一海岸的摄影作品](../../example/assets/official/NOTICE.md)，图标按库内可用字形替代，列表按动图补齐。后两个页签用于导航和主题切换。渐变模糊、亮边和触点光晕为 Flutter 近似，原生材质与硬件光学反馈仍有差异。

[示例代码](../../example/lib/official/immersive_sample.dart) · [交互回归](../../example/test/official_gallery_test.dart) · [控件清单](CHECKLIST.md)

## 42 个代表图案例

[逐个并排看官方图和实际页面](index.html?mode=case) · [清单与差异](CHECKLIST.md) · [页面索引](../../example/lib/official/catalog.dart) · [渲染与操作测试](../../example/test/official_cases_test.dart)

| 模拟器中的案例目录 | 四项悬浮栏与平铺栏 |
| --- | --- |
| ![按名称或英文标识搜索](official/index5.jpg) | ![两种形式同步切换](official/tab5.jpg) |

从目录按中文名称或英文标识查找。信息按钮显示图号和操作方法，刷新按钮还原初始状态，主题按钮支持长按。标题栏示例直接使用图中的返回、添加和网格操作。选择菜单需长按正文，弹窗和菜单等会在进入页面后自动出现。

每个控件对应视觉对照页左栏的一张图。手机上并排示意的多个样式可改为上下排布。示意焦点、悬停和按下使用常驻预览并保留实际交互。示例中使用可替代素材、演示数据和本地状态，未连接系统通讯录、省电开关或翻译服务。柠檬图案为本地绘制，图片示例可点按切换选择框。[农历换算](https://pub.dev/packages/lunar) 只由 example 引入。

### 同一张图里的第二个状态

| 核心操作栏 · 图 02 右侧 | 图案锁 · 图 02 右侧 |
| --- | --- |
| ![录音标记、停止、暂停](official/recording.webp) | ![再次连线中的图案](official/confirm.webp) |

这两张是 Flutter 渲染截图。秒表右侧按钮打开录音面板，可添加标记、暂停、继续和结束。波形按时间绘制，不调用麦克风。图案锁首次连线至少四个点，第二次按顺序确认，错误时可重试。仅临时保存演示图案，确认成功、返回设置或退出页面后清除。请勿输入真实密码。

### 验证与复拍

测试核对 42 项名称、图号和标识，分别运行浅色 360 × 780、深色 320 × 640 放大字、墨屏 800 × 360 横屏、深纸墨屏 840 × 960 平板。每项检查实际目标，浅色另检查可见位置并执行操作。42 项都有独立断言，包括两种页签联动、拖动索引与开关、按住保存后抬起、图案重试、录音标记、重复触发气泡和关闭面板。分隔器检查所在列表行的操作与线条保留，空白检查所在行改变文案。新增条目缺少操作检查时测试会失败。页面渲染图与上方模拟器照片分别存放，截图不含系统输入法和状态栏。

```sh
cd example
sdk="$HOME/fvm/versions/ohos/oh-3.47.5-release"
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
  "$sdk/bin/flutter" test --no-pub test/official_cases_test.dart \
  --dart-define=OFFICIAL_OUT=/tmp/harmony-official \
  --dart-define=SCENE_FONT="/System/Library/Fonts/Hiragino Sans GB.ttc" \
  --dart-define=SCENE_ICON_FONT="$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf"
```

输出目录设置后只采集浅色 360vp 样本，2 倍像素比。核对 PNG 后等比压缩至 540 × 1170 WebP，将 42 个初始状态放入 `official/controls`，将 `recording.webp` 和 `confirm.webp` 放入上一级 `official`。维护差异时改 `review.json` 的 `caseNote` 字段，在仓库根目录执行 `python3 tool/visual_review.py` 和 `python3 tool/visual_review.py --check`。左列所需的官方资料按 [复审说明](README.md) 获取。
