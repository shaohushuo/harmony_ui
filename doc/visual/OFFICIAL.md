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
