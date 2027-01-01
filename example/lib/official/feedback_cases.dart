import 'dart:async';

import '../src/material_compat.dart';
import 'package:harmony_ui/harmony_ui.dart';
import '../example_qr_code.dart';

import 'case_frame.dart';
import 'recording_panel.dart';

Widget dataCase(BuildContext context) => SampleValue(
  75,
  (value, set) => Exhibit(
    OhosPressFeedback(
      onTap: () => set(value == 75 ? 50 : 75),
      child: SizedBox.square(
        dimension: 184,
        child: OhosDataPanel(
          values: [value - 19.0, 10, 5, 4],
          strokeWidth: 16,
          closeEffect: true,
          valueColors: const [
            OhosDataPanelColor.gradient(Color(0xffffd51b), Color(0xffff9b32)),
            OhosDataPanelColor.gradient(Color(0xffff9b32), Color(0xfffc624d)),
            OhosDataPanelColor.solid(Color(0xffef6798)),
            OhosDataPanelColor.solid(Color(0xffb66de6)),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value%',
                style: OhosTheme.of(context).typography.titleLarge,
              ),
              Text(
                '${(value * 1.28).round()}GB / 128GB',
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

Widget qrCase(BuildContext context) => SampleValue(
  false,
  (expired, change) => Exhibit(
    GestureDetector(
      onTap: expired ? null : () => change(true),
      child: ExampleQrCode(
        data: 'https://harmonyui.shaohushuo.com/',
        size: 204,
        state: expired ? ExampleQrCodeState.expired : ExampleQrCodeState.ready,
        onRefresh: () => change(false),
      ),
    ),
    surface: false,
  ),
);

Widget progressCase(BuildContext context) {
  final theme = OhosTheme.of(context);
  final color = theme.usesOutlines ? theme.textPrimaryColor : Colors.white;
  return SampleValue(
    false,
    (complete, toggle) => ColoredBox(
      color: theme.usesOutlines ? theme.cardColor : const Color(0xff920838),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          OhosPressFeedback(
            onTap: () => toggle(!complete),
            child: Container(
              height: 156,
              decoration: BoxDecoration(
                color: theme.policy.tint(color, .06),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: OhosProgressIndicator.ring(
                  size: 44,
                  strokeWidth: 3,
                  color: color,
                  value: complete ? 1 : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              for (int i = 0; i < 5; i++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: theme.policy.tint(color, .06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class PlaybackCase extends StatefulWidget {
  const PlaybackCase({super.key, this.timer = false});
  final bool timer;
  @override
  State<PlaybackCase> createState() => _PlaybackCaseState();
}

class _PlaybackCaseState extends State<PlaybackCase> {
  Timer? pulse;
  int song = 0;
  late int ticks = widget.timer ? 2223 : 1200;
  final watch = Stopwatch();
  void pause() {
    pulse?.cancel();
    pulse = null;
    watch.stop();
  }

  void toggle() {
    if (pulse != null) {
      setState(pause);
      return;
    }
    final start = ticks;
    watch
      ..reset()
      ..start();
    setState(() {
      pulse = Timer.periodic(
        Duration(milliseconds: widget.timer ? 40 : 250),
        (_) => setState(() {
          ticks = start + watch.elapsedMilliseconds ~/ 10;
          if (!widget.timer && ticks >= 21600) {
            ticks = 0;
            pause();
          }
        }),
      );
    });
  }

  void skip(int step) => setState(() {
    pause();
    ticks = 0;
    if (!widget.timer) song = (song + step) % 3;
  });
  @override
  void dispose() {
    pause();
    super.dispose();
  }

  String two(int n) => n.toString().padLeft(2, '0');
  String get time => '${two(ticks ~/ 6000)}:${two((ticks ~/ 100) % 60)}';
  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final timer = widget.timer;
    final short = MediaQuery.sizeOf(context).height < 480;
    final play = pulse == null;
    final panel = OhosActionBar(
      isExpand: true,
      primaryButton: OhosActionBarButton(
        icon: Icon(play ? Icons.play_arrow : Icons.pause),
        backgroundColor: !timer && !theme.usesOutlines ? Colors.white : null,
        iconColor: !timer && !theme.usesOutlines
            ? const Color(0xff2285a7)
            : null,
        onPressed: toggle,
        tooltip: play ? '播放' : '暂停',
      ),
      startButtons: [
        OhosActionBarButton(
          icon: Icon(timer ? Icons.replay : Icons.skip_previous),
          onPressed: () => skip(-1),
        ),
      ],
      endButtons: [
        OhosActionBarButton(
          icon: Icon(timer ? Icons.timer_outlined : Icons.skip_next),
          tooltip: timer ? '模拟录音' : '下一首',
          onPressed: timer
              ? () {
                  setState(pause);
                  showOhosBottomSheet(
                    context: context,
                    title: '录音',
                    lightMaterial: false,
                    type: OhosSheetType.bottom,
                    height: MediaQuery.sizeOf(context).height * .76,
                    content: const RecordingPanel(),
                  );
                }
              : () => skip(1),
        ),
      ],
    );
    if (timer) {
      return Column(
        children: [
          Expanded(
            child: Center(
              child: Text(
                '$time.${two(ticks % 100)}',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimaryColor,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: SizedBox(width: 224, child: panel),
          ),
          OhosToolbar(
            activeIndex: 2,
            items: [
              for (final item in [
                'Clock',
                'World clock',
                'Stopwatch',
                'Timer',
              ].indexed)
                OhosToolbarItem(
                  label: item.$2,
                  state: OhosToolbarItemState.activated,
                  icon: [
                    Icons.alarm,
                    Icons.public,
                    Icons.timer,
                    Icons.hourglass_bottom,
                  ][item.$1],
                  onPressed: () => showOhosToast(context, item.$2),
                ),
            ],
          ),
        ],
      );
    }
    final fg = theme.usesOutlines ? theme.textPrimaryColor : Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.cardColor,
        gradient: theme.usesOutlines
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xff002436), Color(0xff187e9d)],
              ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          examplePhoto([3, 4, 2][song], height: short ? 88 : 240),
          const SizedBox(height: 20),
          Text(
            ['Happier Than Ever', 'Blue Hour', 'Reflection'][song],
            style: TextStyle(fontSize: 21, color: fg),
          ),
          Text('Billie Eilish', style: TextStyle(color: fg)),
          SizedBox(height: short ? 4 : 38),
          OhosSlider(
            value: ticks / 100,
            max: 216,
            activeColor: fg,
            showValueBubble: true,
            label: time,
            onChanged: (v) => setState(() {
              pause();
              ticks = (v * 100).round();
            }),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(time, style: TextStyle(color: fg)),
              Text('03:36', style: TextStyle(color: fg)),
            ],
          ),
          SizedBox(height: short ? 8 : 28),
          panel,
        ],
      ),
    );
  }
}
