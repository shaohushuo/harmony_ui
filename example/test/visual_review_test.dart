// 42 个设计主题的最小可复现样本。默认跑布局检查，显式指定输出目录才写图。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/example_qr_code.dart';

import 'cockpit_matrix.dart';

// Matrix mode uses the identical, unwrapped widget tree on both targets.
// The build option supplies the same raw string as the OHOS device API.
const _car = _device == 'car';
const _folds = bool.fromEnvironment('FOLD_MATRIX');
const _matrix = bool.fromEnvironment('DEVICE_MATRIX');
const _device = String.fromEnvironment(
  'HARMONY_UI_DEVICE',
  defaultValue: 'legacy',
);
// Noninteractive illustrations, including a title bar with plain Icons
// and a page indicator with no onSelected callback, must not consume focus.
const _passive = {
  'titlebar',
  'swiper',
  'text',
  'divider',
  'progress',
  'badge',
  'toast',
  'datapanel',
  'qrcode',
  'textclock',
  'image',
  'blank',
};
const _tv = _device == 'tv';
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
  'qrcode': const ExampleQrCode(data: 'harmony_ui', size: 160),
  'textclock': OhosTextClock(
    format: 'HH:mm:ss',
    clockSource: () => DateTime(2026, 1, 1, 10, 24, 36),
  ),
  'image': OhosImage(
    image: MemoryImage(File('../assets/bigeditor/logo.png').readAsBytesSync()),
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
  'menu': _folds || _tv || _car
      ? SizedBox(key: anchor, width: 32, height: 32)
      : const SizedBox.shrink(),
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
        anchor: _folds || _tv || _car ? key : null,
        position: _folds || _tv || _car
            ? null
            : const RelativeRect.fromLTRB(68, 24, 68, 0),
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
        type: _matrix ? null : OhosSheetType.bottom,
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
  final expectedIds =
      (jsonDecode(File('../doc/visual/review.json').readAsStringSync()) as Map)
          .keys;
  const windows = _tv
      ? [
          (480.0, 360.0, 1.0, false),
          (640.0, 360.0, 1.0, false),
          (800.0, 600.0, 1.3, true),
          (960.0, 540.0, 1.0, false),
          (1280.0, 720.0, 1.0, false),
          (1600.0, 900.0, 1.0, false),
          (1920.0, 1080.0, 1.0, false),
          (2560.0, 1080.0, 1.0, false),
        ]
      : _matrix
      ? [
          (320.0, 568.0, 1.3, false),
          (360.0, 780.0, 1.0, false),
          (480.0, 640.0, 1.0, false),
          (600.0, 720.0, 1.0, false),
          (780.0, 360.0, 1.0, false),
          (840.0, 640.0, 1.0, false),
          (1200.0, 800.0, 1.0, false),
          (1440.0, 900.0, 1.0, false),
          (360.0, 240.0, 1.0, false),
          (360.0, 640.0, 2.0, true),
        ]
      : [
          (360.0, 0.0, 1.0, false),
          (320.0, 640.0, 1.3, false),
          (840.0, 640.0, 1.0, false),
        ];
  final cases = _car
      ? (jsonDecode(
                  File(
                    '../test/fixtures/cockpit_windows.json',
                  ).readAsStringSync(),
                )
                as List)
            .cast<List>()
      : _folds
      ? (jsonDecode(
                  File('../test/fixtures/fold_windows.json').readAsStringSync(),
                )[_device]
                as List)
            .cast<List>()
      : [
          for (final (w, h, s, r) in windows) ['', w, h, 'none', [], [], s, r],
        ];
  for (final mode in themes.keys) {
    for (final pose in cases) {
      final width = (pose[1] as num).toDouble();
      final windowHeight = (pose[2] as num).toDouble();
      final scale = pose.length > 6 ? (pose[6] as num).toDouble() : 1.0;
      final rtl = pose.length > 7 && pose[7] == true;
      final slot =
          '${_folds ? "${pose.first}-" : ""}${width.toInt()}x${windowHeight.toInt()}';
      final axes = (pose[4] as List)
          .cast<num>()
          .map((v) => v.toDouble())
          .toList();
      final features = <ui.DisplayFeature>[
        for (final a in pose[3] == 'hinge' ? axes.take(1) : axes)
          ui.DisplayFeature(
            bounds: pose[3] == 'table'
                ? Rect.fromLTRB(0, a, width, a)
                : Rect.fromLTRB(
                    a,
                    0,
                    pose[3] == 'hinge' ? axes.last : a,
                    windowHeight,
                  ),
            type: pose[3] == 'hinge'
                ? ui.DisplayFeatureType.hinge
                : ui.DisplayFeatureType.fold,
            state: pose[3] == 'flat' || pose[3] == 'hinge'
                ? ui.DisplayFeatureState.postureFlat
                : ui.DisplayFeatureState.postureHalfOpened,
          ),
      ];
      testWidgets('官方控件逐项渲染 · $_device · $mode · $slot × $scale', (
        tester,
      ) async {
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
          expect(samples.keys, unorderedEquals(expectedIds));
          final failures = <String>[];
          final checks = <String, List<double>>{};
          final focus = <String, List<double>>{};
          tester.view.devicePixelRatio = 2;
          if (_folds) tester.view.displayFeatures = features;
          addTearDown(tester.view.reset);
          for (final item in samples.entries) {
            final id = item.key;
            final car = _car
                ? ValueNotifier(cockpitSample(pose[3], OhosTravelState.parked))
                : null;
            if (car != null) addTearDown(car.dispose);
            final height = switch (id) {
              'dialog' || 'bindsheet' || 'color' => 432.0,
              'menu' || 'picker' || 'textselection' => 248.0,
              _ => 208.0,
            };
            tester.view.physicalSize = Size(
              width * 2,
              (windowHeight == 0 ? height : windowHeight) * 2,
            );
            final boundary = GlobalKey();
            final host = GlobalKey();
            final body = Padding(
              key: host,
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
              child: Center(
                child: _car && cockpitOverlays.contains(id) && id != 'popup'
                    ? Stack(
                        alignment: Alignment.center,
                        children: [const Text('行程概览'), item.value],
                      )
                    : item.value,
              ),
            );
            final app = OhosTheme(
              data: theme,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  brightness: theme.brightness,
                  fontFamily: _family,
                ),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scale),
                    disableAnimations:
                        rtl || MediaQuery.disableAnimationsOf(context),
                  ),
                  child: rtl
                      ? Directionality(
                          textDirection: TextDirection.rtl,
                          child: child!,
                        )
                      : child!,
                ),
                home: _folds || _tv || _car
                    ? OhosScaffold(body: body)
                    : Scaffold(
                        backgroundColor: theme.backgroundColor,
                        body: body,
                      ),
              ),
            );
            await tester.pumpWidget(
              RepaintBoundary(
                key: boundary,
                child: car == null
                    ? app
                    : ValueListenableBuilder<OhosCockpitData>(
                        valueListenable: car,
                        builder: (_, data, child) =>
                            OhosCockpitScope(data: data, child: child!),
                        child: app,
                      ),
              ),
            );

            if (_matrix) {
              final device = OhosDeviceScope.deviceOf(host.currentContext!);
              expect(device, switch (_device) {
                'phone' => OhosDeviceType.phone,
                '2in1' => OhosDeviceType.pc,
                _ => null,
              }, reason: id);
            }
            if (_tv) {
              expect(OhosDeviceScope.isVisionOf(host.currentContext!), isTrue);
              expect(
                tester.getRect(find.byKey(host)),
                Rect.fromLTRB(56, 27, width - 56, windowHeight - 27),
                reason: id,
              );
            }
            if (_folds &&
                (pose.first == 'tabletop' || pose.first == 'pc-table')) {
              // Change only the view signal. No pumpWidget, device overrides
              // or rebuilding the sample between these four transitions.
              final original = host.currentContext!;
              final sample = tester.element(find.byWidget(item.value).first);
              final margin = _device == '2in1' ? 32.0 : 16.0;
              final book = ui.DisplayFeature(
                bounds: Rect.fromLTRB(width / 2, 0, width / 2, windowHeight),
                type: ui.DisplayFeatureType.fold,
                state: ui.DisplayFeatureState.postureHalfOpened,
              );
              for (final (signals, extent) in [
                (<ui.DisplayFeature>[], width),
                ([book], width / 2 - margin),
                (<ui.DisplayFeature>[], width),
                (features, width),
              ]) {
                tester.view.displayFeatures = signals;
                await tester.pump();
                expect(host.currentContext, same(original), reason: id);
                expect(sample.mounted, isTrue, reason: id);
                expect(
                  tester.getSize(find.byKey(host)).width,
                  extent,
                  reason: id,
                );
              }
            }
            _open(host.currentContext!, id, anchor);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 600));
            await tester.pump();
            final error = tester.takeException();
            if (error != null) {
              failures.add('$id/$mode/$slot: $error');
              await tester.pumpWidget(const SizedBox.shrink());
              await tester.pump(const Duration(seconds: 4));
              continue;
            }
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
            if (_tv) {
              final node = FocusManager.instance.primaryFocus;
              final safe = Rect.fromLTRB(
                55.99,
                21.99,
                width - 55.99,
                windowHeight - 21.99,
              );
              final passive = _passive.contains(id);
              expect(node is FocusScopeNode, passive, reason: '$id $node');
              if (!passive) {
                expect(node, isNotNull, reason: id);
                expect(node!.canRequestFocus, isTrue, reason: id);
                expect(node.skipTraversal, isFalse, reason: id);
                final f = node.rect;
                focus[id] = [f.left, f.top, f.width, f.height];
                expect(
                  safe.contains(f.topLeft) && safe.contains(f.bottomRight),
                  isTrue,
                  reason: '$id focus $f outside $safe',
                );
              }
              expect(
                safe.contains(rect.topLeft) && safe.contains(rect.bottomRight),
                isTrue,
                reason: '$id $rect outside $safe',
              );
            }
            if (_folds || _car) {
              final edges = (pose[5] as List)
                  .cast<num>()
                  .map((n) => n.toDouble())
                  .toList();
              final area = Rect.fromLTRB(
                edges[0],
                edges[1],
                edges[2],
                edges[3],
              );
              expect(tester.getRect(find.byKey(host)), area, reason: id);
              expect(
                area.inflate(.01).contains(rect.topLeft) &&
                    area.inflate(.01).contains(rect.bottomRight),
                isTrue,
                reason: '$id $rect outside $area',
              );
            }
            if (_matrix) {
              expect(rect.top, greaterThanOrEqualTo(-.01), reason: id);
              expect(
                rect.bottom,
                lessThanOrEqualTo(windowHeight + .01),
                reason: id,
              );
              final effective = OhosTheme.of(host.currentContext!);
              expect(
                effective.backgroundColor,
                theme.backgroundColor,
                reason: id,
              );
              expect(
                effective.typography.bodyLarge?.fontSize,
                _device == '2in1'
                    ? 14
                    : _car
                    ? 18
                    : _tv
                    ? 20
                    : 16,
                reason: id,
              );
              _checkLayout(tester, id);
              checks[id] = [rect.left, rect.top, rect.width, rect.height];
            }
            if (id == 'segmentbutton' && scale == 1) {
              expect(rect.height, lessThan(64));
            }
            if (id == 'dialog' && scale == 1 && (!_tv || width >= 960)) {
              expect(
                tester.getCenter(find.text('删除')).dy,
                tester.getCenter(find.text('取消')).dy,
              );
            }
            if (id == 'component_snackbar' && width == 840 && !_folds) {
              expect(tester.widget<SnackBar>(find.byType(SnackBar)).width, 400);
            }
            Future<void> capture(String profile) async {
              if (_output.isEmpty || (!_matrix && width != 360)) return;
              await tester.runAsync(() async {
                final render =
                    boundary.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary;
                final img = await render.toImage(pixelRatio: _matrix ? 1 : 2);
                try {
                  final bytes = await img.toByteData(
                    format: ui.ImageByteFormat.png,
                  );
                  final file = File(
                    _matrix
                        ? '$_output/$profile/$mode/$slot/$id.png'
                        : '$_output/$mode/$id.png',
                  );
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

            await capture(_device);
            if (car != null) {
              final area = tester.getRect(find.byKey(host));
              final original = host.currentContext!;
              Future<void> change(OhosCockpitData data, bool limited) async {
                car.value = data;
                await tester.pump();
                if (target != null) _open(host.currentContext!, id, anchor);
                await checkCockpit(
                  tester,
                  id: id,
                  host: host,
                  area: area,
                  limited: limited,
                  overlay: target,
                  sample: item.value,
                );
                expect(host.currentContext, same(original), reason: id);
              }

              await change(
                cockpitSample(pose[3], OhosTravelState.moving),
                true,
              );
              await capture('moving');
              await change(
                cockpitSample(pose[3], OhosTravelState.moving, passenger: true),
                false,
              );
              await capture('passenger');
              await change(
                cockpitSample(pose[3], OhosTravelState.disconnected),
                true,
              );
            }
            if (_tv) {
              if (_passive.contains(id)) {
                await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
                await tester.pump();
                expect(
                  FocusManager.instance.primaryFocus,
                  isA<FocusScopeNode>(),
                  reason: id,
                );
              } else {
                final node = FocusManager.instance.primaryFocus!;
                final target = node.rect.center;
                final mouse = await tester.createGesture(
                  kind: ui.PointerDeviceKind.mouse,
                );
                await mouse.addPointer(location: Offset.zero);
                await mouse.moveTo(target);
                await tester.pump();
                final hit = tester.hitTestOnBinding(target);
                expect(
                  hit.path
                      .map((entry) => entry.target)
                      .whereType<RenderMouseRegion>()
                      .any(
                        (region) =>
                            region.onHover != null || region.onEnter != null,
                      ),
                  isTrue,
                  reason: '$id pointer at $target',
                );
                expect(
                  FocusManager.instance.primaryFocus,
                  same(node),
                  reason: '$id pointer',
                );
                await mouse.removePointer();
                await tester.pump();
                await tester.sendKeyEvent(switch (id) {
                  'textinput' ||
                  'search' ||
                  'select' ||
                  'menu' ||
                  'bindsheet' ||
                  'dialog' ||
                  'checkbox' ||
                  'radio' ||
                  'toggleswitch' ||
                  'counter' ||
                  'component_snackbar' ||
                  'popup' ||
                  'patternlock' ||
                  'subheader' ||
                  'button' ||
                  'togglebutton' => LogicalKeyboardKey.enter,
                  'scrollbar' ||
                  'alphabetindexer' ||
                  'picker' ||
                  'list' => LogicalKeyboardKey.arrowDown,
                  _ =>
                    rtl
                        ? LogicalKeyboardKey.arrowLeft
                        : LogicalKeyboardKey.arrowRight,
                });
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 400));
                if (id == 'scrollbar' && scroll.position.maxScrollExtent > 0) {
                  expect(scroll.offset, greaterThan(0));
                }
                if (id == 'textinput' || id == 'search') {
                  expect(tester.testTextInput.isVisible, isTrue, reason: id);
                }
                if (id == 'select') {
                  expect(find.byType(PopupMenuItem<int>), findsWidgets);
                }
                expect(tester.takeException(), isNull, reason: '$id remote');
              }
            }
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(seconds: 4));
          }
          expect(failures, isEmpty);
          if (_matrix &&
              _output.isNotEmpty &&
              !const bool.fromEnvironment('VISUAL_CHECK')) {
            expect(checks.keys, unorderedEquals(expectedIds));
            await tester.runAsync(
              () => File('$_output/$_device/$mode/$slot/checks.json')
                  .writeAsString(
                    jsonEncode({
                      'scale': scale,
                      'rtl': rtl,
                      'rects': checks,
                      if (_tv) 'passive': _passive.toList(),
                      if (_tv) 'focus': focus,
                    }),
                  ),
            );
          }
        } finally {
          debugDisableShadows = previousShadows;
        }
      });
    }
  }
}

// Check the rendered widget, in addition to the outer sample or overlay.
// Sizes here are layout pixels, independent of screenshot density.
void _checkLayout(WidgetTester tester, String id) {
  final pc = _device == '2in1';
  final phone = _device == 'phone';
  void height(Type type, double minimum) {
    final subjects = find.byType(type);
    expect(subjects, findsWidgets, reason: id);
    for (final element in subjects.evaluate()) {
      expect(
        element.size!.height,
        greaterThanOrEqualTo(minimum - .01),
        reason: id,
      );
    }
  }

  switch (id) {
    case 'bottomtab':
      expect(find.byIcon(Icons.explore), findsOneWidget);
    case 'chipsgroup':
      expect(find.byType(OhosTabBar), findsOneWidget);
      expect(find.byType(OhosChipGroup), findsOneWidget);
    case 'titlebar':
      expect(find.text('设置'), findsOneWidget);
      expect(
        tester
            .getRect(find.byIcon(Icons.arrow_back))
            .overlaps(tester.getRect(find.byIcon(Icons.more_horiz))),
        false,
      );
    case 'swiper':
      expect(
        tester
            .widget<OhosPageIndicator>(find.byType(OhosPageIndicator))
            .currentIndex,
        2,
      );
    case 'text':
      expect(tester.getSize(find.byType(OhosText)).height, greaterThan(0));
    case 'divider':
      expect(tester.getSize(find.byType(OhosDivider)).width, greaterThan(0));
    case 'subheader':
      expect(find.text('最近播放'), findsOneWidget);
    case 'progress':
      expect(find.byType(OhosProgressIndicator), findsNWidgets(2));
    case 'alphabetindexer':
      height(OhosAlphabetIndexer, 168);
    case 'scrollbar':
      expect(
        tester
            .widget<OhosScrollbar>(find.byType(OhosScrollbar))
            .controller
            .hasClients,
        true,
      );
    case 'badge':
      expect(find.byType(OhosBadge), findsNWidgets(3));
      expect(find.text('99+'), findsOneWidget);
    case 'datapanel':
      expect(find.text('48%'), findsOneWidget);
    case 'qrcode':
      final size = tester.getSize(find.byType(ExampleQrCode));
      expect(size.width, size.height);
    case 'textclock':
      expect(find.text('10:24:36'), findsOneWidget);
    case 'image':
      expect(
        tester.widget<RawImage>(find.byType(RawImage).first).image,
        isNotNull,
      );
    case 'blank':
      expect(tester.getSize(find.byType(OhosBlank)).width, greaterThan(0));
    case 'button':
      height(
        OhosButton,
        _tv || _car
            ? 56
            : pc
            ? 40
            : 36,
      );
      expect(find.text('保存'), findsNWidgets(2));
    case 'select':
      expect(find.text('推荐'), findsOneWidget);
    case 'togglebutton':
      expect(find.text('关注'), findsNWidgets(2));
    case 'chips':
      height(OhosChip, pc ? 28 : 36);
      expect(find.byIcon(Icons.close_rounded), findsNWidgets(2));
    case 'toolbar':
    case 'textselection':
      expect(find.byIcon(Icons.favorite_border), findsWidgets, reason: id);
    case 'component_actionbar':
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    case 'textinput':
      expect(find.byType(EditableText), findsNWidgets(2));
      expect(find.text('工作笔记'), findsOneWidget);
    case 'search':
      expect(find.byType(EditableText), findsOneWidget);
    case 'counter':
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    case 'patternlock':
      height(OhosPatternLock, 170);
    case 'checkbox':
      height(
        OhosCheckbox,
        _tv || _car
            ? 56
            : pc
            ? 40
            : phone
            ? 48
            : 24,
      );
    case 'radio':
      height(
        OhosRadio,
        _tv || _car
            ? 56
            : pc
            ? 40
            : phone
            ? 52
            : 24,
      );
    case 'toggleswitch':
      height(
        OhosSwitch,
        _tv || _car
            ? 56
            : pc
            ? 40
            : phone
            ? 48
            : 30,
      );
    case 'rating':
      expect(
        tester.widget<OhosRatingBar>(find.byType(OhosRatingBar)).value,
        3.5,
      );
    case 'slider':
      expect(tester.widget<OhosSlider>(find.byType(OhosSlider)).value, 42);
    case 'picker':
      expect(find.byType(ListWheelScrollView), findsNWidgets(2));
    case 'color':
      expect(find.byType(OhosPressFeedback), findsWidgets);
    case 'segmentbutton':
    case 'list':
      for (final label in _labels) {
        expect(find.text(label), findsOneWidget);
      }
    case 'menu':
      expect(find.byType(PopupMenuItem<int>), findsNWidgets(3));
    case 'dialog':
      expect(find.text('删除'), findsOneWidget);
      expect(find.text('取消'), findsOneWidget);
    case 'bindsheet':
      expect(find.text('分享'), findsOneWidget);
    case 'component_snackbar':
      expect(find.byType(SnackBar), findsOneWidget);
    case 'toast':
      expect(find.byType(OhosToast), findsOneWidget);
    case 'popup':
      expect(find.text('扫码'), findsOneWidget);
    default:
      fail('未覆盖 $id');
  }
}
