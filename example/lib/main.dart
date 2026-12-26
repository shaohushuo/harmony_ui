import 'src/material_compat.dart';
import 'package:harmony_icons/harmony_icons.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'desktop/desktop_page.dart';
import 'desktop/experience.dart';
import 'official/official_gallery.dart';
import 'pages/action_page.dart';
import 'pages/adaptive_workspace_page.dart';
import 'pages/app_bar_title_page.dart';
import 'pages/classic_pages.dart';
import 'pages/container_page.dart';
import 'pages/cockpit_page.dart';
import 'pages/display_page.dart';
import 'pages/icons_page.dart';
import 'pages/input_page.dart';
import 'pages/kit_page.dart';
import 'pages/layout_page.dart';
import 'pages/motion_page.dart';
import 'pages/navigation_page.dart';
import 'pages/selection_page.dart';
import 'pages/vision_page.dart';
import 'scenes/scene_gallery.dart';
import 'theme_switch.dart';

void main() {
  runApp(const OhosUiGalleryApp(home: DesktopPage()));
}

class OhosUiGalleryApp extends StatelessWidget {
  const OhosUiGalleryApp({
    super.key,
    this.home = const HomePage(),
    this.platform,
    this.device,
    this.onPage,
    this.observers = const [],
    this.builder,
  });

  // Web previews share the same theme and navigator as the standalone gallery.
  final Widget home;
  final TargetPlatform? platform;
  final TransitionBuilder? builder;
  final String? device;
  final ValueChanged<String>? onPage;
  final List<NavigatorObserver> observers;

  @override
  Widget build(BuildContext context) {
    // 主题要包在 `MaterialApp` **外面**：push 出去的页面是 Navigator 的兄弟
    // 节点，挂在 `home:` 里的 OhosTheme 传不到它们，页面会静默退回默认浅色
    // （切墨主题验证时尤其容易误判成「ink 没生效」）。
    //
    // `ValueListenableBuilder` 放在最外层：切主题时 `MaterialApp` 是原地重建
    // （同一位置、同一类型），Navigator 的 State 会被复用，所以停在第三层演示
    // 页上点按钮不会把人弹回首页。
    return OhosThemeSwitcher(
      controller: galleryTheme,
      // `MaterialApp` 是原地重建（同一位置、同一类型），Navigator 的 State 会被
      // 复用，所以停在第三层演示页上点按钮不会把人弹回首页。
      builder: (BuildContext context, ThemeData materialTheme) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'harmony_ui gallery',
          theme: platform == null
              ? materialTheme
              : materialTheme.copyWith(platform: platform),
          // A car without a host snapshot must not expose the simulation
          // controls or the unrelated interactive gallery pages.
          home:
              (home is HomePage || home is DesktopPage) &&
                  OhosDeviceScope.isCockpitOf(context)
              ? const CockpitPage()
              : home,
          navigatorObservers: observers,
          builder: (context, child) => Experience(
            device: device,
            onPage: onPage,
            child: builder?.call(context, child) ?? child!,
          ),
        );
      },
    );
  }
}

/// Category model of the gallery home.
class GalleryCategory {
  const GalleryCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static final List<GalleryCategory> categories = <GalleryCategory>[
    GalleryCategory(
      title: '场景演示',
      subtitle: '在完整页面中体验 42 个控件',
      icon: Icons.dashboard_outlined,
      builder: (context) =>
          const SceneGallery(gallery: GalleryMenu(embedded: true)),
    ),
    GalleryCategory(
      title: '官方案例',
      subtitle: '42 个代表图示例 · 沉浸光感典型场景',
      icon: Icons.auto_awesome_outlined,
      builder: (BuildContext context) => const OfficialGallery(),
    ),
    GalleryCategory(
      title: '动效与转场',
      subtitle: '沿岸手记 · 一镜到底 · 弹簧 · 跟手与回弹',
      icon: Icons.motion_photos_on_outlined,
      builder: (context) => const MotionPage(),
    ),
    GalleryCategory(
      title: '导航类',
      subtitle: '标题栏 · 子页签 · 底部页签 · 导航点',
      icon: OhosIcons.arrow_right,
      builder: (BuildContext context) => NavigationPage(),
    ),
    GalleryCategory(
      title: '手机与电脑',
      subtitle: '同一份项目资料 · 切换设备与分栏',
      icon: Icons.devices_outlined,
      builder: (BuildContext context) => const AdaptiveWorkspacePage(),
    ),
    GalleryCategory(
      title: '智慧屏',
      subtitle: '海岸放映室 · 遥控器找片、模拟播放和设置',
      icon: Icons.tv,
      builder: (context) => const VisionPage(),
    ),
    GalleryCategory(
      title: '智能座舱',
      subtitle: '随行电台 · 主副驾、驻车与 HiCar 模拟',
      icon: Icons.directions_car_outlined,
      builder: (context) => const CockpitPage(),
    ),
    GalleryCategory(
      title: '展示类',
      subtitle: '文本 · 进度 · 徽标 · 反馈 · 二维码等',
      icon: OhosIcons.doc_text_fill,
      builder: (BuildContext context) => DisplayPage(),
    ),
    GalleryCategory(
      title: '操作类',
      subtitle: '按钮 · 下拉 · 状态按钮 · 工具栏 · 菜单',
      icon: OhosIcons.checkmark_circle_fill,
      builder: (BuildContext context) => ActionPage(),
    ),
    GalleryCategory(
      title: '输入类',
      subtitle: '文本框 · 搜索框 · 数字加减 · 图案锁',
      icon: OhosIcons.square_and_pencil,
      builder: (BuildContext context) => InputPage(),
    ),
    GalleryCategory(
      title: '选择类',
      subtitle: '勾选 · 开关 · 评分 · 滑动条 · 选择器',
      icon: OhosIcons.star_fill,
      builder: (BuildContext context) => SelectionPage(),
    ),
    GalleryCategory(
      title: '布局与动效',
      subtitle: '栅格 · 响应式断点 · 沉浸光感 · 转场动效',
      icon: OhosIcons.slider_horizontal_2,
      builder: (BuildContext context) => LayoutPage(),
    ),
    GalleryCategory(
      title: '容器类',
      subtitle: '列表 · 弹出框 · 半模态面板',
      icon: OhosIcons.folder_fill,
      builder: (BuildContext context) => ContainerPage(),
    ),
    GalleryCategory(
      title: 'UI Design Kit',
      subtitle: '点光源 · 按压阴影 · 侧边栏 · 横滑 · 常驻通知',
      icon: Icons.auto_awesome_rounded,
      builder: (BuildContext context) => KitPage(),
    ),
    GalleryCategory(
      title: '标题栏展示',
      subtitle: '三种标题对齐 · 中轴参考线 · 与 Material AppBar 对比',
      icon: Icons.format_align_center,
      builder: (BuildContext context) => const AppBarTitlePage(),
    ),
    GalleryCategory(
      title: '图标库',
      subtitle: 'harmony_icons + hm_symbol · 官方 / 全量图标',
      icon: OhosIcons.square_grid_2x2,
      builder: (BuildContext context) => IconsPage(),
    ),
    GalleryCategory(
      title: '经典组件',
      subtitle: '按钮 · 图标按钮 · 选项卡 · 列表 · 卡片 · 标签',
      icon: Icons.widgets_outlined,
      builder: (context) => const ClassicWidgetsPage(),
    ),
    GalleryCategory(
      title: '经典表单',
      subtitle: '搜索 · 输入校验 · 无线连接 · 复选与单选',
      icon: Icons.edit_note,
      builder: (context) => const ClassicFormPage(),
    ),
    GalleryCategory(
      title: '经典反馈',
      subtitle: '下载进度 · 角标 · 分割线 · 对话框',
      icon: Icons.notifications_outlined,
      builder: (context) => const ClassicFeedbackPage(),
    ),
    GalleryCategory(
      title: '关于与色板',
      subtitle: '主题色板 · HarmonyOS Symbol 图标与码点',
      icon: Icons.palette_outlined,
      builder: (context) => const ClassicAboutPage(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return OhosScaffold(
      appBar: OhosAppBar(
        leading: Icon(OhosIcons.house_fill, color: theme.highlightColor),
        title: const Text('harmony_ui 组件画廊'),
        actions: const <Widget>[ThemeSwitchButton()],
      ),
      body: const GalleryMenu(),
    );
  }
}

/// 在场景中复用首页目录。省去当前场景入口，避免重复堆叠同一层导航。
class GalleryMenu extends StatelessWidget {
  const GalleryMenu({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    return ListView(
      key: PageStorageKey(embedded ? 'embedded-gallery' : 'gallery'),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        OhosCard(
          child: Row(
            children: <Widget>[
              Icon(OhosIcons.share, size: 28, color: theme.highlightColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'HarmonyOS 设计控件全覆盖',
                      style: theme.typography.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '参考华为设计文档「控件概览」6 大类 42 个控件，点击分类查看演示。',
                      style: theme.typography.bodySmall?.copyWith(
                        color: theme.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final category in HomePage.categories)
          if (!embedded || category.title != '场景演示')
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OhosCard(
                onTap: () => Navigator.push(
                  context,
                  OhosPageRoute<void>(
                    context: context,
                    settings: RouteSettings(name: category.title),
                    builder: category.builder,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.policy.tint(theme.highlightColor, .10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        category.icon,
                        size: 22,
                        color: theme.highlightColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            category.title,
                            style: theme.typography.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            category.subtitle,
                            style: theme.typography.bodySmall?.copyWith(
                              color: theme.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      OhosIcons.chevron_right,
                      size: 20,
                      color: theme.textTertiaryColor,
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
