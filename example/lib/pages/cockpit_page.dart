import '../src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:harmony_ui/harmony_ui.dart';

/// Only a non-car gallery can synthesize vehicle inputs. Never offer a
/// "parked" toggle on a real cockpit or inside an existing projection.
class CockpitPage extends StatefulWidget {
  const CockpitPage({super.key});
  @override
  State<CockpitPage> createState() => _CockpitPageState();
}

class _CockpitPageState extends State<CockpitPage> {
  String mode = '驻车';
  @override
  Widget build(BuildContext context) {
    if (OhosDeviceScope.isCockpitOf(context)) return const CockpitRadio();
    final theme = OhosTheme.of(context);
    final data = OhosCockpitData(
      travel: switch (mode) {
        '驻车' || 'HiCar' => OhosTravelState.parked,
        '失联' => OhosTravelState.disconnected,
        _ => OhosTravelState.moving,
      },
      hiCar: mode == 'HiCar',
      seat: mode == '独立副驾' ? OhosCockpitSeat.passenger : OhosCockpitSeat.driver,
      passengerIsolated: mode == '独立副驾',
      rightHandDrive: mode == '右舵行驶',
      approvedActions: const {'play', 'next', 'library', 'home'},
      voiceAvailable: true,
    );
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                OhosIconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: '返回',
                  onPressed: () => Navigator.maybePop(context),
                ),
                Expanded(
                  child: Text(
                    '座舱模拟',
                    style: theme.typography.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) => setState(() => mode = v),
                  itemBuilder: (_) => [
                    for (final v in [
                      '驻车',
                      '主驾行驶',
                      '右舵行驶',
                      '独立副驾',
                      'HiCar',
                      '失联',
                    ])
                      PopupMenuItem(value: v, child: Text(v)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('$mode ▾', style: theme.typography.bodyLarge),
                  ),
                ),
              ],
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (c, box) => MediaQuery(
                  data: MediaQuery.of(
                    c,
                  ).copyWith(size: box.biggest, padding: EdgeInsets.zero),
                  child: OhosCockpitScope(
                    data: data,
                    child: OhosTheme(
                      data: theme,
                      child: Navigator(
                        onGenerateRoute: (_) => MaterialPageRoute<void>(
                          builder: (_) => const CockpitRadio(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simulated radio. No audio, vehicle commands or microphone access.
class CockpitRadio extends StatefulWidget {
  const CockpitRadio({super.key});
  @override
  State<CockpitRadio> createState() => _CockpitRadioState();
}

class _CockpitRadioState extends State<CockpitRadio> {
  static const _stations = [
    ('海岸之声', '91.6'),
    ('城市漫游', '98.2'),
    ('山野电台', '102.4'),
  ];
  final query = TextEditingController();
  int station = 0;
  bool playing = false;
  bool library = false;
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final car = OhosCockpitScope.maybeOf(context)!;
    if (!car.allows('library', complex: true)) library = false;
    if (!car.allows('play')) playing = false;
  }

  void command(String action, {bool voice = false, int? selected}) {
    OhosCockpitScope.invoke(
      context,
      action,
      () => setState(() {
        switch (action) {
          case 'play':
            playing = !playing;
          case 'next':
            station = (station + 1) % _stations.length;
          case 'home':
            library = false;
          case 'library':
            library = selected == null;
            if (selected != null) station = selected;
        }
      }),
      complex: action == 'library',
      voice: voice,
    );
  }

  @override
  Widget build(BuildContext context) {
    final car = OhosCockpitScope.maybeOf(context)!;
    final theme = OhosTheme.of(context);
    final type = theme.typography;
    final access = car.allows('library', complex: true) && car.allows('home');
    final status = switch (car.travel) {
      OhosTravelState.parked => '驻车',
      OhosTravelState.moving => car.restricted ? '行驶 · 简洁模式' : '独立副驾屏',
      _ => '车况不可用',
    };
    final playingLabel = playing ? '暂停' : '播放';
    Widget heading() => Row(
      children: [
        Icon(Icons.radio_rounded, size: 28, color: theme.textPrimaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '随行电台',
            style: type.titleMedium,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        Text(status, style: type.bodyMedium),
      ],
    );
    Widget player() => LayoutBuilder(
      builder: (c, box) {
        final wide = box.maxWidth >= 760;
        final compact = box.maxHeight < 340;
        final fg = theme.textPrimaryColor;
        final radio = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FM  ${_stations[station].$2}',
              style: type.titleMedium?.copyWith(color: theme.highlightColor),
            ),
            SizedBox(height: compact ? 4 : 12),
            Text(
              _stations[station].$1,
              style: wide ? type.displayLarge : type.headlineLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: compact ? 16 : 28),
            if (!car.allows('play') && !car.allows('next'))
              Text('等待车端授权', style: type.bodyLarge)
            else
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OhosCockpitGate(
                    action: 'play',
                    child: OhosButton(
                      icon: Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      onPressed: () => command('play'),
                      child: Text(playingLabel),
                    ),
                  ),
                  OhosCockpitGate(
                    action: 'next',
                    child: OhosButton(
                      style: OhosButtonStyle.tonal,
                      onPressed: () => command('next'),
                      child: const Text('下一台'),
                    ),
                  ),
                ],
              ),
            if (!compact) ...[
              const SizedBox(height: 16),
              Text('模拟播控 · ${playing ? '播放中' : '已暂停'}', style: type.bodyMedium),
            ],
          ],
        );
        final dial = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360, maxHeight: 360),
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _Dial(fg, theme.highlightColor, station),
                child: Center(
                  child: Text(_stations[station].$2, style: type.displayMedium),
                ),
              ),
            ),
          ),
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: EdgeInsets.all(wide ? 36 : 20),
            child: Row(
              textDirection: car.rightHandDrive
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              children: [
                Expanded(child: SingleChildScrollView(child: radio)),
                if (wide && !compact) Expanded(child: dial),
              ],
            ),
          ),
        );
      },
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(
          LogicalKeyboardKey.mediaPlayPause,
          includeRepeats: false,
        ): () =>
            command('play'),
        const SingleActivator(
          LogicalKeyboardKey.mediaTrackNext,
          includeRepeats: false,
        ): () =>
            command('next'),
      },
      child: OhosScaffold(
        bottomNavigationBar: access
            ? OhosNavigationBar(
                currentIndex: library ? 1 : 0,
                onDestinationSelected: (i) =>
                    command(i == 0 ? 'home' : 'library'),
                destinations: const [
                  OhosNavigationDestination(
                    icon: Icon(Icons.graphic_eq_rounded),
                    label: '收听',
                  ),
                  OhosNavigationDestination(
                    icon: Icon(Icons.library_music_outlined),
                    label: '电台库',
                  ),
                ],
              )
            : null,
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              heading(),
              const SizedBox(height: 18),
              Expanded(
                child: library && access
                    ? ListView(
                        children: [
                          OhosSearchBar(
                            controller: query,
                            hintText: '搜索电台',
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 12),
                          for (final (index, item) in _stations.indexed)
                            if (item.$1.contains(query.text))
                              OhosListTile(
                                title: Text(item.$1),
                                trailing: Text(
                                  'FM ${item.$2}',
                                  style: type.bodyMedium,
                                ),
                                selected: station == index,
                                onTap: () =>
                                    command('library', selected: index),
                              ),
                        ],
                      )
                    : player(),
              ),
              if (car.voiceAvailable &&
                  car.allows('next', voice: true) &&
                  !library)
                Align(
                  alignment: car.rightHandDrive
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: OhosButton(
                    style: OhosButtonStyle.plain,
                    icon: const Icon(Icons.mic_none_rounded),
                    onPressed: () => command('next', voice: true),
                    child: const Text('模拟语音「下一台」'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Static frequency dial. No looping animation even when "playing".
class _Dial extends CustomPainter {
  const _Dial(this.ink, this.accent, this.index);
  final Color ink, accent;
  final int index;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final radius = size.shortestSide * .45;
    final paint = Paint()..strokeCap = StrokeCap.round;
    canvas.rotate(-2.36);
    for (int i = 0; i <= 60; i++) {
      final active = i == [11, 32, 49][index];
      paint.color = active ? accent : ink;
      paint.strokeWidth = active
          ? 6
          : i % 5 == 0
          ? 3
          : 1;
      canvas.drawLine(
        Offset(0, -radius),
        Offset(
          0,
          -radius *
              (active
                  ? .66
                  : i % 5 == 0
                  ? .8
                  : .93),
        ),
        paint,
      );
      canvas.rotate(4.72 / 60);
    }
  }

  @override
  bool shouldRepaint(_Dial old) =>
      ink != old.ink || accent != old.accent || index != old.index;
}
