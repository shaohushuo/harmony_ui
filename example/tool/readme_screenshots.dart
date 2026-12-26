// Run explicitly with flutter test. See doc/screenshots/README.md.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/main.dart';
import 'package:ohos_ui_example/official/immersive_sample.dart';
import 'package:ohos_ui_example/scenes/scene_gallery.dart';
import 'package:ohos_ui_example/theme_switch.dart';

const _output = String.fromEnvironment('OUTPUT');
const _font = String.fromEnvironment('FONT');
const _icons = String.fromEnvironment('ICONS');

void main() {
  testWidgets('Render the gallery and examples for the documentation', (
    tester,
  ) async {
    expect([_output, _font, _icons], everyElement(isNotEmpty));
    Directory(_output).createSync(recursive: true);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final shadows = debugDisableShadows;
    debugDisableShadows = false;
    try {
      await _render(tester);
    } finally {
      debugDisableShadows = shadows;
      galleryTheme.useMode(OhosThemeMode.light);
    }
  });
}

Future<void> _render(WidgetTester tester) async {
  for (final (family, bytes) in [
    (
      galleryFontFamily,
      Future.value(ByteData.sublistView(File(_font).readAsBytesSync())),
    ),
    (
      'MaterialIcons',
      Future.value(ByteData.sublistView(File(_icons).readAsBytesSync())),
    ),
    (
      'packages/harmony_icons/HMSymbol',
      rootBundle.load('packages/harmony_icons/assets/fonts/HMSymbol.ttf'),
    ),
  ]) {
    await (FontLoader(family)..addFont(bytes)).load();
  }

  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(key: key, child: const OhosUiGalleryApp()),
  );
  final context = tester.element(find.byType(HomePage));
  final nav = Navigator.of(context);
  await tester.runAsync(() async {
    for (final asset in [
      for (var i = 0; i < 6; i++) 'assets/scenes/coast_$i.jpg',
      'assets/official/penida.jpg',
    ]) {
      await precacheImage(AssetImage(asset), context);
    }
  });
  Future<void> capture(String name, [WidgetBuilder? page]) async {
    if (page != null) nav.push(MaterialPageRoute<void>(builder: page));
    await tester.pump();
    // Some demos loop indefinitely. Allow the route and entrance animations to finish.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: name);
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      try {
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        await File(
          '$_output/$name.png',
        ).writeAsBytes(data.buffer.asUint8List());
      } finally {
        image.dispose();
      }
    });
    if (page != null) {
      nav.pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
  }

  const scenes = {
    '岛屿散步': 'discover',
    '沿岸相册': 'album',
    '阅读显示': 'settings',
    '岛上通讯录': 'contacts',
    '岸边唱片': 'player',
    '潮汐手记': 'journal',
    '海湾船票': 'booking',
    '离线资料': 'storage',
  };
  for (final scene in SceneGallery.scenes) {
    await capture(scenes[scene.title]!, (_) => scene.body);
  }
  await capture('explore', (_) => const ImmersiveSample());
  await capture('game', (_) => const ImmersiveSample(game: true));
  final pages = {for (final c in HomePage.categories) c.title: c.builder};
  await capture('gallery_home');
  await capture('gallery_navigation', pages['导航类']!);
  await capture('gallery_display', pages['展示类']!);
  await capture('gallery_layout_grid', pages['布局与动效']!);
  final settings = SceneGallery.scenes
      .singleWhere((s) => s.title == '阅读显示')
      .body;
  for (final (mode, prefix, input, container) in [
    (OhosThemeMode.light, 'gallery_', 'gallery_input', 'gallery_container'),
    (OhosThemeMode.dark, 'dark_', 'dark_04_input', 'dark_05_container'),
    (OhosThemeMode.ink, 'ink_', 'ink_07_input', 'ink_08_container'),
  ]) {
    galleryTheme.useMode(mode);
    await tester.pumpAndSettle();
    final light = mode == OhosThemeMode.light;
    if (!light) {
      await capture('${prefix}01_home');
      await capture('settings_${mode.name}', (_) => settings);
    }
    await capture('$prefix${light ? "" : "02_"}action', pages['操作类']!);
    await capture('$prefix${light ? "" : "03_"}selection', pages['选择类']!);
    await capture(input, pages['输入类']!);
    await capture(container, pages['容器类']!);
  }
  showDarkInk();
  await tester.pumpAndSettle();
  await capture('dark_07_ink_dark');
  await capture('settings_dark_ink', (_) => settings);

  galleryTheme.useMode(OhosThemeMode.light);
  await tester.pumpAndSettle();
  nav.push(MaterialPageRoute<void>(builder: pages['手机与电脑']!));
  await tester.pumpAndSettle();
  await capture('phone');
  tester.view.physicalSize = const Size(1200, 764);
  await tester.pumpAndSettle();
  await tester.tap(find.text('手机'));
  await tester.pumpAndSettle();
  expect(find.text('PC'), findsOneWidget);
  await capture('desktop');
}
