import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';

/// The second half of 核心操作栏 · 图 02. No audio input or file access.
class RecordingPanel extends StatefulWidget {
  const RecordingPanel({super.key});
  @override
  State<RecordingPanel> createState() => _RecordingPanelState();
}

class _RecordingPanelState extends State<RecordingPanel> {
  final elapsed = Stopwatch();
  final marks = <int>[];
  Timer? ticker;
  int frame = 806;
  bool get running => ticker != null;

  @override
  void initState() {
    super.initState();
    start();
  }

  void start() {
    elapsed.start();
    ticker = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() => frame = 806 + elapsed.elapsedMilliseconds ~/ 10);
    });
  }

  void pause() {
    ticker?.cancel();
    ticker = null;
    elapsed.stop();
  }

  @override
  void dispose() {
    pause();
    super.dispose();
  }

  String two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final accent = theme.usesOutlines
        ? theme.highlightColor
        : const Color(0xffff5944);
    final size = MediaQuery.sizeOf(context);
    final animate =
        theme.policy.allowsGlow && !MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SceneSurface(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${two(frame ~/ 6000)}:${two((frame ~/ 100) % 60)}.${two(frame % 100)}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimaryColor,
                  ),
                ),
                Text(
                  '模拟录音 · ${marks.length} 个标记',
                  style: TextStyle(
                    color: theme.textSecondaryColor,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: (size.height * .26).clamp(62, 220),
                  child: CustomPaint(
                    painter: _Waveform(
                      animate ? frame : 806,
                      List.of(marks),
                      theme.textTertiaryColor,
                      accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 224,
            child: OhosActionBar(
              isExpand: true,
              startButtons: [
                OhosActionBarButton(
                  tooltip: '添加标记',
                  icon: const Icon(Icons.bookmark_outline),
                  onPressed: () => setState(() {
                    if (marks.isEmpty || marks.last != frame) marks.add(frame);
                  }),
                ),
              ],
              primaryButton: OhosActionBarButton(
                tooltip: '结束模拟',
                icon: const Icon(Icons.stop_rounded),
                backgroundColor: accent,
                onPressed: () => Navigator.pop(context),
              ),
              endButtons: [
                OhosActionBarButton(
                  tooltip: running ? '暂停模拟' : '继续模拟',
                  icon: Icon(running ? Icons.pause : Icons.play_arrow),
                  onPressed: () => setState(running ? pause : start),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Waveform extends CustomPainter {
  const _Waveform(this.frame, this.marks, this.line, this.accent);
  final int frame;
  final List<int> marks;
  final Color line;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.center(Offset.zero);
    final paint = Paint()
      ..color = line
      ..strokeWidth = 1.25;
    for (double x = mid.dx - 3; x > 0; x -= 4) {
      final t = (mid.dx - x) / 4 - frame / 5;
      final h =
          size.height *
          (.03 + .18 * (1 + math.sin(t * .37)) * math.cos(t * 1.3).abs());
      canvas.drawLine(Offset(x, mid.dy - h), Offset(x, mid.dy + h), paint);
    }
    for (double x = 0; x < size.width; x += 12) {
      canvas.drawLine(
        Offset(x, size.height - 4),
        Offset(x, size.height),
        paint,
      );
    }
    paint.color = accent;
    canvas.drawLine(Offset(mid.dx, 0), Offset(mid.dx, size.height), paint);
    canvas.drawCircle(Offset(mid.dx, size.height - 2), 3, paint);
    for (final mark in marks) {
      final x = mid.dx - (frame - mark) * .8;
      if (x >= 0 && x <= mid.dx) canvas.drawCircle(Offset(x, 5), 4, paint);
    }
  }

  @override
  bool shouldRepaint(_Waveform old) =>
      frame != old.frame ||
      marks.length != old.marks.length ||
      line != old.line ||
      accent != old.accent;
}
