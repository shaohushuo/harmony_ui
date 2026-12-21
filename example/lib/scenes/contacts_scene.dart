import 'package:flutter/material.dart';
import 'package:harmony_ui/harmony_ui.dart';

import 'scene_frame.dart';

class ContactsScene extends StatefulWidget {
  const ContactsScene({super.key});

  @override
  State<ContactsScene> createState() => _ContactsSceneState();
}

class _ContactsSceneState extends State<ContactsScene> {
  final _scroll = ScrollController();
  final _people = [
    '安宁',
    '白晓',
    '陈岭',
    '杜若',
    '方言',
    '顾远',
    '何晴',
    '江南',
    '林木',
    '宋海',
    '许川',
    '周渔',
  ];
  final _groups = 'ABCDFGHJLSXZ'.split('');
  final _favorites = <String>{'顾远', '林木'};
  String _query = '';
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final rowHeight =
        76 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final items = [
      for (int i = 0; i < _people.length; i++)
        if (_people[i].contains(_query) &&
            (!_favoritesOnly || _favorites.contains(_people[i])))
          i,
    ];
    return SceneFrame(
      title: '岛上通讯录',
      maxWidth: 640,
      actions: [SceneAction(label: '添加联系人', icon: Icons.add, onPressed: _add)],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              children: [
                OhosSearchBar(
                  hintText: '搜索联系人',
                  onChanged: (query) => setState(() => _query = query.trim()),
                ),
                const SizedBox(height: 12),
                OhosSegmentedButton<bool>(
                  type: OhosSegmentType.tab,
                  segments: const [
                    OhosSegment(label: '所有联系人', value: false),
                    OhosSegment(label: '星标', value: true),
                  ],
                  selected: _favoritesOnly,
                  onSelected: (value) => setState(() => _favoritesOnly = value),
                ),
              ],
            ),
          ),
          if (items.isEmpty)
            const Expanded(child: Center(child: OhosText('没有匹配的联系人')))
          else
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsetsDirectional.only(
                        start: 16,
                        end: 6,
                        bottom: 16,
                      ),
                      itemExtent: rowHeight,
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final i = items[index];
                        final name = _people[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SceneSurface(
                            child: OhosListTile(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              divider: false,
                              leading: CircleAvatar(
                                radius: 18,
                                backgroundColor: theme.policy.tint(
                                  theme.highlightColor,
                                  0.15,
                                ),
                                foregroundColor: theme.textPrimaryColor,
                                child: Text(name.characters.first),
                              ),
                              title: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '岛屿散步  ·  ${_groups[i]}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: SceneAction(
                                label: _favorites.contains(name)
                                    ? '取消星标'
                                    : '设为星标',
                                icon: _favorites.contains(name)
                                    ? Icons.star
                                    : Icons.star_border,
                                onPressed: () => setState(() {
                                  if (!_favorites.remove(name)) {
                                    _favorites.add(name);
                                  }
                                }),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: LayoutBuilder(
                      builder: (context, constraints) => OhosAlphabetIndexer(
                        indexer: {for (final i in items) _groups[i]}.toList(),
                        autoCollapse: true,
                        size: Size(26, constraints.maxHeight.clamp(0.0, 300.0)),
                        onSelected: (letter) {
                          final index = items.indexWhere(
                            (i) => _groups[i] == letter,
                          );
                          if (_scroll.hasClients && index >= 0) {
                            _scroll.jumpTo(
                              (index * rowHeight).clamp(
                                0.0,
                                _scroll.position.maxScrollExtent,
                              ),
                            );
                          }
                        },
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

  Future<void> _add() async {
    var draft = '';
    final name = await showOhosDialog<String>(
      context: context,
      title: '新建联系人',
      contentWidget: Material(
        type: MaterialType.transparency,
        child: OhosTextField(
          hintText: '姓名',
          variant: OhosTextFieldVariant.filled,
          onChanged: (value) => draft = value.trim(),
        ),
      ),
      actions: [
        OhosDialogAction(
          label: '取消',
          onPressed: () => Navigator.of(context).pop(),
        ),
        OhosDialogAction(
          label: '保存',
          onPressed: () => Navigator.of(context).pop(draft),
        ),
      ],
    );
    if (!mounted || name == null || name.isEmpty || _people.contains(name)) {
      return;
    }
    setState(() {
      _people.add(name);
      _groups.add('#');
    });
  }
}
