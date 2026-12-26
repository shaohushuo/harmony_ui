import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:harmony_icons/harmony_icons.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../theme_switch.dart';

/// 华为《沉浸光感典型场景》中的两个 NavDestination 共用一个悬浮栏。
/// 使用同一条滚动轴定位分类，避免吸顶瞬间复制组件、丢失横向位置或抢手势。
class ImmersiveSample extends StatefulWidget {
  const ImmersiveSample({super.key, this.game = false});
  final bool game;

  @override
  State<ImmersiveSample> createState() => _ImmersiveSampleState();
}

class _ImmersiveSampleState extends State<ImmersiveSample> {
  late int tab = widget.game ? 1 : 0;
  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    return Scaffold(
      backgroundColor: theme.cardColor,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Stack(
              fit: StackFit.expand,
              children: [
                IndexedStack(
                  index: tab,
                  children: [
                    const _Feed(game: false),
                    const _Feed(game: true),
                    // 原示例后两个 TabContent 为空。这里提供示例切换及退出途径。
                    _Extras(apps: true, select: select),
                    _Extras(apps: false, select: select),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OhosNavigationBar(
                      type: OhosNavigationBarType.float,
                      iconSize: 22,
                      currentIndex: tab,
                      onDestinationSelected: select,
                      backgroundColor: theme.cardColor,
                      destinations: const [
                        OhosNavigationDestination(
                          icon: Icon(Icons.explore_outlined),
                          label: '探索',
                        ),
                        OhosNavigationDestination(
                          icon: Icon(Icons.sports_esports_outlined),
                          label: '游戏',
                        ),
                        OhosNavigationDestination(
                          icon: Icon(OhosIcons.grid),
                          label: '应用',
                        ),
                        OhosNavigationDestination(
                          icon: Icon(OhosIcons.gearshape),
                          label: '元服务',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void select(int next) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => tab = next);
  }
}

class _Extras extends StatelessWidget {
  const _Extras({required this.apps, required this.select});
  final bool apps;
  final ValueChanged<int> select;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
    children: [
      Row(
        children: [
          BackButton(onPressed: () => Navigator.maybePop(context)),
          Expanded(
            child: Text(
              apps ? '应用' : '元服务',
              style: OhosTheme.of(context).typography.titleLarge,
            ),
          ),
          const ThemeSwitchButton(),
        ],
      ),
      if (apps) ...[
        OhosListTile(
          title: const Text('探索 · 搜索框随滚动收起'),
          onTap: () => select(0),
        ),
        OhosListTile(title: const Text('游戏 · 分类移入标题栏'), onTap: () => select(1)),
      ] else ...[
        const Text(
          '封面摄影\nWonderfull Nusa Penida\nDini Rosyadah Tridya · CC BY-SA 4.0',
        ),
        const SizedBox(height: 24),
        OhosButton(
          onPressed: () => Navigator.maybePop(context),
          child: const Text('返回官方案例'),
        ),
      ],
    ],
  );
}

const _categories = ['策略', '动作', '竞技', '射击', '卡牌', '体育', '休闲', '音乐'];
const _rows = [
  ('探索发现', Icons.explore_outlined),
  ('热门推荐', Icons.local_fire_department_outlined),
  ('每日更新', OhosIcons.picture),
  ('限时活动', OhosIcons.timer),
  ('精选专题', OhosIcons.star_fill),
  ('排行榜', Icons.local_fire_department),
  ('经典必玩', OhosIcons.heart),
  ('独家首发', OhosIcons.circle_dashed),
  ('人气飙升', OhosIcons.flag),
  ('新品上线', Icons.refresh_rounded),
  ('好评如潮', OhosIcons.hand_thumbsdown),
  ('为你推荐', OhosIcons.star_fill),
];

class _Feed extends StatefulWidget {
  const _Feed({required this.game});
  final bool game;

  @override
  State<_Feed> createState() => _FeedState();
}

class _FeedState extends State<_Feed> {
  final scroll = ScrollController();
  final query = TextEditingController();
  final focus = FocusNode();
  int category = 0;
  bool searching = false;

  @override
  void dispose() {
    scroll.dispose();
    query.dispose();
    focus.dispose();
    super.dispose();
  }

  void search(String value) {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {});
  }

  Widget _search({bool cancel = false}) => OhosSearchBar(
    controller: query,
    focusNode: focus,
    hintText: widget.game ? '搜索游戏' : '探索探索',
    floating: true,
    searchButtonText: cancel ? null : '搜索',
    onChanged: search,
    onSubmitted: (value) {
      focus.unfocus();
      search(value);
    },
    onCancel: cancel
        ? () {
            query.clear();
            search('');
            setState(() => searching = false);
          }
        : null,
  );

  Widget _title(BuildContext context) {
    final theme = OhosTheme.of(context);
    if (searching) return _search(cancel: true);
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.game ? '游戏' : '探索',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: theme.textPrimaryColor,
            ),
          ),
        ),
        if (!widget.game)
          SizedBox(
            width: math.min(
              220.0,
              math.max(
                0.0,
                math.min(MediaQuery.sizeOf(context).width, 720) -
                    40 -
                    MediaQuery.textScalerOf(context).scale(60),
              ),
            ),
            child: _search(),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final game = widget.game;
    final filtered = _rows
        .where((e) => e.$1.contains(query.text.trim()))
        .toList();
    final color = theme.usesOutlines
        ? theme.textPrimaryColor
        : Color(game ? 0xffff6d00 : 0xff007dff);
    const banner = 180.0;
    const chipHeight = 60.0;
    const gameInset = 8.0;
    const gameTravel = banner + gameInset + chipHeight;
    final items = ListView(
      key: PageStorageKey(game ? 'game-feed' : 'explore-feed'),
      controller: scroll,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        game ? 16 : 0,
        game ? 68 : 110,
        game ? 16 : 0,
        100 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/official/penida.jpg',
            fit: BoxFit.cover,
            height: banner,
            semanticLabel: '佩尼达岛海岸',
            alignment: const Alignment(0, -.15),
          ),
        ),
        if (game) const SizedBox(height: chipHeight + 8),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('没有匹配内容')),
          ),
        for (final row in filtered) ...[
          OhosPressFeedback(
            onTap: () =>
                showOhosToast(context, '${_categories[category]} · ${row.$1}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Icon(row.$2, size: 36, color: color),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      row.$1,
                      style: TextStyle(
                        fontSize: 16,
                        color: theme.textPrimaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (game)
            Padding(
              padding: const EdgeInsets.only(left: 72, right: 20),
              child: SizedBox(
                height: 5,
                child: ColoredBox(
                  color: theme.usesOutlines || theme.isDark
                      ? theme.dividerColor
                      : const Color(0xffe0e0e0),
                ),
              ),
            ),
        ],
      ],
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: items,
        ),
        AnimatedBuilder(
          animation: scroll,
          child: _Classify(
            index: category,
            onSelect: (i) => setState(() => category = i),
          ),
          builder: (context, strip) {
            final offset = scroll.hasClients ? scroll.offset : 0.0;
            final collapse = offset.clamp(0.0, 50.0);
            final height = game ? 60.0 : 110.0 - collapse;
            final position = game
                ? math.max(0.0, gameTravel - offset)
                : height - chipHeight;
            final docked = game && position < chipHeight;
            final hide = game ? docked : collapse >= 50;
            final extra = theme.policy.allowsBlur ? 32.0 : 0.0;
            return Stack(
              children: [
                if (offset > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: height + extra,
                    child: IgnorePointer(
                      child: OhosLightMaterial(
                        gradientFade: OhosLightFade.bottom,
                        gradientExtent: extra,
                        showShadow: false,
                        level: OhosLightMaterialLevel.regular,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                if (!hide || searching)
                  Positioned(
                    top: game ? 0 : -collapse,
                    left: 20,
                    right: 20,
                    height: game ? 60 : 50,
                    child: Opacity(
                      opacity: game ? 1 : 1 - collapse / 50,
                      child: _title(context),
                    ),
                  ),
                if (!searching)
                  Positioned(
                    key: const ValueKey('classification'),
                    top: position,
                    left: game ? 16 : 20,
                    right: docked ? 68 : 0,
                    height: chipHeight,
                    child: strip!,
                  ),
                if (game && !searching)
                  Positioned(
                    top: 10,
                    right: 20,
                    child: OhosLightMaterial(
                      borderRadius: BorderRadius.circular(20),
                      showShadow: false,
                      palette: OhosLightPalette(
                        surfaceTint: theme.isDark
                            ? theme.cardColor
                            : const Color(0xffd3d3d3),
                        glowColors: const [
                          Colors.white,
                          Colors.white,
                          Colors.white,
                        ],
                      ),
                      child: OhosPressShadow(
                        borderRadius: BorderRadius.circular(20),
                        child: OhosPressFeedback(
                          semanticLabel: '搜索游戏',
                          pressedColor: Colors.transparent,
                          onTap: () {
                            scroll.jumpTo(0);
                            setState(() => searching = true);
                            focus.requestFocus();
                          },
                          child: SizedBox.square(
                            dimension: 40,
                            child: Icon(
                              OhosIcons.magnifyingglass,
                              size: 20,
                              color: theme.textPrimaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Classify extends StatelessWidget {
  const _Classify({required this.index, required this.onSelect});
  final int index;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final selected = theme.usesOutlines
        ? theme.onHighlightColor
        : const Color(0xffd3d3d3);
    return OhosChipGroup(
      scrollable: true,
      selectedIndex: index,
      onSelected: onSelect,
      padding: const EdgeInsets.symmetric(vertical: 12),
      lightMaterial: true,
      items: [
        for (var i = 0; i < _categories.length; i++)
          OhosChipItem(
            icon: Icon(
              OhosIcons.star_fill,
              size: 20,
              color: theme.textPrimaryColor,
            ),
            selectedIcon: Icon(OhosIcons.star_fill, size: 20, color: selected),
            label: Text(
              _categories[i],
              style: TextStyle(
                color: i == index ? selected : theme.textPrimaryColor,
              ),
            ),
          ),
      ],
    );
  }
}
