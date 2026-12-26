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

class _CockpitHomeState extends State<_CockpitHome> {
  _CarPanel? panel;
  bool violet = false, swapped = false, playing = false, sound = true;
  int station = 0, drive = 0;
  final temperature = [23.0, 23.0];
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
  }) => IconButton(
    tooltip: name,
    icon: Icon(icon, size: size, color: fg),
    onPressed: tap,
    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    padding: const EdgeInsets.all(8),
  );
  Widget card({
    required double width,
    required Widget child,
    Color? color,
    int? photo,
  }) {
    return Container(
      width: width,
      height: 160,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ink ? fg : Colors.white24),
        color: ink
            ? OhosTheme.of(context).cardColor
            : color ?? const Color(0xd32e456a),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!ink && photo != null) ...[
            ScenePhoto(photo, label: '沿岸风景'),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x22011029), Color(0xdf051327)],
                ),
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }

  Widget media(bool wide) {
    return card(
      width: wide ? 352 : 160,
      color: const Color(0xf52d4361),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  if (wide) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox.square(
                        dimension: 88,
                        child: ScenePhoto(station + 1, label: '电台封面'),
                      ),
                    ),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          text(
                            stations[station],
                            size: 21,
                            weight: FontWeight.bold,
                          ),
                          const SizedBox(height: 5),
                          text(playing ? '模拟播放中' : '随行电台 · 已暂停', size: 14),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
                  () => setState(() => playing = !playing),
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
      ),
    );
  }

  Widget cards(double width) {
    final wide = width >= 1170;
    final car = _all.firstWhere((a) => a.page == '智能座舱');
    final launcher = widget.icon(
      car,
      label: false,
      tile: card(
        width: 352,
        photo: 2,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.directions_car_filled_rounded, color: fg),
                  const SizedBox(width: 8),
                  text('智能座舱'),
                ],
              ),
              const Spacer(),
              text('沿海公路', size: 25, weight: FontWeight.bold),
              text(parked ? '进入座舱模拟' : '主驾行驶 · 随行电台', size: 15),
            ],
          ),
        ),
      ),
    );
    final battery = card(
      width: 160,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            text('剩余电量'),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: text('82%', size: 34, weight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: .82,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: ink ? fg : const Color(0xff73e8bc),
              backgroundColor: ink
                  ? OhosTheme.of(context).cardColor
                  : Colors.white24,
            ),
            const SizedBox(height: 12),
            text('续航  426 km', size: 15),
          ],
        ),
      ),
    );
    final mode = card(
      width: 160,
      color: const Color(0xeb176650),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            text('驾驶模式'),
            const Spacer(),
            Icon(Icons.eco_outlined, color: fg, size: 38),
            const SizedBox(height: 6),
            text(modes[drive], size: 23, weight: FontWeight.w600),
          ],
        ),
      ),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 32,
        children: [
          launcher,
          battery,
          media(wide),
          parked
              ? _Button(
                  label: '驾驶模式',
                  onPressed: () => show(_CarPanel.vehicle),
                  child: mode,
                )
              : mode,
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
              child: text('${temperature[side].toStringAsFixed(1)}°', size: 21),
            ),
          ),
        action(
          '${side == 0 ? "主驾" : "副驾"}${delta < 0 ? "降温" : "升温"}',
          delta < 0 ? Icons.remove : Icons.add,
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
      () => setState(() => sound = !sound),
    );
    final player = action(
      playing ? '暂停电台' : '播放电台',
      playing ? Icons.pause_circle_outline : Icons.music_note_rounded,
      () => setState(() => playing = !playing),
    );
    return GestureDetector(
      onLongPress: parked ? () => show(_CarPanel.toolbar) : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ink
              ? OhosTheme.of(context).cardColor
              : const Color(0xbd030711),
          border: Border(top: BorderSide(color: ink ? fg : Colors.white24)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 20,
            children: [
              if (parked) ...[
                action('全部功能', Icons.apps_rounded, widget.actions.menu),
                widget.icon(_apps[0], label: false, extent: 42),
                action(
                  '最近任务',
                  Icons.filter_none_rounded,
                  widget.actions.recent,
                ),
              ],
              swapped ? player : audio,
              climate(0),
              action(
                '座舱主页',
                Icons.radio_button_unchecked,
                () => setState(() => panel = null),
                size: 34,
              ),
              climate(1),
              swapped ? audio : player,
              if (parked) ...[
                widget.icon(_apps[2], label: false, extent: 42),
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
                    FilledButton(
                      onPressed: () {
                        setState(() => violet = !violet);
                        show(null);
                      },
                      child: Text(violet ? '海岸蓝' : '暮光紫'),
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

  @override
  Widget build(BuildContext context) {
    final t = OhosTheme.of(context);
    return PopScope(
      canPop: panel == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && panel != null) show(null);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (ink)
            ColoredBox(color: t.backgroundColor)
          else
            RepaintBoundary(child: CustomPaint(painter: _Aurora(violet))),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onLongPress: parked
                            ? () => show(_CarPanel.wallpaper)
                            : null,
                        child: LayoutBuilder(
                          builder: (context, box) => Column(
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onVerticalDragEnd: parked
                                    ? (d) {
                                        if ((d.primaryVelocity ?? 0) > 0) {
                                          show(_CarPanel.controls);
                                        }
                                      }
                                    : null,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                  ),
                                  child: Row(
                                    children: [
                                      if (parked)
                                        action(
                                          '控制中心',
                                          Icons.tune,
                                          () => show(_CarPanel.controls),
                                        ),
                                      Expanded(
                                        child: text(
                                          '座舱模拟  ·  ${modes[drive]}',
                                          size: 15,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: widget.onToggle,
                                        child: text(
                                          parked
                                              ? '模拟驻车 · 切换至行驶'
                                              : '模拟行驶中 · 切换至驻车',
                                          size: 15,
                                        ),
                                      ),
                                      if (box.maxWidth > 600) ...[
                                        const SizedBox(width: 16),
                                        Icon(Icons.bluetooth, color: fg),
                                        const SizedBox(width: 14),
                                        Icon(Icons.wifi, color: fg),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: parked
                                        ? _Button(
                                            label: '时钟',
                                            onPressed: () =>
                                                show(_CarPanel.sleep),
                                            child: _Clock(
                                              color: fg,
                                              compact: false,
                                              phone: true,
                                              large: true,
                                            ),
                                          )
                                        : _Clock(
                                            color: fg,
                                            compact: false,
                                            phone: true,
                                            large: true,
                                          ),
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: cards(box.maxWidth),
                                ),
                              ),
                              SizedBox(height: box.maxHeight * .095),
                            ],
                          ),
                        ),
                      ),
                      if (panel != null && parked) overlay(panel!),
                    ],
                  ),
                ),
                toolbar(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
