import '../src/material_compat.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../ink_color_data.dart';
import 'demo_scaffold.dart';

/// UI Design Kit 增强：点光源 / 按压阴影 / 侧边栏 / 横滑列表项 / 常驻通知 /
/// 分割线跟手 / 颜色选择器三模式 / 动态模糊标题栏 / 可展开操作栏 /
/// 分层图标 / 多窗入口
class KitPage extends StatelessWidget {
  const KitPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: 'UI Design Kit',
      children: const <Widget>[
        DemoSection(
          title: '点光源效果 OhosLightSource / OhosIlluminated',
          description:
              '点击中心按钮，切换受光类型：NONE / BORDER / CONTENT / BORDER_CONTENT / 羽化描边。',
          child: PointLightDemo(),
        ),
        DemoSection(
          title: '按压阴影 OhosPressShadow',
          description: '按压时呈现 BLEND_WHITE（白色混合）或 BLEND_GRADIENT（指尖径向渐变）。',
          child: PressShadowDemo(),
        ),
        DemoSection(
          title: '侧边栏 OhosSideBar + OhosSideMenu',
          description:
              '直角面板、无 Material 圆角/阴影；可切换 Overlay 浮层与 Embed 并排，含一二级菜单与红点提醒。',
          child: _SideBarDemo(),
        ),
        DemoSection(
          title: '横滑列表项 OhosListItem',
          description: '左滑显示操作按钮，支持整划删除（fullDelete）。',
          child: _SwipeListDemo(),
        ),
        DemoSection(
          title: '常驻通知 OhosSnackBar（resident）',
          description: 'duration -1 语义：常驻弹窗带关闭按钮；也支持图标 + 标题 + 描述。',
          child: _SnackBarKitDemo(),
        ),
        DemoSection(
          title: '子页签分割线 OhosTabBar（常显/常隐/跟手）',
          description: '跟手模式下，分割线随列表滚动淡入。',
          child: _TabDividerDemo(),
        ),
        DemoSection(
          title: '颜色选择器 OhosColorPicker（网格/光谱/滑块 + 收藏）',
          description: '三种模式与收藏切换。',
          child: _ColorPickerKitDemo(),
        ),
        DemoSection(
          title: '动态模糊标题栏 OhosAppBar（scrollEffect）',
          description: '内容穿透标题栏，滚动时通用模糊背板淡入。',
          child: _BlurAppBarDemo(),
        ),
        DemoSection(
          title: '可展开操作栏 OhosActionBar（expandable）',
          description: '点击主按钮收起/展开次级操作。',
          child: _ExpandableActionBarDemo(),
        ),
        DemoSection(
          title: '分层图标 OhosLayeredIcon',
          description: '背景板 + 前景合成，支持缩放与描边。',
          child: _LayeredIconDemo(),
        ),
        DemoSection(
          title: '应用内多窗入口 OhosMultiWindowEntry',
          description: '图标 + 文字样式的多窗入口。',
          child: _MultiWindowDemo(),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 点光源
// ---------------------------------------------------------------------------

class PointLightDemo extends StatefulWidget {
  const PointLightDemo({super.key});

  @override
  State<PointLightDemo> createState() => PointLightDemoState();
}

class PointLightDemoState extends State<PointLightDemo> {
  static const List<OhosPointLightIlluminatedType> _types =
      <OhosPointLightIlluminatedType>[
        OhosPointLightIlluminatedType.none,
        OhosPointLightIlluminatedType.border,
        OhosPointLightIlluminatedType.content,
        OhosPointLightIlluminatedType.borderContent,
        OhosPointLightIlluminatedType.defaultFeatheringBorder,
      ];
  static const List<String> _labels = <String>[
    'NONE',
    'BORDER',
    'CONTENT',
    'BORDER_CONTENT',
    'DEFAULT_FEATHERING_BORDER',
  ];
  int _index = 3;
  double _intensity = 10;

  /// 网格是 5×5，正中间那格留给光源（官方示例也是「中间一个 Button，四周
  /// 一圈受光面」）。光源本身也受光 —— 官方的光源组件可以同时配
  /// `sourceType` 与 `illuminatedType`。
  static const int _grid = 5;
  static const int _center = 2;

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        OhosCard(
          padding: const EdgeInsets.all(14),
          child: Container(
            decoration: BoxDecoration(
              // 这块深底是**点光源的画布** —— 光要压在暗底上才看得见，这是
              // 官方示例把整个容器设成 `Color.Black` 的原因，不是装饰。
              // 墨屏没有中间调，量化后会落成接近纯黑。
              color: theme.policy.quantize(const Color(0xFF101418)),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(10),
            // 光源与受光面在同一个作用域里：受光面据此解析出「光离我多远、
            // 在哪一侧」。官方没有「光从哪个方向来」这种参数，位置是已知量。
            child: OhosPointLightScope(
              child: Column(
                children: <Widget>[
                  for (int row = 0; row < _grid; row++) _gridRow(row),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _toneChip(
                label: '受光: ${_labels[_index]}',
                onTap: () => setState(() {
                  _index = (_index + 1) % _types.length;
                }),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _toneChip(
                label: '强度: ${_intensity.round()}',
                onTap: () => setState(() {
                  _intensity = _intensity >= 30 ? 0 : _intensity + 10;
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _gridRow(int row) {
    return Row(
      children: <Widget>[
        for (int col = 0; col < _grid; col++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: _lightCell(row, col),
            ),
          ),
      ],
    );
  }

  Widget _lightCell(int row, int col) {
    final OhosThemeData theme = OhosTheme.of(context);
    final OhosPointLightOptions options = OhosPointLightOptions(
      color: Colors.white,
      intensity: _intensity,
      height: 150,
    );

    // 中心那格是光源本体：官方示例里它是一个 Button，点击轮换受光类型。
    if (row == _center && col == _center) {
      final Widget button = Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // 光源按钮是**受光画布上的一个深色块**（官方示例的 Button 就是压在
          // 黑底上的），不是品牌色。墨屏没有中间调，量化成接近纯黑。
          color: theme.policy.quantize(const Color(0xFF3A4148)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '点击发光',
          style: TextStyle(
            inherit: false,
            fontSize: 12,
            // 淡蓝在这块深底上读得清；量化后是浅灰，同样有对比。
            color: theme.policy.quantize(const Color(0xFFADD8E6)),
          ),
        ),
      );
      return GestureDetector(
        onTap: () => setState(() {
          _index = (_index + 1) % _types.length;
        }),
        child: OhosLightSource(
          options: options,
          sourceType: _intensity > 0
              ? OhosPointLightSourceType.bright
              : OhosPointLightSourceType.none,
          child: button,
        ),
      );
    }

    // 其余每格都是受光面。没有 `lightAlignment` —— 亮在哪由光源位置决定。
    return SizedBox(
      height: 44,
      child: OhosIlluminated(
        illuminatedType: _types[_index],
        borderRadius: BorderRadius.circular(22),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFF808080),
            shape: BoxShape.circle,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  Widget _toneChip({required String label, required VoidCallback onTap}) {
    final OhosThemeData theme = OhosTheme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color:
              theme.emphasizeSecondaryColor ??
              theme.highlightColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: theme.typography.labelSmall?.copyWith(
            color: theme.highlightColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 按压阴影
// ---------------------------------------------------------------------------

class PressShadowDemo extends StatelessWidget {
  const PressShadowDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: <Widget>[
        OhosPressShadow(
          type: OhosPressShadowType.blendWhite,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 132,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.highlightColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Text(
              'BLEND_WHITE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        OhosPressShadow(
          type: OhosPressShadowType.blendGradient,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 132,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // 这对色块演示的是「白色混合 vs 径向渐变」两种按压反馈，
              // 底色本身没有品牌含义；墨屏上该是一档实灰。
              color: theme.policy.quantize(const Color(0xFF8A8A8E)),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Text(
              'BLEND_GRADIENT',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 侧边栏 + 侧边菜单
// ---------------------------------------------------------------------------

class _SideBarDemo extends StatefulWidget {
  const _SideBarDemo();

  @override
  State<_SideBarDemo> createState() => _SideBarDemoState();
}

class _SideBarDemoState extends State<_SideBarDemo> {
  bool _showSideBar = true;
  // 官方两种 SideBarContainerType：Overlay 浮层 / Embed 并排。
  bool _overlay = true;
  String? _selected = '收件箱';

  static const List<OhosSideMenuItem> _items = <OhosSideMenuItem>[
    OhosSideMenuItem(label: '收件箱', icon: Icon(Icons.mail_outline_rounded)),
    OhosSideMenuItem(
      label: '消息',
      icon: Icon(Icons.chat_bubble_outline_rounded),
      badgeCount: 8,
      subItems: <OhosSideMenuSubItem>[
        OhosSideMenuSubItem(label: '短信', badgeCount: 50),
        OhosSideMenuSubItem(label: '通知'),
        OhosSideMenuSubItem(label: '评论', badgeCount: 3),
      ],
    ),
    OhosSideMenuItem(label: '日程', icon: Icon(Icons.calendar_today_rounded)),
    OhosSideMenuItem(label: '设置', icon: Icon(Icons.settings_outlined)),
  ];

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // 用 `Wrap` 而不是 `Row`：这一行有三块内容（状态文字 + 两枚 tonal 按钮），
        // 320vp ×1.15x 字号下两枚按钮就撑破了行宽（实测溢出 7.7vp，1.3x 时 37vp）。
        // 按钮不能塞 `Expanded`（会把胶囊拉成长条、丢官方的最小宽度），所以让
        // 它们整体换行是唯一不改变组件内边距的写法。
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text('当前选中: $_selected', style: theme.typography.bodyMedium),
            OhosButton(
              onPressed: () => setState(() => _overlay = !_overlay),
              style: OhosButtonStyle.tonal,
              child: Text(_overlay ? '模式：Overlay' : '模式：Embed'),
            ),
            OhosButton(
              onPressed: () => setState(() => _showSideBar = !_showSideBar),
              style: OhosButtonStyle.tonal,
              child: Text(_showSideBar ? '收起' : '展开'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _overlay
              ? 'Overlay：面板浮在内容上，不推挤内容区。'
              : 'Embed：面板与内容并排，展开时推挤内容区，右侧 1px 分割线。',
          style: theme.typography.bodySmall?.copyWith(
            color: theme.textTertiaryColor,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 300,
          child: OhosSideBar(
            isShowSideBar: _showSideBar,
            onIsShowSideBarChanged: (bool v) =>
                setState(() => _showSideBar = v),
            overlay: _overlay,
            // Embed 模式没有遮罩；Overlay 下也先关掉，让两种模式对比更清楚。
            contentAreaMask: false,
            width: 230,
            sideBar: OhosSideMenu(
              items: _items,
              selectedValue: _selected,
              onSelected: (String v) => setState(() => _selected = v),
            ),
            content: Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text('内容区：模拟主界面', style: TextStyle(fontSize: 15)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 横滑列表项
// ---------------------------------------------------------------------------

class _SwipeListDemo extends StatefulWidget {
  const _SwipeListDemo();

  @override
  State<_SwipeListDemo> createState() => _SwipeListDemoState();
}

class _SwipeListDemoState extends State<_SwipeListDemo> {
  final List<String> _rows = <String>[
    'Primary Text 1',
    'Primary Text 2',
    'Primary Text 3',
  ];

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Column(
      children: <Widget>[
        for (int i = 0; i < _rows.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OhosListItem(
              borderRadius: BorderRadius.circular(16),
              fullDelete: i == _rows.length - 1,
              onFullDelete: () => setState(() => _rows.removeAt(i)),
              actions: <OhosSwipeAction>[
                OhosSwipeAction(
                  icon: const Icon(Icons.share_rounded),
                  // 滑动按钮的绿 / 橙是**语义色**（分享 / 复制各一档），不是装饰：
                  // 彩屏上读者靠色相分「这一滑会做什么」。灰阶屏没有色相可用，
                  // 只能靠明度差 —— 所以仍然走 policy，由它决定压到哪一档灰。
                  // 写死 `0xFF64BB5C` 的话，墨屏截图里这两块仍是绿和橙。
                  backgroundColor: theme.policy.quantize(
                    const Color(0xFF64BB5C),
                  ),
                  foregroundColor: Colors.white,
                  onTap: () => showOhosToast(context, '点击分享'),
                ),
                OhosSwipeAction(
                  icon: const Icon(Icons.copy_rounded),
                  backgroundColor: theme.policy.quantize(
                    const Color(0xFFED6F21),
                  ),
                  foregroundColor: Colors.white,
                  onTap: () => showOhosToast(context, '点击复制'),
                ),
                OhosSwipeAction(
                  icon: const Icon(Icons.delete_outline_rounded),
                  backgroundColor: theme.dangerColor,
                  foregroundColor: Colors.white,
                  onTap: () => setState(() => _rows.removeAt(i)),
                ),
              ],
              child: Container(
                height: 64,
                color: theme.cardColor,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.drive_file_move_rounded,
                      color: theme.textSecondaryColor,
                    ),
                    const SizedBox(width: 12),
                    // 窄屏下长条目名要省略，不能撑破整行
                    Expanded(
                      child: Text(
                        _rows[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.bodyMedium,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.textTertiaryColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_rows.isEmpty)
          Text(
            '列表已清空（第 3 行整划删除）',
            style: theme.typography.bodySmall?.copyWith(
              color: theme.textSecondaryColor,
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// SnackBar 常驻
// ---------------------------------------------------------------------------

class _SnackBarKitDemo extends StatelessWidget {
  const _SnackBarKitDemo();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        OhosButton(
          onPressed: () => showOhosSnackBar(
            context,
            resident: true,
            icon: const Icon(Icons.wifi_off_rounded),
            title: 'Wi-Fi 已断开',
            content: '请检查网络后重试',
          ),
          style: OhosButtonStyle.tonal,
          child: const Text('常驻通知（带关闭）'),
        ),
        OhosButton(
          onPressed: () => showOhosSnackBar(
            context,
            icon: const Icon(Icons.cloud_done_rounded),
            title: '已同步',
            content: '3 个文件已同步到云端',
          ),
          style: OhosButtonStyle.tonal,
          child: const Text('图标 + 标题 + 描述'),
        ),
        OhosButton(
          onPressed: () => showOhosSnackBar(
            context,
            message: '已删除 1 个文件',
            actionLabel: '撤销',
            onAction: () => showOhosToast(context, '已撤销'),
          ),
          style: OhosButtonStyle.tonal,
          child: const Text('传统 + 撤销'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// TabBar 分割线
// ---------------------------------------------------------------------------

class _TabDividerDemo extends StatefulWidget {
  const _TabDividerDemo();

  @override
  State<_TabDividerDemo> createState() => _TabDividerDemoState();
}

class _TabDividerDemoState extends State<_TabDividerDemo> {
  // 每页一个 controller：`TabBarView` 在切换动画里会同时挂着两页，一份
  // `ScrollController` 只能 attach 一个 `ScrollPosition`，共用一个会在切页瞬间
  // 抛 "ScrollController attached to multiple scroll views"（debug 下红屏闪烁）。
  final List<ScrollController> _scrollers = <ScrollController>[
    ScrollController(),
    ScrollController(),
    ScrollController(),
  ];
  OhosTabBarDividerMode _mode = OhosTabBarDividerMode.followScroll;

  @override
  void dispose() {
    for (final ScrollController scroller in _scrollers) {
      scroller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Column(
      children: <Widget>[
        OhosCard(
          padding: const EdgeInsets.all(10),
          // 这三个是演示自己的切换控件，用库里的 OhosChip：Material 的 ChoiceChip
          // 靠浅色底/浅描边表意，压到 16 级灰阶上整块看不见；OhosChip 在墨屏
          // 已经走「留白 + 1px 实线」，选中的一档再补个对勾，灰阶下也分得清。
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final OhosTabBarDividerMode mode
                    in OhosTabBarDividerMode.values)
                  OhosChip(
                    label: Text(switch (mode) {
                      OhosTabBarDividerMode.visible => '常显',
                      OhosTabBarDividerMode.none => '常隐',
                      OhosTabBarDividerMode.followScroll => '跟手',
                    }),
                    selected: _mode == mode,
                    icon: _mode == mode
                        ? const Icon(Icons.check_rounded)
                        : null,
                    onPressed: () => setState(() => _mode = mode),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        DefaultTabController(
          length: 3,
          child: Column(
            children: <Widget>[
              // 跟手分割线要盯「当前页」的滚动位置：切页后换成那一页的 controller。
              Builder(
                builder: (BuildContext tabContext) {
                  final TabController controller = DefaultTabController.of(
                    tabContext,
                  );
                  return AnimatedBuilder(
                    animation: controller,
                    builder: (BuildContext context, Widget? child) =>
                        OhosTabBar(
                          tabs: const <Widget>[
                            Tab(text: '推荐'),
                            Tab(text: '关注'),
                            Tab(text: '热榜'),
                          ],
                          divider: OhosTabBarDividerOptions(mode: _mode),
                          scrollController:
                              _mode == OhosTabBarDividerMode.followScroll
                              ? _scrollers[controller.index]
                              : null,
                        ),
                  );
                },
              ),
              Container(
                height: 180,
                color:
                    theme.compBackgroundGrayColor ??
                    theme.textPrimaryColor.withValues(alpha: 0.06),
                child: TabBarView(
                  children: <Widget>[
                    _scrollList(0),
                    _scrollList(1),
                    _scrollList(2),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _scrollList(int page) {
    return ListView(
      controller: _scrollers[page],
      padding: const EdgeInsets.all(6),
      children: <Widget>[
        for (int i = 0; i < 20; i++)
          Container(
            height: 56,
            margin: const EdgeInsets.only(bottom: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('第 $page 页 · item $i · 向下滚动观察分割线'),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 颜色选择器
// ---------------------------------------------------------------------------

class _ColorPickerKitDemo extends StatefulWidget {
  const _ColorPickerKitDemo();

  @override
  State<_ColorPickerKitDemo> createState() => _ColorPickerKitDemoState();
}

class _ColorPickerKitDemoState extends State<_ColorPickerKitDemo> {
  Color _color = const Color(0xFF0A59F7);
  final List<Color> _favorites = <Color>[
    const Color(0xFF0A59F7),
    const Color(0xFF27B440),
    const Color(0xFFE84026),
  ];

  static const List<Color> _palette = <Color>[
    Color(0xFF0A59F7),
    Color(0xFF27B440),
    Color(0xFFFF8F1F),
    Color(0xFFE84026),
    Color(0xFFAA2ED1),
    Color(0xFF2CC2C9),
    Color(0xFF8A8A8E),
    Color(0xFF17181A),
    Color(0xFFF7CE00),
    Color(0xFFE55392),
    Color(0xFF7C8DF7),
  ];

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return OhosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              // 当前色块显示的**就是那个色值本身**，和右边那行十六进制同属
              // 数据：量化成灰之后会出现「灰块 + #0a59f7」，自相矛盾。
              InkColorData(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // 色值是 8 位十六进制（`#AARRGGBB`），在 320vp × 1.3 字号下会
              // 超出卡片宽度 —— `Expanded` + 省略号是这类「定宽容器里放变长
              // 文本」的既定写法（见 OhosListTile 的说明）。
              Expanded(
                child: Text(
                  '当前: ${_color.toARGB32().toRadixString(16).padLeft(8, '0')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 色板与收藏夹里的颜色**就是被演示的数据**：取色器报出的
          // `#0a59f7` 必须真的显示成蓝。量化成灰之后，上面的色值与下面的
          // 色块会自相矛盾。
          InkColorData(
            child: OhosColorPicker(
              colors: _palette,
              selectedColor: _color,
              onChanged: (Color c) => setState(() => _color = c),
              tabs: const <OhosColorPickerTab>[
                OhosColorPickerTab.grid,
                OhosColorPickerTab.spectrum,
                OhosColorPickerTab.sliders,
              ],
              favoriteColors: _favorites,
              onFavoritesChanged: (List<Color> c) => setState(
                () => _favorites
                  ..clear()
                  ..addAll(c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 动态模糊标题栏
// ---------------------------------------------------------------------------

class _BlurAppBarDemo extends StatefulWidget {
  const _BlurAppBarDemo();

  @override
  State<_BlurAppBarDemo> createState() => _BlurAppBarDemoState();
}

class _BlurAppBarDemoState extends State<_BlurAppBarDemo> {
  final ScrollController _scroller = ScrollController();

  @override
  void dispose() {
    _scroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return SizedBox(
      height: 300,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: ListView(
                controller: _scroller,
                padding: const EdgeInsets.only(top: 56),
                children: <Widget>[
                  for (int i = 0; i < 24; i++)
                    Container(
                      height: 72,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        // 这些底块是**滚动内容的替身** —— 它们的作用是让
                        // 标题栏滚过去时有东西可模糊，不是在演示品牌色。
                        // 量化后仍是三档明度，模糊效果照样看得见；留原色
                        // 则墨屏上是一串淡蓝条。
                        color: theme.policy
                            .quantize(const Color(0xFF0A59F7))
                            .withValues(alpha: 0.10 + (i % 3) * 0.06),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'content item $i',
                        style: TextStyle(
                          color: theme.textPrimaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: OhosAppBar(
                backgroundColor: Colors.transparent,
                title: const Text('通用模糊标题栏'),
                scrollEffect: const OhosAppBarScrollEffectOptions(
                  effect: OhosAppBarScrollEffectType.commonBlur,
                  blurEffectiveStartOffset: 0,
                  blurEffectiveEndOffset: 60,
                  blurSigma: 10,
                ),
                scrollController: _scroller,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 可展开操作栏
// ---------------------------------------------------------------------------

class _ExpandableActionBarDemo extends StatefulWidget {
  const _ExpandableActionBarDemo();

  @override
  State<_ExpandableActionBarDemo> createState() =>
      _ExpandableActionBarDemoState();
}

class _ExpandableActionBarDemoState extends State<_ExpandableActionBarDemo> {
  bool _expanded = false;
  bool _iconChanged = false;

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Container(
      // 底板跟着主题走：固定浅灰配主题配色的图标按钮，深色主题下会变成
      // 浅灰底 + 近白图标。
      color: theme.compBackgroundGrayColor ?? OhosColors.compBackgroundGray,
      height: 120,
      alignment: Alignment.bottomRight,
      padding: const EdgeInsets.all(12),
      child: OhosActionBar(
        isExpand: _expanded,
        onIsExpandChanged: (bool v) => setState(() => _expanded = v),
        startButtons: <OhosActionBarButton>[
          OhosActionBarButton(
            icon: const Icon(Icons.timer_outlined),
            tooltip: '计时',
            onPressed: () {},
          ),
          OhosActionBarButton(
            icon: const Icon(Icons.mic_none_rounded),
            tooltip: '录音',
            onPressed: () {},
          ),
        ],
        primaryButton: OhosActionBarButton(
          // 官方示例同样是「加号 → 播放」：点一下同时切图标与展开态。
          icon: const Icon(Icons.add_rounded),
          altIcon: const Icon(Icons.play_arrow_rounded),
          tooltip: _iconChanged ? '播放' : '开始',
          onPressed: () => setState(() {
            _expanded = !_expanded;
            _iconChanged = !_iconChanged;
          }),
        ),
        style: OhosActionBarStyle(isPrimaryIconChanged: _iconChanged),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 分层图标
// ---------------------------------------------------------------------------

class _LayeredIconDemo extends StatelessWidget {
  const _LayeredIconDemo();

  @override
  Widget build(BuildContext context) {
    final OhosThemeData theme = OhosTheme.of(context);
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: <Widget>[
        OhosLayeredIcon(
          size: 56,
          background: theme.highlightColor.withValues(alpha: 0.12),
          foreground: Icon(
            Icons.photo_camera_outlined,
            color: theme.highlightColor,
          ),
        ),
        OhosLayeredIcon(
          size: 56,
          // 分层图标的底板与前景**都跟主题走**：这四个是演示「分层」这件事，
          // 不是在演示四个品牌色。量化后仍能看出「描边 + 前景 + 底色」三层，
          // 而留原色会在墨屏上留四个彩点。
          background: theme.policy
              .quantize(const Color(0xFF27B440))
              .withValues(alpha: 0.12),
          foreground: Icon(
            Icons.videocam_outlined,
            color: theme.policy.quantize(const Color(0xFF27B440)),
          ),
        ),
        OhosLayeredIcon(
          size: 56,
          background: theme.policy
              .quantize(const Color(0xFFED6F21))
              .withValues(alpha: 0.12),
          foreground: Icon(
            Icons.music_note_rounded,
            color: theme.policy.quantize(const Color(0xFFED6F21)),
          ),
          borderColor: theme.dividerColor,
        ),
        OhosLayeredIcon(
          size: 56,
          background: theme.policy
              .quantize(const Color(0xFFAA2ED1))
              .withValues(alpha: 0.12),
          foreground: Icon(
            Icons.star_rounded,
            color: theme.policy.quantize(const Color(0xFFAA2ED1)),
          ),
          padding: 8,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 多窗入口
// ---------------------------------------------------------------------------

class _MultiWindowDemo extends StatelessWidget {
  const _MultiWindowDemo();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 18,
      runSpacing: 14,
      children: const <Widget>[
        OhosMultiWindowEntry(
          icon: Icon(Icons.article_outlined),
          subtitle: '文档',
          onTap: _nullVoid,
        ),
        OhosMultiWindowEntry(
          icon: Icon(Icons.calculate_outlined),
          subtitle: '计算器',
        ),
        OhosMultiWindowEntry(
          icon: Icon(Icons.shopping_bag_outlined),
          subtitle: '购物',
          enabled: false,
        ),
      ],
    );
  }
}

void _nullVoid() {}
