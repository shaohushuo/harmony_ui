import '../src/material_compat.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';
import 'case_frame.dart';
import 'catalog.dart';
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
                      OhosPageRoute<void>(
                        context: context,
                        settings: RouteSettings(
                          name: game ? '游戏 · 分类移入标题栏' : '探索 · 滚动收起搜索框',
                        ),
                        builder: (_) => ImmersiveSample(game: game),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OhosSubheader(title: '控件代表图 · ${officialCases.length} 项'),
          SampleValue('', (term, filter) {
            final matches = officialCases
                .where(
                  (item) =>
                      item.label.contains(term) ||
                      item.slug.contains(term.toLowerCase()),
                )
                .toList();
            return Column(
              children: [
                OhosSearchBar(
                  hintText: '按名称或英文标识查找',
                  onChanged: (text) => filter(text.trim()),
                ),
                const SizedBox(height: 12),
                if (matches.isEmpty) const Text('没有匹配的控件'),
                for (int i = 0; i < matches.length; i += 7)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SceneSurface(
                      child: Column(
                        children: [
                          for (final (offset, item)
                              in matches.skip(i).take(7).indexed)
                            OhosListTile(
                              key: ValueKey(item.slug),
                              title: Text(item.label),
                              subtitle: Text(
                                item.hint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.number,
                                    style: theme.typography.labelSmall,
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                              divider: offset < 6 && item != matches.last,
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                Navigator.push(
                                  context,
                                  OhosPageRoute<void>(
                                    context: context,
                                    settings: RouteSettings(name: item.slug),
                                    builder: (_) => OfficialDetail(item),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
