import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:harmony_ui/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';

const _output = String.fromEnvironment('MOTION_OUT');
const _icons = String.fromEnvironment('ICON_FONT');
const _capture = ValueKey('capture');

Widget _host(Widget child, OhosThemeData theme, {bool reduced = false}) =>
    OhosTheme(
      data: theme,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(360, 780),
            devicePixelRatio: 2.625,
            disableAnimations: reduced,
          ),
          child: Scaffold(
            body: Center(
              child: RepaintBoundary(key: _capture, child: child),
            ),
          ),
        ),
      ),
    );

Widget _nav({int index = 0, int count = 3, bool glow = true}) =>
    OhosNavigationBar(
      type: OhosNavigationBarType.float,
      currentIndex: index,
      glow: glow,
      onDestinationSelected: (_) {},
      destinations: [
        for (int i = 0; i < count; i++)
          OhosNavigationDestination(
            icon: Icon([Icons.explore, Icons.bookmark, Icons.person][i % 3]),
            label: '',
          ),
      ],
    );

Future<ByteData> _frame(WidgetTester tester, [String? name]) async {
  final data = await tester.runAsync(() async {
    final render = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_capture),
    );
    final image = await render.toImage(pixelRatio: 2);
    try {
      if (_output.isNotEmpty && name != null) {
        final file = File('$_output/$name.png');
        file.parent.createSync(recursive: true);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        await file.writeAsBytes(png!.buffer.asUint8List());
      }
      return await image.toByteData();
    } finally {
      image.dispose();
    }
  });
  return data!;
}

void main() {
  setUpAll(() async {
    if (_icons.isNotEmpty) {
      await (FontLoader('MaterialIcons')..addFont(
            Future.value(ByteData.sublistView(File(_icons).readAsBytesSync())),
          ))
          .load();
    }
  });
  final themes = {
    'light': OhosThemeData.light(),
    'dark': OhosThemeData.dark(),
    'ink': OhosThemeData.ink(),
    'ink-dark': OhosThemeData.ink(brightness: Brightness.dark),
  };
  for (final entry in themes.entries) {
    testWidgets('同一触点轨迹下的光感、边缘与回落 · ${entry.key}', (tester) async {
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        final theme = entry.value;
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 360,
              height: 244,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      for (final color in const [
                        Color(0xff103a65),
                        Color(0xffaecee6),
                        Color(0xff287783),
                        Color(0xfff7af64),
                        Color(0xff813140),
                      ])
                        theme.policy.quantize(color),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    OhosLightMaterial(
                      gradientFade: OhosLightFade.top,
                      level: OhosLightMaterialLevel.ultraThin,
                      child: SizedBox(
                        height: 52,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            for (final icon in [
                              Icons.arrow_back,
                              Icons.search,
                              Icons.more_horiz,
                            ])
                              Icon(icon, color: theme.textPrimaryColor),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final type in OhosPressShadowType.values)
                          OhosButton(
                            onPressed: () {},
                            minSize: const Size(88, 44),
                            pressShadow: type,
                            child: const Icon(Icons.add),
                          ),
                      ],
                    ),
                    const Spacer(),
                    _nav(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            theme,
          ),
        );
        await tester.pumpAndSettle();
        Future<ByteData> shot(String name) =>
            _frame(tester, '${entry.key}-$name');
        final idle = await shot('idle');
        final bar = find.byType(OhosNavigationBar);
        final start = tester.getCenter(bar) + const Offset(-74, 0);
        final finger = await tester.startGesture(start, pointer: 1);
        final fingers = [
          for (int i = 0; i < 3; i++)
            await tester.startGesture(
              tester.getCenter(find.byType(OhosButton).at(i)),
              pointer: i + 2,
            ),
        ];
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 45));
        final down = await shot('down');
        await tester.pump(const Duration(milliseconds: 155));
        await tester.pump(const Duration(milliseconds: 100));
        final held = await shot('hold');
        await finger.moveBy(const Offset(148, 12));
        await tester.pump();
        final moved = await shot('move');
        await finger.cancel();
        for (final f in fingers) {
          await f.up();
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        final release = await shot('release');
        await tester.pumpAndSettle();
        final end = await shot('rest');
        expect(tester.takeException(), isNull);
        bool same(ByteData a, ByteData b, {int startRow = 0}) => listEquals(
          a.buffer.asUint8List(720 * 4 * startRow),
          b.buffer.asUint8List(720 * 4 * startRow),
        );
        expect(same(end, idle), isTrue, reason: '松开或取消后必须完全恢复');
        for (final frame in [down, held, moved, release]) {
          expect(
            same(frame, idle, startRow: 344),
            !theme.policy.allowsGlow,
            reason: '检查底栏局部像素，墨屏全程不出现光斑，彩屏松开仍有退场帧',
          );
        }
        expect(same(held, moved), !theme.policy.allowsGlow);
        final icon = tester.element(find.byIcon(Icons.add).first);
        expect(IconTheme.of(icon).color, theme.onHighlightColor);
      } finally {
        debugDisableShadows = shadows;
      }
    });
  }
  testWidgets('材质渐变不能降低前景不透明度或改变点击范围', (tester) async {
    for (final fade in [OhosLightFade.top, OhosLightFade.bottom]) {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          OhosLightMaterial(
            gradientFade: fade,
            gradientExtent: 120,
            child: GestureDetector(
              onTap: () => taps++,
              child: const SizedBox(
                width: 120,
                height: 36,
                child: ColoredBox(color: Color(0xffff0000)),
              ),
            ),
          ),
          themes['dark']!,
        ),
      );
      expect(
        find.descendant(
          of: find.byType(ShaderMask),
          matching: find.byType(BackdropFilter),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(BackdropFilter),
          matching: find.byType(ShaderMask),
        ),
        findsOneWidget,
      );
      final pixels = await _frame(tester);
      for (final y in [2, 68]) {
        expect(pixels.getUint32((y * 240 + 120) * 4), 0xff0000ff);
      }
      await tester.tap(find.byType(OhosLightMaterial));
      expect(taps, 1);
    }
  });

  testWidgets('固定宽度按钮的标签、图文组合和加载游标居中', (tester) async {
    for (final mode in ['text', 'icon', 'loading']) {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 328,
            child: OhosButton(
              onPressed: () {},
              loading: mode == 'loading',
              icon: mode == 'icon' ? const Icon(Icons.add) : null,
              pressShadow: OhosPressShadowType.blendWhite,
              child: const Text('SAVE'),
            ),
          ),
          themes['light']!,
        ),
      );
      final outer = tester.getCenter(find.byType(OhosButton));
      var content = tester.getRect(
        mode == 'loading'
            ? find.byType(CircularProgressIndicator)
            : find.text('SAVE'),
      );
      if (mode == 'icon') {
        content = content.expandToInclude(
          tester.getRect(find.byIcon(Icons.add)),
        );
      }
      expect(content.center.dx, closeTo(outer.dx, .5), reason: mode);
    }
  });

  testWidgets('悬浮栏按图 19/21/22 限宽，选中光池随项心滑动', (tester) async {
    for (final (width, count, expected) in [
      (320, 5, 288),
      (360, 2, 168),
      (360, 3, 248),
      (720, 2, 184),
      (720, 3, 272),
      (720, 4, 328),
      (720, 5, 360),
    ]) {
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: MediaQueryData(size: Size(width.toDouble(), 640)),
            child: SizedBox(
              width: width.toDouble(),
              child: _nav(count: count),
            ),
          ),
          themes['light']!,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(OhosLightMaterial)),
        Size(expected.toDouble(), 56),
      );
    }
    double center() => tester
        .widget<OhosLightMaterial>(find.byType(OhosLightMaterial))
        .glowAlignment
        .x;
    await tester.pumpWidget(_host(_nav(), themes['light']!));
    expect(center(), closeTo(-2 / 3, .001));
    await tester.pumpWidget(_host(_nav(index: 2), themes['light']!));
    await tester.pump(const Duration(milliseconds: 80));
    expect(center(), inExclusiveRange(-2 / 3, 2 / 3));
    await tester.pumpAndSettle();
    expect(center(), closeTo(2 / 3, .001));
    await tester.pumpWidget(_host(_nav(), themes['ink']!));
    expect(center(), closeTo(-2 / 3, .001));
  });

  testWidgets('按压光只跟踪首指，越界取消，关闭光效立即清空', (tester) async {
    Widget render(OhosPressShadowType type) => _host(
      OhosPressShadow(
        type: type,
        child: const SizedBox(
          width: 180,
          height: 60,
          child: ColoredBox(color: Colors.blue),
        ),
      ),
      themes['light']!,
    );
    const type = OhosPressShadowType.blendGradient;
    await tester.pumpWidget(render(type));
    final center = tester.getCenter(find.byType(OhosPressShadow));
    final idle = await _frame(tester);
    final first = await tester.startGesture(
      center - const Offset(50, 0),
      pointer: 1,
    );
    await tester.pumpAndSettle();
    final held = await _frame(tester);
    expect(
      listEquals(idle.buffer.asUint8List(), held.buffer.asUint8List()),
      isFalse,
    );
    final second = await tester.startGesture(
      center + const Offset(50, 0),
      pointer: 2,
    );
    await second.up();
    await tester.pumpAndSettle();
    expect(
      listEquals(
        (await _frame(tester)).buffer.asUint8List(),
        held.buffer.asUint8List(),
      ),
      isTrue,
    );
    await first.moveBy(const Offset(0, 90));
    await tester.pumpAndSettle();
    expect(
      listEquals(
        (await _frame(tester)).buffer.asUint8List(),
        idle.buffer.asUint8List(),
      ),
      isTrue,
    );
    await first.up();
    final third = await tester.startGesture(center);
    await tester.pumpAndSettle();
    await tester.pumpWidget(render(OhosPressShadowType.none));
    await tester.pumpWidget(render(type));
    expect(
      listEquals(
        (await _frame(tester)).buffer.asUint8List(),
        idle.buffer.asUint8List(),
      ),
      isTrue,
    );
    await third.up();
  });

  testWidgets('快点出现反馈，禁用和取消不残留按压层', (tester) async {
    int calls = 0;
    Widget button(bool enabled) => _host(
      OhosPressFeedback(
        enabled: enabled,
        onTap: () => calls++,
        child: const SizedBox(
          width: 160,
          height: 44,
          child: ColoredBox(color: Colors.white),
        ),
      ),
      themes['light']!,
    );
    await tester.pumpWidget(button(true));
    final target = find.byType(OhosPressFeedback);
    final idle = await _frame(tester);
    await tester.tap(target);
    await tester.pump();
    expect(calls, 1);
    expect(
      listEquals(
        (await _frame(tester)).buffer.asUint8List(),
        idle.buffer.asUint8List(),
      ),
      isFalse,
    );
    await tester.pumpAndSettle();
    final gesture = await tester.press(target);
    await tester.pumpAndSettle();
    await tester.pumpWidget(button(false));
    await gesture.cancel();
    await tester.pumpWidget(button(true));
    expect(
      listEquals(
        (await _frame(tester)).buffer.asUint8List(),
        idle.buffer.asUint8List(),
      ),
      isTrue,
    );
    expect(calls, 1);
  });
}
