import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/main.dart' show OhosUiGalleryApp;
import 'package:ohos_ui_example/pages/vision_page.dart';

const output = String.fromEnvironment('VISION_OUT');

void main() {
  setUpAll(() async {
    for (final (family, path) in [
      ('VisionSans', const String.fromEnvironment('SCENE_FONT')),
      ('MaterialIcons', const String.fromEnvironment('SCENE_ICON_FONT')),
    ]) {
      if (path.isNotEmpty) {
        await (FontLoader(family)..addFont(
              Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
            ))
            .load();
      }
    }
  });
  for (final (mode, theme) in {
    'light': OhosThemeData.light(fontFamily: 'VisionSans'),
    'dark': OhosThemeData.dark(fontFamily: 'VisionSans'),
    'ink': OhosThemeData.ink(fontFamily: 'VisionSans'),
    'ink-dark': OhosThemeData.ink(
      fontFamily: 'VisionSans',
      brightness: Brightness.dark,
    ),
  }.entries.map((e) => (e.key, e.value))) {
    testWidgets('放映室 · $mode · 方向遥控、菜单、返回、指向和设置', (t) async {
      addTearDown(t.view.reset);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1280, 720);
      final boundary = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: OhosTheme(
            data: theme,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                fontFamily: 'VisionSans',
                brightness: theme.brightness,
              ),
              home: const VisionPage(),
            ),
          ),
        ),
      );
      final context = t.element(find.byType(VisionPage));
      await t.runAsync(() async {
        for (int i = 0; i < 3; i++) {
          await precacheImage(
            AssetImage('assets/scenes/coast_$i.jpg'),
            context,
          );
        }
      });
      await t.pumpAndSettle();
      Future<void> shot(String id) async {
        if (output.isEmpty) return;
        await t.runAsync(() async {
          final picture =
              await (boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          try {
            final bytes = await picture.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final path = File('$output/scenes/$mode/$id.png');
            await path.parent.create(recursive: true);
            await path.writeAsBytes(bytes!.buffer.asUint8List());
          } finally {
            picture.dispose();
          }
        });
      }

      Future<void> press(LogicalKeyboardKey key) async {
        await t.sendKeyEvent(
          key,
          physicalKey: key == LogicalKeyboardKey.goBack
              ? PhysicalKeyboardKey.escape
              : null,
        );
        await t.pumpAndSettle();
      }

      await shot('home');
      await press(LogicalKeyboardKey.arrowRight);
      expect(find.byType(GridView), findsNothing);
      await press(LogicalKeyboardKey.enter);
      expect(find.byType(GridView), findsOneWidget);
      await shot('library');
      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.enter);
      expect(find.byType(GridView), findsNothing);
      await press(LogicalKeyboardKey.contextMenu);
      expect(find.text('关闭字幕'), findsOneWidget);
      await shot('menu');
      await press(LogicalKeyboardKey.goBack);
      expect(find.text('关闭字幕'), findsNothing);
      final pointer = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(pointer.removePointer);
      await pointer.addPointer(location: Offset.zero);
      Future<void> point(Finder target) async {
        final center = t.getCenter(target);
        await pointer.moveTo(center);
        await t.pumpAndSettle();
        await pointer.down(center);
        await pointer.up();
        await t.pumpAndSettle();
      }

      await point(find.text('播放'));
      expect(find.text('暂停'), findsOneWidget);
      await press(LogicalKeyboardKey.arrowRight);
      await press(LogicalKeyboardKey.arrowRight);
      expect(t.widget<OhosSlider>(find.byType(OhosSlider)).value, 5);
      await shot('player');
      await point(find.text('设置'));
      expect(find.text('自动连播'), findsOneWidget);
      await shot('settings');
      await point(find.byType(OhosSwitch).last);
      expect(t.widget<OhosSwitch>(find.byType(OhosSwitch).last).value, isTrue);
      for (final size in const [
        Size(640, 360),
        Size(480, 360),
        Size(1920, 1080),
      ]) {
        t.view.physicalSize = size;
        await t.pumpAndSettle();
        expect(
          t.widget<OhosSwitch>(find.byType(OhosSwitch).last).value,
          isTrue,
        );
        expect(t.takeException(), isNull);
      }
    });
  }

  testWidgets('画廊仅用遥控器进入智慧屏并返回原入口', (t) async {
    addTearDown(t.view.reset);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(960, 540);
    await t.pumpWidget(const OhosVisionScope(child: OhosUiGalleryApp()));
    await t.pumpAndSettle();
    bool onEntry() =>
        find.text('智慧屏').evaluate().any((e) => Focus.of(e).hasFocus);
    for (var i = 0; i < 10 && !onEntry(); i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
    }
    expect(onEntry(), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.byType(VisionPage), findsOneWidget);
    await t.sendKeyEvent(
      LogicalKeyboardKey.goBack,
      physicalKey: PhysicalKeyboardKey.escape,
    );
    await t.pumpAndSettle();
    expect(onEntry(), isTrue);
  });
}
