part of 'desktop_page.dart';

/// Only reached by the preview. Physical cockpits always use CockpitPage.
class _CockpitHome extends StatefulWidget {
  const _CockpitHome({
    required this.parked,
    required this.icon,
    required this.actions,
    required this.onToggle,
  });
  final bool parked;
  final _HomeIcon icon;
  final _Actions actions;
  final VoidCallback onToggle;
  @override
  State<_CockpitHome> createState() => _CockpitHomeState();
}

enum _CarPanel { controls, wallpaper, toolbar, sleep, vehicle }

enum _CarWallpaper {
  lavender('暮色花田'),
  blue('海岸蓝'),
  violet('暮光紫');

  const _CarWallpaper(this.label);
  final String label;
}

class _CockpitHomeState extends State<_CockpitHome> {
  _CarPanel? panel;
  bool swapped = false, playing = false, sound = true;
  bool navigation = true, defrost = false, recirculate = true, cooling = false;
  _CarWallpaper wallpaper = _CarWallpaper.lavender;
  int station = 0, drive = 0;
  final temperature = [25.0, 25.0];
  static const stations = ['海岸之声', '城市漫游', '山野电台'];
  static const modes = ['节能', '舒适', '运动'];
  bool get parked => widget.parked;
  bool get ink => OhosTheme.of(context).usesOutlines;
  Color get fg => ink ? OhosTheme.of(context).textPrimaryColor : Colors.white;
  void show(_CarPanel? value) {
    if (value != null && !parked) return;
    setState(() => panel = value);
  }

  Widget text(
    String value, {
    double size = 16,
    FontWeight weight = FontWeight.w500,
  }) => Text(
    value,
    style: TextStyle(color: fg, fontSize: size, fontWeight: weight),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
  Widget action(
    String name,
    IconData icon,
    VoidCallback tap, {
    double size = 26,
    bool? active,
  }) => IconButton(
    tooltip: name,
    icon: Icon(
      icon,
      size: size,
      color: active == true && !ink ? const Color(0xff55b2ff) : fg,
    ),
    isSelected: active,
    style: ink && active == true
        ? IconButton.styleFrom(side: ohosBorderSide(context, fg))
        : null,
    onPressed: tap,
    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    padding: const EdgeInsets.all(8),
  );

  void toggleNavigation() => setState(() => navigation = !navigation);
  void toggleMusic() => setState(() => playing = !playing);
  void toggleSound() => setState(() => sound = !sound);
  void toggleDefrost() => setState(() => defrost = !defrost);

  Widget card({
    double width = 160,
    double height = 160,
    Color color = const Color(0xd02a304c),
    required Widget child,
  }) {
    final theme = OhosTheme.of(context);
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.fromBorderSide(
          ohosBorderSide(context, ink ? fg : Colors.white24),
        ),
        color: ink ? theme.cardColor : color,
        boxShadow: theme.policy.allowsShadow
            ? const [
                BoxShadow(
                  color: Color(0x381a0d30),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }

  Widget directions() => card(
    width: 212,
    height: 112,
    color: const Color(0xe6161e29),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Icon(Icons.turn_right_rounded, color: fg, size: 34),
                  text('77', size: 30, weight: FontWeight.bold),
                  text(' 米', size: 17),
                ],
              ),
            ),
          ),
          text('右转进入滨海大道', size: 16),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: .72,
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
            color: ink ? fg : const Color(0xff54d99b),
            backgroundColor: ink
                ? OhosTheme.of(context).cardColor
                : Colors.white24,
          ),
          const SizedBox(height: 5),
          text('剩余 8.2 公里 · 12 分钟', size: 13),
        ],
      ),
    ),
  );

  Widget vehicle() {
    Widget status(IconData icon, String label) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: fg),
          const SizedBox(height: 5),
          FittedBox(fit: BoxFit.scaleDown, child: text(label, size: 15)),
        ],
      ),
    );
    return widget.icon(
      _all.firstWhere((a) => a.page == '智能座舱'),
      label: false,
      tile: card(
        width: 352,
        color: const Color(0xd443516e),
        child: Row(
          children: [
            if (ink)
              SizedBox(
                width: 160,
                child: Icon(Icons.directions_car_outlined, size: 92, color: fg),
              )
            else
              Image.asset(
                'assets/desktop/cockpit-suv.webp',
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      status(Icons.battery_5_bar_rounded, '82%'),
                      status(Icons.route_outlined, '426 km'),
                    ],
                  ),
                  Row(
                    children: [
                      status(Icons.lock_outline, '已上锁'),
                      status(
                        Icons.directions_car_outlined,
                        parked ? '已驻车' : '行驶中',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget driveMode() {
    final mode = card(
      color: const Color(0xe41c2947),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final side in [-1, 0, 1])
                    if (side == 0)
                      CustomPaint(
                        size: const Size(56, 110),
                        painter: _VehicleOutline(fg),
                      )
                    else
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          for (int i = 0; i < 2; i++)
                            Icon(
                              Icons.airline_seat_recline_normal_rounded,
                              color: fg,
                              size: 22,
                            ),
                        ],
                      ),
                ],
              ),
            ),
          ),
          text(modes[drive], size: 17, weight: FontWeight.w600),
          const SizedBox(height: 9),
        ],
      ),
    );
    return parked
        ? _Button(
            label: '驾驶模式',
            onPressed: () => show(_CarPanel.vehicle),
            child: mode,
          )
        : mode;
  }

  Widget media() => card(
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (!ink) ...[
          ScenePhoto(station + 1, label: '电台封面'),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xb2121627),
                  Color(0x00121627),
                  Color(0xec0c1325),
                ],
              ),
            ),
          ),
        ],
        Column(
          children: [
            const SizedBox(height: 12),
            text(stations[station], size: 19, weight: FontWeight.w600),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                action(
                  '上一台',
                  Icons.skip_previous_rounded,
                  () => setState(
                    () => station =
                        (station + stations.length - 1) % stations.length,
                  ),
                ),
                action(
                  playing ? '暂停' : '播放',
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  toggleMusic,
                  size: 30,
                ),
                action(
                  '下一台',
                  Icons.skip_next_rounded,
                  () =>
                      setState(() => station = (station + 1) % stations.length),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );

  Widget weather() => card(
    color: const Color(0xd8323a58),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 22),
                  child: Icon(
                    Icons.wb_sunny_rounded,
                    size: 36,
                    color: ink ? fg : const Color(0xffffcf6b),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Icon(Icons.cloud_rounded, size: 48, color: fg),
                ),
              ],
            ),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: text('28° 多云', size: 22, weight: FontWeight.w600),
          ),
          text('22° ~ 30°', size: 15),
        ],
      ),
    ),
  );

  Widget shortcuts() {
    Widget shortcut(
      String label,
      IconData icon,
      Color color,
      VoidCallback onTap,
    ) => SizedBox(
      width: 70,
      child: _Button(
        label: label,
        onPressed: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                border: Border.fromBorderSide(
                  ohosBorderSide(context, ink ? fg : Colors.white24),
                ),
                gradient: ink
                    ? null
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color.lerp(Colors.white, color, .65)!, color],
                      ),
              ),
              child: Icon(icon, size: 38, color: fg),
            ),
            const SizedBox(height: 4),
            FittedBox(fit: BoxFit.scaleDown, child: text(label, size: 14)),
          ],
        ),
      ),
    );
    return SizedBox(
      width: 160,
      height: 190,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              shortcut(
                navigation ? '收起导航' : '显示导航',
                Icons.near_me_rounded,
                const Color(0xff006aff),
                toggleNavigation,
              ),
              shortcut(
                playing ? '暂停电台' : '播放电台',
                playing ? Icons.pause_rounded : Icons.music_note_rounded,
                const Color(0xff7145ec),
                toggleMusic,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (parked) ...[
                widget.icon(_apps[0], extent: 62),
                widget.icon(_apps[2], extent: 62),
              ] else ...[
                shortcut(
                  sound ? '静音' : '恢复声音',
                  sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  const Color(0xff00b857),
                  toggleSound,
                ),
                shortcut(
                  defrost ? '关闭除雾' : '前窗除雾',
                  Icons.air_rounded,
                  const Color(0xfffa7715),
                  toggleDefrost,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget cards() {
    Widget tile(String label, Widget content) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [content, const SizedBox(height: 8), text(label, size: 15)],
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 32,
        children: [
          tile('智能座舱', vehicle()),
          tile('驾驶模式', driveMode()),
          tile(playing ? '随行电台 · 播放中' : '随行电台', media()),
          tile('出行天气', weather()),
          shortcuts(),
        ],
      ),
    );
  }

  Widget climate(int side) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final delta in [-.5, .5]) ...[
        if (delta > 0)
          SizedBox(
            width: 78,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: text(
                  '${temperature[side].toStringAsFixed(1)}°',
                  size: 21,
                ),
              ),
            ),
          ),
        action(
          '${side == 0 ? "主驾" : "副驾"}${delta < 0 ? "降温" : "升温"}',
          delta < 0 ? Icons.arrow_left_rounded : Icons.arrow_right_rounded,
          () => setState(
            () => temperature[side] = (temperature[side] + delta).clamp(
              16.0,
              30.0,
            ),
          ),
          size: 24,
        ),
      ],
    ],
  );

  Widget toolbar() {
    final audio = action(
      '模拟静音',
      sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
      toggleSound,
    );
    final player = action(
      playing ? '暂停电台' : '播放电台',
      playing ? Icons.pause_circle_outline : Icons.music_note_rounded,
      toggleMusic,
    );
    return GestureDetector(
      onLongPress: parked ? () => show(_CarPanel.toolbar) : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ink
              ? OhosTheme.of(context).cardColor
              : const Color(0xe920192c),
          border: Border(
            top: ohosBorderSide(context, ink ? fg : Colors.white24),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 18,
            children: [
              if (parked) ...[
                action('全部功能', Icons.apps_rounded, widget.actions.menu),
                action(
                  '最近任务',
                  Icons.filter_none_rounded,
                  widget.actions.recent,
                ),
              ],
              swapped ? audio : player,
              action(
                navigation ? '收起导航' : '显示导航',
                Icons.navigation_rounded,
                toggleNavigation,
                active: navigation,
              ),
              action(
                recirculate ? '关闭内循环' : '开启内循环',
                Icons.cached_rounded,
                () => setState(() => recirculate = !recirculate),
                active: recirculate,
              ),
              climate(0),
              action(
                '座舱主页',
                Icons.radio_button_unchecked,
                () => show(null),
                size: 36,
              ),
              climate(1),
              action(
                cooling ? '关闭制冷' : '开启制冷',
                Icons.ac_unit_rounded,
                () => setState(() => cooling = !cooling),
                active: cooling,
              ),
              action(
                defrost ? '关闭除雾' : '前窗除雾',
                Icons.air_rounded,
                toggleDefrost,
                active: defrost,
              ),
              swapped ? player : audio,
              if (parked) ...[
                action('切换外观', Icons.contrast, widget.actions.appearance),
                action('编辑工具栏', Icons.tune, () => show(_CarPanel.toolbar)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget overlay(_CarPanel current) {
    if (current == _CarPanel.sleep) {
      return ColoredBox(
        color: ink ? OhosTheme.of(context).backgroundColor : Colors.black,
        child: Center(
          child: _Button(
            label: '退出屏保',
            onPressed: () => show(null),
            child: _Clock(color: fg, compact: false, phone: true, large: true),
          ),
        ),
      );
    }
    final title = switch (current) {
      _CarPanel.controls => '控制中心',
      _CarPanel.wallpaper => '桌面编辑',
      _CarPanel.vehicle => '驾驶模式 · 模拟',
      _CarPanel.toolbar => '工具栏编辑',
      _ => '',
    };
    return ColoredBox(
      color: ink
          ? OhosTheme.of(context).backgroundColor
          : const Color(0xf50b1931),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              text(title, size: 26, weight: FontWeight.bold),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  if (current == _CarPanel.controls) ...[
                    FilledButton(
                      onPressed: () => show(_CarPanel.wallpaper),
                      child: const Text('桌面编辑'),
                    ),
                    FilledButton(
                      onPressed: () => show(_CarPanel.toolbar),
                      child: const Text('工具栏编辑'),
                    ),
                    FilledButton(
                      onPressed: () => show(_CarPanel.vehicle),
                      child: const Text('驾驶模式'),
                    ),
                    FilledButton(
                      onPressed: () => show(_CarPanel.sleep),
                      child: const Text('屏保'),
                    ),
                  ],
                  if (current == _CarPanel.wallpaper)
                    for (final option in _CarWallpaper.values)
                      FilledButton(
                        onPressed: () => setState(() {
                          wallpaper = option;
                          panel = null;
                        }),
                        child: Text(option.label),
                      ),
                  if (current == _CarPanel.toolbar)
                    FilledButton(
                      onPressed: () {
                        setState(() => swapped = !swapped);
                        show(null);
                      },
                      child: const Text('交换音量与电台位置'),
                    ),
                  if (current == _CarPanel.vehicle)
                    for (final (i, value) in modes.indexed)
                      FilledButton(
                        onPressed: () {
                          setState(() => drive = i);
                          show(null);
                        },
                        child: Text(value),
                      ),
                ],
              ),
              const SizedBox(height: 20),
              action('返回座舱桌面', Icons.close, () => show(null)),
            ],
          ),
        ),
      ),
    );
  }

  Widget statusBar() => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragEnd: parked
        ? (d) {
            if ((d.primaryVelocity ?? 0) > 0) show(_CarPanel.controls);
          }
        : null,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 14,
        children: [
          Icon(Icons.account_circle_rounded, color: fg, size: 26),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: fg,
                      backgroundColor: ink
                          ? OhosTheme.of(context).cardColor
                          : const Color(0xc50660ce),
                      side: ink ? ohosBorderSide(context, fg) : null,
                      minimumSize: const Size(0, 30),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                    ),
                    onPressed: widget.onToggle,
                    child: text(
                      parked ? '模拟驻车 · 切换至行驶' : '模拟行驶中 · 切换至驻车',
                      size: 15,
                    ),
                  ),
                ),
                if (parked)
                  action('控制中心', Icons.tune, () => show(_CarPanel.controls)),
              ],
            ),
          ),
          Icon(Icons.bluetooth, color: fg, size: 20),
          Icon(Icons.wifi, color: fg, size: 20),
          Icon(Icons.signal_cellular_alt_rounded, color: fg, size: 20),
          Row(
            spacing: 5,
            children: [
              Icon(Icons.cloud_outlined, color: fg, size: 21),
              text('28°C', size: 16),
            ],
          ),
        ],
      ),
    ),
  );

  Widget home() {
    final clock = _Clock(color: fg, compact: false, phone: true, large: true);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: parked ? () => show(_CarPanel.wallpaper) : null,
      child: Column(
        children: [
          SizedBox(height: 50, child: statusBar()),
          Expanded(
            flex: 52,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (navigation)
                  Align(
                    alignment: Alignment.topLeft,
                    child: FractionallySizedBox(
                      widthFactor: .27,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 18, top: 8),
                        child: FittedBox(
                          alignment: Alignment.topLeft,
                          fit: BoxFit.scaleDown,
                          child: directions(),
                        ),
                      ),
                    ),
                  ),
                Align(
                  alignment: const Alignment(0, -.42),
                  child: FractionallySizedBox(
                    widthFactor: .46,
                    heightFactor: .51,
                    child: FittedBox(
                      child: parked
                          ? _Button(
                              label: '时钟',
                              onPressed: () => show(_CarPanel.sleep),
                              child: clock,
                            )
                          : clock,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 35,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: cards(),
            ),
          ),
          const Spacer(flex: 13),
        ],
      ),
    );
  }

  Widget background() {
    if (ink) return ColoredBox(color: OhosTheme.of(context).backgroundColor);
    if (wallpaper != _CarWallpaper.lavender) {
      return RepaintBoundary(
        child: CustomPaint(painter: _Aurora(wallpaper == _CarWallpaper.violet)),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/desktop/cockpit-lavender.webp',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x66141a3b),
                Color(0x461a1932),
                Color(0x001a1932),
                Color(0x70170129),
              ],
              stops: [0, .30, .46, 1],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: panel == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && panel != null) show(null);
      },
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  background(),
                  home(),
                  if (panel != null && parked) overlay(panel!),
                ],
              ),
            ),
            toolbar(),
          ],
        ),
      ),
    );
  }
}

class _VehicleOutline extends CustomPainter {
  const _VehicleOutline(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 56, size.height / 110);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = color
      ..strokeWidth = 1.6;
    canvas.drawRRect(
      RRect.fromLTRBR(6, 1, 50, 109, const Radius.circular(15)),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(9, 30)
        ..quadraticBezierTo(28, 20, 47, 30)
        ..lineTo(41, 44)
        ..lineTo(41, 78)
        ..lineTo(46, 90)
        ..quadraticBezierTo(28, 96, 10, 90)
        ..lineTo(15, 78)
        ..lineTo(15, 44)
        ..close()
        ..moveTo(15, 44)
        ..quadraticBezierTo(28, 40, 41, 44)
        ..moveTo(15, 78)
        ..lineTo(41, 78)
        ..moveTo(6, 33)
        ..lineTo(1, 37)
        ..moveTo(50, 33)
        ..lineTo(55, 37),
      paint,
    );
  }

  @override
  bool shouldRepaint(_VehicleOutline oldDelegate) => oldDelegate.color != color;
}
