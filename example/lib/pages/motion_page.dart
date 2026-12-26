import 'dart:async';
import 'dart:convert';
import 'dart:ui' show FrameTiming;
import '../src/material_compat.dart';
import 'package:flutter/services.dart';
import 'package:harmony_ui/harmony_ui.dart';

import '../scenes/scene_frame.dart';
import '../desktop/light_page.dart';
import '../desktop/settings_page.dart';
import '../desktop/experience.dart';
import 'adaptive_workspace_page.dart';

class MotionEntry extends StatelessWidget {
  const MotionEntry({super.key});

  @override
  Widget build(BuildContext context) => OhosButton(
    onPressed: () => Navigator.of(context).push(
      OhosPageRoute<void>(
        context: context,
        settings: const RouteSettings(name: '动效与转场'),
        builder: (_) => const MotionPage(title: '沿岸手记'),
      ),
    ),
    child: const Text('打开沿岸手记'),
  );
}

/// 同一组照片分别作为持续元素和有边界的容器，方便比较两种转场。
class MotionPage extends StatelessWidget {
  const MotionPage({super.key, this.title = '动效与转场'});
  final String title;

  @override
  Widget build(BuildContext context) =>
      SceneFrame(title: title, maxWidth: 640, body: const MotionExamples());
}

/// 作为独立页面或场景分区使用，始终由外层画廊管理导航和主题。
class MotionExamples extends StatefulWidget {
  const MotionExamples({super.key});

  @override
  State<MotionExamples> createState() => _MotionExamplesState();
}

class _MotionExamplesState extends State<MotionExamples> {
  final _notes = [...coastNames];
  final _anchors = {
    for (final name in [
      '搜索与页面转场',
      '一镜到底与手势',
      '新建转场',
      '弹簧与形变',
      '同层切换',
      '分组进出场',
      '弹层与反馈',
      '控件微动效',
      '图标动效',
      '列表增删与重排',
      '帧耗时检测',
    ])
      name: GlobalKey(),
  };

  Future<void> _directory() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      sheetAnimationStyle: OhosMotion.overlay(context),
      builder: (ctx) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('动效目录', style: OhosTheme.of(ctx).typography.titleMedium),
          for (final name in [
            ..._anchors.keys,
            '标题联动与侧滑',
            '沉浸光感',
            '自适应与折叠',
            '体验设置',
          ])
            OhosListTile(
              title: Text(name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(ctx, name),
            ),
        ],
      ),
    );
    if (!mounted || picked == null) return;
    final target = _anchors[picked]?.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: OhosMotion.duration(context, OhosMotion.complex),
        curve: OhosMotion.responsive,
      );
      return;
    }
    if (picked == '标题联动与侧滑') {
      await _open<void>(OhosPageTransition.hierarchy, _Notes(_notes));
      return;
    }
    final experience = Experience.maybeOf(context);
    final page = picked == '沉浸光感'
        ? const LightPage()
        : picked == '自适应与折叠'
        ? const AdaptiveWorkspacePage()
        : const SettingsPage();
    await Navigator.of(context).push(
      OhosPageRoute<void>(
        context: context,
        settings: RouteSettings(name: picked == '自适应与折叠' ? '手机与电脑' : picked),
        builder: (_) => experience == null ? Experience(child: page) : page,
      ),
    );
  }

  bool _alternate = false;

  Future<T?> _open<T>(OhosPageTransition type, Widget page) =>
      Navigator.of(context).push<T>(
        OhosPageRoute<T>(
          context: context,
          transition: type,
          builder: (_) => page,
        ),
      );

  Future<void> _write(OhosPageTransition type) async {
    final edit = type == OhosPageTransition.edit;
    final title = await _open<String>(
      type,
      _Editor(initial: edit ? _notes.first : ''),
    );
    if (!mounted || title == null) return;
    setState(() {
      if (edit) {
        _notes[0] = title;
      } else {
        _notes.insert(0, title);
      }
    });
    showOhosToast(context, '已保存');
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final entries = <Widget>[
      if (!OhosMotion.enabledOf(context))
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text('当前外观或系统设置已关闭装饰动效，操作结果会直接显示。'),
        ),
      Row(
        key: _anchors['搜索与页面转场'],
        children: [
          Expanded(
            child: OhosPressFeedback(
              key: const ValueKey('motion-search'),
              semanticLabel: '用搜索框查找',
              onTap: () => _open<void>(
                OhosPageTransition.search,
                _Search(_notes, shared: true),
              ),
              child: const OhosSearchTransition(
                tag: 'coast-search',
                child: ExcludeFocus(
                  child: IgnorePointer(child: OhosSearchBar(hintText: '搜索手记')),
                ),
              ),
            ),
          ),
          OhosIconButton(
            tooltip: '从图标搜索',
            icon: const Icon(Icons.search),
            onPressed: () =>
                _open<void>(OhosPageTransition.search, _Search(_notes)),
          ),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: Text(
              '一镜到底',
              key: _anchors['一镜到底与手势'],
              style: theme.typography.titleSmall,
            ),
          ),
          OhosButton(
            style: OhosButtonStyle.text,
            onPressed: _directory,
            child: const Text('动效目录'),
          ),
          OhosIconButton(
            tooltip: '切换照片',
            icon: OhosSymbolTransition(
              active: _alternate,
              child: Icon(_alternate ? Icons.wb_sunny : Icons.wb_twilight),
            ),
            onPressed: () => setState(() => _alternate = !_alternate),
          ),
        ],
      ),
      Row(
        children: [
          for (final container in [false, true]) ...[
            if (container) const SizedBox(width: 12),
            Expanded(
              child: OhosPressFeedback(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _open<void>(
                  OhosPageTransition.shared,
                  _Preview(container, _alternate),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 134,
                      width: double.infinity,
                      child: _Photo(container, _alternate),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      container ? '共享容器' : '共享元素',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 16),
      OhosCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            OhosListTile(
              title: OhosTransitionSwitcher(
                type: OhosTransitionType.fadeThrough,
                child: Text(
                  _notes.first,
                  key: ValueKey(_notes.first),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _write(OhosPageTransition.edit),
            ),
            OhosListTile(
              title: const Text('全部手记'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  _open<void>(OhosPageTransition.hierarchy, _Notes(_notes)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        '点照片打开大图，双指缩放或旋转，下拉返回。点太阳图标切换照片，观察共享动势。点手记标题进入编辑，点「全部手记」体验分组进场和列表侧滑。',
      ),
      const SizedBox(height: 16),
      Wrap(
        key: _anchors['新建转场'],
        spacing: 8,
        runSpacing: 8,
        children: [
          OhosButton(
            onPressed: () => _write(OhosPageTransition.create),
            child: const Text('底部新建'),
          ),
          OhosButton(
            onPressed: () => _write(OhosPageTransition.createFromSide),
            child: const Text('侧边新建'),
          ),
          OhosButton(
            onPressed: () => _write(OhosPageTransition.createInHierarchy),
            child: const Text('层级新建'),
          ),
        ],
      ),
      const SizedBox(height: 20),
      _MotionLab(_anchors),
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          key: const PageStorageKey('motion-examples'),
          physics: OhosScrollPhysics.maybeOf(context),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < entries.length; i++)
                OhosStaggeredTransition(
                  index: i,
                  count: entries.length,
                  child: entries[i],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.container, this.alternate, {this.large = false});
  final bool container;
  final bool alternate;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final i = (alternate ? 2 : 0) + (container ? 1 : 0);
    final picture = OhosTransitionSwitcher(
      type: OhosTransitionType.sharedMotion,
      offset: const Offset(.15, 0),
      turns: .025,
      child: SizedBox.expand(
        key: ValueKey(i),
        child: ScenePhoto(i, label: coastNames[i]),
      ),
    );
    if (!container) {
      return OhosSharedElement(tag: 'coast-photo', child: picture);
    }
    final cardColor = OhosTheme.of(context).cardColor;
    final titleColor = OhosTheme.of(context).textPrimaryColor;
    Widget face(double t) => Stack(
      fit: StackFit.expand,
      children: [
        picture,
        Align(
          alignment: Alignment.bottomCenter,
          child: ColoredBox(
            color: cardColor,
            child: Padding(
              padding: EdgeInsets.all(6 + 10 * t),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  coastNames[i],
                  style: TextStyle(fontSize: 14 + 4 * t, color: titleColor),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return OhosSharedContainer(
      tag: 'coast-card',
      radius: large ? 30 : 16,
      flightBuilder: (_, t) => face(t),
      child: face(large ? 1 : 0),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.container, this.alternate);
  final bool container;
  final bool alternate;
  @override
  Widget build(BuildContext context) => OhosScaffold(
    appBar: const OhosAppBar(title: Text('照片预览')),
    body: OhosGestureTransition(
      elastic: true,
      onDismiss: () => Navigator.of(context).maybePop(),
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: _Photo(container, alternate, large: true),
        ),
      ),
    ),
  );
}

class _Notes extends StatelessWidget {
  const _Notes(this.notes);
  final List<String> notes;

  @override
  Widget build(BuildContext context) => OhosScaffold(
    body: CustomScrollView(
      physics: OhosMotion.enabledOf(context)
          ? const OhosScrollPhysics(parent: AlwaysScrollableScrollPhysics())
          : null,
      slivers: [
        const OhosSliverAppBar(title: '全部手记'),
        SliverList.builder(
          itemCount: notes.length,
          itemBuilder: (context, i) => OhosStaggeredTransition(
            index: i,
            count: notes.length,
            child: OhosListItem(
              actions: [
                OhosSwipeAction(
                  icon: const Icon(Icons.bookmark_add_outlined),
                  onTap: () => showOhosToast(context, '已标记 ${notes[i]}'),
                ),
              ],
              child: ColoredBox(
                color: OhosTheme.of(context).backgroundColor,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 76,
                        child: ScenePhoto(
                          i % coastNames.length,
                          label: notes[i],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          notes[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Search extends StatefulWidget {
  const _Search(this.notes, {this.shared = false});
  final List<String> notes;
  final bool shared;
  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final matches = widget.notes.where((name) => name.contains(query));
    return OhosScaffold(
      appBar: const OhosAppBar(title: Text('查找手记')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OhosSearchTransition(
            tag: widget.shared ? 'coast-search' : null,
            child: OhosSearchBar(
              hintText: '搜索手记',
              onChanged: (value) => setState(() => query = value),
              onCancel: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 12),
          if (matches.isEmpty) const Text('没有匹配的手记'),
          for (final name in matches) OhosListTile(title: Text(name)),
        ],
      ),
    );
  }
}

class _Editor extends StatefulWidget {
  const _Editor({required this.initial});
  final String initial;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late String title = widget.initial;
  @override
  Widget build(BuildContext context) => OhosScaffold(
    appBar: OhosAppBar.editable(
      title: Text(widget.initial.isEmpty ? '新建手记' : '编辑手记'),
      onCancel: () => Navigator.of(context).maybePop(),
      onSave: title.trim().isEmpty
          ? null
          : () => Navigator.of(context).pop(title.trim()),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: OhosTextField(
        hintText: '手记标题',
        initialValue: widget.initial,
        onChanged: (value) => setState(() => title = value),
      ),
    ),
  );
}

/// 局部动效可在不离开场景的情况下反复操作。
class _MotionLab extends StatefulWidget {
  const _MotionLab(this.anchors);
  final Map<String, GlobalKey> anchors;
  @override
  State<_MotionLab> createState() => _MotionLabState();
}

class _MotionLabState extends State<_MotionLab>
    with SingleTickerProviderStateMixin {
  final _menu = GlobalKey();
  bool checked = false;
  bool selected = false;
  bool switched = false;
  int next = 4;
  final rows = [1, 2, 3];
  int symbol = 0;
  bool favorite = false;

  final _dismissPopup = ValueNotifier(0);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _dismissPopup.value++;
      });
    }
  }

  late final _group = AnimationController(
    vsync: this,
    duration: OhosMotion.page,
    value: 1,
  );
  final _anchor = GlobalKey();
  bool _right = false;
  bool _shown = true;

  void _showGroup(bool show, bool animate) {
    setState(() => _shown = show);
    if (!animate) {
      _group.value = show ? 1 : 0;
    } else if (show) {
      _group.forward(from: 0);
    } else {
      _group.reverse();
    }
  }

  bool _alternate = false;
  int _mode = 0;

  @override
  void dispose() {
    _dismissPopup.value++;
    _dismissPopup.dispose();
    _group.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final enabled = OhosMotion.enabledOf(context);
    final types = [
      OhosTransitionType.crossFade,
      OhosTransitionType.fadeThrough,
      OhosTransitionType.sharedMotion,
    ];
    Widget heading(String label) => Padding(
      key: widget.anchors[label],
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(label, style: theme.typography.titleSmall),
    );
    Widget button(
      String label,
      VoidCallback onPressed, {
      Key? key,
      String? sample,
    }) {
      final child = OhosButton(
        key: key,
        onPressed: onPressed,
        style: OhosButtonStyle.tonal,
        child: Text(label),
      );
      return sample == null
          ? child
          : SizedBox(key: ValueKey('sample:$sample'), child: child);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading('弹簧与形变'),
        SceneSurface(
          child: OhosPressFeedback(
            semanticLabel: '切换弹簧方向',
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _right = !_right),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  SizedBox(
                    height: 60,
                    child: OhosSpringBuilder(
                      value: _right ? .65 : -.65,
                      spring: const OhosSpring(),
                      builder: (context, value, child) => Align(
                        alignment: Alignment(value, 0),
                        child: SizedBox.square(
                          dimension: 48,
                          child: OhosElasticTransform(
                            displacement: Offset(
                              ((_right ? .65 : -.65) - value) * 150,
                              0,
                            ),
                            child: child!,
                          ),
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.highlightColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.sailing,
                          color: theme.onHighlightColor,
                        ),
                      ),
                    ),
                  ),
                  const Text('连续点按小船，比较回弹和不同曲线的速度。'),
                  const SizedBox(height: 16),
                  MotionCurveBars(expanded: _right),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        heading('同层切换'),
        OhosSegmentedButton<int>(
          segments: const [
            OhosSegment(value: 0, label: '交叉淡变'),
            OhosSegment(value: 1, label: '错时淡变'),
            OhosSegment(value: 2, label: '共享动势'),
          ],
          selected: _mode,
          onSelected: (i) => setState(() {
            _mode = i;
            _alternate = !_alternate;
          }),
        ),
        const SizedBox(height: 12),
        OhosPressFeedback(
          semanticLabel: '重播同层切换',
          onTap: () => setState(() => _alternate = !_alternate),
          borderRadius: BorderRadius.circular(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 136,
              child: OhosTransitionSwitcher(
                type: types[_mode],
                offset: const Offset(.18, 0),
                turns: .03,
                child: SizedBox.expand(
                  key: ValueKey(_alternate),
                  child: ScenePhoto(
                    _alternate ? 4 : 5,
                    label: coastNames[_alternate ? 4 : 5],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        heading('分组进出场'),
        Visibility(
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          visible: enabled || _shown,
          child: Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: OhosStaggeredTransition(
                      animation: _group,
                      index: i,
                      count: 4,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ScenePhoto(i, label: coastNames[i]),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            button('依次退出', () => _showGroup(false, enabled)),
            button('重新入场', () => _showGroup(true, enabled)),
          ],
        ),
        const SizedBox(height: 20),
        heading('弹层与反馈'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            button(
              '气泡',
              () {
                _dismissPopup.value++;
                showOhosPopup(
                  context: context,
                  targetKey: _anchor,
                  dismissSignal: _dismissPopup,
                  content: '照片已收藏',
                );
              },
              key: _anchor,
              sample: 'showOhosPopup',
            ),
            button(
              '菜单',
              () => showOhosMenu<int>(
                context: context,
                anchor: _menu,
                items: const [
                  OhosMenuItem(label: '收藏', value: 1),
                  OhosMenuItem(label: '移到相册', value: 2),
                ],
              ),
              key: _menu,
              sample: 'showOhosMenu',
            ),
            button(
              '操作提示',
              () => showOhosSnackBar(
                context,
                message: '已归档',
                actionLabel: '撤销',
                onAction: () => showOhosToast(context, '已撤销'),
              ),
              sample: 'showOhosSnackBar',
            ),
            button(
              '轻提示',
              () => showOhosToast(context, '已加入沿岸相册'),
              sample: 'showOhosToast',
            ),
            button(
              '弹窗',
              () => showOhosDialog<void>(
                context: context,
                title: '照片信息',
                content: '拍摄地点 · 海岸步道',
                actions: [
                  OhosDialogAction(
                    label: '知道了',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              sample: 'showOhosDialog',
            ),
            for (final (label, type) in [
              ('居中面板', OhosSheetType.center),
              ('侧边面板', OhosSheetType.side),
              ('锚点面板', OhosSheetType.popup),
              ('全屏面板', OhosSheetType.contentCover),
            ])
              Builder(
                builder: (ctx) => button(
                  label,
                  () => showOhosBottomSheet(
                    context: ctx,
                    title: label,
                    anchor: ctx,
                    type: type,
                    content: Builder(
                      builder: (panel) => Center(
                        child: OhosButton(
                          onPressed: () => Navigator.of(panel).pop(),
                          child: const Text('收起面板'),
                        ),
                      ),
                    ),
                  ),
                  sample: 'showOhosBottomSheet',
                ),
              ),
            button(
              '半模态',
              () => showOhosBottomSheet(
                context: context,
                title: '沿岸路线',
                dismissLabel: '关闭',
                content: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('从礁岛灯塔出发，沿步道走到日落海崖。'),
                ),
              ),
              sample: 'showOhosBottomSheet',
            ),
          ],
        ),
        const SizedBox(height: 20),
        heading('控件微动效'),
        SceneSurface(
          child: Column(
            children: [
              OhosListTile(
                title: const Text('勾选轨迹'),
                trailing: OhosCheckbox(
                  value: checked,
                  onChanged: (v) => setState(() => checked = v),
                ),
              ),
              OhosListTile(
                title: const Text('切换选中项'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final v in [false, true])
                      OhosRadio(
                        value: selected == v,
                        onChanged: (_) => setState(() => selected = v),
                      ),
                  ],
                ),
              ),
              OhosListTile(
                title: const Text('开关联动'),
                trailing: OhosSwitch(
                  value: switched,
                  onChanged: (v) => setState(() => switched = v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        heading('图标动效'),
        OhosSegmentedButton<int>(
          selected: symbol,
          segments: const [
            OhosSegment(value: 0, label: '弹跳'),
            OhosSegment(value: 1, label: '缩放'),
            OhosSegment(value: 2, label: '旋转'),
          ],
          onSelected: (v) => setState(() {
            symbol = v;
            favorite = !favorite;
          }),
        ),
        Center(
          child: OhosIconButton(
            tooltip: '切换收藏',
            icon: OhosSymbolTransition(
              effect: OhosSymbolEffect.values[symbol],
              active: favorite,
              child: Icon(
                favorite ? Icons.favorite : Icons.favorite_border,
                color: theme.highlightColor,
              ),
            ),
            onPressed: () => setState(() => favorite = !favorite),
          ),
        ),
        const SizedBox(height: 20),
        heading('列表增删与重排'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            button(
              '插入',
              () => setState(() {
                if (rows.length < 8) rows.insert(0, next++);
              }),
            ),
            button(
              '移除',
              () => setState(() {
                if (rows.isNotEmpty) rows.removeAt(0);
              }),
            ),
            button(
              '重排',
              () => setState(() {
                if (rows.length > 1) rows.add(rows.removeAt(0));
              }),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OhosMotionList<int>(
          items: rows,
          idOf: (row) => row,
          itemExtent: 64,
          itemBuilder: (context, row) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: SceneSurface(
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.waves),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '海岸记录 $row',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  OhosIconButton(
                    tooltip: '置顶 $row',
                    icon: const Icon(Icons.vertical_align_top),
                    onPressed: () => setState(() {
                      if (rows.remove(row)) rows.insert(0, row);
                    }),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        heading('帧耗时检测'),
        const _TimingPanel(),
      ],
    );
  }
}

/// 布局专题与场景页共用同一组曲线，和上方的弹簧同步启动。
class MotionCurveBars extends StatelessWidget {
  const MotionCurveBars({super.key, required this.expanded});
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = OhosTheme.of(context);
    final List<(Curve, Duration, String)> rows = <(Curve, Duration, String)>[
      (OhosGeometry.spring, OhosGeometry.durationPress, '按下反馈 · spring 90ms'),
      (
        OhosGeometry.easeOut,
        OhosGeometry.durationShort,
        '普通转场 · easeOut 200ms',
      ),
      (OhosGeometry.sharedElement, OhosGeometry.durationMedium, '共享转场 · 300ms'),
      (OhosMotion.responsive, OhosMotion.page, '页面转场 · 350ms'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (curve, duration, label) in rows) ...[
          Text(
            label,
            style: TextStyle(color: theme.textSecondaryColor, fontSize: 12),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: expanded ? .85 : .2),
            duration: OhosMotion.duration(context, duration),
            curve: curve,
            builder: (context, value, child) => Container(
              height: 10,
              decoration: BoxDecoration(
                color: theme.policy.tint(theme.highlightColor, .1),
                borderRadius: BorderRadius.circular(5),
              ),
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: value.clamp(0.0, 1.0),
                child: child,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.highlightColor,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// 帧预算按单个流水线阶段统计，不能从两段耗时之和推断掉帧。
Map<String, num> summarizeFrames(List<FrameTiming> frames, double refreshRate) {
  if (frames.isEmpty || !refreshRate.isFinite || refreshRate <= 0) return {};
  int micros(FrameTiming f) => f.buildDuration > f.rasterDuration
      ? f.buildDuration.inMicroseconds
      : f.rasterDuration.inMicroseconds;
  final times = frames.map(micros).toList()..sort();
  final budget = 1000000 / refreshRate;
  return {
    'refreshHz': refreshRate,
    'frames': times.length,
    'budgetMs': budget / 1000,
    'overBudget': times.where((t) => t > budget).length,
    'p95Ms': times[(times.length * .95).ceil() - 1] / 1000,
    'worstMs': times.last / 1000,
  };
}

class _TimingPanel extends StatefulWidget {
  const _TimingPanel();
  @override
  State<_TimingPanel> createState() => _TimingPanelState();
}

class _TimingPanelState extends State<_TimingPanel> {
  final frames = <FrameTiming>[];
  Timer? timer;
  Map<String, num>? report;
  double rate = 0;
  void _collect(List<FrameTiming> batch) {
    frames.addAll(batch);
  }

  void _stop() {
    if (timer == null) return;
    WidgetsBinding.instance.removeTimingsCallback(_collect);
    timer?.cancel();
    timer = null;
    if (mounted) setState(() => report = summarizeFrames(frames, rate));
  }

  void _start() {
    frames.clear();
    rate = View.of(context).display.refreshRate;
    WidgetsBinding.instance.addTimingsCallback(_collect);
    setState(() {
      report = null;
      timer = Timer(const Duration(seconds: 10), _stop);
    });
  }

  @override
  void dispose() {
    if (timer != null) WidgetsBinding.instance.removeTimingsCallback(_collect);
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = report;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '开始后重复点击、重排或滚动。记录本 Flutter 视图所在引擎 10 秒内上报的构建与光栅耗时，按较慢阶段统计。建议使用真机 Profile 包。',
        ),
        const SizedBox(height: 10),
        OhosButton(
          onPressed: timer == null ? _start : _stop,
          child: Text(timer == null ? '开始采集' : '停止采集'),
        ),
        if (data != null && data.isEmpty) const Text('未获得引擎帧数据，请在支持帧计时的设备上重试。'),
        if (data != null && data.isNotEmpty) ...[
          Text(
            "${data['refreshHz']!.toStringAsFixed(1)} Hz · ${data['frames']} 帧 · 超预算 ${data['overBudget']} 帧",
          ),
          Text(
            "P95 ${data['p95Ms']!.toStringAsFixed(2)} ms · 最慢 ${data['worstMs']!.toStringAsFixed(2)} ms",
          ),
          OhosButton(
            style: OhosButtonStyle.tonal,
            onPressed: () =>
                Clipboard.setData(ClipboardData(text: jsonEncode(data))),
            child: const Text('复制采集结果'),
          ),
        ],
      ],
    );
  }
}
