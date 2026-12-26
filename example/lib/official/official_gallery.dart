import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';
import 'immersive_sample.dart';

class OfficialGallery extends StatelessWidget {
  const OfficialGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    return SceneFrame(
      title: '官方案例',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const OhosSubheader(title: '沉浸光感典型场景'),
          SceneSurface(
            child: Column(
              children: [
                for (final game in [false, true])
                  OhosListTile(
                    leading: Icon(
                      game
                          ? Icons.sports_esports_outlined
                          : Icons.explore_outlined,
                      color: theme.highlightColor,
                    ),
                    title: Text(game ? '游戏 · 分类移入标题栏' : '探索 · 滚动收起搜索框'),
                    trailing: const Icon(Icons.chevron_right),
                    divider: !game,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ImmersiveSample(game: game),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
