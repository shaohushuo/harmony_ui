// 42 个设计主题的最小可复现样本。默认跑布局检查，显式指定输出目录才写图。
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

const _output = String.fromEnvironment('VISUAL_OUT');
const _font = String.fromEnvironment('VISUAL_FONT');
const _icons = String.fromEnvironment('ICON_FONT');
const _family = _font == '' ? null : 'ReviewSans';

Future<void> _load(String family, String file) async {
  final data = File(file).readAsBytesSync();
  await (FontLoader(
    family,
  )..addFont(Future.value(ByteData.sublistView(data)))).load();
}

void _noop() {}
Widget _row(List<Widget> children) =>
    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: children);
Widget _column(List<Widget> children) =>
    Column(mainAxisSize: MainAxisSize.min, children: children);
const _labels = ['推荐', '关注', '收藏'];
const _colors = [
  Colors.red,
  Colors.orange,
  Colors.yellow,
  Colors.green,
  Colors.blue,
  Colors.purple,
];
const _actions = [
  Icons.favorite_border,
  Icons.share_outlined,
  Icons.delete_outline,
];
const _actionText = ['收藏', '分享', '删除'];

Map<String, Widget> _samples(ScrollController scroll, GlobalKey anchor) => {
  'bottomtab': OhosNavigationBar(
    currentIndex: 1,
    onDestinationSelected: (_) {},
    destinations: const [
      OhosNavigationDestination(icon: Icon(Icons.home_outlined), label: '首页'),
      OhosNavigationDestination(icon: Icon(Icons.explore), label: '发现'),
      OhosNavigationDestination(icon: Icon(Icons.person_outline), label: '我的'),
    ],
  ),
  'chipsgroup': DefaultTabController(
    length: 3,
    child: _column([
      OhosTabBar(tabs: [for (final l in _labels) Text(l)]),
      OhosChipGroup(
        items: [for (final l in _labels) OhosChipItem(label: Text(l))],
        onSelected: (_) {},
      ),
    ]),
  ),
  'titlebar': const OhosAppBar(
    leading: Icon(Icons.arrow_back),
    title: Text('设置'),
    actions: [Icon(Icons.more_horiz)],
  ),
  'swiper': const OhosPageIndicator(count: 5, currentIndex: 2),
  'text': const OhosText(
    '今天的阅读清单里，有一篇关于鸿蒙设计语言的文章。',
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
  ),
  'divider': _column([
    const OhosText('显示'),
    const SizedBox(height: 12),
    const OhosDivider(),
    const SizedBox(height: 12),
    const OhosText('声音'),
  ]),
  'subheader': OhosSubheader(
    title: '最近播放',
    secondaryTitle: '本周',
    trailing: '更多',
    onTrailingTap: _noop,
  ),
  'progress': _column([
    const OhosProgressIndicator.ring(value: 0.6, size: 48),
    const SizedBox(height: 16),
    const OhosProgressIndicator.linear(value: 0.6),
  ]),
  'alphabetindexer': Align(
    alignment: Alignment.centerRight,
    child: OhosAlphabetIndexer(
      indexer: 'ABCDEFGH'.split(''),
      selectedIndex: 3,
      size: const Size(24, 168),
      onSelected: (_) {},
    ),
  ),
  'scrollbar': OhosScrollbar(
    controller: scroll,
    thumbVisibility: true,
    child: ListView.builder(
      controller: scroll,
      itemCount: 16,
      itemExtent: 44,
      itemBuilder: (_, i) => Center(child: Text('第 ${i + 1} 项')),
    ),
  ),
  'badge': _row([
    for (final count in [1, 15, 100])
      OhosBadge(count: count, child: const Icon(Icons.mail_outline, size: 38)),
  ]),
  'toast': const SizedBox.shrink(),
  'component_snackbar': const SizedBox.shrink(),
  'popup': Align(
    alignment: Alignment.bottomRight,
    child: OhosButton(key: anchor, onPressed: _noop, child: const Text('扫码')),
  ),
  'datapanel': const SizedBox.square(
    dimension: 144,
    child: OhosDataPanel(values: [30, 18], strokeWidth: 14, child: Text('48%')),
  ),
  'qrcode': const OhosQrCode(data: 'harmony_ui', size: 160),
  'textclock': OhosTextClock(
    format: 'HH:mm:ss',
    clockSource: () => DateTime(2026, 1, 1, 10, 24, 36),
  ),
  'image': OhosImage(
    image: MemoryImage(File('assets/bigeditor/logo.png').readAsBytesSync()),
    width: 120,
    height: 120,
    selected: true,
  ),
  'blank': const SizedBox(
    height: 48,
    child: Row(
      children: [
        Text('存储空间'),
        Expanded(child: OhosBlank()),
        Text('128 GB'),
      ],
    ),
  ),
  'button': _row([
    OhosButton(onPressed: _noop, child: const Text('保存')),
    const OhosButton(onPressed: null, child: Text('保存')),
  ]),
  'select': OhosSelect<int>(
    options: [
      for (int i = 0; i < 3; i++) OhosSelectOption(label: _labels[i], value: i),
    ],
    value: 0,
    onChanged: (_) {},
  ),
  'togglebutton': _row([
    for (final v in [true, false])
      OhosToggleButton(value: v, onChanged: (_) {}, child: const Text('关注')),
  ]),
  'chips': _row([
    for (final v in [true, false])
      OhosChip(
        label: const Text('旅行'),
        selected: v,
        onPressed: _noop,
        allowClose: true,
        onClose: _noop,
      ),
  ]),
  'toolbar': OhosToolbar(
    activeIndex: 1,
    items: [
      for (int i = 0; i < 3; i++)
        OhosToolbarItem(
          state: OhosToolbarItemState.activated,
          icon: _actions[i],
          label: _actionText[i],
          onPressed: _noop,
        ),
    ],
  ),
  'component_actionbar': OhosActionBar(
    isExpand: true,
    primaryButton: const OhosActionBarButton(
      icon: Icon(Icons.play_arrow),
      onPressed: _noop,
    ),
    startButtons: const [
      OhosActionBarButton(icon: Icon(Icons.skip_previous), onPressed: _noop),
    ],
    endButtons: const [
      OhosActionBarButton(icon: Icon(Icons.skip_next), onPressed: _noop),
    ],
  ),
  'menu': const SizedBox.shrink(),
  'textselection': OhosSelectionToolbar.anchored(
    anchorAbove: const Offset(180, 145),
    anchorBelow: const Offset(180, 165),
    items: [
      for (int i = 0; i < 3; i++)
        OhosSelectionMenuItem(
          id: '$i',
          icon: _actions[i],
          label: _actionText[i],
          onSelected: _noop,
        ),
    ],
  ),
  'textinput': _column([
    const OhosTextField(hintText: '请输入名称'),
    const SizedBox(height: 16),
    const OhosTextField(
      initialValue: '工作笔记',
      variant: OhosTextFieldVariant.filled,
    ),
  ]),
  'search': const OhosSearchBar(hintText: '搜索联系人'),
  'counter': OhosCounter(value: 0, onChanged: (_) {}),
  'patternlock': OhosPatternLock(size: 170, onCompleted: (_) {}),
  'checkbox': _row([
    for (final v in [true, false]) OhosCheckbox(value: v, onChanged: (_) {}),
    const OhosCheckbox(value: true),
  ]),
  'toggleswitch': _row([
    for (final v in [true, false]) OhosSwitch(value: v, onChanged: (_) {}),
    const OhosSwitch(value: false),
  ]),
  'radio': _row([
    for (final v in [true, false]) OhosRadio(value: v, onChanged: (_) {}),
    const OhosRadio(value: true),
  ]),
  'rating': OhosRatingBar(value: 3.5, onChanged: (_) {}),
  'slider': OhosSlider(value: 42, onChanged: (_) {}),
  'picker': const OhosWheelPicker(
    columns: [
      OhosPickerColumn(
        labels: ['2024', '2025', '2026', '2027', '2028'],
        initialIndex: 2,
      ),
      OhosPickerColumn(labels: ['10', '11', '12', '01', '02'], initialIndex: 2),
    ],
  ),
  'color': OhosColorPicker(
    tabs: OhosColorPickerTab.values,
    colors: [
      for (final color in _colors)
        for (final level in [200, 400, 500, 700]) color[level]!,
    ],
    selectedColor: Colors.blue,
    onChanged: (_) {},
  ),
  'segmentbutton': OhosSegmentedButton<int>(
    segments: [
      for (int i = 0; i < 3; i++) OhosSegment(label: _labels[i], value: i),
    ],
    selected: 1,
    onSelected: (_) {},
  ),
  'list': _column([
    for (int i = 0; i < 3; i++)
      OhosListTile(
        title: Text(_labels[i]),
        trailing: const Icon(Icons.chevron_right),
        divider: i < 2,
        onTap: _noop,
      ),
  ]),
  'dialog': const SizedBox.shrink(),
  'bindsheet': const SizedBox.shrink(),
};

void _open(BuildContext c, String id, GlobalKey key) {
  switch (id) {
    case 'popup':
      showOhosPopup(context: c, content: '长按扫码支付', targetKey: key);
    case 'toast':
      showOhosToast(c, '已保存到相册');
    case 'component_snackbar':
      showOhosSnackBar(
        c,
        message: '已移至回收站',
        actionLabel: '撤销',
        onAction: _noop,
      );
    case 'menu':
      showOhosMenu<int>(
        context: c,
        position: const RelativeRect.fromLTRB(68, 24, 68, 0),
        items: [
          for (int i = 0; i < 3; i++)
            OhosMenuItem(
              label: _actionText[i],
              value: i,
              icon: _actions[i],
              danger: i == 2,
            ),
        ],
      );
    case 'dialog':
      showOhosDialog<void>(
        context: c,
        title: '删除记录？',
        content: '可在回收站中恢复。',
        actions: [
          for (final l in ['取消', '删除'])
            OhosDialogAction(label: l, onPressed: _noop),
        ],
      );
    case 'bindsheet':
      showOhosBottomSheet(
        context: c,
        title: '分享',
        type: OhosSheetType.bottom,
        content: const SizedBox(
          height: 126,
          child: Center(child: Text('选择分享方式')),
        ),
      );
  }
}

void main() {
  setUpAll(() async {
    if (_font.isNotEmpty) await _load('ReviewSans', _font);
    if (_icons.isNotEmpty) await _load('MaterialIcons', _icons);
  });
  final themes = {
    'light': OhosThemeData.light(fontFamily: _family),
    'dark': OhosThemeData.dark(fontFamily: _family),
    'ink': OhosThemeData.ink(fontFamily: _family),
    'ink-dark': OhosThemeData.ink(
      fontFamily: _family,
      brightness: Brightness.dark,
    ),
  };
  for (final (mode, width, scale) in [
    for (final name in themes.keys) ...[
      (name, 360.0, 1.0),
      (name, 320.0, 1.3),
      (name, 840.0, 1.0),
    ],
  ]) {
    testWidgets('官方控件逐项渲染 · $mode · $width × $scale', (tester) async {
      final previousShadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        final theme = themes[mode]!;
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        final anchor = GlobalKey();
        final samples = _samples(scroll, anchor);
        final image = samples['image']! as OhosImage;
        await tester.runAsync(() async {
          final stream = image.image.resolve(ImageConfiguration.empty);
          final done = Completer<void>();
          final listener = ImageStreamListener((info, _) {
            info.dispose();
            done.complete();
          }, onError: (e, st) => done.completeError(e, st));
          stream.addListener(listener);
          try {
            await done.future;
          } finally {
            stream.removeListener(listener);
          }
        });
        expect(samples, hasLength(42));
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        for (final item in samples.entries) {
          final id = item.key;
          final height = switch (id) {
            'dialog' || 'bindsheet' || 'color' => 432.0,
            'menu' || 'picker' || 'textselection' => 248.0,
            _ => 208.0,
          };
          tester.view.physicalSize = Size(
            width * 2,
            width == 360 ? height * 2 : 1280,
          );
          final boundary = GlobalKey();
          final host = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: OhosTheme(
                data: theme,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: ThemeData(
                    brightness: theme.brightness,
                    fontFamily: _family,
                  ),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: Scaffold(
                    key: host,
                    backgroundColor: theme.backgroundColor,
                    body: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            const {
                              'bottomtab',
                              'titlebar',
                              'toolbar',
                              'textselection',
                            }.contains(id)
                            ? 0
                            : 16,
                        vertical: 12,
                      ),
                      child: Center(child: item.value),
                    ),
                  ),
                ),
              ),
            ),
          );

          _open(host.currentContext!, id, anchor);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '$id/$mode');
          const overlays = {
            'dialog': '删除记录？',
            'menu': '分享',
            'toast': '已保存到相册',
            'bindsheet': '选择分享方式',
            'component_snackbar': '撤销',
            'popup': '长按扫码支付',
          };
          final target = overlays[id];
          final finder = target == null
              ? find.byWidget(item.value)
              : find.text(target);
          expect(finder, findsOneWidget, reason: id);
          final rect = tester.getRect(finder);
          expect(rect.isEmpty, isFalse, reason: id);
          expect(rect.left, greaterThanOrEqualTo(-0.01), reason: id);
          expect(rect.right, lessThanOrEqualTo(width + 0.01), reason: id);
          if (id == 'segmentbutton') expect(rect.height, lessThan(64));
          if (id == 'dialog') {
            expect(
              tester.getCenter(find.text('删除')).dy,
              tester.getCenter(find.text('取消')).dy,
            );
          }
          if (id == 'component_snackbar' && width == 840) {
            expect(tester.widget<SnackBar>(find.byType(SnackBar)).width, 400);
          }
          if (_output.isNotEmpty && width == 360) {
            await tester.runAsync(() async {
              final render =
                  boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final img = await render.toImage(pixelRatio: 2);
              try {
                final bytes = await img.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                final file = File('$_output/$mode/$id.png');
                if (const bool.fromEnvironment('VISUAL_CHECK')) {
                  expect(
                    bytes!.buffer.asUint8List(),
                    equals(file.readAsBytesSync()),
                    reason: file.path,
                  );
                } else {
                  await file.parent.create(recursive: true);
                  await file.writeAsBytes(bytes!.buffer.asUint8List());
                }
              } finally {
                img.dispose();
              }
            });
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 4));
        }
      } finally {
        debugDisableShadows = previousShadows;
      }
    });
  }
}
