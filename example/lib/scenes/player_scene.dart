import 'dart:async';

import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'scene_frame.dart';

class PlayerScene extends StatefulWidget {
  const PlayerScene({super.key});

  @override
  State<PlayerScene> createState() => _PlayerSceneState();
}

class _PlayerSceneState extends State<PlayerScene> {
  static const _tracks = ['灯塔来信', '退潮时刻', '海风归港'];
  static const _lengths = [192, 218, 165];
  int _track = 0;
  double _elapsed = 48;
  Timer? _timer;
  final _favorites = <int>{};

  bool get _playing => _timer != null;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _advance(int delta) {
    setState(() {
      _track = (_track + delta) % _tracks.length;
      _elapsed = 0;
    });
  }

  void _playPause() {
    setState(() {
      if (_playing) {
        _timer?.cancel();
        _timer = null;
      } else {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (_elapsed + 1 >= _lengths[_track]) {
            _advance(1);
          } else {
            setState(() => _elapsed++);
          }
        });
      }
    });
  }

  String _minutes(double value) {
    final seconds = value.floor();
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, "0")}';
  }

  @override
  Widget build(BuildContext context) {
    final base = OhosTheme.of(context);
    final showTint = base.policy.allowsGlow;
    final palette = showTint
        ? OhosThemeData.dark(fontFamily: base.typography.fontFamily).copyWith(
            backgroundColor: const Color(0xFF102939),
            highlightColor: const Color(0xFF78D8E8),
            onHighlightColor: const Color(0xFF0F2835),
          )
        : base;
    final favorite = _favorites.contains(_track);
    final controls = OhosActionBar(
      isExpand: true,
      primaryButton: OhosActionBarButton(
        icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
        onPressed: _playPause,
        accessibilityLabel: _playing ? '暂停' : '播放',
      ),
      startButtons: [
        OhosActionBarButton(
          icon: const Icon(Icons.skip_previous),
          onPressed: () => _advance(-1),
          accessibilityLabel: '上一首',
        ),
      ],
      endButtons: [
        OhosActionBarButton(
          icon: const Icon(Icons.skip_next),
          onPressed: () => _advance(1),
          accessibilityLabel: '下一首',
        ),
      ],
    );
    return OhosTheme(
      data: palette,
      child: SceneFrame(
        title: '岸边唱片',
        background: palette.backgroundColor,
        maxWidth: 500,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: showTint
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF102939),
                      Color(0xFF195268),
                      Color(0xFF102939),
                    ],
                  )
                : null,
          ),
          child: SceneList(
            children: [
              AspectRatio(
                aspectRatio: 1.34,
                child: ScenePhoto([3, 1, 2][_track], label: _tracks[_track]),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OhosText(
                      _tracks[_track],
                      level: OhosTextLevel.headlineMedium,
                    ),
                  ),
                  SceneAction(
                    label: favorite ? '取消喜欢' : '喜欢',
                    icon: favorite ? Icons.favorite : Icons.favorite_border,
                    onPressed: () => setState(() {
                      if (!_favorites.remove(_track)) _favorites.add(_track);
                    }),
                  ),
                ],
              ),
              const OhosText('岸边录音室 · 播放进度演示', level: OhosTextLevel.labelLarge),
              const SizedBox(height: 20),
              OhosSlider(
                value: _elapsed,
                max: _lengths[_track].toDouble(),
                showValueBubble: true,
                label: _minutes(_elapsed),
                onChanged: (value) => setState(() => _elapsed = value),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OhosText(
                    _minutes(_elapsed),
                    level: OhosTextLevel.labelMedium,
                  ),
                  OhosText(
                    _minutes(_lengths[_track].toDouble()),
                    level: OhosTextLevel.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: controls,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
