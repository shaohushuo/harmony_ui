import 'dart:io';
import 'dart:ui' as ui;

import 'package:ohos_ui_example/src/material_compat.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_ui/harmony_ui.dart';
import 'package:ohos_ui_example/pages/adaptive_workspace_page.dart';

const _output = String.fromEnvironment('ADAPTIVE_OUT');
const _font = String.fromEnvironment('SCENE_FONT');
const _icons = String.fromEnvironment('SCENE_ICON_FONT');

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (_output.isEmpty) return;
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_output/$name.png').writeAsBytes(data!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  setUpAll(() async {
    if (_output.isEmpty) return;
    Directory(_output).createSync(recursive: true);
    for (final (name, path) in [('Roboto', _font), ('MaterialIcons', _icons)]) {
      if (path.isEmpty) continue;
      final bytes = ByteData.sublistView(File(path).readAsBytesSync());
      await (FontLoader(name)..addFont(Future.value(bytes))).load();
    }
  });

  for (final (label, theme) in [
    ('light', OhosThemeData.light(fontFamily: 'Roboto')),
    ('dark', OhosThemeData.dark(fontFamily: 'Roboto')),
    ('ink', OhosThemeData.ink(fontFamily: 'Roboto')),
    (
      'ink-dark',
      OhosThemeData.ink(fontFamily: 'Roboto', brightness: Brightness.dark),
    ),
  ]) {
    testWidgets('两端同宽与宽窗预览 $label', (tester) async {
      final original = debugDisableShadows;
      try {
        if (_output.isNotEmpty) debugDisableShadows = false;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        for (final (device, size) in [
          (OhosDeviceType.phone, const Size(360, 780)),
          (OhosDeviceType.phone, const Size(780, 360)),
          (OhosDeviceType.pc, const Size(360, 780)),
          (OhosDeviceType.pc, const Size(840, 640)),
          (OhosDeviceType.pc, const Size(1200, 800)),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: OhosTheme(
                data: theme,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: ThemeData(
                    brightness: theme.brightness,
                    fontFamily: 'Roboto',
                  ),
                  home: AdaptiveWorkspacePage(
                    key: ValueKey(device),
                    initialDevice: device,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('设计规范'), findsNWidgets(size.width >= 641 ? 2 : 1));
          expect(
            tester
                .widget<OhosListTile>(find.byType(OhosListTile).first)
                .density,
            device == OhosDeviceType.pc
                ? OhosListTileDensity.compact
                : OhosListTileDensity.regular,
          );
          final name = '$label-${device.name}-${size.width.toInt()}';
          await _capture(tester, key, name);
          await tester.tap(find.byTooltip('更多操作').first);
          await tester.pumpAndSettle();
          expect(find.text('重命名'), findsOneWidget);
          await _capture(tester, key, '$name-menu');
          await tester.tap(find.text('重命名'));
          await tester.pumpAndSettle();
          expect(find.byType(OhosTextField), findsOneWidget);
          final edit = tester.widget<EditableText>(
            find.descendant(
              of: find.byType(OhosTextField),
              matching: find.byType(EditableText),
            ),
          );
          expect(
            edit.selectionColor,
            theme.policy.tint(theme.highlightColor, .3),
          );
          await _capture(tester, key, '$name-edit');
          await tester.tap(find.text('取消'));
          await tester.pumpAndSettle();
          expect(find.byType(OhosTextField), findsNothing);
        }
      } finally {
        debugDisableShadows = original;
      }
    });
  }
}
