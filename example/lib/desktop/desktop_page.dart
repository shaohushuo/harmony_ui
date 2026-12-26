import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble, VertexMode, Vertices;

import '../src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:lunar/lunar.dart' show Lunar;

import '../main.dart' show HomePage;
import '../official/case_frame.dart';
import '../official/catalog.dart';
import '../pages/cockpit_page.dart';
import '../scenes/scene_gallery.dart';
import '../scenes/scene_frame.dart';
import '../theme_switch.dart';
import 'experience.dart';
import 'settings_page.dart';
import 'theme_page.dart';
import 'light_page.dart';

part 'phone_desktop.dart';
part 'wide_desktop.dart';
part 'cockpit_desktop.dart';
part 'desktop_wallpapers.dart';

typedef _HomeIcon =
    Widget Function(
      _App app, {
      bool label,
      bool auto,
      Color? labelColor,
      double? extent,
      Widget? tile,
    });
typedef _Actions = ({
  VoidCallback menu,
  VoidCallback search,
  VoidCallback folder,
  VoidCallback recent,
  VoidCallback appearance,
});
Widget _frosted(Widget child, {double radius = 24}) => OhosLightMaterial(
  borderRadius: BorderRadius.circular(radius),
  level: OhosLightMaterialLevel.regular,
  child: child,
);

typedef _App = ({
  String name,
  String page,
  IconData icon,
  Color color,
  WidgetBuilder builder,
});

_App _category(String name, String page, IconData icon, int color) => (
  name: name,
  page: page,
  icon: icon,
  color: Color(color),
  builder: HomePage.categories.firstWhere((c) => c.title == page).builder,
);

final _apps = <_App>[
  (
    name: '完整画廊',
    page: '完整画廊',
    icon: Icons.grid_view_rounded,
    color: const Color(0xff2162f4),
    builder: (_) => const HomePage(),
  ),
  _category('场景演示', '场景演示', Icons.layers_rounded, 0xff00a5ad),
  _category('动效中心', '动效与转场', Icons.motion_photos_on_rounded, 0xff8152ea),
  (
    name: '沉浸光感',
    page: '沉浸光感',
    icon: Icons.auto_awesome_rounded,
    color: const Color(0xfff07235),
    builder: (_) => const LightPage(),
  ),
  _category('官方控件', '官方案例', Icons.widgets_rounded, 0xff1685e5),
  _category('图标库', '图标库', Icons.interests_rounded, 0xffdc4279),
  _category('自适应布局', '手机与电脑', Icons.devices_rounded, 0xff12b844),
  (
    name: '主题中心',
    page: '主题中心',
    icon: Icons.palette_rounded,
    color: const Color(0xff15996b),
    builder: (_) => const ThemePage(),
  ),
  (
    name: '体验设置',
    page: '体验设置',
    icon: Icons.settings_rounded,
    color: const Color(0xff536582),
    builder: (_) => const SettingsPage(),
  ),
];
final _scenes = <_App>[
  for (final (index, s) in SceneGallery.scenes.indexed)
    (
      name: s.title,
      page: s.title,
      icon: s.icon,
      color: _apps[index].color,
      builder: (_) => s.body,
    ),
];
final _all = <_App>[
  ..._apps,
  ..._scenes,
  for (final c in HomePage.categories.where(
    (c) => !_apps.any((a) => a.page == c.title),
  ))
    (
      name: c.title,
      page: c.title,
      icon: c.icon,
      color: const Color(0xff3562b4),
      builder: c.builder,
    ),
  for (final c in officialCases)
    (
      name: c.label,
      page: c.slug,
      icon: Icons.widgets_outlined,
      color: const Color(0xff157f91),
      builder: (_) => OfficialDetail(c),
    ),
];

class DesktopPage extends StatefulWidget {
  const DesktopPage({super.key, this.homeSignal});
  final Listenable? homeSignal;
  @override
  State<DesktopPage> createState() => _DesktopState();
}

class _Task {
  _Task(this.app, this.origin, this.onTop) {
    observer = ExampleObserver((name) {
      page = name;
      onTop(name);
    });
  }
  final _App app;
  final ValueChanged<String> onTop;
  late final ExampleObserver observer;
  final nav = GlobalKey<NavigatorState>();
  final hero = MaterialApp.createMaterialHeroController();
  late String page = app.page;
  Rect? origin;
}

class _DesktopState extends State<DesktopPage> {
  final _screen = GlobalKey();
  final _pages = PageController();
  final _tasks = <_Task>[];
  _Task? _front;
  FocusNode? _tvFocus;
  int _index = 0;
  bool _window = false;
  Offset _offset = Offset.zero;
  bool _parked = false;
  double _pull = 0;
  bool _searchOpen = false;
  bool _compactCard = false;
  @override
  void initState() {
    super.initState();
    widget.homeSignal?.addListener(_returnToDesktop);
  }

  @override
  void didUpdateWidget(DesktopPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.homeSignal != widget.homeSignal) {
      oldWidget.homeSignal?.removeListener(_returnToDesktop);
      widget.homeSignal?.addListener(_returnToDesktop);
    }
  }

  void _returnToDesktop() {
    Navigator.of(context).popUntil((r) => r.isFirst);
    _home();
  }

  @override
  void dispose() {
    widget.homeSignal?.removeListener(_returnToDesktop);
    _pages.dispose();
    super.dispose();
  }

  void _report(String page) => Experience.of(context).page(page);
  void _home() {
    FocusScope.of(context).unfocus();
    setState(() => _front = null);
    // Wait for ExcludeFocus to re-enable the desktop before restoring D-pad navigation.
    final previous = _tvFocus;
    if (previous != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _front == null &&
            previous.context != null &&
            previous.canRequestFocus) {
          previous.requestFocus();
        }
      });
    }
    _report('体验桌面');
  }

  void _open(_App app, [BuildContext? icon]) {
    final device = Experience.of(context).deviceOf(context);
    if (device == 'tv' && _front == null) {
      _tvFocus = FocusManager.instance.primaryFocus;
    }
    if (device == 'car' && !_parked && app.page != '智能座舱') return;
    final box = icon?.findRenderObject() as RenderBox?;
    final screen = _screen.currentContext?.findRenderObject();
    final origin = box == null
        ? null
        : Rect.fromCenter(
            center: box.localToGlobal(
              box.size.center(Offset.zero),
              ancestor: screen,
            ),
            width: 56,
            height: 56,
          );
    final task =
        _tasks.where((task) => task.app.page == app.page).firstOrNull ??
        _Task(app, origin, (name) {
          if (mounted && _front?.app.page == app.page) _report(name);
        });
    task.origin = origin;
    FocusScope.of(context).unfocus();
    setState(() {
      _tasks.remove(task);
      _tasks.add(task);
      _front = task;
    });
    _report(task.page);
  }

  Future<void> _back() async {
    final task = _front;
    if (task == null) return;
    final handled = await task.nav.currentState?.maybePop();
    if (mounted && task == _front && handled != true) _home();
  }

  void _go(int index) {
    if (!_pages.hasClients) return;
    if (!OhosMotion.enabledOf(context)) {
      _pages.jumpToPage(index);
      return;
    }
    _pages.animateToPage(
      index,
      duration: OhosMotion.duration(context, OhosMotion.complex),
      curve: OhosMotion.responsive,
    );
  }

  Future<void> _panel(
    String title, {
    List<_App>? apps,
    bool recent = false,
    bool search = false,
  }) async {
    var query = '';
    final result = await showModalBottomSheet<_App>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      sheetAnimationStyle: OhosMotion.overlay(context),
      backgroundColor: OhosTheme.of(context).backgroundColor,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) {
          final choices = recent
              ? _tasks.reversed.map((t) => t.app).toList()
              : (apps ?? _all)
                    .where(
                      (a) => '${a.name} ${a.page}'.toLowerCase().contains(
                        query.toLowerCase(),
                      ),
                    )
                    .toList();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: FractionallySizedBox(
              heightFactor: recent ? .6 : .82,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: OhosTheme.of(ctx).typography.titleMedium,
                          ),
                        ),
                        IconButton(
                          tooltip: '关闭',
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    if (!recent)
                      OhosSearchBar(
                        autofocus: search,
                        hintText: '搜索应用、场景或控件',
                        onChanged: (s) => refresh(() => query = s.trim()),
                      ),
                    const SizedBox(height: 12),
                    if (choices.isEmpty) Text(recent ? '暂无运行中的应用' : '没有匹配的结果'),
                    Expanded(
                      child: recent
                          ? ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: choices.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (_, i) {
                                final a = choices[i];
                                return SizedBox(
                                  width: 178,
                                  child: OhosCard(
                                    onTap: () => Navigator.pop(ctx, a),
                                    child: Column(
                                      children: [
                                        Align(
                                          alignment:
                                              AlignmentDirectional.topEnd,
                                          child: IconButton(
                                            tooltip: '关闭${a.name}',
                                            onPressed: () {
                                              if (_front?.app == a) _home();
                                              setState(
                                                () => _tasks.removeWhere(
                                                  (t) => t.app == a,
                                                ),
                                              );
                                              refresh(() {});
                                            },
                                            icon: const Icon(Icons.close),
                                          ),
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: FittedBox(child: _Glyph(a)),
                                          ),
                                        ),
                                        Text(
                                          a.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            )
                          : ListView.builder(
                              itemCount: choices.length,
                              itemBuilder: (_, i) {
                                final a = choices[i];
                                return OhosListTile(
                                  leading: Icon(
                                    a.icon,
                                    color: OhosTheme.of(ctx).highlightColor,
                                  ),
                                  title: Text(a.name),
                                  onTap: () => Navigator.pop(ctx, a),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (mounted && result != null) _open(result);
  }

  Widget _icon(
    _App app, {
    bool large = false,
    bool auto = false,
    Color? labelColor,
    Widget? tile,
    double? extent,
    bool label = true,
  }) {
    final theme = OhosTheme.of(context);
    final fg =
        labelColor ??
        (theme.usesOutlines ? theme.textPrimaryColor : Colors.white);
    return Builder(
      builder: (anchor) => _Button(
        key: ValueKey('app-${app.page}'),
        label: app.name,
        auto: auto,
        onPressed: () => _open(app, anchor),
        onLong: Experience.of(context).deviceOf(context) == 'car' && !_parked
            ? null
            : () async {
                final action = await showOhosMenu<int>(
                  context: anchor,
                  anchor: anchor,
                  items: [
                    OhosMenuItem(label: '打开${app.name}', value: 0),
                    const OhosMenuItem(label: '全部功能', value: 1),
                    const OhosMenuItem(label: '最近任务', value: 2),
                  ],
                );
                if (!mounted || !anchor.mounted || action == null) return;
                if (action == 0) {
                  _open(app, anchor);
                } else if (action == 1) {
                  _panel('全部功能');
                } else {
                  _panel('最近任务', recent: true);
                }
              },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            tile ?? _Glyph(app, size: extent ?? (large ? 70 : 56)),
            if (label) const SizedBox(height: 6),
            if (label)
              Text(
                app.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: large ? 16 : 13,
                  fontWeight: FontWeight.w500,
                  color: fg,
                  shadows: labelColor == null && theme.policy.allowsShadow
                      ? const [Shadow(blurRadius: 5, color: Color(0xaa0b2447))]
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _grid(List<_App> apps, int columns, bool large) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return GridView.builder(
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: (large ? 108 : 91) + 17 * (scale - 1).clamp(0, 3),
      ),
      itemCount: apps.length,
      itemBuilder: (_, i) => _icon(apps[i], large: large),
    );
  }

  Widget _desktop(BuildContext context, BoxConstraints size, String device) {
    final wide = size.maxWidth >= 640;
    final large = wide && size.maxHeight >= 530;
    final actions = (
      menu: () {
        _panel('全部功能');
      },
      search: () {
        _panel('全局搜索', search: true);
      },
      folder: () {
        _panel('应用文件夹', apps: _scenes);
      },
      recent: () {
        _panel('最近任务', recent: true);
      },
      appearance: () {
        galleryTheme.toggle();
      },
    );
    if (device == 'car') {
      return _CockpitHome(
        parked: _parked,
        icon: _icon,
        actions: actions,
        onToggle: () {
          FocusScope.of(context).unfocus();
          setState(() {
            _parked = !_parked;
            _front = null;
          });
          _report('体验桌面');
        },
      );
    }
    if (device == 'tablet' || device == 'tv') {
      return _WideHome(
        tv: device == 'tv',
        icon: _icon,
        actions: actions,
        open: _open,
        recent: _tasks.reversed.map((task) => task.app).toList(),
      );
    }
    final pc = device == 'pc';
    final phone =
        (device == 'fold' && size.maxWidth >= 300 && size.maxHeight >= 440) ||
        (device == 'phone' &&
            !wide &&
            size.maxWidth >= 300 &&
            size.maxHeight >= 560 &&
            size.maxHeight > size.maxWidth * 1.35);
    final shortFold = phone && size.maxHeight < 575;
    final phoneWidth = math.min(
      size.maxWidth,
      math.min(690.0, size.maxHeight * .92),
    );
    final compact = !phone && size.maxHeight < 615;
    final unit = (size.maxWidth * .15).clamp(
      44.0,
      (size.maxHeight * .084).clamp(44.0, 78.0),
    );
    final theme = OhosTheme.of(context);
    final fg = theme.usesOutlines ? theme.textPrimaryColor : Colors.white;
    final columns = wide
        ? (size.maxWidth > 1000 ? 6 : 4)
        : size.maxWidth < 285
        ? 2
        : 3;
    final shortcuts = <(String, IconData, VoidCallback)>[
      ('全部功能', Icons.apps_rounded, actions.menu),
      ('全局搜索', Icons.search_rounded, actions.search),
      ('应用文件夹', Icons.folder_copy_rounded, actions.folder),
      ('最近任务', Icons.filter_none_rounded, actions.recent),
      if (size.maxWidth > 315)
        (
          '切换外观',
          theme.isDark ? Icons.light_mode : Icons.dark_mode,
          actions.appearance,
        ),
    ];
    return Stack(
      children: [
        Positioned.fill(
          child: _Wallpaper(
            dark: theme.isDark,
            ink: theme.usesOutlines,
            phone: phone,
          ),
        ),
        SafeArea(
          child: Center(
            child: SizedBox(
              width: phone ? phoneWidth : size.maxWidth,
              child: Column(
                children: [
                  if (!compact)
                    Padding(
                      padding: EdgeInsets.only(
                        top: shortFold
                            ? 4
                            : phone
                            ? size.maxHeight * .055
                            : large
                            ? 24
                            : 14,
                        bottom: phone ? 0 : 12,
                      ),
                      child: _Button(
                        label: '切换服务卡片',
                        onPressed: () =>
                            setState(() => _compactCard = !_compactCard),
                        child: SizedBox(
                          height: shortFold ? 72 : null,
                          child: _Clock(
                            color: fg,
                            compact: _compactCard,
                            phone: phone,
                            large: large,
                          ),
                        ),
                      ),
                    ),
                  if (!compact && !phone)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: _Button(
                          label: '搜索桌面',
                          onPressed: () => _panel('全局搜索', search: true),
                          child: Container(
                            height: 38,
                            decoration: BoxDecoration(
                              color: theme.usesOutlines
                                  ? theme.cardColor
                                  : Colors.white.withValues(alpha: .18),
                              border: Border.all(
                                color: theme.usesOutlines ? fg : Colors.white38,
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search, size: 18, color: fg),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    '搜索应用与控件',
                                    style: TextStyle(color: fg, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    height: phone
                        ? 0
                        : compact
                        ? 6
                        : large
                        ? 32
                        : 20,
                  ),
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (n) {
                        if (n is ScrollStartNotification) _pull = 0;
                        if (!_searchOpen &&
                            n is OverscrollNotification &&
                            n.dragDetails != null &&
                            n.metrics.axis == Axis.vertical &&
                            n.overscroll < 0 &&
                            ModalRoute.of(context)?.isCurrent == true) {
                          _pull -= n.overscroll;
                          if (_pull > 60) {
                            _searchOpen = true;
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                _panel(
                                  '全局搜索',
                                  search: true,
                                ).whenComplete(() => _searchOpen = false);
                              }
                            });
                          }
                        }
                        return false;
                      },
                      child: PageView(
                        controller: _pages,
                        onPageChanged: (i) => setState(() => _index = i),
                        physics: OhosScrollPhysics.maybeOf(context),
                        children: [
                          if (phone)
                            _PhoneApps(icon: _icon, unit: unit)
                          else
                            _grid(_apps, columns, large),
                          _grid(_scenes, phone ? 4 : columns, large),
                        ],
                      ),
                    ),
                  ),
                  if (!phone && size.maxHeight >= 760 && size.maxWidth >= 315)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 470),
                        child: _Button(
                          label: '打开沿岸相册',
                          onPressed: () => _open(_scenes[1]),
                          child: Container(
                            height: 96,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.usesOutlines
                                  ? theme.cardColor
                                  : Colors.white.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: theme.usesOutlines ? fg : Colors.white24,
                              ),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: const SizedBox.square(
                                    dimension: 74,
                                    child: ScenePhoto(0, label: '灯塔'),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '沿岸相册',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: fg,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '今日精选  ·  礁岛灯塔',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: fg,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right, color: fg),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ...[
                    SizedBox(
                      height: shortFold
                          ? 44
                          : phone
                          ? unit * 1.06
                          : compact
                          ? 32
                          : 42,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (phone)
                            IconButton(
                              tooltip: '全部功能',
                              onPressed: () => _panel('全部功能'),
                              icon: Icon(
                                Icons.apps_rounded,
                                size: 18,
                                color: fg,
                              ),
                            ),
                          for (final i in [0, 1])
                            _Button(
                              label: i == 0 ? '桌面应用' : '场景应用',
                              onPressed: () => _go(i),
                              child: Center(
                                child: AnimatedContainer(
                                  duration: OhosMotion.duration(
                                    context,
                                    OhosMotion.local,
                                  ),
                                  margin: const EdgeInsets.all(6),
                                  height: 6,
                                  width: i == _index ? 18 : 6,
                                  decoration: BoxDecoration(
                                    color: i == _index
                                        ? fg
                                        : fg.withValues(alpha: .5),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                            ),
                          if (phone)
                            IconButton(
                              tooltip: '切换外观',
                              onPressed: () => galleryTheme.toggle(),
                              icon: Icon(
                                theme.isDark
                                    ? Icons.light_mode
                                    : Icons.dark_mode,
                                size: 16,
                                color: fg,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (phone)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          phoneWidth * .04,
                          0,
                          phoneWidth * .04,
                          shortFold ? 6 : unit * .45,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Tooltip(
                              message: '自适应布局',
                              child: _icon(
                                _apps[6],
                                extent: unit,
                                label: false,
                              ),
                            ),
                            for (final (name, slot, fallback, action)
                                in <(String, int, IconData, VoidCallback)>[
                                  (
                                    '最近任务',
                                    3,
                                    Icons.filter_none,
                                    () => _panel('最近任务', recent: true),
                                  ),
                                  (
                                    '全局搜索',
                                    5,
                                    Icons.search,
                                    () => _panel('全局搜索', search: true),
                                  ),
                                  (
                                    '应用文件夹',
                                    1,
                                    Icons.folder,
                                    () => _panel('应用文件夹', apps: _scenes),
                                  ),
                                ])
                              Tooltip(
                                message: name,
                                child: _Button(
                                  label: name,
                                  onPressed: action,
                                  child: _SystemGlyph(slot, unit, fallback),
                                ),
                              ),
                          ],
                        ),
                      )
                    else if (!pc)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 330),
                          child: _frosted(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final (title, icon, tap) in shortcuts)
                                  Flexible(
                                    child: IconButton(
                                      tooltip: title,
                                      onPressed: tap,
                                      icon: Icon(
                                        icon,
                                        color: theme.textPrimaryColor,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (pc)
          Positioned(
            top: 4,
            right: 12,
            child: SafeArea(
              child: PopupMenuButton<int>(
                tooltip: '桌面菜单',
                icon: Icon(Icons.more_horiz, color: fg),
                onSelected: (i) => shortcuts[i].$3(),
                itemBuilder: (_) => [
                  for (final (i, entry) in shortcuts.indexed)
                    PopupMenuItem(value: i, child: Text(entry.$1)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _task(_Task task, Size size, bool pc) {
    final blocked =
        Experience.of(context).deviceOf(context) == 'car' &&
        !_parked &&
        task.app.page != '智能座舱';
    final active = !blocked && task == _front;
    final windowed = pc && _window && size.width > 720 && size.height > 400;
    final width = windowed ? size.width * .76 : size.width;
    final height = windowed ? size.height * .82 : size.height;
    final left = windowed ? _offset.dx.clamp(0.0, size.width - width) : 0.0;
    final top = windowed ? _offset.dy.clamp(0.0, size.height - height) : 0.0;
    final target = Rect.fromLTWH(left, top, width, height);
    final source =
        task.origin ??
        Rect.fromCenter(
          center: size.center(Offset.zero),
          width: 56,
          height: 56,
        );
    final theme = OhosTheme.of(context);
    final time = OhosMotion.duration(context, OhosMotion.page);
    final app = Column(
      children: [
        if (pc)
          Material(
            color: theme.cardColor,
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanUpdate: windowed
                        ? (e) => setState(
                            () => _offset = Offset(left, top) + e.delta,
                          )
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        task.app.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '最小化',
                  onPressed: _home,
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  tooltip: '切换窗口大小',
                  onPressed: () => setState(() {
                    _window = !_window;
                    _offset = const Offset(64, 44);
                  }),
                  icon: const Icon(Icons.crop_square),
                ),
                IconButton(
                  tooltip: '关闭应用',
                  onPressed: () {
                    _home();
                    setState(() => _tasks.remove(task));
                  },
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        Expanded(
          child: OhosOverlayScope(
            child: ScaffoldMessenger(
              child: HeroControllerScope(
                controller: task.hero,
                child: Navigator(
                  key: task.nav,
                  observers: [task.observer],
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    settings: RouteSettings(name: task.app.page),
                    pageBuilder: (_, _, _) => PopScope(
                      canPop: false,
                      onPopInvokedWithResult: (popped, _) {
                        if (!popped && _front == task) _home();
                      },
                      child: Builder(
                        builder: (context) {
                          if (task.app.page == '智能座舱' &&
                              Experience.of(context).deviceOf(context) ==
                                  'car' &&
                              !_parked) {
                            return OhosCockpitScope(
                              data: OhosCockpitData(
                                travel: OhosTravelState.moving,
                                seat: OhosCockpitSeat.driver,
                                approvedActions: {'home', 'play', 'next'},
                              ),
                              child: const CockpitRadio(),
                            );
                          }
                          return task.app.builder(context);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!pc)
          Material(
            color: theme.cardColor,
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: '后退',
                    onPressed: _back,
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 17,
                    ),
                  ),
                  IconButton(
                    tooltip: '返回桌面',
                    onPressed: _home,
                    icon: const Icon(Icons.horizontal_rule_rounded, size: 34),
                  ),
                  if (Experience.of(context).deviceOf(context) != 'car' ||
                      _parked)
                    IconButton(
                      tooltip: '最近任务',
                      onPressed: () => _panel('最近任务', recent: true),
                      icon: const Icon(Icons.filter_none, size: 17),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
    return Positioned.fill(
      key: ObjectKey(task),
      child: TweenAnimationBuilder<double>(
        duration: time,
        tween: Tween(begin: time == Duration.zero ? 1 : 0, end: active ? 1 : 0),
        curve: OhosMotion.responsive,
        builder: (_, progress, child) {
          final t = time == Duration.zero ? (active ? 1.0 : 0.0) : progress;
          final rect = Rect.lerp(source, target, t)!;
          return Offstage(
            offstage: blocked || (!active && t == 0),
            child: IgnorePointer(
              ignoring: !active || t < 1,
              child: Transform(
                alignment: Alignment.topLeft,
                transform: Matrix4.identity()
                  ..setEntry(0, 0, rect.width / width)
                  ..setEntry(1, 1, rect.height / height)
                  ..setEntry(0, 3, rect.left)
                  ..setEntry(1, 3, rect.top),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        lerpDouble(90, windowed ? 20 : 0, t)!,
                      ),
                      child: ColoredBox(
                        color: task.app.color,
                        child: Opacity(
                          opacity: const Interval(.1, .95).transform(t),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        child: ExcludeFocus(
          excluding: !active,
          child: TickerMode(
            enabled: active,
            child: ColoredBox(color: theme.backgroundColor, child: app),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = Experience.of(context).deviceOf(context);
    if (OhosDeviceScope.isCockpitOf(context)) return const CockpitPage();
    final pc = device == 'pc';
    final locked = device == 'car' && !_parked;
    final hidden =
        _front != null &&
        !(pc && _window) &&
        (!locked || _front?.app.page == '智能座舱');
    return PopScope(
      canPop: _front == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: OhosFoldLayout(
        child: Material(
          child: LayoutBuilder(
            builder: (context, size) {
              return Stack(
                key: _screen,
                fit: StackFit.expand,
                children: [
                  ExcludeFocus(
                    excluding: hidden,
                    child: IgnorePointer(
                      ignoring: hidden,
                      child: ExcludeSemantics(
                        excluding: hidden,
                        child: _desktop(context, size, device),
                      ),
                    ),
                  ),
                  for (final t in _tasks) _task(t, size.biggest, pc),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph(this.app, {this.size = 56});
  final _App app;
  final double size;
  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final ink = theme.usesOutlines;
    final slot = _systemIcons[app.page];
    if (!ink && slot != null) return _SystemGlyph(slot, size, app.icon);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .29),
        color: ink ? theme.cardColor : null,
        border: Border.all(
          color: ink ? theme.textPrimaryColor : Colors.white38,
        ),
        gradient: ink
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(app.color, Colors.white, .37)!,
                  app.color,
                  Color.lerp(app.color, Colors.black, .14)!,
                ],
              ),
        boxShadow: theme.policy.allowsShadow
            ? const [
                BoxShadow(
                  color: Color(0x40132c56),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Icon(
        app.icon,
        size: size * .57,
        color: ink ? theme.textPrimaryColor : Colors.white,
      ),
    );
  }
}

class _Button extends StatefulWidget {
  const _Button({
    super.key,
    required this.label,
    required this.onPressed,
    required this.child,
    this.auto = false,
    this.onLong,
  });
  final String label;
  final VoidCallback onPressed;
  final VoidCallback? onLong;
  final Widget child;
  final bool auto;
  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button> {
  bool _held = false, _focus = false;
  @override
  Widget build(BuildContext context) {
    final duration = OhosMotion.duration(context, OhosMotion.small);
    return Semantics(
      button: true,
      label: widget.label,
      onTap: widget.onPressed,
      onLongPress: widget.onLong,
      child: FocusableActionDetector(
        autofocus: widget.auto,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (_) => setState(() => _held = true),
          onTapCancel: () => setState(() => _held = false),
          onTapUp: (_) => setState(() => _held = false),
          onTap: widget.onPressed,
          onLongPress: widget.onLong == null
              ? null
              : () {
                  setState(() => _held = false);
                  widget.onLong!();
                },
          child: AnimatedScale(
            scale: duration == Duration.zero
                ? 1
                : _held
                ? .90
                : _focus
                ? 1.06
                : 1,
            duration: duration,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: _focus
                    ? Border.all(
                        width: 2,
                        color: OhosTheme.of(context).usesOutlines
                            ? OhosTheme.of(context).textPrimaryColor
                            : Colors.white,
                      )
                    : null,
              ),
              child: ExcludeSemantics(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

class _Clock extends StatefulWidget {
  const _Clock({
    required this.color,
    required this.compact,
    required this.phone,
    required this.large,
  });
  final Color color;
  final bool compact, large, phone;
  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 15), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final lunar = widget.phone ? Lunar.fromDate(now) : null;
    String two(int n) => n.toString().padLeft(2, '0');
    return SizedBox(
      height: widget.phone
          ? 128
          : widget.large
          ? 134
          : 108,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: OhosTransitionSwitcher(
            child: Column(
              key: ValueKey(widget.compact),
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.compact
                      ? '42  /  8'
                      : '${two(now.hour)}:${two(now.minute)}',
                  style: TextStyle(
                    color: widget.color,
                    fontSize: widget.phone
                        ? 88
                        : widget.large
                        ? 76
                        : 58,
                    fontWeight: widget.phone
                        ? FontWeight.w800
                        : FontWeight.w300,
                    letterSpacing: -2,
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.compact
                      ? '官方控件     ·     应用场景'
                      : '${now.month}月${now.day}日 星期${"一二三四五六日"[now.weekday - 1]}'
                            '${lunar == null ? "" : "   ${lunar.getMonthInChinese()}月${lunar.getDayInChinese()}"}',
                  style: TextStyle(
                    color: widget.color,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    shadows:
                        widget.phone &&
                            OhosTheme.of(context).policy.allowsShadow
                        ? const [
                            Shadow(color: Color(0xaa174174), blurRadius: 5),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Wallpaper extends StatelessWidget {
  const _Wallpaper({
    required this.dark,
    required this.ink,
    required this.phone,
  });
  final bool dark, ink, phone;
  @override
  Widget build(BuildContext context) {
    if (ink) return ColoredBox(color: OhosTheme.of(context).backgroundColor);
    if (phone) {
      return RepaintBoundary(child: CustomPaint(painter: _Glass(dark)));
    }
    return AnimatedContainer(
      duration: OhosMotion.duration(context, OhosMotion.page),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff081725), Color(0xff23366b), Color(0xff111634)]
              : const [Color(0xff1449a1), Color(0xff4287bf), Color(0xff155387)],
        ),
      ),
      child: CustomPaint(painter: _Waves(dark)),
    );
  }
}

class _Waves extends CustomPainter {
  const _Waves(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    for (final (i, color) in const [
      0xff5fe1e5,
      0xff5887f9,
      0xff5154cb,
      0xff033e83,
      0xff091e54,
    ].indexed) {
      final y = h * (.16 + .105 * i);
      final path = Path()
        ..moveTo(0, y + .24 * h)
        ..cubicTo(w * .46, y + .35 * h, w * .55, y - .14 * h, w, y)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(color).withValues(alpha: dark ? .34 : .86),
              Color(color).withValues(alpha: dark ? .10 : .48),
            ],
          ).createShader(Rect.fromLTWH(0, y, w, h * .5)),
      );
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00133570), Color(0x44143773), Color(0x77122850)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_Waves oldDelegate) => oldDelegate.dark != dark;
}
