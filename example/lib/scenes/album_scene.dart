import '../src/material_compat.dart';
import 'package:harmony_ui/harmony_ui.dart';
import '../example_qr_code.dart';

import 'scene_frame.dart';

class AlbumScene extends StatefulWidget {
  const AlbumScene({super.key});

  @override
  State<AlbumScene> createState() => _AlbumSceneState();
}

class _AlbumSceneState extends State<AlbumScene> {
  final _menuAnchor = GlobalKey();
  final _selected = <int>{0};
  final _removed = <int>{};
  bool _latestFirst = true;
  bool _selectedOnly = false;

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final images = [
      for (int i = 0; i < coastNames.length; i++)
        if (!_removed.contains(i)) i,
    ];
    return SceneFrame(
      title: '沿岸相册',
      actions: [
        SceneAction(
          key: _menuAnchor,
          label: '相册菜单',
          icon: Icons.more_horiz,
          onPressed: _showMenu,
        ),
      ],
      footer: OhosToolbar(
        activeIndex: images.isNotEmpty && _selected.length == images.length
            ? 1
            : -1,
        items: [
          OhosToolbarItem(
            icon: Icons.share_outlined,
            label: '分享',
            onPressed: _selected.isEmpty ? null : _share,
            state: _selected.isEmpty
                ? OhosToolbarItemState.disabled
                : OhosToolbarItemState.enabled,
          ),
          OhosToolbarItem(
            icon: Icons.select_all,
            label: '全选',
            state: OhosToolbarItemState.activated,
            onPressed: () => setState(() => _selected.addAll(images)),
          ),
          OhosToolbarItem(
            icon: Icons.delete_outline,
            label: '移除',
            onPressed: _selected.isEmpty ? null : _remove,
            state: _selected.isEmpty
                ? OhosToolbarItemState.disabled
                : OhosToolbarItemState.enabled,
          ),
        ],
      ),
      body: SceneList(
        children: [
          SceneSurface(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
              child: Row(
                children: [
                  Flexible(
                    child: OhosText(
                      '已选 ${_selected.length} 张',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      level: OhosTextLevel.titleSmall,
                    ),
                  ),
                  const Spacer(),
                  const OhosBlank(axis: Axis.horizontal, minSize: 12),
                  OhosToggleButton(
                    value: _selected.isNotEmpty,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    onChanged: (value) => setState(() {
                      if (value) {
                        _selected.addAll(images);
                      } else {
                        _selected.clear();
                      }
                    }),
                    child: Text(_selected.isEmpty ? '选择全部' : '取消选择'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (images.isEmpty || (_selectedOnly && _selected.isEmpty))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: OhosText(images.isEmpty ? '相册已清空' : '没有已选照片'),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) => GridView.count(
              primary: false,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: constraints.maxWidth >= 620 ? 4 : 3,
              crossAxisSpacing: 7,
              mainAxisSpacing: 7,
              children: [
                for (final i in (_latestFirst ? images : images.reversed))
                  if (!_selectedOnly || _selected.contains(i))
                    Semantics(
                      selected: _selected.contains(i),
                      child: OhosPressFeedback(
                        semanticLabel: '选择${coastNames[i]}',
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() {
                          if (!_selected.remove(i)) _selected.add(i);
                        }),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ScenePhoto(
                              i,
                              label: coastNames[i],
                              selected: _selected.contains(i),
                            ),
                            if (_selected.contains(i))
                              Align(
                                alignment: const Alignment(.78, -.78),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: theme.highlightColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(3),
                                    child: Icon(
                                      Icons.check,
                                      color: theme.onHighlightColor,
                                      size: 15,
                                    ),
                                  ),
                                ),
                              ),
                          ],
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

  Future<void> _showMenu() async {
    final action = await showOhosMenu<int>(
      context: context,
      anchor: _menuAnchor,
      items: [
        OhosMenuItem(
          label: '最新拍摄',
          icon: _latestFirst ? Icons.check : Icons.arrow_downward,
          value: 0,
        ),
        OhosMenuItem(
          label: '最早拍摄',
          icon: _latestFirst ? Icons.arrow_upward : Icons.check,
          value: 1,
        ),
        OhosMenuItem(
          label: _selectedOnly ? '显示全部照片' : '仅显示已选',
          icon: Icons.filter_list,
          value: 2,
        ),
      ],
    );
    if (!mounted || action == null) return;
    setState(() {
      if (action == 2) {
        _selectedOnly = !_selectedOnly;
      } else {
        _latestFirst = action == 0;
      }
    });
  }

  void _showCode() {
    showOhosDialog(
      context: context,
      title: '照片分享码',
      contentWidget: Center(
        child: ExampleQrCode(
          data: 'harmony_ui:coast:${_selected.join(",")}',
          size: 168,
          color: Colors.black,
          backgroundColor: Colors.white,
        ),
      ),
      actions: [
        OhosDialogAction(
          label: '完成',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  void _share() {
    showOhosBottomSheet(
      context: context,
      title: '分享 ${_selected.length} 张照片',
      height: 248,
      content: Padding(
        padding: const EdgeInsets.all(16),
        child: OhosList(
          children: [
            OhosListTile(
              leading: const Icon(Icons.qr_code_2),
              title: const Text('显示分享码'),
              onTap: () {
                Navigator.of(context).pop();
                _showCode();
              },
            ),
            OhosListTile(
              leading: const Icon(Icons.bookmark_add_outlined),
              title: const Text('保存到旅行手记'),
              onTap: () {
                Navigator.of(context).pop();
                showOhosToast(context, '照片已加入手记');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _remove() {
    final removed = Set<int>.of(_selected);
    setState(() {
      _removed.addAll(removed);
      _selected.clear();
    });
    showOhosSnackBar(
      context,
      message: '已移除 ${removed.length} 张照片',
      actionLabel: '撤销',
      icon: const Icon(Icons.delete_outline),
      showCloseButton: true,
      onAction: () => setState(() => _removed.removeAll(removed)),
    );
  }
}
