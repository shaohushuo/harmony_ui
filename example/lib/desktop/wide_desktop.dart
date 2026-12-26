part of 'desktop_page.dart';

/// Both wide launchers use the running task list and the real scene builders.
class _WideHome extends StatefulWidget {
  const _WideHome({
    required this.tv,
    required this.icon,
    required this.actions,
    required this.open,
    required this.recent,
  });
  final bool tv;
  final _HomeIcon icon;
  final _Actions actions;
  final void Function(_App, BuildContext?) open;
  final List<_App> recent;
  @override
  State<_WideHome> createState() => _WideHomeState();
}

class _WideHomeState extends State<_WideHome> {
  bool summary = false;
  bool get tv => widget.tv;
  _Actions get actions => widget.actions;
  Color get fg {
    final t = OhosTheme.of(context);
    if (t.usesOutlines) return t.textPrimaryColor;
    return !tv && !t.isDark ? const Color(0xff422e4e) : Colors.white;
  }

  Widget caption(String name, Widget child) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      child,
      const SizedBox(height: 6),
      Text(
        name,
        style: TextStyle(
          color: fg,
          fontSize: tv ? 19 : 14,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ],
  );

  Widget shortcut(String name, Widget child, VoidCallback action) => Tooltip(
    message: name,
    child: _Button(label: name, onPressed: action, child: child),
  );

  Widget tile(_App app, double size) => Builder(
    builder: (ctx) => shortcut(
      app.name,
      _Glyph(app, size: size),
      () => widget.open(app, ctx),
    ),
  );

  Widget dock(double size) {
    final theme = OhosTheme.of(context);
    final gap = size * .22;
    Widget group(List<Widget> items) => Container(
      padding: EdgeInsets.all(gap),
      decoration: BoxDecoration(
        color: theme.usesOutlines
            ? theme.cardColor
            : tv
            ? const Color(0xaa0c2449)
            : theme.isDark
            ? const Color(0x99482c53)
            : const Color(0x99ffffff),
        border: Border.all(color: theme.usesOutlines ? fg : Colors.white38),
        borderRadius: BorderRadius.circular(size * .5),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, spacing: gap, children: items),
    );
    final home = shortcut(
      '全部功能',
      _SystemGlyph(7, size, Icons.apps_rounded),
      actions.menu,
    );
    final search = shortcut(
      '全局搜索',
      _SystemGlyph(5, size, Icons.search),
      actions.search,
    );
    final recent = shortcut(
      '最近任务',
      _SystemGlyph(3, size, Icons.filter_none),
      actions.recent,
    );
    final folder = shortcut(
      '应用文件夹',
      _SystemGlyph(1, size, Icons.folder),
      actions.folder,
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: gap * 1.5,
        children: [
          group(
            tv
                ? [
                    tile(_apps[2], size),
                    tile(_scenes[4], size),
                    tile(_scenes[5], size),
                    tile(_apps[0], size),
                    recent,
                    home,
                    folder,
                  ]
                : [
                    folder,
                    tile(_scenes[4], size),
                    tile(_apps[2], size),
                    tile(_scenes[5], size),
                    search,
                    tile(_scenes[3], size),
                    home,
                    tile(_apps[0], size),
                  ],
          ),
          if (!tv)
            group([
              recent,
              if (widget.recent.isNotEmpty)
                tile(widget.recent.first, size)
              else
                tile(_apps[8], size),
              shortcut(
                '切换外观',
                _SystemGlyph(9, size, Icons.contrast),
                actions.appearance,
              ),
            ]),
        ],
      ),
    );
  }

  Widget cluster(
    List<_App> apps,
    int cols,
    double size, {
    required bool primary,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (int i = 0; i < apps.length; i += cols)
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final app in apps.skip(i).take(cols))
                  primary
                      ? widget.icon(app, extent: size, label: false)
                      : tile(app, size),
              ],
            ),
          ),
      ],
    );
  }

  Widget cover({
    required double width,
    required double height,
    required int photo,
    required String title,
    required String subtitle,
    bool play = false,
  }) {
    final ink = OhosTheme.of(context).usesOutlines;
    final compact = height < (tv ? 168 : 116);
    return ClipRRect(
      borderRadius: BorderRadius.circular(tv ? 22 : 24),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ScenePhoto(photo, label: title),
            if (!ink)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0x1303152e),
                      Color(0xdd040d1b),
                    ],
                    stops: [0, .32, 1],
                  ),
                ),
              ),
            Align(
              alignment: Alignment.bottomLeft,
              child: ColoredBox(
                color: ink
                    ? OhosTheme.of(context).cardColor
                    : Colors.transparent,
                child: Padding(
                  padding: EdgeInsets.all(
                    compact
                        ? 8
                        : tv
                        ? 18
                        : 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ink ? fg : Colors.white,
                                fontSize: compact
                                    ? 14
                                    : tv
                                    ? 25
                                    : 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (!compact)
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ink ? fg : Colors.white,
                                  fontSize: tv ? 16 : 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (play && width > 130)
                        Icon(
                          Icons.play_circle,
                          size: tv ? 40 : 26,
                          color: ink ? fg : Colors.white,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget tablet(double w, bool portrait) {
    final side = w / (portrait ? 4.85 : 6.15);
    final u = side * .34;
    final panel = (w - side * 1.63) / 2;
    final apps = [
      _apps[5],
      _apps[2],
      _apps[4],
      _apps[7],
      _apps[1],
      _apps[6],
      _apps[3],
      _apps[0],
      _all.firstWhere((a) => a.page == 'UI Design Kit'),
      _apps[8],
    ];
    Widget group() => caption(
      '常用场景',
      SizedBox(
        width: panel,
        height: side,
        child: _frosted(
          cluster(_scenes, 4, math.min(u, panel * .19), primary: false),
        ),
      ),
    );
    Widget calendar() => caption(
      '日历',
      SizedBox(
        width: panel,
        height: side,
        child: shortcut(
          '打开海湾船票日历',
          _CalendarCard(),
          () => widget.open(_scenes[6], null),
        ),
      ),
    );
    Widget journal() => caption(
      '沿岸相册',
      shortcut(
        '沿岸相册',
        cover(
          width: side,
          height: side,
          photo: 1,
          title: '日落海崖',
          subtitle: '今日精选',
        ),
        () => widget.open(_scenes[1], null),
      ),
    );
    final count = portrait ? 5 : 10;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (portrait) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [group(), journal()],
          ),
          SizedBox(height: u * .32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              calendar(),
              caption(
                '岸边唱片',
                shortcut(
                  '岸边唱片',
                  cover(
                    width: side,
                    height: side,
                    photo: 3,
                    title: '潮声入夜',
                    subtitle: '岸边唱片',
                    play: true,
                  ),
                  () => widget.open(_scenes[4], null),
                ),
              ),
            ],
          ),
        ] else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [group(), calendar(), journal()],
          ),
        SizedBox(height: u * .55),
        Wrap(
          runSpacing: 16,
          children: [
            for (final a in apps)
              SizedBox(
                width: w / count,
                child: Center(
                  child: widget.icon(a, extent: u, labelColor: fg),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget vision(double w) {
    final stacked = w < 840;
    final h = stacked ? math.min(w * .45, 245.0) : w * .185;
    final hero = _all.firstWhere((a) => a.page == '智慧屏');
    final last =
        widget.recent.where((a) => a.page != hero.page).firstOrNull ??
        _scenes[1];
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 18,
      children: [
        caption(
          '智慧屏',
          widget.icon(
            hero,
            label: false,
            auto: true,
            tile: cover(
              width: stacked ? w : w * .46,
              height: h,
              photo: 1,
              title: '海岸放映室',
              subtitle: '智慧屏 · 遥控体验',
              play: true,
            ),
          ),
        ),
        caption(
          '最近使用',
          shortcut(
            '继续打开${last.name}',
            cover(
              width: h,
              height: h,
              photo: 3,
              title: last.name,
              subtitle: '继续体验',
              play: true,
            ),
            () => widget.open(last, null),
          ),
        ),
        caption(
          '应用',
          SizedBox(
            width: h,
            height: h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: OhosTheme.of(context).usesOutlines
                    ? OhosTheme.of(context).cardColor
                    : const Color(0x59354974),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: OhosTheme.of(context).usesOutlines
                      ? fg
                      : fg.withValues(alpha: .45),
                ),
              ),
              child: cluster(_apps, 3, h * .258, primary: true),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = OhosTheme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (t.usesOutlines)
          ColoredBox(color: t.backgroundColor)
        else
          RepaintBoundary(
            child: CustomPaint(
              painter: tv ? const _Starlight() : _Ribbon(t.isDark),
            ),
          ),
        SafeArea(
          child: LayoutBuilder(
            builder: (ctx, box) {
              final portrait =
                  !tv && (box.maxWidth < box.maxHeight || box.maxWidth < 850);
              final w = math.min(
                box.maxWidth * (portrait ? .95 : .82),
                box.maxHeight * (tv ? 1.64 : 1.48),
              );
              final unit = (w / (tv ? 17 : 18)).clamp(42.0, 80.0);
              final clock = _Button(
                label: '切换服务卡片',
                onPressed: () => setState(() => summary = !summary),
                child: _Clock(
                  color: t.usesOutlines ? fg : Colors.white,
                  compact: summary,
                  phone: true,
                  large: true,
                ),
              );
              return Column(
                children: [
                  if (tv)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        box.maxWidth < 600 ? 12 : 40,
                        20,
                        box.maxWidth < 600 ? 12 : 40,
                        0,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'harmony_ui',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                                color: fg,
                              ),
                            ),
                          ),
                          for (final (name, icon, tap)
                              in <(String, IconData, VoidCallback)>[
                                ('全局搜索', Icons.search, actions.search),
                                ('切换外观', Icons.contrast, actions.appearance),
                                (
                                  '体验设置',
                                  Icons.settings_outlined,
                                  () => widget.open(_apps[8], null),
                                ),
                              ])
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: shortcut(
                                name,
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: t.usesOutlines
                                      ? t.cardColor
                                      : Colors.white12,
                                  child: Icon(icon, color: fg),
                                ),
                                tap,
                              ),
                            ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(0, box.maxHeight - (tv ? 68 : 0)),
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              SizedBox(
                                height: box.maxHeight * (tv ? .045 : .055),
                              ),
                              SizedBox(
                                height: math.min(box.maxHeight * .18, 162),
                                child: FittedBox(
                                  child: SizedBox(width: 400, child: clock),
                                ),
                              ),
                              const Spacer(),
                              SizedBox(height: unit * .45),
                              SizedBox(
                                width: w,
                                child: tv ? vision(w) : tablet(w, portrait),
                              ),
                              SizedBox(height: unit * .44),
                              SizedBox(width: w, child: dock(unit)),
                              SizedBox(height: unit * .22),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard();
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month).weekday % 7;
    final days = DateTime(now.year, now.month + 1, 0).day;
    const week = '日一二三四五六';
    final theme = OhosTheme.of(context);
    final fg = theme.textPrimaryColor;
    final accent = theme.usesOutlines ? fg : const Color(0xffed5d47);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: theme.usesOutlines ? Border.all(color: fg) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: FittedBox(
          child: Row(
            children: [
              SizedBox(
                width: 104,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '星期${week[now.weekday % 7]}',
                      style: TextStyle(fontSize: 16, color: fg),
                    ),
                    Text(
                      '${now.day}',
                      style: TextStyle(
                        fontSize: 50,
                        color: accent,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      '${now.month} 月 · 海湾船票',
                      style: TextStyle(fontSize: 12, color: fg),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  for (int row = -1; row < (days + first + 6) ~/ 7; row++)
                    Row(
                      children: [
                        for (int col = 0; col < 7; col++)
                          Builder(
                            builder: (_) {
                              final day = row * 7 + col - first + 1;
                              final selected = day == now.day;
                              return SizedBox(
                                width: 31,
                                height: 22,
                                child: Center(
                                  child: Container(
                                    width: 22,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: selected ? accent : null,
                                    ),
                                    child: Text(
                                      row < 0
                                          ? week[col]
                                          : day > 0 && day <= days
                                          ? '$day'
                                          : '',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: selected ? theme.cardColor : fg,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
