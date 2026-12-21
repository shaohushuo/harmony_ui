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
  static const _packCount = 5;

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final percent = (_packs / _packCount * 100).round();
    final used = 12 + _packs * 12;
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
                    values: [12, _packs * 12.0],
                    max: 96,
                    strokeWidth: 16,
                    trackShadow: const OhosDataPanelShadow(radius: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OhosText(
                          '$used GB',
                          level: OhosTextLevel.headlineMedium,
                        ),
                        const OhosText(
                          '共 96 GB',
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
          onPressed: () =>
              setState(() => _packs = _packs == _packCount ? 0 : _packs + 1),
          child: Center(child: Text(_packs == _packCount ? '清除缓存' : '缓存下一个区域')),
        ),
      ),
    );
  }
}
