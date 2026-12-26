import '../src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:harmony_ui/harmony_ui.dart';

/// A single in-memory workspace. The preview switch stands in for a host's
/// window profile. Selection and edits are keyed by ID rather than row index.
class AdaptiveWorkspacePage extends StatefulWidget {
  const AdaptiveWorkspacePage({super.key, this.initialDevice});

  final OhosDeviceType? initialDevice;

  @override
  State<AdaptiveWorkspacePage> createState() => _WorkspaceState();
}

const _files = [
  ('设计规范', '梳理手机和电脑上的布局、文字与交互规则。窗口缩小时，先收起分类，再保留正在处理的内容。'),
  ('交互走查', '检查键盘、鼠标与触控是否都能完成搜索、打开和重命名。'),
  ('图标资源', '整理列表、工具栏与导航中使用的图标，核对浅色和深色背景。'),
  ('动效设计', '梳理页面切换、选择与反馈的动效，检查减弱动态效果时的可读性。'),
  ('用户访谈', '汇总试用反馈，标记新用户第一次打开资料时遇到的问题。'),
  ('窗口布局', '记录窄窗、横屏和多栏下的阅读顺序与操作入口。'),
  ('无障碍检查', '放大文字与反向布局时，操作按钮依然可达，读屏标签清楚。'),
  ('色彩方案', '对比亮色、暗色和墨水屏的选中态与焦点轮廓。'),
  ('评审纪要', '归档本周变更，整理需要真机复核的条目。'),
];

enum _Command { rename, favorite }

class _WorkspaceState extends State<AdaptiveWorkspacePage> {
  OhosDeviceType? _previewDevice;
  OhosDeviceType get _device =>
      _previewDevice ??
      widget.initialDevice ??
      OhosDeviceScope.deviceOf(context) ??
      OhosDeviceType.phone;
  bool get _pc => _device == OhosDeviceType.pc;
  final _names = [for (final file in _files) file.$1];
  final _favorites = {0, 3, 5};
  final _query = TextEditingController();
  final _search = FocusNode();
  final _rows = List.generate(_files.length, (_) => FocusNode());
  int _selected = 0;
  bool _favoritesOnly = false;
  bool _showDetail = false;
  (int, String)? _undo;

  List<int> get _results => [
    for (var i = 0; i < _names.length; i++)
      if ((!_favoritesOnly || _favorites.contains(i)) &&
          _names[i].toLowerCase().contains(_query.text.trim().toLowerCase()))
        i,
  ];

  @override
  void dispose() {
    _query.dispose();
    _search.dispose();
    for (final focus in _rows) {
      focus.dispose();
    }
    super.dispose();
  }

  void _focusAfterLayout(FocusNode node) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !node.canRequestFocus || node.context == null) return;
      node.requestFocus();
      Scrollable.ensureVisible(
        node.context!,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  void _returnToList({bool search = false}) {
    setState(() => _showDetail = false);
    _focusAfterLayout(
      search || !_results.contains(_selected) ? _search : _rows[_selected],
    );
  }

  void _open(int id) {
    _search.unfocus();
    setState(() {
      _selected = id;
      _showDetail = true;
    });
  }

  Future<void> _menu(BuildContext row, int id, Offset? point) async {
    _rows[id].requestFocus();
    final overlay =
        Navigator.of(row).overlay!.context.findRenderObject()! as RenderBox;
    final result = await showOhosMenu<_Command>(
      context: row,
      anchor: row,
      position: point == null
          ? null
          : RelativeRect.fromSize(
              overlay.globalToLocal(point) & Size.zero,
              overlay.size,
            ),
      items: [
        const OhosMenuItem(
          value: _Command.rename,
          label: '重命名',
          icon: Icons.edit_outlined,
        ),
        OhosMenuItem(
          value: _Command.favorite,
          label: _favorites.contains(id) ? '取消收藏' : '收藏',
          icon: Icons.star_outline,
        ),
      ],
    );
    if (!mounted || !row.mounted) return;
    if (result == _Command.rename) {
      await _rename(row, id);
    } else {
      if (result == _Command.favorite) {
        setState(() {
          if (!_favorites.add(id)) _favorites.remove(id);
        });
      }
      _focusAfterLayout(_results.contains(id) ? _rows[id] : _search);
    }
  }

  Future<void> _rename(BuildContext origin, int id) async {
    final form = GlobalKey<_NameFieldState>();
    final name = await showOhosDialog<String>(
      context: origin,
      title: '重命名',
      contentWidget: _NameField(
        key: form,
        name: _names[id],
        taken: (value) => _names.any((n) => n != _names[id] && n == value),
      ),
      actions: [
        OhosDialogAction(
          label: '取消',
          onPressed: () => form.currentState?.cancel(),
        ),
        OhosDialogAction(
          label: '保存',
          onPressed: () => form.currentState?.submit(),
        ),
      ],
    );
    if (!mounted) return;
    if (name != null && name != _names[id]) {
      setState(() {
        _undo = (id, _names[id]);
        _names[id] = name;
        _selected = id;
      });
    }
    _focusAfterLayout(_results.contains(id) ? _rows[id] : _search);
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return OhosDeviceScope(
      device: _device,
      child: Scaffold(
        backgroundColor: theme.backgroundColor,
        body: SafeArea(
          child: OhosAdaptivePanes(
            showDetail: _showDetail,
            navigation: _categories(theme, vertical: true),
            list: _list(theme),
            detail: Builder(builder: (context) => _detail(context, theme)),
            frameBuilder: (context, layout, panes) {
              final reading = layout == OhosPaneLayout.single && _showDetail;
              final sidebar = layout == OhosPaneLayout.navigationListDetail;
              return PopScope(
                canPop: !reading,
                onPopInvokedWithResult: (popped, _) {
                  if (!popped && reading) _returnToList();
                },
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(
                      LogicalKeyboardKey.keyF,
                      control: true,
                      includeRepeats: false,
                    ): () =>
                        _returnToList(search: true),
                    const SingleActivator(
                      LogicalKeyboardKey.escape,
                      includeRepeats: false,
                    ): () {
                      if (_search.hasFocus) {
                        _search.unfocus();
                      } else if (reading) {
                        _returnToList();
                      } else {
                        Navigator.maybePop(context);
                      }
                    },
                  },
                  child: LayoutBuilder(
                    builder: (context, bounds) {
                      final short = bounds.maxHeight < 300;
                      return Column(
                        children: [
                          Offstage(
                            offstage: bounds.maxHeight < 148,
                            child: _toolbar(
                              context,
                              theme,
                              reading,
                              !sidebar && (_pc || short),
                            ),
                          ),
                          Expanded(child: panes),
                          if (!_pc && !short && !keyboard && !reading)
                            _categories(theme, vertical: false),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _toolbar(
    BuildContext context,
    OhosThemeData theme,
    bool reading,
    bool filter,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          OhosIconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: reading ? '返回列表' : '返回',
            onPressed: reading
                ? () => _returnToList()
                : () => Navigator.maybePop(context),
          ),
          Expanded(
            child: Text(
              '项目资料',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.titleLarge?.copyWith(
                fontSize: _pc ? 22 : 24,
                color: theme.textPrimaryColor,
              ),
            ),
          ),
          if (filter && !reading)
            OhosIconButton(
              tooltip: _favoritesOnly ? '查看全部' : '仅看收藏',
              icon: Icon(_favoritesOnly ? Icons.star : Icons.star_outline),
              onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
            ),
          if (_undo != null)
            OhosIconButton(
              tooltip: '撤销重命名',
              icon: const Icon(Icons.undo),
              onPressed: () => setState(() {
                final (id, name) = _undo!;
                _names[id] = name;
                _undo = null;
              }),
            ),
          OhosPressFeedback(
            onTap: () => setState(() {
              _previewDevice = _pc ? OhosDeviceType.phone : OhosDeviceType.pc;
            }),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Icon(
                      _pc ? Icons.laptop : Icons.phone_android,
                      size: 18,
                      color: theme.highlightColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _pc ? 'PC' : '手机',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: theme.highlightColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categories(OhosThemeData theme, {required bool vertical}) {
    Widget category(bool favorite) {
      final selected = favorite == _favoritesOnly;
      final color = selected ? theme.highlightColor : theme.textSecondaryColor;
      return Semantics(
        selected: selected,
        child: OhosPressFeedback(
          onTap: () => setState(() {
            _favoritesOnly = favorite;
            _showDetail = false;
          }),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: selected
                  ? theme.policy.tint(theme.highlightColor, .1)
                  : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: vertical
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Icon(
                  favorite ? Icons.star_outline : Icons.folder_outlined,
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    favorite ? '收藏' : '全部',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: _pc ? 14 : 16,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (selected && theme.usesOutlines)
                  Icon(Icons.check, size: 16, color: color),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8),
      child: vertical
          ? SingleChildScrollView(
              child: Column(children: [category(false), category(true)]),
            )
          : Row(
              children: [
                Expanded(child: category(false)),
                Expanded(child: category(true)),
              ],
            ),
    );
  }

  Widget _list(OhosThemeData theme) {
    final ids = _results;
    return ColoredBox(
      color: theme.cardColor,
      child: Column(
        children: [
          Container(
            color: theme.backgroundColor,
            padding: const EdgeInsets.all(12),
            child: Focus(
              canRequestFocus: false,
              onKeyEvent: (_, event) {
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.arrowDown &&
                    ids.isNotEmpty &&
                    _query.value.composing.isCollapsed) {
                  _rows[ids.first].requestFocus();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: OhosSearchBar(
                hintText: '搜索资料',
                controller: _query,
                focusNode: _search,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) {
                  if (ids.isNotEmpty) _rows[ids.first].requestFocus();
                },
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              primary: false,
              child: Column(
                children: [
                  if (ids.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        '没有匹配的资料',
                        style: theme.typography.bodyMedium,
                      ),
                    ),
                  for (final id in ids)
                    Builder(
                      key: ValueKey('row-$id'),
                      builder: (row) {
                        final selected = _selected == id;
                        return ColoredBox(
                          color: selected
                              ? theme.policy.tint(theme.highlightColor, .08)
                              : Colors.transparent,
                          child: OhosListTile(
                            key: ValueKey('file-$id'),
                            focusNode: _rows[id],
                            density: _pc
                                ? OhosListTileDensity.compact
                                : OhosListTileDensity.regular,
                            leading: Icon(
                              selected && theme.usesOutlines
                                  ? Icons.check
                                  : _favorites.contains(id)
                                  ? Icons.star
                                  : Icons.description_outlined,
                            ),
                            title: Text(
                              _names[id],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            selected: selected,
                            trailing: Builder(
                              builder: (button) => OhosIconButton(
                                icon: const Icon(Icons.more_horiz),
                                tooltip: '更多操作',
                                size: _pc ? 40 : 48,
                                onPressed: () => _menu(button, id, null),
                              ),
                            ),
                            onTap: () => _open(id),
                            onContextMenu: (point) => _menu(row, id, point),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(BuildContext context, OhosThemeData theme) {
    final id = _selected;
    return ColoredBox(
      color: theme.cardColor,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(24),
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.article_outlined,
                  color: theme.highlightColor,
                  size: 36,
                ),
                const SizedBox(height: 16),
                Text(
                  _names[id],
                  style: theme.typography.titleLarge?.copyWith(
                    fontSize: _pc ? 22 : 24,
                    color: theme.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _files[id].$2,
                  style: theme.typography.bodyLarge?.copyWith(
                    fontSize: _pc ? 14 : 16,
                    height: 1.6,
                    color: theme.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                OhosButton(
                  shape: _pc
                      ? OhosButtonShape.rounded
                      : OhosButtonShape.capsule,
                  minSize: _pc ? null : const Size(120, 48),
                  onPressed: () => _rename(context, id),
                  child: const Text('编辑名称'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NameField extends StatefulWidget {
  const _NameField({super.key, required this.name, required this.taken});

  final String name;
  final bool Function(String value) taken;
  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final _controller = TextEditingController(text: widget.name);
  final _focus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.name.length,
    );
    _focus.requestFocus();
  }

  void cancel() {
    if (ModalRoute.isCurrentOf(context) == true) Navigator.pop(context);
  }

  void submit() {
    if (ModalRoute.isCurrentOf(context) != true ||
        !_controller.value.composing.isCollapsed) {
      return;
    }
    final name = _controller.text.trim();
    if (name.isEmpty || widget.taken(name)) {
      setState(() => _error = name.isEmpty ? '请输入名称' : '名称已存在');
      _focus.requestFocus();
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OhosTextField(
        variant: OhosDeviceScope.deviceOf(context) == OhosDeviceType.pc
            ? OhosTextFieldVariant.inline
            : OhosTextFieldVariant.filled,
        controller: _controller,
        focusNode: _focus,
        hintText: '资料名称',
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => submit(),
      ),
      // Inline fields intentionally suppress InputDecoration.errorText.
      if (_error != null)
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              style: TextStyle(
                color: OhosTheme.of(context).dangerColor,
                fontSize: 14,
              ),
            ),
          ),
        ),
    ],
  );
}
