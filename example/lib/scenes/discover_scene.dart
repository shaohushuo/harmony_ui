import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'scene_frame.dart';

class DiscoverScene extends StatefulWidget {
  const DiscoverScene({super.key});

  @override
  State<DiscoverScene> createState() => _DiscoverSceneState();
}

class _DiscoverSceneState extends State<DiscoverScene>
    with SingleTickerProviderStateMixin {
  final _helpAnchor = GlobalKey();
  final _saved = <int>{};
  int _section = 0;
  int _cover = 0;
  bool _coastOnly = false;
  late final TabController _tabs;
  int _locationFilter = 0;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this)..addListener(_selectRegion);
  }

  void _selectRegion() {
    if (_locationFilter != _tabs.index) {
      setState(() {
        _locationFilter = _tabs.index;
        _coastOnly = false;
      });
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final entries = [
      for (int i = 0; i < coastNames.length; i++)
        if ((_section == 0 || _saved.contains(i)) &&
            (!_coastOnly || i < 4) &&
            (_section != 0 || _locationFilter == 0 || i >= 4))
          i,
    ];
    return SceneFrame(
      title: '岛屿散步',
      floatFooter: true,
      actions: [
        SceneAction(
          key: _helpAnchor,
          label: '离线指南',
          icon: Icons.info_outline,
          onPressed: () => showOhosPopup(
            context: context,
            content: '收藏地点后可离线查看。',
            maxWidth: 234,
            duration: const Duration(seconds: 3),
            targetKey: _helpAnchor,
          ),
        ),
      ],
      footer: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: OhosNavigationBar(
          type: OhosNavigationBarType.float,
          currentIndex: _section,
          destinations: [
            const OhosNavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: '发现',
            ),
            OhosNavigationDestination(
              icon: const Icon(Icons.bookmark_border),
              selectedIcon: const Icon(Icons.bookmark),
              label: '收藏',
              badge: _saved.isEmpty ? null : OhosBadge(count: _saved.length),
            ),
          ],
          onDestinationSelected: (index) {
            if (index == _section) return;
            setState(() {
              _section = index;
              _coastOnly = false;
              if (index == 0) _cover = 0;
            });
          },
        ),
      ),
      body: SceneList(
        bottomPadding: 88,
        children: [
          if (_section == 0) ...[
            OhosSwiper(
              height: 204,
              showArrows: true,
              indicatorMask: true,
              loop: false,
              clipRadius: BorderRadius.circular(20),
              onPageChanged: (index) => setState(() => _cover = index),
              children: [for (int i = 0; i < 3; i++) _Cover(index: i)],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OhosTabBar(
                controller: _tabs,
                type: OhosTabBarType.capsule,
                tabs: const [Text('全部路线'), Text('山间小径')],
              ),
            ),
          ],
          OhosSubheader(
            title: _section == 0 ? '沿岸路线' : '我的收藏',
            secondaryTitle: '共 ${entries.length} 个地点',
            trailing: _section == 0 ? '查看封面地点' : null,
            onTrailingTap: () => _openLocation(_cover),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OhosChip(
              label: const Text('只看海边'),
              icon: const Icon(Icons.water),
              selected: _coastOnly,
              onPressed: () => setState(() {
                if (!_coastOnly && _section == 0) _tabs.index = 0;
                _coastOnly = !_coastOnly;
              }),
            ),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: OhosText(
                  _section == 1 && !_coastOnly ? '还没有收藏的地点' : '没有符合条件的地点',
                ),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) => GridView.builder(
              primary: false,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: constraints.maxWidth >= 540 ? 3 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
                mainAxisExtent: 162,
              ),
              itemBuilder: (context, item) {
                final index = entries[item];
                return SceneSurface(
                  child: Column(
                    children: [
                      Expanded(
                        child: SizedBox.expand(
                          child: OhosPressFeedback(
                            semanticLabel: coastNames[index],
                            onTap: () => _openLocation(index),
                            child: ScenePhoto(index, label: coastNames[index]),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                coastNames[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.typography.labelMedium,
                              ),
                            ),
                            SceneAction(
                              label: _saved.contains(index) ? '取消收藏' : '收藏地点',
                              icon: _saved.contains(index)
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              onPressed: () => setState(() {
                                if (!_saved.remove(index)) _saved.add(index);
                              }),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openLocation(int index) {
    showOhosBottomSheet(
      context: context,
      title: coastNames[index],
      lightMaterial: false,
      detents: const [
        OhosSheetDetent.size(OhosSheetSize.medium),
        OhosSheetDetent.size(OhosSheetSize.large),
      ],
      content: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 168,
              width: double.infinity,
              child: ScenePhoto(index, label: coastNames[index]),
            ),
            const SizedBox(height: 12),
            const OhosText('海岸步道 · 步行约 35 分钟', level: OhosTextLevel.titleSmall),
            const SizedBox(height: 8),
            const OhosText('从旧码头出发，沿着海岸向灯塔走。傍晚潮汐退去时，岩岸的轮廓尤其清楚。'),
          ],
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ScenePhoto(index, label: coastNames[index]),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Color(0xE0122530)],
            stops: [0.35, 1],
          ),
        ),
      ),
      PositionedDirectional(
        start: 18,
        end: 18,
        bottom: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OhosText(
              coastNames[index],
              level: OhosTextLevel.headlineMedium,
              color: Colors.white,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const OhosText(
              '东海岸步道',
              color: Colors.white,
              level: OhosTextLevel.bodyMedium,
            ),
          ],
        ),
      ),
    ],
  );
}
