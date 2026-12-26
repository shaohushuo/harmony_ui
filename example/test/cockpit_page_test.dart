import 'dart:io';
import 'dart:ui' as ui;

import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/main.dart' show OhosUiGalleryApp;
import 'package:ohos_ui_example/pages/cockpit_page.dart';

const output = String.fromEnvironment('COCKPIT_OUT');

void main() {
  setUpAll(() async {
    for (final (family, path) in [
      ('CarSans', const String.fromEnvironment('SCENE_FONT')),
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
    'light': OhosThemeData.light(fontFamily: 'CarSans'),
    'dark': OhosThemeData.dark(fontFamily: 'CarSans'),
    'ink': OhosThemeData.ink(fontFamily: 'CarSans'),
    'ink-dark': OhosThemeData.ink(
      fontFamily: 'CarSans',
      brightness: Brightness.dark,
    ),
  }.entries.map((e) => (e.key, e.value))) {
    testWidgets('随行电台 $mode · 驾驶限制、语音、主副驾与分屏', (t) async {
      addTearDown(t.view.reset);
      t.view.devicePixelRatio = 1;
      final boundary = GlobalKey();
      Future<void> host(
        OhosTravelState state, {
        bool passenger = false,
        bool right = false,
        bool hiCar = false,
        Size size = const Size(1280, 720),
      }) async {
        t.view.physicalSize = size;
        await t.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: OhosCockpitScope(
              data: OhosCockpitData(
                travel: state,
                seat: passenger
                    ? OhosCockpitSeat.passenger
                    : OhosCockpitSeat.driver,
                passengerIsolated: passenger,
                rightHandDrive: right,
                hiCar: hiCar,
                approvedActions: const {'play', 'next', 'library', 'home'},
                voiceAvailable: true,
              ),
              child: OhosTheme(
                data: theme,
                child: MaterialApp(
                  theme: ThemeData(
                    fontFamily: 'CarSans',
                    brightness: theme.brightness,
                  ),
                  debugShowCheckedModeBanner: false,
                  home: const CockpitPage(),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }

      Future<void> tap(String text) async {
        await t.tap(find.text(text));
        await t.pumpAndSettle();
      }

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

      await host(OhosTravelState.parked);
      expect(t.getCenter(find.text('电台库')).dx, lessThan(104));
      await shot('parked');
      await tap('播放');
      await tap('电台库');
      await t.enterText(find.byType(TextField), '城市');
      await t.pump();
      await host(OhosTravelState.moving);
      expect(find.byType(EditableText), findsNothing);
      expect(find.text('电台库'), findsNothing);
      expect(find.text('暂停'), findsOneWidget);
      await tap('模拟语音「下一台」');
      expect(find.text('城市漫游'), findsOneWidget);
      await shot('moving');
      await host(OhosTravelState.moving, passenger: true);
      expect(find.text('电台库'), findsOneWidget);
      await tap('电台库');
      expect(find.text('城市'), findsOneWidget);
      await shot('passenger');
      await tap('城市漫游');
      await host(OhosTravelState.parked, right: true);
      expect(t.getCenter(find.text('电台库')).dx, greaterThan(1176));
      await shot('right');
      await host(
        OhosTravelState.parked,
        hiCar: true,
        size: const Size(520, 600),
      );
      expect(t.getCenter(find.text('电台库')).dy, greaterThan(530));
      expect(t.getTopLeft(find.byType(OhosScaffold)).dx, 64);
      await shot('hicar');
      await host(OhosTravelState.disconnected);
      expect(find.text('等待车端授权'), findsOneWidget);
      expect(find.text('暂停'), findsNothing);
      await t.sendKeyEvent(
        LogicalKeyboardKey.mediaTrackNext,
        physicalKey: PhysicalKeyboardKey.mediaTrackNext,
      );
      await t.pump();
      expect(find.text('城市漫游'), findsOneWidget);
      await shot('offline');
      for (final size in const [
        Size(400, 480),
        Size(864, 480),
        Size(720, 960),
        Size(960, 540),
        Size(1280, 640),
        Size(1440, 900),
        Size(1920, 720),
      ]) {
        await host(OhosTravelState.moving, size: size, hiCar: true);
        expect(find.text('电台库'), findsNothing);
        expect(find.text('播放'), findsOneWidget);
      }
    });
  }
  testWidgets('无车况不可进入模拟器切换权限', (t) async {
    await t.pumpWidget(
      OhosCockpitScope(
        data: OhosCockpitData(),
        child: const OhosUiGalleryApp(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('座舱模拟'), findsNothing);
    expect(find.text('等待车端授权'), findsOneWidget);
    expect(find.text('电台库'), findsNothing);
  });

  if (const String.fromEnvironment('HARMONY_UI_DEVICE') != 'car') {
    testWidgets('普通画廊在同一页面模拟主副驾与失联', (t) async {
      await t.pumpWidget(
        OhosTheme(
          data: OhosThemeData.light(),
          child: const MaterialApp(home: CockpitPage()),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('座舱模拟'), findsOneWidget);
      var old = '驻车';
      for (final mode in ['主驾行驶', '独立副驾', 'HiCar', '失联']) {
        await t.tap(find.text('$old ▾'));
        await t.pumpAndSettle();
        await t.tap(find.text(mode));
        await t.pumpAndSettle();
        expect(
          find.text('电台库'),
          mode == '独立副驾' || mode == 'HiCar' ? findsOneWidget : findsNothing,
        );
        old = mode;
      }
      expect(find.text('等待车端授权'), findsOneWidget);
    });
  }
}
