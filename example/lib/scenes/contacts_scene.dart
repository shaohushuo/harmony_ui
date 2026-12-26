import '../src/material_compat.dart';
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
  final _details = <String, ({String group, String phone})>{};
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
        66 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SceneSurface(
                      child: ListView.builder(
                        controller: _scroll,
                        shrinkWrap: true,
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
                          return OhosListTile(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            divider: index < items.length - 1,
                            onTap: () => _showContact(name),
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
                              _details[name]?.group.isNotEmpty == true
                                  ? _details[name]!.group
                                  : '岛屿散步  ·  ${_groups[i]}',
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
                          );
                        },
                      ),
                    ),
                  ),
                  if (items.length > 1)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 4,
                        end: 8,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) => OhosAlphabetIndexer(
                          indexer: {for (final i in items) _groups[i]}.toList(),
                          autoCollapse: true,
                          size: Size(
                            24,
                            constraints.maxHeight.clamp(
                              0.0,
                              items.length * 22.0,
                            ),
                          ),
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
    final draft = await Navigator.of(context).push<_ContactDraft>(
      OhosPageRoute<_ContactDraft>(
        context: context,
        transition: OhosPageTransition.create,
        builder: (_) => _ContactForm(existingNames: _people.toSet()),
      ),
    );
    if (!mounted || draft == null) return;
    setState(() {
      _people.add(draft.name);
      _groups.add('#');
      _details[draft.name] = (group: draft.group, phone: draft.phone);
    });
  }

  void _showContact(String name) {
    final contact = _details[name];
    showOhosDialog(
      context: context,
      title: name,
      content: contact == null
          ? '岛屿散步 · 同行联系人'
          : [
              contact.group,
              contact.phone,
            ].where((value) => value.isNotEmpty).join(' · '),
      actions: [
        OhosDialogAction(
          label: '完成',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _ContactDraft {
  const _ContactDraft(this.name, this.group, this.phone);

  final String name;
  final String group;
  final String phone;
}

class _ContactForm extends StatefulWidget {
  const _ContactForm({required this.existingNames});
  final Set<String> existingNames;

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  String _name = '';
  String _group = '';
  String _phone = '';

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final duplicate = widget.existingNames.contains(_name);
    return SceneFrame(
      title: '新建联系人',
      maxWidth: 560,
      body: SceneList(
        children: [
          const SizedBox(height: 10),
          Center(
            child: CircleAvatar(
              radius: 34,
              backgroundColor: theme.cardColor,
              foregroundColor: theme.textPrimaryColor,
              child: const Icon(Icons.person_outline, size: 32),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: OhosText('保存到本次通讯录', level: OhosTextLevel.labelMedium),
          ),
          const SizedBox(height: 18),
          OhosTextField(
            hintText: '姓名',
            variant: OhosTextFieldVariant.filled,
            prefixIcon: const Icon(Icons.person_outline),
            errorText: duplicate ? '该姓名已存在' : null,
            onChanged: (value) => setState(() => _name = value.trim()),
          ),
          const SizedBox(height: 10),
          OhosTextField(
            hintText: '分组',
            variant: OhosTextFieldVariant.filled,
            prefixIcon: const Icon(Icons.group_outlined),
            onChanged: (value) => _group = value.trim(),
          ),
          const SizedBox(height: 10),
          OhosTextField(
            hintText: '电话号码',
            variant: OhosTextFieldVariant.filled,
            prefixIcon: const Icon(Icons.call_outlined),
            keyboardType: TextInputType.phone,
            onChanged: (value) => _phone = value.trim(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OhosButton(
              onPressed: _name.isEmpty || duplicate
                  ? null
                  : () => Navigator.pop(
                      context,
                      _ContactDraft(_name, _group, _phone),
                    ),
              child: const Center(child: Text('保存')),
            ),
          ),
        ],
      ),
    );
  }
}
