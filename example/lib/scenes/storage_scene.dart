import 'dart:async';

import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'scene_frame.dart';

class StorageScene extends StatefulWidget {
  const StorageScene({super.key});

  @override
  State<StorageScene> createState() => _StorageSceneState();
}

class _StorageSceneState extends State<StorageScene> {
  int _packs = 2;
  static const _packCount = 4;
  Timer? _download;

  @override
  void dispose() {
    _download?.cancel();
    super.dispose();
  }

  void _cacheRegion() {
    if (_packs == _packCount) {
      setState(() => _packs = 0);
      return;
    }
    setState(() {
      _download = Timer(const Duration(milliseconds: 1200), () {
        setState(() {
          _packs++;
          _download = null;
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final percent = (_packs / _packCount * 100).round();
    final used = 48 + _packs * 12;
    final storagePercent = (used / 96 * 100).round();
    return SceneFrame(
      title: '离线资料',
      maxWidth: 560,
      body: SceneList(
        children: [
          const OhosSubheader(title: '存储空间'),
          SceneSurface(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SizedBox.square(
                  dimension: 170,
                  child: OhosDataPanel(
                    values: [48, _packs * 12.0],
                    valueColors: const [
                      OhosDataPanelColor.gradient(
                        Color(0xFFF8CD25),
                        Color(0xFFFFA641),
                      ),
                      OhosDataPanelColor.gradient(
                        Color(0xFFF98757),
                        Color(0xFFA767D7),
                      ),
                    ],
                    max: 96,
                    strokeWidth: 16,
                    trackShadow: const OhosDataPanelShadow(radius: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OhosText(
                          '$storagePercent%',
                          level: OhosTextLevel.headlineMedium,
                        ),
                        OhosText(
                          '$used GB / 96 GB',
                          level: OhosTextLevel.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const OhosText('行程照片与离线地图', level: OhosTextLevel.bodySmall),
              ],
            ),
          ),
          const OhosSubheader(title: '海湾离线包'),
          SceneSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: OhosText('地图已缓存')),
                    OhosText('$percent%'),
                  ],
                ),
                const SizedBox(height: 12),
                if (_download != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: Semantics(
                        label: '正在缓存地区资料',
                        child: const OhosProgressIndicator.ring(
                          size: 42,
                          strokeWidth: 3,
                        ),
                      ),
                    ),
                  )
                else
                  OhosProgressIndicator.linear(
                    value: _packs / _packCount,
                    transitionDuration: const Duration(milliseconds: 280),
                  ),
                const SizedBox(height: 10),
                Text(
                  '$_packs / $_packCount 个区域',
                  style: theme.typography.bodySmall?.copyWith(
                    color: theme.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: OhosButton(
          onPressed: _download != null ? null : _cacheRegion,
          child: Center(
            child: Text(
              _download != null
                  ? '正在缓存'
                  : _packs == _packCount
                  ? '清除缓存'
                  : '缓存下一个区域',
            ),
          ),
        ),
      ),
    );
  }
}
